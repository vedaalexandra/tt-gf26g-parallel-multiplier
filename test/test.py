# SPDX-FileCopyrightText: © 2026 vedaalexandra
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, Timer

SEG = [0b0111111, 0b0000110, 0b1011011, 0b1001111, 0b1100110, 0b1101101,
       0b1111101, 0b0000111, 0b1111111, 0b1101111, 0b1110111, 0b1111100,
       0b0111001, 0b1011110, 0b1111001, 0b1110001]


def check_display(dut, a, b):
    p = a * b
    uo = int(dut.uo_out.value)
    high = (uo >> 7) & 1                       # decimal point = high digit shown
    digit = (p >> 4) if high else (p & 0xF)
    assert (uo & 0x7F) == SEG[digit], f"A={a} B={b} {'high' if high else 'low'} digit: {uo:08b}"
    assert int(dut.uio_out.value) == p, f"A={a} B={b}: uio {int(dut.uio_out.value)} != {p}"
    assert int(dut.uio_oe.value) == 0xFF
    return high


@cocotb.test()
async def test_multiplier(dut):
    clock = Clock(dut.clk, 10, unit="us")
    cocotb.start_soon(clock.start())
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 5)
    await Timer(1, unit="us")
    assert (int(dut.uo_out.value) >> 7) == 0, "reset should select the low digit"
    dut.rst_n.value = 1

    for a in range(16):
        for b in range(16):
            dut.ui_in.value = (b << 4) | a
            # Look at both digits: one clock edge toggles the digit select
            await ClockCycles(dut.clk, 1)
            await Timer(1, unit="us")
            h1 = check_display(dut, a, b)
            await ClockCycles(dut.clk, 1)
            await Timer(1, unit="us")
            h2 = check_display(dut, a, b)
            assert h1 != h2, "CLOCK should toggle between low and high digit"
    dut._log.info("All 256 combinations passed (both digits + raw product)")
