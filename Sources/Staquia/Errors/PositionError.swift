/// Why a position could not be created.
///
/// Every method of ``Staquia`` that creates a position throws it (a typed `throws(PositionError)`), so the problem is
/// handled where it happens and a `switch` over the cases is exhaustive.
///
/// Two cases are warnings that still hold a valid position: ``thresholdReached(_:length:threshold:)`` and
/// ``collisionRisk(_:random:)`` (see ``isWarning``). The position can be taken from ``position``.
///
/// ```swift
/// let system = try Staquia(zero: "!", first: "a", last: "z", ln: 5, lz: 15, threshold: 0.15)
/// let last = try system.forge("zzzzz")
/// do {
///     print(try system.next(last))
/// } catch .edgeReached {
///     print("\"zzzzz\" is already the last value of N")
/// } catch {
///     print(error)
/// }
/// ```
public enum PositionError: Error, Hashable, CustomStringConvertible {
    /// A character of the string is not a digit of the system (the zero or a character from first to last), with its
    /// index in the string, in Unicode scalars.
    case invalidCharacter(Unicode.Scalar, index: Int)
    /// The position would be longer than the maximum length of the system (`ln + lz`).
    ///
    /// It keeps the position that caused it, to log or inspect what happened: for ``Staquia/core(_:_:)`` it is the
    /// complete middle position (one digit too long). For a string or digits longer than that it is cut after the
    /// first digit beyond the limit, and `length` tells the full length.
    case overflow(Position, length: Int, limit: Int)
    /// `N` is already the last value (for `next`) or the first value (for `previous`) of the system, with the
    /// reference position.
    case edgeReached(Position, direction: Direction)
    /// The created position reached the threshold length of the system: it is valid, but the list is getting close to
    /// an overflow and its positions should be spaced again (see ``LexicalList/rebalance()``).
    case thresholdReached(Position, length: Int, threshold: Int)
    /// The position was created by a system with another configuration, positions of different systems can't be mixed.
    case systemMismatch(Position)
    /// The random digits of the ``Noise`` don't fit whole in `ln + lz`: the position is valid and keeps the order, but
    /// with only `random` random digits, so it is more likely to be equal to a position created at the same time by
    /// another client. Like ``thresholdReached(_:length:threshold:)`` it is a warning: space the positions again
    /// (``LexicalList/repair(_:reach:)``).
    case collisionRisk(Position, random: Int)

    /// Whether it is an overflow: ``overflow(_:length:limit:)`` or ``edgeReached(_:direction:)``, the JavaScript
    /// `OverflowError`. There is no room for the position: space the list again with ``LexicalList/rebalance()``.
    public var isOverflow: Bool {
        switch self {
        case .overflow, .edgeReached: true
        default: false
        }
    }

    /// Whether the threshold was reached, see ``thresholdReached(_:length:threshold:)``.
    public var isThresholdReached: Bool {
        if case .thresholdReached = self { true } else { false }
    }

    /// Whether the random digits of the noise didn't fit whole, see ``collisionRisk(_:random:)``.
    public var isCollisionRisk: Bool {
        if case .collisionRisk = self { true } else { false }
    }

    /// Whether the position belongs to another system, see ``systemMismatch(_:)``.
    public var isMismatch: Bool {
        if case .systemMismatch = self { true } else { false }
    }

    /// Whether the string had a character that is not a digit, see ``invalidCharacter(_:index:)``.
    public var isInvalid: Bool {
        if case .invalidCharacter = self { true } else { false }
    }

    /// Whether it is a warning that still holds a valid position: the threshold was reached or the noise didn't fit
    /// whole. Take the position from ``position``.
    public var isWarning: Bool {
        isThresholdReached || isCollisionRisk
    }

    /// The position of the error, when it has one: the reference position of ``edgeReached(_:direction:)``, the
    /// position that caused an ``overflow(_:length:limit:)`` (to log it), the created (and valid) position of a
    /// warning, or the foreign position of ``systemMismatch(_:)``.
    ///
    /// ```swift
    /// let position: Position
    /// do {
    ///     position = try system.forge(String(repeating: "a", count: 17))
    /// } catch where error.isWarning {
    ///     position = error.position!  // still a valid position
    /// }
    /// ```
    public var position: Position? {
        switch self {
        case .edgeReached(let position, _), .overflow(let position, _, _), .thresholdReached(let position, _, _),
            .systemMismatch(let position), .collisionRisk(let position, _):
            position
        case .invalidCharacter:
            nil
        }
    }

    public var description: String {
        switch self {
        case .invalidCharacter(let character, let index):
            return "The character '\(character)' at index \(index) is not a digit of the system (the zero or a "
                + "character from first to last)."
        case .overflow(let position, let length, let limit):
            let cut = length > position.count ? "..." : ""
            return "The position \"\(position)\(cut)\" caused an overflow as its length '\(length)' is bigger than "
                + "the allowed system length '\(limit)'."
        case .edgeReached(let position, let direction):
            let (name, edge) = direction == .next ? ("next", "last") : ("previous", "first")
            return "The position \"\(position)\" has no \(name) value as its 'n' section is already the \(edge) "
                + "value of the system."
        case .thresholdReached(let position, let length, let threshold):
            return "The position \"\(position)\" with '\(length)' reached the threshold '\(threshold)'."
        case .collisionRisk(let position, let random):
            return "The position \"\(position)\" only has room for \(random) of its random digits, so it is more "
                + "likely to collide with a position created at the same time."
        case .systemMismatch(let position):
            return "The position \"\(position)\" was created by a system with a different configuration, positions "
                + "of different systems can't be mixed."
        }
    }
}
