/// Checks the length of a position against the limits of its system (JavaScript `IOverflowVerifier`, Rust
/// `OverflowVerifier`). ``Staquia`` conforms to it.
public protocol OverflowVerifier {
    /// Whether the position is longer than the maximum length of the system.
    func hasOverflow(_ position: Position) -> Bool
    /// Whether the position reached the threshold: valid, but the list should be spaced again soon.
    func isThresholdReached(_ position: Position) -> Bool
}
