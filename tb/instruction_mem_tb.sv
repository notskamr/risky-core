`default_nettype none

module instruction_mem_tb;

    logic [31:0] addr, data_out;
    int errors = 0;

    instruction_mem DUT (
        .addr(addr),
        .data_out(data_out)
    );

    