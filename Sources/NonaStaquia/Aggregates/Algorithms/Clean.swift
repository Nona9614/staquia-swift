extension Algorithms {
    /// Removes the least significant digits of `value` that are not needed to keep it between `before` and `after`.
    static func clean(_ value: Digits, _ before: Digits, _ after: Digits) -> Digits {
        var n = value.upper
        let br = value.lower - 1
        var beforeIndex = br
        var afterIndex = br
        while beforeIndex == br && afterIndex == br && n >= value.lower {
            let (b, v, a) = (before[n], value[n], after[n])
            if b < v {
                beforeIndex = n
            }
            if v < a {
                afterIndex = n
            }
            if beforeIndex != br || afterIndex != br {
                break
            }
            n -= 1
        }
        if beforeIndex == br && afterIndex == br {
            return value
        }
        if afterIndex == br {
            while afterIndex == br && n >= value.lower {
                if value[n] < after[n] {
                    afterIndex = n
                    break
                }
                n -= 1
            }
            if afterIndex == br {
                return value
            }
        } else {
            while beforeIndex == br && n >= value.lower {
                if before[n] < value[n] {
                    beforeIndex = n
                    break
                }
                n -= 1
            }
            if beforeIndex == br {
                return value
            }
        }
        var number = Digits()
        number.upper = value.upper - n + value.lower
        number.lower = value.lower
        var i = value.upper
        while i >= n {
            number[i - n + value.lower] = value[i]
            i -= 1
        }
        return number
    }
}
