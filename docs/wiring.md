# Wiring plan

This is the planned five-board circuit, and the one the [Verilog model](../rtl/alu.v) follows. The finished breadboards differ in places, listed under [The build](../README.md#the-build).

> [!WARNING]
> Only the 5 V regulator takes 9 V. Connecting 9 V to any chip or display will destroy it.

## Boards

| Board | Job | Parts |
| :--- | :--- | :--- |
| 1 | Switches and power | 8-way and 4-way DIP switches, 10 kΩ pull-downs, 5 V module |
| 2 | Add and subtract | 74HC86, 74HC283 |
| 3 | Logic | 74HC08, 74HC32, 74HC86 |
| 4 | Selector | 74HC157 × 3 |
| 5 | Displays and flags | 74HC283, CD4511 × 3, 7-segment × 3, spare gates |

Give every chip a 0.1 µF capacitor between its power pins, and join the 5 V and ground rails of all five boards.

## Quad gates: 74HC08, 74HC32, 74HC86

Pin 14 is 5 V and pin 7 is ground on all three.

| Gate | Inputs | Output |
| :--- | :--- | :--- |
| 1 | 1, 2 | 3 |
| 2 | 4, 5 | 6 |
| 3 | 9, 10 | 8 |
| 4 | 12, 13 | 11 |

On board 3, gate 1 takes A0 and B0, gate 2 takes A1 and B1, and so on. On board 2, each 74HC86 gate takes one B bit and OP0.

## Adder: 74HC283

| Pin | Board 2, add and subtract | Board 5, decimal correction |
| :--- | :--- | :--- |
| 5, 3, 14, 12 | A0 to A3 | Result bits 0 to 3 |
| 6, 2, 15, 11 | B0 to B3, after the 74HC86 | Ground, TENS, TENS, ground |
| 7 | OP0 | Ground |
| 4, 1, 13, 10 | Arithmetic result bits 0 to 3 | Units digit bits 0 to 3 |
| 9 | Carry out | Not used |
| 16 / 8 | 5 V / ground | 5 V / ground |

`TENS = R3 AND (R2 OR R1)`, which is 1 when the result is 10 or more.

## Selector: 74HC157

| Pin | Function |
| :--- | :--- |
| 1 | Select |
| 2, 5, 11, 14 | Input A bits 0 to 3 |
| 3, 6, 10, 13 | Input B bits 0 to 3 |
| 4, 7, 9, 12 | Output bits 0 to 3 |
| 15 | Enable, always to ground |
| 16 / 8 | 5 V / ground |

| Chip | Select | When 0 | When 1 |
| :--- | :--- | :--- | :--- |
| 1 | OP0 | AND | OR |
| 2 | OP1 | Arithmetic | Output of chip 1 |
| 3 | OP2 | Output of chip 2 | XOR |

## Display decoder: CD4511

For common-cathode displays only.

| Pin | Connect to |
| :--- | :--- |
| 7, 1, 2, 6 | Input bits 0 to 3 |
| 3, 4 | 5 V (lamp test and blanking off) |
| 5 | Ground (latch open) |
| 13, 12, 11, 10, 9, 15, 14 | Segments a to g, each through 220 Ω |
| 16 / 8 | 5 V / ground |

## Flags

| Flag | On when |
| :--- | :--- |
| Zero | No result bit is set |
| Sign | Result bit 3 |
| Carry | Carry out, during addition |
| Borrow | No carry out, during subtraction |

## Build order

Test each step before starting the next.

1. Check for 5 V on every board, before fitting any chip.
2. Check that each switch gives 0 V when off and 5 V when on.
3. Add and subtract: 3 + 2 = 5, 3 − 2 = 1.
4. Logic: with A = 1100 and B = 1010, AND is 1000, OR is 1110 and XOR is 0110.
5. Selector, then displays, then flags.
