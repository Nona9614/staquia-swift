import NonaStaquia
import Testing

let alphabetCharacters = "!abcdefghijklmnopqrstuvwxyz"
let digitCharacters = "#0123456789"

/// The system of the JavaScript specs.
func specSystem() -> Staquia {
    try! Staquia(zero: "!", first: "a", last: "z", ln: 4, lz: 12, threshold: 0.15)
}

/// A position of the spec system.
func forge(_ text: String) throws -> Position {
    try specSystem().forge(text)
}

/// The error a body throws, `nil` when it doesn't.
func error<T>(_ body: () throws(PositionError) -> T) -> PositionError? {
    if case .failure(let error) = Result<T, PositionError>(catching: body) {
        return error
    }
    return nil
}

/// `left` sorts before `right`, as positions and as strings compared by their characters' codes.
func expectBefore(_ left: Position, _ right: Position, sourceLocation: SourceLocation = #_sourceLocation) {
    #expect(
        left.description.unicodeScalars.lexicographicallyPrecedes(right.description.unicodeScalars),
        "'\(left)' must sort before '\(right)'.", sourceLocation: sourceLocation)
    #expect(left < right, sourceLocation: sourceLocation)
    #expect(right > left, sourceLocation: sourceLocation)
}

/// The start, next and core positions of a system use only its characters and forge back to themselves.
func expectSystem(_ sut: Staquia, _ characters: String) throws {
    let start = try sut.start()
    let following = try sut.next(start)
    for position in [start, following, try sut.core(start, following)] {
        for character in position.unicodeScalars {
            #expect(characters.unicodeScalars.contains(character), "'\(character)' is not a character of the system.")
        }
        let forged = try sut.forge(position.description)
        #expect(same(position.description, forged.description))
        #expect(position == forged)
    }
}
