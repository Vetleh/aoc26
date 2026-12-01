.section .rodata
message:
    .ascii "Day 03, part 1 (starter)\n"
.equ message_len, . - message

.section .text
.globl _start
.type _start, @function
_start:
    # TODO: Replace this placeholder with your puzzle solution.
    li a0, 1               # stdout
    la a1, message
    li a2, message_len
    li a7, 64              # Linux write
    ecall

    li a0, 0
    li a7, 93              # Linux exit
    ecall
.size _start, . - _start
