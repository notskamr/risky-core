`default_nettype none

module decode
  import alu_pkg::*;
(
    input  logic    [31:0] instr,    // from fetch
    input  logic           clk,
    input  logic           rst_n,
    input  logic    [31:0] wdata,    // from alu to go in rd
    output logic    [31:0] rdata1,   // from rs1
    output logic    [31:0] rdata2,   // from rs2
    output logic    [31:0] imm_ext,  // extended immediate for execute
    output alu_op_t        alu_op,
    output logic           alu_src   // is input b to alu rdata2 or imm_ext
);

  logic [6:0] opcode;  // opcode (either R or I now)
  logic [4:0] rd;  // destination register
  logic [2:0] funct3;  // distinguish ops within opcode
  logic [4:0] rs1;  // source reg 1
  logic [4:0] rs2;  // source reg 2
  logic       funct7_5;  // bit 5 of funct7
  logic       reg_wen;  // reg write signal

  // slice out above values from instr
  assign opcode   = instr[6:0];
  assign rd       = instr[11:7];
  assign funct3   = instr[14:12];
  assign rs1      = instr[19:15];
  assign rs2      = instr[24:20];
  assign funct7_5 = instr[30];

  imm_gen immediate_gen (
      .immediate(instr[31:20]),
      .imm_ext  (imm_ext)
  );

  reg_file regs (
      .*,
      .RegWEn(reg_wen)
  );

  always_comb begin
    alu_op  = ALU_ADD;  // default ADD
    alu_src = '0;  // default rdata2
    reg_wen = '0;

    case (opcode)
      7'b011_0011: begin  // R-type
        reg_wen = '1;
        if (funct7_5) begin  // 31st bit for funct7
          case (funct3)
            3'b000:  alu_op = ALU_SUB;
            3'b101:  alu_op = ALU_SRA;
            default: reg_wen = '0;
          endcase
        end else begin
          case (funct3)
            3'b000:  alu_op = ALU_ADD;
            3'b001:  alu_op = ALU_SLL;
            3'b010:  alu_op = ALU_SLT;
            3'b011:  alu_op = ALU_SLTU;
            3'b100:  alu_op = ALU_XOR;
            3'b101:  alu_op = ALU_SRL;
            3'b110:  alu_op = ALU_OR;
            3'b111:  alu_op = ALU_AND;
            default: reg_wen = '0;
          endcase
        end
      end
      7'b001_0011: begin  // I-type
        alu_src = '1;  // using immediate as source
        reg_wen = '1;
        case (funct3)
          3'b000:  alu_op = ALU_ADD;
          3'b001:  alu_op = ALU_SLL;
          3'b010:  alu_op = ALU_SLT;
          3'b011:  alu_op = ALU_SLTU;
          3'b100:  alu_op = ALU_XOR;
          3'b101: begin
            if (funct7_5) alu_op = ALU_SRA;
            else alu_op = ALU_SRL;
          end
          3'b110:  alu_op = ALU_OR;
          3'b111:  alu_op = ALU_AND;
          default: reg_wen = '0;
        endcase
      end
    endcase
  end

endmodule

`default_nettype wire
