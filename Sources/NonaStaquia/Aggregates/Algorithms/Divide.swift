extension Algorithms {
    /// The integer quotient of a number by `divisor`.
    static func divide(_ base: Int, _ number: Digits, _ divisor: UInt64) -> Digits {
        var quotient = Digits()
        quotient.upper = number.upper
        var remainder: UInt64 = 0
        var n = number.upper
        while n >= 0 {
            // Wrapping like the Rust `u64`, only absurd counts could reach it
            let value = remainder &* UInt64(truncatingIfNeeded: base) &+ UInt64(truncatingIfNeeded: number[n])
            remainder = value % divisor
            quotient[n] = Int(truncatingIfNeeded: value / divisor)
            n -= 1
        }
        quotient.compact()
        return quotient
    }
}
