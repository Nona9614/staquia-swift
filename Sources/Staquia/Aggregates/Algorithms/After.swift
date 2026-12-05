extension Algorithms {
    /// The integer right after `value` (`value + 1`); with `trim` its leading zeroes are removed first.
    static func after(_ base: Int, _ value: Digits, trim: Bool) -> Digits {
        var number = value.duplicate()
        number.update(0, by: 1)
        if trim {
            number.compact()
        }
        number.expand(1)
        resolveOverflow(base, &number)
        if number[number.upper] == 0 {
            number.pop()
        }
        return number
    }
}
