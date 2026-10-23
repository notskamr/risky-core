# Onboarding

Get the environment running, then use each tool once on the `blinky` example. By the end you'll have run a
testbench, viewed a waveform, built a bitstream, programmed the board and merged a PR.

## The tools

```
               simulation
 rtl/*.sv ──┬──► iverilog ──► vvp ──► PASS/FAIL + build/*.vcd ──► surfer
 tb/*.sv  ──┘
               FPGA
 rtl/*.sv ──► yosys ──► nextpnr ──► gowin_pack ──► build/*.fs ──► openFPGALoader ──► board
             (synthesis) (place & route)  (bitstream)
```

| Tool | What it does | Make target |
|---|---|---|
| iverilog + vvp | Compile and run a simulation | `make sim`, `make test` |
| verilator `--lint-only` | Strict checks: widths, unused signals, latches | `make lint` |
| Verible | Formatter (and editor language server) | `make fmt` |
| surfer | Waveform viewer for `.vcd` files | `make wave` |
| riscv64-elf-gcc | Assembles `sw/*.s` into machine code for the core's memory | `make hex` |
| yosys, nextpnr, gowin_pack | Synthesize, place & route (with timing at 27 MHz), and encode the bitstream | `make bit` |
| openFPGALoader | Program the board over USB | `make prog`, `make flash` |

`make` with no target lists everything. Tool versions are pinned in `setup/install-tools.sh`, and CI uses the
same script, so everyone gets the same results.

## 1. Accounts and git
- Accept the GitHub invite to `notskamr/risky-core`.
- Install git (macOS: `xcode-select --install`; Windows: [Git for Windows](https://git-scm.com/download/win); Linux: your package manager), then:
  ```bash
  git config --global user.name "Your Name"
  git config --global user.email "you@purdue.edu"
  ```
- Install [VS Code](https://code.visualstudio.com/) and sign in to GitHub inside it.

## 2. Environment (pick one)

**A. Dev container (recommended, any OS).** Install [Docker Desktop](https://www.docker.com/products/docker-desktop/)
and the VS Code **Dev Containers** extension. Clone the repo (Command Palette → **Git: Clone**), open it, and click
**Reopen in Container**. The first build downloads ~1.5 GB of tools; later opens take seconds. The terminal inside
VS Code is now Linux with every tool installed. The repo folder is shared with your computer, so build outputs
like `build/blinky.fs` are visible outside the container too.

**B. GitHub Codespaces (no install).** On the repo page: **Code → Codespaces → Create codespace**. It's the same
container, in the browser. Stop it when you're done (github.com/codespaces), since free hours are limited.
It can't reach USB, so to program the board, download the `.fs` file and use your own computer.

**C. Native (Linux, macOS, WSL2).**
```bash
git clone git@github.com:notskamr/risky-core.git && cd risky-core
make setup        # installs tools into ~/tools, adds them to PATH, enables the commit-message hook
```
Open a new terminal afterwards.

Check: `make check-tools` shows `ok` for every tool, and `git config core.hooksPath` prints `.githooks`.

## 3. Use each tool once
```bash
make sim TOP=blinky      # runs tb/blinky_tb.sv: should print PASS
make test                # every testbench (what CI runs)
make wave TOP=blinky     # waveform (in the container: open build/blinky_tb.vcd in VS Code instead)
make lint                # verilator -Wall
make fmt                 # format, before every commit
make hex                 # sw/example.s -> build/sw/example.hex + example.dump (disassembly)
make bit TOP=blinky      # bitstream; read the LUT/DFF counts and "Max frequency ... PASS at 27.00 MHz"
make ci                  # all of CI's checks, locally
```
Read `rtl/blinky.sv` and `tb/blinky_tb.sv`: they show the file and testbench conventions from `CONTRIBUTING.md`.

## 4. The board
Containers can't reach USB on macOS/Windows, so you program the board from your own computer, using the
`build/blinky.fs` that `make bit` produced. Install openFPGALoader there:

| OS | Install | Extra step |
|---|---|---|
| macOS | `brew install openfpgaloader` | none |
| Windows | [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build/releases) Windows build, then use its `start.bat` shell | Once, with [Zadig](https://zadig.akeo.ie/): List All Devices → **JTAG Debugger (Interface 0)** → install **WinUSB** |
| Linux / WSL2 (native) | already installed by `make setup` | `sudo cp setup/99-tangnano.rules /etc/udev/rules.d/ && sudo udevadm control --reload-rules && sudo udevadm trigger`. On WSL2, also attach the USB device with [usbipd-win](https://learn.microsoft.com/windows/wsl/connect-usb) |

```bash
openFPGALoader --detect                          # should find the GW1NR-9C
openFPGALoader -b tangnano9k build/blinky.fs     # SRAM: until power-off (native: make prog)
openFPGALoader -b tangnano9k -f build/blinky.fs  # flash: survives power-off (native: make flash)
```
The LEDs count in binary. S1 resets the count; holding S2 pauses it.

## 5. First pull request
Add yourself to the Team table in `README.md`, following the loop in `CONTRIBUTING.md`: branch, commit
(`docs: add <name> to team`), push, open the PR, CI passes, a teammate approves, then squash and merge.

## Troubleshooting

| Symptom | Fix |
|---|---|
| Tools not found | Make sure the terminal is inside the container (VS Code shows "Dev Container" or "Codespaces" in the bottom-left corner); natively, open a new terminal after `make setup` |
| `Bad commit message` | Format is in `CONTRIBUTING.md` |
| CI fails on fmt-check | `make fmt`, commit, push |
| `$'\r': command not found` | Windows line endings on an old clone: `git rm --cached -r . && git reset --hard` |
| `openFPGALoader --detect` finds nothing | Try another USB cable (some only charge); Zadig on Windows; udev rule on Linux; `usbipd attach` on WSL2 |
| Container won't build | Is Docker Desktop running? Then Command Palette → **Dev Containers: Rebuild Container** |
