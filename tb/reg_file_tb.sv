`default_nettype none

module reg_file_tb;
  logic clk = 0;
  logic RegWEn;
  logic [4:0] rs1, rs2, rd;
  logic [31:0] wdata, rdata1, rdata2;
  int errors = 0;

  reg_file dut (.*);

  always #5 clk = ~clk;

  task automatic check(string name, logic [31:0] got, logic [31:0] exp);
    if (got !== exp) begin
      errors++;
      $display("FAIL %s: got %h exp %h", name, got, exp);
    end
  endtask

  task automatic write(logic [4:0] r, logic [31:0] d, bit en = 1);
    rd     = r;
    wdata  = d;
    RegWEn = en;
    @(posedge clk);
    #1;
    RegWEn = 0;
  endtask

  initial begin
    RegWEn = 0;
    rs1    = 0;
    rs2    = 0;
    rd     = 0;
    wdata  = 0;
    #1;

    // verify that registers init to 0
    for (int i = 0; i < 32; i++) begin
      rs1 = i[4:0];
      #1;
      check("starting at 0", rdata1, 32'h0);
    end

    // basic write/read, both ports same reg
    write(5'd10, 32'h1234_5678);
    rs1 = 10;
    rs2 = 10;
    #1;
    check("rd1 x10", rdata1, 32'h1234_5678);
    check("rd2 x10", rdata2, 32'h1234_5678);

    // RegWEn=0 must not write
    write(5'd10, 32'hFFFF_FFFF, 0);
    #1 check("no write when RegWEn=0", rdata1, 32'h1234_5678);

    // x0 write dropped
    write(5'd0, 32'hFFFF_FFFF);
    rs1 = 0;
    #1 check("x0 stays 0", rdata1, 32'h0);

    // read during write: old value until edge, new after
    rs1    = 7;
    rd     = 7;
    wdata  = 32'hCAFE_F00D;
    RegWEn = 1;
    #1;
    check("old value before edge", rdata1, 0);
    @(posedge clk);
    #1;
    RegWEn = 0;
    check("new value after edge", rdata1, 32'hCAFE_F00D);

    // write is not level-sensitive: changing wdata between edges doesn't write
    rd     = 8;
    wdata  = 32'h1;
    RegWEn = 0;
    #2;
    wdata = 32'h2;
    #2;
    rs1 = 8;
    #1 check("no level write", rdata1, 0);

    // all registers independent
    for (int i = 1; i < 32; i++) write(i[4:0], 32'h100 + i);
    for (int i = 1; i < 32; i++) begin
      rs1 = i[4:0];
      #1 check($sformatf("x%0d", i), rdata1, 32'h100 + i);
    end

    if (errors == 0) $display("PASS");
    else $display("FAIL: %0d errors", errors);
    $finish;
  end
endmodule

`default_nettype wire
