/// The random digits at the end of new positions (JavaScript `aggregates/noise`, Rust `aggregates/noise`, Java
/// `Jitter`).
enum Jitter {
    /// `Z` followed by the random digits that fit in `lz` (up to `lr`). The last random digit is never the zero, so a
    /// position never ends with it: a position and the same one ending with zeroes are different strings but equal
    /// positions.
    static func pollute(_ system: NumberSystem, _ z: Digits) -> Digits {
        let count = min(system.lr, max(system.lz - z.length, 0))
        var polluted = z.duplicate()
        polluted.extend(count)
        // From the most significant random digit to the last one
        for n in stride(from: count - 1, through: 0, by: -1) {
            let last = n == 0
            let choices = last ? system.base - 1 : system.base
            // `random() * choices` can round up to `choices` when `random()` is very close to 1
            let digit = min(Int(NoiseRandom.random() * Double(choices)), choices - 1)
            polluted[n] = last ? digit + 1 : digit
        }
        return polluted
    }

    /// The position with this `N` and this deterministic `Z`, polluted. When the random digits don't fit whole the
    /// position is returned inside a collision risk.
    private static func assemble(_ system: NumberSystem, _ n: Digits, _ z: Digits) -> Forged {
        let polluted = pollute(system, z)
        let random = polluted.length - z.length
        let ln = system.ln
        let position = Forging.result(system, ln + polluted.length) {
            Position(
                signature: system.signature,
                n: stride(from: ln - 1, through: 0, by: -1).map { UInt16(truncatingIfNeeded: n[$0]) },
                z: stride(from: polluted.upper, through: polluted.lower, by: -1).map {
                    UInt16(truncatingIfNeeded: polluted[$0])
                }
            )
        }
        if random == system.lr {
            return position
        }
        switch position {
        case .success(let position), .failure(.thresholdReached(let position, _, _)):
            return .failure(.collisionRisk(position, random: random))
        case .failure(let error):
            return .failure(error)
        }
    }

    /// A stacked position (`start`, `next`, `previous`) with its `Z` replaced by the random digits: its `N` doesn't
    /// change, and the zero that ends a stacked position becomes the noise.
    static func jitter(_ system: NumberSystem, _ exact: Forged) -> Forged {
        switch exact {
        case .success(let position), .failure(.thresholdReached(let position, _, _)):
            assemble(system, Digits(position.n), Digits([UInt16]()))
        case .failure(let error):
            .failure(error)
        }
    }

    /// A position between two others that ends with the random digits (the noisy `core`), or `nil` when not even one
    /// random digit fits (the noisy forger then uses the deterministic position).
    ///
    /// The deterministic part `U` is the shortest integer of `width` digits (from `ln`) whose suffixes are all between
    /// both positions: from the ceiling of `previous` to the floor of `next` (excluded). `U` is the middle of that
    /// range, so it is never the start of `next`, and any random digits after it keep the order of the strings.
    static func jitterBetween(_ system: NumberSystem, _ previous: Position, _ next: Position) -> Forged? {
        if let error = Forging.verify(system, previous) ?? Forging.verify(system, next) {
            return .failure(error)
        }
        let (low, high) = previous > next ? (next, previous) : (previous, next)
        let ln = system.ln
        // At least one random digit must fit: `width < lmax`
        for width in ln..<system.lmax {
            let first = Composer.ceil(system.base, low, width)
            let end = Composer.floor(high, width)
            if end.compare(first) <= 0 {
                continue
            }
            var middle = Algorithms.between(system.base, first, end, round: true)
            // Rounded down when the middle is not exact: still before `end`
            if middle.lower < 0 {
                middle.remove(-1)
                middle.lower = 0
            }
            if middle.upper < width - 1 {
                middle.expand(width - 1 - middle.upper)
            }
            // `N` is the first `ln` digits, the deterministic `Z` the rest
            var n = middle.duplicate()
            n.shrink(width - ln)
            var z = middle.duplicate()
            if width > ln {
                for _ in 0..<ln {
                    z.pop()
                }
            } else {
                z = Digits([UInt16]())
            }
            return assemble(system, n, z)
        }
        return nil
    }

    /// Whether the random digits can't fit whole after this position: its length (measured when it was created) is
    /// above `ln + lu`. Always `false` without noise (`lu = lz`).
    static func isCollisionRisk(_ system: NumberSystem, _ position: Position) -> Bool {
        position.measured > system.ln + system.lu
    }
}
