.text
.globl _start
_start:
    # instr 0 updates x1 in place to catch writes during reset
    addi  x1,  x1,  5
    addi  x2,  x0,  -3
    addi  x3,  x0,  -1024     # bit 30 set, should stay add
    add   x4,  x1,  x2
    sub   x5,  x1,  x2
    sub   x6,  x2,  x1
    and   x7,  x1,  x2
    or    x8,  x1,  x2
    xor   x9,  x1,  x2
    xori  x10, x1,  -1
    andi  x11, x2,  0x7ff
    ori   x12, x0,  0x123
    addi  x13, x0,  1
    slli  x14, x13, 31
    addi  x15, x14, -1
    add   x16, x15, x13
    srli  x17, x14, 1
    srai  x18, x14, 4
    srai  x19, x14, 31
    srli  x20, x14, 31
    addi  x21, x0,  36
    sll   x22, x13, x21
    srl   x23, x14, x21
    sra   x24, x14, x21
    sra   x25, x15, x21
    slt   x26, x14, x15
    sltu  x27, x14, x15
    slti  x28, x2,  0
    sltiu x29, x2,  0
    sltiu x30, x1,  -1
    slt   x31, x1,  x1
    add   x31, x31, x1
    addi  x0,  x0,  42
    add   x0,  x1,  x2
    slli  x1,  x1,  0
    srli  x2,  x2,  0
    srai  x3,  x3,  0
