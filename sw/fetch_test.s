# This is a test file for fetch_tb to use
# Writes exact words to memory to test

.text
.globl _start
_start:
    addi x5, x0, 12
    addi x6, x0, 5
    add x7, x5, x6
    sub x8, x5, x6
    slli x9, x8, 2
    srli x10, x9, 1
    xor x11, x7, x10
    andi x12, x11, 15
    ori x13, x12, 16
    slt x14, x8, x7
    slti x15, x7, 10
    sll x16, x14, x6
    addi x17, x0, -8
    srai x18, x17, 1
    or x19, x16, x13
    addi x0, x0, 0
