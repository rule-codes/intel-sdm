public import Binary

extension Intel.SDM.Identification {

    @frozen
    public struct Leaf: Hashable, RawRepresentable, ExpressibleByIntegerLiteral {
        public var rawValue: UInt32

        @inlinable
        public init(rawValue: UInt32) {
            self.rawValue = rawValue
        }

        @inlinable
        public init(integerLiteral value: UInt32) {
            self.rawValue = value
        }
    }
}

extension Intel.SDM.Identification.Leaf: Binary.Serializable {}

extension Intel.SDM.Identification.Leaf {

    @usableFromInline
    var eax: UInt32 { rawValue }
}
