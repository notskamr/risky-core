`default_nettype none

module decode (
    input  logic [31:0] instr,      // from fetch
    input  logic        clk,
    input  logic        rst_n,
    input  logic [31:0] wdata,      // from alu to go in rd
    output logic [31:0] reg_data1,  // from rs1
    output logic [31:0] reg_data2,  // from rs2
    output logic [31:0] imm_ext,    // extended immediate for execute
    output logic [ 3:0] alu_op,
    output logic        alu_src     // is input b to alu reg_data2 or imm_ext
);

  logic [6:0] opcode;  // opcode (either R or I now)
  logic [4:0] rd;  // destination register
  logic [2:0] funct3;  // distinguish ops within opcode
  logic [4:0] rs1;  // source reg 1
  logic [4:0] rs2;  // source reg 2

  // slice out above values from instr
  assign opcode = instr[6:0];
  assign rd     = instr[11:7];
  assign funct3 = instr[14:12];
  assign rs1    = instr[19:15];
  assign rs2    = instr[24:20];

  imm_gen immediate_gen (
      .immediate(instr[31:20]),
      .imm_ext  (imm_ext)
  );

  logic reg_wen;

  always_comb begin
    alu_op  = 4'b0000;  // default ADD
    alu_src = 0;  // default reg_data2
    reg_wen = 0;

    case (opcode)
      7'b011_0011: begin  // R-type
        reg_wen = 1;
        alu_op  = {instr[30], funct3};  // alu will decode; see spec.md
      end
      7'b001_0011: begin  // I-type
        alu_src = 1;  // using immediate as source
        reg_wen = 1;
        if (funct3 == 3'b101) begin  // srli and srai
          alu_op = {instr[30], funct3};
        end else begin
          alu_op = {1'b0, funct3};
        end
      end
    endcase
  end

endmodule

`default_nettype wire
