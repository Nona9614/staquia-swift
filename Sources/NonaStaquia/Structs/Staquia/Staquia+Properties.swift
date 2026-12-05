extension Staquia {
    /// The character of the digit `0`.
    public var zero: Unicode.Scalar {
        system.signature.zero
    }

    /// The first digit.
    public var first: Unicode.Scalar {
        system.signature.first
    }

    /// The last digit.
    public var last: Unicode.Scalar {
        system.signature.last
    }

    /// The base: the zero and every digit.
    public var base: Int {
        system.base
    }

    /// The fixed length of `N`.
    public var ln: Int {
        system.ln
    }

    /// The maximum length of `Z`.
    public var lz: Int {
        system.lz
    }

    /// The maximum length of a position, `ln + lz`.
    public var maxLength: Int {
        system.lmax
    }

    /// The length from which a position reached the threshold, `ceil((1 - threshold) * maxLength)`.
    public var thresholdLength: Int {
        system.lthreshold
    }

    /// The threshold factor.
    public var threshold: Double {
        system.factor
    }
}
