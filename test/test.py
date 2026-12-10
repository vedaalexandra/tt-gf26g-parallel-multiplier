# SPDX-FileCopyrightText: © 2026 vedaalexandra
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles


@cocotb.test()
async def test_multiplier(dut):
    dut._log.info("Start")
    clock = Clock(dut.clk, 10, unit="us")
    cocotb.start_soon(clock.start())

    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 5)
    dut.rst_n.value = 1

    dut._log.info("Exhaustive test: all 256 combinations of A (ui_in[3:0]) and B (ui_in[7:4])")
    for a in range(16):
        for b in range(16):
            dut.ui_in.value = (b << 4) | a
            await ClockCycles(dut.clk, 1)
            expected = a * b
            got = int(dut.uo_out.value)
            assert got == expected, f"A={a} B={b}: expected {expected:08b}, got {got:08b}"
    dut._log.info("All 256 combinations passed")
