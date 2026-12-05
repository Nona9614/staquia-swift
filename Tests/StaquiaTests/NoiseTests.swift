@testable import Staquia
import Testing

/// The noisy positions of a system: levels, seeds and switching the noise. The port of the JavaScript `noise.spec.ts`
/// through the Rust, Python, C# and Java tests. Every seeded test runs in ``Staquia/withNoiseSeed(_:_:)``, so the
/// tests that run in parallel never share a generator.
@Suite struct NoiseTests {
    private func alphabet(_ noise: Noise) -> Staquia {
        var options = Staquia.Options.alphabet
        options.noise = noise
        return try! Staquia(options)
    }

    private func texts(_ positions: Position...) -> [String] {
        positions.map(\.description)
    }

    private func seededPositions() throws -> [String] {
        let system = alphabet(.high)
        let start = try system.start()
        let following = try system.next(start)
        return texts(start, following, try system.core(start, following))
    }

    @Test("noise_off: Should create the same positions as before without noise")
    func off() throws {
        let system = alphabet(.off)
        let start = try system.start()
        let following = try system.next(start)
        #expect(texts(start, following, try system.core(start, following)) == ["mmmmm!", "mmmmn!", "mmmmmn"])
        #expect(system.isDeterministic)
    }

    @Test("noise_stack: Should end the stacked positions with the random digits")
    func stack() throws {
        // SplitMix64 from the seed 0 draws 0.8833..., 0.4315... and 0.0264...: the last random digit is 1 + floor(x * 26)
        try Staquia.withNoiseSeed(0) {
            let low = alphabet(.low)
            let start = try low.start()
            #expect(start.description == "mmmmmw")
            #expect(try low.next(start).description == "mmmmnl")
            #expect(try low.previous(start).description == "mmmmla")
        }
        // The first random digit is floor(x * 27) and can be the zero, only the last one can't
        let high = try Staquia.withNoiseSeed(0) { try alphabet(.high).start() }
        #expect(high.description == "mmmmmwl")
    }

    @Test("noise_seed_repeats: Should repeat the same positions with the same seed")
    func seedRepeats() throws {
        let first = try Staquia.withNoiseSeed(42, seededPositions)
        #expect(try Staquia.withNoiseSeed(42, seededPositions) == first)
        #expect(try Staquia.withNoiseSeed(43, seededPositions) != first)
    }

    @Test("noise_shared_seed: Should start the sequence again when a generator is seeded")
    func sharedSeed() {
        // `noiseSeed` seeds the shared generator, which the presets of other tests draw from in parallel: the same
        // seeding is checked on a generator of its own
        let state = NoiseRandom.State(seed: 99)
        state.seed(0)
        let first = state.next()
        state.seed(0)
        #expect(state.next() == first)
        #expect((0.8833..<0.8834).contains(first))
        Staquia.noiseSeed(0)
    }

    @Test("noise_tasks_differ: Should give every task its own digits")
    func tasksDiffer() async throws {
        let draws = await withTaskGroup(of: [String].self) { group in
            for seed in [1, 2] as [UInt64] {
                group.addTask {
                    Staquia.withNoiseSeed(seed) {
                        let system = self.alphabet(.high)
                        return (0..<8).map { _ in (try? system.start())?.description ?? "" }
                    }
                }
            }
            return await group.reduce(into: [[String]]()) { $0.append($1) }
        }
        #expect(draws.count == 2)
        #expect(draws[0] != draws[1])
    }

    @Test("noise_keeps_n: Should only add the random digits to Z: N is the exact one")
    func keepsN() throws {
        try Staquia.withNoiseSeed(12) {
            let exact = alphabet(.off)
            let noisy = alphabet(.high)
            var reference = try exact.start()
            for _ in 0..<20 {
                let position = try noisy.next(reference)
                let expected = try exact.next(reference)
                #expect(position.n == expected.n)
                #expect(position.count == 7)
                reference = expected
            }
        }
    }

    @Test("noise_switch: Should switch the noise off and on again, without changing the system")
    func switchNoise() throws {
        try Staquia.withNoiseSeed(0) {
            let system = alphabet(.high)
            var exact = system
            exact.deterministic()
            let deterministic = try exact.start()
            #expect(deterministic.description == "mmmmm!")
            #expect(exact.isDeterministic)
            #expect(!system.isDeterministic)
            #expect(system == exact)
            exact.noisy()
            let noisy = try exact.start()
            #expect(noisy.description == "mmmmmwl")
            // Without noise, noisy changes nothing
            var off = alphabet(.off)
            off.noisy()
            #expect(off.isDeterministic)
        }
    }

    @Test("collision_risk: Should return the position as a collision risk when the random digits don't fit whole")
    func collisionRisk() throws {
        // ln = 2, lz = 4 with high noise: lu = 2, the random digits stop fitting whole when a gap is narrowed enough
        try Staquia.withNoiseSeed(7) {
            let system = try Staquia(zero: "!", first: "a", last: "z", ln: 2, lz: 4, threshold: 0, noise: .high)
            let left = try system.start()
            var right = try system.next(left)
            var risk: (position: Position, random: Int)?
            for _ in 0..<50 where risk == nil {
                switch Result(catching: { () throws(PositionError) in try system.core(left, right) }) {
                case .success(let position):
                    right = position
                case .failure(.collisionRisk(let position, let random)):
                    risk = (position, random)
                case .failure(let error):
                    if let position = error.position {
                        right = position
                    }
                }
            }
            let found = try #require(risk)
            #expect(PositionError.collisionRisk(found.position, random: found.random).isWarning)
            #expect((0...1).contains(found.random))
            #expect(system.isCollisionRisk(found.position) || found.random == 0)
            var exact = system
            exact.deterministic()
            #expect(!exact.isCollisionRisk(left))
        }
    }

    @Test("noise_seed_unsigned: Should take the whole range of 64 bits as the seed")
    func seedUnsigned() throws {
        let first = try Staquia.withNoiseSeed(.max) { try alphabet(.high).start().description }
        let again = try Staquia.withNoiseSeed(UInt64(bitPattern: -1)) { try alphabet(.high).start().description }
        #expect(first == again)
    }
}
