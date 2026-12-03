`default_nettype none

module pc_reg_tb;

  logic clk = 1'b0;
  logic rst_n = 1'b1;
  logic [31:0] pc_in, pc_out;
  int errors = 0;

  pc_reg DUT (
      .clk   (clk),
      .rst_n (rst_n),
      .pc_in (pc_in),
      .pc_out(pc_out)
  );

  always #1 clk = ~clk;

  task automatic check(input logic [31:0] expected, input string want);
    if (pc_out !== expected) begin
      $display("FAIL: %s pc_out=%b expected=%b", want, pc_out, expected);
      errors++;
    end
  endtask

  initial begin
    #100000 $display("FAIL: timeout");
    $finish;
  end

  initial begin
    $dumpfile("build/pc_reg_tb.vcd");
    $dumpvars(0, pc_reg_tb);

    @(negedge clk)
    for (int i = 0; i < 100; i++) begin
      pc_in = $urandom();
      @(negedge clk) check(pc_in, "random pc val");
    end

    rst_n = 1'b0;
    @(negedge clk) check(32'h00000000, "reset");
    rst_n = 1'b1;

    if (errors == 0) $display("PASS");
    else $display("FAIL: %0d errors", errors);
    $finish;
  end

endmodule

`default_nettype wire
