#!/usr/bin/env bash
# Install the risky-core toolchain into ~/tools on Linux, WSL2 or macOS. No sudo, idempotent.
# Versions are pinned so every laptop and CI run the exact same tools.
#   ./setup/install-tools.sh          install anything missing, add a PATH block to your shell rc
#   ./setup/install-tools.sh --check  only report what's installed
# CI runs this same script (.github/workflows/ci.yml), so "works on my machine" = "works in CI".
set -euo pipefail

OSS_CAD=2026-09-28                    # yosys, nextpnr, iverilog, verilator, openFPGALoader
VERIBLE=v0.0-4283-ga1b0580b           # formatter + linter + language server
XPACK_GCC=15.2.0-1                    # RISC-V assembler for sw/*.S
SURFER=v0.7.0                         # waveform viewer (OSS CAD Suite's needs glibc 2.43)
TOOLS="$HOME/tools"

os=$(uname -s); arch=$(uname -m)
case "$os-$arch" in
  Linux-x86_64)  cad=linux-x64;    gcc_plat=linux-x64;    verible_plat=linux-static-x86_64 ;;
  Linux-aarch64) cad=linux-arm64;  gcc_plat=linux-arm64;  verible_plat=linux-static-arm64 ;;
  Darwin-arm64)  cad=darwin-arm64; gcc_plat=darwin-arm64; verible_plat=macOS ;;
  Darwin-x86_64) cad=darwin-x64;   gcc_plat=darwin-x64;   verible_plat=macOS ;;
  *) echo "unsupported platform: $os-$arch (on Windows, run this inside WSL2)" >&2; exit 1 ;;
esac

say() { printf '\033[0;34m%s\033[0m\n' "$*"; }
have() { [ -e "$1" ] && echo "  ok      $2" || { echo "  MISSING $2"; return 1; }; }

check() {
  local rc=0
  have "$TOOLS/oss-cad-suite/bin/yosys" "oss-cad-suite $OSS_CAD" || rc=1
  have "$TOOLS/verible/bin/verible-verilog-format" "verible $VERIBLE" || rc=1
  have "$TOOLS/bin/riscv64-elf-gcc" "riscv gcc $XPACK_GCC (as riscv64-elf-*)" || rc=1
  if [ "$os" = Linux ] && [ -z "${CI:-}" ]; then have "$TOOLS/bin/surfer" "surfer $SURFER" || rc=1; fi
  return $rc
}

if [ "${1:-}" = "--check" ]; then check; exit $?; fi

mkdir -p "$TOOLS/bin"
cd "$TOOLS"

if [ ! -e oss-cad-suite/bin/yosys ]; then
  say "OSS CAD Suite $OSS_CAD ($cad), ~1 GB"
  curl -fL "https://github.com/YosysHQ/oss-cad-suite-build/releases/download/$OSS_CAD/oss-cad-suite-$cad-${OSS_CAD//-/}.tgz" | tar -xz
fi

if [ ! -e verible/bin/verible-verilog-format ]; then
  say "Verible $VERIBLE"
  curl -fsSL "https://github.com/chipsalliance/verible/releases/download/$VERIBLE/verible-$VERIBLE-$verible_plat.tar.gz" | tar -xz
  vdir=$(dirname "$(dirname "$(find . -maxdepth 3 -path "./verible-$VERIBLE*/bin/verible-verilog-format" | head -1)")")
  ln -sfn "$vdir" verible
fi

if [ ! -e "riscv-gcc/bin/riscv-none-elf-gcc" ]; then
  say "RISC-V gcc $XPACK_GCC (xPack)"
  curl -fsSL "https://github.com/xpack-dev-tools/riscv-none-elf-gcc-xpack/releases/download/v$XPACK_GCC/xpack-riscv-none-elf-gcc-$XPACK_GCC-$gcc_plat.tar.gz" | tar -xz
  ln -sfn "xpack-riscv-none-elf-gcc-$XPACK_GCC" riscv-gcc
fi
for t in gcc objcopy objdump; do ln -sf "$TOOLS/riscv-gcc/bin/riscv-none-elf-$t" "$TOOLS/bin/riscv64-elf-$t"; done

# CI never looks at waveforms, so skip the viewer there
if [ "$os" = Linux ] && [ -z "${CI:-}" ] && [ ! -x surfer/surfer ]; then
  say "Surfer $SURFER (+ surver waveform server)"
  mkdir -p "surfer-$SURFER"
  curl -fsSL "https://gitlab.com/api/v4/projects/42073614/packages/generic/surfer/$SURFER/surfer_linux_$SURFER.zip" -o surfer.zip
  python3 -c "import zipfile,sys;zipfile.ZipFile('surfer.zip').extractall(sys.argv[1])" "surfer-$SURFER" && rm surfer.zip
  chmod +x "surfer-$SURFER"/* && ln -sfn "surfer-$SURFER" surfer
fi
if [ -x surfer/surfer ]; then ln -sf "$TOOLS/surfer/surfer" "$TOOLS/bin/surfer"; ln -sf "$TOOLS/surfer/surver" "$TOOLS/bin/surver"; fi

# PATH block (OSS CAD Suite goes last so its bundled python never shadows the system one)
case "$os" in Darwin) rc="$HOME/.zshrc" ;; *) rc="$HOME/.bashrc" ;; esac
if ! grep -q "hardware toolchains (~/tools)" "$rc" 2>/dev/null; then
  say "Adding PATH block to $rc"
  cat >> "$rc" <<'EOF'

# --- hardware toolchains (~/tools) ---
# OSS CAD Suite is appended, not prepended, so its bundled python/libs never shadow system ones
export PATH="$HOME/tools/bin:$HOME/tools/verible/bin:$PATH:$HOME/tools/oss-cad-suite/bin"
EOF
fi

echo; say "Status"
check || true
cat <<EOF

Not automated (needs sudo, or happens outside this shell):
  board    Linux:  sudo cp setup/99-tangnano.rules /etc/udev/rules.d/ && sudo udevadm control --reload-rules && sudo udevadm trigger
           WSL2:   same as Linux, plus pass the USB device in from Windows (docs/onboarding.md, "The board")
           macOS:  nothing needed
  surfer   macOS:  download surfer_macos-aarch64.zip from gitlab.com/surfer-project/surfer/-/releases
Open a new terminal (or: source $rc) to pick up PATH, then run: make check-tools
EOF
