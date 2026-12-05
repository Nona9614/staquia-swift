/// The data of a number system (JavaScript `entities/number-system`, Rust `structs/number_system`): its characters,
/// lengths and noise, built in steps. The functions that use it live in the aggregates (``Forging``, ``Jitter``,
/// ``Lexicon``, ``Spacing``, ``Verifier``).
///
/// Built with `init()` and the `use` steps, in this order: the characters (``useCharacters(_:_:_:)`` or
/// ``useSet(_:)``), the lengths (``useLengths(_:_:_:)``) and the noise (``useNoise(_:)``). Each step validates what it
/// knows.
struct NumberSystem: Sendable {
    /// The characters and `ln`, shared with the positions of the system.
    var signature = Signature(zero: "!", first: "!", last: "!", ln: 0, set: nil)
    /// The base: the zero and every digit.
    var base = 0
    /// The max length of `Z`.
    var lz = 0
    /// The max length of a position, `ln + lz`.
    var lmax = 0
    /// The length that reaches the threshold, `ceil((1 - threshold) * lmax)`.
    var lthreshold = 0
    /// The threshold factor.
    var factor = 0.0
    /// The random digits at the end of every new position.
    var noise = Noise.off
    /// The number of random digits, `lr` (taken from `lz`).
    var lr = 0
    /// The digits of `Z` left for the order, `lu = lz - lr`.
    var lu = 0
    /// The forger in use: deterministic, or noisy when the system has noise.
    var forger = Forgers.deterministic

    /// The length of `N`.
    var ln: Int {
        signature.ln
    }

    /// The characters of a range: the `zero` and every character from `first` to `last`.
    mutating func useCharacters(
        _ zero: Unicode.Scalar, _ first: Unicode.Scalar, _ last: Unicode.Scalar
    ) throws(CreateError) {
        try Self.verify([zero, first, last])
        guard zero < first && first <= last else {
            throw .order(zero: zero, first: first, last: last)
        }
        // Surrogates are not characters, they can't be digits
        if first.value < 0xE000 && last.value >= 0xD800 {
            throw .character(last)
        }
        signature = Signature(zero: zero, first: first, last: last, ln: signature.ln, set: nil)
        base = Int(last.value) - Int(first.value) + 2
    }

    /// The characters of a set: the zero followed by every digit, sorted by their code. A set whose digits are
    /// consecutive is stored as that range, so its positions are compatible with the range's.
    mutating func useSet(_ set: String) throws(CreateError) {
        let scalars = Array(set.unicodeScalars)
        guard scalars.count >= 2 else {
            throw .fewCharacters(scalars.count)
        }
        let (zero, first) = (scalars[0], scalars[1])
        guard zero < first else {
            throw .unsorted(1)
        }
        var last = first
        var consecutive = true
        for index in 2..<scalars.count {
            let character = scalars[index]
            guard character > last else {
                throw .unsorted(index)
            }
            consecutive = consecutive && character.value == last.value + 1
            last = character
        }
        try Self.verify([zero, first, last])
        let stored = consecutive ? nil : scalars
        signature = Signature(zero: zero, first: first, last: last, ln: signature.ln, set: stored)
        base = stored?.count ?? Int(last.value) - Int(first.value) + 2
    }

    /// The lengths (after the characters): `ln`, `lz` and the threshold factor, with the lengths derived from them.
    mutating func useLengths(_ ln: Int, _ lz: Int, _ threshold: Double) throws(CreateError) {
        guard ln >= 1 && lz >= 1 && ln + lz <= Staquia.lengthLimit else {
            throw .length(ln: ln, lz: lz)
        }
        guard (0.0...1.0).contains(threshold) else {
            throw .threshold(threshold)
        }
        signature.ln = ln
        self.lz = lz
        lu = lz - lr
        lmax = ln + lz
        lthreshold = Int(((1.0 - threshold) * Double(lmax)).rounded(.up))
        factor = threshold
    }

    /// The noise (after the lengths): its digits are taken from `lz`, which must leave 2 for the order. It also picks
    /// the forger: deterministic without noise, noisy with it.
    mutating func useNoise(_ noise: Noise) throws(CreateError) {
        if noise != .off && lz < noise.digits + 2 {
            throw .noise(lz: lz, noise: noise)
        }
        self.noise = noise
        lr = noise.digits
        lu = lz - lr
        noisy()
    }

    /// Uses the noisy forger when the system has noise (JavaScript `IConfigurableNoise.noisy`).
    mutating func noisy() {
        forger = noise == .off ? .deterministic : .noisy
    }

    /// Uses the deterministic forger, even when the system has noise (JavaScript `IConfigurableNoise.deterministic`).
    mutating func deterministic() {
        forger = .deterministic
    }

    /// The characters of a system must be up to `U+FFFF`, so every language compares them in the same order.
    private static func verify(_ characters: [Unicode.Scalar]) throws(CreateError) {
        if let character = characters.first(where: { $0.value > 0xFFFF }) {
            throw .character(character)
        }
    }
}

/// Compares and hashes the configuration, without the forger in use (it changes while a system is made
/// deterministic).
extension NumberSystem: Hashable {
    static func == (left: NumberSystem, right: NumberSystem) -> Bool {
        left.signature == right.signature && left.lz == right.lz && left.factor == right.factor
            && left.noise == right.noise
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(signature)
        hasher.combine(lz)
        hasher.combine(factor)
        hasher.combine(noise)
    }
}
