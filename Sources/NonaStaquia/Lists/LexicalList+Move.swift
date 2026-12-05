extension LexicalList {
    /// Moves an item between two neighbors that are next to each other, giving it a position between theirs: only this
    /// item changes (JavaScript `move`, Rust `move_to`).
    ///
    /// Give both neighbors to move it between them, only `previous` to move it to the end (it must be the last item),
    /// or only `next` to move it to the start (it must be the first item). The neighbors are checked as if the item
    /// was already out of its place.
    ///
    /// ```swift
    /// try list.move(3, after: 1, before: 2)  // between 1 and 2
    /// try list.move(3, before: 1)            // to the start, 1 being the first item
    /// try list.move(1, after: 3)             // to the end, 3 being the last item
    /// ```
    @discardableResult
    public mutating func move(
        _ id: Value.ID, after previous: Value.ID? = nil, before next: Value.ID? = nil
    ) throws(LexicalError<Value.ID>) -> LexicalItem<Value> {
        guard let item = items[id] else {
            throw .notFound(id)
        }
        let before = try neighbor(previous)
        let after = try neighbor(next)
        if previous == nil && next == nil {
            throw .missingNeighbors(id)
        }
        if previous == id || next == id {
            throw .selfNeighbor(id)
        }
        // With both neighbors `previous` must be followed by `next`; with only `previous` it must be the last item,
        // with only `next` the first one
        if let before {
            let following = before.next == id ? item.next : before.next
            if following != next {
                throw .notAdjacent(previous: previous, next: next)
            }
        } else if let after {
            let preceding = after.previous == id ? item.previous : after.previous
            if preceding != nil {
                throw .notAdjacent(previous: previous, next: next)
            }
        }
        // The item is already in the requested place, nothing to do
        if item.previous == previous && item.next == next {
            return item
        }
        let forger = system.system.forger
        let forged: Forged
        switch (before, after) {
        case (let before?, let after?): forged = forger.core(system.system, before.position, after.position)
        case (let before?, nil): forged = forger.next(system.system, before.position)
        case (nil, let after?): forged = forger.previous(system.system, after.position)
        case (nil, nil): throw .missingNeighbors(id)
        }
        let position = try forged.mapError(LexicalError<Value.ID>.position).get()
        // Unlinks the item from its current place and wires it into the new one
        unlink(item.previous, item.next)
        if let previous, items[previous] != nil {
            items[previous]?.next = id
        } else {
            firstID = id
        }
        if let next, items[next] != nil {
            items[next]?.previous = id
        } else {
            lastID = id
        }
        var moved = item
        moved.previous = previous
        moved.next = next
        moved.reposition(position)
        items[id] = moved
        return moved
    }

    /// The item of a neighbor id, `nil` without id.
    private func neighbor(_ id: Value.ID?) throws(LexicalError<Value.ID>) -> LexicalItem<Value>? {
        guard let id else { return nil }
        guard let item = items[id] else {
            throw .notFound(id)
        }
        return item
    }
}
