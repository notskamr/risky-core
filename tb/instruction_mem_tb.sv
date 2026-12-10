`default_nettype none

module instruction_mem_tb;

  logic [31:0] data_out0, data_out1;
  logic [31:0] addr = '0;
  int          errors = 0;

  instruction_mem #(
      .MEM_SIZE(16)
  ) DUT0 (
      .addr    (addr),
      .data_out(data_out0)
  );

  instruction_mem #(
      .MEM_SIZE (16),
      .PROG_FILE("build/sw/imem_test.hex")  // use assembled imem_test.s
  ) DUT1 (
      .addr    (addr),
      .data_out(data_out1)
  );

  task automatic check(input logic [31:0] expected, input logic [31:0] data_out, input string want);
    if (data_out !== expected) begin
      $display("FAIL: %s data_out=%h expected=%h", want, data_out, expected);
      errors++;
    end
  endtask

  initial begin
    $dumpfile("build/instruction_mem_tb.vcd");
    $dumpvars(0, instruction_mem_tb);

    // check empty imem
    for (addr = 0; addr < 64; addr += 4) begin
      #1;
      check(32'h00000013, data_out0, "check empty imem");
    end

    // check values from imem_test.s
    // check that bytes 0, 1, 2, 3 and refer to same word
    for (addr = 0; addr < 4; addr++) begin
      #1;
      check(32'h01234567, data_out1, "counting up 1st half");
    end

    #1;
    check(32'h89abcdef, data_out1, "counting up 2nd half");

    addr = 8;
    #1;
    check(32'hffffffff, data_out1, "max value");

    addr = 12;
    #1;
    check(32'h00000000, data_out1, "min value");

    addr = 16;
    #1;
    check(32'hAAAAAAAA, data_out1, "alternating bits");

    addr = 20;
    #1;
    check(32'h00200513, data_out1, "example op");

    // rest should be no op
    for (addr = 24; addr < 64; addr += 4) begin
      #1;
      check(32'h00000013, data_out1, "check no op");
    end

    if (errors == 0) $display("PASS");
    else $display("FAIL: %0d errors", errors);
    $finish;
  end

endmodule

`default_nettype wire
