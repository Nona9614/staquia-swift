/// Checks positions against the limits of their system (JavaScript overflow verifiers, Rust `aggregates/verifier`).
enum Verifier {
    /// Whether the position is longer than the maximum length of the system.
    static func hasOverflow(_ system: NumberSystem, _ position: Position) -> Bool {
        position.measured > system.lmax
    }

    /// Whether the position reached the threshold length of the system.
    static func isThresholdReached(_ system: NumberSystem, _ position: Position) -> Bool {
        position.measured >= system.lthreshold
    }

    /// Whether the system created the position (or one with the same configuration).
    static func owns(_ system: NumberSystem, _ position: Position) -> Bool {
        position.signature == system.signature
    }
}
