extension LexicalList {
    /// Links `previous` and `next` to each other, the ends of the list when they are `nil`.
    mutating func unlink(_ previous: Value.ID?, _ next: Value.ID?) {
        if let previous, items[previous] != nil {
            items[previous]?.next = next
        } else {
            firstID = next
        }
        if let next, items[next] != nil {
            items[next]?.previous = previous
        } else {
            lastID = previous
        }
    }

    /// Removes the item with this id and returns its value (JavaScript and Rust `delete`). The other items keep their
    /// positions.
    @discardableResult
    public mutating func remove(id: Value.ID) throws(LexicalError<Value.ID>) -> Value {
        guard let item = items.removeValue(forKey: id) else {
            throw .notFound(id)
        }
        unlink(item.previous, item.next)
        if selectedID == id {
            selectedID = nil
        }
        return item.value
    }

    /// Removes every item.
    public mutating func removeAll() {
        items.removeAll()
        firstID = nil
        lastID = nil
        selectedID = nil
    }
}
