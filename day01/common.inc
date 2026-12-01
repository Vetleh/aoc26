# Storage and routines used by both Day 1 programs.
.section .bss
input_byte: .skip 1
.balign 4
numbers: .skip 16384 * 4       # each integer takes 4 bytes

.data
.align 2
array: .space 4000             # 1000 four-byte frequency counters

.section .text
# Read one byte at a time. A newline ends the current number.
# Returns the end of the filled array in a0.
read_numbers:
    la t0, numbers             # next array slot
    li t1, 0                   # number being built
    li t2, 10                  # newline
    la a1, input_byte
    li a2, 1
    li a7, 63                  # read(0, &input_byte, 1)

.Lread_byte:
    li a0, 0                   # stdin; read replaces a0 with its result
    ecall
    beqz a0, .Lsave_number     # EOF: save the last number if there is one

    lbu t3, 0(a1)
    beq t3, t2, .Lsave_number
    addi t3, t3, -48           # ASCII character -> digit
    slli t4, t1, 3             # value * 8
    slli t1, t1, 1             # value * 2
    add t1, t1, t4             # value * 10
    add t1, t1, t3             # add the new digit
    j .Lread_byte

.Lsave_number:
    beqz t1, .Lread_done
    sw t1, 0(t0)
    addi t0, t0, 4
    li t1, 0
    bnez a0, .Lread_byte

.Lread_done:
    mv a0, t0
    ret

# Count numbers up to the end pointer in a0, using each value as the counter index.
count_numbers:
    la t0, numbers

.Lcount_loop:
    beq t0, a0, .Lcount_done

    lw t1, 0(t0)
    la t2, array
    slli t3, t1, 2             # counter index -> byte offset (4 bytes per counter)
    add t2, t2, t3

    lw t4, 0(t2)
    addi t4, t4, 1
    sw t4, 0(t2)

    addi t0, t0, 4
    j .Lcount_loop

.Lcount_done:
    ret

# Print the product in a0 as decimal text.
print_number:
    addi sp, sp, -16
    addi t0, sp, 15   # build the decimal text backward
    li t1, 10
    sb t1, 0(t0)      # newline at the end
    li a2, 1          # output length so far
.Ldigits:
    remu t2, a0, t1   # get the last digit
    divu a0, a0, t1   # remove it from the number
    addi t2, t2, 48   # digit -> ASCII
    addi t0, t0, -1
    sb t2, 0(t0)
    addi a2, a2, 1
    bnez a0, .Ldigits

    mv a1, t0         # start of the decimal text
    li a0, 1          # stdout
    li a7, 64         # write
    ecall
    addi sp, sp, 16
    ret

exit_success:
    li a0, 0
    li a7, 93                  # exit(a0)
    ecall
