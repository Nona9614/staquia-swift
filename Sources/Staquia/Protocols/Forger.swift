/// Creates and reads positions (JavaScript `IForger`, Rust `Forger`). ``Staquia`` conforms to it; write your code
/// against it to swap the system (a fake in your tests, a wrapper that logs or counts).
///
/// ```swift
/// func between(_ forger: some Forger, _ before: Position, _ after: Position) throws(PositionError) -> String {
///     try forger.core(before, after).description
/// }
/// ```
public protocol Forger {
    /// The first position of a list: the middle digit repeated in the whole `N`.
    func start() throws(PositionError) -> Position
    /// The position right after another: `N + 1`, so stacking never makes positions longer.
    func next(_ reference: Position) throws(PositionError) -> Position
    /// The position right before another: `N - 1`.
    func previous(_ reference: Position) throws(PositionError) -> Position
    /// A position between two others, in either order.
    func core(_ previous: Position, _ next: Position) throws(PositionError) -> Position
    /// The position of a string, checking that every character is a digit of the system.
    func forge(_ string: String) throws(PositionError) -> Position
    /// The position of its digits, `N` followed by `Z`, the most significant first.
    func fromDigits(_ digits: [UInt16]) throws(PositionError) -> Position
}
