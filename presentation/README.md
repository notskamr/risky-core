# risky-core Final Presentation

Dark-theme LaTeX Beamer + vector TikZ deck built with [`tectonic`](https://tectonic-typesetting.github.io/).

## Build locally

```bash
make slides   # from the repo root
```

Outputs `presentation/slides.pdf`.

On merges to `main`, `.github/workflows/slides.yml` publishes the built deck to GitHub Pages at `https://notskamr.github.io/risky-core/slides.pdf`.

## Adding teammate photos

Drop square-ish photos into `presentation/assets/`:
- `varun.jpg` (or `.png`)
- `ethan.jpg` (or `.png`)
- `vikram.jpg` (or `.png`)

`slides.tex` automatically picks them up on Slide 2 and shows them as square photos (falling back to an initials box if missing).

## Structure

- `slides.tex` — main 12-slide 16:9 Beamer deck (~8 min target, split equally across Varun / Ethan / Vikram)
- `diagrams/datapath.tex` — CS 61C-style single-cycle datapath schematic (`rtl/core.sv`)
- `diagrams/isa_encoding.tex` — 32-bit R-type & I-type bit-field layout
- `diagrams/waveform.tex` — bit-accurate simulation trace from `build/core_tb.vcd`
