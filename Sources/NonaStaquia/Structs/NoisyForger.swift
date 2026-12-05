/// The forger with noise: the functions of ``Forging`` with the random digits of ``Jitter`` (JavaScript
/// `entities/noisy-forger`).
struct NoisyForger: SystemForger {
    func start(_ system: NumberSystem) -> Forged {
        Jitter.jitter(system, Forging.start(system))
    }

    func next(_ system: NumberSystem, _ reference: Position) -> Forged {
        Jitter.jitter(system, Forging.next(system, reference))
    }

    func previous(_ system: NumberSystem, _ reference: Position) -> Forged {
        Jitter.jitter(system, Forging.previous(system, reference))
    }

    func core(_ system: NumberSystem, _ previous: Position, _ next: Position) -> Forged {
        if let noisy = Jitter.jitterBetween(system, previous, next) {
            return noisy
        }
        // Not even one random digit fits: the deterministic position, as a collision risk
        switch Forging.core(system, previous, next) {
        case .success(let position), .failure(.thresholdReached(let position, _, _)):
            return .failure(.collisionRisk(position, random: 0))
        case .failure(let error):
            return .failure(error)
        }
    }
}
