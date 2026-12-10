# SPDX-FileCopyrightText: © 2026 pe8sutd
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.triggers import Timer

# Segments lit for each hex digit, written independently of the Verilog table
GLYPHS = ["abcdef", "bc", "abdeg", "abcdg", "bcfg", "acdfg", "acdefg", "abc",
          "abcdefg", "abcdfg", "abcefg", "cdefg", "adef", "bcdeg", "adefg", "aefg"]


def expected(result):
    """Expected (uo_out, uio_out) for a signed result."""
    seg = sum(1 << "abcdefg".index(s) for s in GLYPHS[abs(result)])
    minus = result < 0
    return seg | (minus << 7), abs(result) | (minus << 4)


async def drive(dut, a, b, cin, sub):
    dut.ui_in.value = (sub << 7) | (cin << 6) | (b << 3) | a
    await Timer(1, unit="us")
    return int(dut.uo_out.value), int(dut.uio_out.value)


async def setup(dut):
    dut.ena.value = 1
    dut.clk.value = 0
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 1
    await Timer(1, unit="us")
    assert int(dut.uio_oe.value) == 0xFF


@cocotb.test()
async def test_largest_sums(dut):
    await setup(dut)
    assert await drive(dut, 7, 7, 0, 0) == (0b01111001, 14)  # a d e f g = "E"
    assert await drive(dut, 7, 7, 1, 0) == (0b01110001, 15)  # a e f g = "F"


@cocotb.test()
async def test_add(dut):
    """A + B + Cin for every input, which must cover every digit 0 to F."""
    await setup(dut)
    seen = set()
    for cin in (0, 1):
        for a in range(8):
            for b in range(8):
                got = await drive(dut, a, b, cin, 0)
                assert got == expected(a + b + cin), f"{a}+{b}+{cin}: {got}"
                seen.add(got[1])
    assert seen == set(range(16))


@cocotb.test()
async def test_subtract(dut):
    """A - B - Cin for every input, from -8 to 7."""
    await setup(dut)
    for cin in (0, 1):
        for a in range(8):
            for b in range(8):
                got = await drive(dut, a, b, cin, 1)
                assert got == expected(a - b - cin), f"{a}-{b}-{cin}: {got}"


@cocotb.test()
async def test_reset(dut):
    """The reset pin forces 0 for every input, and releasing it restores the result."""
    await setup(dut)
    dut.rst_n.value = 0
    for ui in range(256):
        assert await drive(dut, ui & 7, ui >> 3 & 7, ui >> 6 & 1, ui >> 7) == expected(0)
    dut.rst_n.value = 1
    assert await drive(dut, 7, 7, 1, 0) == expected(15)
