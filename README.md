# FPGA Projects
**Ahmed Abdel · SystemVerilog · Digilent Nexys Video · Vivado**

A private engineering portfolio of small, hardware-tested FPGA projects. Each build has its own RTL, constraints, verification notes, reproducibility instructions and evidence ledger. Claims distinguish what was observed on the board from calculations and work still pending.

## Project index

| Project | Status | Evidence |
| --- | --- | --- |
| [01 · LED Pattern Generator (blinker milestone)](projects/01-led-pattern-generator/) | **Single-LED blinker verified in simulation and on hardware**; multi-LED patterns still planned | [Results](projects/01-led-pattern-generator/RESULTS.md) |
| [02 · PWM LED Dimmer](projects/02-pwm-led-dimmer/) | **Fixed-duty PWM physically demonstrated**; selectable brightness still planned | [Results](projects/02-pwm-led-dimmer/RESULTS.md) |
| [03 · Reaction Time Game](projects/03-reaction-time-game/) | **RTL simulation passed** · Vivado and board checks pending | [Results](projects/03-reaction-time-game/RESULTS.md) |

## Repository layout

Each project uses `README.md` (architecture, operation and build steps), `RESULTS.md` (tested observations versus pending measurements), `rtl/` (SystemVerilog), `tb/` (testbench if available) and `constraints/` (board XDC). Future projects may also include `scripts/`, `results/` and `media/` when actual evidence files are available.

## Board and development flow

- Board: Digilent Nexys Video, Xilinx Artix-7 **xc7a200tsbg484-1**.
- Tool: Vivado 2026.1 used for the initial LED project.
- System clock: 100 MHz (10 ns input clock period).
- Development: write RTL, test, assign correct board I/O, synthesize, implement, generate bitstream, program via PROG USB-JTAG, record results.
- Do not commit generated Vivado work directories or claim timing/resource numbers without their actual reports.

## Evidence and honesty

The RTL and testbench files for projects 01 and 02 were reconstructed from the code and screenshots shared while these builds were developed. They preserve the demonstrated behaviours but are **not byte-for-byte exports from the local Vivado project**. Confirm/sync your original local sources before treating this repository commit as a formally reproduced build. The physical board demonstrations were reported by the developer; original board videos, screenshots and post-route timing/utilisation reports have not yet been uploaded.

See [CV evidence bank](docs/CV-EVIDENCE.md) and [workflow](docs/WORKFLOW.md).

## Larger builds

- [FPGA Market Engine](https://github.com/A7ma06/FPGA-market-engine) — maintained separately.
