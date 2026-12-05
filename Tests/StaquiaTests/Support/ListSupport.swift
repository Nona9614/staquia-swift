import NonaStaquia
import Testing

/// A row of the list tests.
struct Row: Positioned, Hashable, Sendable {
    let id: Int
    var position: String

    init(_ id: Int, _ position: String = "") {
        self.id = id
        self.position = position
    }
}

typealias Rows = LexicalList<Row>

/// An empty list of the spec system.
func newList() -> Rows {
    Rows(system: specSystem())
}

/// A list with these ids appended in order.
func create(_ ids: Int...) throws -> Rows {
    try create(ids)
}

func create(_ ids: [Int]) throws -> Rows {
    var items = newList()
    for id in ids {
        try items.append(Row(id))
    }
    return items
}

/// The position string `offset` places after `start`.
func positionAt(_ offset: Int) throws -> String {
    let sut = specSystem()
    var current = try sut.start()
    for _ in 0..<offset {
        current = try sut.next(current)
    }
    return current.description
}

/// The error of a list operation, `nil` when it succeeds.
func listError<T>(_ body: () throws(LexicalError<Int>) -> T) -> LexicalError<Int>? {
    if case .failure(let error) = Result<T, LexicalError<Int>>(catching: body) {
        return error
    }
    return nil
}

/// The kind of a list error, the names of the fixtures.
func listKind(_ error: LexicalError<Int>?) -> String? {
    switch error {
    case nil: nil
    case .position, .invalidPosition, .missingNeighbors: "position"
    case .notFound: "not-found"
    case .notAdjacent, .selfNeighbor: "not-adjacent"
    case .duplicateID: "duplicate-id"
    case .notOrdered: "not-ordered"
    }
}

func positions(_ items: Rows) -> [String] {
    items.map(\.position.description)
}

func order(_ items: Rows) -> [Int] {
    items.map(\.id)
}

/// The links, the iteration in both directions, the indexes and the order of the positions agree.
func expectLinks(_ items: Rows, _ expected: Int..., sourceLocation: SourceLocation = #_sourceLocation) {
    expectLinks(items, expected, sourceLocation: sourceLocation)
}

func expectLinks(_ items: Rows, _ expected: [Int], sourceLocation: SourceLocation = #_sourceLocation) {
    #expect(items.count == expected.count, sourceLocation: sourceLocation)
    #expect(items.isEmpty == expected.isEmpty, sourceLocation: sourceLocation)
    guard let first = items.first, let last = items.last else {
        #expect(expected.isEmpty, sourceLocation: sourceLocation)
        #expect(Array(items).isEmpty, sourceLocation: sourceLocation)
        return
    }
    #expect(first.id == expected.first, sourceLocation: sourceLocation)
    #expect(last.id == expected.last, sourceLocation: sourceLocation)
    #expect(first.previous == nil, sourceLocation: sourceLocation)
    #expect(last.next == nil, sourceLocation: sourceLocation)
    var forward: [Int] = []
    var walker: Int? = first.id
    while let id = walker, forward.count <= expected.count {
        forward.append(id)
        walker = items[id: id]?.next
    }
    #expect(forward == expected, sourceLocation: sourceLocation)
    var backward: [Int] = []
    walker = last.id
    while let id = walker, backward.count <= expected.count {
        backward.append(id)
        walker = items[id: id]?.previous
    }
    #expect(Array(backward.reversed()) == expected, sourceLocation: sourceLocation)
    #expect(order(items) == expected, sourceLocation: sourceLocation)
    for (index, id) in expected.enumerated() {
        #expect(items.item(at: index)?.id == id, sourceLocation: sourceLocation)
        #expect(items.contains(id: id), sourceLocation: sourceLocation)
    }
    let every = Array(items)
    for item in every {
        #expect(item.value.position == item.position.description, sourceLocation: sourceLocation)
    }
    for (left, right) in zip(every, every.dropFirst()) {
        expectBefore(left.position, right.position, sourceLocation: sourceLocation)
    }
}

/// Moves new items into the gap after `anchor` until it is full. Returns the last item placed and the one that failed.
func exhaust(_ items: inout Rows, _ anchor: Int, _ following: Int?) throws -> (placed: Int, failed: Int) {
    var previous = anchor
    for id in 1000..<2000 {
        try items.append(Row(id))
        if let error = listError({ () throws(LexicalError<Int>) in try items.move(id, after: previous, before: following) }) {
            #expect(listKind(error) == "position")
            return (previous, id)
        }
        previous = id
    }
    Issue.record("The gap was never exhausted.")
    return (previous, 0)
}

/// mulberry32, the generator of the JavaScript tests.
struct Mulberry32 {
    private var state: UInt32

    init(_ seed: UInt32) {
        state = seed
    }

    mutating func next() -> Double {
        state &+= 0x6D2B_79F5
        let seed = state
        var t = (seed ^ (seed >> 15)) &* (1 | seed)
        t = (t &+ ((t ^ (t >> 7)) &* (61 | t))) ^ t
        return Double(t ^ (t >> 14)) / 4_294_967_296.0
    }

    mutating func pick(_ values: [Int]) -> Int {
        values[Int(next() * Double(values.count))]
    }
}
