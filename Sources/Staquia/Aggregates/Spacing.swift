/// Plans many positions at once (JavaScript `aggregates/spacer`, Rust `aggregates/spacer`): spreading positions
/// between two others and checking the room to stack them.
enum Spacing {
    /// Verifies that `count` positions can be stacked from `start` with `next`, without creating them: the last one is
    /// `start + (count - 1)` in `N`, one addition of `ln` digits. Returns the edge error the last `next` would give
    /// when they don't fit.
    static func stackRoom(_ system: NumberSystem, _ count: Int) -> PositionError? {
        let base = UInt64(system.base)
        let middle = UInt64(Lexicon.code(system, Lexicon.middle(system)) ?? 0)
        var remaining = UInt64(max(count - 1, 0))
        var carry: UInt64 = 0
        for _ in 0..<system.ln {
            let digit = middle + remaining % base + carry
            carry = digit / base
            remaining /= base
        }
        if carry == 0 && remaining == 0 {
            return nil
        }
        // `next` stops at the last value of `N`: every digit is `last`
        let edge = Position(signature: system.signature, n: repeatElement(UInt16(base - 1), count: system.ln), z: [0])
            .measured(as: system.ln)
        return .edgeReached(edge, direction: .next)
    }

    /// `count` positions spread evenly between `left` and `right`, as short as possible but never longer than `ln + 2`
    /// digits (nor reaching the threshold); `nil` if they don't fit in that length.
    ///
    /// Each length `width` is tried from `ln + 1`: `left` is read rounded down and `right` rounded up (``Composer``),
    /// and the gap between them is divided in `count + 1` equal steps. The zeroes at the end of `Z` are removed, keeping
    /// one digit. Every language does the same, so they create the same positions.
    static func spread(_ system: NumberSystem, _ left: Position, _ right: Position, _ count: Int) -> [Position]? {
        guard count >= 0 else { return nil }
        let ln = system.ln
        let limit = min(ln + 2, max(system.lthreshold - 1, 0), system.lmax)
        for width in stride(from: ln + 1, through: limit, by: 1) {
            let low = Composer.floor(left, width)
            let high = Composer.ceil(system.base, right, width)
            let (gap, _) = Algorithms.substract(system.base, high, low)
            let step = Algorithms.divide(system.base, gap, UInt64(count) + 1)
            if step.isZero {
                continue
            }
            var current = low
            var positions: [Position] = []
            positions.reserveCapacity(count)
            for _ in 0..<count {
                current = Algorithms.add(system.base, current, step)
                var number = current.duplicate()
                // The zeroes at the end of `Z`, keeping one digit
                while number.upper > ln && number[0] == 0 {
                    number.shrink(1)
                }
                guard case .success(let position) = Forging.compose(system, number) else {
                    return nil
                }
                positions.append(position)
            }
            return positions
        }
        return nil
    }
}
