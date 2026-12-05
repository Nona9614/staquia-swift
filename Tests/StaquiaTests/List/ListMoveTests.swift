import NonaStaquia
import Testing

/// Moving items: the port of the JavaScript list specs, with `move(_:after:before:)` (`nil` is no neighbor).
@Suite struct ListMoveTests {
    /// Moves an item and returns the error, `nil` when it moved.
    private func move(_ items: inout Rows, _ id: Int, _ after: Int?, _ before: Int?) -> LexicalError<Int>? {
        listError { () throws(LexicalError<Int>) in try items.move(id, after: after, before: before) }
    }

    @Test("lexical_list_move_missing: Should fail to move an item that does not exist")
    func missing() throws {
        var items = try create(1, 2)
        #expect(move(&items, 3, 1, 2) == .notFound(3))
        expectLinks(items, 1, 2)
    }

    @Test("lexical_list_move_missing_neighbor: Should fail to move when a provided neighbor does not exist")
    func missingNeighbor() throws {
        var items = try create(1, 2, 3)
        #expect(listKind(move(&items, 1, 5, 6)) == "not-found")
        #expect(move(&items, 1, 3, 6) == .notFound(6))
        #expect(move(&items, 3, 5, 1) == .notFound(5))
        expectLinks(items, 1, 2, 3)
    }

    @Test("lexical_list_move_without_neighbors: Should fail to move without any neighbor, like JavaScript")
    func withoutNeighbors() throws {
        var items = try create(1, 2)
        let error = move(&items, 1, nil, nil)
        #expect(error == .missingNeighbors(1))
        #expect(listKind(error) == "position")
        expectLinks(items, 1, 2)
    }

    @Test("lexical_list_move_next_to_itself: Should fail to move an item next to itself")
    func nextToItself() throws {
        var items = try create(1, 2, 3)
        #expect(listKind(move(&items, 2, 2, 3)) == "not-adjacent")
        #expect(listKind(move(&items, 2, 1, 2)) == "not-adjacent")
        expectLinks(items, 1, 2, 3)
    }

    @Test("lexical_list_move_not_adjacent: Should fail to move between two items that are not adjacent")
    func notAdjacent() throws {
        var items = try create(1, 2, 3, 4)
        let before = positions(items)
        #expect(move(&items, 4, 1, 3) == .notAdjacent(previous: 1, next: 3))
        #expect(listKind(move(&items, 1, 4, 2)) == "not-adjacent")
        #expect(listKind(move(&items, 2, 3, 1)) == "not-adjacent")
        expectLinks(items, 1, 2, 3, 4)
        #expect(positions(items) == before)
    }

    @Test("lexical_list_move_single_neighbor_not_at_end: Should fail to move to an end when the single neighbor is not at that end")
    func singleNeighborNotAtEnd() throws {
        var items = try create(1, 2, 3)
        #expect(listKind(move(&items, 3, 1, nil)) == "not-adjacent")
        #expect(listKind(move(&items, 1, nil, 3)) == "not-adjacent")
        expectLinks(items, 1, 2, 3)
    }

    @Test("lexical_list_move_adjacent_after_unlink: Should accept neighbors that are only adjacent once the item is unlinked")
    func adjacentAfterUnlink() throws {
        var items = try create(1, 2, 3, 4)
        try items.move(2, after: 3, before: 4)
        expectLinks(items, 1, 3, 2, 4)
        var other = try create(1, 2, 3)
        try other.move(1, after: 3)
        expectLinks(other, 2, 3, 1)
    }

    @Test("lexical_list_move_same_place: Should not change anything when moving an item to its current place")
    func samePlace() throws {
        var items = try create(1, 2, 3)
        let position = try #require(items[id: 2]).position
        try items.move(2, after: 1, before: 3)
        try items.move(1, before: 2)
        try items.move(3, after: 2)
        #expect(items[id: 2]?.position == position)
        expectLinks(items, 1, 2, 3)
    }

    @Test("lexical_list_move_last_to_front: Should move the last item to the front")
    func lastToFront() throws {
        var items = try create(1, 2, 3)
        let item = try items.move(3, before: 1)
        #expect(item.previous == nil)
        #expect(item.next == 1)
        expectLinks(items, 3, 1, 2)
    }

    @Test("lexical_list_move_first_to_end: Should move the first item to the end")
    func firstToEnd() throws {
        var items = try create(1, 2, 3)
        let item = try items.move(1, after: 3)
        #expect(item.previous == 3)
        #expect(item.next == nil)
        expectLinks(items, 2, 3, 1)
    }

    @Test(
        "lexical_list_move_to_middle: Should move the first or the last item between two others",
        arguments: [(1, 2, 3, [2, 1, 3]), (3, 1, 2, [1, 3, 2])])
    func toMiddle(id: Int, after: Int, before: Int, expected: [Int]) throws {
        var items = try create(1, 2, 3)
        try items.move(id, after: after, before: before)
        expectLinks(items, expected)
    }

    @Test("lexical_list_move_swap_pair: Should swap two items in a list of two")
    func swapPair() throws {
        var items = try create(1, 2)
        try items.move(2, before: 1)
        expectLinks(items, 2, 1)
        try items.move(2, after: 1)
        expectLinks(items, 1, 2)
    }

    @Test("lexical_list_move_many: Should keep the list consistent after many consecutive moves")
    func many() throws {
        var items = try create(1, 2, 3, 4, 5)
        var expected = [1, 2, 3, 4, 5]
        let moves: [(Int, Int?, Int?)] = [(5, nil, 1), (1, 4, nil), (3, 5, 2), (2, nil, 5), (4, 5, 3), (1, 2, 5)]
        for (id, after, before) in moves {
            try items.move(id, after: after, before: before)
            expected.removeAll { $0 == id }
            expected.insert(id, at: after.flatMap { expected.firstIndex(of: $0) }.map { $0 + 1 } ?? 0)
            expectLinks(items, expected)
        }
    }

    @Test("lexical_list_move_same_gap: Should insert repeatedly at the same gap without breaking the order")
    func sameGap() throws {
        var expected = Array(1...12)
        var items = try create(expected)
        for _ in 0..<10 {
            let lastID = try #require(items.last).id
            try items.move(lastID, after: expected[0], before: expected[1])
            expected.removeAll { $0 == lastID }
            expected.insert(lastID, at: 1)
            expectLinks(items, expected)
        }
    }

    @Test("lexical_list_move_keeps_selection: Should keep the selection pointing to the moved item")
    func keepsSelection() throws {
        var items = try create(1, 2, 3)
        items.select(1)
        try items.move(1, after: 3)
        #expect(items.selected?.id == 1)
        #expect(items.selected?.position == items.last?.position)
    }
}
