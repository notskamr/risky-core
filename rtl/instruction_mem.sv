`default_nettype none

// simple instruction memory array
module instruction_mem #(
    parameter        MEM_SIZE  = 256,  // can change number of words in imem
    parameter string PROG_FILE = ""    // hex file containing instructions
) (
    /* verilator lint_off UNUSEDSIGNAL */
    input  logic [31:0] addr,     // unused bits since we aren't using all 32-bits of space in imem
    /* verilator lint_on UNUSEDSIGNAL */
    output logic [31:0] data_out
);
  localparam int ADDR_MSB = $clog2(MEM_SIZE) + 1;  // calculate which bit is MSB, adapts to MEM_SIZE

  logic [31:0] memory[0:MEM_SIZE-1];

  initial begin
    for (int i = 0; i < MEM_SIZE; i++) begin
      memory[i] = 32'h00000013; // addi x0, x0, 0, which is basically no op so that memory has a default value
    end

    if (PROG_FILE != "") begin
      $readmemh(PROG_FILE, memory);
    end
  end

  assign data_out = memory[addr[ADDR_MSB:2]]; // addr shifted right so that it is right word instead of byte

endmodule

`default_nettype wire
