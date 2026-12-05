extension Algorithms {
    /// The sum of two integers.
    static func add(_ base: Int, _ left: Digits, _ right: Digits) -> Digits {
        var sum = Digits()
        let upper = max(left.upper, right.upper)
        var carry = 0
        for n in stride(from: 0, through: upper, by: 1) {
            let digit = left[n] + right[n] + carry
            carry = digit >= base ? 1 : 0
            sum[n] = digit - carry * base
        }
        sum.upper = upper
        if carry != 0 {
            sum.upper += 1
            sum[sum.upper] = carry
        }
        return sum
    }
}
