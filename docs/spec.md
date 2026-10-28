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
| `alu_op` | input | 4 | `{inst[30], funct3}` |
| `result` | output | 32 | answer |

We're not doing a shared pkg so `alu_op` is just the instruction bits. The alu decodes them itself:

| `alu_op` | op | | `alu_op` | op |
|---|---|---|---|---|
| `0000` | add | | `0101` | srl |
| `1000` | sub | | `1101` | sra |
| `0001` | sll | | `0110` | or |
| `0010` | slt | | `0111` | and |
| `0011` | sltu | | `0100` | xor |

We can pass the whole instruction essentially and then the ALU will figure out which instruction it is from type and opcode:
- R-type: `{inst[30], funct3}` straight through
- I-type (addi, xori, etc.): `{1'b0, funct3}` since bit 30 is part of the imm there. **except srai**, send `inst[30]` for that one
- loads (later, if we have time): send `0000` (add) for `rs1 + imm`, funct3 there is the load width not an alu op

We could reconsider the shared pkg, that way the decoder can just decode directly into an `ALU_OP` constant.
