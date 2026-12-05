/// Why a ``Staquia`` system could not be created.
///
/// The checks are cheap and run once, when the system is created, so every system that exists is valid.
///
/// ```swift
/// do {
///     _ = try Staquia(zero: "a", first: "!", last: "z", ln: 5, lz: 15, threshold: 0.15)
/// } catch .order(let zero, let first, let last) {
///     print("\(zero) must be smaller than \(first), and \(first) not after \(last)")
/// } catch {
///     print(error)
/// }
/// ```
public enum CreateError: Error, Hashable, CustomStringConvertible {
    /// The characters must be `zero < first <= last`.
    case order(zero: Unicode.Scalar, first: Unicode.Scalar, last: Unicode.Scalar)
    /// The characters must be in the Basic Multilingual Plane (up to `U+FFFF`) and the range from first to last can't
    /// include the surrogates (`U+D800` to `U+DFFF`), so every language compares them in the same order.
    case character(Unicode.Scalar)
    /// `ln` and `lz` must be at least `1` and `ln + lz` at most ``Staquia/lengthLimit``.
    case length(ln: Int, lz: Int)
    /// The threshold factor must be a number from `0` to `1`.
    case threshold(Double)
    /// A character set needs the zero and at least one digit, holds how many characters it has.
    case fewCharacters(Int)
    /// The characters of a set must be sorted by their code without repeating any, holds the index of the first
    /// character that is not greater than the one before it.
    case unsorted(Int)
    /// The noise doesn't leave 2 digits of `lz` for the order: with noise, `lz` must be at least `noise.digits + 2`.
    case noise(lz: Int, noise: Noise)

    public var description: String {
        switch self {
        case .order(let zero, let first, let last):
            "The characters must be zero < first <= last (got '\(zero)', '\(first)', '\(last)')."
        case .character(let character):
            "The character U+\(hex(character.value)) can't be used: use characters up to U+FFFF and leave the "
                + "surrogates (U+D800 to U+DFFF) out of the range."
        case .length(let ln, let lz):
            "The lengths must be ln >= 1, lz >= 1 and ln + lz <= \(Staquia.lengthLimit) (got ln = \(ln), lz = \(lz))."
        case .threshold(let factor):
            "The threshold factor must be from 0 to 1 (got \(factor))."
        case .fewCharacters(let count):
            "A character set needs the zero and at least one digit (got \(count) characters)."
        case .unsorted(let index):
            "The characters of a set must be sorted by their code without repeating any (the character at index "
                + "\(index) is not greater than the one before it)."
        case .noise(let lz, let noise):
            "The noise \(noise) takes \(noise.digits) digits of lz, which must leave at least 2 for the order: "
                + "lz >= \(noise.digits + 2) (got lz = \(lz))."
        }
    }
}

/// A code as at least 4 uppercase hexadecimal digits, as in `U+00B0`.
private func hex(_ value: UInt32) -> String {
    let digits = String(value, radix: 16, uppercase: true)
    return String(repeating: "0", count: max(0, 4 - digits.count)) + digits
}
