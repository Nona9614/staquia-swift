extension Algorithms {
    /// The middle of two aligned numbers with one fractional digit, rounded up when `round` and the gap allows it.
    static func half(_ base: Int, _ before: Digits, _ after: Digits, round: Bool) -> Digits {
        var value = Digits()
        value.lower = -1
        value.upper = before.upper
        // The JavaScript version works with halves (`x.5`), these are doubled to stay integers
        var trailing2 = 0
        var i = value.upper
        while i >= value.lower {
            let q2 = after[i] + before[i] + trailing2
            let m2 = ((q2 % 2) + 2) % 2
            value[i] = (q2 - m2) / 2
            trailing2 = m2 * base
            i -= 1
        }
        let hasDecimals = value[-1] != 0
        let (substraction, negative) = substract(base, after, before)
        let roundable = !negative && !(substraction.upper == 0 && substraction[0] < 3)
        if !hasDecimals {
            value.remove(-1)
            value.lower = 0
        }
        if hasDecimals && round && roundable {
            value.remove(-1)
            value.lower = 0
            value.update(0, by: 1)
        }
        resolveOverflow(base, &value)
        return value
    }
}
