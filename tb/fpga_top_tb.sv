`default_nettype none

// TODO(#2): needs fetch + decode in main
module fpga_top_tb;

  localparam int ClkHz = 100;
  localparam int Baud = 10;
  localparam int ClksPerBit = ClkHz / Baud;
  localparam int DebBits = 2;

  logic       clk = 1'b0;
  logic [1:0] btn_n = 2'b11;
  logic [5:0] led_n;
  logic       uart_tx;
  int         errors = 0;

  always #1 clk = ~clk;

  fpga_top #(
      .PROG_FILE("build/sw/core_test.hex"),
      .CLK_HZ   (ClkHz),
      .BAUD     (Baud),
      .DEB_BITS (DebBits)
  ) dut (
      .clk    (clk),
      .btn_n  (btn_n),
      .led_n  (led_n),
      .uart_tx(uart_tx)
  );

  task automatic recv_byte(output logic [7:0] b);
    @(negedge uart_tx);
    repeat (ClksPerBit / 2) @(posedge clk);
    if (uart_tx !== 1'b0) begin
      $display("FAIL: bad start bit");
      errors++;
    end
    for (int i = 0; i < 8; i++) begin
      repeat (ClksPerBit) @(posedge clk);
      b[i] = uart_tx;
    end
    repeat (ClksPerBit) @(posedge clk);
    if (uart_tx !== 1'b1) begin
      $display("FAIL: bad stop bit");
      errors++;
    end
  endtask

  task automatic step_and_check(input string want_line, input logic [5:0] want_led);
    logic  [7:0] c;
    string       got_line;

    got_line = "";
    fork
      begin
        @(negedge clk) btn_n[1] = 1'b0;
        repeat (10) @(negedge clk);
        btn_n[1] = 1'b1;
      end
      begin
        for (int i = 0; i < 26; i++) begin
          recv_byte(c);
          if (i < 24) got_line = {got_line, string'(c)};
        end
      end
    join

    if (got_line != want_line) begin
      $display("FAIL: uart got \"%s\" expected \"%s\"", got_line, want_line);
      errors++;
    end
    if (~led_n !== want_led) begin
      $display("FAIL: led got %h expected %h", ~led_n, want_led);
      errors++;
    end
    repeat (10) @(negedge clk);
  endtask

  initial begin
    #200000 $display("FAIL: timeout");
    $finish;
  end

  initial begin
    $dumpfile("build/fpga_top_tb.vcd");
    $dumpvars(0, fpga_top_tb);

    btn_n = 2'b10;
    repeat (8) @(negedge clk);
    btn_n = 2'b11;
    repeat (6) @(negedge clk);

    step_and_check("PC=00000000 ALU=00000005", 6'h05);
    step_and_check("PC=00000004 ALU=FFFFFFFD", 6'h3D);
    step_and_check("PC=00000008 ALU=FFFFFC00", 6'h00);
    step_and_check("PC=0000000C ALU=00000002", 6'h02);

    if (errors == 0) $display("PASS");
    else $display("FAIL: %0d errors", errors);
    $finish;
  end

endmodule

`default_nettype wire
