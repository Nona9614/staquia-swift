@testable import NonaStaquia

/// Numbers written with the alphabet: `!` is `0`, `a` is `1` and `z` is `26` (a base 27 system). The Swift version
/// of the JavaScript `AlphabeticalDigits` mock and the test support of the other languages.
enum AlphabetDigits {
    static let base = 27

    /// The number written with these letters, the most significant first.
    static func alpha(_ letters: String) -> Digits {
        Digits(letters.unicodeScalars.map { $0 == "!" ? 0 : UInt16($0.value - 96) })
    }

    /// The letters of a number from its upper to its lower bound.
    static func text(_ number: Digits) -> String {
        var letters = ""
        for i in stride(from: number.upper, through: number.lower, by: -1) {
            let digit = number[i]
            letters.unicodeScalars.append(digit == 0 ? "!" : Unicode.Scalar(UInt8(digit + 96)))
        }
        return letters
    }

    /// The number with these digits by index; its bounds are the lowest and the highest index.
    static func fromMap(_ digits: [Int: Int]) -> Digits {
        var number = Digits()
        for (key, value) in digits {
            number[key] = value
        }
        number.lower = digits.keys.min() ?? 0
        number.upper = digits.keys.max() ?? 0
        return number
    }

    /// The digits of a number by index, from its lower to its upper bound.
    static func toMap(_ number: Digits) -> [Int: Int] {
        Dictionary(uniqueKeysWithValues: stride(from: number.lower, through: number.upper, by: 1).map { ($0, number[$0]) })
    }

    /// The bounds and the letters of a number: `"lower,upper,letters"`.
    static func shape(_ number: Digits) -> String {
        "\(number.lower),\(number.upper),\(text(number))"
    }
}
