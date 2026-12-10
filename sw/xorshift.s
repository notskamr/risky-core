# xorshift32, srli 26 scales to 0..63 for the 6 LEDs
.equ SEED, 1

.text
.globl _start
_start:
    addi x1, x0, SEED

    slli x2, x1, 13
    xor  x1, x1, x2
    srli x2, x1, 17
    xor  x1, x1, x2
    slli x2, x1, 5
    xor  x1, x1, x2
    srli x3, x1, 26

    slli x2, x1, 13
    xor  x1, x1, x2
    srli x2, x1, 17
    xor  x1, x1, x2
    slli x2, x1, 5
    xor  x1, x1, x2
    srli x3, x1, 26

    slli x2, x1, 13
    xor  x1, x1, x2
    srli x2, x1, 17
    xor  x1, x1, x2
    slli x2, x1, 5
    xor  x1, x1, x2
    srli x3, x1, 26

    slli x2, x1, 13
    xor  x1, x1, x2
    srli x2, x1, 17
    xor  x1, x1, x2
    slli x2, x1, 5
    xor  x1, x1, x2
    srli x3, x1, 26

    slli x2, x1, 13
    xor  x1, x1, x2
    srli x2, x1, 17
    xor  x1, x1, x2
    slli x2, x1, 5
    xor  x1, x1, x2
    srli x3, x1, 26

    slli x2, x1, 13
    xor  x1, x1, x2
    srli x2, x1, 17
    xor  x1, x1, x2
    slli x2, x1, 5
    xor  x1, x1, x2
    srli x3, x1, 26
