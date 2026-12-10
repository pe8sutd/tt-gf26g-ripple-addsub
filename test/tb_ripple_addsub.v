/*
 * Copyright (c) 2026 pe8sutd
 * SPDX-License-Identifier: Apache-2.0
 *
 * Stand-alone, self-checking Verilog testbench (no cocotb needed):
 *   iverilog -g2012 -o tb.out tb_ripple_addsub.v ../src/project.v ../src/ripple_addsub.v ../src/hex7seg.v
 *   vvp tb.out
 */
`default_nettype none
`timescale 1ns / 1ps

module tb_ripple_addsub ();
  reg  [7:0] ui_in;
  reg        rst_n;
  wire [7:0] uo_out, uio_out, uio_oe;
  integer i, a, b, cin, value, mag, errors;
  reg [7:0] want_uo, want_uio;

  tt_um_pe8sutd_ripple_addsub dut (
      .ui_in(ui_in), .uo_out(uo_out), .uio_in(8'b0), .uio_out(uio_out),
      .uio_oe(uio_oe), .ena(1'b1), .clk(1'b0), .rst_n(rst_n)
  );

  function [6:0] glyph(input integer n);
    case (n)                   //  gfedcba
      0:  glyph = 7'b0111111;   1:  glyph = 7'b0000110;
      2:  glyph = 7'b1011011;   3:  glyph = 7'b1001111;
      4:  glyph = 7'b1100110;   5:  glyph = 7'b1101101;
      6:  glyph = 7'b1111101;   7:  glyph = 7'b0000111;
      8:  glyph = 7'b1111111;   9:  glyph = 7'b1101111;
      10: glyph = 7'b1110111;   11: glyph = 7'b1111100;
      12: glyph = 7'b0111001;   13: glyph = 7'b1011110;
      14: glyph = 7'b1111001;   15: glyph = 7'b1110001;
      default: glyph = 7'bxxxxxxx;
    endcase
  endfunction

  initial begin
    errors = 0;
    // Every switch setting, with reset active (i < 256) and then released
    for (i = 0; i < 512; i = i + 1) begin
      rst_n = i >= 256;
      ui_in = i[7:0];
      a     = ui_in[2:0];
      b     = ui_in[5:3];
      cin   = ui_in[6];
      #10;
      value    = !rst_n ? 0 : ui_in[7] ? a - b - cin : a + b + cin;
      mag      = value < 0 ? -value : value;
      want_uo  = {value < 0, glyph(mag)};
      want_uio = {3'b000, value < 0, mag[3:0]};
      if (uo_out !== want_uo || uio_out !== want_uio || uio_oe !== 8'hFF) begin
        errors = errors + 1;
        $display("FAIL rst_n=%b ui_in=%b value=%0d uo=%b want=%b uio=%b want=%b",
                 rst_n, ui_in, value, uo_out, want_uo, uio_out, want_uio);
      end
    end
    ui_in = 8'b00_111_111;
    #10 $display("7 + 7     -> uo_out=%b uio_out=%b (E)", uo_out, uio_out);
    ui_in = 8'b01_111_111;
    #10 $display("7 + 7 + 1 -> uo_out=%b uio_out=%b (F)", uo_out, uio_out);
    ui_in = 8'b11_111_000;
    #10 $display("0 - 7 - 1 -> uo_out=%b uio_out=%b (-8)", uo_out, uio_out);
    if (errors == 0) $display("PASS: all 256 switch settings, with and without reset");
    else $fatal(1, "%0d errors", errors);
    $finish;
  end
endmodule
