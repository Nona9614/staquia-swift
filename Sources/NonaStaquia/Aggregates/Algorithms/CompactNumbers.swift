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
        // The common digits, from the most significant
        var codes: [Int] = []
        var index = number1.upper
        while index > -1 {
            let (code1, code2) = (number1[index], number2[index])
            guard code1 == code2 else { break }
            number1.pop()
            number2.pop()
            codes.append(code1)
            index -= 1
        }
        repeated.upper = codes.count - 1
        var ix = repeated.upper
        for code in codes {
            repeated[ix] = code
            ix -= 1
        }
    }
}
