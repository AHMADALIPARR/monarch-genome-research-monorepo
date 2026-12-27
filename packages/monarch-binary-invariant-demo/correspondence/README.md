# XOR: seven bytes, two observed boundaries

From this directory on Linux x86-64, with Agda 2.9.0, a C compiler and GNU binutils:

```sh
make check
```

## What is checked

The unchanged, handwritten `xor_roundtrip` is seven bytes:

| Offset | Bytes | Instruction | EAX after instruction |
|---|---|---|---|
| 0 | `89 f8` | `mov eax, edi` | `x` |
| 2 | `31 f0` | `xor eax, esi` | `x XOR k` |
| 4 | `31 f0` | `xor eax, esi` | `x` |
| 6 | `c3` | `ret` | `x` |

Agda's restricted decoder consumes the exact bytes. Its `correspondence`
theorem reduces the decoded state trace to the table for every two 32-bit
words, using the existing length-polymorphic `cancelBits` proof. Writes to
EAX clear upper RAX. The model tracks XOR's CF, OF, SF, ZF and low-byte
parity; AF is undefined. MOV and RET preserve the modeled flags. The
result restores `x` in EAX, not arbitrary initial RAX or processor state.

The native checker finds the symbol in the existing `../xor-check` ELF,
maps its file-backed code read/execute, and verifies the seven mapped
bytes before calling them. It does not run the ELF entry point or simulate
the instructions. The CPU's trap flag and a SIGTRAP handler record
registers and flags at each real instruction boundary. The native check
also verifies RET's target and stack effect. A separate identity ELF with
two same-width NOPs passes the final-output test but fails the intermediate
value check for every nonzero byte key at `x = 0xe0`.

Observed witness: `0xe0 → 0xdc → 0xe0` for `k = 0x3c`. CF starts at 1
and ends at 0. The test exhausts 65,536 ordered byte pairs and adds four
wide cases; it is not exhaustive over all 32-bit values.

The machine semantics in Agda are definitions for this instruction
subset, not a mechanically verified model of the full x86 ISA. The
connection to hardware is the independent native trace over the mapped
ELF bytes. There is no Agda extraction, compiler correctness, or
whole-ELF equivalence claim.
