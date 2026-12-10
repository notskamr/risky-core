`default_nettype none

// TODO(#2): needs fetch + decode in main
module core_tb;

  localparam int ProgLen = 37;
  localparam int RandLen = 200;

  logic        clk = 1'b0;
  logic        rst_n = 1'b0;
  logic [31:0] pc;
  logic [31:0] alu_result;
  logic [31:0] ref_regs     [32];
  logic [31:0] ref_pc;
  int          errors = 0;

  always #5 clk = ~clk;

  core #(
      .PROG_FILE("build/sw/core_test.hex")
  ) dut (
      .clk       (clk),
      .rst_n     (rst_n),
      .pc        (pc),
      .alu_result(alu_result)
  );

  function automatic logic [31:0] ref_exec(input logic [31:0] insn, input logic [31:0] a,
                                           input logic [31:0] b_reg);
    logic [ 6:0] op;
    logic [ 2:0] f3;
    logic        f7_5;
    logic [31:0] imm;
    logic [31:0] b;
    logic [31:0] res;

    op   = insn[6:0];
    f3   = insn[14:12];
    f7_5 = insn[30];
    imm  = {{20{insn[31]}}, insn[31:20]};
    b    = (op == 7'b001_0011) ? imm : b_reg;

    res  = 32'd0;
    if (op == 7'b011_0011 || op == 7'b001_0011) begin
      case (f3)
        3'b000:  res = (op == 7'b011_0011 && f7_5) ? (a - b) : (a + b);
        3'b001:  res = a << b[4:0];
        3'b010:  res = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
        3'b011:  res = (a < b) ? 32'd1 : 32'd0;
        3'b100:  res = a ^ b;
        3'b101:  if (f7_5) res = $signed(a) >>> b[4:0];
 else res = a >> b[4:0];
        3'b110:  res = a | b;
        3'b111:  res = a & b;
        default: res = 32'd0;
      endcase
    end
    return res;
  endfunction

  function automatic logic [31:0] rand_insn();
    logic       is_imm;
    logic [2:0] f3;
    logic       f7_5;
    logic [4:0] rs1, rs2, rd;
    logic [11:0] imm;
    logic [ 6:0] f7;

    is_imm = 1'($urandom());
    f3     = 3'($urandom());
    f7_5   = 1'($urandom());
    rs1    = 5'($urandom());
    rs2    = 5'($urandom());
    rd     = 5'($urandom());
    imm    = 12'($urandom());

    if (is_imm) begin
      // shifts only use bit 30 (for srai) in upper 7 bits
      if (f3 == 3'b001) imm = {7'b000_0000, imm[4:0]};
      else if (f3 == 3'b101) imm = {1'b0, f7_5, 5'b0_0000, imm[4:0]};
      return {imm, rs1, f3, rd, 7'b001_0011};
    end else begin
      f7 = (f3 == 3'b000 || f3 == 3'b101) ? {1'b0, f7_5, 5'b0_0000} : 7'b000_0000;
      return {f7, rs2, rs1, f3, rd, 7'b011_0011};
    end
  endfunction

  task automatic check_reg(input int r, input logic [31:0] want);
    logic [31:0] got;
    got = (r == 0) ? 32'd0 : dut.u_decode.rf.regs[r];
    if (got !== want) begin
      $display("FAIL: x%0d got %h want %h (pc=%h)", r, got, want, pc);
      errors++;
    end
  endtask

  task automatic step_and_check();
    logic [31:0] insn, exp_alu;
    logic [4:0] rs1, rs2, rd;
    logic [6:0] op;

    #1;
    if (pc !== ref_pc) begin
      $display("FAIL: pc got %h want %h", pc, ref_pc);
      errors++;
    end

    insn    = dut.instr;
    op      = insn[6:0];
    rd      = insn[11:7];
    rs1     = insn[19:15];
    rs2     = insn[24:20];
    exp_alu = ref_exec(insn, ref_regs[rs1], ref_regs[rs2]);

    if (alu_result !== exp_alu) begin
      $display("FAIL: pc=%h insn=%h alu_result got %h want %h", pc, insn, alu_result, exp_alu);
      errors++;
    end

    if ((op == 7'b011_0011 || op == 7'b001_0011) && rd != 5'd0) ref_regs[rd] = exp_alu;
    ref_pc = ref_pc + 32'd4;

    @(negedge clk);
    for (int i = 0; i < 32; i++) check_reg(i, ref_regs[i]);
  endtask

  initial begin
    #100000 $display("FAIL: timeout");
    $finish;
  end

  initial begin
    $dumpfile("build/core_tb.vcd");
    $dumpvars(0, core_tb);

    for (int i = 0; i < 32; i++) ref_regs[i] = 32'd0;
    ref_pc = 32'd0;

    // hold reset: pc should stay 0 and instr 0 shouldn't write x1
    repeat (3) @(negedge clk);
    if (pc !== 32'd0) begin
      $display("FAIL: pc in reset got %h want 0", pc);
      errors++;
    end
    check_reg(1, 32'd0);

    rst_n = 1'b1;
    repeat (ProgLen) step_and_check();

    check_reg(0, 32'd0);
    check_reg(1, 32'd5);
    check_reg(2, -32'sd3);
    check_reg(3, -32'sd1024);
    check_reg(4, 32'd2);
    check_reg(5, 32'd8);
    check_reg(6, -32'sd8);
    check_reg(14, 32'h8000_0000);
    check_reg(15, 32'h7FFF_FFFF);
    check_reg(18, 32'hF800_0000);
    check_reg(19, 32'hFFFF_FFFF);
    check_reg(20, 32'd1);
    check_reg(22, 32'd16);
    check_reg(23, 32'h0800_0000);
    check_reg(24, 32'hF800_0000);
    check_reg(25, 32'h07FF_FFFF);
    check_reg(26, 32'd1);
    check_reg(27, 32'd0);
    check_reg(28, 32'd1);
    check_reg(29, 32'd0);
    check_reg(30, 32'd1);
    check_reg(31, 32'd5);

    rst_n = 1'b0;
    for (int i = 0; i < 256; i++) begin
      dut.u_fetch.imem.memory[i] = (i < RandLen) ? rand_insn() : 32'h0000_0013;
    end
    repeat (2) @(negedge clk);
    ref_pc = 32'd0;
    if (pc !== 32'd0) begin
      $display("FAIL: pc after mid-run reset got %h want 0", pc);
      errors++;
    end

    rst_n = 1'b1;
    repeat (RandLen) step_and_check();

    if (errors == 0) $display("PASS");
    else $display("FAIL: %0d errors", errors);
    $finish;
  end

endmodule

`default_nettype wire
