/// Gives positions to the items of a list being loaded (Rust `lists/spacing`, Java `ListSpacing`): always
/// deterministic.
enum ListSpacing {
    /// Fills the missing positions between their neighbors: bisecting between two positions, stacking before the
    /// first or after the last one. Returns `false` when there is no room (nothing is guaranteed about the entries).
    static func fill(_ system: NumberSystem, _ positions: inout [Position?]) -> Bool {
        var i = 0
        while i < positions.count {
            if positions[i] != nil {
                i += 1
                continue
            }
            // The run of entries without position is i..<j
            var j = i
            while j < positions.count && positions[j] == nil {
                j += 1
            }
            let left = i > 0 ? positions[i - 1] : nil
            let right = j < positions.count ? positions[j] : nil
            switch (left, right) {
            case (let left?, let right?):
                if !bisect(system, &positions, i, j, left, right) {
                    return false
                }
            case (nil, let right?):
                var reference = right
                for k in stride(from: j - 1, through: i, by: -1) {
                    guard case .success(let previous) = Forging.previous(system, reference) else { return false }
                    positions[k] = previous
                    reference = previous
                }
            case (let left, nil):
                var reference = left.map { Forging.next(system, $0) } ?? Forging.start(system)
                let count = j - i
                for k in 0..<count {
                    guard case .success(let position) = reference else { return false }
                    positions[i + k] = position
                    if k + 1 < count {
                        reference = Forging.next(system, position)
                    }
                }
            }
            i = j
        }
        return true
    }

    /// Fills `from..<to` with positions between `left` and `right`, the middle first.
    private static func bisect(
        _ system: NumberSystem, _ positions: inout [Position?], _ from: Int, _ to: Int, _ left: Position,
        _ right: Position
    ) -> Bool {
        if from >= to {
            return true
        }
        let middle = (from + to) >> 1
        guard case .success(let core) = Forging.core(system, left, right) else { return false }
        positions[middle] = core
        return bisect(system, &positions, from, middle, left, core)
            && bisect(system, &positions, middle + 1, to, core, right)
    }

    /// Gives every entry a position stacked from `start`; the error when they don't fit.
    static func respace(_ system: NumberSystem, _ positions: inout [Position?]) -> PositionError? {
        var reference = Forging.start(system)
        for i in positions.indices {
            switch reference {
            case .success(let position):
                positions[i] = position
                if i + 1 < positions.count {
                    reference = Forging.next(system, position)
                }
            case .failure(let error):
                return error
            }
        }
        return nil
    }
}
