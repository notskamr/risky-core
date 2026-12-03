`default_nettype none

module imm_gen_tb;

  logic [11:0] immediate;
  logic [31:0] imm_ext;
  int          errors = 0;

  imm_gen DUT (
      .immediate(immediate),
      .imm_ext  (imm_ext)
  );

  task automatic check(input logic [31:0] expected, input string want);
    if (imm_ext !== expected) begin
      $display("FAIL: %s imm_ext=%b expected=%b", want, imm_ext, expected);
      errors++;
    end
  endtask

  initial begin
    $dumpfile("build/imm_gen_tb.vcd");
    $dumpvars(0, imm_gen_tb);

    for (int i = 0; i < 100; i++) begin
      immediate = $random();
      #1;
      check(32'(signed'(immediate)), "random imm");
    end

    immediate = 0;
    #1;
    check(32'(signed'(immediate)), "zero");

    immediate = -1;
    #1;
    check(32'(signed'(immediate)), "negative one");

    immediate = 32'h7FF;
    #1;
    check(32'(signed'(immediate)), "max positive");

    immediate = 32'h800;
    #1;
    check(32'(signed'(immediate)), "max negative");

    if (errors == 0) $display("PASS");
    else $display("FAIL: %0d errors", errors);
    $finish;
  end

endmodule

`default_nettype wire
