# How we work

`main` always passes CI. All work happens on branches and goes into `main` through a reviewed pull request.

## Tracking work
- Every task is a GitHub issue. Assign yourself before you start, so nobody duplicates work.
- The PR description says `Closes #<issue>`, so merging the PR closes the issue.
- Issues live on the [project board](https://github.com/users/notskamr/projects/2): Todo → In Progress → Done.

## The loop (every change, every time)

```bash
git switch main && git pull                 # start from the latest main
git switch -c feat/alu-shifts               # one branch per task: <type>/<short-name>
# ...edit, then check locally...
make fmt && make ci                         # format, lint, all testbenches, FPGA build
git add rtl/alu.sv tb/alu_tb.sv             # stage specific files, not `git add .`
git commit -m "feat(alu): add sll, srl, sra"
git push -u origin feat/alu-shifts
gh pr create --fill                         # or open the PR on github.com
```

Then:
1. **CI runs** (Actions tab, or the checks box on the PR). Red means click it, read the log, fix, push again:
   the PR updates itself.
2. **One teammate reviews.** Reviewers: pull the branch (`gh pr checkout 12`), run it, read the testbench as
   carefully as the RTL, and leave comments. Approve only what you'd be happy to debug at 2 a.m.
3. **Squash and merge** (the only merge button enabled). The PR title becomes the one commit on `main`,
   so it must be a Conventional Commit (CI checks this). Delete the branch afterwards.

If `main` moved while you worked: `git switch main && git pull && git switch - && git rebase main`, fix any
conflicts, then `git push --force-with-lease` (safe on your own branch; never force-push `main`).

## Commit messages: Conventional Commits

`<type>(<scope>): <summary>`, lowercase type, imperative summary ("add", not "added"), at most 72 characters.

| type | for | example |
|---|---|---|
| feat | new hardware or a new capability | `feat(decoder): decode I-type loads` |
| fix | a bug | `fix(regfile): ignore writes to x0` |
| test | testbenches and `sw/` programs | `test(alu): random signed compares` |
| docs | documentation | `docs(spec): describe regfile ports` |
| refactor | same behavior, cleaner code | `refactor(core): split writeback mux` |
| build | Makefile, `setup/`, constraints | `build: add make target for core_tb` |
| ci | `.github/` | `ci: cache toolchain` |
| chore | anything else | `chore: update gitignore` |

Scope is optional and is usually the module name. `make setup` installs a git hook (`.githooks/commit-msg`)
that rejects bad messages before they're committed. Why bother: `git log --oneline` on `main` reads like a
changelog, which we'll use for the final report.

## RTL rules

- `` `default_nettype none `` at the top of every file, and `` `default_nettype wire `` at the bottom
  (it turns a typo'd signal name into an error instead of a silent new 1-bit wire).
- `always_ff @(posedge clk)` with nonblocking `<=` for flip-flops; `always_comb` with blocking `=` for logic.
  Never mix them up.
- `logic` for internal signals and outputs; `input wire` for inputs.
- Active-low reset is named `rst_n`, synchronous (`if (!rst_n)` inside `always_ff`).
- `always_comb` must assign every output on every path (give defaults at the top), or you get a latch.
- **Lint-clean under `make lint`** (verilator `-Wall`). Treat every `WIDTH` warning as a real bug.
  If a warning truly doesn't apply, silence that one line with `/* verilator lint_off X */` and a comment saying why.
- Run `make fmt` before committing. CI rejects unformatted files.
- Known tool quirk: iverilog rejects a ternary between enum values (`c ? A : B`) without a cast. Use a
  `case`/`if` in `always_comb`, or cast it.

## Testbench rules

A testbench is what convinces the *reviewer* that your module works, so it gets as much care as the RTL.
`tb/blinky_tb.sv` is a small example of every rule below.
- **Self-checking.** It computes the expected answer itself and compares. Print `PASS` on the last line when
  every check passed, and a `FAIL: <what, got, expected>` line for each mismatch. Never "look at the waveform
  and see if it seems right".
- **Reference model.** Compute the expected value in a different way from the RTL (e.g. `$signed(a) < $signed(b)`
  in the testbench, versus your comparator logic).
- **Edge cases + random.** Hand-picked corners (0, −1, `0x7FFFFFFF`, `0x80000000`, shift by 0 and 31, x0) plus a
  loop over a few thousand `$urandom()` inputs.
- **Drive inputs on `negedge clk`** (or wait a delay after `posedge`), so stimulus never races the flip-flops.
- **Watchdog.** `initial begin #100000 $display("FAIL: timeout"); $finish; end`, so a hang fails instead of
  running forever in CI.
- Dump waves to `build/<module>_tb.vcd` so `make wave TOP=<module>` finds them.

## Reviewing checklist
- Does the testbench actually test the claim in the PR? Break the RTL on purpose (flip an operator) and see
  if the testbench catches it.
- Widths and signedness: every `+`, `<`, `>>`, every concatenation.
- Latches (look for `always_comb` paths that don't assign something), blocking vs nonblocking.
- Does it match `docs/spec.md`? If the interface changed, is the spec updated in this PR?
