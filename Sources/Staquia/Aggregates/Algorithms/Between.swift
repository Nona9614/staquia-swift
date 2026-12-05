extension Algorithms {
    /// The integer in the middle of two integers, rounded up when `round` and the gap allows it.
    static func between(_ base: Int, _ before: Digits, _ after: Digits, round: Bool) -> Digits {
        var before = before.duplicate()
        var after = after.duplicate()
        var repeated = Digits()
        compactNumbers(&before, &after, &repeated, mode: .between)
        var value = half(base, before, after, round: round)
        value.stack(repeated)
        return value
    }
}
