public import Binary

extension Intel.SDM.Identification {

    public struct Subleaf: Sendable, Hashable, RawRepresentable, Comparable,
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

extension Intel.SDM.Identification.Subleaf {
    @inlinable
    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

extension Intel.SDM.Identification.Subleaf: Binary.Serializable {}

extension Intel.SDM.Identification.Subleaf {

    /// The subleaf as CPUID takes it, in ECX.
    @usableFromInline
    var ecx: UInt32 { rawValue }
}
