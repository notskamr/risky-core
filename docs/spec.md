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
