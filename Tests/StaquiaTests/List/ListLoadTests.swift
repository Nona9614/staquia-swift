import Staquia
import Testing

/// Loading rows: the port of the JavaScript `set` specs, with `setUntrusted(_:)` for the untrusted ones.
@Suite struct ListLoadTests {
    private func ids(_ items: [LexicalItem<Row>]) -> [Int] {
        items.map(\.id)
    }

    @Test("lexical_list_set: Should build the list from an array of items")
    func set() throws {
        var items = newList()
        #expect(ids(try items.set([Row(1, "aaaa"), Row(2, "bbbb"), Row(3, "cccc")])).isEmpty)
        expectLinks(items, 1, 2, 3)
        #expect(items[id: 2]?.position.description == "bbbb!")
    }

    @Test("lexical_list_set_trusted_not_ordered: Should reject positions out of order keeping the current content")
    func trustedNotOrdered() throws {
        var items = try create(1, 2)
        let rows = [Row(7, "aaaa"), Row(8, "cccc"), Row(9, "bbbb")]
        let error = listError { () throws(LexicalError<Int>) in try items.set(rows) }
        #expect(error == .notOrdered(index: 2, previous: 8, previousPosition: "cccc", id: 9, position: "bbbb"))
        let message = error?.description ?? ""
        #expect(message.contains("(index 2: id 9 'bbbb' is not after id 8 'cccc')"))
        #expect(message.contains("COLLATE \"C\""))
        expectLinks(items, 1, 2)
    }

    @Test("lexical_list_set_trusted_equal: Should reject equal positions when trusted")
    func trustedEqual() throws {
        var items = try create(1)
        let error = listError { () throws(LexicalError<Int>) in try items.set([Row(7, "bbbb"), Row(8, "bbbb!!")]) }
        #expect(listKind(error) == "not-ordered")
        expectLinks(items, 1)
    }

    @Test(
        "lexical_list_set_trusted_invalid_position: Should reject empty or invalid positions when trusted",
        arguments: ["", "bbbbzzzzzzzzzz", "¼¼¼¼¿!"])
    func trustedInvalidPosition(stored: String) throws {
        var items = try create(1)
        let error = listError { () throws(LexicalError<Int>) in try items.set([Row(7, "aaaa"), Row(8, stored)]) }
        guard case .invalidPosition(8, _) = error else {
            Issue.record("Expected an invalid position of 8, got \(String(describing: error)).")
            return
        }
        expectLinks(items, 1)
    }

    @Test("lexical_list_set_untrusted_foreign_characters: Should repair positions with characters of another system")
    func untrustedForeignCharacters() throws {
        var items = newList()
        #expect(ids(try items.setUntrusted([Row(1, "¼¼¼¼¼!"), Row(2, "bbbb"), Row(3, "aaAa")])) == [1, 3])
        expectLinks(items, 2, 1, 3)
    }

    @Test("lexical_list_set_untrusted_sorted: Should not affect any item on sorted untrusted input")
    func untrustedSorted() throws {
        var items = newList()
        #expect(ids(try items.setUntrusted([Row(1, "aaaa"), Row(2, "bbbb")])).isEmpty)
        expectLinks(items, 1, 2)
    }

    @Test("lexical_list_set_untrusted_out_of_order: Should sort untrusted input by position without changing any position")
    func untrustedOutOfOrder() throws {
        var items = newList()
        let rows = [Row(1, "cccc"), Row(2, "aaaa"), Row(3, "dddd"), Row(4, "bbbb")]
        #expect(ids(try items.setUntrusted(rows)).isEmpty)
        expectLinks(items, 2, 4, 1, 3)
    }

    @Test("lexical_list_set_untrusted_equal: Should keep the first equal position and repair the others right after it")
    func untrustedEqual() throws {
        var items = newList()
        let rows = [Row(1, "aaaa"), Row(2, "bbbb"), Row(3, "bbbb"), Row(4, "bbbb!!"), Row(5, "cccc")]
        let affected = try items.setUntrusted(rows)
        #expect(ids(affected) == [3, 4])
        for item in affected {
            #expect(item.value.position == item.position.description)
        }
        expectLinks(items, 1, 2, 3, 4, 5)
    }

    @Test("lexical_list_set_untrusted_missing_positions: Should append empty and invalid positions at the end in the incoming order")
    func untrustedMissingPositions() throws {
        var items = newList()
        let rows = [Row(1, ""), Row(2, "bbbb"), Row(3, "bbbbzzzzzzzzzz"), Row(4, "aaaa")]
        #expect(ids(try items.setUntrusted(rows)) == [1, 3])
        expectLinks(items, 4, 2, 1, 3)
    }

    @Test("lexical_list_set_untrusted_no_positions: Should give positions from the start when none is valid")
    func untrustedNoPositions() throws {
        var items = newList()
        #expect(ids(try items.setUntrusted([Row(1), Row(2), Row(3)])) == [1, 2, 3])
        expectLinks(items, 1, 2, 3)
        #expect(try items.first?.position.description == positionAt(0))
    }

    @Test("lexical_list_set_untrusted_many_equal: Should repair many equal positions keeping them short")
    func untrustedManyEqual() throws {
        let rows = (0..<31).map { Row($0, "bbbb") } + [Row(31, "bbbc")]
        var items = newList()
        #expect(try items.setUntrusted(rows).count == 30)
        expectLinks(items, rows.map(\.id))
    }

    @Test("lexical_list_set_untrusted_respace: Should space every position again when there is no room to repair")
    func untrustedRespace() throws {
        var items = newList()
        #expect(ids(try items.setUntrusted([Row(1, "zzzz"), Row(2, "zzzz")])) == [1, 2])
        expectLinks(items, 1, 2)
        #expect(try items.first?.position.description == positionAt(0))
    }

    @Test("lexical_list_set_invalid_ids: Should reject duplicated ids, trusted or not")
    func invalidIds() throws {
        var items = try create(1, 2)
        let rows = [Row(7, "aaaa"), Row(7, "bbbb")]
        #expect(listError { () throws(LexicalError<Int>) in try items.set(rows) } == .duplicateID(7))
        #expect(listError { () throws(LexicalError<Int>) in try items.setUntrusted(rows) } == .duplicateID(7))
        expectLinks(items, 1, 2)
    }

    @Test("lexical_list_set_replaces: Should replace the previous content, also with an empty array")
    func replaces() throws {
        var items = try create(1, 2, 3)
        items.select(1)
        try items.set([Row(7, "aaaa"), Row(8, "bbbb")])
        expectLinks(items, 7, 8)
        #expect(!items.contains(id: 1))
        #expect(items.selected == nil)
        try items.set([])
        expectLinks(items)
    }

    @Test("lexical_list_set_takes_any_sequence: A set or a lazy sequence works like an array")
    func takesAnySequence() throws {
        var items = newList()
        try items.set([1, 2].lazy.map { Row($0, $0 == 1 ? "aaaa" : "bbbb") })
        expectLinks(items, 1, 2)
        try items.setUntrusted(Set([Row(3, "cccc")]))
        expectLinks(items, 3)
    }

    @Test("lexical_list_set_then_mutate: Should allow push, delete and move after setting an array")
    func thenMutate() throws {
        var items = newList()
        try items.set([Row(1, "aaaa"), Row(2, "bbbb")])
        try items.append(Row(3))
        expectLinks(items, 1, 2, 3)
        try items.move(3, before: 1)
        expectLinks(items, 3, 1, 2)
        try items.remove(id: 1)
        expectLinks(items, 3, 2)
        items.removeAll()
        expectLinks(items)
    }
}
