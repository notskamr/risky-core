`default_nettype none

module fetch_tb;

  logic clk = 1'b0;
  logic rst_n = 1'b1;
  logic [31:0] instruction, pc_out;
  int errors = 0;

  logic [31:0] ops[16] = '{
      32'h00C00293,
      32'h00500313,
      32'h006283B3,
      32'h40628433,
      32'h00241493,
      32'h0014D513,
      32'h00A3C5B3,
      32'h00F5F613,
      32'h01066693,
      32'h00742733,
      32'h00A3A793,
      32'h00671833,
      32'hFF800893,
      32'h4018D913,
      32'h00D869B3,
      32'h00000013
  };

  fetch #(
      .MEM_SIZE (16),
      .PROG_FILE("build/sw/fetch_test.hex")
  ) DUT (
      .*
  );

  always #1 clk = ~clk;

  task automatic check(input logic [31:0] expected, input logic [31:0] value, input string want);
    if (value !== expected) begin
      $display("FAIL: %s val=%h expected=%h", want, value, expected);
      errors++;
    end
  endtask

  initial begin
    #500 $display("FAIL: timeout");
    $finish;
  end

  initial begin
    $dumpfile("build/fetch_tb.vcd");
    $dumpvars(0, fetch_tb);

    rst_n = '0;
    @(negedge clk) check(ops[0], instruction, "reset instr");
    check('0, pc_out, "reset pc");
    rst_n = '1;

    for (int i = 0; i < 16; i++) begin
      check(ops[i], instruction, "check instr");
      check(i * 4, pc_out, "check pc");
      @(negedge clk);
    end

    // check rollover
    check(ops[0], instruction, "check mem rollover");
    check(32'h40, pc_out, "check pc");

    rst_n = '0;
    @(negedge clk) check(ops[0], instruction, "reset mid test");
    check('0, pc_out, "reset mid test");
    rst_n = '1;

    if (errors == 0) $display("PASS");
    else $display("FAIL: %0d errors", errors);
    $finish;
  end

endmodule

`default_nettype wire
