# Resources

## RISC-V
- [CS61C RISC-V reference card](https://cs61c.org/fa26/pdfs/resources/reference-card.pdf): every instruction, format and encoding on one PDF. Keep it open.
- [CS61C lectures and projects](https://drive.google.com/drive/folders/19nlvj7arGAcou69FuaEuzB3_jFRVhNnF?usp=sharing): taken from Summer/Spring 2023; many helpful lectures, notes, and code snippets.
- [CS61C notes: RISC-V intro](https://notes.cs61c.org/content/rv-intro/): registers, arithmetic, bitwise and immediate instructions.
- [CS61C notes: loads and stores](https://notes.cs61c.org/content/rv-data-transfer/rv-load-store): byte/half/word loads, sign vs zero extension.
- [CS61C notes: machine language](https://notes.cs61c.org/content/rv-isa-formats-i): how [R-type](https://notes.cs61c.org/content/rv-isa-formats-i/r-type) and [I-type](https://notes.cs61c.org/content/rv-isa-formats-i/i-type) instructions are encoded in bits.
- [RISC-V ISA manual](https://github.com/riscv/riscv-isa-manual/releases): the official spec (`riscv-unprivileged.pdf`, RV32I chapter). The final word when sources disagree.
- [rvcodec.js](https://luplab.gitlab.io/rvcodecjs/): paste an instruction or hex word, see every field. Handy for checking a decoder.
- [Venus](https://venus.cs61c.org/): CS61C's in-browser RISC-V simulator. Step through a program and watch the registers.

## Building a CPU
- [CS61C notes: datapath](https://notes.cs61c.org/content/datapath): building a processor step by step: [state elements](https://notes.cs61c.org/content/datapath/elements), [R-type](https://notes.cs61c.org/content/datapath/r-type), [I-type](https://notes.cs61c.org/content/datapath/i-type), [loads/stores](https://notes.cs61c.org/content/datapath/load-store), [control](https://notes.cs61c.org/content/datapath/control).
- [CS61C notes: ALU](https://notes.cs61c.org/content/sds-blocks/alu), [registers](https://notes.cs61c.org/content/sds-state/register), [timing](https://notes.cs61c.org/content/sds-state/timing-synchronous-system): the digital-logic building blocks underneath.
- [Digital Design and Computer Architecture (ETH, Onur Mutlu)](https://safari.ethz.ch/digitaltechnik/spring2025/doku.php): a full course with recorded lectures ([YouTube](https://www.youtube.com/@OnurMutluLectures)). Deeper than CS61C.
- *Digital Design and Computer Architecture: RISC-V Edition* (Harris & Harris): textbook. Chapter 4 covers HDLs, chapter 7 builds a RISC-V processor.

## SystemVerilog
- [HDLBits](https://hdlbits.01xz.net/wiki/Main_Page): short Verilog exercises with instant checking. The fastest way to get fluent.
- [ChipVerify SystemVerilog tutorial](https://www.chipverify.com/systemverilog/systemverilog-tutorial): language reference with examples, including testbench features.
- [ZipCPU Verilog tutorial](https://zipcpu.com/tutorial/): beginner course using Verilator, with good habits for writing hardware.
- [Synthesizing SystemVerilog (Sutherland)](https://sutherland-hdl.com/papers/2013-SNUG-SV_Synthesizable-SystemVerilog_paper.pdf): which SV features turn into hardware, and how to use them.
- [Nonblocking assignments (Cummings)](http://www.sunburst-design.com/papers/CummingsSNUG2000SJ_NBA.pdf): the classic paper on `<=` vs `=`, and why mixing them causes simulation bugs.

## The FPGA board
- [Lushay Labs Tang Nano 9K series](https://learn.lushaylabs.com/getting-setup-with-the-tang-nano-9k/): project-based tutorials on our exact board with open-source tools.
- [Sipeed Tang Nano 9K wiki](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html): official board documentation, pinout and schematics.

## Git
- [Learn Git Branching](https://learngitbranching.js.org/): interactive visual lessons on branches, rebase and remotes.
- [Pro Git](https://git-scm.com/book/en/v2): the free book. Chapters 1–3 cover everything we use.
- [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/): the commit message format we use.
