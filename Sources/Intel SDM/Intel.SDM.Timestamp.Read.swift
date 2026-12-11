public import x86_Shims

extension Intel.SDM.Timestamp {

    @frozen public struct Read: Sendable {
        @usableFromInline
        internal init() {}
    }
}

extension Intel.SDM.Timestamp.Read {

    @inline(always)
    public func serialized() -> (value: CPU.Timestamp, processor: Intel.SDM.Processor.ID) {
        guard Self.available else { return (.init(0), .init(0)) }
        var processorID: UInt32 = 0
        let timestamp = unsafe swift_x86_timestamp_serialized_v1(&processorID)
        return (.init(timestamp), .init(processorID))
    }
}

extension Intel.SDM.Timestamp.Read {

    @usableFromInline
    static let available: Bool =
        Intel.SDM.Identification.query(leaf: 0x8000_0001).map { $0.edx.bit(27) } ?? false
}
