`default_nettype none

module alu (
    input  wire  [31:0] a,       // rs1
    input  wire  [31:0] b,       // rs2 or imm
    input  wire  [ 3:0] alu_op,  // {inst[30], funct3} from decoder
    output logic [31:0] result
);

  // alu_op = {inst[30], funct3}, see docs/spec.md
  localparam logic [3:0] OP_ADD = 4'b0000;
  localparam logic [3:0] OP_SUB = 4'b1000;
  localparam logic [3:0] OP_SLL = 4'b0001;
  localparam logic [3:0] OP_XOR = 4'b0100;
  localparam logic [3:0] OP_SRL = 4'b0101;
  localparam logic [3:0] OP_SRA = 4'b1101;
  localparam logic [3:0] OP_OR  = 4'b0110;
  localparam logic [3:0] OP_AND = 4'b0111;
  // slt (0010), sltu (0011) later

  always_comb begin
    result = 32'd0;
    case (alu_op)
      OP_ADD:  result = a + b;
      OP_SUB:  result = a - b;
      OP_AND:  result = a & b;
      OP_OR:   result = a | b;
      OP_XOR:  result = a ^ b;
      // TODO shifts
      OP_SLL:  result = 32'd0;  // todo
      OP_SRL:  result = 32'd0;  // todo
      OP_SRA:  result = 32'd0;  // todo needs sign extend
      default: result = 32'd0;
    endcase
  end

endmodule

`default_nettype wire
