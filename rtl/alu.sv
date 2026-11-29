`default_nettype none

module alu
  import alu_pkg::*;
(
    input  wire          [31:0] a,       // rs1
    input  wire          [31:0] b,       // rs2 or imm
    input  wire alu_op_t        alu_op,  // from decoder
    output logic         [31:0] result
);

  // shifts only use the bottom 5 bits of b, the rest is funct7 for srai
  logic [4:0] shamt;
  assign shamt = b[4:0];

  always_comb begin
    result = 32'd0;
    case (alu_op)
      ALU_ADD:  result = a + b;
      ALU_SUB:  result = a - b;
      ALU_AND:  result = a & b;
      ALU_OR:   result = a | b;
      ALU_XOR:  result = a ^ b;
      ALU_SLL:  result = a << shamt;
      ALU_SRL:  result = a >> shamt;
      ALU_SRA:  result = $signed(a) >>> shamt;
      ALU_SLT:  result = {31'd0, $signed(a) < $signed(b)};
      ALU_SLTU: result = {31'd0, a < b};
      default:  result = 32'd0;
    endcase
  end

endmodule

`default_nettype wire
