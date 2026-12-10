![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg) ![](../../workflows/test/badge.svg)

# 3-bit Ripple Carry Adder/Subtractor

A Tiny Tapeout GF 26g project in Verilog. It adds or subtracts two 3-bit numbers with a carry in, and shows the result (0 to F) on the demo board's 7-segment display and in binary on the `uio` pins.

- [Project documentation](docs/info.md)
- Design: [`src/project.v`](src/project.v), [`src/ripple_addsub.v`](src/ripple_addsub.v), [`src/hex7seg.v`](src/hex7seg.v)
- Testbenches: [`test/test.py`](test/test.py) (cocotb, run by GitHub Actions) and [`test/tb_ripple_addsub.v`](test/tb_ripple_addsub.v) (plain Verilog)

Based on the [Tiny Tapeout GF Verilog template](https://github.com/TinyTapeout/ttgf-verilog-template).
