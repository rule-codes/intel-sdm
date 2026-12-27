import Intel_SDM
import Testing

enum `Intel.SDM.Instruction Tests` {}

extension `Intel.SDM.Instruction Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `Intel.SDM.Instruction Tests`.Test.Unit {
    @Test(arguments: [
        ([0xC3], UInt(1), Intel.SDM.Instruction.Map.primary, UInt8(0xC3)),
        ([0xE8, 0, 0, 0, 0], 5, .primary, 0xE8),
        ([0x48, 0x8B, 0x05, 0, 0, 0, 0], 7, .primary, 0x8B),
        ([0x48, 0xB8, 1, 2, 3, 4, 5, 6, 7, 8], 10, .primary, 0xB8),
        ([0x66, 0x0F, 0x1F, 0x44, 0x00, 0x00], 6, .escape0F, 0x1F),
        ([0x0F, 0x84, 0, 0, 0, 0], 6, .escape0F, 0x84),
        ([0xF7, 0xC1, 1, 0, 0, 0], 6, .primary, 0xF7),
        ([0xF7, 0xD9], 2, .primary, 0xF7),
        ([0x66, 0x0F, 0x3A, 0x0F, 0xC1, 0x08], 6, .escape0F3A, 0x0F),
        ([0xC5, 0xF8, 0x77], 3, .escape0F, 0x77),
        ([0xC4, 0xE3, 0x79, 0x16, 0xC0, 0x01], 6, .escape0F3A, 0x16),
        ([0x62, 0xF1, 0x7C, 0x48, 0x10, 0x44, 0x24, 0x01], 8, .escape0F, 0x10),
        ([0x8B, 0x84, 0x24, 0, 1, 0, 0], 7, .primary, 0x8B),
    ])
    func `an instruction's length is its prefixes, opcode, operand bytes and immediate`(
        bytes: [UInt8],
        length: UInt,
        map: Intel.SDM.Instruction.Map,
        opcode: UInt8
    ) throws {
        let instruction = try #require(Intel.SDM.Instruction(decoding: bytes, at: 0))
        #expect(instruction.length == Cardinal(length))
        #expect(instruction.map == map)
        #expect(instruction.opcode == opcode)
    }

    @Test
    func `an indirect call names its form in the register field`() throws {
        let call = try #require(Intel.SDM.Instruction(decoding: [0xFF, 0xD0], at: 0))
        #expect(call.opcode == 0xFF && call.register == 2)
        let jump = try #require(Intel.SDM.Instruction(decoding: [0x41, 0xFF, 0xE3], at: 0))
        #expect(jump.opcode == 0xFF && jump.register == 4 && jump.length == Cardinal(3))
    }

    @Test
    func `decoding starts at the offset given`() throws {
        let instruction = try #require(Intel.SDM.Instruction(decoding: [0x90, 0x90, 0xE9, 0, 0, 0, 0], at: 2))
        #expect(instruction.length == Cardinal(5) && instruction.opcode == 0xE9)
    }
}

extension `Intel.SDM.Instruction Tests`.Test.`Edge Case` {
    @Test
    func `an instruction cut short is not decoded`() {
        #expect(Intel.SDM.Instruction(decoding: [0xE8, 0, 0], at: 0) == nil)
        #expect(Intel.SDM.Instruction(decoding: [0x66], at: 0) == nil)
        #expect(Intel.SDM.Instruction(decoding: [0xC3], at: 1) == nil)
    }
}

extension `Intel.SDM.Instruction Tests`.Test.Unit {
    fileprivate static let primary = [
        "222225112222251.", "2222251122222511", "222225.1222225.1", "222225.1222225.1",
        "................", "1111111111111111", "11.2....56231111", "2222222222222222",
        "36.3222222222222", "1111111111.11111", "9999111125111111", "2222222255555555",
        "3331..36413112.1", "2222...122222222", "2222222255.21111", ".1..113611111122",
    ]

    fileprivate static let escape = [
        "3333.22222.2.324", "3333333333333333", "3333....33333333", "222222.2........",
        "3333333333333333", "3333333333333333", "3333333333333333", "4444333233..3333",
        "6666666666666666", "3333333333333333", "222343..22234333", "3333333333433333",
        "3343444322222222", "3333333333333333", "3333333333333333", "3333333333333333",
    ]

    @Test
    func `every opcode of the one-byte and two-byte maps has the length of the manual, with register operands`() {
        for (lead, rows) in [([], Self.primary), ([0x0F], Self.escape)] as [([UInt8], [String])] {
            for (opcode, length) in zip(UInt8.min...UInt8.max, rows.joined()) where length != "." {
                let bytes = lead + [opcode, 0xC0] + [UInt8](repeating: 0, count: 8)
                let instruction = Intel.SDM.Instruction(decoding: bytes, at: 0)
                #expect(instruction.map { String($0.length.rawValue) } == String(length), "\(lead) \(opcode)")
                #expect(instruction?.opcode == opcode)
            }
        }
    }
}

extension `Intel.SDM.Instruction Tests`.Test.`Edge Case` {
    @Test(
        arguments: [
            [0x66, 0x05, 0, 0], [0xF3, 0x05, 0, 0, 0, 0], [0x48, 0x05, 0, 0, 0, 0], [0x66, 0xB8, 0, 0],
            [0x67, 0xA1, 0, 0, 0, 0], [0x64, 0xA1, 0, 0, 0, 0, 0, 0, 0, 0],
            [0x66, 0xF7, 0xC0, 0, 0], [0x66, 0xF7, 0xD0], [0xF6, 0xC8, 0], [0xF6, 0xD0],
            [0x8B, 0xC4], [0x8B, 0x00], [0x8B, 0x05, 0, 0, 0, 0], [0x8B, 0x45, 0], [0x8B, 0x85, 0, 0, 0, 0],
            [0x8B, 0x04, 0x24], [0x8B, 0x04, 0x25, 0, 0, 0, 0], [0x8B, 0x44, 0x25, 0], [0x8B, 0x84, 0x25, 0, 0, 0, 0],
            [0x81, 0x84, 0x25, 0, 0, 0, 0, 0, 0, 0, 0],
            [0x0F, 0x38, 0x00, 0xC0], [0x0F, 0x3A, 0x0F, 0xC0, 0], [0xC4, 0xE2, 0x79, 0x18, 0xC0],
            [0xC4, 0xE3, 0x79, 0x16, 0xC0, 0], [0xC5, 0xF9, 0x70, 0xC0, 0], [0xC5, 0xF9, 0xC6, 0xC0, 0],
            [0xC5, 0xF8, 0x58, 0xC0], [0x62, 0xF1, 0x7C, 0x48, 0x10, 0xC0],
        ] as [[UInt8]]
    )
    func `an instruction ends at its last byte and is not decoded without it`(bytes: [UInt8]) {
        let whole = Intel.SDM.Instruction(decoding: bytes + [0xCC, 0xCC], at: 0)
        #expect(whole.map { Int(bitPattern: $0.length) } == bytes.count)
        #expect(Intel.SDM.Instruction(decoding: [0x90] + bytes, at: 1) == whole)
        for count in bytes.indices {
            #expect(Intel.SDM.Instruction(decoding: Array(bytes.prefix(count)), at: 0) == nil)
        }
    }

    @Test
    func `a position past every array and a map that does not exist are not decoded`() {
        #expect(Intel.SDM.Instruction(decoding: [0xC3], at: Ordinal(UInt.max)) == nil)
        #expect(Intel.SDM.Instruction(decoding: [0xC3], at: Ordinal(UInt(Int.max))) == nil)
        #expect(Intel.SDM.Instruction(decoding: [0xC4, 0xE4, 0x79, 0x16, 0xC0, 0], at: 0) == nil)
    }
}
