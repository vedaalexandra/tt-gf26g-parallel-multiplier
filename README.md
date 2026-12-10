![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg) ![](../../workflows/test/badge.svg) ![](../../workflows/fpga/badge.svg)

# 4-bit Parallel (Array) Multiplier (Tiny Tapeout GF26g)

Multiplies two 4-bit numbers with an AND-gate and full-adder array multiplier.

- [Project documentation](docs/info.md)
- Design: [src/project.v](src/project.v) (top module `tt_um_vedaalexandra_parallel_multiplier`)
- Testbench: [test/test.py](test/test.py) (cocotb, all 256 input combinations)

Inputs: A = in3..in0, B = in7..in4. Example: A = 1111 (15), B = 1111 (15): out7..out0 = 1110 0001 (225).

Run the test locally: `cd test && make`
