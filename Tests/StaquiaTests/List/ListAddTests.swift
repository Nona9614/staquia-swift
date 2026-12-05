import NonaStaquia
import Testing

/// Adding items: the port of the JavaScript list specs, with `push` and `unshift` named `append` and `prepend`.
@Suite struct ListAddTests {
    @Test("lexical_list_new_is_empty: A new list should be empty")
    func newIsEmpty() {
        let items = newList()
        expectLinks(items)
        #expect(items.selected == nil)
        #expect(items.item(at: 0) == nil)
        #expect(items.item(at: -1) == nil)
    }

    @Test("lexical_list_push_item_to_empty_list: Should push a single item to an empty list")
    func pushItemToEmptyList() throws {
        var items = newList()
        let item = try items.append(Row(1))
        let start = try positionAt(0)
        #expect(item.id == 1)
        #expect(item.position.description == start)
        #expect(item.value.position == start)
        #expect(items[id: 1]?.value.position == start)
        #expect(item.previous == nil)
        #expect(item.next == nil)
        expectLinks(items, 1)
    }

    @Test("lexical_list_push_multiple_items: Should push multiple items, linking them in both directions")
    func pushMultipleItems() throws {
        let items = try create(1, 2, 3)
        let first = try #require(items[id: 1])
        let second = try #require(items[id: 2])
        let third = try #require(items[id: 3])
        #expect(first.previous == nil && first.next == 2)
        #expect(second.previous == 1 && second.next == 3)
        #expect(third.previous == 2 && third.next == nil)
        let expected = try (0..<3).map(positionAt)
        #expect(positions(items) == expected)
        expectLinks(items, 1, 2, 3)
    }

    @Test("lexical_list_push_ignores_incoming_position: Should ignore the incoming position and always append at the tail")
    func pushIgnoresIncomingPosition() throws {
        var items = try create(1)
        let added = try items.append(Row(2, "aaaa"))
        let second = try positionAt(1)
        #expect(added.position.description == second)
        expectLinks(items, 1, 2)
    }

    @Test("lexical_list_push_many_items: Should push many items keeping the list consistent")
    func pushManyItems() throws {
        let ids = Array(1...50)
        expectLinks(try create(ids), ids)
    }

    @Test("lexical_list_push_invalid_id: Should reject items with a repeated id, leaving the list unchanged")
    func pushInvalidId() throws {
        var items = try create(1)
        #expect(listError { () throws(LexicalError<Int>) in try items.append(Row(1)) } == .duplicateID(1))
        #expect(listError { () throws(LexicalError<Int>) in try items.prepend(Row(1)) } == .duplicateID(1))
        expectLinks(items, 1)
    }

    @Test("lexical_list_unshift_multiple_items: Should unshift multiple items, linking them in both directions")
    func unshiftMultipleItems() throws {
        var items = newList()
        for id in [1, 2, 3] {
            try items.prepend(Row(id))
        }
        let start = try positionAt(0)
        #expect(items[id: 1]?.position.description == start)
        expectLinks(items, 3, 2, 1)
    }

    @Test("lexical_list_unshift_ignores_incoming_position: Should ignore the incoming position and always insert at the head")
    func unshiftIgnoresIncomingPosition() throws {
        var items = try create(1)
        let expected = try specSystem().previous(try #require(items[id: 1]).position).description
        let added = try items.prepend(Row(2, "zzzz"))
        #expect(added.position.description == expected)
        expectLinks(items, 2, 1)
    }

    @Test("lexical_list_unshift_many_items: Should unshift many items keeping the list consistent")
    func unshiftManyItems() throws {
        var items = newList()
        for id in 1...50 {
            try items.prepend(Row(id))
        }
        expectLinks(items, Array((1...50).reversed()))
    }

    @Test("lexical_list_unshift_and_push: Should mix push and unshift keeping the list consistent")
    func unshiftAndPush() throws {
        var items = newList()
        try items.append(Row(1))
        try items.prepend(Row(2))
        try items.append(Row(3))
        try items.prepend(Row(4))
        expectLinks(items, 4, 2, 1, 3)
    }

    @Test("lexical_list_unshift_after_mutations: Should keep unshifting after the first item is deleted or moved")
    func unshiftAfterMutations() throws {
        var items = try create(1, 2, 3)
        try items.remove(id: 1)
        try items.prepend(Row(4))
        expectLinks(items, 4, 2, 3)
        try items.move(3, before: 4)
        try items.prepend(Row(5))
        expectLinks(items, 5, 3, 4, 2)
    }

    @Test("lexical_list_unshift_after_emptied: Should accept unshifted items after the list was emptied")
    func unshiftAfterEmptied() throws {
        var items = try create(1)
        try items.remove(id: 1)
        try items.prepend(Row(2))
        try items.prepend(Row(3))
        expectLinks(items, 3, 2)
    }

    @Test("lexical_list_is_a_value: Should copy the list on assignment, like the standard collections")
    func isAValue() throws {
        let items = try create(1, 2)
        var copy = items
        try copy.append(Row(3))
        try copy.move(1, after: 3)
        expectLinks(items, 1, 2)
        expectLinks(copy, 2, 3, 1)
    }
}
