/// The direction of ``Staquia/next(_:)`` and ``Staquia/previous(_:)``, given by
/// ``PositionError/edgeReached(_:direction:)`` to tell which end of `N` was reached.
public enum Direction: Sendable, Hashable {
    /// Towards the last value of the system.
    case next
    /// Towards the first value of the system.
    case previous
}
