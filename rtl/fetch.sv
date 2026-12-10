`default_nettype none

module fetch #(
    parameter PROG_FILE = "",
    parameter MEM_SIZE  = 256
) (
    input  logic        clk,          // clock signal for pc_reg
    input  logic        rst_n,        // reset for pc_reg
    output logic [31:0] instruction,  // instruction to send to decode
    output logic [31:0] pc_out        // current pc incase needed elsewhere
);

  logic [31:0] pc_next;
  assign pc_next = pc_out + 4;  // always sequential

  pc_reg progam_counter (
      .clk   (clk),
      .rst_n (rst_n),
      .pc_in (pc_next),
      .pc_out(pc_out)
  );

  instruction_mem #(
      .MEM_SIZE (MEM_SIZE),
      .PROG_FILE(PROG_FILE)
  ) imem (
      .addr    (pc_out),
      .data_out(instruction)
  );

endmodule

`default_nettype wire
