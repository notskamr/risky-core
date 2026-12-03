`default_nettype none

module alu_tb;
  import alu_pkg::*;

  logic [31:0] a, b, result;
  alu_op_t        alu_op;
  logic    [31:0] exp;
  int             errors = 0;

  alu dut (
      .a     (a),
      .b     (b),
      .alu_op(alu_op),
      .result(result)
  );

  // reference model, done differently from the rtl on purpose
  function automatic logic [31:0] ref_model(input alu_op_t op, input logic [31:0] x,
                                            input logic [31:0] y);
    logic [31:0] r;
    logic [32:0] diff;
    case (op)
      ALU_ADD: r = x + y;
      ALU_SUB: r = x + ~y + 1;  // 2s comp
      ALU_AND: r = x & y;
      ALU_OR:  r = x | y;
      ALU_XOR: r = x ^ y;
      // shifts one bit at a time
      ALU_SLL: begin
        r = x;
        for (int i = 0; i < y[4:0]; i++) r = {r[30:0], 1'b0};
      end
      ALU_SRL: begin
        r = x;
        for (int i = 0; i < y[4:0]; i++) r = {1'b0, r[31:1]};
      end
      ALU_SRA: begin
        r = x;
        for (int i = 0; i < y[4:0]; i++) r = {r[31], r[31:1]};
      end
      // signs differ -> the negative one is smaller, otherwise unsigned compare works
      ALU_SLT: r = (x[31] != y[31]) ? {31'd0, x[31]} : {31'd0, x < y};
      // borrow out of a 33 bit subtract means x < y
      ALU_SLTU: begin
        diff = {1'b0, x} - {1'b0, y};
        r    = {31'd0, diff[32]};
      end
      default: r = 0;
    endcase
    return r;
  endfunction

  task automatic check(input alu_op_t op, input logic [31:0] x, input logic [31:0] y);
    alu_op = op;
    a      = x;
    b      = y;
    #1;
    exp = ref_model(op, x, y);
    if (result !== exp) begin
      $display("FAIL: %s a=%h b=%h got %h expected %h", op.name(), x, y, result, exp);
      errors++;
    end
  endtask

  initial begin
    #100000 $display("FAIL: timeout");
    $finish;
  end

  initial begin
    $dumpfile("build/alu_tb.vcd");
    $dumpvars(0, alu_tb);

    // add
    check(ALU_ADD, 32'd5, 32'd3);
    check(ALU_ADD, 32'hFFFFFFFF, 32'd1);  // should be 0
    check(ALU_ADD, 32'h7FFFFFFF, 32'd1);
    check(ALU_ADD, 0, 0);

    // sub
    check(ALU_SUB, 32'd5, 32'd3);
    check(ALU_SUB, 32'd3, 32'd5);  // negative
    check(ALU_SUB, 32'h80000000, 32'd1);
    check(ALU_SUB, 0, 0);

    // and or xor
    check(ALU_AND, 32'hAAAAAAAA, 32'h55555555);
    check(ALU_AND, 32'hFFFFFFFF, 32'h12345678);
    check(ALU_OR, 32'hAAAAAAAA, 32'h55555555);
    check(ALU_OR, 0, 0);
    check(ALU_XOR, 32'hFFFFFFFF, 32'hFFFFFFFF);
    check(ALU_XOR, 32'hAAAAAAAA, 32'h55555555);

    // shifts by 0, 1, 31
    check(ALU_SLL, 32'h80000001, 0);
    check(ALU_SLL, 32'h80000001, 1);
    check(ALU_SLL, 32'h00000001, 31);
    check(ALU_SRL, 32'h80000000, 0);
    check(ALU_SRL, 32'h80000000, 31);
    check(ALU_SRA, 32'h80000000, 31);  // should be all 1s
    check(ALU_SRA, 32'h7FFFFFFF, 31);  // should be 0
    check(ALU_SRA, 32'hF0000000, 4);
    // srai has funct7 in the imm (0x400), only low 5 bits should count
    check(ALU_SRA, 32'h80000000, 32'h00000404);
    check(ALU_SRL, 32'h80000000, 32'hFFFFFFE4);
    check(ALU_SLL, 32'h00000001, 32'h00000020);  // shift by 32 -> really 0

    // slt / sltu
    check(ALU_SLT, 32'hFFFFFFFF, 0);  // -1 < 0
    check(ALU_SLT, 0, 32'hFFFFFFFF);
    check(ALU_SLT, 32'h80000000, 32'h7FFFFFFF);  // min < max
    check(ALU_SLT, 32'h7FFFFFFF, 32'h80000000);
    check(ALU_SLT, 32'd5, 32'd5);  // equal -> 0
    check(ALU_SLTU, 32'hFFFFFFFF, 0);  // big unsigned, not less
    check(ALU_SLTU, 0, 32'hFFFFFFFF);
    check(ALU_SLTU, 32'd5, 32'd5);
    check(ALU_SLTU, 0, 0);

    // random ones
    for (int i = 0; i < 1000; i++) begin
      check(ALU_ADD, $urandom(), $urandom());
      check(ALU_SUB, $urandom(), $urandom());
      check(ALU_AND, $urandom(), $urandom());
      check(ALU_OR, $urandom(), $urandom());
      check(ALU_XOR, $urandom(), $urandom());
      check(ALU_SLL, $urandom(), $urandom());
      check(ALU_SRL, $urandom(), $urandom());
      check(ALU_SRA, $urandom(), $urandom());
      check(ALU_SLT, $urandom(), $urandom());
      check(ALU_SLTU, $urandom(), $urandom());
    end

    if (errors == 0) $display("PASS");
    else $display("FAIL: %0d errors", errors);
    $finish;
  end

endmodule

`default_nettype wire
