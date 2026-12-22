public import x86_Shims

extension Intel.SDM {

    @frozen public enum Identification {}
}

extension Intel.SDM.Identification {

    @inline(always)
    public static func query(leaf: Leaf) -> Result? {
        var eax: UInt32 = 0
        var ebx: UInt32 = 0
        var ecx: UInt32 = 0
        var edx: UInt32 = 0

        let success = unsafe swift_x86_identification_query_v1(
            leaf.eax,
            &eax,
            &ebx,
            &ecx,
            &edx
        )

        guard success else { return nil }
        return Result(
            eax: .init(rawValue: eax),
            ebx: .init(rawValue: ebx),
            ecx: .init(rawValue: ecx),
            edx: .init(rawValue: edx)
        )
    }

    @inline(always)
    public static func query(leaf: Leaf, subleaf: Subleaf) -> Result? {
        var eax: UInt32 = 0
        var ebx: UInt32 = 0
        var ecx: UInt32 = 0
        var edx: UInt32 = 0

        let success = unsafe swift_x86_identification_query_subleaf_v1(
            leaf.eax,
            subleaf.ecx,
            &eax,
            &ebx,
            &ecx,
            &edx
        )

        guard success else { return nil }
        return Result(
            eax: .init(rawValue: eax),
            ebx: .init(rawValue: ebx),
            ecx: .init(rawValue: ecx),
            edx: .init(rawValue: edx)
        )
    }
}
