# Staquia (Swift) Changelog

Select a version below to view the changelog history:

- [Staquia 0.2.1](#v021) **Current**
- [Staquia 0.2.0](#v020)
- [Staquia 0.1.0](#v010)

## V0.2.1

The same positions and the same API as 0.2.0.

- **Docs:** the Swift Package Index builds and hosts the DocC reference of the `Staquia` target (`.spi.yml`). A doc comment of `Staquia.Options.ascii` no longer reads as a symbol link, so the documentation builds without warnings.
- README: the libraries table has live version badges and the latest version of each library; the SQLite form of the two-step save (`' ' || id`).

## V0.2.0

The same positions as 0.1.0, the JavaScript library 0.8.0, the Rust crate 0.5.0 and the Go module 0.1.0.

- README: the retry when two users move into the same gap (roll back, read again, move again); the ASCII preset row no longer lists `"`, which is below `#` anyway.
- README: the shared database section and package table; with a struct the list writes the position into its own copy; which id `repair` takes when the move goes to the top.
- **Breaking:** `LexicalError.notOrdered` is now `notOrdered(index:previous:previousPosition:id:position:)`: patterns with labels need the new ones (`case .notOrdered:` still works). The not-ordered error of `set` names the two positions as they were received, and tells first to check that the database compares positions byte by byte (Postgres: `COLLATE "C"`): rows read with `ORDER BY position` come out of order with a wrong collation, and `setUntrusted` would hide that.

## V0.1.0

The first version: the same positions as the JavaScript library 0.8.0, the Rust crate 0.4.0, the Python package 0.1.1, the C# library 0.2.0 and the Java library 0.1.0.

- **Package:** the `Staquia` library product of the `staquia-swift` package (Swift Package Manager), Swift 6.0 or later in the Swift 6 language mode, zero dependencies; Linux, macOS 10.15, iOS 13, tvOS 13, watchOS 6, Mac Catalyst 13 and visionOS 1.
- **Systems:** `Staquia(zero:first:last:ln:lz:threshold:noise:)`, `Staquia(characters:ln:lz:threshold:noise:)`, `Staquia(_ options:)`, `Staquia()` (the default system) and the presets `Staquia.alphabet`, `.ascii`, `.urlSafe` and `.base36` (`ln = 5`, `lz = 20`, threshold `0.15`, low noise), changed through their `Staquia.Options`. An invalid configuration throws a `CreateError`. A system is a `Sendable`, `Hashable` value.
- **Positions:** `start`, `next`, `previous`, `core`, `forge`, `fromDigits`, `spread` and `stackRoom`, with typed throws (`throws(PositionError)`). `Position` is a `Comparable`, `Hashable`, `Sendable` value that compares like its string by the codes of its characters.
- **Errors:** the enums `PositionError` (`invalidCharacter`, `overflow`, `edgeReached`, `thresholdReached`, `collisionRisk`, `systemMismatch`, with `isWarning` and the `position` of the warnings), `LexicalError<ID>` (`position`, `notFound`, `duplicateID`, `missingNeighbors`, `selfNeighbor`, `notAdjacent`, `invalidPosition`, `notOrdered`) and `CreateError`, with the messages of the other libraries.
- **Noise:** `Noise.off`, `.low` and `.high`, SplitMix64 seeded from the system's random source; `Staquia.noiseSeed(_:)` seeds the shared generator and `Staquia.withNoiseSeed(_:_:)` gives a closure its own (a task local), for parallel tests.
- **LexicalList:** a value type and a `Sequence` for any `Positioned` value: `append`, `prepend`, `move(_:after:before:)`, `remove(id:)`, `removeAll`, `set`, `setUntrusted`, `sort(by:)` (stable), `rebalance`, `repair(_:reach:)`, `head`, `tail`, `update`, `select`, `deselect`, `[id:]` and `item(at:)`.
- **Protocols:** `Staquia` conforms to `Forger`, `Spacer`, `OverflowVerifier` and `ConfigurableNoise`.
- **Tests:** the JavaScript specs ported with the same names (swift-testing), the cross-language fixtures (33,229 positions, 12,712 list operations, 7,334 seeded noisy operations) replayed identically, and every README example compiled and run. CI on Swift 6.0 and 6.2 (Linux) and Xcode (macOS).
