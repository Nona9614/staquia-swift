import NonaStaquia
import Testing

/// Positions between two others: the port of the JavaScript `integration-tests/staquia` core specs.
@Suite("Core")
struct CoreTests {
    @Test("staquia_core_between_adjacent: Should generate a position strictly between two adjacent positions")
    func betweenAdjacent() throws {
        let sut = specSystem()
        let start = try sut.start()
        let following = try sut.next(start)
        let core = try sut.core(start, following)
        expectBefore(start, core)
        expectBefore(core, following)
    }

    @Test("staquia_core_narrow: Should keep the order while narrowing a gap", arguments: [false, true])
    func narrow(fromLeft: Bool) throws {
        let sut = specSystem()
        var left = try sut.start()
        var right = try sut.next(left)
        for i in 0..<500 {
            if let failure = error({ () throws(PositionError) in try sut.core(left, right) }) {
                #expect(failure.isThresholdReached || failure.isOverflow)
                #expect(i > 0)
                return
            }
            let core = try sut.core(left, right)
            expectBefore(left, core)
            expectBefore(core, right)
            if fromLeft {
                left = core
            } else {
                right = core
            }
        }
        Issue.record("The gap was narrowed 500 times without reaching the threshold.")
    }

    @Test("staquia_core_argument_order: Should generate the same position regardless of the arguments order")
    func argumentOrder() throws {
        let sut = specSystem()
        let start = try sut.start()
        let following = try sut.next(sut.next(start))
        #expect(try sut.core(start, following).description == sut.core(following, start).description)
    }
}
