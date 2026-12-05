/// The forger without noise: the functions of ``Forging`` (JavaScript `entities/deterministic-forger`).
struct DeterministicForger: SystemForger {
    func start(_ system: NumberSystem) -> Forged {
        Forging.start(system)
    }

    func next(_ system: NumberSystem, _ reference: Position) -> Forged {
        Forging.next(system, reference)
    }

    func previous(_ system: NumberSystem, _ reference: Position) -> Forged {
        Forging.previous(system, reference)
    }

    func core(_ system: NumberSystem, _ previous: Position, _ next: Position) -> Forged {
        Forging.core(system, previous, next)
    }
}
