/// Plans the positions of many items at once (JavaScript `ISpacer`, Rust `Spacer`). ``Staquia`` conforms to it.
public protocol Spacer {
    /// `count` positions spread evenly between `left` and `right`, at most 2 digits longer than `N`; `nil` if they
    /// don't fit. Deterministic.
    func spread(_ left: Position, _ right: Position, count: Int) -> [Position]?
    /// Checks that `count` positions fit stacked from ``Forger/start()``, without creating them; throws the
    /// ``PositionError/edgeReached(_:direction:)`` the last `next` would throw when they don't.
    func stackRoom(_ count: Int) throws(PositionError)
}
