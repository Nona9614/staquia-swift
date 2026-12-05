import NonaStaquia
import Testing

/// The presets, the noise defaults and the room check.
@Suite("Presets")
struct PresetsTests {
    private let presets: [Staquia] = [Staquia(), .alphabet, .ascii, .urlSafe, .base36]

    @Test("staquia_presets_start: Should create the start position of every preset")
    func start() throws {
        let summary = try presets.map { preset in
            var sut = preset
            sut.deterministic()
            return "\(sut.base) \(try sut.start())"
        }
        #expect(summary == ["1027 ʰʰʰʰʰ!", "27 mmmmm!", "90 PPPPP!", "64 VVVVV-", "36 iiiii0"])
    }

    @Test("staquia_presets_lengths: Should give every preset ln 5, lz 20 and a threshold of 0.15")
    func lengths() {
        for sut in presets {
            #expect("\(sut.ln) \(sut.lz) \(sut.maxLength) \(sut.threshold) \(sut.thresholdLength)" == "5 20 25 0.15 22")
        }
    }

    @Test("noise_defaults: Should use low noise in the presets and the default system, and none in create")
    func noiseDefaults() throws {
        for preset in presets {
            #expect(preset.noise == .low)
        }
        #expect(try Staquia(zero: "!", first: "a", last: "z", ln: 5, lz: 15, threshold: 0.15).noise == .off)
        #expect(try Staquia(characters: "0bcdfghjklmnpqrstvwxyz", ln: 3, lz: 8, threshold: 0.1).noise == .off)
    }

    @Test("presets_take_overrides: Should change the lengths and the noise of a preset")
    func takeOverrides() throws {
        var options = Staquia.Options.urlSafe
        options.ln = 6
        options.noise = .off
        let sut = try Staquia(options)
        #expect(sut.ln == 6)
        #expect(sut.noise == .off)
        #expect(try sut.start().description == "VVVVVV-")
        var standard = Staquia.urlSafe
        standard.deterministic()
        #expect(!sut.owns(try standard.start()))
        var invalid = Staquia.Options.alphabet
        invalid.ln = 0
        #expect(throws: CreateError.self) { try Staquia(invalid) }
    }

    @Test("staquia_presets_consecutive_set: Should store a set of consecutive characters as a range")
    func consecutiveSet() throws {
        let sut = try Staquia(characters: alphabetCharacters, ln: 5, lz: 20, threshold: 0.15)
        #expect(sut.options.characters == nil)
        var alphabet = Staquia.Options.alphabet
        alphabet.noise = .off
        #expect(sut == (try Staquia(alphabet)))
        let position = try Staquia(alphabet).start()
        #expect(sut.owns(position))
        #expect(try sut.next(position).description == "mmmmn!")
    }

    @Test("systems_print_their_configuration: Should print the configuration of a system")
    func printTheirConfiguration() throws {
        #expect(Staquia.alphabet.description == "Staquia(!, a...z, ln: 5, lz: 20, threshold: 0.15, noise: low)")
        #expect(Staquia.base36.description.hasPrefix("Staquia(\"0123456789abcdefghijklmnopqrstuvwxyz\""))
        #expect(Staquia().middle == "ʰ")
        var high = Staquia.Options.ascii
        high.noise = .high
        #expect(Set([Staquia.ascii, try Staquia(high)]).count == 2)
        #expect(Staquia.ascii == Staquia.ascii)
        #expect(Staquia.ascii.hashValue == Staquia.ascii.hashValue)
        #expect(Staquia.ascii != (try Staquia(high)))
        #expect(try Staquia(Staquia.ascii.options) == Staquia.ascii)
    }

    @Test("stack_room_agrees_with_next: stackRoom(count) fails exactly when the count - 1 calls to next from start fail",
          arguments: [("a", "a", 1), ("a", "c", 1), ("a", "c", 2), ("a", "d", 2), ("a", "z", 2), ("a", "b", 3)]
            as [(Unicode.Scalar, Unicode.Scalar, Int)])
    func stackRoomAgreesWithNext(first: Unicode.Scalar, last: Unicode.Scalar, ln: Int) throws {
        let sut = try Staquia(zero: "!", first: first, last: last, ln: ln, lz: 3, threshold: 0)
        var room = 0
        var position = try sut.start()
        var edge: PositionError?
        while edge == nil {
            room += 1
            let current = position
            switch Result<Position, PositionError>(catching: { () throws(PositionError) in try sut.next(current) }) {
            case .success(let next): position = next
            case .failure(let failure): edge = failure
            }
        }
        for count in [0, 1, max(room - 1, 0), room, room + 1, room + 10, Int.max] {
            let failure = error { () throws(PositionError) in try sut.stackRoom(count) }
            #expect(failure == (count <= room ? nil : edge), "\(count) positions with room for \(room)")
        }
    }

    @Test("spread_between_two_positions: Should spread positions evenly between two others")
    func spreadBetweenTwoPositions() throws {
        var options = Staquia.Options.alphabet
        options.noise = .off
        let sut = try Staquia(options)
        let left = try sut.forge("mmmmm")
        let right = try sut.forge("mmmmn")
        let positions = try #require(sut.spread(left, right, count: 3))
        #expect(positions.count == 3)
        #expect(positions == positions.sorted())
        expectBefore(left, positions[0])
        expectBefore(positions[2], right)
        #expect(sut.spread(left, right, count: 10_000) == nil)
        #expect(sut.spread(left, right, count: -1) == nil)
    }
}
