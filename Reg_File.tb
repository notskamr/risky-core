module regfile_tb;
  import datapath_pkg::*;
  logic clk = 0; logic RegWEn;
  reg_idx_t rs1, rs2, rd; word_t wdata, rdata1, rdata2;
  int errors = 0;

  regfile #(.INIT_FILE("tb/init.hex")) dut (.*);
  always #5 clk = ~clk;

  task automatic check(string name, word_t got, word_t exp);
    if (got !== exp) begin errors++; $display("FAIL %s: got %h exp %h", name, got, exp); end
  endtask

  task automatic write(reg_idx_t r, word_t d, bit en = 1);
    rd = r; wdata = d; RegWEn = en; @(posedge clk); #1; RegWEn = 0;
  endtask

  initial begin
    RegWEn = 0; rs1 = 0; rs2 = 0; rd = 0; wdata = 0; #1;
    // preloaded values (init.hex: x5=0xDEADBEEF, x0 line tries to set nonzero)
    rs1 = 5; rs2 = 0; #1;
    check("preload x5", rdata1, 32'hDEADBEEF);
    check("x0 ignores preload", rdata2, 0);

    // basic write/read, both ports same reg
    write(5'd10, 32'h1234_5678);
    rs1 = 10; rs2 = 10; #1;
    check("rd1 x10", rdata1, 32'h1234_5678);
    check("rd2 x10", rdata2, 32'h1234_5678);

    // RegWEn=0 must not write
    write(5'd10, 32'hFFFF_FFFF, 0);
    #1 check("no write when RegWEn=0", rdata1, 32'h1234_5678);

    // x0 write dropped
    write(5'd0, 32'hFFFF_FFFF);
    rs1 = 0; #1 check("x0 stays 0", rdata1, 0);

    // read during write: old value until edge, new after
    rs1 = 7; rd = 7; wdata = 32'hCAFE_F00D; RegWEn = 1; #1;
    check("old value before edge", rdata1, 0);
    @(posedge clk); #1; RegWEn = 0;
    check("new value after edge", rdata1, 32'hCAFE_F00D);

    // write is not level-sensitive: changing wdata between edges doesn't write
    rd = 8; wdata = 32'h1; RegWEn = 0; #2; wdata = 32'h2; #2;
    rs1 = 8; #1 check("no level write", rdata1, 0);

    // all registers independent
    for (int i = 1; i < 32; i++) write(i[4:0], 32'h100 + i);
    for (int i = 1; i < 32; i++) begin rs1 = i[4:0]; #1 check($sformatf("x%0d", i), rdata1, 32'h100 + i); end

    if (errors == 0) $display("PASS"); else $display("%0d FAILURES", errors);
    $finish;
  end
endmodule
