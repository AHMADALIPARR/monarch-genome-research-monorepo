.text
.globl xor_roundtrip
.type xor_roundtrip,@function
xor_roundtrip:
    mov %edi, %eax
    xor %esi, %eax
    xor %esi, %eax
    ret
.size xor_roundtrip, .-xor_roundtrip
.section .note.GNU-stack,"",@progbits
