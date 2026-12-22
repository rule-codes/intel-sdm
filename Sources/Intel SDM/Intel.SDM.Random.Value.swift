public import Binary

extension Intel.SDM.Random {

    @frozen public struct Value: Hashable, RawRepresentable {
        public var rawValue: UInt64

        @inlinable
        public init(rawValue: UInt64) {
            self.rawValue = rawValue
        }
    }
}

extension Intel.SDM.Random.Value: Binary.Serializable {}
