/// An item of a ``LexicalList``: your value, its position and the ids of its neighbors.
public struct LexicalItem<Value: Positioned> {
    /// The value, with its ``Positioned/position`` already set to ``position``.
    public internal(set) var value: Value
    /// The position of the item.
    public internal(set) var position: Position
    /// The id of the item before it, `nil` for the first item.
    public internal(set) var previous: Value.ID?
    /// The id of the item after it, `nil` for the last item.
    public internal(set) var next: Value.ID?

    /// An item with this position, written into the value.
    init(_ value: Value, _ position: Position) {
        self.value = value
        self.position = position
        self.value.position = position.description
    }

    /// The id of the value.
    public var id: Value.ID {
        value.id
    }

    /// Gives the item a new position, also written into the value.
    mutating func reposition(_ position: Position) {
        value.position = position.description
        self.position = position
    }
}

extension LexicalItem: Sendable where Value: Sendable {}

extension LexicalItem: CustomStringConvertible {
    public var description: String {
        "LexicalItem(id: \(id), position: \"\(position)\")"
    }
}
