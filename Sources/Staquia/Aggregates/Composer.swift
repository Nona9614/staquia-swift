/// Reads positions as numbers of a given width (JavaScript `aggregates/composer`, Rust `aggregates/composer`).
enum Composer {
    /// Every digit of the position as an integer, the last digit at the index `0`.
    static func raw(_ position: Position) -> Digits {
        Digits(position.digits)
    }

    /// The position as an integer of `width` digits, rounded down: zeroes added at the end, or digits dropped.
    static func floor(_ position: Position, _ width: Int) -> Digits {
        let length = position.count
        var number = raw(position)
        if width >= length {
            number.extend(width - length)
        } else {
            number.shrink(length - width)
        }
        return number
    }

    /// The position as an integer of `width` digits, rounded up: the floor plus one when a dropped digit isn't zero.
    static func ceil(_ base: Int, _ position: Position, _ width: Int) -> Digits {
        let number = Self.floor(position, width)
        let length = position.count
        if width >= length {
            return number
        }
        // The floor scaled back to the whole position: equal when every dropped digit is a zero
        var scaled = number.duplicate()
        scaled.extend(length - width)
        return scaled.compare(raw(position)) == 0 ? number : Algorithms.after(base, number, trim: false)
    }
}
