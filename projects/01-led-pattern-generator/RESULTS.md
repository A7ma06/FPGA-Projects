# Project 01 — Evidence and Results

**Milestone:** Single-LED blinker functioning; full eight-LED pattern generator not yet implemented.

| Category | Configuration | Result / evidence status |
| --- | --- | --- |
| Clock | Nexys Video oscillator 100 MHz, 10 ns period | Board specification / constrained |
| Hardware toggle interval | 50,000,000 clock cycles | **0.5 s expected** by calculation; no physical instrument measurement |
| Full blink frequency | ON/OFF cycle | **1 Hz expected** by calculation |
| Simulation | XSim, `TOGGLE_CYCLES=10`, `clk` period 10 ns | Observed LED high at 105 ns, low at 205 ns |
| Simulation termination | 210 ns | `Test completed` and `$finish` reported, no visible failures |
| Physical programming | Nexys Video, PROG USB-JTAG | Developer confirmed programming and blinking LED0 |
| Reset | SW0 active-high | Designed to force LED0 low; detailed board reset test not independently documented |
| Timing WNS/TNS | Post-route | Not recorded; successful bitstream generation only |
| LUT/FF/BRAM/DSP | Post-route | Not recorded |
| Waveform screenshot / board video | Local screenshots | Seen in development conversation; not uploaded to GitHub |

**Scope note:** The simulation screenshot belongs to the locally developed design. The repository RTL/TB files are reconstructed to match that behaviour; no new CI, simulation or Vivado implementation run has been performed for these committed files.

**Bug fixed during development:** Testbench initially lacked the right source-set/top configuration and attempted to change a parameter at runtime. Parameter override at instantiation and Simulation Sources configuration resolved the build and allowed a passing waveform.
