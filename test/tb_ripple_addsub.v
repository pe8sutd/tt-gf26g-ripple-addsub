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
  wire [7:0] uo_out, uio_out, uio_oe;
  integer i, value, errors;
  reg [7:0] want;

  tt_um_pe8sutd_ripple_addsub dut (
      .ui_in(ui_in), .uo_out(uo_out), .uio_in(8'b0), .uio_out(uio_out),
      .uio_oe(uio_oe), .ena(1'b1), .clk(1'b0), .rst_n(1'b1)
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
      14: glyph = 7'b1111001;   default: glyph = 7'bxxxxxxx;
    endcase
  endfunction

  initial begin
    errors = 0;
    for (i = 0; i < 256; i = i + 1) begin
      ui_in = i[7:0];
      #10;
      value = ui_in[6] ? 0 : ui_in[7] ? (i % 8) - ((i / 8) % 8) : (i % 8) + ((i / 8) % 8);
      want  = {value < 0, glyph(value < 0 ? -value : value)};
      if (uo_out !== want) begin
        errors = errors + 1;
        $display("FAIL ui_in=%b value=%0d got=%b want=%b", ui_in, value, uo_out, want);
      end
    end
    ui_in = 8'b00_111_111;
    #10 $display("A=7 B=7 add -> uo_out=%b (E)", uo_out);
    if (errors == 0) $display("PASS: all 256 input combinations");
    else $fatal(1, "%0d errors", errors);
    $finish;
  end
endmodule
