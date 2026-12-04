# This is a test file for instruction_mem_tb to use
# Writes exact words to memory to test

.text
.globl _start
_start:
    .word 0x01234567
    .word 0x89abcdef
    .word 0xffffffff
    .word 0x00000000
    .word 0xAAAAAAAA
    .word 0x00200513