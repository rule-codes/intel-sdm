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
