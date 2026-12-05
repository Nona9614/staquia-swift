/// Creates the positions of a system without noise (JavaScript `aggregates/forger`, Rust `aggregates/forger`, Java
/// `Forging`).
enum Forging {
    /// The `N` section of a position as a number.
    private static func n(_ position: Position) -> Digits {
        Digits(position.n)
    }

    /// A position of the system with this measured length: an overflow above `lmax`, a threshold warning from `lϰ`
    /// (JavaScript `results/position-result`).
    static func result(_ system: NumberSystem, _ length: Int, _ position: () -> Position) -> Forged {
        let position = position().measured(as: length)
        if length > system.lmax {
            return .failure(.overflow(position.truncated(system.lmax + 1), length: length, limit: system.lmax))
        }
        if length >= system.lthreshold {
            return .failure(.thresholdReached(position, length: length, threshold: system.lthreshold))
        }
        return .success(position)
    }

    /// Positions of another system have different digits (JavaScript `isForeign`).
    static func verify(_ system: NumberSystem, _ position: Position) -> PositionError? {
        position.signature == system.signature ? nil : .systemMismatch(position)
    }

    /// Creates a position from a number of the algorithms (JavaScript `from`).
    static func compose(_ system: NumberSystem, _ number: Digits) -> Forged {
        let length = max(number.upper - number.lower + 1, 0)
        let ln = system.ln
        var n = Digits()
        n.upper = ln - 1
        var z = Digits()
        if length > ln {
            let offset = number.upper - n.upper
            for i in stride(from: ln - 1, through: 0, by: -1) {
                n[i] = number[i + offset]
            }
            let remaining = offset - number.lower
            z.upper = remaining - 1
            for k in stride(from: 0, to: remaining, by: 1) {
                z[remaining - 1 - k] = number[offset - 1 - k]
            }
        } else if length == ln {
            for i in stride(from: number.upper, through: number.lower, by: -1) {
                n[i] = number[i]
            }
        } else {
            let offset = ln - length
            for i in stride(from: ln - 1, through: offset, by: -1) {
                n[i] = number[i - offset]
            }
        }
        return result(system, length) { position(system, n, z) }
    }

    /// The position with the `ln` digits of `n` and the digits of `z` (from `upper` down to `lower`).
    static func position(_ system: NumberSystem, _ n: Digits, _ z: Digits) -> Position {
        Position(
            signature: system.signature,
            n: n.codes(from: system.ln - 1, through: 0),
            z: z.codes(from: z.upper, through: z.lower)
        )
    }

    /// Creates a position from its digits (`N` followed by `Z`, the most significant first).
    static func fromDigits(_ system: NumberSystem, _ digits: [UInt16]) -> Forged {
        if let index = digits.firstIndex(where: { Int($0) >= system.base }) {
            return .failure(.invalidCharacter(system.signature.character(digits[index]), index: index))
        }
        if digits.count > system.lmax {
            let position = Position(signature: system.signature, n: digits.prefix(system.ln), z: digits.dropFirst(system.ln))
                .measured(as: digits.count)
            return .failure(.overflow(position.truncated(system.lmax + 1), length: digits.count, limit: system.lmax))
        }
        return compose(system, Digits(digits))
    }

    /// Creates a position from its string, checking that every character is a digit of the system.
    static func forge(_ system: NumberSystem, _ string: String) -> Forged {
        var codes: [UInt16] = []
        for (index, character) in string.unicodeScalars.enumerated() {
            guard let code = Lexicon.code(system, character) else {
                return .failure(.invalidCharacter(character, index: index))
            }
            codes.append(code)
        }
        let ln = system.ln
        return result(system, codes.count) {
            if codes.count > ln {
                return Position(signature: system.signature, n: codes.prefix(ln), z: codes.dropFirst(ln))
            }
            // `N` is completed with zeroes to the right, `Z` is a single zero
            let n = codes + Array(repeating: 0, count: ln - codes.count)
            return Position(signature: system.signature, n: n, z: [0])
        }
    }

    /// The first position of a list: the middle digit repeated in the whole `N`.
    static func start(_ system: NumberSystem) -> Forged {
        let middle = Lexicon.code(system, Lexicon.middle(system)) ?? 0
        return result(system, system.ln) {
            Position(signature: system.signature, n: repeatElement(middle, count: system.ln), z: [0])
        }
    }

    /// The position right after another: `N + 1`.
    static func next(_ system: NumberSystem, _ reference: Position) -> Forged {
        if let error = verify(system, reference) {
            return .failure(error)
        }
        // `N` has a fixed size, so its leading zeroes must be kept (no trim)
        let after = Algorithms.after(system.base, n(reference), trim: false)
        // A carry beyond the fixed `N` size means `N` was already the last value
        if after.upper >= system.ln {
            return .failure(.edgeReached(reference, direction: .next))
        }
        return compose(system, after)
    }

    /// The position right before another: `N - 1`.
    static func previous(_ system: NumberSystem, _ reference: Position) -> Forged {
        if let error = verify(system, reference) {
            return .failure(error)
        }
        if reference.n.allSatisfy({ $0 == 0 }) {
            return .failure(.edgeReached(reference, direction: .previous))
        }
        return compose(system, Algorithms.before(system.base, n(reference), trim: false))
    }

    /// A position between two others, in either order: the room of `N` first, then `Z`.
    static func core(_ system: NumberSystem, _ previous: Position, _ next: Position) -> Forged {
        if let error = verify(system, previous) ?? verify(system, next) {
            return .failure(error)
        }
        let (low, high) = previous > next ? (next, previous) : (previous, next)
        // Not enough room in `N` (a difference below 2): use the `Z` section
        let (difference, _) = Algorithms.substract(system.base, n(low), n(high))
        let number = difference.upper == 0 && difference[0] < 2
            ? Algorithms.diverge(system.base, Composer.raw(low), Composer.raw(high))
            : Algorithms.between(system.base, n(low), n(high), round: true)
        return compose(system, number)
    }
}
