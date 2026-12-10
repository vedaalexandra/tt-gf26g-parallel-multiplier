## How it works

An array multiplier: 16 AND gates form the partial products A AND b[i], and three rows of 4-bit
parallel adders (12 full adders) add them, each row shifted one place. The whole 8-bit product
P = A x B (0 to 225) is computed combinationally.

The product has two hex digits but the demo board has one 7-segment display, so a flip-flop selects
which digit is shown. Each rising edge of the project clock (the CLOCK button on the demo board)
toggles between the low digit P[3:0] and the high digit P[7:4]. The decimal point is lit while the
high digit is shown. RESET returns to the low digit.

The full 8-bit product is also available on the bidirectional pins uio[7:0].

| Signal | Pins |
|--------|------|
| A (A3..A0) | in3..in0 |
| B (B3..B0) | in7..in4 |
| 7-segment display | out0..out6 = segments a..g, out7 = decimal point (high digit) |
| Raw product P7..P0 | uio7..uio0 (outputs) |
| Digit select | clk (CLOCK button), rst_n (RESET button) |

## How to test

Select the project in Tiny Tapeout Commander with the clock stopped (manual clocking), set A with
in0-in3 and B with in4-in7. The display shows the low hex digit; press CLOCK to see the high digit
(decimal point on), press again to go back.

| A | B | Product | Low digit | High digit |
|---|---|---------|-----------|------------|
| 1111 (15) | 1111 (15) | 225 = 0xE1 | `1` | `E.` |
| 0111 (7) | 0011 (3) | 21 = 0x15 | `5` | `1.` |
| 1100 (12) | 0101 (5) | 60 = 0x3C | `C` | `3.` |

If the RP2350 clocks the project continuously, both digits alternate quickly and look overlaid;
stop the clock or read the full product from uio[7:0] instead.

## External hardware

None. Uses the DIP switches, CLOCK/RESET buttons and 7-segment display on the Tiny Tapeout demo board.
