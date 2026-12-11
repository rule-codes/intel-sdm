public import Binary

extension Intel.SDM.Random {

    @frozen public struct Value: Sendable, Hashable, RawRepresentable, ExpressibleByIntegerLiteral {
        public var rawValue: UInt64

        @inlinable
        public init(rawValue: UInt64) {
            self.rawValue = rawValue
        }

        @inlinable
        public init(_ rawValue: UInt64) {
            self.rawValue = rawValue
        }

        @inlinable
        public init(integerLiteral value: UInt64) {
            self.rawValue = value
        }
    }
}

extension Intel.SDM.Random.Value: Binary.Serializable {}
