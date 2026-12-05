/// The order, equality and hash of the positions (Rust `position/ordering`).
extension Position: Comparable, Hashable {
    /// Compares the positions as numbers, `N` is the integer part and `Z` the fractional part: `-1`, `0` or `1`.
    /// Positions of the same system compare exactly as their strings compared by code.
    func compare(_ other: Position) -> Int {
        let (left, right) = (n, other.n)
        // Aligns `N` by its least significant digit, the missing digits are zeroes
        let width = max(left.count, right.count)
        func digit(_ section: [UInt16], _ i: Int) -> UInt16 {
            let missing = width - section.count
            return i < missing ? 0 : section[i - missing]
        }
        for i in 0..<width where digit(left, i) != digit(right, i) {
            return digit(left, i) < digit(right, i) ? -1 : 1
        }
        // Aligns `Z` by its most significant digit, the missing digits are zeroes
        let (low, high) = (z, other.z)
        for i in 0..<max(low.count, high.count) {
            let l = i < low.count ? low[i] : 0
            let r = i < high.count ? high[i] : 0
            if l != r {
                return l < r ? -1 : 1
            }
        }
        return 0
    }

    public static func < (left: Position, right: Position) -> Bool {
        left.compare(right) < 0
    }

    /// Two positions are equal when they have the same value, the zeroes at the end of `Z` don't change it (`"mmmmm!"`
    /// and `"mmmmm!!"` are equal).
    public static func == (left: Position, right: Position) -> Bool {
        left.compare(right) == 0
    }

    /// Hashes the significant digits: `N` without its leading zeroes and `Z` without its trailing ones.
    public func hash(into hasher: inout Hasher) {
        let n = self.n
        hasher.combine(Array(n.drop { $0 == 0 }))
        let z = self.z
        hasher.combine(Array(z.prefix((z.lastIndex { $0 != 0 } ?? -1) + 1)))
    }
}
