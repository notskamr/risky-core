`default_nettype none

module uart_tx #(
    parameter int CLK_HZ = 27_000_000,
    parameter int BAUD   = 115_200
) (
    input  wire        clk,
    input  wire        rst_n,
    input  wire  [7:0] data,
    input  wire        valid,
    output logic       tx,
    output logic       busy
);

  localparam int ClksPerBit = CLK_HZ / BAUD;
  localparam int CntWidth   = $clog2(ClksPerBit);

  logic [CntWidth-1:0] clk_cnt;
  logic [         3:0] bit_idx;
  logic [         9:0] shift;

  // shift resets to all 1s so tx stays high with no glitches
  assign tx = shift[0];

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      clk_cnt <= '0;
      bit_idx <= '0;
      shift   <= 10'h3FF;
      busy    <= 1'b0;
    end else if (!busy) begin
      if (valid) begin
        shift   <= {1'b1, data, 1'b0};
        clk_cnt <= '0;
        bit_idx <= 4'd9;
        busy    <= 1'b1;
      end
    end else begin
      if (clk_cnt == CntWidth'(ClksPerBit - 1)) begin
        clk_cnt <= '0;
        shift   <= {1'b1, shift[9:1]};
        if (bit_idx == 4'd0) busy <= 1'b0;
        else bit_idx <= bit_idx - 4'd1;
      end else begin
        clk_cnt <= clk_cnt + 1'b1;
      end
    end
  end

endmodule

`default_nettype wire
