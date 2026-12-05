extension LexicalList {
    /// The position an item would get at the start of the list: before the first item, or ``Staquia/start()``.
    public func head() throws(PositionError) -> Position {
        try headResult().get()
    }

    /// The position an item would get at the end of the list: after the last item, or ``Staquia/start()``.
    public func tail() throws(PositionError) -> Position {
        try tailResult().get()
    }

    func headResult() -> Forged {
        if let first {
            return system.system.forger.previous(system.system, first.position)
        }
        return system.system.forger.start(system.system)
    }

    func tailResult() -> Forged {
        if let last {
            return system.system.forger.next(system.system, last.position)
        }
        return system.system.forger.start(system.system)
    }

    /// Adds a value at the end of the list (JavaScript and Rust `push`).
    @discardableResult
    public mutating func append(_ value: Value) throws(LexicalError<Value.ID>) -> LexicalItem<Value> {
        let id = value.id
        if items[id] != nil {
            throw .duplicateID(id)
        }
        let position = try tailResult().mapError(LexicalError<Value.ID>.position).get()
        var item = LexicalItem(value, position)
        if let last = lastID {
            items[last]?.next = id
            item.previous = last
        } else {
            firstID = id
        }
        lastID = id
        items[id] = item
        return item
    }

    /// Adds a value at the start of the list (JavaScript and Rust `unshift`).
    @discardableResult
    public mutating func prepend(_ value: Value) throws(LexicalError<Value.ID>) -> LexicalItem<Value> {
        let id = value.id
        if items[id] != nil {
            throw .duplicateID(id)
        }
        let position = try headResult().mapError(LexicalError<Value.ID>.position).get()
        var item = LexicalItem(value, position)
        if let first = firstID {
            items[first]?.previous = id
            item.next = first
        } else {
            lastID = id
        }
        firstID = id
        items[id] = item
        return item
    }
}
