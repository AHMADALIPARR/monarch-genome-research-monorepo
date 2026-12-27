# Standalone binary invariant demonstration

A benign algebraic example: (x XOR k) XOR k = x. This is not a derivation from the DIRD corpus. The Agda module states the bit and arbitrary equal-length bit-vector theorems with safe options and no postulates. The module passed Agda 2.9.0 with `--safe --without-K`. The ELF is independently compiled from handwritten x86-64 assembly and a C test harness, NOT extracted from Agda. Exhaustive testing covers all 65,536 ordered pairs of bytes; it does not certify compiler correctness or ELF equivalence at arbitrary widths. The function operates on 32-bit machine words and the harness tests 8-bit inputs. The displayed bytes cover only the function, not the complete ELF. The separate [instruction correspondence check](correspondence/README.md) proves the modeled EAX trace and checks the mapped ELF on hardware. Full ISA and whole-ELF equivalence are outside its scope.

Reproduce on Linux x86-64:

    sha256sum -c SHA256SUMS
    agda --safe --without-K --no-libraries --ignore-interfaces -i . BinaryInvariant.agda
    build=$(mktemp -d)
    cc -O2 -Wall -Wextra -Werror test.c xor.S -o "$build/xor-check"
    "$build/xor-check"
    objdump -d --disassemble=xor_roundtrip "$build/xor-check"
    readelf -h "$build/xor-check"

The packaged ELF was inspected, not executed; the runtime test used a fresh local build. The hash check applies to the distributed artifact; rebuilding may change ELF metadata or bytes due to toolchain differences.
