/// How many random digits end every new position: ``off`` (none), ``low`` (1) or ``high`` (2).
///
/// When two clients move an item into the same gap at the same time, without noise both get the same position (and
/// the unique constraint of the database rejects one). With noise they get different strings, so both writes succeed
/// and the two items keep an arbitrary but stable order. The odds that two positions created at the same time collide
/// are about `1 / (base^(r-1) * (base-1))` with `r` digits: 1 in about a million for the default system with
/// ``high``.
///
/// The digits are taken from `lz`, which must be at least `digits + 2`. Only the positions created by
/// ``Staquia/start()``, ``Staquia/next(_:)``, ``Staquia/previous(_:)`` and ``Staquia/core(_:_:)`` are noisy: spacing
/// them again (``LexicalList/rebalance()``, ``LexicalList/sort(by:)``, ``LexicalList/setUntrusted(_:)``,
/// ``LexicalList/repair(_:reach:)``) is always deterministic.
///
/// ```swift
/// var options = Staquia.Options.alphabet
/// options.noise = .high
/// let system = try Staquia(options)
/// let start = try system.start() // "mmmmm" and two random digits
/// ```
public enum Noise: String, Sendable, Hashable, CaseIterable {
    /// No random digits: the same operations always create the same positions.
    case off
    /// One random digit.
    case low
    /// Two random digits.
    case high

    /// The number of random digits.
    public var digits: Int {
        switch self {
        case .off: 0
        case .low: 1
        case .high: 2
        }
    }
}
