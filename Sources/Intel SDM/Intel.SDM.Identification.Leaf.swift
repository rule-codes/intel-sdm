public import Binary

extension Intel.SDM.Identification {

    @frozen
    public struct Leaf: Sendable, Hashable, RawRepresentable, Comparable,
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

extension Intel.SDM.Identification.Leaf {
    @inlinable
    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

extension Intel.SDM.Identification.Leaf: Binary.Serializable {}

extension Intel.SDM.Identification.Leaf {

    @usableFromInline
    var eax: UInt32 { rawValue }
}
