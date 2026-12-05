/// A position: a short string that keeps the order of a list.
///
/// A ``Staquia`` system creates them, they are never built by hand. A position is plain data (a value type): its
/// digits and the signature of the system that created it, with no reference to that system. `String(describing:)` (or
/// ``description``) is the value to store in a database.
///
/// Positions are `Comparable`: sort your items by their ``Position``, or by the stored string compared by its Unicode
/// scalars or bytes (as a database with a binary collation does). Don't sort the stored strings with `String`'s `<`:
/// Swift compares strings by their canonical Unicode ordering, which differs from the code order for systems with
/// combining marks, such as the default one.
///
/// Its digits are split in two sections:
/// - `N`, with the fixed length `ln` of the system, used to stack items before and after others.
/// - `Z`, of at least one digit, used when items are moved between two others.
///
/// ```swift
/// let system = try Staquia(zero: "!", first: "a", last: "z", ln: 5, lz: 15, threshold: 0.15)
/// let start = try system.start()
/// let next = try system.next(start)
///
/// print(start)  // mmmmm!
/// assert(start < next)
/// ```
public struct Position: Sendable {
    /// The digits a position holds at most: ``Staquia/lengthLimit`` plus the digit that overflows, so an overflow
    /// error can show the position that caused it.
    static let capacity = Staquia.lengthLimit + 1

    /// The digits: `N` (most significant first) followed by `Z`.
    private(set) var storage: [UInt16]
    /// The length measured when the position was created, the one the threshold and the maximum length are compared
    /// with (the JavaScript `length`): it doesn't count the zeroes that complete a stacked position or a short string
    /// (`ln` for `"mmmmm!"`, 2 for `"ab!!!!"`).
    private(set) var measured: Int
    /// The system that created it.
    let signature: Signature

    /// A position from its digits, `n` is `N` and `z` is `Z`, both most significant first. Digits beyond the capacity
    /// are dropped: only an overflowing position can have them.
    init(signature: Signature, n: some Sequence<UInt16>, z: some Sequence<UInt16>) {
        var storage = Array(n.prefix(Self.capacity))
        storage.append(contentsOf: z.prefix(Self.capacity - storage.count))
        self.storage = storage
        self.measured = storage.count
        self.signature = signature
    }

    /// The same position, with the length the checks compare with the limits of the system (see `measured`).
    func measured(as length: Int) -> Position {
        var position = self
        position.measured = length
        return position
    }

    /// The same position with its first `length` digits at most.
    func truncated(_ length: Int) -> Position {
        var position = self
        position.storage = Array(storage.prefix(length))
        return position
    }

    /// The digits of the `N` section, the most significant first.
    ///
    /// ```swift
    /// let position = try system.forge("abcdefg")
    /// position.n  // [1, 2, 3, 4, 5]
    /// position.z  // [6, 7]
    /// ```
    public var n: [UInt16] {
        Array(storage.prefix(signature.ln))
    }

    /// The digits of the `Z` section, the most significant first. It always has at least one digit.
    ///
    /// `Z` is the part that grows when an item is moved between two others; a stacked position has a single zero
    /// digit there.
    public var z: [UInt16] {
        Array(storage.dropFirst(signature.ln))
    }

    /// Every digit, `N` followed by `Z`, the most significant first. The zero character is `0`, `first` is `1` and
    /// `last` is `base - 1`. ``Staquia/fromDigits(_:)`` creates the position back from them.
    public var digits: [UInt16] {
        storage
    }

    /// The length of the position string in characters (`N` plus `Z`): `ln + 1` or more.
    ///
    /// It is the size of the stored string. The threshold and the maximum length of a system are compared with the
    /// length measured when the position was created instead, like in JavaScript: it doesn't count the zeroes that
    /// complete a stacked position or a short string, so `"mmmmm!"` counts `5`.
    public var count: Int {
        storage.count
    }

    /// The characters of the position string.
    public var unicodeScalars: [Unicode.Scalar] {
        storage.map { signature.character($0) }
    }
}

extension Position: CustomStringConvertible, CustomDebugStringConvertible {
    /// The position string, the value to store.
    public var description: String {
        var scalars = String.UnicodeScalarView()
        scalars.append(contentsOf: unicodeScalars)
        return String(scalars)
    }

    public var debugDescription: String {
        "Position(\"\(description)\")"
    }
}
