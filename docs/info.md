## How it works

Two 3-bit numbers, A and B (0 to 7 each), and a carry in go through a ripple carry adder built from three full adders. Each stage passes its carry to the next one.

- **Add** (`ui[7]` = 0): the result is A + B + Cin, from 0 to 15. The display shows it as one hexadecimal digit (10 = A, 11 = b, 12 = C, 13 = d, 14 = E, 15 = F).
- **Subtract** (`ui[7]` = 1): the result is A - B - Cin, from -8 to 7, so the carry in acts as a borrow in. The chip inverts B and the carry in to get this in two's complement. If the result is negative, it shows the magnitude and lights the decimal point as a minus sign.
- **Reset** (`rst_n` low, the board's reset button): the result is 0.

The same result is available in binary on the bidirectional pins, which are all outputs: `uio[3:0]` is the 4-bit result (`uio[0]` is the least significant bit), `uio[4]` is 1 when the result is negative, and `uio[7:5]` are always 0.

The design is fully combinational, so it does not need a clock.

## How to test

Set the input switches, then read the 7-segment display or the `uio` pins.

| ui[7] mode | ui[6] Cin | ui[5:3] B | ui[2:0] A | Display | uio[7:0] |
|---|---|---|---|---|---|
| 0 | 0 | 010 | 011 | 5 | 00000101 |
| 0 | 0 | 111 | 111 | E (14) | 00001110 |
| 0 | 1 | 111 | 111 | F (15) | 00001111 |
| 1 | 0 | 010 | 111 | 5 | 00000101 |
| 1 | 0 | 111 | 010 | 5 with decimal point (-5) | 00010101 |
| 1 | 1 | 111 | 000 | 8 with decimal point (-8) | 00011000 |

Hold the reset button: the display shows 0 and all `uio` pins are 0.

## External hardware

None. The design uses the input switches and the 7-segment display on the Tiny Tapeout demo board. LEDs or a logic analyser on the `uio` pins are optional.
