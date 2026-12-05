import NonaStaquia
import Testing

/// Other systems and the overflow and threshold checks: the port of the JavaScript system specs.
@Suite("Systems")
struct SystemsTests {
    @Test("staquia_systems_independent: Should print each system positions with its own characters")
    func independent() throws {
        let alphabet = try Staquia(zero: "!", first: "a", last: "z", ln: 4, lz: 12, threshold: 0.15)
        let digits = try Staquia(zero: "#", first: "0", last: "9", ln: 4, lz: 12, threshold: 0.15)
        let before = try alphabet.start().description
        try expectSystem(alphabet, alphabetCharacters)
        try expectSystem(digits, digitCharacters)
        // Creating more systems after must not change the previous ones
        #expect(throws: CreateError.self) { try Staquia(zero: "~", first: "A", last: "Z", ln: 3, lz: 8, threshold: 0.15) }
        _ = Staquia()
        try expectSystem(alphabet, alphabetCharacters)
        try expectSystem(digits, digitCharacters)
        #expect(try alphabet.start().description == before)
    }

    @Test("staquia_systems_base_untouched: Positions of different systems never affect each other")
    func baseUntouched() throws {
        let alphabet = try Staquia(zero: "!", first: "a", last: "z", ln: 4, lz: 12, threshold: 0.15)
        let digits = try Staquia(zero: "#", first: "0", last: "9", ln: 4, lz: 12, threshold: 0.15)
        #expect([try alphabet.start().description, try digits.start().description] == ["mmmm!", "4444#"])
    }

    @Test("staquia_systems_instance_of: Should create Position values")
    func instanceOf() throws {
        let position = try specSystem().start()
        #expect(position.description == "mmmm!")
        #expect(position.count == 5)
        #expect(position.n == [13, 13, 13, 13])
        #expect(position.z == [0])
        #expect(position.digits == [13, 13, 13, 13, 0])
        #expect(position.debugDescription == "Position(\"mmmm!\")")
    }

    @Test("staquia_systems_same_configuration: Should accept positions from another system with the same configuration")
    func sameConfiguration() throws {
        let first = try Staquia(zero: "!", first: "a", last: "z", ln: 4, lz: 12, threshold: 0.15)
        let second = try Staquia(zero: "!", first: "a", last: "z", ln: 4, lz: 12, threshold: 0.15)
        let start = try first.start()
        #expect(try second.next(start).description == "mmmn!")
        #expect(try second.previous(start).description == "mmml!")
        _ = try second.core(start, second.next(start))
        #expect(first == second)
    }

    @Test("staquia_systems_mismatch: Should reject positions from a system with a different configuration")
    func mismatch() throws {
        let alphabet = try Staquia(zero: "!", first: "a", last: "z", ln: 4, lz: 12, threshold: 0.15)
        let digits = try Staquia(zero: "#", first: "0", last: "9", ln: 4, lz: 12, threshold: 0.15)
        let longer = try Staquia(zero: "!", first: "a", last: "z", ln: 5, lz: 12, threshold: 0.15)
        let own = try alphabet.start()
        let foreign = try digits.start()
        #expect(error { () throws(PositionError) in try alphabet.next(foreign) } == .systemMismatch(foreign))
        #expect(error { () throws(PositionError) in try alphabet.previous(foreign) }?.isMismatch == true)
        #expect(error { () throws(PositionError) in try alphabet.core(own, foreign) }?.isMismatch == true)
        #expect(error { () throws(PositionError) in try alphabet.core(foreign, own) }?.isMismatch == true)
        // The same characters with a different n length give the digits another meaning
        #expect(error { () throws(PositionError) in try longer.next(own) }?.isMismatch == true)
        #expect(!alphabet.owns(foreign))
    }

    @Test("staquia_sync_checks_agree_with_errors: Should agree with the errors returned by forge at every length boundary",
          arguments: 13...17)
    func syncChecksAgreeWithErrors(length: Int) throws {
        let sut = specSystem()
        let text = "mmmm" + String(repeating: "a", count: length - 4)
        switch Result<Position, PositionError>(catching: { () throws(PositionError) in try sut.forge(text) }) {
        case .success(let position):
            #expect(!sut.hasOverflow(position))
            #expect(!sut.isThresholdReached(position))
        case .failure(.thresholdReached(let position, _, _)):
            #expect(!sut.hasOverflow(position))
            #expect(sut.isThresholdReached(position))
        case .failure(.overflow(let position, let measured, let limit)):
            #expect(measured == length)
            #expect(limit == 16)
            #expect(position.description == text)
            #expect(sut.hasOverflow(position))
        case .failure(let failure):
            Issue.record("Unexpected \(failure).")
        }
    }

    @Test("staquia_sync_checks_measure_like_creation: Should measure the length like the functions that create the positions")
    func syncChecksMeasureLikeCreation() throws {
        // lmax = 6 and lthreshold = 6: "mmmmm!" is created as 5 digits, the zero that completes it doesn't count
        let tight = try Staquia(zero: "!", first: "a", last: "z", ln: 5, lz: 1, threshold: 0)
        let start = try tight.start()
        #expect(start.description == "mmmmm!")
        #expect(!tight.isThresholdReached(start))
        #expect(!tight.hasOverflow(start))
        // lthreshold = 3: "ab" has 2 characters, below the threshold
        let half = try Staquia(zero: "!", first: "a", last: "z", ln: 5, lz: 1, threshold: 0.5)
        let short = try half.forge("ab")
        #expect(short.description == "ab!!!!")
        #expect(!half.isThresholdReached(short))
        // The start position (5 digits) reaches it, and the check agrees with the error
        guard case .thresholdReached(let position, _, _) = error({ () throws(PositionError) in try half.start() }) else {
            Issue.record("The start of the half system must reach the threshold.")
            return
        }
        #expect(half.isThresholdReached(position))
    }

    @Test("staquia_create_rejects: Should reject invalid configurations with the reason")
    func createRejects() {
        #expect(throws: CreateError.order(zero: "a", first: "!", last: "z")) {
            try Staquia(zero: "a", first: "!", last: "z", ln: 5, lz: 15, threshold: 0.15)
        }
        #expect(throws: CreateError.character("😀")) {
            try Staquia(zero: "!", first: "a", last: "😀", ln: 5, lz: 15, threshold: 0.15)
        }
        #expect(throws: CreateError.character("\u{E000}")) {
            try Staquia(zero: "!", first: "a", last: "\u{E000}", ln: 5, lz: 15, threshold: 0.15)
        }
        #expect(throws: CreateError.length(ln: 0, lz: 15)) {
            try Staquia(zero: "!", first: "a", last: "z", ln: 0, lz: 15, threshold: 0.15)
        }
        #expect(throws: CreateError.length(ln: 20, lz: 13)) {
            try Staquia(zero: "!", first: "a", last: "z", ln: 20, lz: 13, threshold: 0.15)
        }
        #expect(throws: CreateError.threshold(1.5)) {
            try Staquia(zero: "!", first: "a", last: "z", ln: 5, lz: 15, threshold: 1.5)
        }
        #expect(throws: CreateError.noise(lz: 3, noise: .high)) {
            try Staquia(zero: "!", first: "a", last: "z", ln: 5, lz: 3, threshold: 0.15, noise: .high)
        }
        #expect(throws: CreateError.fewCharacters(1)) { try Staquia(characters: "0", ln: 3, lz: 8, threshold: 0.1) }
        #expect(throws: CreateError.unsorted(2)) { try Staquia(characters: "0ba", ln: 3, lz: 8, threshold: 0.1) }
        #expect(throws: CreateError.unsorted(1)) { try Staquia(characters: "b0a", ln: 3, lz: 8, threshold: 0.1) }
        #expect(CreateError.length(ln: 0, lz: 15).description.contains("ln + lz <= 32"))
    }
}
