extension LexicalList {
    /// Sorts the items and gives them new positions stacked from ``Staquia/start()``, deterministic and as short as
    /// they can be. Returns the items whose position changed.
    ///
    /// The sort is stable: items that are equal for `areInIncreasingOrder` keep their order. It is all or nothing: the
    /// room for every position is verified before anything changes.
    ///
    /// ```swift
    /// try list.sort { $0.title < $1.title }
    /// ```
    @discardableResult
    public mutating func sort(
        by areInIncreasingOrder: (Value, Value) -> Bool
    ) throws(LexicalError<Value.ID>) -> [LexicalItem<Value>] {
        let entries = map { ($0.id, $0.value) }
        if entries.isEmpty {
            return []
        }
        let ids = entries.indices.sorted { a, b in
            if areInIncreasingOrder(entries[a].1, entries[b].1) { return true }
            if areInIncreasingOrder(entries[b].1, entries[a].1) { return false }
            return a < b
        }.map { entries[$0].0 }
        // All or nothing: the room is verified without creating every position at once
        var position = try Forging.start(system.system).mapError(LexicalError<Value.ID>.position).get()
        if let error = Spacing.stackRoom(system.system, ids.count) {
            throw .position(error)
        }
        var affected: [Value.ID] = []
        for (k, id) in ids.enumerated() {
            if k > 0 {
                // Can't fail: `stackRoom` verified that every `next` fits
                position = try Forging.next(system.system, position).mapError(LexicalError<Value.ID>.position).get()
            }
            guard var item = items[id] else { continue }
            if item.position != position {
                item.reposition(position)
                affected.append(id)
            }
            item.previous = k > 0 ? ids[k - 1] : nil
            item.next = k + 1 < ids.count ? ids[k + 1] : nil
            items[id] = item
        }
        firstID = ids.first
        lastID = ids.last
        return affected.compactMap { items[$0] }
    }

    /// Gives every item a new position stacked from ``Staquia/start()``, keeping the order: the positions become as
    /// short as they can be. Use it when a position reached the threshold. Returns the items whose position changed.
    @discardableResult
    public mutating func rebalance() throws(LexicalError<Value.ID>) -> [LexicalItem<Value>] {
        try sort { _, _ in false }
    }
}
