/*
 * Copyright (c) 2026 vedaalexandra
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

// 1-bit full adder
module vedaalexandra_mul_full_adder (
    input  wire a,
    input  wire b,
    input  wire cin,
    output wire sum,
    output wire cout
);
  assign sum  = a ^ b ^ cin;
  assign cout = (a & b) | (cin & (a ^ b));
endmodule

// 4-bit parallel (ripple carry) adder built from 4 full adders
module vedaalexandra_mul_adder4 (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       cin,
    output wire [3:0] sum,
    output wire       cout
);
  wire [4:0] c;
  assign c[0] = cin;
  genvar i;
  generate
    for (i = 0; i < 4; i = i + 1) begin : g_fa
      vedaalexandra_mul_full_adder fa (.a(a[i]), .b(b[i]), .cin(c[i]), .sum(sum[i]), .cout(c[i+1]));
    end
  endgenerate
  assign cout = c[4];
endmodule

module tt_um_vedaalexandra_parallel_multiplier (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);
  wire [3:0] a = ui_in[3:0];
  wire [3:0] b = ui_in[7:4];

  // Partial products: pp[i] = A AND b[i]
  wire [3:0] pp0 = a & {4{b[0]}};
  wire [3:0] pp1 = a & {4{b[1]}};
  wire [3:0] pp2 = a & {4{b[2]}};
  wire [3:0] pp3 = a & {4{b[3]}};

  // Row 1: pp1 + (pp0 >> 1)
  wire [3:0] s1; wire c1;
  vedaalexandra_mul_adder4 row1 (.a(pp1), .b({1'b0, pp0[3:1]}), .cin(1'b0), .sum(s1), .cout(c1));

  // Row 2: pp2 + (row1 >> 1)
  wire [3:0] s2; wire c2;
  vedaalexandra_mul_adder4 row2 (.a(pp2), .b({c1, s1[3:1]}), .cin(1'b0), .sum(s2), .cout(c2));

  // Row 3: pp3 + (row2 >> 1)
  wire [3:0] s3; wire c3;
  vedaalexandra_mul_adder4 row3 (.a(pp3), .b({c2, s2[3:1]}), .cin(1'b0), .sum(s3), .cout(c3));

  wire [7:0] product = {c3, s3, s2[0], s1[0], pp0[0]};

  assign uo_out  = product;
  assign uio_out = 8'b0;
  assign uio_oe  = 8'b0;

  wire _unused = &{ena, clk, rst_n, uio_in, 1'b0};
endmodule
