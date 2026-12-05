extension LexicalList {
    /// Replaces the content with values that already have valid positions, in ascending order: how a list is loaded
    /// from the database. Nothing is respaced; returns the items whose position changed (none for valid input).
    ///
    /// It throws ``LexicalError/invalidPosition(_:reason:)`` for a value without a valid position and
    /// ``LexicalError/notOrdered(index:previous:previousPosition:id:position:)`` when they are out of order: use ``setUntrusted(_:)`` for data
    /// that may need repairs.
    @discardableResult
    public mutating func set(_ values: some Sequence<Value>) throws(LexicalError<Value.ID>) -> [LexicalItem<Value>] {
        try replace(Array(values), untrusted: false)
    }

    /// Replaces the content with values whose positions may be missing, invalid, repeated or out of order: they are
    /// sorted by position (stable), the ones without a valid position go at the end, and the missing positions are
    /// filled between their neighbors (or every position is spaced again when there is no room). Returns the items
    /// whose position changed, the ones to save.
    @discardableResult
    public mutating func setUntrusted(
        _ values: some Sequence<Value>
    ) throws(LexicalError<Value.ID>) -> [LexicalItem<Value>] {
        try replace(Array(values), untrusted: true)
    }

    private mutating func replace(
        _ values: [Value], untrusted: Bool
    ) throws(LexicalError<Value.ID>) -> [LexicalItem<Value>] {
        // Validates the ids before touching the current content
        var ids = Set<Value.ID>()
        for value in values where !ids.insert(value.id).inserted {
            throw .duplicateID(value.id)
        }
        // Forges the positions without writing them into the values, nothing must change on failure
        var originals: [Position?] = []
        originals.reserveCapacity(values.count)
        for value in values {
            if value.position.isEmpty {
                if !untrusted {
                    throw .invalidPosition(value.id, reason: nil)
                }
                originals.append(nil)
                continue
            }
            switch Forging.forge(system.system, value.position) {
            case .success(let position):
                originals.append(position)
            case .failure(let error):
                if !untrusted {
                    throw .invalidPosition(value.id, reason: error)
                }
                originals.append(nil)
            }
        }
        // The order of the values (indexes) and their final positions
        var order = Array(values.indices)
        var positions = originals
        if !untrusted {
            // Trusted: only verifies that the incoming order is valid
            for i in values.indices.dropFirst() where Self.compare(originals[i - 1], originals[i]) >= 0 {
                throw .notOrdered(
                    index: i, previous: values[i - 1].id, previousPosition: values[i - 1].position, id: values[i].id,
                    position: values[i].position)
            }
        } else {
            // Untrusted: sorts by position (stable), the values without position go at the end
            let positioned = order.filter { originals[$0] != nil }.sorted { a, b in
                let relation = Self.compare(originals[a], originals[b])
                return relation != 0 ? relation < 0 : a < b
            }
            order = positioned + order.filter { originals[$0] == nil }
            positions = order.map { originals[$0] }
            // Equal positions keep the first one, the others will be given a new position after it
            var kept: Position?
            for i in positions.indices {
                guard let current = positions[i] else { continue }
                if let kept, current == kept {
                    positions[i] = nil
                } else {
                    kept = current
                }
            }
            // Fills the missing positions, if there is no room spaces every position again
            if !ListSpacing.fill(system.system, &positions), let error = ListSpacing.respace(system.system, &positions) {
                throw .position(error)
            }
        }
        // Everything is valid, replaces the content
        removeAll()
        items.reserveCapacity(values.count)
        var affected: [Value.ID] = []
        var previous: Value.ID?
        for (k, index) in order.enumerated() {
            guard let position = positions[k] else { continue }
            let id = values[index].id
            var item = LexicalItem(values[index], position)
            if originals[index] != position {
                affected.append(id)
            }
            item.previous = previous
            if let previous, items[previous] != nil {
                items[previous]?.next = id
            } else {
                firstID = id
            }
            items[id] = item
            previous = id
        }
        lastID = previous
        return affected.compactMap { items[$0] }
    }

    /// Compares two optional positions, `nil` first: `-1`, `0` or `1`.
    private static func compare(_ left: Position?, _ right: Position?) -> Int {
        switch (left, right) {
        case (let left?, let right?): left.compare(right)
        case (nil, nil): 0
        case (nil, _): -1
        case (_, nil): 1
        }
    }
}
