/// The internal numbers of the algorithms (JavaScript `entities/digits`, Rust `structs/digits`).
///
/// A number of any base stored by the index of each digit (`0` is the least significant, negative indexes are
/// fractional digits) with a `lower` and an `upper` bound. The JavaScript version is a sparse `Map`; here, like in
/// Rust, it is a fixed array where a missing digit is `0`.
///
/// The methods keep the exact semantics of the JavaScript ones, including their quirks (for example `extend` always
/// shifts from the index `0`), because the positions must be identical in every language. The shape functions (the
/// JavaScript `number` aggregate) live in `Aggregates/Number`.
struct Digits {
    /// The number of slots, enough for the indexes the algorithms reach with positions of up to
    /// ``Staquia/lengthLimit`` digits (from about `-33` to `66`).
    static let capacity = 128
    /// The slot of the index `0`.
    private static let offset = 48

    private var map: [Int]
    /// The index of the least significant digit.
    var lower: Int
    /// The index of the most significant digit.
    var upper: Int

    /// An empty number: no digits and both bounds at `0` (JavaScript `create`).
    init() {
        map = Array(repeating: 0, count: Self.capacity)
        lower = 0
        upper = 0
    }

    /// The number with these digits, the most significant first, at the indexes `count - 1` down to `0`. With no
    /// digits `upper` is `-1`.
    init(_ digits: some Collection<UInt16>) {
        self.init()
        let length = digits.count
        upper = length - 1
        for (i, digit) in digits.enumerated() {
            self[length - 1 - i] = Int(digit)
        }
    }

    /// The digit at `key`, `0` if it was never set. Setting it doesn't change the bounds; an index beyond the capacity
    /// is never reached with valid systems and is ignored.
    subscript(key: Int) -> Int {
        get {
            let slot = key + Self.offset
            return slot >= 0 && slot < Self.capacity ? map[slot] : 0
        }
        set {
            let slot = key + Self.offset
            if slot >= 0 && slot < Self.capacity {
                map[slot] = newValue
            }
        }
    }

    /// Adds `offset` to the digit at `key`.
    mutating func update(_ key: Int, by offset: Int) {
        self[key] += offset
    }

    /// Removes the digit at `key` (it becomes `0`).
    mutating func remove(_ key: Int) {
        self[key] = 0
    }

    /// A copy with only the digits inside the bounds (JavaScript `clone`).
    func duplicate() -> Digits {
        var number = Digits()
        for i in stride(from: lower, through: upper, by: 1) {
            number[i] = self[i]
        }
        number.lower = lower
        number.upper = upper
        return number
    }

    /// The digits from the index `from` down to `through`, the most significant first, as the codes of a position.
    func codes(from upper: Int, through lower: Int) -> some Sequence<UInt16> {
        stride(from: upper, through: lower, by: -1).lazy.map { UInt16(truncatingIfNeeded: self[$0]) }
    }
}
