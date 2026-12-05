extension Staquia: ConfigurableNoise {
    /// The random digits at the end of every new position.
    public var noise: Noise {
        system.noise
    }

    /// Whether the new positions are deterministic: the system has no noise, or it was turned off with
    /// ``deterministic()``.
    public var isDeterministic: Bool {
        system.forger == .deterministic
    }

    /// Turns the noise back on after ``deterministic()``.
    public mutating func noisy() {
        system.noisy()
    }

    /// Turns the noise off until ``noisy()``: the new positions are the same on every run.
    public mutating func deterministic() {
        system.deterministic()
    }

    /// Whether the random digits can't fit whole after this position: a position created after it is more likely to
    /// collide. Always `false` without noise.
    public func isCollisionRisk(_ position: Position) -> Bool {
        Jitter.isCollisionRisk(system, position)
    }

    /// Seeds the noise generator of the process, so the random digits are the same on every run with the same seed
    /// (the JavaScript `noiseSeed` gives the same digits).
    ///
    /// You never need it in an app: the generator is seeded from the operating system. Never give every client the
    /// same seed (a constant or the clock), or they all draw the same digits and collide again. In tests prefer
    /// ``withNoiseSeed(_:_:)``, which doesn't change the generator other tests use.
    public static func noiseSeed(_ seed: UInt64) {
        NoiseRandom.shared.seed(seed)
    }

    /// Runs `operation` with its own noise generator seeded with `seed`: the random digits it draws are the same on
    /// every run, and the generator of the process (and of other tasks) is not touched.
    ///
    /// ```swift
    /// let system = try Staquia(zero: "!", first: "a", last: "z", ln: 5, lz: 15, threshold: 0.15, noise: .low)
    /// let start = try Staquia.withNoiseSeed(0) { try system.start() }  // "mmmmmw", as in JavaScript
    /// ```
    public static func withNoiseSeed<T>(_ seed: UInt64, _ operation: () throws -> T) rethrows -> T {
        try NoiseRandom.$scoped.withValue(NoiseRandom.State(seed: seed), operation: operation)
    }
}
