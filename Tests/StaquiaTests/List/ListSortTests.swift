import NonaStaquia
import Testing

/// Sorting, rebalancing and repairing: the port of the JavaScript list specs.
@Suite struct ListSortTests {
    /// `N` has one digit from "a" to "c": sorting has room for "b!" and "c!" only.
    private func noRoom() throws -> Rows {
        var items = Rows(system: try Staquia(zero: "!", first: "a", last: "c", ln: 1, lz: 3, threshold: 0))
        try items.set([Row(1, "a!"), Row(2, "b!"), Row(3, "c!")])
        return items
    }

    private func ids(_ items: [LexicalItem<Row>]) -> [Int] {
        items.map(\.id)
    }

    private func stacked(_ count: Int) throws -> [String] {
        try (0..<count).map(positionAt)
    }

    @Test("lexical_list_sort_empty: Should sort an empty list without errors")
    func sortEmpty() throws {
        var items = newList()
        #expect(ids(try items.sort { $0.id < $1.id }).isEmpty)
        expectLinks(items)
    }

    @Test("lexical_list_sort_already_sorted: Should not affect any item when the list is already sorted")
    func sortAlreadySorted() throws {
        var items = try create(1, 2, 3)
        #expect(ids(try items.sort { $0.id < $1.id }).isEmpty)
        expectLinks(items, 1, 2, 3)
    }

    @Test("lexical_list_sort_reverse: Should reverse the list, relinking items and reporting changed positions")
    func sortReverse() throws {
        var items = try create(1, 2, 3)
        #expect(ids(try items.sort { $0.id > $1.id }) == [3, 1])
        expectLinks(items, 3, 2, 1)
        #expect(positions(items) == (try stacked(3)))
    }

    @Test("lexical_list_sort_is_stable: Should keep the order of equal values")
    func sortIsStable() throws {
        var items = try create(1, 2, 3, 4)
        try items.sort { $0.id % 2 < $1.id % 2 }
        expectLinks(items, 2, 4, 1, 3)
    }

    @Test("lexical_list_sort_after_moves: Should normalize positions after moves when rebalancing")
    func sortAfterMoves() throws {
        var items = try create(1, 2, 3, 4)
        try items.move(4, after: 1, before: 2)
        try items.move(1, after: 3)
        expectLinks(items, 4, 2, 3, 1)
        try items.rebalance()
        expectLinks(items, 4, 2, 3, 1)
        #expect(positions(items) == (try stacked(4)))
    }

    @Test("lexical_list_sort_without_room: Should not change the list nor the values when the system has no room")
    func sortWithoutRoom() throws {
        let operations: [(inout Rows) throws(LexicalError<Int>) -> Void] = [
            { (items: inout Rows) throws(LexicalError<Int>) in _ = try items.sort { $0.id > $1.id } },
            { (items: inout Rows) throws(LexicalError<Int>) in _ = try items.rebalance() },
            { (items: inout Rows) throws(LexicalError<Int>) in _ = try items.repair(2) },
        ]
        for operation in operations {
            var items = try noRoom()
            let error = listError { () throws(LexicalError<Int>) in try operation(&items) }
            #expect(listKind(error) == "position")
            expectLinks(items, 1, 2, 3)
            #expect(positions(items) == ["a!", "b!", "c!"])
            #expect(items.map(\.value.position) == ["a!", "b!", "c!"])
        }
    }

    @Test("lexical_list_rebalance: Should rebalance keeping the order and report only the changed positions")
    func rebalance() throws {
        var items = try create(1, 2, 3)
        try items.move(3, after: 1, before: 2)
        // The first item keeps the start position so it must not be reported
        #expect(ids(try items.rebalance()) == [3, 2])
        expectLinks(items, 1, 3, 2)
        #expect(positions(items) == (try stacked(3)))
    }

    @Test("lexical_list_repair: Should repair an exhausted gap changing only the items near it")
    func repair() throws {
        var items = try create(Array(1...40))
        let exhausted = try exhaust(&items, 10, 11)
        let before = order(items)
        let affected = try items.repair(exhausted.placed)
        #expect((1...17).contains(affected.count))
        for item in affected {
            #expect(item.position.count <= 6)
        }
        expectLinks(items, before)
        try items.move(exhausted.failed, after: exhausted.placed, before: 11)
    }

    @Test("lexical_list_repair_spaced: Should not change the positions that are already spaced")
    func repairSpaced() throws {
        let expected = Array(1...40)
        var items = try create(expected)
        #expect(ids(try items.repair(20)).isEmpty)
        expectLinks(items, expected)
    }

    @Test("lexical_list_repair_at_an_end: Should stack the positions from the other side when the window reaches an end")
    func repairAtAnEnd() throws {
        var items = try create(Array(1...20))
        let exhausted = try exhaust(&items, 1, 2)
        let before = order(items)
        let affected = try items.repair(exhausted.placed)
        #expect(!affected.isEmpty)
        for item in affected {
            #expect(item.position.count == 5)
        }
        expectLinks(items, before)
        try items.move(exhausted.failed, after: exhausted.placed, before: 2)
    }

    @Test("lexical_list_repair_whole_list: Should rebalance when the window covers the whole list")
    func repairWholeList() throws {
        var items = try create(1, 2, 3)
        try items.move(3, after: 1, before: 2)
        #expect(ids(try items.repair(3)) == [3, 2])
        expectLinks(items, 1, 3, 2)
        #expect(positions(items) == (try stacked(3)))
    }

    @Test("lexical_list_repair_reach: Should grow the window until the items fit")
    func repairReach() throws {
        var items = try create(Array(1...40))
        let exhausted = try exhaust(&items, 10, 11)
        let before = order(items)
        try items.repair(exhausted.placed, reach: 0)
        expectLinks(items, before)
        try items.move(exhausted.failed, after: exhausted.placed, before: 11)
    }

    @Test("lexical_list_repair_not_found: Should fail with NotFound when there is no item with the id")
    func repairNotFound() throws {
        var items = try create(1, 2)
        #expect(listError { () throws(LexicalError<Int>) in try items.repair(3) } == .notFound(3))
        expectLinks(items, 1, 2)
    }
}
