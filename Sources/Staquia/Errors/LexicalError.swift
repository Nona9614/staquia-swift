/// Why an operation of a ``LexicalList`` failed. `ID` is the type of the ids, so the error tells which item caused it.
///
/// When an operation fails, neither the list nor its items are changed, so it is safe to fix the cause and try again.
///
/// ```swift
/// do {
///     try list.move(3, before: 2)
/// } catch .notAdjacent(let previous, let next) {
///     // 2 is not the first task, so it can't be the only neighbor of a move to the start
/// } catch {
///     print(error)
/// }
/// ```
public enum LexicalError<ID: Hashable & Sendable>: Error, Hashable, CustomStringConvertible {
    /// A position could not be created.
    case position(PositionError)
    /// There is no item with this id.
    case notFound(ID)
    /// The item is already in the list.
    case duplicateID(ID)
    /// ``LexicalList/move(_:after:before:)`` received no neighbor.
    case missingNeighbors(ID)
    /// ``LexicalList/move(_:after:before:)`` received the item itself as a neighbor.
    case selfNeighbor(ID)
    /// The neighbors given to ``LexicalList/move(_:after:before:)`` are not next to each other (with one neighbor: it
    /// is not the first or the last item).
    case notAdjacent(previous: ID?, next: ID?)
    /// ``LexicalList/set(_:)`` received an item without a valid position (the reason is `nil` when it is empty), use
    /// ``LexicalList/setUntrusted(_:)`` to repair it.
    case invalidPosition(ID, reason: PositionError?)
    /// ``LexicalList/set(_:)`` received positions that are not in ascending order, use ``LexicalList/setUntrusted(_:)``
    /// to sort and repair them. Holds the index of the first item out of order, the id before it and its id.
    case notOrdered(index: Int, previous: ID, id: ID)

    public var description: String {
        switch self {
        case .position(let error):
            return error.description
        case .notFound(let id):
            return "The item was not found using the id '\(id)'."
        case .duplicateID(let id):
            return "The item id '\(id)' already exists in the list."
        case .missingNeighbors(let id):
            return "At least the previous or next item must be provided to move the item (id: \(id))."
        case .selfNeighbor(let id):
            return "The item (id: \(id)) can't be moved next to itself."
        case .notAdjacent(let previous?, let next?):
            return "The previous item (id: \(previous)) and next item (id: \(next)) are not adjacent."
        case .notAdjacent(let previous?, nil):
            return "The previous item (id: \(previous)) is not the last item, a next item must be provided."
        case .notAdjacent(nil, let next?):
            return "The next item (id: \(next)) is not the first item, a previous item must be provided."
        case .notAdjacent(nil, nil):
            return "The neighbors are not adjacent."
        case .invalidPosition(let id, let reason):
            let why = reason?.description ?? "The position is empty."
            return "The item (id: \(id)) has an invalid position. \(why) Use 'setUntrusted' to repair it."
        case .notOrdered(let index, let previous, let id):
            return "The positions are not in ascending order (index \(index): id \(id) is not after id \(previous)). "
                + "Use 'setUntrusted' to sort and repair them."
        }
    }
}
