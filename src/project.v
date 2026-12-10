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

// Hex digit to 7-segment decoder for the Tiny Tapeout demo board.
// seg = {g,f,e,d,c,b,a}, active high (uo_out[0]=a ... uo_out[6]=g, uo_out[7]=dp)
module vedaalexandra_mul_hex_to_7seg (
    input  wire [3:0] hex,
    output reg  [6:0] seg
);
  always @(*) begin
    case (hex)
      4'h0: seg = 7'b0111111;
      4'h1: seg = 7'b0000110;
      4'h2: seg = 7'b1011011;
      4'h3: seg = 7'b1001111;
      4'h4: seg = 7'b1100110;
      4'h5: seg = 7'b1101101;
      4'h6: seg = 7'b1111101;
      4'h7: seg = 7'b0000111;
      4'h8: seg = 7'b1111111;
      4'h9: seg = 7'b1101111;
      4'hA: seg = 7'b1110111;
      4'hB: seg = 7'b1111100;
      4'hC: seg = 7'b0111001;
      4'hD: seg = 7'b1011110;
      4'hE: seg = 7'b1111001;
      default: seg = 7'b1110001;  // F
    endcase
  end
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

  // Digit select for the 7-segment display: each press of the board's CLOCK
  // button toggles between the low digit (P3..P0) and the high digit (P7..P4).
  // RESET returns to the low digit.
  reg digit_sel;
  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) digit_sel <= 1'b0;
    else        digit_sel <= ~digit_sel;
  end

  wire [6:0] seg;
  vedaalexandra_mul_hex_to_7seg dec (.hex(digit_sel ? product[7:4] : product[3:0]), .seg(seg));

  // 7-segment display: selected hex digit, decimal point on = high digit
  assign uo_out  = {digit_sel, seg};
  // Raw binary product for the RP2350 / logic analyzer on uio[7:0]
  assign uio_out = product;
  assign uio_oe  = 8'b11111111;

  wire _unused = &{ena, uio_in, 1'b0};
endmodule
