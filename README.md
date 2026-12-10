![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg) ![](../../workflows/test/badge.svg) ![](../../workflows/fpga/badge.svg)

# 4-bit Parallel (Array) Multiplier (Tiny Tapeout GF26g)

Multiplies two 4-bit numbers with an AND-gate and full-adder array multiplier.

- [Project documentation](docs/info.md)
- Design: [src/project.v](src/project.v) (top module `tt_um_vedaalexandra_parallel_multiplier`)
- Testbench: [test/test.py](test/test.py) (cocotb, all 256 input combinations)

Inputs: A = in3..in0, B = in7..in4. Output: product in hex on the 7-segment display (CLOCK button toggles low/high digit), raw product on uio[7:0].

Run the test locally: `cd test && make`
