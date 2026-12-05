extension Algorithms {
    /// The shortest fraction between two numbers aligned by their most significant digit (the room of `Z`).
    static func diverge(_ base: Int, _ value1: Digits, _ value2: Digits) -> Digits {
        var before = value1.duplicate()
        var after = value2.duplicate()
        var repeated = Digits()
        compactNumbers(&before, &after, &repeated, mode: .diverge)
        let middle = half(base, before, after, round: true)
        var value = clean(middle, before, after)
        value.stack(repeated)
        return value
    }
}
