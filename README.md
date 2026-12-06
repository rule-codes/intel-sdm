# intel-sdm

Use this package when you need instructions that only x86 processors have: CPUID queries, hardware random numbers from RDRAND and RDSEED, and a timestamp read that also tells you which processor it ran on. Start from `Intel.SDM.Identification`, `Intel.SDM.Random` or `Intel.SDM.Timestamp`. For portable primitives such as barriers, spin hints and plain timestamp reads, use `CPU` from swift-cpu, which this package re-exports. On ARM, use swift-arm-standard.

## Laws

- The package builds on every architecture. Off x86, `Intel.SDM.Identification.query(leaf:)`, `Intel.SDM.Identification.query(leaf:subleaf:)`, `Intel.SDM.Random.next()` and `Intel.SDM.Random.seed()` return nil, and `Intel.SDM.Timestamp.Read.serialized()` returns a zero timestamp and processor ID 0 rather than nil.
- A CPUID query for a leaf above the highest one the processor supports returns nil.
- On an x86 processor without RDRAND or RDSEED, `Intel.SDM.Random.next()` or `Intel.SDM.Random.seed()` returns nil, and without RDTSCP `Intel.SDM.Timestamp.Read.serialized()` returns a zero timestamp and processor ID 0, as off x86.
- `Intel.SDM.Random.next()` and `Intel.SDM.Random.seed()` make one attempt. Nil means the hardware had no value ready, and a later call can succeed.
- Two `Intel.SDM.Timestamp.Read.serialized()` calls in a row never go backwards.
