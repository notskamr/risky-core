# risky-core spec

Our design document. It starts with what the proposal fixed; the team fills in everything else as we decide it.

## Goal
A RISC-V core in SystemVerilog implementing RV32I's **R-type and I-type instructions only** (24 instructions),
verified in simulation, and ideally running on the Tang Nano 9K FPGA.
Reference: the [RISC-V Unprivileged ISA spec](https://github.com/riscv/riscv-isa-manual/releases), RV32I chapter.

## Plan (from the proposal)

| Dates | Milestone |
|---|---|
| 10/17–10/31 | Research, everyone through `docs/onboarding.md`, outline technical requirements (this doc) |
| 11/1–11/15 | Basic components implemented and passing in simulation |
| 11/16–11/23 | Integration, full coverage of R and I |
| 11/24–11/30 | Buffer / extensions, final touches |
| 12/1–12/18 | Final presentation and report |

Rough split: ALU · memory · control unit / decoder. Everyone helps where needed.

## Design
<!-- Fill in as we decide: microarchitecture, modules and their interfaces, memory, verification plan. -->

### ALU

| port | type | width | why |
|---|---|---|---|
| `a` | input | 32 | rs1 |
| `b` | input | 32 | rs2 or the imm (datapath muxes this, not the alu) |
| `alu_op` | input | 4 | `alu_op_t` from `rtl/alu_pkg.sv` |
| `result` | output | 32 | answer |

`alu_op` comes from the shared type in `rtl/alu_pkg.sv` so both the decoder and ALU can import it as a common mapping. The ALU can then just use the type to run the right operation like in ALUSel from 61c.

| `alu_op_t` | instructions |
|---|---|
| `ALU_ADD` | add, addi (and loads later, for `rs1 + imm`) |
| `ALU_SUB` | sub |
| `ALU_SLL` | sll, slli |
| `ALU_SLT` | slt, slti |
| `ALU_SLTU` | sltu, sltiu |
| `ALU_XOR` | xor, xori |
| `ALU_SRL` | srl, srli |
| `ALU_SRA` | sra, srai |
| `ALU_OR` | or, ori |
| `ALU_AND` | and, andi |

Some patterns for R-type: bit 30 picks sub vs add and sra vs srl. For I-type bit 30 is part of the imm, so addi should always be `ALU_ADD`. srai is the exception since it still uses bit 30 to tell it apart from srli. Shifts only use the lower 5 bits of b, so the whole imm can be passed for slli/srli/srai.

### Core

`rtl/core.sv` wires the single-cycle datapath together: `fetch` -> `decode` (with `reg_file`) -> `alu_b` mux -> `alu` -> back to `reg_file`.

| port / param | type | width | why |
|---|---|---|---|
| `MEM_SIZE` | param | int | imem size in words (default 256) |
| `PROG_FILE` | param | string | hex file passed down to `instruction_mem` |
| `clk` | input | 1 | clock |
| `rst_n` | input | 1 | active-low sync reset |
| `pc` | output | 32 | current pc |
| `alu_result` | output | 32 | alu output, also feeds reg_file writeback since there's no dmem yet |

TODO (#2): once `feat/fetch-decode` lands, `decode` needs to import `alu_pkg` (`alu_op_t`) and wire `reg_file` with `RegWEn` gated by `rst_n`, and `fetch` needs to forward `MEM_SIZE` and untyped `parameter PROG_FILE = ""`.

### FPGA Top & UART

`rtl/fpga_top.sv` wraps `core` for the Tang Nano 9K at 27 MHz. S1 (`btn_n[0]`) resets the core and S2 (`btn_n[1]`) steps one instruction at a time, showing `alu_result[5:0]` on `led_n[5:0]` and sending `PC=xxxxxxxx ALU=xxxxxxxx\r\n` over `uart_tx` (pin 17, 115200 8N1 via `rtl/uart_tx.sv`).
