# Multi-Zone Lighting Control System (FPGA)

A 4-channel combinational **Multi-Zone Lighting Control System** implemented in **Verilog HDL** on the **Vicharak Shrike Lite** FPGA board (Renesas **SLG47910V** ForgeFPGA + Raspberry Pi **RP2040**).

Developed for **CSE 2596: FPGA Programming for IoT** (Academic Session 2026–27) at the Department of Computer Science and Engineering (Internet of Things), **ITER, Siksha 'O' Anusandhan (Deemed to be University)**.

---

## Team — Section 25E1L1 | Group 11

| Name | Registration Number | Role |
| :--- | :--- | :--- |
| **Arnab Sharma** | 25E119G46 | Project Leader |
| **Akhilesh Behera** | 25E102A84 | Team Member |
| **Anshu Kumar Saw** | 25E119D44 | Team Member |

**Faculty Mentors:** Dr. Biswaranjan Swain & Dr. Anindita Chakraborty

---

## Project Overview

Building lighting is typically divided into independent zones so individual spaces can be switched without affecting adjacent areas. Rather than polling switches sequentially on a microcontroller, this project implements four parallel, zero-lag combinational hardware channels directly inside an FPGA.

### Objectives
1. Design a purely combinational 4-input, 4-output Verilog RTL module (`multi_zone_lighting`) mapping four active-low push buttons to four LED lighting zones with permanently active output enables.
2. Derive and verify the complete 16-state truth table and Boolean expressions.
3. Exhaustively simulate all 16 input combinations using a self-checking Verilog testbench.
4. Synthesize the RTL, configure GPIO pin constraints in the ForgeFPGA I/O Planner, and generate the bitstream.
5. Flash the Vicharak Shrike Lite via Thonny IDE and verify real-time independent zone switching on a breadboard prototype.

---

## System Architecture & Working Principle

**Signal Path:** `4 Push Switches (sw1–sw4, Active-Low)` -> `Shrike Lite GPIO Inputs (GPIO8–GPIO11)` -> `multi_zone_lighting RTL (led_n = ~sw_n, led_n_en = 1'b1)` -> `Shrike Lite GPIO Outputs (GPIO17, GPIO18, GPIO0, GPIO1)` -> `4 Indicator LEDs`

* **Active-Low Inputs:** Each push-button switch feeds logic `1` when released and is pulled to logic `0` when pressed.
* **Inversion Logic (NOT Gates):** Each channel passes through a bitwise NOT gate (`~`), so releasing a switch outputs `0` (LED OFF) and pressing it outputs `1` (LED ON).
* **Output Enables:** Because the ForgeFPGA requires explicit output-enable control per GPIO driver, `led1_en` through `led4_en` are tied continuously to `1'b1`.
* **Channel Independence:** Each LED depends solely on its paired switch (`sw_n ^ led_n = 1`), allowing any single or simultaneous combination of zones to operate without interference.

### Boolean Expressions
```verilog
led1 = ~sw1;   led1_en = 1'b1;
led2 = ~sw2;   led2_en = 1'b1;
led3 = ~sw3;   led3_en = 1'b1;
led4 = ~sw4;   led4_en = 1'b1;
```

### Truth Table (All 16 States)

| # | `sw1` | `sw2` | `sw3` | `sw4` | `led1` | `led2` | `led3` | `led4` |
| :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: |
| 1 | 0 | 0 | 0 | 0 | 1 | 1 | 1 | 1 |
| 2 | 0 | 0 | 0 | 1 | 1 | 1 | 1 | 0 |
| 3 | 0 | 0 | 1 | 0 | 1 | 1 | 0 | 1 |
| 4 | 0 | 0 | 1 | 1 | 1 | 1 | 0 | 0 |
| 5 | 0 | 1 | 0 | 0 | 1 | 0 | 1 | 1 |
| 6 | 0 | 1 | 0 | 1 | 1 | 0 | 1 | 0 |
| 7 | 0 | 1 | 1 | 0 | 1 | 0 | 0 | 1 |
| 8 | 0 | 1 | 1 | 1 | 1 | 0 | 0 | 0 |
| 9 | 1 | 0 | 0 | 0 | 0 | 1 | 1 | 1 |
| 10 | 1 | 0 | 0 | 1 | 0 | 1 | 1 | 0 |
| 11 | 1 | 0 | 1 | 0 | 0 | 1 | 0 | 1 |
| 12 | 1 | 0 | 1 | 1 | 0 | 1 | 0 | 0 |
| 13 | 1 | 1 | 0 | 0 | 0 | 0 | 1 | 1 |
| 14 | 1 | 1 | 0 | 1 | 0 | 0 | 1 | 0 |
| 15 | 1 | 1 | 1 | 0 | 0 | 0 | 0 | 1 |
| 16 | 1 | 1 | 1 | 1 | 0 | 0 | 0 | 0 |

---

## Hardware & Software Requirements

### Hardware Components
* **FPGA Board:** Vicharak Shrike Lite (Renesas ForgeFPGA `SLG47910V Rev BB` + `RP2040`)
* **Inputs:** 4 tactile push-button switches with 10 kΩ resistors
* **Outputs:** 4 indicator LEDs (2 green for Zones 1–2, 2 red for Zones 3–4) with 220 Ω current-limiting resistor(s)
* **Prototyping:** Solderless breadboard, jumper wires, USB-C cable

### Software & Toolchain
* **ForgeFPGA Workshop v6.56** — RTL entry, synthesis, I/O Planner pin assignment, bitstream generation
* **EDA Playground (Icarus Verilog 12.0 + EPWave)** — Exhaustive functional simulation and waveform inspection
* **Thonny IDE** — Flashing `FPGA_bitstream_MCU.bin` onto the Shrike Lite via the onboard RP2040

---

## GPIO Pin Assignments & Constraints

> **Note on Constraint Files (`.ffpga` vs `.xdc`):** `.xdc` constraint files are specific to AMD/Xilinx Vivado. Renesas **ForgeFPGA Workshop** embeds all GPIO pin assignments directly inside the master project file (`verilog_switch_led.ffpga`) via the **I/O Planner**. No clock/timing `.sdc` constraint is required because this design is purely combinational (0 flip-flops).

| Verilog Port | Direction | ForgeFPGA Function | Package Pin | Hardware Connection |
| :--- | :--- | :--- | :--- | :--- |
| `sw1` | Input | `GPIO8_IN` | PIN 23 | Push Switch 1 (Zone 1) |
| `sw2` | Input | `GPIO9_IN` | PIN 24 | Push Switch 2 (Zone 2) |
| `sw3` | Input | `GPIO10_IN` | PIN 1 | Push Switch 3 (Zone 3) |
| `sw4` | Input | `GPIO11_IN` | PIN 2 | Push Switch 4 (Zone 4) |
| `led1` | Output | `GPIO17_OUT` | PIN 8 | LED 1 — Green (Zone 1) |
| `led1_en` | Output (OE) | `GPIO17_OE` | PIN 8 | LED 1 Output Enable (`1'b1`) |
| `led2` | Output | `GPIO18_OUT` | PIN 9 | LED 2 — Green (Zone 2) |
| `led2_en` | Output (OE) | `GPIO18_OE` | PIN 9 | LED 2 Output Enable (`1'b1`) |
| `led3` | Output | `GPIO0_OUT` | PIN 13 | LED 3 — Red (Zone 3) |
| `led3_en` | Output (OE) | `GPIO0_OE` | PIN 13 | LED 3 Output Enable (`1'b1`) |
| `led4` | Output | `GPIO1_OUT` | PIN 14 | LED 4 — Red (Zone 4) |
| `led4_en` | Output (OE) | `GPIO1_OE` | PIN 14 | LED 4 Output Enable (`1'b1`) |

---

## Repository Files

| File | Description |
| :--- | :--- |
| `main.v` | Top-level synthesizable Verilog HDL module (`multi_zone_lighting`) |
| `verilog_switch_led.ffpga` | ForgeFPGA Workshop project file (target device `SLG47910V` + I/O Planner pin constraints) |
| `FPGA_bitstream_MCU.bin` | Compiled FPGA configuration bitstream ready for flashing |
| `main.py` | MicroPython script executed in Thonny IDE to flash the bitstream onto the Shrike Lite |
| `README.md` | Project documentation, pin map, synthesis results, and reproduction guide |

---

## Synthesis & Verification Results

### ForgeFPGA Resource Utilization
Both **Synthesize** and **Generate Bitstream** completed cleanly in ForgeFPGA Workshop v6.56 with zero errors.

| Resource | Utilized | Available | % Utilized |
| :--- | :---: | :---: | :---: |
| CLB LUT5s | 4 | 1120 | 0.36% |
| Flip-Flops (CLB + IOB) | 0 | 1856 | 0.00% |
| CLBs | 1 | 140 | 0.71% |
| Tiles | 1 | 1 | 100.00% |
| RTL Input Ports | 4 | — | — |
| RTL Output Ports | 8 | — | — |
| GPIOs | 8 | 19 | 42.11% |
| PLLs / OSCs / 4k BRAMs | 0 | 1 / 1 / 8 | 0.00% |

### Functional Simulation Summary
Verified in **EDA Playground** using **Icarus Verilog 12.0** (`1ns/1ps`, 10 ns per vector across `0` to `160,000 ps`) and inspected in **EPWave**:
* **Coverage:** Exhaustive — all 16 combinations (`0000` through `1111`)
* **Output Enables:** Confirmed `led1_en`–`led4_en = 4'b1111` across all 16 states
* **Result:** `Total tests : 16 | Passed : 16 | Failed : 0 | VERIFICATION SUCCESSFUL`

### Hardware Verification
On the assembled breadboard prototype, all four LEDs stay OFF in the idle state (`1111` -> `0000`), and pressing any single push button or combination of buttons immediately lights the corresponding zone LED(s) without affecting unpressed zones.

---

## How to Build & Run

### 1. Open & Rebuild in ForgeFPGA Workshop
1. Open `verilog_switch_led.ffpga` in **ForgeFPGA Workshop v6.56** targeting `SLG47910V`.
2. Confirm `main.v` (`multi_zone_lighting`) is set as the top-level module and verify pin bindings in the **I/O Planner**.
3. Click **Synthesize** and **Generate Bitstream** to regenerate `FPGA_bitstream_MCU.bin`.

### 2. Flash the Vicharak Shrike Lite
1. Disconnect USB power before wiring the 4 push switches (`GPIO8`–`GPIO11`) and 4 LEDs with series current-limiting resistance (`GPIO17`, `GPIO18`, `GPIO0`, `GPIO1`) on the breadboard.
2. Connect the Shrike Lite to your PC via USB-C and open **Thonny IDE**.
3. Upload `FPGA_bitstream_MCU.bin` and `main.py` to the board and run `main.py` to configure the FPGA.
4. Press the push buttons individually and in combinations to verify inverted multi-zone LED control.

### 3. Run Functional Simulation (Optional)
If running with a Verilog testbench (`tb_multi_zone_lighting.v`), simulate using Icarus Verilog:
```bash
iverilog -o sim.out main.v tb_multi_zone_lighting.v
vvp sim.out
gtkwave dump.vcd
```

---

## Limitations & Future Scope

* **Current Limitations:** Binary on/off switching only (no brightness dimming), no hardware switch debouncing (acceptable for indicator LEDs), and breadboard-level prototyping driving indicator LEDs rather than AC loads.
* **Future Enhancements:**
  * PWM-based per-zone brightness control.
  * A master override switch to toggle all four zones simultaneously.
  * Relay/MOSFET driver stage and custom PCB enclosure for real lighting loads.
