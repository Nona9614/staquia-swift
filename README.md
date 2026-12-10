<img src="https://nona9614.github.io/staquia/brand/staquia.svg" alt="" width="72" align="right" />

# Staquia for Swift

[![CI](https://github.com/Nona9614/staquia-swift/actions/workflows/ci.yml/badge.svg)](https://github.com/Nona9614/staquia-swift/actions/workflows/ci.yml)
![Swift](https://img.shields.io/badge/Swift-6.0%2B-orange.svg)
![platforms](https://img.shields.io/badge/platforms-Linux%20%7C%20Apple-blue.svg)
![dependencies](https://img.shields.io/badge/dependencies-0-brightgreen.svg)
[![license](https://img.shields.io/badge/license-MIT-blue.svg)](#license)

Short lexicographic positions for ordered lists: moving an item writes one row.

- Zero dependencies, Swift 6 (strict concurrency), Linux and every Apple platform. Systems, positions and lists are `Sendable` values.
- Failures are typed: every operation `throws(PositionError)`, `throws(LexicalError<ID>)` or `throws(CreateError)`, enums you match with `catch .case`.
- The same positions in all seven languages, checked with more than 50,000 recorded operations.

Staquia is a configurable, zero dependency, lexicographic **position** algorithm. It solves the reinsertion and sorting problem of long lists: every item stores a short string position, and sorting those strings gives the order of the list.

When an item is moved, only **its own** position changes, the surrounding items never need to be updated. This makes it ideal for lists and tables stored in a database, where reordering one row should mean writing one row.

The [documentation site](https://nona9614.github.io/staquia/#view=get-started&lang=swift) explains how positions work, how to use them in a database and how to handle the errors.

<!-- stq:begin libraries -->
This package is the Swift version of Staquia, which exists in seven languages. For the same system and operations all of them create **the same positions**, so an iOS app can read and write the positions stored by a JavaScript or Java server. The tests of the repository replay more than 50,000 operations recorded with the JavaScript library and assert the same strings.

| Language | Package | Latest version |
| -------- | ------- | -------------- |
| JavaScript | [staquia on npm](https://www.npmjs.com/package/staquia) | [![latest JavaScript version](https://img.shields.io/npm/v/staquia?label=npm)](https://www.npmjs.com/package/staquia) |
| Rust | [staquia on crates.io](https://crates.io/crates/staquia) | [![latest Rust version](https://img.shields.io/crates/v/staquia?label=crates.io)](https://crates.io/crates/staquia) |
| Python | [staquia on PyPI](https://pypi.org/project/staquia/) | [![latest Python version](https://img.shields.io/pypi/v/staquia?label=PyPI)](https://pypi.org/project/staquia/) |
| C# | [Staquia on NuGet](https://www.nuget.org/packages/Staquia) | [![latest C# version](https://img.shields.io/nuget/v/Staquia?label=NuGet)](https://www.nuget.org/packages/Staquia) |
| Java | [io.github.nona9614:staquia on Maven Central](https://central.sonatype.com/artifact/io.github.nona9614/staquia) | [![latest Java version](https://img.shields.io/maven-metadata/v?metadataUrl=https%3A%2F%2Frepo1.maven.org%2Fmaven2%2Fio%2Fgithub%2Fnona9614%2Fstaquia%2Fmaven-metadata.xml&label=Maven%20Central)](https://central.sonatype.com/artifact/io.github.nona9614/staquia) |
| Swift (this one) | [staquia-swift (Swift Package Manager)](https://github.com/Nona9614/staquia-swift) | [![latest Swift version](https://img.shields.io/github/v/tag/Nona9614/staquia-swift?sort=semver&label=tag)](https://github.com/Nona9614/staquia-swift) |
| Go | [github.com/Nona9614/staquia-go](https://pkg.go.dev/github.com/Nona9614/staquia-go) | [![latest Go version](https://img.shields.io/github/v/tag/Nona9614/staquia-go?sort=semver&label=tag)](https://pkg.go.dev/github.com/Nona9614/staquia-go) |
<!-- stq:end libraries -->

- [Install](#install)
- [Quick start](#quick-start)
- [How positions work](#how-positions-work)
- [Creating a system](#creating-a-system) (and [presets](#presets))
- [Positions](#positions)
- [Errors](#errors)
- [Lexical list](#lexical-list)
- [Storing positions in a database](#storing-positions-in-a-database)
- [Concurrent edits (noise)](#concurrent-edits-noise)
- [Differences with JavaScript](#differences-with-javascript)

## Install

With the Swift Package Manager, in `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/Nona9614/staquia-swift.git", from: "0.2.1"),
],
targets: [
    .target(name: "App", dependencies: [.product(name: "Staquia", package: "staquia-swift")]),
]
```

or in Xcode, File > Add Package Dependencies with the same URL. The module is `Staquia` (`import Staquia`).

Swift 6.0 or later; macOS 10.15, iOS 13, tvOS 13, watchOS 6, visionOS 1 or Linux.

## Quick start

Any type with an id and a position string works: conform it to `Positioned` (`Identifiable` with a `var position: String`).

```swift
import Staquia

struct Todo: Positioned {
    let id: Int
    var title: String
    var position = ""
}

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
```

Every new position ends with one random digit, the low noise of the presets (see [Concurrent edits](#concurrent-edits-noise)): `"mmmmm"`, `"mmmmn"` and `"mmmmo"` with a random letter each, and the moved task a position between the first two.

## How positions work

A system has a zero character and a range of characters from `first` to `last`: they are the digits of a number system of base `(last - first) + 2`. A position is a number written with those digits, split in two sections:

- `N`, of a fixed length `ln`: stacking an item before or after the list adds or subtracts `1` here, so positions never get longer.
- `Z`, of up to `lz` digits: moving an item between two adjacent positions takes the middle value here, one digit longer.

Positions compare exactly as their strings compared by the codes of their characters, so a database sorts them with a plain `ORDER BY position` (with a binary collation). Moving items again and again into the same gap makes positions grow: the system warns at the **threshold** length and fails at the **overflow** length, and the list can then be repaired around that item (`repair`, only the positions near it spaced again) or rebalanced (every position spaced again).

## Creating a system

```swift
// The alphabet: "!" is 0, "a" is 1 and "z" is 26, a base 27 system
let alphabet = try Staquia(zero: "!", first: "a", last: "z", ln: 5, lz: 15, threshold: 0.15)
print(alphabet.base, alphabet.maxLength, alphabet.thresholdLength) // 27 20 17
```

The initializer checks the configuration once and throws a `CreateError` when it breaks a rule, the same rules and messages as the other libraries:

- the characters are not `zero < first <= last`, or one is a surrogate or above `U+FFFF` (the range must be in the Basic Multilingual Plane), so Swift, JavaScript, Rust, Python, C#, Java, UTF-8 and UTF-16 compare them in the same order,
- `ln` or `lz` is below `1`, or `ln + lz` is above `32` (`Staquia.lengthLimit`),
- the threshold factor is not from `0` to `1`,
- the noise doesn't leave 2 digits of `lz` for the order.

A configuration written by hand can only fail by a bug, so `try!` is fine there. For one that comes from your settings or your users, catch the error:

```swift
do throws(CreateError) {
    use(try Staquia(zero: "!", first: "a", last: "z", ln: settings.ln, lz: settings.lz, threshold: 0.15))
} catch {
    print(error) // The lengths must be ln >= 1, lz >= 1 and ln + lz <= 32 (got ln = 0, lz = 15).
}
```

### Presets

Ready to use systems, no parameters to choose. `Staquia.ascii` and the other presets have the defaults; change their `Options` for other lengths or noise:

```swift
var options = Staquia.Options.urlSafe
options.ln = 6
options.noise = .high
let wide = try Staquia(options)
```

| Preset | Characters | Base | Start | Pick it when |
| --- | --- | --- | --- | --- |
| `Staquia.ascii` | `!` + printable ASCII from `#` to `~` without `'`, `\` and `` ` `` | 90 | `PPPPP!` | you want plain ASCII: the most compact per byte, nothing to escape in JSON, SQL or logs |
| `Staquia.urlSafe` | `-`, `0`-`9`, `A`-`Z`, `_`, `a`-`z` | 64 | `VVVVV-` | positions go in URLs, file names or HTML ids |
| `Staquia.base36` | `0`-`9`, `a`-`z` | 36 | `iiiii0` | the column is case insensitive (SQL Server's and MySQL's defaults, spreadsheets) or keys must be alphanumeric |
| `Staquia.alphabet` | `!` + `a`-`z` | 27 | `mmmmm!` | you want to read them in logs and docs (every example here uses it) |
| `Staquia()` | `!` + `°` to `ұ` | 1027 | `ʰʰʰʰʰ!` | the shortest in characters (PostgreSQL `varchar(n)` counts characters) |

Every preset has `ln = 5`, `lz = 20` (positions up to 25 characters, a `varchar(25)` column), a threshold of `0.15` and low noise. The start positions of the table are without the noise.

Any other set of characters works too, not only a range: `Staquia(characters:ln:lz:threshold:noise:)` takes the zero followed by every digit, sorted by their code.

```swift
// The digits without the vowels: "0" is the zero, base 22
let noVowels = try Staquia(characters: "0bcdfghjklmnpqrstvwxyz", ln: 5, lz: 15, threshold: 0.15)
```

A system is a `Sendable` value: create one when your app starts and share it freely.

## Positions

```swift
let system = try Staquia(zero: "!", first: "a", last: "z", ln: 5, lz: 15, threshold: 0.15)

let start = try system.start()            // the middle digit, as much room before as after
let after = try system.next(start)
let core = try system.core(start, after)  // between both, in either order
print(start, core, after)                 // mmmmm! mmmmmn mmmmn!

// From a stored string; shorter strings are completed with zeroes to the right
print(try system.forge("xy"))             // xy!!!!
```

A `Position` is an immutable value: its digits and the meaning of them (the characters of its system and `ln`), so it is `Comparable`, `Hashable` and `Sendable`. `description` is the string to store and `count` its length. `n`, `z` and `digits` give its digits, and `system.fromDigits(_:)` creates a position back from them.

Sort positions as `Position` values, or their strings by the codes of their characters (`unicodeScalars` or `utf8`), never with `String`'s `<`: Swift compares strings by their Unicode canonical equivalence, and the default system includes combining marks.

```swift
let stored = ["mmmmn!", "mmmmm!", "mmmmmn"]
let sorted = stored.sorted { $0.unicodeScalars.lexicographicallyPrecedes($1.unicodeScalars) }
print(sorted) // ["mmmmm!", "mmmmmn", "mmmmn!"]
```

## Errors

Every operation that can fail throws a typed error, an enum: match the cases you handle with `do throws(...)` and `catch .case`, and it tells what failed and how to fix it.

```swift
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
```

| Error | When |
| --- | --- |
| `PositionError.invalidCharacter` | `forge` found a character that is not a digit of the system (the character and its index) |
| `PositionError.overflow` | the position would be longer than `ln + lz` (`length`, `limit`) |
| `PositionError.edgeReached` | `next` of the last value of `N` / `previous` of the first one (`direction`) |
| `PositionError.thresholdReached` | the position reached the threshold: it is still valid but the list should be repaired |
| `PositionError.collisionRisk` | the random digits of the noise didn't fit whole: the position is valid but more likely to collide |
| `PositionError.systemMismatch` | the position was created by a system with another configuration |
| `LexicalError<ID>` | an operation of a list failed: `.notFound(id)`, `.duplicateID(id)`, `.notAdjacent`, `.position(PositionError)`... |
| `CreateError` | the configuration of a system breaks a rule |

`error.isWarning` tells the two position errors that still carry a valid position (`error.position`), and `isOverflow`, `isThresholdReached`, `isCollisionRisk`, `isMismatch` and `isInvalid` the others. Every error's `description` is the same message as the other libraries.

## Lexical list

`LexicalList<Value>` keeps the order of your values and their positions in sync, a linked list of items found by their id. It is a value type, like the standard collections. Every operation writes the new position into the changed values and returns them: in the usual case only one, the only row to save. When an operation throws, the list doesn't change. With a struct the list writes into its own copy, so read the position from the returned item's `value`; with a class it writes into your object.

| Method | |
| --- | --- |
| `append(_:)` / `prepend(_:)` | adds at the end / start |
| `move(_:after:before:)` | moves between two neighbors, only the moved item changes; with only `after` to the end, with only `before` to the start |
| `remove(id:)` / `removeAll()` | removes the item and gives its value back / removes every item |
| `set(_:)` | loads rows already sorted by position (any `Sequence`), verified and not changed |
| `setUntrusted(_:)` | loads untrusted rows and repairs them: sorted, duplicates and invalid positions given new ones |
| `sort(by:)` | sorts (stable) and spaces every position again from the start |
| `rebalance()` | spaces every position again keeping the order |
| `repair(_:reach:)` | spaces again only the positions around an item (8 on each side), to retry after its gap is full |
| `head()` / `tail()` | the position a new item would get at the start / end |
| `update(_:_:)` | changes a value in place, keeping its position |
| `count`, `for in`, `map`..., `item(at:)`, `[id:]`, `contains(id:)`, `first`, `last` | reading (a `Sequence` in order) |
| `select(_:)` / `deselect()` / `selected` | the selected item, cleared when it is removed |

Each `LexicalItem` has the `id`, your `value`, its `position` and the ids of its `previous` and `next` items.

When a move fails because its gap is full, repair the positions around it and move again:

```swift
do throws(LexicalError<Int>) {
    try list.move(id, after: previous, before: next)
} catch .position(_) {
    let repaired = try list.repair(previous)
    save(repaired) // usually 17 rows or fewer, in one transaction
    try list.move(id, after: previous, before: next)
} catch {
    print(error) // a missing item or neighbors that are not adjacent
}
```

`repair` takes any item next to the full gap: the item before it, or the one after it when the move goes to the top and there is no item before it (`list.repair(previous ?? next)`).

## Storing positions in a database

<!-- stq:begin database -->
Store the position in a text column and always read the rows `ORDER BY position`. The database **must compare the positions byte by byte** (a binary collation), otherwise its order won't match the library order: many collations ignore symbols like the `!` zero, or the letter case.

| Database   | Binary collation                                            |
| ---------- | ----------------------------------------------------------- |
| PostgreSQL | `COLLATE "C"` or `COLLATE "POSIX"`                          |
| MySQL      | `utf8mb4_bin`                                               |
| SQL Server | `Latin1_General_100_BIN2_UTF8` (or any `_BIN2` collation)   |
| SQLite     | `BINARY` (the default)                                      |
| MongoDB    | The default string comparison, without a `collation` option |

```sql
-- PostgreSQL
CREATE TABLE tasks (
  id       serial PRIMARY KEY,
  list_id  integer NOT NULL,
  title    text NOT NULL,
  position varchar(25) COLLATE "C" NOT NULL,
  -- One position per list, checked at the end of the transaction
  CONSTRAINT tasks_position UNIQUE (list_id, position) DEFERRABLE INITIALLY DEFERRED
);
```

`varchar(25)` holds every position of the presets. Check the collation once when you create the table: `SELECT collation_name FROM information_schema.columns WHERE table_name = 'tasks' AND column_name = 'position'` must name a binary collation (empty means the database default, which is rarely binary). A wrong collation fails late, at the first position with a `!`: loading the rows returns a `LexicalError.notOrdered` error that shows both positions. `setUntrusted` would hide it and rewrite positions on every load, so fix the collation instead.

Only PostgreSQL can defer the unique check to the end of the transaction. SQLite (drop `COLLATE` and `DEFERRABLE`, keep a plain `UNIQUE (list_id, position)`), MySQL and SQL Server check it row by row or statement by statement, so a `repair` or `rebalance` saved row by row can fail: a new position may still belong to a row saved a moment later. Save those rows in two steps in the same transaction: first `UPDATE tasks SET position = CONCAT(' ', id) WHERE id IN (...)` (on SQLite write `' ' || id`: `CONCAT` only exists since SQLite 3.44), then the new positions.

Two users who move items into the same gap at the same time can get the same position (noise makes it rare). The unique constraint rejects the second write: roll back, read the rows again and repeat the move with the new neighbors.

Read the rows `ORDER BY position` into a list with `set(_:)` (any row type that conforms to `Positioned`: a GRDB record, a Core Data or SwiftData model), and save only the rows each operation returns. A new row has no id until the `INSERT`, so take its position first, `list.tail()` for the end or `list.head()` for the top, and let the database give the id: `INSERT INTO tasks (list_id, title, position) VALUES (...) RETURNING id`. The [Database chapter](https://nona9614.github.io/staquia/#view=database&lang=swift) has the tables for SQLite, MySQL and SQL Server, the ORM recipes and how to migrate an integer order column.
<!-- stq:end database -->

## Concurrent edits (noise)

When two clients move an item into the same gap at the same time, both get the **same** position and the unique constraint of the database rejects one of the writes. With noise every new position ends with random digits, so both writes succeed. The default system and the presets have **low** noise; the initializers have none unless you pass it:

```swift
var options = Staquia.Options.default
options.noise = .high
let noisy = try Staquia(options)
print(try noisy.start().count) // 7: N and two random digits
```

| Noise | Random digits | Collision odds of two clients (default system) | Moves into one gap (default system) |
| --- | --- | --- | --- |
| `.off` (initializers) | 0 | always the same position | 160 to 176 |
| `.low` (presets) | 1 | 1 in 1,026 | about 100 to 158 |
| `.high` | 2 | 1 in about a million | about 98 to 150 |

- The two items keep an arbitrary but **stable** order: the strings never change, so every client and every `ORDER BY` sees the same one.
- Positions still sort as **plain strings**: the random digits never make a position pass its neighbor, and a position never ends with the zero.
- When the random digits don't fit whole a `PositionError.collisionRisk` is thrown with the valid position: `repair` the list.
- Only `start`, `next`, `previous` and `core` (and so `append`, `prepend` and `move`) are noisy. `rebalance`, `sort`, `set` and `repair` stay deterministic.
- `system.deterministic()` switches the system to the positions without the random digits, `noisy()` back to them. Both systems are still equal (`==`).

The random digits come from **SplitMix64**, the same generator as the other libraries, seeded from the system's random source, so you never need to seed it. For tests, `Staquia.withNoiseSeed(42) { ... }` runs its closure with its own generator, the same digits on every run and the same positions as the other languages, without touching the shared one (tests that run in parallel stay independent); `Staquia.noiseSeed(42)` seeds the shared generator. Never give every client the same seed (a constant or the clock), or they all draw the same digits and collide again.

## Protocols

Like the JavaScript library, the API is split in protocols, so your code can depend on what it uses and swap the implementation (a fake or a decorator in your tests): `Staquia` conforms to `Forger` (`start`, `next`, `previous`, `core`, `forge`, `fromDigits`), `Spacer` (`spread`, `stackRoom`), `OverflowVerifier` (`hasOverflow`, `isThresholdReached`) and `ConfigurableNoise` (`deterministic`, `noisy`).

```swift
// Depends on Forger only: the system in production, anything that conforms to it in a test
struct Ordering {
    let forger: any Forger

    func between(_ before: Position, _ after: Position) -> String? {
        try? forger.core(before, after).description
    }
}
```

## Differences with JavaScript

The logic and the positions are the same; the API follows the Swift API Design Guidelines:

- The names of the standard collections: `append` / `prepend` instead of `push` / `unshift`, `remove(id:)` instead of `delete`, `[id:]` instead of `find`, `item(at:)` instead of `at`, `for in` instead of `toArray()`.
- `move(_:after:before:)` takes `nil` (or no argument) for a missing neighbor.
- `LexicalItem.previous` and `next` are the ids of the neighbors.
- Errors are thrown, typed: `PositionError`, `LexicalError<ID>` and `CreateError` enums instead of the result objects. `OverflowError` is two cases, `.overflow` and `.edgeReached`.
- Systems are created with initializers (`Staquia(zero:first:last:ln:lz:threshold:noise:)`, `Staquia(characters:...)`, `Staquia(_ options:)`) instead of `create`, and the presets are static properties.
- A system and a list are values: `deterministic()` and `noisy()` are `mutating`, and a copy of a list is independent.
- Characters are `Unicode.Scalar`s, and positions are compared by their codes (see [Positions](#positions)).
- `position.count` is the length of the stored string (`"mmmmm!"` is 6); JavaScript's `position.length` is the length measured when the position was created, which doesn't count the zeroes that complete it (5). The checks use that measured length in every language.
- `Staquia.withNoiseSeed(_:_:)` seeds only the current task, a Swift addition for parallel tests.

## Running the tests

```bash
swift test
```

The tests of the JavaScript library are ported with the same names (`Tests/StaquiaTests`, with swift-testing), and every example of this README is compiled and run by `ReadmeTests`.

`CrossLanguageTests` replays the operations recorded in `Tests/StaquiaTests/Fixtures/*.tsv` with the JavaScript library: 33,229 positions, 12,712 list operations and 7,334 seeded noisy operations, all identical. To record them again, from the `javascript/` folder of the staquia repository:

```bash
node_modules/.bin/tsx ../rust/tests/fixtures/generate.ts
```

and copy `rust/tests/fixtures/*.tsv` to `swift/Tests/StaquiaTests/Fixtures/` (or run `stq generate` from the workspace).

## License

[MIT](LICENCE)
