#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Intel_SDM
    import Testing

    extension Allocations {
        @Test
        func `Timestamp read serialized`() {
            let read = Intel.SDM.Timestamp.read
            Self.record("Intel.SDM.Timestamp.Read.serialized()", expected: 0) { Benchmark.consume(read.serialized()) }
        }
    }
#endif
