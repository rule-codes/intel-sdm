import Testing

@testable import Intel_SDM

enum `Intel.SDM.Timestamp Tests` {}

extension `Intel.SDM.Timestamp Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
    }
}

extension `Intel.SDM.Timestamp Tests`.Test.Unit {
    @Test
    func `serialized read is zero where the processor lacks the instruction`() {
        let (value, processor) = Intel.SDM.Timestamp.read.serialized(isAvailable: false)
        #expect(value == 0)
        #expect(processor.rawValue == 0)
    }

    @Test
    func `serialized read returns non-zero on x86`() {
        let (value, _) = Intel.SDM.Timestamp.read.serialized()

        #if arch(x86_64) || arch(i386)
            #expect(value.rawValue > 0, "RDTSCP should return non-zero on x86")
        #else
            #expect(value == 0, "RDTSCP should return 0 on non-x86")
        #endif
    }

    @Test
    func `serialized read values increase`() {
        #if arch(x86_64) || arch(i386)
            let (v1, _) = Intel.SDM.Timestamp.read.serialized()
            let (v2, _) = Intel.SDM.Timestamp.read.serialized()

            #expect(v2.rawValue >= v1.rawValue, "Timestamp should not decrease between reads")
        #else

        #endif
    }

    @Test
    func `serialized read returns processor ID`() {
        let (value, processorID) = Intel.SDM.Timestamp.read.serialized()

        #if arch(x86_64) || arch(i386)
            #expect(value.rawValue > 0, "RDTSCP should return non-zero")

            _ = processorID
        #else
            #expect(value == 0)
            #expect(processorID.rawValue == 0)
        #endif
    }

    @Test
    func `accessor pattern works`() {

        let read = Intel.SDM.Timestamp.read
        let _ = read.serialized()
    }
}
