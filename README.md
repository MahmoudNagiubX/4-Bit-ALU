<a id="top"></a>

<p align="center">
  <img src="docs/images/banner.webp" alt="4-Bit ALU: a calculator core built from separate logic chips" width="100%" />
</p>

<p align="center">
  <a href="https://github.com/MahmoudNagiubX/4-bit-alu/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/MahmoudNagiubX/4-bit-alu/ci.yml?branch=main&style=flat-square&label=checks&logo=githubactions&logoColor=white" alt="Check status" /></a>
  <img src="https://img.shields.io/badge/chips-74HC%20series-4338CA?style=flat-square" alt="Chips: 74HC series" />
  <img src="https://img.shields.io/badge/model-Verilog-4338CA?style=flat-square" alt="Model: Verilog" />
  <img src="https://img.shields.io/badge/simulated-2%2C048%20of%202%2C048-4338CA?style=flat-square" alt="2,048 of 2,048 cases simulated" />
</p>

<p align="center">
  <a href="#the-build">The build</a> &nbsp;·&nbsp; <a href="#how-it-works">How it works</a> &nbsp;·&nbsp; <a href="#run-the-simulation">Simulation</a> &nbsp;·&nbsp; <a href="#status">Status</a>
</p>

The arithmetic logic unit is the part of a processor that does the calculating. This one is wired by hand from separate logic chips on five breadboards, with no microcontroller and no code.

You set two 4-bit numbers and an operation on the red switches. The circuit works out the answer and shows it in decimal.

<p align="center">
  <img src="docs/images/operations.webp" alt="What the displays show for 9 and 5: add 14, subtract 4, AND 1, OR 13, XOR 12" width="100%" /><br />
  <sub>The five operations on 9 and 5</sub>
</p>

## The build

<table>
  <tr>
    <td align="center" valign="top" width="46%">
      <img src="docs/images/alu.webp" alt="The whole circuit: five joined breadboards full of coloured wires, chips, LEDs and switches" width="100%" /><br />
      <sub><b>The finished wiring</b></sub>
    </td>
    <td align="center" valign="top" width="54%">
      <img src="docs/images/build-may.webp" alt="The boards on a desk with red switches, blue and red LEDs and a 7-segment display" width="100%" /><br />
      <sub><b>On the desk, May 2026</b></sub>
    </td>
  </tr>
</table>

It is all wired by hand. The [build log](docs/build-log.md) covers the faults found on the way, such as a display stuck on 8 and a chip fitted backwards.

The breadboards changed from the plan as they were wired:

| | Planned | On the breadboards |
| :--- | :--- | :--- |
| **Operations** | Add, subtract, AND, OR, XOR | Add, subtract, AND, OR |
| **Selector** | Three 74HC157 | Two 74HC153 |
| **Displays** | Three, one for the operation | Notes describe two for the result; the photos show one |
| **Power** | 5 V regulator module | HW-131 module from a 9 V adapter |

## How it works

<p align="center">
  <img src="docs/images/datapath.webp" alt="9 plus 5 moving through the circuit: adder, selector, binary to decimal, then 14 on the displays" width="100%" /><br />
  <sub>The full design working out 9 + 5</sub>
</p>

| Switches | Answer | Chips |
| :---: | :--- | :--- |
| `000` | A + B | 74HC283 adder |
| `001` | A − B | The same adder, with B inverted by a 74HC86 and 1 added |
| `010` | A AND B | 74HC08 |
| `011` | A OR B | 74HC32 |
| `1xx` | A XOR B | 74HC86 |

**Why add 6?** A display chip only understands 0 to 9. For answers of 10 or more, a second adder adds 6, which leaves the right units digit and lights a 1 in front of it.

Pin-by-pin tables for every chip are in the [wiring plan](docs/wiring.md).

## Run the simulation

The Verilog model copies the planned circuit chip by chip. You need [Icarus Verilog](https://steveicarus.github.io/iverilog/).

```bash
git clone https://github.com/MahmoudNagiubX/4-bit-alu.git
cd 4-bit-alu
iverilog -g2012 -o alu_tb rtl/ic74.v rtl/alu.v sim/alu_tb.v
vvp alu_tb
```

It tries every combination of A, B and operation, and checks the answer, the flags and the digits shown:

```text
All 2048 cases passed
```

## Status

| | |
| :--- | :--- |
| **Design** | Complete, passes all 2,048 simulated cases |
| **Breadboards** | Built; the notes from 1 May 2026 record arithmetic and logic as working |
| **Displays** | Wired last; no record of a full test |
| **Not measured** | Speed and power use |

- **The simulation checks the logic, not the wiring.** It can't show loose wires, noise or delay.
- **Answers are 4 bits.** Sums over 15 wrap around and light the carry flag.
- **There's no minus sign.** 1 − 3 shows 14, with the borrow flag on.

---

<p align="center">
  Built by <a href="https://github.com/MahmoudNagiubX"><b>Mahmoud Nagiub</b></a>, Software Engineering student at the Egyptian Chinese University
  <br />
  <a href="https://github.com/MahmoudNagiubX">GitHub</a> &nbsp;·&nbsp; <a href="https://www.linkedin.com/in/mahmoudnagiubb/">LinkedIn</a> &nbsp;·&nbsp; <a href="#top">Back to top</a>
</p>
