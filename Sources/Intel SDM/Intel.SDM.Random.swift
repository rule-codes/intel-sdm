public import x86_Shims

extension Intel.SDM {

    public enum Random {}
}

extension Intel.SDM.Random {

    @inline(always)
    public static func next() -> Value? {
        draw(isAvailable: available.next) { unsafe swift_x86_random_next_v1(&$0) }.map(Value.init(rawValue:))
    }

    @inline(always)
    public static func seed() -> Seed? {
        draw(isAvailable: available.seed) { unsafe swift_x86_random_seed_v1(&$0) }.map(Seed.init(rawValue:))
    }
}

extension Intel.SDM.Random {

    @inlinable
    internal static func draw(isAvailable: Bool, _ step: (inout UInt64) -> Bool) -> UInt64? {
        var value: UInt64 = 0
        return isAvailable && step(&value) ? value : nil
    }

    @usableFromInline
    static let available: (next: Bool, seed: Bool) = (
        next: Intel.SDM.Identification.query(leaf: 1)?.ecx.bit(30) == true,
        seed: Intel.SDM.Identification.query(leaf: 7, subleaf: 0)?.ebx.bit(18) == true
    )
}
