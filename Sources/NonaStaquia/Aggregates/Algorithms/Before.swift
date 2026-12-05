extension Algorithms {
    /// The integer right before `value` (`value - 1`); with `trim` its leading zeroes are removed first.
    static func before(_ base: Int, _ value: Digits, trim: Bool) -> Digits {
        var number = value.duplicate()
        number.update(0, by: -1)
        if trim {
            number.compact()
        }
        number.expand(1)
        var n = number.lower
        while n <= number.upper {
            guard number[n] < 0 else { break }
            number.update(n, by: base)
            number.update(n + 1, by: -1)
            n += 1
        }
        if number[number.upper] <= 0 {
            number.pop()
        }
        return number
    }
}
