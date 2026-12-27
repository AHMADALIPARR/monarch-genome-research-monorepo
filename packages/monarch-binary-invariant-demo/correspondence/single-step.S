.text
.globl trace_call
.type trace_call,@function
trace_call:
    mov $-1, %rax
    # Set CF, OF and TF. The first trap is after CALL, before ELF MOV.
    pushq $0x0b03
    popfq
    call *%rdx
.globl trace_return
trace_return:
    ret
.size trace_call, .-trace_call
.section .note.GNU-stack,"",@progbits
