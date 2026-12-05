extension Staquia {
    /// The lowercase letters, `!` as the zero, with ``Noise/low`` (``Options/alphabet``).
    public static var alphabet: Staquia {
        Staquia(valid: .alphabet)
    }

    /// The printable ASCII characters that need no escaping, with ``Noise/low`` (``Options/ascii``).
    public static var ascii: Staquia {
        Staquia(valid: .ascii)
    }

    /// The characters of URL safe base64, with ``Noise/low`` (``Options/urlSafe``).
    public static var urlSafe: Staquia {
        Staquia(valid: .urlSafe)
    }

    /// Base 36, with ``Noise/low`` (``Options/base36``).
    public static var base36: Staquia {
        Staquia(valid: .base36)
    }
}
