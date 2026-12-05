import Foundation

/// The generator of the noise: SplitMix64, the same numbers as the JavaScript `noiseSeed` and every other language
/// for the same seed (JavaScript `aggregates/noise/random`, Rust `noise/random`).
///
/// The process shares one generator seeded from the operating system, like the JavaScript one. A task can use its
/// own seeded generator with ``Staquia/withNoiseSeed(_:_:)``, which never touches the shared one: tests that run in
/// parallel each get their own digits.
enum NoiseRandom {
    /// The generator of the process, seeded from the operating system.
    static let shared = State(seed: UInt64.random(in: .min ... .max))

    /// The generator of the current task, set by ``Staquia/withNoiseSeed(_:_:)``.
    @TaskLocal static var scoped: State?

    /// The next number of the noise: from `0` (included) to `1` (excluded).
    static func random() -> Double {
        (scoped ?? shared).next()
    }

    /// A SplitMix64 state behind a lock, so systems used from many threads never share a draw.
    final class State: @unchecked Sendable {
        /// The increment of SplitMix64 (the golden ratio).
        private static let gamma: UInt64 = 0x9E37_79B9_7F4A_7C15
        /// The first multiplier of the SplitMix64 mix.
        private static let mix1: UInt64 = 0xBF58_476D_1CE4_E5B9
        /// The second multiplier of the SplitMix64 mix.
        private static let mix2: UInt64 = 0x94D0_49BB_1331_11EB

        private let lock = NSLock()
        private var state: UInt64

        init(seed: UInt64) {
            state = seed
        }

        /// Starts the sequence again from `seed`.
        func seed(_ seed: UInt64) {
            lock.lock()
            defer { lock.unlock() }
            state = seed
        }

        /// The next number: from `0` (included) to `1` (excluded).
        func next() -> Double {
            lock.lock()
            state = state &+ Self.gamma
            var z = state
            lock.unlock()
            z = (z ^ (z >> 30)) &* Self.mix1
            z = (z ^ (z >> 27)) &* Self.mix2
            z ^= z >> 31
            return Double(z >> 11) / Double(UInt64(1) << 53)
        }
    }
}
