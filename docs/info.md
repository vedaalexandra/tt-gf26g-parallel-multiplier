## How it works

An array multiplier: 16 AND gates form the partial products A AND b[i], and three rows of
4-bit parallel adders (12 full adders) add them, each row shifted one place. All partial
products are formed at once, so the whole product is computed combinationally (in parallel).
The 8-bit product P = A x B (0 to 225) appears on out0-out7.

| Signal | Pins |
|--------|------|
| A (A3..A0) | in3..in0 |
| B (B3..B0) | in7..in4 |
| Result | see the pinout table |

## How to test

Set A with switches in0-in3 and B with in4-in7, then read the outputs in binary
(LEDs or a logic analyzer). Example: A = 1111 (15), B = 1111 (15): out7..out0 = 1110 0001 (225).

## External hardware

None. Uses the DIP switches on the Tiny Tapeout demo board; read the outputs as binary.
