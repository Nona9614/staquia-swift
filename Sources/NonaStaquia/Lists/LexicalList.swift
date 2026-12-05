/// Keeps the order of your values and their positions in sync (JavaScript, Rust and Java `LexicalList`).
///
/// Every value has an id (``Positioned`` refines `Identifiable`) and a position string the list writes. Add, move and
/// remove values: the list gives each one a position that keeps the order, changing only the moved item, so only one
/// row is written to the database per change. Iterating the list goes from the first item to the last.
///
/// The list is a value type, like the standard collections. When an operation fails it throws a ``LexicalError`` and
/// changes nothing.
///
/// ```swift
/// var list = LexicalList<Todo>(system: .alphabet)
/// try list.append(Todo(id: 1, title: "Write"))
/// try list.append(Todo(id: 2, title: "Review"))
/// try list.move(2, before: 1)  // only task 2 gets a new position
/// list.map(\.value.title)       // ["Review", "Write"]
/// ```
public struct LexicalList<Value: Positioned> {
    /// The number of items ``repair(_:reach:)`` respaces on each side of the item at first.
    public static var defaultReach: Int { 8 }

    /// The system that creates the positions.
    public internal(set) var system: Staquia
    var items: [Value.ID: LexicalItem<Value>] = [:]
    var firstID: Value.ID?
    var lastID: Value.ID?
    var selectedID: Value.ID?

    /// An empty list whose positions are created by `system`.
    public init(system: Staquia = Staquia()) {
        self.system = system
    }

    /// The number of items.
    public var count: Int {
        items.count
    }

    /// Whether the list has no items.
    public var isEmpty: Bool {
        items.isEmpty
    }

    /// The first item, the one with the smallest position.
    public var first: LexicalItem<Value>? {
        firstID.flatMap { items[$0] }
    }

    /// The last item, the one with the biggest position.
    public var last: LexicalItem<Value>? {
        lastID.flatMap { items[$0] }
    }

    /// The item with this id, `nil` when there is none. Finding by id doesn't walk the list.
    public subscript(id id: Value.ID) -> LexicalItem<Value>? {
        items[id]
    }

    /// Whether the list has an item with this id.
    public func contains(id: Value.ID) -> Bool {
        items[id] != nil
    }

    /// The item at this index of the order, `nil` when it is out of the list. It walks the list from the first item.
    public func item(at index: Int) -> LexicalItem<Value>? {
        guard index >= 0 else { return nil }
        var iterator = dropFirst(index).makeIterator()
        return iterator.next()
    }

    /// Changes the value of an item, for example to edit its title, keeping its id and its position. Returns `false`
    /// (and changes nothing) when there is no such item or `body` changed the id.
    @discardableResult
    public mutating func update(_ id: Value.ID, _ body: (inout Value) throws -> Void) rethrows -> Bool {
        guard var item = items[id] else { return false }
        var value = item.value
        try body(&value)
        guard value.id == id else { return false }
        value.position = item.position.description
        item.value = value
        items[id] = item
        return true
    }
}

extension LexicalList: Sendable where Value: Sendable {}

extension LexicalList: Sequence {
    /// Walks the items from the first to the last.
    public struct Iterator: IteratorProtocol {
        let items: [Value.ID: LexicalItem<Value>]
        var current: Value.ID?
        var remaining: Int

        public mutating func next() -> LexicalItem<Value>? {
            guard remaining > 0, let id = current, let item = items[id] else { return nil }
            current = item.next
            remaining -= 1
            return item
        }
    }

    public func makeIterator() -> Iterator {
        Iterator(items: items, current: firstID, remaining: items.count)
    }

    public var underestimatedCount: Int {
        items.count
    }
}

extension LexicalList: CustomStringConvertible {
    public var description: String {
        "[" + map { "\($0.id)=\($0.position)" }.joined(separator: ", ") + "]"
    }
}
