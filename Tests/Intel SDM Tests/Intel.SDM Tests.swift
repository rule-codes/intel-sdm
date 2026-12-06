import Testing

@testable import Intel_SDM

enum `Intel.SDM Tests` {}

extension `Intel.SDM Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
    }
}

extension `Intel.SDM Tests`.Test.Unit {
    @Test
    func `Intel.SDM namespace exists`() {

        typealias X86 = Intel.SDM
        #expect(true)
    }

    @Test
    func `Intel.SDM.Identification namespace exists`() {
        typealias Identification = Intel.SDM.Identification
        #expect(true)
    }

    @Test
    func `Intel.SDM.Random namespace exists`() {
        typealias Random = Intel.SDM.Random
        #expect(true)
    }

    @Test
    func `Intel.SDM.Timestamp namespace exists`() {
        typealias Timestamp = Intel.SDM.Timestamp
        #expect(true)
    }

    @Test
    func `Intel.SDM.Vector reserved namespace exists`() {
        typealias Vector = Intel.SDM.Vector
        #expect(true)
    }

    @Test
    func `Intel.SDM.Crypto reserved namespace exists`() {
        typealias Crypto = Intel.SDM.Crypto
        #expect(true)
    }

    @Test
    func `Re-exported CPU primitives are accessible`() {

        typealias Spin = CPU.Spin
        typealias Barrier = CPU.Barrier
        typealias Cache = CPU.Cache
        typealias Timestamp = CPU.Timestamp
        typealias Integrity = CPU.Integrity

        CPU.Spin.hint()
        CPU.Barrier.compiler()
        let _ = CPU.Timestamp.read()

        #expect(true)
    }
}
