## How it works

Two 3-bit numbers, A and B, go through a ripple carry adder built from three full adders. Each stage passes its carry to the next one.

- **Add** (`ui[7]` = 0): the display shows A + B, from 0 to 14, as one hexadecimal digit (10 = A, 11 = b, 12 = C, 13 = d, 14 = E).
- **Subtract** (`ui[7]` = 1): every bit of B is inverted and the first carry in is set to 1, which gives A - B in two's complement. If the result is negative, the chip negates it, shows the magnitude and lights the decimal point as a minus sign.
- **Reset** (`ui[6]` = 1, or the board's reset button): the display shows 0.

The design is fully combinational, so it does not need a clock.

## How to test

Set the input switches and read the 7-segment display.

| ui[7] mode | ui[6] reset | ui[5:3] B | ui[2:0] A | Display |
|---|---|---|---|---|
| 0 | 0 | 010 | 011 | 5 |
| 0 | 0 | 111 | 111 | E (14) |
| 1 | 0 | 010 | 111 | 5 |
| 1 | 0 | 111 | 010 | 5 with decimal point (-5) |
| any | 1 | any | any | 0 |

## External hardware

None. The design uses the input switches and the 7-segment display on the Tiny Tapeout demo board.
