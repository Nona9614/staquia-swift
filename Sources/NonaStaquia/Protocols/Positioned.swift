/// A value that a ``LexicalList`` keeps in order: it has an id and stores its position string (JavaScript `Item`,
/// Rust `Item`, Java `Positioned`).
///
/// The list writes `position` every time it gives the value a new position, so the value always holds the string to
/// save in the database. With a class the list updates your own instance; with a struct it updates its copy, read it
/// back from the list (``LexicalItem/value``).
///
/// ```swift
/// struct Task: Positioned {
///     let id: Int
///     var title: String
///     var position = ""
/// }
/// ```
public protocol Positioned: Identifiable where ID: Sendable {
    /// The position string, empty when the value has none yet.
    var position: String { get set }
}
