extension Staquia {
    /// The configuration of a system, to create one with ``Staquia/init(_:)``. Start from a preset and change what you
    /// need:
    ///
    /// ```swift
    /// var options = Staquia.Options.alphabet
    /// options.noise = .high
    /// let system = try Staquia(options)
    /// ```
    public struct Options: Sendable, Hashable {
        /// The character of the digit `0`.
        public var zero: Unicode.Scalar
        /// The first digit of a range.
        public var first: Unicode.Scalar
        /// The last digit of a range.
        public var last: Unicode.Scalar
        /// A set of characters instead of the range: the zero followed by every digit, sorted by their code.
        public var characters: String?
        /// The fixed length of `N`.
        public var ln: Int
        /// The maximum length of `Z`.
        public var lz: Int
        /// The threshold factor, from `0` to `1`.
        public var threshold: Double
        /// The random digits at the end of new positions.
        public var noise: Noise

        /// Options with every value; `characters` replaces the range when it is given.
        public init(
            zero: Unicode.Scalar, first: Unicode.Scalar, last: Unicode.Scalar, characters: String? = nil, ln: Int,
            lz: Int, threshold: Double, noise: Noise = .off
        ) {
            self.zero = zero
            self.first = first
            self.last = last
            self.characters = characters
            self.ln = ln
            self.lz = lz
            self.threshold = threshold
            self.noise = noise
        }

        /// A preset: `ln` 5, `lz` 20, threshold 0.15 and ``Noise/low``.
        private static func preset(
            _ zero: Unicode.Scalar, _ first: Unicode.Scalar, _ last: Unicode.Scalar, _ characters: String? = nil
        ) -> Options {
            Options(zero: zero, first: first, last: last, characters: characters, ln: 5, lz: 20, threshold: 0.15,
                    noise: .low)
        }

        /// The default system: `!` as the zero and the characters from `°` (`U+00B0`) to `ұ` (`U+04B1`), a base of
        /// 1,026 digits.
        public static let `default` = preset("!", "\u{00B0}", "\u{04B1}")

        /// The lowercase letters, `!` as the zero.
        public static let alphabet = preset("!", "a", "z")

        /// The printable ASCII characters except the space, `"`, `'`, `\` and the backtick, which need escaping in
        /// JSON, SQL or shells.
        public static let ascii = preset(
            "!", "#", "~", "!#$%&()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]^_abcdefghijklmnopqrstuvwxyz{|}~")

        /// The characters of URL safe base64 sorted by their code, `-` as the zero.
        public static let urlSafe = preset(
            "-", "0", "z", "-0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ_abcdefghijklmnopqrstuvwxyz")

        /// Base 36: `0` as the zero, the digits `1`-`9` and the lowercase letters. Safe with case insensitive
        /// collations.
        public static let base36 = preset("0", "1", "z", "0123456789abcdefghijklmnopqrstuvwxyz")
    }
}
