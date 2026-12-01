.section .rodata
message:
    .ascii "Hallo, world!\n"
.equ message_len, . - message

.section .text
.globl _start
.type _start, @function
_start:
    # Linux write(1, message, message_len): a7 = syscall, a0-a2 = arguments.
    li a0, 1                # stdout
    la a1, message
    li a2, message_len
    li a7, 64               # write
    ecall

    # Linux exit(0).
    li a0, 0
    li a7, 93               # exit
    ecall
.size _start, . - _start
