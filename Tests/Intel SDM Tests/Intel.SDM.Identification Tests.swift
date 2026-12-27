import Testing

@testable import Intel_SDM

enum `Intel.SDM.Identification Tests` {}

extension `Intel.SDM.Identification Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
    }
}

extension `Intel.SDM.Identification Tests`.Test.Unit {
    @Test
    func `registers are ordered as the numbers they hold`() {
        let registers = [0x8000_0000, 1, 0] as [Intel.SDM.Identification.Register]
        #expect(registers.sorted() == [0, 1, 0x8000_0000])
    }

    @Test
    func `query leaf 0 returns vendor string`() {
        #if arch(x86_64) || arch(i386)
            guard let result = Intel.SDM.Identification.query(leaf: 0) else {
                Issue.record("CPUID leaf 0 failed on x86")
                return
            }

            #expect(result.eax >= 1, "Max leaf should be at least 1")

            let ebx = result.ebx.rawValue
            let edx = result.edx.rawValue
            let ecx = result.ecx.rawValue
            let vendorBytes = [ebx, edx, ecx].flatMap { register in
                (0..<4).map { UInt8(truncatingIfNeeded: register >> ($0 * 8)) }
            }

            let vendor = String(decoding: vendorBytes, as: UTF8.self)
            #expect(!vendor.isEmpty, "Vendor string should not be empty")
        #else

            let result = Intel.SDM.Identification.query(leaf: 0)
            #expect(result == nil, "CPUID should return nil on non-x86")
        #endif
    }

    @Test
    func `query leaf 1 returns feature flags`() {
        #if arch(x86_64) || arch(i386)
            guard let result = Intel.SDM.Identification.query(leaf: 1) else {
                Issue.record("CPUID leaf 1 failed on x86")
                return
            }

            let hasFPU = (result.edx.rawValue & 1) != 0
            #expect(hasFPU, "FPU bit should be set")
        #else
            let result = Intel.SDM.Identification.query(leaf: 1)
            #expect(result == nil)
        #endif
    }

    @Test
    func `query with subleaf works`() {
        #if arch(x86_64) || arch(i386)

            guard let leaf0 = Intel.SDM.Identification.query(leaf: 0) else {
                Issue.record("CPUID leaf 0 failed")
                return
            }

            if leaf0.eax >= 0x0B {
                let result = Intel.SDM.Identification.query(leaf: 0x0B, subleaf: 0)
                #expect(result != nil, "Subleaf query should succeed when leaf is supported")
            }
        #else
            let result = Intel.SDM.Identification.query(leaf: 0x0B, subleaf: 0)
            #expect(result == nil)
        #endif
    }

    @Test
    func `query leaf above the maximum returns nil`() {
        #if arch(x86_64) || arch(i386)
            guard let leaf0 = Intel.SDM.Identification.query(leaf: 0) else {
                Issue.record("CPUID leaf 0 failed")
                return
            }
            let above = Intel.SDM.Identification.Leaf(rawValue: leaf0.eax.rawValue + 1)
            #expect(Intel.SDM.Identification.query(leaf: above) == nil)
            #expect(Intel.SDM.Identification.query(leaf: above, subleaf: 0) == nil)
        #else
            #expect(Intel.SDM.Identification.query(leaf: 0x7FFF_FFFF) == nil)
        #endif
    }

    @Test(arguments: [0, 1] as [UInt32])
    func `leaf 0x0B gives back the subleaf it was asked for, where the processor has it`(number: UInt32) throws {
        let subleaf = Intel.SDM.Identification.Subleaf(rawValue: number)
        let result = Intel.SDM.Identification.query(leaf: 0x0B, subleaf: subleaf)
        #if arch(x86_64) || arch(i386)
            guard try #require(Intel.SDM.Identification.query(leaf: 0)).eax >= 0x0B else { return }
            let level = try #require(result)
            guard level.ebx.rawValue & 0xFFFF != 0 else { return }
            #expect(level.ecx.rawValue & 0xFF == number)
        #else
            #expect(result == nil)
        #endif
    }
}
