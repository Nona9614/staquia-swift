extension Staquia: Forger {
    /// The first position of a list: the middle digit repeated in the whole `N` (`"mmmmm!"` for the alphabet).
    public func start() throws(PositionError) -> Position {
        try system.forger.start(system).get()
    }

    /// The position right after another: `N + 1`, so stacking never makes positions longer.
    public func next(_ reference: Position) throws(PositionError) -> Position {
        try system.forger.next(system, reference).get()
    }

    /// The position right before another: `N - 1`.
    public func previous(_ reference: Position) throws(PositionError) -> Position {
        try system.forger.previous(system, reference).get()
    }

    /// A position between two others, in either order: the room of `N` first, then `Z`.
    public func core(_ previous: Position, _ next: Position) throws(PositionError) -> Position {
        try system.forger.core(system, previous, next).get()
    }

    /// The position of a string, checking that every character is a digit of the system: how a stored position is
    /// read back.
    public func forge(_ string: String) throws(PositionError) -> Position {
        try Forging.forge(system, string).get()
    }

    /// The position of its digits (``Position/digits``), `N` followed by `Z`, the most significant first.
    public func fromDigits(_ digits: [UInt16]) throws(PositionError) -> Position {
        try Forging.fromDigits(system, digits).get()
    }

    /// The middle character of the system, the one of every `N` digit of ``start()``.
    public var middle: Unicode.Scalar {
        Lexicon.middle(system)
    }
}
