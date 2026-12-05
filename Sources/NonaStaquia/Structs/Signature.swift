/// Identifies the meaning of the digits of a system: its characters and the fixed length of `N`. Systems with the same
/// signature create compatible positions.
///
/// The digits are the `zero` and either every character from `first` to `last` (a range), or the characters of `set`
/// (the zero followed by the digits, sorted by their code). A set that is a range is always stored as one.
struct Signature: Sendable, Hashable {
    var zero: Unicode.Scalar
    var first: Unicode.Scalar
    var last: Unicode.Scalar
    var ln: Int
    var set: [Unicode.Scalar]?

    /// The character of a digit, from the ``Lexicon``.
    func character(_ digit: UInt16) -> Unicode.Scalar {
        Lexicon.character(self, digit)
    }
}
