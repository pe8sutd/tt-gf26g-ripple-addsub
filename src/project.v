/*
 * Copyright (c) 2026 pe8sutd
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

// 3-bit ripple carry adder / subtractor with 7-segment display.
// Fully combinational: no clock is needed.
module tt_um_pe8sutd_ripple_addsub (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);

  wire [2:0] a     = ui_in[2:0];
  wire [2:0] b     = ui_in[5:3];
  wire       reset = ui_in[6] | ~rst_n;  // in6 switch, or the board's reset button
  wire       sub   = ui_in[7];           // 0 = A + B, 1 = A - B

  wire [2:0] s;
  wire       cout;
  ripple_addsub addsub (.a(a), .b(b), .sub(sub), .s(s), .cout(cout));

  // A subtraction with no carry out is negative: negate it (invert and add 1,
  // rippled through three more full adders) so the display shows |A - B|.
  wire       neg = sub & ~cout;
  wire [2:0] sx  = s ^ {3{neg}};
  wire [2:0] mag;
  wire n1, n2, n3;
  full_adder ng0 (.a(sx[0]), .b(1'b0), .cin(neg), .sum(mag[0]), .cout(n1));
  full_adder ng1 (.a(sx[1]), .b(1'b0), .cin(n1),  .sum(mag[1]), .cout(n2));
  full_adder ng2 (.a(sx[2]), .b(1'b0), .cin(n2),  .sum(mag[2]), .cout(n3));

  // The carry is the 4th result bit for addition only. Reset forces 0.
  wire [3:0] digit = {cout & ~sub, mag} & {4{~reset}};

  hex7seg display (.digit(digit), .seg(uo_out[6:0]));
  assign uo_out[7] = neg & ~reset;  // decimal point = minus sign

  assign uio_out = 8'b0;
  assign uio_oe  = 8'b0;

  // List all unused inputs to prevent warnings
  wire _unused = &{ena, clk, uio_in, n3, 1'b0};

endmodule
