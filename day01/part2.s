.option norelax                 # no C runtime to set up the global pointer

.section .text
.globl _start
_start:
    call read_numbers
    call count_numbers
    call multiply_bottom_three
    call print_number
    call exit_success

# Return the product of the three least frequent numbers in a0.
multiply_bottom_three:
    addi sp, sp, -16
    sd ra, 8(sp)     
    
    call take_min
    sd a0, 0(sp)     
   
    call take_min
    ld t0, 0(sp)
    
    mul a0, a0, t0
    sd a0, 0(sp)      
    
    call take_min
    ld t0, 0(sp)
    mul a0, a0, t0
    
    ld ra, 8(sp)
    addi sp, sp, 16
    ret

# Get current smallest value in array
# t0: The array pointer
# t1: index
# t2: array size
# t3: current worst
# t4: temp adress store for the array number
# t5: current value worked on from array
take_min:
    la t0, array
    li t1, 0           
    li t2, 1000        
    li t3, 999

.Lmin_loop:
    lw t5, 0(t0)
    beqz t5, .Lmin_next
    bge t5, t3, .Lmin_next
    mv t3, t5           
    mv t4, t0           
    mv a0, t1           

.Lmin_next:
    addi t0, t0, 4
    addi t1, t1, 1
    blt t1, t2, .Lmin_loop
    sw zero, 0(t4)     
    ret

.include "day01/common.inc"

