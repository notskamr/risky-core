`default_nettype none

// program counter register; sets next pc value
// assumes pc will always increment sequentially
module pc_reg (
    input  logic        clk,
    input  logic        rst_n,
    input  logic [31:0] pc_in,
    output logic [31:0] pc_out
);

  always_ff @(posedge clk, negedge rst_n) begin
    if (~rst_n) begin
      pc_out <= 32'h00000000;
    end else begin
      pc_out <= pc_in;
    end
  end

endmodule

`default_nettype wire
