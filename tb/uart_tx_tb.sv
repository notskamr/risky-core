`default_nettype none

module uart_tx_tb;

  localparam int ClkHz = 100;
  localparam int Baud = 10;
  localparam int ClksPerBit = ClkHz / Baud;

  logic       clk = 1'b0;
  logic       rst_n = 1'b0;
  logic [7:0] data = 8'h00;
  logic       valid = 1'b0;
  logic       tx;
  logic       busy;
  int         errors = 0;

  always #1 clk = ~clk;

  uart_tx #(
      .CLK_HZ(ClkHz),
      .BAUD  (Baud)
  ) dut (
      .clk  (clk),
      .rst_n(rst_n),
      .data (data),
      .valid(valid),
      .tx   (tx),
      .busy (busy)
  );

  task automatic send_and_check(input logic [7:0] b);
    logic [7:0] got;

    @(negedge clk);
    data  = b;
    valid = 1'b1;
    @(negedge clk);
    valid = 1'b0;

    if (!busy) begin
      $display("FAIL: busy stayed 0 for %h", b);
      errors++;
    end

    repeat (ClksPerBit / 2) @(negedge clk);
    if (tx !== 1'b0) begin
      $display("FAIL: bad start bit for %h (got %b)", b, tx);
      errors++;
    end

    for (int i = 0; i < 8; i++) begin
      repeat (ClksPerBit) @(negedge clk);
      got[i] = tx;
    end

    repeat (ClksPerBit) @(negedge clk);
    if (tx !== 1'b1) begin
      $display("FAIL: bad stop bit for %h (got %b)", b, tx);
      errors++;
    end

    if (got !== b) begin
      $display("FAIL: got %h expected %h", got, b);
      errors++;
    end

    repeat (ClksPerBit / 2) @(negedge clk);
    if (busy !== 1'b0 || tx !== 1'b1) begin
      $display("FAIL: bad idle after %h (busy=%b tx=%b)", b, busy, tx);
      errors++;
    end
  endtask

  initial begin
    #100000 $display("FAIL: timeout");
    $finish;
  end

  initial begin
    $dumpfile("build/uart_tx_tb.vcd");
    $dumpvars(0, uart_tx_tb);

    repeat (3) @(negedge clk);
    if (tx !== 1'b1 || busy !== 1'b0) begin
      $display("FAIL: reset tx=%b busy=%b", tx, busy);
      errors++;
    end
    rst_n = 1'b1;

    send_and_check(8'h00);
    send_and_check(8'hFF);
    send_and_check(8'h55);
    send_and_check(8'hAA);
    send_and_check(8'h01);
    send_and_check(8'h80);
    send_and_check("R");
    send_and_check("V");
    send_and_check("3");
    send_and_check("2");
    send_and_check("I");

    for (int i = 0; i < 100; i++) send_and_check(8'($urandom()));

    if (errors == 0) $display("PASS");
    else $display("FAIL: %0d errors", errors);
    $finish;
  end

endmodule

`default_nettype wire
