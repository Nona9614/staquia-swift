extension Staquia: Spacer {
    /// `count` positions spread evenly between `left` and `right`, as short as possible but never more than 2 digits
    /// longer than `N` (nor reaching the threshold); `nil` if they don't fit. Deterministic.
    public func spread(_ left: Position, _ right: Position, count: Int) -> [Position]? {
        Spacing.spread(system, left, right, count)
    }

    /// Checks that `count` positions fit stacked from ``start()``, without creating them; throws the
    /// ``PositionError/edgeReached(_:direction:)`` the last ``next(_:)`` would throw when they don't.
    public func stackRoom(_ count: Int) throws(PositionError) {
        if let error = Spacing.stackRoom(system, count) {
            throw error
        }
    }
}
