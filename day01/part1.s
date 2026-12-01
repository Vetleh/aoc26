.option norelax                 # no C runtime to set up the global pointer

.section .text
.globl _start
_start:
    call read_numbers
    call count_numbers
    call multiply_top_three
    call print_number
    call exit_success

# Return the product of the three most frequent numbers in a0.
multiply_top_three:
    addi sp, sp, -16
    sd ra, 8(sp)      
    
    call take_max
    sd a0, 0(sp)    
    
    call take_max
    ld t0, 0(sp)
    mul a0, a0, t0
    sd a0, 0(sp)  

    call take_max
    ld t0, 0(sp)
    mul a0, a0, t0

    ld ra, 8(sp)
    addi sp, sp, 16
    ret

# Get current smallest value in array
# t0: The array pointer
# t1: index
# t2: array size
# t3: current best
# t4: temp adress store for the array number
# t5: current value worked on from array
take_max:
    la t0, array
    li t1, 0
    li t2, 1000
    li t3, 0 

.Lmax_loop:
    lw t5, 0(t0)
    ble t5, t3, .Lmax_next
    mv t3, t5
    mv t4, t0
    mv a0, t1

.Lmax_next:
    addi t0, t0, 4
    addi t1, t1, 1
    blt t1, t2, .Lmax_loop
    sw zero, 0(t4)
    ret

.include "day01/common.inc"
