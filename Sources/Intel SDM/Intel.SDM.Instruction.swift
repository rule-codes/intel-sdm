extension Intel.SDM {
    @frozen public struct Instruction: Sendable, Hashable {
        public let length: Cardinal
        public let map: Map
        public let opcode: UInt8
        public let modRM: UInt8?

        public init(length: Cardinal, map: Map, opcode: UInt8, modRM: UInt8?) {
            self.length = length
            self.map = map
            self.opcode = opcode
            self.modRM = modRM
        }
    }
}

extension Intel.SDM.Instruction {
    public var register: UInt8? { modRM.map { $0 >> 3 & 7 } }
}

extension Intel.SDM.Instruction {
    public init?(decoding bytes: [UInt8], at position: Ordinal) {
        guard let start = Int(exactly: position.rawValue), start >= 0 else { return nil }
        var rest = bytes.dropFirst(start)
        var operandSize16 = false
        var addressSize32 = false
        var wide = false
        guard var first = rest.popFirst() else { return nil }
        while Self.prefixes.contains(first) {
            if first == 0x66 { operandSize16 = true }
            if first == 0x67 { addressSize32 = true }
            guard let next = rest.popFirst() else { return nil }
            first = next
        }
        if first & 0xF0 == 0x40 {
            wide = first & 0x08 != 0
            guard let next = rest.popFirst() else { return nil }
            first = next
        }
        let map: Map
        let opcode: UInt8
        var hasModRM: Bool
        var immediate: Int
        switch first {
        case 0xC4, 0xC5, 0x62:
            let selected: UInt8
            switch first {
            case 0xC5:
                guard rest.popFirst() != nil else { return nil }
                selected = 1

            case 0xC4:
                guard let p0 = rest.popFirst(), rest.popFirst() != nil else { return nil }
                selected = p0 & 0x1F

            default:
                guard let p0 = rest.popFirst(), rest.popFirst() != nil, rest.popFirst() != nil else { return nil }
                selected = p0 & 0x07
            }
            guard let vectorMap = Map(rawValue: selected), let code = rest.popFirst() else { return nil }
            map = vectorMap
            opcode = code
            hasModRM = !(first != 0x62 && map == .escape0F && opcode == 0x77)
            immediate = Self.hasVectorImmediate(map: map, opcode: opcode) ? 1 : 0

        case 0x0F:
            guard let second = rest.popFirst() else { return nil }
            switch second {
            case 0x38:
                guard let code = rest.popFirst() else { return nil }
                map = .escape0F38
                opcode = code
                hasModRM = true
                immediate = 0

            case 0x3A:
                guard let code = rest.popFirst() else { return nil }
                map = .escape0F3A
                opcode = code
                hasModRM = true
                immediate = 1

            default:
                map = .escape0F
                opcode = second
                hasModRM = Self.hasEscapeModRM(second)
                immediate = Self.escapeImmediate(second)
            }

        default:
            map = .primary
            opcode = first
            hasModRM = Self.hasPrimaryModRM(first)
            immediate = Self.primaryImmediate(first, operandSize16: operandSize16, addressSize32: addressSize32, wide: wide)
        }
        var modRM: UInt8?
        var displacement = 0
        if hasModRM {
            guard let value = rest.popFirst() else { return nil }
            modRM = value
            let mod = value >> 6
            var base = value & 7
            if mod != 3, base == 4 {
                guard let sib = rest.popFirst() else { return nil }
                base = sib & 7
            }
            displacement =
                switch mod {
                case 0: base == 5 ? 4 : 0
                case 1: 1
                case 2: 4
                default: 0
                }
            if map == .primary, opcode == 0xF6 || opcode == 0xF7, value >> 3 & 7 < 2 {
                immediate = opcode == 0xF6 ? 1 : (operandSize16 ? 2 : 4)
            }
        }
        guard rest.count &- displacement >= immediate else { return nil }
        let length = UInt(bitPattern: rest.startIndex &- start &+ displacement &+ immediate)
        self.init(length: Cardinal(length), map: map, opcode: opcode, modRM: modRM)
    }

    static let prefixes: Set<UInt8> = [0xF0, 0xF2, 0xF3, 0x2E, 0x36, 0x3E, 0x26, 0x64, 0x65, 0x66, 0x67]

    static func hasPrimaryModRM(_ opcode: UInt8) -> Bool {
        switch opcode {
        case 0x00...0x3F: opcode & 7 < 4
        case 0x63, 0x69, 0x6B, 0x80...0x8F, 0xC0, 0xC1, 0xC6, 0xC7, 0xD0...0xD3, 0xD8...0xDF, 0xF6, 0xF7, 0xFE, 0xFF: true
        default: false
        }
    }

    static func primaryImmediate(_ opcode: UInt8, operandSize16: Bool, addressSize32: Bool, wide: Bool) -> Int {
        let z = operandSize16 ? 2 : 4
        switch opcode {
        case 0x04, 0x0C, 0x14, 0x1C, 0x24, 0x2C, 0x34, 0x3C, 0x6A, 0x6B, 0x70...0x7F, 0x80, 0x83, 0xA8, 0xB0...0xB7, 0xC0,
            0xC1, 0xC6, 0xCD, 0xE0...0xE7, 0xEB:
            return 1

        case 0x05, 0x0D, 0x15, 0x1D, 0x25, 0x2D, 0x35, 0x3D, 0x68, 0x69, 0x81, 0xA9, 0xC7:
            return z

        case 0xB8...0xBF:
            return wide ? 8 : z

        case 0xE8, 0xE9:
            return 4

        case 0xC2, 0xCA:
            return 2

        case 0xC8:
            return 3

        case 0xA0...0xA3:
            return addressSize32 ? 4 : 8

        default:
            return 0
        }
    }

    static func hasEscapeModRM(_ opcode: UInt8) -> Bool {
        switch opcode {
        case 0x05...0x09, 0x0B, 0x0E, 0x30...0x37, 0x77, 0x80...0x8F, 0xA0...0xA2, 0xA8...0xAA, 0xC8...0xCF: false
        default: true
        }
    }

    static func escapeImmediate(_ opcode: UInt8) -> Int {
        switch opcode {
        case 0x80...0x8F: 4
        case 0x0F, 0x70...0x73, 0xA4, 0xAC, 0xBA, 0xC2, 0xC4, 0xC5, 0xC6: 1
        default: 0
        }
    }

    static func hasVectorImmediate(map: Map, opcode: UInt8) -> Bool {
        switch map {
        case .escape0F3A: true
        case .escape0F: (0x70...0x73).contains(opcode) || [0xC2, 0xC4, 0xC5, 0xC6].contains(opcode)
        default: false
        }
    }
}
