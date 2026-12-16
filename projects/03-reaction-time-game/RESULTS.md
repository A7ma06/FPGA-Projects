# Verification · Reaction time game

**16 December 2026** · Verilator 5.054, cocotb 2.0.1 and Python 3.12. The evidence below comes from the included tests against the final SystemVerilog sources.

| Test | Evidence | Outcome |
| --- | --- | --- |
| Bounce, held inputs and false start | Reject 19-cycle pulses with the accelerated 20-cycle filter. Hold start, hold hit at start and hit during the wait. | Pass |
| Reset | Interrupt both waiting and cue and start again. | Pass |
| Timed rounds | 13 rounds including 100, 237, 999, 1000 and 2499 ms. Seed 42 controls the other eight targets and restart spacing. Read both score pages twice. | Pass |
| Timeout | Reject a brief hit, check that the cue is still lit one clock before 2500 ms, then check timeout and replay. | Pass |
| Default divider | C++ pin-level test with 100,000 clocks per millisecond. Cue after 225,800,000 clocks. Hit accepted after 23,700,000 more. LED pages 23 and 7 give exactly 237 ms. | Pass |

[Simulation output](results/simulation.txt) contains the summary and actual waits. The accelerated test covers the game rules. The separate full-divider run checks one round at production counter widths. The test schedules the raw button edge ahead of the target to include synchronizer and debounce latency.

The score implementation was revised from division and remainder to two decimal counters. After this change both simulations passed again. Verilator lint passed with two intentional exceptions for unused button outputs and FPGA configuration initialisation of the reset pipeline. Yosys 0.72 completed a 7-series structural check up to LUT mapping with zero problems.

```sh
verilator --lint-only -Wall -Wno-PINCONNECTEMPTY -Wno-PROCASSINIT --top-module reaction_game rtl/*.sv
yosys -p 'read_verilog -sv rtl/*.sv; synth_xilinx -family xc7 -top reaction_game -run :map_luts; check -assert; stat'
```

## Pending evidence

- Vivado build, device utilisation, routing, timing and bitstream generation.
- Nexys Video input polarity, score readout, timing comparison, false start and timeout demonstration.
- Icarus compatibility on the Windows setup. Verification here used Verilator.
