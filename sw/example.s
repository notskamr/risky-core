# Example program for the `make hex` flow.
# make hex -> build/sw/example.hex (one word per line, for $readmemh) and build/sw/example.dump (disassembly)

.text
.globl _start
_start:
    addi x1, x0, 5
    addi x2, x0, -3
    add  x3, x1, x2
