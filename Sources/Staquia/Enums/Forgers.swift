/// The forger in use by a system: a `switch` dispatches to ``DeterministicForger`` or ``NoisyForger`` (Rust
/// `enums/forgers`), so a system stays plain data without an existential.
enum Forgers: Sendable, Hashable, SystemForger {
    case deterministic
    case noisy

    func start(_ system: NumberSystem) -> Forged {
        switch self {
        case .deterministic: DeterministicForger().start(system)
        case .noisy: NoisyForger().start(system)
        }
    }

    func next(_ system: NumberSystem, _ reference: Position) -> Forged {
        switch self {
        case .deterministic: DeterministicForger().next(system, reference)
        case .noisy: NoisyForger().next(system, reference)
        }
    }

    func previous(_ system: NumberSystem, _ reference: Position) -> Forged {
        switch self {
        case .deterministic: DeterministicForger().previous(system, reference)
        case .noisy: NoisyForger().previous(system, reference)
        }
    }

    func core(_ system: NumberSystem, _ previous: Position, _ next: Position) -> Forged {
        switch self {
        case .deterministic: DeterministicForger().core(system, previous, next)
        case .noisy: NoisyForger().core(system, previous, next)
        }
    }
}
