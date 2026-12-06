public import Binary

extension Intel.SDM.Identification {

    public struct Register: Sendable, Hashable, RawRepresentable, Comparable,
        ExpressibleByIntegerLiteral
    {
        public var rawValue: UInt32

        @inlinable
        public init(rawValue: UInt32) {
            self.rawValue = rawValue
        }

        @inlinable
        public init(_ rawValue: UInt32) {
            self.rawValue = rawValue
        }

        @inlinable
        public init(integerLiteral value: UInt32) {
            self.rawValue = value
        }
    }
}

extension Intel.SDM.Identification.Register {
    @inlinable
    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

extension Intel.SDM.Identification.Register: Binary.Serializable {}

extension Intel.SDM.Identification.Register {

    /// Whether the bit at `position`, counted from the least significant bit, is set.
    @usableFromInline
    func bit(_ position: UInt32) -> Bool {
        rawValue & (1 << position) != 0
    }
}
