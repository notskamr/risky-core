`default_nettype none

// S1 resets, S2 steps 1 instruction
module fpga_top #(
    parameter int MEM_SIZE  = 256,
    parameter     PROG_FILE = "build/sw/core_test.hex",
    parameter int CLK_HZ    = 27_000_000,
    parameter int BAUD      = 115_200,
    parameter int DEB_BITS  = 18
) (
    input  wire        clk,
    input  wire  [1:0] btn_n,
    output logic [5:0] led_n,
    output logic       uart_tx
);

  // 3-ff sync on S1 so we can clock core once while rst_n is still 0
  logic [2:0] s1_sync;
  logic [1:0] s2_sync;
  logic       rst_n;

  always_ff @(posedge clk) begin
    s1_sync <= {s1_sync[1:0], btn_n[0]};
    s2_sync <= {s2_sync[0], btn_n[1]};
  end

  assign rst_n = s1_sync[2];

  logic [DEB_BITS-1:0] deb_cnt;
  logic s2_clean, s2_prev;
  logic step_pulse;

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      deb_cnt  <= '0;
      s2_clean <= 1'b1;
      s2_prev  <= 1'b1;
    end else begin
      s2_prev <= s2_clean;
      if (s2_sync[1] == s2_clean) begin
        deb_cnt <= '0;
      end else if (&deb_cnt) begin
        s2_clean <= s2_sync[1];
        deb_cnt  <= '0;
      end else begin
        deb_cnt <= deb_cnt + 1'b1;
      end
    end
  end

  assign step_pulse = s2_prev && !s2_clean;

  // TODO: use 27 MHz clk + en once pc_reg/decode expose en
  logic        core_clk;
  logic [31:0] pc;
  logic [31:0] alu_result;

  core #(
      .MEM_SIZE (MEM_SIZE),
      .PROG_FILE(PROG_FILE)
  ) u_core (
      .clk       (core_clk),
      .rst_n     (rst_n),
      .pc        (pc),
      .alu_result(alu_result)
  );

  logic [31:0] pc_shift, alu_shift;
  logic [5:0] led_val;
  logic [3:0] pc_nib, alu_nib;
  logic       printing;
  logic [4:0] char_idx;
  logic       tx_valid;
  logic       tx_busy;
  logic [7:0] tx_byte;

  assign led_n   = ~led_val;
  assign pc_nib  = pc_shift[31:28];
  assign alu_nib = alu_shift[31:28];

  function automatic logic [7:0] hex_char(input logic [3:0] n);
    if (n < 4'd10) return 8'h30 + {4'd0, n};
    else return 8'h41 + {4'd0, n - 4'd10};
  endfunction

  always_comb begin
    case (char_idx)
      5'd0:    tx_byte = "P";
      5'd1:    tx_byte = "C";
      5'd2:    tx_byte = "=";
      5'd3, 5'd4, 5'd5, 5'd6, 5'd7, 5'd8, 5'd9, 5'd10: tx_byte = hex_char(pc_nib);
      5'd11:   tx_byte = " ";
      5'd12:   tx_byte = "A";
      5'd13:   tx_byte = "L";
      5'd14:   tx_byte = "U";
      5'd15:   tx_byte = "=";
      5'd16, 5'd17, 5'd18, 5'd19, 5'd20, 5'd21, 5'd22, 5'd23: tx_byte = hex_char(alu_nib);
      5'd24:   tx_byte = 8'h0D;
      5'd25:   tx_byte = 8'h0A;
      default: tx_byte = " ";
    endcase
  end

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      core_clk  <= (s1_sync[1:0] == 2'b01);
      pc_shift  <= 32'd0;
      alu_shift <= 32'd0;
      led_val   <= 6'd0;
      printing  <= 1'b0;
      char_idx  <= 5'd0;
      tx_valid  <= 1'b0;
    end else begin
      core_clk <= 1'b0;

      if (tx_valid) begin
        tx_valid <= 1'b0;
        if (char_idx >= 5'd3 && char_idx <= 5'd10) pc_shift <= {pc_shift[27:0], 4'd0};
        if (char_idx >= 5'd16 && char_idx <= 5'd23) alu_shift <= {alu_shift[27:0], 4'd0};
        if (char_idx == 5'd25) printing <= 1'b0;
        else char_idx <= char_idx + 5'd1;
      end else if (printing && !tx_busy) begin
        tx_valid <= 1'b1;
      end else if (step_pulse && !printing && !tx_busy && !core_clk) begin
        pc_shift  <= pc;
        alu_shift <= alu_result;
        led_val   <= alu_result[5:0];
        core_clk  <= 1'b1;
        printing  <= 1'b1;
        char_idx  <= 5'd0;
      end
    end
  end

  uart_tx #(
      .CLK_HZ(CLK_HZ),
      .BAUD  (BAUD)
  ) u_uart (
      .clk  (clk),
      .rst_n(rst_n),
      .data (tx_byte),
      .valid(tx_valid),
      .tx   (uart_tx),
      .busy (tx_busy)
  );

endmodule

`default_nettype wire
