public import x86_Shims

extension Intel.SDM.Timestamp {

    @frozen public struct Read {
        @usableFromInline
        internal init() {}
    }
}

extension Intel.SDM.Timestamp.Read {

    @inline(always)
    public func serialized() -> (value: CPU.Timestamp, processor: Intel.SDM.Processor.ID) {
        serialized(isAvailable: Self.available)
    }

    @inlinable
    internal func serialized(isAvailable: Bool) -> (value: CPU.Timestamp, processor: Intel.SDM.Processor.ID) {
        guard isAvailable else { return (.init(0), .init(rawValue: 0)) }
        var processorID: UInt32 = 0
        let timestamp = unsafe swift_x86_timestamp_serialized_v1(&processorID)
        return (.init(timestamp), .init(rawValue: processorID))
    }
}

extension Intel.SDM.Timestamp.Read {

    @usableFromInline
    static let available: Bool =
        Intel.SDM.Identification.query(leaf: 0x8000_0001)?.edx.bit(27) == true
}

extension Intel.SDM.Timestamp.Read: Swift.Equatable {}
extension Intel.SDM.Timestamp.Read: Swift.Hashable {}
