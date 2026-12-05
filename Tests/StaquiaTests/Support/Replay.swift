import Foundation
import NonaStaquia
import Testing

/// The value of the fixture lists: an id and its position string.
struct TaskRow: Positioned, Equatable {
    let id: Int
    var position = ""
}

/// Splits by a scalar, never by `Character`: a combining mark after the separator would join it into one character.
func fields(_ text: some StringProtocol, _ separator: Unicode.Scalar, maxSplits: Int = .max) -> [String] {
    text.unicodeScalars.split(separator: separator, maxSplits: maxSplits, omittingEmptySubsequences: false).map {
        var scalars = String.UnicodeScalarView()
        scalars.append(contentsOf: $0)
        return String(scalars)
    }
}

/// Compares strings by their scalars, not by canonical equivalence like `==`.
func same(_ left: String, _ right: String) -> Bool {
    left.unicodeScalars.elementsEqual(right.unicodeScalars)
}

/// The rows of a fixture file, its columns split by tabs.
func rows(_ name: String) throws -> [[String]] {
    let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        .appendingPathComponent("Fixtures").appendingPathComponent(name)
    let text = try String(contentsOf: url, encoding: .utf8)
    return fields(text, "\n").filter { !$0.isEmpty }.map { fields($0, "\t") }
}

/// The systems of the fixtures, by the index the JavaScript generator gives them.
func fixtureSystem(_ index: String) throws -> Staquia {
    func preset(_ options: Staquia.Options) throws -> Staquia {
        var options = options
        options.noise = .off
        return try Staquia(options)
    }
    switch index {
    case "0": return try Staquia(zero: "!", first: "a", last: "z", ln: 5, lz: 15, threshold: 0.15)
    case "1": return try Staquia(zero: "!", first: "a", last: "z", ln: 4, lz: 12, threshold: 0.15)
    case "2": return try Staquia(zero: "!", first: "°", last: "ұ", ln: 5, lz: 15, threshold: 0.15)
    case "3": return try Staquia(zero: "!", first: "a", last: "z", ln: 2, lz: 3, threshold: 0.15)
    case "4": return try Staquia(zero: "0", first: "1", last: "9", ln: 3, lz: 6, threshold: 0.3)
    case "5": return try Staquia(zero: "!", first: "a", last: "c", ln: 3, lz: 8, threshold: 0.1)
    case "6": return try Staquia(zero: "!", first: "a", last: "z", ln: 1, lz: 31, threshold: 0)
    case "7": return try preset(.ascii)
    case "8": return try preset(.urlSafe)
    case "9": return try preset(.base36)
    case "10": return try Staquia(characters: "0bcdfghjklmnpqrstvwxyz", ln: 3, lz: 8, threshold: 0.1)
    default: throw FixtureError.unknown(index)
    }
}

enum FixtureError: Error {
    case unknown(String)
}

/// A position result as the fixtures write it.
func encode(_ body: () throws(PositionError) -> Position) -> String {
    switch Result<Position, PositionError>(catching: body) {
    case .success(let position):
        return position.description
    case .failure(.thresholdReached(let position, _, _)):
        return "!threshold:\(position)"
    case .failure(.collisionRisk(let position, let random)):
        return "!collision:\(position):\(random)"
    case .failure(.overflow), .failure(.edgeReached):
        return "!overflow"
    case .failure(.invalidCharacter(_, let index)):
        return "!invalid:\(index)"
    case .failure(.systemMismatch):
        return "!mismatch"
    }
}

/// The kind of a list error as the fixtures write it (the Rust mapping).
func kind(_ error: LexicalError<Int>) -> String {
    switch error {
    case .position, .invalidPosition, .missingNeighbors: "position"
    case .notFound: "not-found"
    case .notAdjacent, .selfNeighbor: "not-adjacent"
    case .duplicateID: "duplicate-id"
    case .notOrdered: "not-ordered"
    }
}

/// The outcome of a list operation: `ok` or `err:<kind>`.
func outcome<T>(_ body: () throws(LexicalError<Int>) -> T) -> String {
    switch Result<T, LexicalError<Int>>(catching: body) {
    case .success: "ok"
    case .failure(let error): "err:" + kind(error)
    }
}

/// The affected ids of a list operation, sorted: `ok:1,2` or `err:<kind>`.
func affected(_ body: () throws(LexicalError<Int>) -> [LexicalItem<TaskRow>]) -> String {
    switch Result<[LexicalItem<TaskRow>], LexicalError<Int>>(catching: body) {
    case .success(let items): "ok:" + items.map(\.id).sorted().map(String.init).joined(separator: ",")
    case .failure(let error): "err:" + kind(error)
    }
}

/// The state of a list, `id=position` in order; every value holds the position of its item.
func state(_ list: LexicalList<TaskRow>) -> String {
    for item in list {
        #expect(same(item.value.position, item.position.description))
    }
    return list.map { "\($0.id)=\($0.position)" }.joined(separator: ",")
}

/// Moves with the fixture arguments `id,previous,next` (empty for none).
func move(_ list: inout LexicalList<TaskRow>, _ arguments: String) -> String {
    let parts = fields(arguments, ",")
    let id = Int(parts[0])!
    let previous = Int(parts[1])
    let next = Int(parts[2])
    return outcome { () throws(LexicalError<Int>) in try list.move(id, after: previous, before: next) }
}
