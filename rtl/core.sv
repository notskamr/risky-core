`default_nettype none

module core #(
    parameter int MEM_SIZE  = 256,
    parameter     PROG_FILE = ""
) (
    input  wire         clk,
    input  wire         rst_n,
    output logic [31:0] pc,
    output logic [31:0] alu_result
);
  import alu_pkg::*;

  logic [31:0] instr;
  logic [31:0] reg_data1, reg_data2, imm_ext;
  alu_op_t        alu_op;
  logic           alu_src;
  logic    [31:0] alu_b;

  fetch #(
      .MEM_SIZE (MEM_SIZE),
      .PROG_FILE(PROG_FILE)
  ) u_fetch (
      .clk        (clk),
      .rst_n      (rst_n),
      .instruction(instr),
      .pc_out     (pc)
  );

  decode u_decode (
      .instr  (instr),
      .clk    (clk),
      .rst_n  (rst_n),
      .wdata  (alu_result),  // no dmem yet
      .rdata1 (reg_data1),
      .rdata2 (reg_data2),
      .imm_ext(imm_ext),
      .alu_op (alu_op),
      .alu_src(alu_src)
  );

  assign alu_b = alu_src ? imm_ext : reg_data2;

  alu u_alu (
      .a     (reg_data1),
      .b     (alu_b),
      .alu_op(alu_op),
      .result(alu_result)
  );

endmodule

`default_nettype wire
