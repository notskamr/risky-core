`default_nettype none

module decode_tb;
  import alu_pkg::*;

  logic        clk = 1'b0;
  logic        rst_n = 1'b1;
  logic [31:0] instr = '0;
  logic [31:0] wdata = '0;
  logic [31:0] rdata1, rdata2, imm_ext;
  alu_op_t alu_op;
  logic    alu_src;
  int      errors = 0;

  decode DUT (.*);

  always #1 clk = ~clk;

  task automatic check(input logic [31:0] expected, input logic [31:0] value, input string want);
    if (value !== expected) begin
      $display("FAIL: %s val=%h expected=%h", want, value, expected);
      errors++;
    end
  endtask

  task automatic check_decode(input logic [31:0] test_instr, input alu_op_t exp_op,
                              input logic exp_src, input logic [31:0] exp_imm, input string name);
    instr = test_instr;
    @(negedge clk);
    check({28'd0, exp_op}, {28'd0, alu_op}, {name, " alu_op"});
    check({31'd0, exp_src}, {31'd0, alu_src}, {name, " alu_src"});
    check(exp_imm, imm_ext, {name, " imm_ext"});
  endtask

  function automatic logic [31:0] make_r(input logic [6:0] funct7, input logic [4:0] rs2,
                                         input logic [4:0] rs1, input logic [2:0] funct3,
                                         input logic [4:0] rd);
    return {funct7, rs2, rs1, funct3, rd, 7'b011_0011};
  endfunction

  function automatic logic [31:0] make_i(input logic [11:0] imm, input logic [4:0] rs1,
                                         input logic [2:0] funct3, input logic [4:0] rd);
    return {imm, rs1, funct3, rd, 7'b001_0011};
  endfunction

  initial begin
    #500 $display("FAIL: timeout");
    $finish;
  end

  initial begin
    $dumpfile("build/decode_tb.vcd");
    $dumpvars(0, decode_tb);

    instr = make_i(12'd0, 5'd0, 3'b000, 5'd1);  // write x1
    wdata = 32'hDEAD_BEEF;
    @(negedge clk);

    instr = make_i(12'd0, 5'd0, 3'b000, 5'd2);  // write x2
    wdata = 32'h1234_5678;
    @(negedge clk);

    instr = make_i(12'd0, 5'd0, 3'b000, 5'd0);  // attempt write to x0
    wdata = 32'hFFFF_FFFF;
    @(negedge clk);

    instr = make_r(7'h20, 5'd2, 5'd1, 3'b111, 5'd1);  // illegal R-type, must not overwrite x1
    wdata = 32'hBAD0_BAD0;
    @(negedge clk);

    rst_n = 1'b0;
    instr = make_i(12'd0, 5'd0, 3'b000, 5'd1);  // reset held, must not overwrite x1
    wdata = 32'hBAD0_BAD0;
    @(negedge clk);
    rst_n = 1'b1;

    instr = make_r(7'h00, 5'd2, 5'd1, 3'b000, 5'd0);  // read rs1=x1, rs2=x2
    wdata = '0;
    @(negedge clk);
    check(32'hDEAD_BEEF, rdata1, "x1 readback & illegal write block");
    check(32'h1234_5678, rdata2, "x2 readback");

    instr = make_r(7'h00, 5'd0, 5'd0, 3'b000, 5'd0);  // read rs1=x0, rs2=x0
    @(negedge clk);
    check(32'd0, rdata1, "x0 hardwired zero rs1");
    check(32'd0, rdata2, "x0 hardwired zero rs2");

    // All R and I types
    check_decode(make_r(7'h00, 5'd2, 5'd1, 3'b000, 5'd3), ALU_ADD, 1'b0, 32'h0000_0002, "add");
    check_decode(make_r(7'h20, 5'd2, 5'd1, 3'b000, 5'd3), ALU_SUB, 1'b0, 32'h0000_0402, "sub");
    check_decode(make_r(7'h00, 5'd2, 5'd1, 3'b001, 5'd3), ALU_SLL, 1'b0, 32'h0000_0002, "sll");
    check_decode(make_r(7'h00, 5'd2, 5'd1, 3'b010, 5'd3), ALU_SLT, 1'b0, 32'h0000_0002, "slt");
    check_decode(make_r(7'h00, 5'd2, 5'd1, 3'b011, 5'd3), ALU_SLTU, 1'b0, 32'h0000_0002, "sltu");
    check_decode(make_r(7'h00, 5'd2, 5'd1, 3'b100, 5'd3), ALU_XOR, 1'b0, 32'h0000_0002, "xor");
    check_decode(make_r(7'h00, 5'd2, 5'd1, 3'b101, 5'd3), ALU_SRL, 1'b0, 32'h0000_0002, "srl");
    check_decode(make_r(7'h20, 5'd2, 5'd1, 3'b101, 5'd3), ALU_SRA, 1'b0, 32'h0000_0402, "sra");
    check_decode(make_r(7'h00, 5'd2, 5'd1, 3'b110, 5'd3), ALU_OR, 1'b0, 32'h0000_0002, "or");
    check_decode(make_r(7'h00, 5'd2, 5'd1, 3'b111, 5'd3), ALU_AND, 1'b0, 32'h0000_0002, "and");

    check_decode(make_i(12'hFF8, 5'd1, 3'b000, 5'd3), ALU_ADD, 1'b1, 32'hFFFF_FFF8, "addi -8");
    check_decode(make_i(12'h00A, 5'd1, 3'b010, 5'd3), ALU_SLT, 1'b1, 32'h0000_000A, "slti");
    check_decode(make_i(12'h00A, 5'd1, 3'b011, 5'd3), ALU_SLTU, 1'b1, 32'h0000_000A, "sltiu");
    check_decode(make_i(12'h0FF, 5'd1, 3'b100, 5'd3), ALU_XOR, 1'b1, 32'h0000_00FF, "xori");
    check_decode(make_i(12'h0F0, 5'd1, 3'b110, 5'd3), ALU_OR, 1'b1, 32'h0000_00F0, "ori");
    check_decode(make_i(12'h00F, 5'd1, 3'b111, 5'd3), ALU_AND, 1'b1, 32'h0000_000F, "andi");
    check_decode(make_i(12'h004, 5'd1, 3'b001, 5'd3), ALU_SLL, 1'b1, 32'h0000_0004, "slli");
    check_decode(make_i(12'h004, 5'd1, 3'b101, 5'd3), ALU_SRL, 1'b1, 32'h0000_0004, "srli");
    check_decode(make_i(12'h404, 5'd1, 3'b101, 5'd3), ALU_SRA, 1'b1, 32'h0000_0404, "srai");

    if (errors == 0) $display("PASS");
    else $display("FAIL: %0d errors", errors);
    $finish;
  end

endmodule

`default_nettype wire
