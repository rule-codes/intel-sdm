extension Intel.SDM.Identification {

    @frozen public struct Result: Equatable {

        public let eax: Register

        public let ebx: Register

        public let ecx: Register

        public let edx: Register

        public init(eax: Register, ebx: Register, ecx: Register, edx: Register) {
            self.eax = eax
            self.ebx = ebx
            self.ecx = ecx
            self.edx = edx
        }
    }
}

extension Intel.SDM.Identification.Result: Swift.Hashable {}
