extension Algorithms {
    /// Aligns two numbers (by `mode`), puts the smaller first and moves their common most significant digits to
    /// `repeated`.
    static func compactNumbers(_ number1: inout Digits, _ number2: inout Digits, _ repeated: inout Digits, mode: HalfMode) {
        let diff = number1.upper - number2.upper
        switch mode {
        case .between:
            if diff < 0 {
                number1.expand(-diff)
            } else if diff > 0 {
                number2.expand(diff)
            }
        case .diverge:
            if diff < 0 {
                number1.extend(-diff)
            } else if diff > 0 {
                number2.extend(diff)
            }
        }
        if number1.compare(number2) > 0 {
            let temp = number1.duplicate()
            number1 = number2
            number2 = temp
        }
        // The common digits, from the most significant: counted first so they go straight into `repeated`
        var count = 0
        while number1.upper - count > -1 && number1[number1.upper - count] == number2[number1.upper - count] {
            count += 1
        }
        repeated.upper = count - 1
        for ix in stride(from: count - 1, through: 0, by: -1) {
            repeated[ix] = number1[number1.upper]
            number1.pop()
            number2.pop()
        }
    }
}
