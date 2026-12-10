# risky-core: every tool goes through this file. `make` alone prints the menu.
# Conventions: one module per file, rtl/<name>.sv holds module <name>, its testbench is tb/<name>_tb.sv.

# TOP = module to sim / lint / build for the board; DEVICE = the Tang Nano 9K's FPGA part
TOP       ?= blinky
DEVICE    := GW1NR-LV9QN88PC6/I5
FAMILY    := GW1N-9C
CST       := constraints/tangnano9k.cst
# Packages (rtl/*_pkg.sv) must compile before the modules that import them
PKGS      := $(wildcard rtl/*_pkg.sv)
SRCS      := $(PKGS) $(filter-out $(PKGS),$(wildcard rtl/*.sv))
TBS       := $(wildcard tb/*_tb.sv)
MODULES   := $(basename $(notdir $(filter-out $(PKGS),$(SRCS))))

# Test programs: sw/<name>.s -> build/sw/<name>.hex (one 32-bit word per entry, for $readmemh)
# Programs are linked to start at address 0.
PROGS     := $(patsubst sw/%.s,build/sw/%.hex,$(wildcard sw/*.s))
RVFLAGS   := -march=rv32i -mabi=ilp32 -nostdlib -Wl,-Ttext=0,--no-warn-rwx-segments

help:
	@echo "risky-core targets (TOP=<module>, default blinky):"
	@echo "  make setup              first time: install tools + enable the commit-message hook"
	@echo "  make check-tools        is everything installed?"
	@echo "  make sim   TOP=alu      compile + run tb/alu_tb.sv, prints PASS/FAIL"
	@echo "  make test               run every testbench (what CI runs)"
	@echo "  make wave  TOP=alu      sim, then open the waveform in surfer"
	@echo "  make lint  [TOP=alu]    verilator -Wall on one module, or on all of rtl/"
	@echo "  make fmt                format all .sv files in place (do this before committing)"
	@echo "  make hex                assemble sw/*.s into build/sw/*.hex (+ .dump disassembly)"
	@echo "  make bit   TOP=blinky   synthesize + place + route -> build/blinky.fs (optional PROG=<sw>)"
	@echo "  make prog  TOP=blinky   load onto the board (until power-off) (optional PROG=<sw>)"
	@echo "  make flash TOP=blinky   write to the board's flash (survives power-off) (optional PROG=<sw>)"
	@echo "  make ci                 everything CI checks, locally"
	@echo "  make slides             build presentation/slides.pdf (needs tectonic)"

setup:
	./setup/install-tools.sh
	git config core.hooksPath .githooks
	@echo "commit-msg hook enabled (Conventional Commits, see CONTRIBUTING.md)"

check-tools:
	@./setup/install-tools.sh --check

# ---- simulation -------------------------------------------------------------
sim: $(PROGS)
	@mkdir -p build
	iverilog -g2012 -Wall -s $(TOP)_tb -o build/$(TOP).vvp $(SRCS) tb/$(TOP)_tb.sv
	vvp -n build/$(TOP).vvp

# A testbench passes when it prints a line starting with PASS and no line containing FAIL
test: $(PROGS)
	@mkdir -p build; fail=0; \
	for tb in $(TBS); do t=$$(basename $$tb _tb.sv); \
	  if $(MAKE) -s sim TOP=$$t > build/$$t.log 2>&1 && grep -q '^PASS' build/$$t.log && ! grep -q FAIL build/$$t.log; \
	  then echo "  PASS  $$t"; else echo "  FAIL  $$t   (log: build/$$t.log)"; fail=1; fi; \
	done; exit $$fail

wave: sim
	surfer build/$(TOP)_tb.vcd &

# Viewing waves while SSH'd into lab-pc: needs `LocalForward 8911 localhost:8911` in your ssh config,
# then on your laptop: surfer http://127.0.0.1:8911/lab-waves
serve: sim
	surver build/$(TOP)_tb.vcd --port 8911 --bind-address 127.0.0.1 --token lab-waves

# ---- code quality -----------------------------------------------------------
VERIBLE_FMT_FLAGS := \
	--port_declarations_alignment=align \
	--formal_parameters_alignment=align \
	--named_port_alignment=align \
	--module_net_variable_alignment=align \
	--assignment_statement_alignment=align

lint:
	@if [ "$(origin TOP)" = "command line" ]; then mods="$(TOP)"; else mods="$(MODULES)"; fi; \
	for m in $$mods; do echo "lint $$m"; verilator --lint-only -Wall --top-module $$m $(SRCS) || exit 1; done

fmt:
	verible-verilog-format --inplace $(VERIBLE_FMT_FLAGS) $(SRCS) $(TBS)

fmt-check:
	@for f in $(SRCS) $(TBS); do verible-verilog-format --verify $(VERIBLE_FMT_FLAGS) $$f >/dev/null || { echo "needs formatting: $$f (run make fmt)"; exit 1; }; done

# ---- test programs ----------------------------------------------------------
hex: $(PROGS)

build/sw/%.hex: sw/%.s
	@mkdir -p build/sw
	riscv64-elf-gcc $(RVFLAGS) -o build/sw/$*.elf $<
	riscv64-elf-objdump -d -M no-aliases build/sw/$*.elf > build/sw/$*.dump
	riscv64-elf-objcopy -O verilog --verilog-data-width=4 build/sw/$*.elf $@

# ---- FPGA: yosys + slang SV frontend (synth) -> nextpnr (place & route) -> gowin_pack (bitstream) -> openFPGALoader
BIT_NAME := $(if $(PROG),$(TOP)_$(PROG),$(TOP))
SLANG_G  := $(if $(PROG),-G PROG_FILE="build/sw/$(PROG).hex")

build/$(BIT_NAME).json: $(SRCS) $(PROGS)
	@mkdir -p build
	yosys -m slang -q -l build/$(BIT_NAME)_yosys.log -p 'read_slang $(SRCS) --top $(TOP) $(SLANG_G); synth_gowin -top $(TOP) -json $@'
	@grep -A30 "Printing statistics" build/$(BIT_NAME)_yosys.log | tail -25 || true

build/$(BIT_NAME)_pnr.json: build/$(BIT_NAME).json $(CST)
	nextpnr-himbaechel -q --json $< --write $@ --device $(DEVICE) --freq 27 \
		--vopt family=$(FAMILY) --vopt cst=$(CST) -l build/$(BIT_NAME)_pnr.log
	@grep -E "Max frequency|_LUT|_DFF|ALU" build/$(BIT_NAME)_pnr.log | tail -8 || true

build/$(BIT_NAME).fs: build/$(BIT_NAME)_pnr.json
	gowin_pack -d $(FAMILY) -o $@ $<

bit: build/$(BIT_NAME).fs

prog: build/$(BIT_NAME).fs
	openFPGALoader -b tangnano9k $<

flash: build/$(BIT_NAME).fs
	openFPGALoader -b tangnano9k -f $<

# ---- everything CI checks ---------------------------------------------------
# The module that goes on the board; becomes fpga_top once the core exists (also change it in ci.yml)
BOARD_TOP ?= fpga_top
ci: fmt-check lint test
	$(MAKE) bit TOP=$(BOARD_TOP)

# ---- presentation -----------------------------------------------------------
presentation/slides.pdf: presentation/slides.tex $(wildcard presentation/diagrams/*.tex) $(wildcard presentation/assets/*)
	cd presentation && tectonic slides.tex

slides: presentation/slides.pdf

clean:
	rm -rf build

.PHONY: help setup check-tools sim test wave serve lint fmt fmt-check hex bit prog flash ci slides clean
