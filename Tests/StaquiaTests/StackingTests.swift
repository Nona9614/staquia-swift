import NonaStaquia
import Testing

/// `next`, `previous` and the edges of `N`: the port of the JavaScript stacking specs.
@Suite("Stacking")
struct StackingTests {
    @Test("staquia_next_is_increasing: Should generate strictly increasing positions with next")
    func nextIsIncreasing() throws {
        let sut = specSystem()
        var position = try sut.start()
        for _ in 0..<100 {
            let following = try sut.next(position)
            expectBefore(position, following)
            position = following
        }
    }

    @Test("staquia_previous_is_decreasing: Should generate strictly decreasing positions with previous")
    func previousIsDecreasing() throws {
        let sut = specSystem()
        var position = try sut.start()
        for _ in 0..<100 {
            let preceding = try sut.previous(position)
            expectBefore(preceding, position)
            position = preceding
        }
    }

    @Test("staquia_next_previous_round_trip: Should return to the same position when going next and then previous")
    func nextPreviousRoundTrip() throws {
        let sut = specSystem()
        let start = try sut.start()
        #expect(try sut.previous(sut.next(start)) == start)
        #expect(try sut.next(sut.previous(start)) == start)
    }

    @Test("staquia_next_keeps_leading_zeroes",
          arguments: [("!!!a", "!!!b!"), ("!!ab", "!!ac!"), ("!!!z", "!!a!!"), ("!abc", "!abd!")])
    func nextKeepsLeadingZeroes(text: String, expected: String) throws {
        #expect(try specSystem().next(forge(text)).description == expected)
    }

    @Test("staquia_previous_keeps_leading_zeroes",
          arguments: [("!!ab", "!!aa!"), ("!!a!", "!!!z!"), ("!!!b", "!!!a!"), ("a!!!", "!zzz!")])
    func previousKeepsLeadingZeroes(text: String, expected: String) throws {
        #expect(try specSystem().previous(forge(text)).description == expected)
    }

    @Test("staquia_n_edges_reachable: Should reach the last and first values of N without errors")
    func nEdgesReachable() throws {
        #expect(try specSystem().next(forge("zzzy")).description == "zzzz!")
        #expect(try specSystem().previous(forge("!!!a")).description == "!!!!!")
    }

    @Test("staquia_next_overflow: Should fail with an overflow when going next from the last value of N",
          arguments: ["zzzz", "zzzzm"])
    func nextOverflow(text: String) throws {
        let reference = try forge(text)
        let failure = error { () throws(PositionError) in try specSystem().next(reference) }
        #expect(failure == .edgeReached(reference, direction: .next))
        #expect(failure?.isOverflow == true)
    }

    @Test("staquia_previous_overflow: Should fail with an overflow when going previous from the first value of N",
          arguments: ["!!!!", "!!!!a"])
    func previousOverflow(text: String) throws {
        let reference = try forge(text)
        let failure = error { () throws(PositionError) in try specSystem().previous(reference) }
        #expect(failure == .edgeReached(reference, direction: .previous))
    }

    @Test("staquia_walk_to_the_edge: Should never wrap around walking next or previous",
          arguments: [("zzyr", true, "zzzz!"), ("!!ah", false, "!!!!!")])
    func walkToTheEdge(start: String, forward: Bool, edge: String) throws {
        let sut = specSystem()
        var position = try forge(start)
        for _ in 0..<100 {
            let current = position
            let result = Result<Position, PositionError> { () throws(PositionError) in
                try forward ? sut.next(current) : sut.previous(current)
            }
            guard case .success(let step) = result else {
                #expect((try? result.get()) == nil)
                #expect(position.description == edge)
                return
            }
            if forward {
                expectBefore(position, step)
            } else {
                expectBefore(step, position)
            }
            position = step
        }
        Issue.record("The edge of N was never reached.")
    }
}
