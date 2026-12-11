public import Binary

extension Intel.SDM.Processor {

    @frozen public struct ID: Sendable, Hashable, RawRepresentable, ExpressibleByIntegerLiteral {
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

extension Intel.SDM.Processor.ID: Binary.Serializable {}
