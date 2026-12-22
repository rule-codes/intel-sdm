public import Binary

extension Intel.SDM.Processor {

    @frozen public struct ID: Hashable, RawRepresentable {
        public var rawValue: UInt32

        @inlinable
        public init(rawValue: UInt32) {
            self.rawValue = rawValue
        }
    }
}

extension Intel.SDM.Processor.ID: Binary.Serializable {}
