public import Binary

extension Intel.SDM.Random {

    @frozen public struct Seed: Hashable, RawRepresentable {
        public var rawValue: UInt64

        @inlinable
        public init(rawValue: UInt64) {
            self.rawValue = rawValue
        }
    }
}

extension Intel.SDM.Random.Seed: Binary.Serializable {}
