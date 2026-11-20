# LED Pattern Generator

**Status:** In progress — source and evidence upload pending.  
**Target board:** Digilent Nexys Video  
**Language / tools:** SystemVerilog / Vivado

A first practical build for exercising the FPGA workflow: RTL, simulation, pin and clock constraints, implementation and an observable LED pattern.

## Add the existing implementation

| Folder | Files to add |
| --- | --- |
| `rtl/` | Actual LED design source |
| `tb/` | Testbench |
| `constraints/` | XDC used for this build |
| `scripts/` | Build/simulation Tcl, when available |
| `results/` | Test summary and implemented timing/utilisation reports |
| `media/` | Waveform and board demonstration |

The existing implementation has not been imported or reviewed in this repository.

## Behaviour to document

- LED sequence and number of LEDs used.
- Clock frequency and cycles between LED updates.
- Reset polarity and what the LEDs do during reset.
- Whether updates use a clock enable.
- Exact FPGA part, tool version and top module.

## Verification to record

- Reset returns the design to its intended state.
- LED changes occur at the expected intervals.
- The sequence advances correctly and wraps correctly.
- Reset during operation behaves as intended.

If simulation uses a shorter divider parameter, record both the simulation and hardware settings.

## Results

See [RESULTS.md](RESULTS.md). Simulation and board demonstration status remain unrecorded here until the evidence is added.

## Reproduce

Build and simulation instructions are pending upload of the actual design and constraints.
