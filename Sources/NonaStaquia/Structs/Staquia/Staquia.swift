/// A number system that creates ``Position``s: short strings that keep the order of a list.
///
/// Sort the items by their position and you get the order back; moving an item only changes its own position, so only
/// one row is written to the database per change. For the same system and operations, every Staquia library
/// (JavaScript, Rust, Python, C#, Java and Swift) creates the same positions.
///
/// A system is plain data (a value type, `Sendable`): its characters, its lengths and its noise. It holds the state
/// only; the logic lives in the aggregates it delegates to.
///
/// ```swift
/// let system = try Staquia(zero: "!", first: "a", last: "z", ln: 5, lz: 15, threshold: 0.15)
///
/// let first = try system.start()                 // "mmmmm!"
/// let second = try system.next(first)            // "mmmmn!"
/// let between = try system.core(first, second)   // "mmmmmn"
///
/// assert([second, first, between].sorted() == [first, between, second])
/// ```
public struct Staquia: Sendable, Hashable {
    /// The maximum length of a position (`ln + lz`) of any system.
    public static let lengthLimit = 32

    /// The number system: the state, used by the aggregates.
    var system: NumberSystem

    /// A system of a range of characters: the `zero` and every character from `first` to `last`.
    ///
    /// - Parameters:
    ///   - zero: The character of the digit `0`, smaller than `first`.
    ///   - first: The first digit.
    ///   - last: The last digit; with `first` the range can't include the surrogates and must be up to `U+FFFF`.
    ///   - ln: The fixed length of `N`, the section used to stack positions.
    ///   - lz: The maximum length of `Z`, the section used to place positions between others.
    ///   - threshold: From `0` to `1`: the positions with `ceil((1 - threshold) * (ln + lz))` characters or more are a
    ///     warning (``PositionError/thresholdReached(_:length:threshold:)``).
    ///   - noise: The random digits at the end of new positions, none by default.
    public init(
        zero: Unicode.Scalar, first: Unicode.Scalar, last: Unicode.Scalar, ln: Int, lz: Int, threshold: Double,
        noise: Noise = .off
    ) throws(CreateError) {
        try self.init(Options(zero: zero, first: first, last: last, ln: ln, lz: lz, threshold: threshold, noise: noise))
    }

    /// A system of a set of characters: the zero followed by every digit, sorted by their code, without repeating any.
    ///
    /// ```swift
    /// let vowels = try Staquia(characters: "-aeiou", ln: 3, lz: 8, threshold: 0.1)
    /// ```
    public init(characters: String, ln: Int, lz: Int, threshold: Double, noise: Noise = .off) throws(CreateError) {
        var options = Options.default
        options.characters = characters
        options.ln = ln
        options.lz = lz
        options.threshold = threshold
        options.noise = noise
        try self.init(options)
    }

    /// A system with these options. The setup goes step by step: the characters, the lengths and the noise.
    public init(_ options: Options) throws(CreateError) {
        var system = NumberSystem()
        if let characters = options.characters {
            try system.useSet(characters)
        } else {
            try system.useCharacters(options.zero, options.first, options.last)
        }
        try system.useLengths(options.ln, options.lz, options.threshold)
        try system.useNoise(options.noise)
        self.system = system
    }

    /// The default system (``Options/default``): the characters from `°` to `ұ` with `!` as the zero, `ln` 5, `lz`
    /// 20, threshold 0.15 and ``Noise/low``.
    public init() {
        self.init(valid: .default)
    }

    /// A system of options known to be valid: the presets.
    init(valid options: Options) {
        do {
            try self.init(options)
        } catch {
            preconditionFailure("The preset options are valid: \(error)")
        }
    }

    /// The options of the system, to create it again.
    public var options: Options {
        Options(
            zero: system.signature.zero,
            first: system.signature.first,
            last: system.signature.last,
            characters: system.signature.set.map { set in
                var scalars = String.UnicodeScalarView()
                scalars.append(contentsOf: set)
                return String(scalars)
            },
            ln: system.ln,
            lz: system.lz,
            threshold: system.factor,
            noise: system.noise
        )
    }
}

extension Staquia: CustomStringConvertible {
    public var description: String {
        let characters = system.signature.set == nil ? "\(zero), \(first)...\(last)" : "\"\(options.characters ?? "")\""
        return "Staquia(\(characters), ln: \(ln), lz: \(lz), threshold: \(system.factor), noise: \(noise))"
    }
}
