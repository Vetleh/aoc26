.section .bss
.balign 4
array: .skip 1000 * 4      # one word per value
input_byte: .skip 1

.section .text
# Read one number per line and count it directly in array
read_counts:
    la t0, array
    li t1, 0               # current number
    li t2, 10              # decimal base and ASCII newline
    la a1, input_byte
    li a2, 1
    li a7, 63              # read(0, &input_byte, 1)

.Lread_byte:
    li a0, 0
    ecall
    beqz a0, .Lcount_number
    lbu t3, 0(a1)
    beq t3, t2, .Lcount_number
    addi t3, t3, -48       # ASCII to digit
    mul t1, t1, t2
    add t1, t1, t3
    j .Lread_byte

.Lcount_number:
    beqz t1, .Lread_done   # no pending number
    slli t3, t1, 2
    add t3, t0, t3         # &array[number]
    lw t4, 0(t3)
    addi t4, t4, 1
    sw t4, 0(t3)
    li t1, 0
    bnez a0, .Lread_byte
.Lread_done:
    ret

# Exit with status 0 if a0 equals a1, otherwise 1
assert_answer:
    xor a0, a0, a1
    snez a0, a0
    li a7, 93              # exit
    ecall
