/// The characters of a system and their digits (JavaScript `aggregates/lexicon`, Rust `aggregates/lexicon`).
enum Lexicon {
    /// The middle digit of the system, the digit of every `N` character of `start`: `ceil((first + last - 1) / 2)`.
    static func middle(_ system: NumberSystem) -> Unicode.Scalar {
        let signature = system.signature
        if signature.set != nil {
            // The middle digit of `1...base - 1`, the same digit the range formula gives
            return signature.character(UInt16(divCeil(system.base - 1, 2)))
        }
        let middle = divCeil(Int(signature.last.value) + Int(signature.first.value) - 1, 2)
        // `first...last` has no surrogates, so the middle is a character
        return Unicode.Scalar(UInt32(middle)) ?? signature.first
    }

    /// The digit of a character, `nil` when it is not a digit of the system.
    static func code(_ system: NumberSystem, _ character: Unicode.Scalar) -> UInt16? {
        let signature = system.signature
        if let set = signature.set {
            return digit(in: set, character)
        }
        if character == signature.zero {
            return 0
        }
        if character >= signature.first && character <= signature.last {
            return UInt16(character.value - signature.first.value + 1)
        }
        return nil
    }

    /// The character of a digit, `U+FFFD` for a digit outside the system.
    static func character(_ signature: Signature, _ digit: UInt16) -> Unicode.Scalar {
        if let set = signature.set {
            return Int(digit) < set.count ? set[Int(digit)] : "\u{FFFD}"
        }
        if digit == 0 {
            return signature.zero
        }
        // Systems never include the surrogates, so every digit is a valid scalar
        return Unicode.Scalar(signature.first.value + UInt32(digit) - 1) ?? "\u{FFFD}"
    }

    /// The index of a character in a set: sorted by their code, so a binary search finds it.
    private static func digit(in set: [Unicode.Scalar], _ character: Unicode.Scalar) -> UInt16? {
        var (low, high) = (0, set.count - 1)
        while low <= high {
            let middle = (low + high) / 2
            if set[middle] == character {
                return UInt16(middle)
            }
            if set[middle] < character {
                low = middle + 1
            } else {
                high = middle - 1
            }
        }
        return nil
    }

    private static func divCeil(_ value: Int, _ divisor: Int) -> Int {
        (value + divisor - 1) / divisor
    }
}
