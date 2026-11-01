// Register file: 32 x 32-bit, two combinational read ports, one
// rising-edge-triggered write port. x0 is hardwired to zero.
// Spec: https://notes.cs61c.org/content/datapath/elements/#sec-element-regfile
//
// Interface contract:
//   decoder (#2) -> rs1, rs2, rd (reg_idx_t), RegWEn (1 bit)
//   wdata        <- writeback value (ALU result for now; no DMEM yet)
//   rdata1/rdata2 -> ALU (#1) operand A / operand B (B may be muxed with imm)
//
// Initial register contents (no memory => no lw):
//   * Architectural way: program does `addi xN, x0, imm` (decoder I-type + ALU add).
//   * Sim/bring-up way: set INIT_FILE to a $readmemh file (32 hex words, x0 ignored).
//     With INIT_FILE = "" all registers start at 0.
module regfile
  import datapath_pkg::*;
#(
  parameter string INIT_FILE = ""
) (
  input  logic     clk,
  input  logic     RegWEn,
  input  reg_idx_t rs1,
  input  reg_idx_t rs2,
  input  reg_idx_t rd,
  input  word_t    wdata,
  output word_t    rdata1,
  output word_t    rdata2
);

  word_t regs [NUM_REGS];

  // Power-up state (simulation / FPGA). Avoids X's leaking into the ALU.
  initial begin
    for (int i = 0; i < NUM_REGS; i++) regs[i] = '0;
    if (INIT_FILE != "") $readmemh(INIT_FILE, regs);
    regs[0] = '0;
  end

  // Write: rising edge only. Writes to x0 are dropped.
  always_ff @(posedge clk) begin
    if (RegWEn && rd != '0) regs[rd] <= wdata;
  end

  // Read: combinational, independent of clk and RegWEn.
  // x0 reads as 0. No write-bypass: in a single-cycle datapath a read in the
  // same cycle as a write must see the OLD value until the next edge.
  assign rdata1 = (rs1 == '0) ? '0 : regs[rs1];
  assign rdata2 = (rs2 == '0) ? '0 : regs[rs2];

endmodule
