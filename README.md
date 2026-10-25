# risky-core

A minimal RISC-V core in SystemVerilog: RV32I limited to the 24 R-type and I-type instructions
(arithmetic, logic, shifts, compares, loads). Verified with self-checking testbenches in simulation, then run
on a Tang Nano 9K FPGA. Purdue SoCET STARS, Chip Design Skills, Group 12, Fall 2026.

## Docs

- [`docs/onboarding.md`](docs/onboarding.md): environment setup and a tour of the tools
- [`docs/spec.md`](docs/spec.md): goal, timeline, and our design
- [`CONTRIBUTING.md`](CONTRIBUTING.md): git workflow, commit messages, RTL and testbench rules
- [`docs/resources.md`](docs/resources.md): RISC-V, CPU design, SystemVerilog, the board, git

## Quick reference

```bash
make                     # list every target
make sim TOP=alu         # run tb/alu_tb.sv
make test                # run every testbench
make lint                # verilator -Wall on all of rtl/
make fmt                 # format before committing
make ci                  # everything CI checks
make bit TOP=blinky      # build the FPGA bitstream
```

## Layout

| Path | What |
|---|---|
| `rtl/` | The hardware. One module per file: `rtl/<name>.sv` holds `module <name>` |
| `tb/` | Testbenches: `tb/<name>_tb.sv`, self-checking, print `PASS`/`FAIL` |
| `sw/` | RISC-V test programs (`.s`), assembled by `make hex` into `build/sw/` |
| `constraints/` | Which FPGA pin each top-level port connects to |
| `docs/` | Spec, onboarding, learning resources |
| `setup/` | Pinned toolchain installer (laptops, the dev container and CI all use it) |
| `.devcontainer/` | The dev environment as a container (VS Code / Codespaces) |
| `.github/` | CI workflow and PR template |
| `build/` | Generated output (git-ignored). Safe to delete: `make clean` |

`rtl/blinky.sv` is an onboarding example for the FPGA flow. Delete it once the core runs on the board.

## Team

| Name | GitHub | Owns |
|---|---|---|
| Varun | [@notskamr](https://github.com/notskamr) | ALU |
| Ethan | [@ethankratochvil](https://github.com/ethankratochvil) | Fetch + Decode |
| Vikram | [@vik272006](https://github.com/vik272006) | Register Block |
