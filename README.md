<a id="top"></a>

<p align="center">
  <img src="docs/images/banner.webp" alt="4-Bit ALU: arithmetic and logic on five breadboards" width="100%" />
</p>

<p align="center">
  <a href="https://github.com/MahmoudNagiubX/4-bit-alu/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/MahmoudNagiubX/4-bit-alu/ci.yml?branch=main&style=flat-square&label=checks&logo=githubactions&logoColor=white" alt="Check status" /></a>
  <img src="https://img.shields.io/badge/build-breadboard-4338CA?style=flat-square" alt="build: breadboard" />
  <img src="https://img.shields.io/badge/logic-74HC%20CMOS-4338CA?style=flat-square" alt="logic: 74HC CMOS" />
  <img src="https://img.shields.io/badge/simulation-Verilog-4338CA?style=flat-square" alt="simulation: Verilog" />
</p>

<p align="center">
  <a href="#overview"><b>Overview</b></a> &nbsp;•&nbsp; <a href="#features"><b>Features</b></a> &nbsp;•&nbsp; <a href="#how-it-works"><b>How it works</b></a> &nbsp;•&nbsp; <a href="#the-build"><b>The build</b></a> &nbsp;•&nbsp; <a href="#run-the-simulation"><b>Run the simulation</b></a> &nbsp;•&nbsp; <a href="#limitations"><b>Limitations</b></a>
</p>

## Overview

An arithmetic logic unit is the part of a processor that does the calculating. This one is built from separate logic chips across five breadboards, with no microcontroller and no code.

You set two 4-bit numbers and an operation on switches. The circuit works out the answer and turns it into decimal for the 7-segment displays.

<table>
  <tr>
    <td align="center" width="44%">
      <img src="docs/images/alu.webp" alt="Five joined breadboards with logic chips, red DIP switches, LEDs, a 7-segment display and a power module" width="100%" /><br />
      <sub><b>The breadboard build</b></sub>
    </td>
    <td align="center" width="56%">
      <img src="docs/images/build-may.webp" alt="Close view across the boards, with switches in front and rows of blue and red LEDs" width="100%" /><br />
      <sub><b>During wiring, May 2026</b></sub>
    </td>
  </tr>
</table>

## Features

| Feature | What it does |
| :--- | :--- |
| **Arithmetic** | Adds and subtracts, using two's complement for subtraction |
| **Logic** | AND and OR, with XOR in the full design |
| **Decimal output** | Converts results from 10 to 15 into two digits, instead of showing hex |
| **Flags** | Zero, sign, carry and borrow in the full design |
| **Simulation** | A chip-by-chip Verilog model, checked for every possible input |

## How it works

```mermaid
%%{init: {'theme':'base','themeVariables':{'primaryColor':'#e4e3fb','primaryTextColor':'#1b1f24','primaryBorderColor':'#4338ca','lineColor':'#4338ca','edgeLabelBackground':'#ffffff'}}}%%
flowchart LR
  SW[Switches: A, B, operation] --> AR[Add / subtract]
  SW --> LO[Logic]
  AR --> MX[Selector]
  LO --> MX
  MX --> BCD[Binary to decimal]
  BCD --> DS[7-segment displays]
  AR --> FL[Flags]
  MX --> FL
```

| Operation switches | Result | How |
| :---: | :--- | :--- |
| `000` | A + B | 74HC283 adder |
| `001` | A − B | Inverts B and adds 1, so the same adder does both |
| `010` | A AND B | 74HC08 |
| `011` | A OR B | 74HC32 |
| `1xx` | A XOR B | 74HC86 |

**Decimal trick.** A 7-segment decoder only understands 0 to 9. When the result is 10 or more, a second adder adds 6, which leaves the right units digit and lights a 1 in the tens place. So 14 (`1110`) becomes `1` and `4`.

Pin-by-pin tables for every chip are in the [wiring plan](docs/wiring.md).

## The build

The breadboards changed from the plan as they were wired. The simulation follows the plan.

| Part | Planned | On the breadboards |
| :--- | :--- | :--- |
| Operations | Add, subtract, AND, OR, XOR | Add, subtract, AND, OR |
| Selector | Three 74HC157 | Two 74HC153 |
| Displays | Three, one for the operation | Build notes describe two for the result; the photos show one fitted |
| Power | 5 V regulator module | HW-131 module from a 9 V adapter |

The [build log](docs/build-log.md) covers the faults found along the way, such as a display stuck on 8 and a chip fitted backwards.

## Built with

<p align="center">
  <img src="https://img.shields.io/badge/74HC%20logic-4338CA?style=for-the-badge" alt="74HC logic" />
  <img src="https://img.shields.io/badge/CD4511-4338CA?style=for-the-badge" alt="CD4511" />
  <img src="https://img.shields.io/badge/Verilog-4338CA?style=for-the-badge" alt="Verilog" />
  <img src="https://img.shields.io/badge/Icarus%20Verilog-4338CA?style=for-the-badge" alt="Icarus Verilog" />
</p>

## Run the simulation

You need [Icarus Verilog](https://steveicarus.github.io/iverilog/).

```bash
git clone https://github.com/MahmoudNagiubX/4-bit-alu.git
cd 4-bit-alu
iverilog -g2012 -o alu_tb rtl/ic74.v rtl/alu.v sim/alu_tb.v
vvp alu_tb
```

It tries all 2,048 combinations of A, B and operation, and checks the result, the flags and the digits shown:

```text
All 2048 cases passed
```

## Status

| Part | State |
| :--- | :--- |
| Design | Complete, passes all 2,048 simulated cases |
| Arithmetic and logic on the breadboards | Built; the build notes from 1 May 2026 record them as working |
| Decimal displays | Wired last; no record of a full test |
| Speed and power use | **Not measured** |

## Limitations

- **The simulation checks the logic, not the wiring.** It can't show loose wires, noise or delay.
- **Results are 4 bits.** Sums over 15 wrap around and light the carry flag.
- **There's no minus sign.** 1 − 3 shows 14, the two's complement pattern, with the borrow flag on.

---

<p align="center">
  Built by <a href="https://github.com/MahmoudNagiubX"><b>Mahmoud Nagiub</b></a>, Software Engineering student at the Egyptian Chinese University
  <br />
  <a href="https://github.com/MahmoudNagiubX">GitHub</a> &nbsp;•&nbsp; <a href="https://www.linkedin.com/in/mahmoudnagiubb/">LinkedIn</a> &nbsp;•&nbsp; <a href="#top">Back to top</a>
</p>
