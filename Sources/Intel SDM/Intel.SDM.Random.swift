public import x86_Shims

extension Intel.SDM {

    @frozen public enum Random {}
}

extension Intel.SDM.Random {

    @inline(always)
    public static func next() -> Value? {
        guard available.next else { return nil }
        var value: UInt64 = 0
        let success = unsafe swift_x86_random_next_v1(&value)
        guard success else { return nil }
        return .init(rawValue: value)
    }

    @inline(always)
    public static func seed() -> Seed? {
        guard available.seed else { return nil }
        var value: UInt64 = 0
        let success = unsafe swift_x86_random_seed_v1(&value)
        guard success else { return nil }
        return .init(rawValue: value)
    }
}

extension Intel.SDM.Random {

    @usableFromInline
    static let available: (next: Bool, seed: Bool) = (
        next: Intel.SDM.Identification.query(leaf: 1)?.ecx.bit(30) == true,
        seed: Intel.SDM.Identification.query(leaf: 7, subleaf: 0)?.ebx.bit(18) == true
    )
}
