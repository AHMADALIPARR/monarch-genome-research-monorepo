.text
.globl xor_roundtrip
.type xor_roundtrip,@function
xor_roundtrip:
    mov %edi, %eax
    .byte 0x66, 0x90
    .byte 0x66, 0x90
    ret
.size xor_roundtrip, .-xor_roundtrip
.section .note.GNU-stack,"",@progbits
