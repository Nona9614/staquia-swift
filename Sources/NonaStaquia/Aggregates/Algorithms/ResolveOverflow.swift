extension Algorithms {
    /// Carries every digit that reached the base to the next one.
    static func resolveOverflow(_ base: Int, _ number: inout Digits) {
        var n = number.lower
        while n <= number.upper {
            if number[n] >= base {
                number.update(n, by: -base)
                number.update(n + 1, by: 1)
            }
            n += 1
        }
    }
}
