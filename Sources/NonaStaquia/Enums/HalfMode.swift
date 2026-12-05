/// How ``Algorithms/compactNumbers(_:_:_:mode:)`` aligns two numbers of different lengths (JavaScript
/// `unions/half-mode`).
enum HalfMode {
    /// Adds zeroes at the left of the shorter number (integers).
    case between
    /// Adds zeroes at the right of the shorter number (fractions).
    case diverge
}
