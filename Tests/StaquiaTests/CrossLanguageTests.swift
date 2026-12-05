import NonaStaquia
import Testing

/// Every operation of the fixtures written by the JavaScript library (the reference) gives the same result in Swift.
@Suite("Cross-language fixtures")
struct CrossLanguageTests {
    private func parse(_ system: Staquia, _ text: String) throws -> Position {
        switch Result<Position, PositionError>(catching: { () throws(PositionError) in try system.forge(text) }) {
        case .success(let position), .failure(.thresholdReached(let position, _, _)):
            return position
        case .failure(let error):
            throw error
        }
    }

    private func replay(_ system: Staquia, _ row: [String]) throws -> String {
        let (operation, a, b) = (row[1], row[2], row[3])
        switch operation {
        case "start": return encode { () throws(PositionError) in try system.start() }
        case "forge": return encode { () throws(PositionError) in try system.forge(a) }
        case "next":
            let reference = try parse(system, a)
            return encode { () throws(PositionError) in try system.next(reference) }
        case "previous":
            let reference = try parse(system, a)
            return encode { () throws(PositionError) in try system.previous(reference) }
        case "core":
            let (left, right) = (try parse(system, a), try parse(system, b))
            return encode { () throws(PositionError) in try system.core(left, right) }
        case "from":
            let digits = fields(a, ",").map { UInt16($0)! }
            return encode { () throws(PositionError) in try system.fromDigits(digits) }
        case "mismatch":
            let (left, foreign) = (try parse(system, a), try fixtureSystem(b).start())
            return encode { () throws(PositionError) in try system.core(left, foreign) }
        default:
            throw FixtureError.unknown(operation)
        }
    }

    @Test("positions_match_javascript: Every position of positions.tsv is the same string as in JavaScript")
    func positionsMatchJavaScript() throws {
        var systems: [String: Staquia] = [:]
        var failures: [String] = []
        let rows = try rows("positions.tsv")
        for (line, row) in rows.enumerated() {
            let system = try systems[row[0]] ?? fixtureSystem(row[0])
            systems[row[0]] = system
            let actual = try replay(system, row)
            if !same(actual, row[4]) {
                failures.append("line \(line + 1): system \(row[0]) \(row[1])('\(row[2])', '\(row[3])') = '\(actual)', JS '\(row[4])'")
            }
        }
        #expect(failures.isEmpty, "\(failures.count) differ:\n\(failures.prefix(20).joined(separator: "\n"))")
        #expect(rows.count == 33_229)
    }

    @Test("lists_match_javascript: Every list operation of list.tsv gives the same result and state as in JavaScript")
    func listsMatchJavaScript() throws {
        var failures: [String] = []
        var current = ""
        var list = LexicalList<TaskRow>()
        let rows = try rows("list.tsv")
        for (line, row) in rows.enumerated() {
            let (index, scenario, operation, arguments) = (row[0], row[1], row[2], row[3])
            if current != "\(index)/\(scenario)" {
                current = "\(index)/\(scenario)"
                list = LexicalList(system: try fixtureSystem(index))
            }
            let result: String
            switch operation {
            case "push": result = outcome { () throws(LexicalError<Int>) in try list.append(TaskRow(id: Int(arguments)!)) }
            case "unshift": result = outcome { () throws(LexicalError<Int>) in try list.prepend(TaskRow(id: Int(arguments)!)) }
            case "delete": result = outcome { () throws(LexicalError<Int>) in try list.remove(id: Int(arguments)!) }
            case "move": result = move(&list, arguments)
            case "rebalance": result = affected { () throws(LexicalError<Int>) in try list.rebalance() }
            case "repair":
                let parts = fields(arguments, ",")
                let (id, reach) = (Int(parts[0])!, Int(parts[1]) ?? 8)
                result = affected { () throws(LexicalError<Int>) in try list.repair(id, reach: reach) }
            case "set", "set_untrusted":
                let values: [TaskRow] = arguments.isEmpty ? [] : fields(arguments, ",").map { pair in
                    let parts = fields(pair, "=", maxSplits: 1)
                    return TaskRow(id: Int(parts[0])!, position: parts[1])
                }
                result = operation == "set"
                    ? affected { () throws(LexicalError<Int>) in try list.set(values) }
                    : affected { () throws(LexicalError<Int>) in try list.setUntrusted(values) }
            default:
                throw FixtureError.unknown(operation)
            }
            let actual = state(list)
            if !same(result, row[4]) || !same(actual, row[5]) {
                failures.append("line \(line + 1): system \(index) scenario \(scenario) \(operation)(\(arguments))\n  Swift: \(result) [\(actual)]\n  JS: \(row[4]) [\(row[5])]")
            }
        }
        #expect(failures.isEmpty, "\(failures.count) differ:\n\(failures.prefix(10).joined(separator: "\n"))")
        #expect(rows.count == 12_712)
    }

    private func noisy(_ name: String, _ noise: Noise) throws -> Staquia {
        var options: Staquia.Options
        switch name {
        case "alphabet": options = .alphabet
        case "default": options = .default
        case "ascii": options = .ascii
        case "base36": options = .base36
        case "tiny": return try Staquia(zero: "!", first: "a", last: "z", ln: 2, lz: 4, threshold: 0, noise: noise)
        default: throw FixtureError.unknown(name)
        }
        options.noise = noise
        return try Staquia(options)
    }

    @Test("noise_matches_javascript: Seeded noisy lists of noise.tsv give the same positions as in JavaScript")
    func noiseMatchesJavaScript() throws {
        var failures: [String] = []
        let rows = try rows("noise.tsv")
        // The rows of a scenario share a list and a seeded generator of their own
        var groups: [[[String]]] = []
        for row in rows {
            if let last = groups.last?.last, last[0...3] == row[0...3] {
                groups[groups.count - 1].append(row)
            } else {
                groups.append([row])
            }
        }
        var line = 0
        for group in groups {
            let first = group[0]
            let system = try noisy(first[0], first[1] == "high" ? .high : .low)
            try Staquia.withNoiseSeed(UInt64(first[3])!) {
                var list = LexicalList<TaskRow>(system: system)
                var high: Position?
                for row in group {
                    line += 1
                    let (operation, arguments) = (row[4], row[5])
                    var result: String
                    switch operation {
                    case "push": result = outcome { () throws(LexicalError<Int>) in try list.append(TaskRow(id: Int(arguments)!)) }
                    case "unshift": result = outcome { () throws(LexicalError<Int>) in try list.prepend(TaskRow(id: Int(arguments)!)) }
                    case "delete": result = outcome { () throws(LexicalError<Int>) in try list.remove(id: Int(arguments)!) }
                    case "move": result = move(&list, arguments)
                    case "repair":
                        let id = Int(fields(arguments, ",")[0])!
                        result = affected { () throws(LexicalError<Int>) in try list.repair(id) }
                    case "core":
                        let ids = fields(arguments, ",").map { Int($0)! }
                        let (left, right) = (list[id: ids[0]]!.position, list[id: ids[1]]!.position)
                        result = encode { () throws(PositionError) in try system.core(left, right) }
                    case "chain":
                        let start = list.first!
                        let other = high ?? list[id: start.next!]!.position
                        let core = Result<Position, PositionError> { () throws(PositionError) in try system.core(start.position, other) }
                        switch core {
                        case .success(let position): high = position
                        case .failure(let error): high = error.isWarning ? error.position : nil
                        }
                        result = encode { () throws(PositionError) in try core.get() }
                    default:
                        throw FixtureError.unknown(operation)
                    }
                    if operation != "chain" {
                        high = nil
                    }
                    let actual = state(list)
                    if !same(result, row[6]) || !same(actual, row[7]) {
                        failures.append("line \(line): \(row[0...3].joined(separator: " ")) \(operation)(\(arguments))\n  Swift: \(result) [\(actual)]\n  JS: \(row[6]) [\(row[7])]")
                    }
                }
            }
        }
        #expect(failures.isEmpty, "\(failures.count) differ:\n\(failures.prefix(10).joined(separator: "\n"))")
        #expect(line == 7_334)
    }
}
