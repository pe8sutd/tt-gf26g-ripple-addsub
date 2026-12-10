# SPDX-FileCopyrightText: © 2026 pe8sutd
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.triggers import Timer

# Segments lit for each hex digit, written independently of the Verilog table
GLYPHS = ["abcdef", "bc", "abdeg", "abcdg", "bcfg", "acdfg", "acdefg", "abc",
          "abcdefg", "abcdfg", "abcefg", "cdefg", "adef", "bcdeg", "adefg", "aefg"]


def expected(a, b, sub, reset):
    result = 0 if reset else (a - b if sub else a + b)
    seg = sum(1 << "abcdefg".index(s) for s in GLYPHS[abs(result)])
    return seg | (0x80 if result < 0 else 0)


async def drive(dut, a, b, sub, reset):
    dut.ui_in.value = (sub << 7) | (reset << 6) | (b << 3) | a
    await Timer(1, unit="us")
    return int(dut.uo_out.value)


async def setup(dut):
    dut.ena.value = 1
    dut.clk.value = 0
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 1
    await Timer(1, unit="us")


@cocotb.test()
async def test_seven_plus_seven_shows_E(dut):
    await setup(dut)
    assert await drive(dut, 7, 7, 0, 0) == 0b01111001  # a d e f g = "E"


@cocotb.test()
async def test_all_switch_settings(dut):
    """Every one of the 256 input combinations."""
    await setup(dut)
    for sub in (0, 1):
        for reset in (0, 1):
            for a in range(8):
                for b in range(8):
                    got = await drive(dut, a, b, sub, reset)
                    want = expected(a, b, sub, reset)
                    assert got == want, f"{a=} {b=} {sub=} {reset=}: {got:08b} != {want:08b}"
    assert int(dut.uio_oe.value) == 0
    assert int(dut.uio_out.value) == 0


@cocotb.test()
async def test_board_reset_button(dut):
    await setup(dut)
    dut.rst_n.value = 0
    assert await drive(dut, 7, 7, 0, 0) == expected(0, 0, 0, 1)
    assert await drive(dut, 1, 7, 1, 0) == expected(0, 0, 0, 1)
    dut.rst_n.value = 1
    assert await drive(dut, 7, 7, 0, 0) == expected(7, 7, 0, 0)
