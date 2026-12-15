extension Intel.SDM.Instruction {
    public enum Map: UInt8, Sendable, Hashable {
        case primary = 0
        case escape0F = 1
        case escape0F38 = 2
        case escape0F3A = 3
        case evex5 = 5
        case evex6 = 6
    }
}
