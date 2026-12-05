/// Turns the random digits at the end of new positions off and on (JavaScript `IConfigurableNoise`, Rust
/// `ConfigurableNoise`). ``Staquia`` conforms to it.
///
/// ```swift
/// var system = Staquia.alphabet
/// system.deterministic()
/// let start = try system.start()  // "mmmmm!" on every run
/// system.noisy()
/// ```
public protocol ConfigurableNoise {
    /// Turns the noise back on after ``deterministic()``.
    mutating func noisy()
    /// Turns the noise off until ``noisy()``: the new positions are the same on every run.
    mutating func deterministic()
}
