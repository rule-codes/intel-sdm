import Testing

@testable import Intel_SDM

enum `Intel.SDM.Random Tests` {}

extension `Intel.SDM.Random Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
    }
}

extension `Intel.SDM.Random Tests`.Test.Unit {
    @Test
    func `a number is given only where the instruction exists and says it succeeded`() {
        func step(_ value: inout UInt64) -> Bool {
            value = 7
            return true
        }
        #expect(Intel.SDM.Random.draw(isAvailable: true, step) == 7)
        #expect(Intel.SDM.Random.draw(isAvailable: false, step) == nil)
        #expect(Intel.SDM.Random.draw(isAvailable: true) { _ in false } == nil)
    }

    @Test
    func `next returns random value on supported hardware`() {
        #if arch(x86_64) || arch(i386)

            guard let leaf1 = Intel.SDM.Identification.query(leaf: 1) else {
                return
            }

            let rdrandSupported = (leaf1.ecx.rawValue & (1 << 30)) != 0

            if rdrandSupported {

                var gotValue = false
                for _ in 0..<10 {
                    if Intel.SDM.Random.next() != nil {
                        gotValue = true
                        break
                    }
                }
                #expect(gotValue, "RDRAND should succeed at least once on supported hardware")

                if let v1 = Intel.SDM.Random.next(), let v2 = Intel.SDM.Random.next() {
                    #expect(v1 != v2, "Two random values should differ")
                }
            } else {
                #expect(Intel.SDM.Random.next() == nil, "RDRAND should return nil when CPUID lacks it")
            }
        #else
            let result = Intel.SDM.Random.next()
            #expect(result == nil, "RDRAND should return nil on non-x86")
        #endif
    }

    @Test
    func `seed returns random value on supported hardware`() {
        #if arch(x86_64) || arch(i386)

            guard let leaf7 = Intel.SDM.Identification.query(leaf: 7, subleaf: 0) else {
                return
            }

            let rdseedSupported = (leaf7.ebx.rawValue & (1 << 18)) != 0

            if rdseedSupported {

                var gotValue = false
                for _ in 0..<100 {
                    if Intel.SDM.Random.seed() != nil {
                        gotValue = true
                        break
                    }
                }

                #expect(gotValue, "RDSEED should succeed at least once on supported hardware")
            } else {
                #expect(Intel.SDM.Random.seed() == nil, "RDSEED should return nil when CPUID lacks it")
            }
        #else
            let result = Intel.SDM.Random.seed()
            #expect(result == nil, "RDSEED should return nil on non-x86")
        #endif
    }
}
