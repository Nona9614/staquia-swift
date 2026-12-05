/// A position or why it could not be created: what the aggregates return (the Rust `Result<Position,
/// PositionError>`). The public methods of ``Staquia`` throw the error instead.
typealias Forged = Result<Position, PositionError>

/// The contract of the forgers of a system (JavaScript `interfaces/forger`): the same for the deterministic and the
/// noisy forger.
protocol SystemForger {
    /// The first position of a list.
    func start(_ system: NumberSystem) -> Forged
    /// The position right after another.
    func next(_ system: NumberSystem, _ reference: Position) -> Forged
    /// The position right before another.
    func previous(_ system: NumberSystem, _ reference: Position) -> Forged
    /// A position between two others.
    func core(_ system: NumberSystem, _ previous: Position, _ next: Position) -> Forged
}
