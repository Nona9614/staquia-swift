extension Staquia: OverflowVerifier {
    /// Whether the position is longer than the maximum length of the system.
    public func hasOverflow(_ position: Position) -> Bool {
        Verifier.hasOverflow(system, position)
    }

    /// Whether the position reached the threshold: valid, but the list should be spaced again soon.
    public func isThresholdReached(_ position: Position) -> Bool {
        Verifier.isThresholdReached(system, position)
    }

    /// Whether this system (or one with the same configuration) created the position.
    public func owns(_ position: Position) -> Bool {
        Verifier.owns(system, position)
    }
}
