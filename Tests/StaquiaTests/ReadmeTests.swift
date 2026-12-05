import Staquia
import Testing

/// Every Swift example of the README, as written there (only `print` is captured and asserted), so the documentation
/// can't drift from the API.
@Suite struct ReadmeTests {
    /// The lines the examples print.
    private final class Output: @unchecked Sendable {
        var lines: [String] = []
    }

    private let output = Output()

    /// The `print` of the examples.
    private func print(_ items: Any...) {
        output.lines.append(items.map { "\($0)" }.joined(separator: " "))
    }

    private func printed() -> [String] {
        defer { output.lines.removeAll() }
        return output.lines
    }

    struct Todo: Positioned {
        let id: Int
        var title: String
        var position = ""
    }

    @Test("readme_quick_start")
    func quickStart() {
        var todos = LexicalList<Todo>(system: .alphabet)
        do {
            try todos.append(Todo(id: 1, title: "Write"))
            try todos.append(Todo(id: 2, title: "Review"))
            try todos.append(Todo(id: 3, title: "Publish"))

            // Moves "Publish" between "Write" and "Review": only its position changes, save this one row
            let moved = try todos.move(3, after: 1, before: 2)
            print("\(moved.value.title) is the only row to save")
        } catch {
            print(error) // a repeated id, a missing item, a gap with no room left
        }
        #expect(printed() == ["Publish is the only row to save"])
        #expect(todos.map(\.id) == [1, 3, 2])
    }

    @Test("readme_creating_a_system")
    func creatingASystem() throws {
        // The alphabet: "!" is 0, "a" is 1 and "z" is 26, a base 27 system
        let alphabet = try Staquia(zero: "!", first: "a", last: "z", ln: 5, lz: 15, threshold: 0.15)
        print(alphabet.base, alphabet.maxLength, alphabet.thresholdLength) // 27 20 17
        #expect(printed() == ["27 20 17"])
    }

    private struct Settings {
        let ln: Int
        let lz: Int
    }

    @Test("readme_create_error")
    func createError() {
        let settings = Settings(ln: 0, lz: 15)
        var used: Staquia?
        func use(_ system: Staquia) {
            used = system
        }
        do throws(CreateError) {
            use(try Staquia(zero: "!", first: "a", last: "z", ln: settings.ln, lz: settings.lz, threshold: 0.15))
        } catch {
            print(error) // The lengths must be ln >= 1, lz >= 1 and ln + lz <= 32 (got ln = 0, lz = 15).
        }
        #expect(printed() == ["The lengths must be ln >= 1, lz >= 1 and ln + lz <= 32 (got ln = 0, lz = 15)."])
        #expect(used == nil)
    }

    @Test("readme_presets")
    func presets() throws {
        var options = Staquia.Options.urlSafe
        options.ln = 6
        options.noise = .high
        let wide = try Staquia(options)
        #expect(wide.ln == 6)
        #expect(wide.noise == .high)

        // The digits without the vowels: "0" is the zero, base 22
        let noVowels = try Staquia(characters: "0bcdfghjklmnpqrstvwxyz", ln: 5, lz: 15, threshold: 0.15)
        #expect(noVowels.base == 22)

        // The start positions of the table, without the noise
        let starts = [Staquia.ascii, .urlSafe, .base36, .alphabet, Staquia()].map { preset in
            var exact = preset
            exact.deterministic()
            return (try? exact.start())?.description
        }
        #expect(starts == ["PPPPP!", "VVVVV-", "iiiii0", "mmmmm!", "ʰʰʰʰʰ!"])
        #expect([Staquia.ascii, .urlSafe, .base36, .alphabet, Staquia()].map(\.base) == [90, 64, 36, 27, 1027])
    }

    @Test("readme_positions")
    func positions() throws {
        let system = try Staquia(zero: "!", first: "a", last: "z", ln: 5, lz: 15, threshold: 0.15)

        let start = try system.start()            // the middle digit, as much room before as after
        let after = try system.next(start)
        let core = try system.core(start, after)  // between both, in either order
        print(start, core, after)                 // mmmmm! mmmmmn mmmmn!

        // From a stored string; shorter strings are completed with zeroes to the right
        print(try system.forge("xy"))             // xy!!!!

        let stored = ["mmmmn!", "mmmmm!", "mmmmmn"]
        let sorted = stored.sorted { $0.unicodeScalars.lexicographicallyPrecedes($1.unicodeScalars) }
        print(sorted) // ["mmmmm!", "mmmmmn", "mmmmn!"]
        #expect(printed() == ["mmmmm! mmmmmn mmmmn!", "xy!!!!", #"["mmmmm!", "mmmmmn", "mmmmn!"]"#])
    }

    @Test("readme_errors")
    func errors() throws {
        let system = try Staquia(zero: "!", first: "a", last: "z", ln: 5, lz: 15, threshold: 0.15)
        do throws(PositionError) {
            let valid = try system.forge("abC")
            print("valid \(valid)")
        } catch .invalidCharacter(_, let index) {
            print("not a digit at \(index)") // not a digit at 2
        } catch {
            print(error)
        }

        // A threshold warning still has a valid position: use it, and repair the list soon
        var position: Position?
        do throws(PositionError) {
            position = try system.forge(String(repeating: "m", count: 17))
        } catch {
            position = error.isWarning ? error.position : nil
        }
        #expect(printed() == ["not a digit at 2"])
        #expect(position?.count == 17)
    }

    private struct Card: Positioned {
        let id: Int
        var position = ""
    }

    @Test("readme_lexical_list")
    func lexicalList() throws {
        var list = LexicalList<Card>(system: .ascii)
        var saved: [LexicalItem<Card>] = []
        func save(_ items: [LexicalItem<Card>]) {
            saved += items
        }
        // Fills one gap until it is full, then the README's repair and retry
        for id in 1...40 {
            try list.append(Card(id: id))
        }
        var previous = 10
        let next = 11
        var id = 1000
        while true {
            try list.append(Card(id: id))
            if (try? list.move(id, after: previous, before: next)) == nil {
                break
            }
            previous = id
            id += 1
        }

        do throws(LexicalError<Int>) {
            try list.move(id, after: previous, before: next)
        } catch .position(_) {
            let repaired = try list.repair(previous)
            save(repaired) // usually 17 rows or fewer, in one transaction
            try list.move(id, after: previous, before: next)
        } catch {
            print(error) // a missing item, neighbors that are not adjacent, no room even after the repair
        }
        #expect((1...17).contains(saved.count))
        #expect(list[id: id]?.next == next)
        for item in list {
            #expect(item.value.position == item.position.description)
        }
    }

    @Test("readme_noise")
    func noise() throws {
        var options = Staquia.Options.default
        options.noise = .high
        let noisy = try Staquia(options)
        print(try noisy.start().count) // 7: N and two random digits
        #expect(printed() == ["7"])
    }

    /// Depends on Forger only: the system in production, anything that conforms to it in a test
    struct Ordering {
        let forger: any Forger

        func between(_ before: Position, _ after: Position) -> String? {
            try? forger.core(before, after).description
        }
    }

    @Test("readme_protocols")
    func protocols() throws {
        var system = Staquia.alphabet
        system.deterministic()
        let start = try system.start()
        #expect(Ordering(forger: system).between(start, try system.next(start)) == "mmmmmn")
    }
}
