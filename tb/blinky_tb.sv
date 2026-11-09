`default_nettype none

module blinky_tb;

  localparam int DivBits = 4;  // shrink the divider so sim is fast
  localparam int Window = 1 << DivBits;

  logic       clk = 1'b0;
  logic [1:0] btn_n = 2'b11;
  logic [5:0] led_n;
  logic [5:0] led;
  int         errors = 0;

  assign led = ~led_n;

  always #1 clk = ~clk;

  blinky #(
      .DIV_BITS(DivBits)
  ) dut (
      .clk  (clk),
      .btn_n(btn_n),
      .led_n(led_n)
  );

  task automatic check(input logic [5:0] want, input string what);
    if (led !== want) begin
      $display("FAIL: %s led=%b want=%b", what, led, want);
      errors++;
    end
  endtask

  // Watchdog: a hung test fails instead of running forever
  initial begin
    #100000 $display("FAIL: timeout");
    $finish;
  end

  // Drive on negedge so stimulus never races the DUT's posedge
  initial begin
    $dumpfile("build/blinky_tb.vcd");
    $dumpvars(0, blinky_tb);

    @(negedge clk) btn_n[0] = 1'b0;
    repeat (4) @(negedge clk);
    check(6'd0, "in reset");
    btn_n[0] = 1'b1;

    // Sample mid-window, away from the LED transition edges
    repeat (Window / 2) @(negedge clk);
    for (int i = 0; i < 70; i++) begin
      check(6'(i), $sformatf("count step %0d", i));
      repeat (Window) @(negedge clk);
    end

    // S2 held: count must freeze
    btn_n[1] = 1'b0;
    repeat (3 * Window) @(negedge clk);
    check(6'(70), "paused");
    btn_n[1] = 1'b1;

    if (errors == 0) $display("PASS");
    else $display("FAIL: %0d errors", errors);
    $finish;
  end

endmodule

`default_nettype wire
