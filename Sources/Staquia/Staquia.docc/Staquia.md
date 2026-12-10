# ``Staquia``

Short lexicographic positions for ordered lists: moving an item writes one row.

## Overview

Every item of a list stores a short string, its **position**, and sorting those strings gives the order of the list.
When an item moves, only its own position changes: its neighbors are never touched. That makes Staquia a fit for
lists and tables stored in a database, where reordering one row should mean writing one row.

- Zero dependencies, Swift 6 with strict concurrency, Linux and every Apple platform. Systems, positions and lists
  are `Sendable` values.
- Failures are typed: operations throw ``PositionError``, ``LexicalError`` or ``CreateError``, enums you match with
  `catch .case`.
- The same positions as the JavaScript, Rust, Python, C#, Java and Go libraries, checked with more than 50,000
  recorded operations: an iOS app can read and write the positions stored by a server in another language.

Any type with an id and a position string works with a ``LexicalList``: conform it to ``Positioned``.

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

The [documentation site](https://nona9614.github.io/staquia/#view=get-started&lang=swift) explains how positions work,
how to store them in a database and how to handle the errors.

## Topics

### Number systems and positions

- ``Staquia/Staquia``
- ``Position``
- ``Direction``

### Lists

- ``LexicalList``
- ``LexicalItem``
- ``Positioned``

### Concurrent edits

- ``Noise``
- ``ConfigurableNoise``

### Errors

- ``CreateError``
- ``PositionError``
- ``LexicalError``

### Building on Staquia

Write your code against these protocols to swap or mock the system.

- ``Forger``
- ``Spacer``
- ``OverflowVerifier``
