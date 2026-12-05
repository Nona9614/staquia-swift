import NonaStaquia
import Testing

/// The ends, the ids, random operations and edge cases: the port of the JavaScript list specs.
@Suite struct ListIntegrityTests {
    /// A row with a string id.
    private struct Named: Positioned {
        let id: String
        var position = ""
    }

    private func expectEnds(_ items: Rows, sourceLocation: SourceLocation = #_sourceLocation) throws {
        let head = try items.head()
        let first = try #require(items.first).position
        #expect(try head == specSystem().previous(first), sourceLocation: sourceLocation)
        expectBefore(head, first, sourceLocation: sourceLocation)
        let tail = try items.tail()
        let last = try #require(items.last).position
        #expect(try tail == specSystem().next(last), sourceLocation: sourceLocation)
        expectBefore(last, tail, sourceLocation: sourceLocation)
    }

    @Test("lexical_list_ends: The head and the tail follow the first and the last item and change nothing")
    func ends() throws {
        let start = try positionAt(0)
        #expect(try newList().head().description == start)
        #expect(try newList().tail().description == start)
        var items = try create(1, 2, 3)
        let before = positions(items)
        try expectEnds(items)
        #expect(try items.tail().description == positionAt(3))
        #expect(positions(items) == before)
        try items.remove(id: 1)
        try items.move(2, after: 3)
        try expectEnds(items)
        var loaded = newList()
        try loaded.set([Row(1, "bbbb"), Row(2, "cccc")])
        try expectEnds(loaded)
    }

    @Test("lexical_list_randomized: Should keep the list consistent against a reference array on random operations")
    func randomized() throws {
        var random = Mulberry32(0x5EED)
        var items = newList()
        var reference: [Int] = []
        var nextID = 0
        for _ in 0..<400 {
            let roll = random.next()
            if reference.count < 2 || roll < 0.25 {
                try items.append(Row(nextID))
                reference.append(nextID)
                nextID += 1
            } else if roll < 0.45 {
                try items.prepend(Row(nextID))
                reference.insert(nextID, at: 0)
                nextID += 1
            } else if roll < 0.6 {
                let id = random.pick(reference)
                try items.remove(id: id)
                reference.removeAll { $0 == id }
            } else {
                let id = random.pick(reference)
                var others = reference.filter { $0 != id }
                let gap = Int(random.next() * Double(others.count + 1))
                let after = gap > 0 ? others[gap - 1] : nil
                let before = gap < others.count ? others[gap] : nil
                if let error = listError({ () throws(LexicalError<Int>) in try items.move(id, after: after, before: before) }) {
                    #expect(listKind(error) == "position")
                    expectLinks(items, reference)
                    try items.rebalance()
                } else {
                    others.insert(id, at: gap)
                    reference = others
                }
            }
            expectLinks(items, reference)
        }
    }

    @Test("lexical_list_zero_and_string_ids: Should work with id 0 and with string ids, the empty one included")
    func zeroAndStringIds() throws {
        var items = try create(0, 1, 2)
        try items.move(2, after: 0, before: 1)
        try items.repair(2)
        expectLinks(items, 0, 2, 1)
        try items.move(0, after: 1)
        expectLinks(items, 2, 1, 0)
        var named = LexicalList<Named>(system: specSystem())
        for name in ["", "a", "b", "c"] {
            try named.append(Named(id: name))
        }
        try named.remove(id: "a")
        try named.move("", after: "b", before: "c")
        try named.prepend(Named(id: "d"))
        #expect(named.map(\.id) == ["d", "b", "", "c"])
        let empty = try #require(named[id: ""])
        #expect(empty.previous == "b")
        #expect(empty.next == "c")
    }

    @Test("lexical_list_move_changes_single_position: Should only change the position of the moved item")
    func moveChangesSinglePosition() throws {
        var items = try create(1, 2, 3, 4, 5)
        let moves: [(Int, Int?, Int?)] = [(5, 1, 2), (1, 4, nil), (3, 4, 1), (2, nil, 5)]
        for (id, after, before) in moves {
            let old = (1...5).map { items[id: $0]?.value.position }
            try items.move(id, after: after, before: before)
            let now = (1...5).map { items[id: $0]?.value.position }
            for other in 1...5 {
                #expect((other == id) == (now[other - 1] != old[other - 1]))
            }
        }
    }

    @Test("lexical_list_rebuild_from_stored_positions: Should rebuild the same list from the stored positions sorted as strings")
    func rebuildFromStoredPositions() throws {
        var items = try create(1, 2, 3, 4, 5, 6)
        try items.move(6, after: 1, before: 2)
        try items.move(2, before: 1)
        try items.prepend(Row(7))
        try items.remove(id: 4)
        try items.move(7, after: 3, before: 5)
        try items.move(1, after: 6, before: 3)
        let expected = [2, 6, 1, 3, 7, 5]
        expectLinks(items, expected)
        // The rows of a database, ORDER BY position (a binary collation: the codes of the characters)
        let records = items.map(\.value).sorted {
            $0.position.unicodeScalars.lexicographicallyPrecedes($1.position.unicodeScalars)
        }
        var reloaded = newList()
        try reloaded.set(records)
        expectLinks(reloaded, expected)
    }

    @Test("lexical_list_threshold_and_rebalance: Should fail without changes when a gap is exhausted and recover after rebalancing")
    func thresholdAndRebalance() throws {
        var items = try create(1, 2, 3)
        var order = [1, 2, 3]
        var exhausted = false
        for _ in 0..<500 {
            let first = try #require(items.first)
            let last = try #require(items.last)
            let before = positions(items)
            let error = listError { () throws(LexicalError<Int>) in
                try items.move(last.id, after: first.id, before: first.next)
            }
            if let error {
                expectLinks(items, order)
                #expect(positions(items) == before)
                guard case .position(let cause) = error else {
                    Issue.record("Expected a position error, got \(error).")
                    break
                }
                #expect(cause.isThresholdReached)
                exhausted = true
                break
            }
            order.removeAll { $0 == last.id }
            order.insert(last.id, at: 1)
            expectLinks(items, order)
        }
        #expect(exhausted, "The gap was never exhausted.")
        try items.rebalance()
        expectLinks(items, order)
        let first = try #require(items.first)
        let last = try #require(items.last)
        try items.move(last.id, after: first.id, before: first.next)
    }

    @Test("lexical_list_push_past_n_end: Should fail without changes at the ends of N and recover after rebalancing")
    func pushPastNEnd() throws {
        var items = newList()
        try items.set([Row(1, "zzzy")])
        try items.append(Row(2))
        #expect(items.last?.position.description == "zzzz!")
        #expect(listKind(listError { () throws(LexicalError<Int>) in try items.append(Row(3)) }) == "position")
        expectLinks(items, 1, 2)
        try items.rebalance()
        try items.append(Row(3))
        expectLinks(items, 1, 2, 3)
        var start = newList()
        try start.set([Row(1, "!!!a")])
        try start.prepend(Row(2))
        #expect(start.first?.position.description == "!!!!!")
        #expect(listKind(listError { () throws(LexicalError<Int>) in try start.prepend(Row(3)) }) == "position")
        try start.rebalance()
        try start.prepend(Row(3))
        expectLinks(start, 3, 2, 1)
    }
}
