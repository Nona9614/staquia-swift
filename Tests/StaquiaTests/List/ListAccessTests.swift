import NonaStaquia
import Testing

/// Finding, selecting, indexing and deleting: the port of the JavaScript list specs.
@Suite struct ListAccessTests {
    @Test("lexical_list_find: Should find existing items and return nil for missing ones")
    func find() throws {
        let items = try create(1, 2, 3)
        #expect(items[id: 2]?.id == 2)
        #expect(items[id: 4] == nil)
        #expect(items.contains(id: 2))
        #expect(!items.contains(id: 4))
    }

    @Test("lexical_list_select: Should select an item and clear the selection with a missing id")
    func select() throws {
        var items = try create(1, 2, 3)
        #expect(items.select(2)?.id == 2)
        #expect(items.selected?.id == 2)
        #expect(items.select(4) == nil)
        #expect(items.selected == nil)
        items.select(1)
        items.deselect()
        #expect(items.selected == nil)
    }

    @Test("lexical_list_at: Should return the item at the given index")
    func at() throws {
        let items = try create(10, 20, 30)
        #expect((0..<3).map { items.item(at: $0)?.id } == [10, 20, 30])
        #expect(items.item(at: 3) == nil)
        #expect(items.item(at: -1) == nil)
    }

    @Test("lexical_list_delete_missing: Should fail to delete an item that does not exist")
    func deleteMissing() throws {
        var items = try create(1, 2)
        #expect(listError { () throws(LexicalError<Int>) in try items.remove(id: 3) } == .notFound(3))
        expectLinks(items, 1, 2)
    }

    @Test(
        "lexical_list_delete: Should delete the only, the first, the last and a middle item",
        arguments: [([1], 1, []), ([1, 2, 3], 1, [2, 3]), ([1, 2, 3], 3, [1, 2]), ([1, 2, 3], 2, [1, 3])])
    func delete(ids: [Int], removed: Int, remaining: [Int]) throws {
        var items = try create(ids)
        #expect(try items.remove(id: removed).id == removed)
        expectLinks(items, remaining)
    }

    @Test("lexical_list_delete_all: Should delete every item one by one")
    func deleteAll() throws {
        var items = try create(1, 2, 3, 4, 5)
        var remaining = [1, 2, 3, 4, 5]
        for id in [3, 1, 5, 2, 4] {
            try items.remove(id: id)
            remaining.removeAll { $0 == id }
            expectLinks(items, remaining)
        }
    }

    @Test("lexical_list_delete_twice: Should not delete the same item twice")
    func deleteTwice() throws {
        var items = try create(1, 2)
        try items.remove(id: 1)
        #expect(listError { () throws(LexicalError<Int>) in try items.remove(id: 1) } == .notFound(1))
        expectLinks(items, 2)
    }

    @Test("lexical_list_delete_clears_the_selection: Should clear the selection when the selected item is deleted")
    func deleteClearsTheSelection() throws {
        var items = try create(1, 2)
        items.select(1)
        try items.remove(id: 1)
        #expect(items.selected == nil)
    }

    @Test("lexical_list_push_after_delete: Should keep appending after the new last item once the tail is deleted")
    func pushAfterDelete() throws {
        var items = try create(1, 2, 3)
        try items.remove(id: 3)
        let added = try items.append(Row(4))
        #expect(try added.position.description == positionAt(2))
        expectLinks(items, 1, 2, 4)
    }

    @Test("lexical_list_push_after_emptied: Should accept new items after the list was emptied")
    func pushAfterEmptied() throws {
        var items = try create(1, 2)
        try items.remove(id: 1)
        try items.remove(id: 2)
        try items.append(Row(3))
        try items.append(Row(4))
        expectLinks(items, 3, 4)
    }

    @Test("lexical_list_update: Should change a value but never its position")
    func update() throws {
        struct Task: Positioned {
            let id: Int
            var title: String
            var position = ""
        }
        var items = LexicalList<Task>(system: specSystem())
        try items.append(Task(id: 1, title: "Write"))
        let position = try #require(items[id: 1]).position
        #expect(items.update(1) { $0.title = "Review"; $0.position = "zzzz" })
        #expect(!items.update(2) { $0.title = "Missing" })
        #expect(items[id: 1]?.value.title == "Review")
        #expect(items[id: 1]?.value.position == position.description)
        #expect(items[id: 1]?.position == position)
    }
}
