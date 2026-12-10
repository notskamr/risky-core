`default_nettype none

module imm_gen (
    input  logic [11:0] immediate,
    output logic [31:0] imm_ext
);
  assign imm_ext = {{20{immediate[11]}}, immediate};

endmodule
