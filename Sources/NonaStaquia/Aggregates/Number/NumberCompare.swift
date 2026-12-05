/// The order of two numbers (Rust `number/compare`), mounted on ``Digits``.
extension Digits {
    /// Compares two numbers aligned by their index `0`, missing digits are zeroes: `-1`, `0` or `1`.
    func compare(_ right: Digits) -> Int {
        let left = self
        let minUpper = min(left.upper, right.upper)
        let maxLower = max(left.lower, right.lower)
        if left.upper != right.upper {
            var n = max(left.upper, right.upper)
            while n > minUpper {
                let l = n <= left.upper ? left[n] : 0
                let r = n <= right.upper ? right[n] : 0
                if l != r {
                    return l < r ? -1 : 1
                }
                n -= 1
            }
        }
        var n = minUpper
        while n >= maxLower {
            let (l, r) = (left[n], right[n])
            if l != r {
                return l < r ? -1 : 1
            }
            n -= 1
        }
        if left.lower != right.lower {
            let lowest = min(left.lower, right.lower)
            var n = maxLower - 1
            while n >= lowest {
                let l = n >= left.lower ? left[n] : 0
                let r = n >= right.lower ? right[n] : 0
                if l != r {
                    return l < r ? -1 : 1
                }
                n -= 1
            }
        }
        return 0
    }
}
