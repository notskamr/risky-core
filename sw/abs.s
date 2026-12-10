# branchless abs and min
.text
.globl _start
_start:
    addi x1,  x0,  -27
    srai x2,  x1,  31
    xor  x3,  x1,  x2
    sub  x4,  x3,  x2

    addi x5,  x0,  19
    srai x6,  x5,  31
    xor  x7,  x5,  x6
    sub  x8,  x7,  x6

    addi x9,  x0,  42
    addi x10, x0,  15
    slt  x11, x9,  x10
    sub  x12, x0,  x11
    sub  x13, x9,  x10
    and  x14, x13, x12
    add  x15, x10, x14

    addi x16, x0,  -12
    slt  x17, x16, x10
    sub  x18, x0,  x17
    sub  x19, x16, x10
    and  x20, x19, x18
    add  x21, x10, x20
