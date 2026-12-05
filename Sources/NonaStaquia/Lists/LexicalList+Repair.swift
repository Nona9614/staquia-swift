extension LexicalList {
    /// Spaces again the positions around an item, for example one that reached the threshold or a collision risk:
    /// `reach` items on each side (8 by default, ``defaultReach``) get positions spread evenly between the items
    /// around them. The window doubles until the positions fit; when it covers the whole list, the list is rebalanced.
    /// Returns the items whose position changed.
    @discardableResult
    public mutating func repair(_ id: Value.ID, reach: Int = 8) throws(LexicalError<Value.ID>) -> [LexicalItem<Value>] {
        guard items[id] != nil else {
            throw .notFound(id)
        }
        guard let found = plan(id, reach) else {
            return try rebalance()
        }
        var affected: [Value.ID] = []
        for (id, position) in zip(found.ids, found.positions) {
            guard var item = items[id] else { continue }
            if item.position != position {
                item.reposition(position)
                affected.append(id)
                items[id] = item
            }
        }
        return affected.compactMap { items[$0] }
    }

    /// The window of ids around `id` and their new positions, growing the window until they fit; `nil` when the
    /// window covers the whole list (rebalance it).
    private func plan(_ id: Value.ID, _ reach: Int) -> (ids: [Value.ID], positions: [Position])? {
        var reach = Swift.max(reach, 0)
        // The reach doubles, so the window covers the whole list after these many tries at most
        for _ in 0...Int.bitWidth {
            let ids = window(id, reach)
            let left = ids.first.flatMap { items[$0]?.previous }.flatMap { items[$0]?.position }
            let right = ids.last.flatMap { items[$0]?.next }.flatMap { items[$0]?.position }
            if left == nil && right == nil {
                return nil
            }
            if let spaced = spacedPositions(between: left, and: right, ids.count) {
                return (ids, spaced)
            }
            let (doubled, overflow) = reach.multipliedReportingOverflow(by: 2)
            reach = overflow ? Int.max : Swift.max(doubled, 1)
        }
        return nil
    }

    /// The ids of up to `reach` items before `id`, `id` and up to `reach` items after it, in order.
    private func window(_ id: Value.ID, _ reach: Int) -> [Value.ID] {
        func walk(forward: Bool) -> [Value.ID] {
            var ids: [Value.ID] = []
            var current = id
            while ids.count < reach, let neighbor = forward ? items[current]?.next : items[current]?.previous {
                ids.append(neighbor)
                current = neighbor
            }
            return ids
        }
        return Array(walk(forward: false).reversed()) + [id] + walk(forward: true)
    }

    /// `count` deterministic positions between the neighbors of the window, `nil` when they don't fit.
    private func spacedPositions(between left: Position?, and right: Position?, _ count: Int) -> [Position]? {
        let system = self.system.system
        switch (left, right) {
        case (let left?, let right?):
            return Spacing.spread(system, left, right, count)
        case (nil, let right?):
            var positions: [Position] = []
            var reference = right
            for _ in 0..<count {
                guard case .success(let previous) = Forging.previous(system, reference) else { return nil }
                positions.append(previous)
                reference = previous
            }
            return positions.reversed()
        case (let left?, nil):
            var positions: [Position] = []
            var reference = left
            for _ in 0..<count {
                guard case .success(let next) = Forging.next(system, reference) else { return nil }
                positions.append(next)
                reference = next
            }
            return positions
        case (nil, nil):
            return nil
        }
    }
}
