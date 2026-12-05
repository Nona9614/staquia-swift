import NonaStaquia
import Testing

/// The library through its protocols only: a system as ``Forger``, ``Spacer``, ``OverflowVerifier`` and
/// ``ConfigurableNoise``, so code can depend on them and swap the implementation.
@Suite struct InterfacesTests {
    /// A decorator: counts the positions created and delegates to any forger.
    private final class CountingForger: Forger {
        let inner: any Forger
        var created = 0

        init(_ inner: any Forger) {
            self.inner = inner
        }

        func start() throws(PositionError) -> Position {
            created += 1
            return try inner.start()
        }

        func next(_ reference: Position) throws(PositionError) -> Position {
            created += 1
            return try inner.next(reference)
        }

        func previous(_ reference: Position) throws(PositionError) -> Position {
            created += 1
            return try inner.previous(reference)
        }

        func core(_ previous: Position, _ next: Position) throws(PositionError) -> Position {
            created += 1
            return try inner.core(previous, next)
        }

        func forge(_ string: String) throws(PositionError) -> Position {
            try inner.forge(string)
        }

        func fromDigits(_ digits: [UInt16]) throws(PositionError) -> Position {
            try inner.fromDigits(digits)
        }
    }

    private var exact: Staquia {
        var system = Staquia.alphabet
        system.deterministic()
        return system
    }

    @Test("Should create the same positions through Forger as through the system")
    func forger() throws {
        let forger = CountingForger(exact)
        let start = try forger.start()
        let next = try forger.next(start)
        #expect([start, next, try forger.core(start, next)].map(\.description) == ["mmmmm!", "mmmmn!", "mmmmmn"])
        #expect(forger.created == 3)
        #expect(try forger.forge("mmmmm") == start)
        #expect(try forger.fromDigits(next.digits) == next)
    }

    @Test("Should spread and verify positions through Spacer and OverflowVerifier")
    func spacerAndVerifier() throws {
        let system = exact
        let spacer: any Spacer = system
        let verifier: any OverflowVerifier = system
        let start = try system.start()
        #expect(spacer.spread(start, try system.next(start), count: 3)?.count == 3)
        try spacer.stackRoom(10)
        #expect(!verifier.hasOverflow(start))
        #expect(!verifier.isThresholdReached(start))
    }

    /// Generic code that turns the noise off.
    private func quiet<T: ConfigurableNoise>(_ value: T) -> T {
        var value = value
        value.deterministic()
        return value
    }

    @Test("Should turn the noise off and on through ConfigurableNoise, keeping the same system")
    func configurableNoise() {
        let noisy = Staquia.alphabet
        let deterministic = quiet(noisy)
        #expect(!noisy.isDeterministic)
        #expect(deterministic.isDeterministic)
        var again = deterministic
        again.noisy()
        #expect(!again.isDeterministic)
        #expect(noisy == deterministic)
    }

    @Test("Should read a list as a Sequence")
    func list() throws {
        var list = newList()
        try list.append(Row(1))
        try list.append(Row(2))
        try list.prepend(Row(0))
        try list.move(0, after: 2)
        func ids(_ sequence: some Sequence<LexicalItem<Row>>) -> [Int] {
            sequence.map(\.id)
        }
        #expect(ids(list) == [1, 2, 0])
        #expect(list.contains(id: 2))
        #expect(list.last?.id == 0)
        try list.rebalance()
        #expect(ids(list) == [1, 2, 0])
        let positions = list.map(\.position)
        #expect(positions.sorted() == positions)
    }
}
