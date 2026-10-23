`default_nettype none

// 6-bit binary counter on the LEDs, ~1.6 Hz LSB at 27 MHz.
// S1 resets the count, S2 pauses it.
module blinky #(
    parameter int DIV_BITS = 24
) (
    input  wire        clk,
    input  wire  [1:0] btn_n,
    output logic [5:0] led_n
);

  logic [DIV_BITS+5:0] count;

  always_ff @(posedge clk) begin
    if (!btn_n[0]) count <= '0;
    else if (btn_n[1]) count <= count + 1'b1;
  end

  assign led_n = ~count[DIV_BITS+5:DIV_BITS];

endmodule

`default_nettype wire
