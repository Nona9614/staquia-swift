import NonaStaquia
import Testing

/// Forging and comparing positions: the port of the JavaScript `integration-tests/staquia` forge specs.
@Suite("Forge")
struct ForgeTests {
    @Test("staquia_forge_pads: Should pad a short string to the right with zeroes",
          arguments: [("abc", "abc!!"), ("xy", "xy!!!"), ("b", "b!!!!")])
    func pads(text: String, expected: String) throws {
        #expect(try forge(text).description == expected)
    }

    @Test("staquia_forge_keeps_order: Should keep the string order of the forged strings")
    func keepsOrder() throws {
        let positions = try ["abc", "abcs", "b", "bbbb", "mmmm!m", "mmmma", "xy", "zzzz"].map(forge)
        for i in 1..<positions.count {
            expectBefore(positions[i - 1], positions[i])
        }
    }

    @Test("staquia_forge_round_trip: Should forge back the same position from its string representation")
    func roundTrip() throws {
        let sut = specSystem()
        let start = try sut.start()
        let following = try sut.next(start)
        for position in [start, following, try sut.previous(start), try sut.core(start, following)] {
            let forged = try sut.forge(position.description)
            #expect(forged.description == position.description)
            #expect(forged == position)
        }
    }

    @Test("staquia_forge_rejects: Should reject the characters that are not digits", arguments: [
        ("¼¼¼¼¿!", 0),  // rejects_foreign_characters: from another system
        ("abcD", 3),  // rejects_foreign_characters: uppercase is below 'a'
        ("ab{c", 2),  // rejects_foreign_characters: right after the last character
        ("mmmm!m😀", 6),  // rejects_foreign_characters: outside the Basic Multilingual Plane
        ("a\"aa", 1),  // rejects_characters_between_zero_and_first
        ("aa`a", 2),  // rejects_characters_between_zero_and_first
        ("aaa0", 3),  // rejects_characters_between_zero_and_first
    ])
    func rejects(text: String, index: Int) {
        let failure = error { () throws(PositionError) in try specSystem().forge(text) }
        guard case .invalidCharacter(_, let at) = failure else {
            Issue.record("Expected an invalid character, got \(String(describing: failure)).")
            return
        }
        #expect(at == index)
    }

    @Test("staquia_forge_accepts_edge_characters: Should accept the zero, the first and the last characters")
    func acceptsEdgeCharacters() throws {
        #expect(try forge("!azz!a").description == "!azz!a")
    }

    @Test("staquia_compare_different_z_lengths: Should compare positions with different z lengths by their string order")
    func compareDifferentZLengths() throws {
        expectBefore(try forge("mmmm!m"), try forge("mmmma"))
        expectBefore(try forge("mmmm!"), try forge("mmmm!m"))
        expectBefore(try forge("mmmma"), try forge("mmmmaa"))
        expectBefore(try forge("mmmm!z"), try forge("mmmma!"))
    }

    @Test("staquia_compare_trailing_zeroes: Should consider trailing zeroes as equal positions")
    func compareTrailingZeroes() throws {
        #expect(try forge("mmmma") == forge("mmmma!!"))
        #expect(try forge("mmmma").hashValue == forge("mmmma!!").hashValue)
        #expect(Set([try forge("mmmma"), try forge("mmmma!!")]).count == 1)
    }

    @Test("staquia_from_digits_round_trip: Should create a position back from its digits")
    func fromDigitsRoundTrip() throws {
        let sut = specSystem()
        let position = try sut.forge("abcdefg")
        #expect(position.n == [1, 2, 3, 4])
        #expect(position.z == [5, 6, 7])
        #expect(try sut.fromDigits(position.digits) == position)
        guard case .invalidCharacter(_, let index) = error({ () throws(PositionError) in try sut.fromDigits([1, 27]) })
        else {
            Issue.record("A digit equal to the base must be rejected.")
            return
        }
        #expect(index == 1)
    }
}
