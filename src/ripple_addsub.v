/*
 * Copyright (c) 2026 pe8sutd
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

// 1-bit full adder
module full_adder (
    input  wire a,
    input  wire b,
    input  wire cin,
    output wire sum,
    output wire cout
);
  assign sum  = a ^ b ^ cin;
  assign cout = (a & b) | (cin & (a ^ b));
endmodule

// 3-bit ripple carry adder / subtractor
//   sub = 0 : {cout, s} = a + b + cin
//   sub = 1 : {cout, s} = a + ~b + ~cin, i.e. a - b - cin (cin is a borrow in)
//             cout = 0 means the result is negative
module ripple_addsub (
    input  wire [2:0] a,
    input  wire [2:0] b,
    input  wire       cin,
    input  wire       sub,
    output wire [2:0] s,
    output wire       cout
);
  wire [2:0] bx = b ^ {3{sub}};
  wire c0 = cin ^ sub;
  wire c1, c2;

  full_adder fa0 (.a(a[0]), .b(bx[0]), .cin(c0),  .sum(s[0]), .cout(c1));
  full_adder fa1 (.a(a[1]), .b(bx[1]), .cin(c1),  .sum(s[1]), .cout(c2));
  full_adder fa2 (.a(a[2]), .b(bx[2]), .cin(c2),  .sum(s[2]), .cout(cout));
endmodule
