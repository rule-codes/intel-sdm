# intel-sdm

Use this package when you need instructions that only x86 processors have: CPUID queries, hardware random numbers from RDRAND and RDSEED, and a timestamp read that also tells you which processor it ran on.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/intel-sdm", branch: "main")`
- `.product(name: "Intel SDM", package: "intel-sdm")`

## Products

- `Intel SDM` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Intel_SDM

- `Intel.SDM` (enum)
- `Intel.SDM.Crypto` (enum)
- `Intel.SDM.Identification` (enum)
- `Intel.SDM.Identification.Leaf` (struct)
- `Intel.SDM.Identification.Register` (struct)
- `Intel.SDM.Identification.Result` (struct)
- `Intel.SDM.Identification.Subleaf` (struct)
- `Intel.SDM.Instruction` (struct)
- `Intel.SDM.Instruction.Map` (enum)
- `Intel.SDM.Processor` (enum)
- `Intel.SDM.Processor.ID` (struct)
- `Intel.SDM.Random` (enum)
- `Intel.SDM.Random.Seed` (struct)
- `Intel.SDM.Random.Value` (struct)
- `Intel.SDM.Timestamp` (enum)
- `Intel.SDM.Timestamp.Read` (struct)
- `Intel.SDM.Vector` (enum)
