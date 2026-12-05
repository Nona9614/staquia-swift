extension LexicalList {
    /// The selected item, if any: for example the one being dragged.
    public var selected: LexicalItem<Value>? {
        selectedID.flatMap { items[$0] }
    }

    /// Selects the item with this id, or nothing when there is no such item; returns the selected item.
    @discardableResult
    public mutating func select(_ id: Value.ID) -> LexicalItem<Value>? {
        selectedID = items[id] != nil ? id : nil
        return selected
    }

    /// Selects nothing.
    public mutating func deselect() {
        selectedID = nil
    }
}
