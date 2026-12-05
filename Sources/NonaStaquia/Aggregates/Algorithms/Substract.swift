extension Algorithms {
    /// The absolute difference `left - right` and whether it was negative.
    static func substract(_ base: Int, _ left: Digits, _ right: Digits) -> (Digits, negative: Bool) {
        var result = Digits()
        var negative = false
        var left = left.duplicate()
        var x = right.lower
        while x <= right.upper {
            var value = left[x] - right[x]
            if value < 0 {
                left.update(x + 1, by: -1)
                value += base
            }
            result[x] = value
            x += 1
        }
        result.upper = x - 1
        if left[x] == -1 {
            result.upper = x
            negative = true
            // The complement: `base^x - result`
            var restore = Digits()
            restore[x] = 1
            for i in stride(from: 0, through: x, by: 1) {
                var value = restore[i] - result[i]
                if value < 0 {
                    restore.update(i + 1, by: -1)
                    value += base
                }
                result[i] = value
            }
        }
        result.compact()
        return (result, negative)
    }
}
