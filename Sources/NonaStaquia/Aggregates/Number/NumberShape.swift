/// The shape of a number (JavaScript `aggregates/number`, Rust `number/shape`), mounted on ``Digits``.
extension Digits {
    /// Removes the most significant digit.
    mutating func pop() {
        remove(upper)
        upper -= 1
    }

    /// Removes the zeroes at the left; a number of only zeroes becomes the single digit `0`.
    mutating func compact() {
        var top = upper
        var n = upper
        while n >= lower {
            guard self[n] == 0 else { break }
            remove(n)
            top -= 1
            n -= 1
        }
        if top < 0 {
            lower = 0
            top = 0
            self[0] = 0
        }
        upper = top
    }

    /// Adds `size` zeroes at the left.
    mutating func expand(_ size: Int) {
        let top = upper
        upper = top + size
        for i in stride(from: top + 1, to: size + top + 1, by: 1) {
            self[i] = 0
        }
    }

    /// Shifts the digits from the index `0` by `size` and fills the gap with zeroes.
    mutating func extend(_ size: Int) {
        let top = upper
        upper = size + top
        for n in stride(from: top, through: 0, by: -1) {
            self[n + size] = self[n]
        }
        for n in stride(from: 0, to: size, by: 1) {
            self[n] = 0
        }
    }

    /// Writes the digits of `other` at the left of this number.
    mutating func stack(_ other: Digits) {
        var top = upper
        for i in stride(from: other.lower, through: other.upper, by: 1) {
            top += 1
            self[top] = other[i]
        }
        upper = top
    }

    /// Removes the `size` least significant digits, the opposite of `extend`.
    mutating func shrink(_ size: Int) {
        guard size > 0 else { return }
        let top = upper
        for n in stride(from: lower, through: top - size, by: 1) {
            self[n] = self[n + size]
        }
        for n in stride(from: max(top - size + 1, lower), through: top, by: 1) {
            remove(n)
        }
        upper = max(top - size, lower)
    }

    /// The number of digits between both bounds, `0` for an empty number.
    var length: Int {
        max(upper - lower + 1, 0)
    }

    /// Whether the number is the single digit zero.
    var isZero: Bool {
        upper == 0 && lower == 0 && self[0] == 0
    }
}
