# 03 · Reaction time game

A two-button reflex game on the Digilent Nexys Video. Wait for the cue, press the centre button and read the elapsed milliseconds from the eight LEDs. Includes early-press detection, a timeout and immediate replay.

**Status** · [RTL simulation passed](RESULTS.md). Vivado implementation and the physical board demonstration remain open.

## Play on the board

1. Connect a powered Nexys Video via its PROG USB port. Disconnect other programming targets. Open a Vivado command prompt in this folder with the Artix-7 device files installed.
2. Run `play.bat` on Windows. It builds the design and replaces the current volatile FPGA configuration via JTAG. It leaves flash unchanged. For build only, use `vivado -mode batch -source scripts/build.tcl`.
3. Set SW0 low. Tap **BTNL** to start. The LEDs go dark for 1.000–3.047 seconds. Press **BTNC** as soon as all eight LEDs light. Tap BTNL again to replay. **BTNU** resets the game.
4. Read LED7 through LED0 as an unsigned binary number, with LED0 worth 1. Multiply the value with SW0 low by ten. Raise SW0 and add the new value. For example, `00010111` (23) followed by `00000111` (7) means **237 ms**.

| LEDs | Meaning |
| --- | --- |
| LED7 only after reset | Ready |
| All off after start | Wait |
| All on | Respond now |
| All on except LED0 | Too early, including holding BTNC at start |
| All on except LED1 | Timeout at 2500 ms |
| Stable value after a hit | Score, held until restart or reset |

A score page can also read 0 or 128. Toggle SW0 to read the other page. Error patterns are outside the score range.

## Control and timing

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> Waiting : start
    Idle --> Early : start with hit held
    Waiting --> Early : hit through cue boundary
    Waiting --> Cue : delay expired
    Cue --> Result : hit before 2500 ms
    Cue --> Timeout : 2500 ms elapsed
    Result --> Waiting : restart
    Timeout --> Waiting : restart
    Early --> Waiting : restart
```

Reset returns every state to Idle. Restart requires a new BTNL press and follows the same held-hit rule as the first start. The game ignores start presses while waiting or measuring.

- The 100 MHz clock drives every register. A clock enable advances game time once per 100,000 clocks. A free-running 16-bit LFSR supplies the lower 11 bits of the delay offset on start.
- Each game button passes through two synchronizer flops and a 5 ms stability filter. A confirmed hit on the exact cue edge is early. Timeout wins at exactly 2500 ms.
- The score measures whole milliseconds from the cue through **debounced acceptance**. It includes roughly 5 ms of input filtering. A physical press just before the cue may therefore qualify after it. This is a game, with no calibration for switch or human response latency.
- Two counters hold the tens of milliseconds and the remaining digit. They roll over together every ten ticks, avoiding a hardware divider.

## Reproduce verification

Run commands from this directory. Use Python 3.12 with cocotb 2.0.1 and Verilator on PATH. The runner also supports the existing Icarus flow via `python tb/run.py` with iverilog and vvp on PATH.

```sh
python -m pip install cocotb==2.0.1
SIM=verilator python tb/run.py
verilator --cc --exe --build -j 4 --top-module reaction_game --Mdir build/full rtl/*.sv "$PWD/tb/full_speed.cpp"
build/full/Vreaction_game
```

The cocotb tests shrink each game millisecond to four clocks. They drive external pins and read only LEDs. The C++ run uses the full hardware divider. See [the results](RESULTS.md) for the edge counts.

## Implementation and evidence

The [XDC](constraints/nexys_video.xdc) uses [Digilent's Nexys Video Rev A pin map](https://github.com/Digilent/digilent-xdc/blob/master/Nexys-Video-Master.xdc). The top is `reaction_game` on `xc7a200tsbg484-1`. Asynchronous inputs are excepted up to the synchronizers and LEDs have no external capture clock.

The non-project Tcl flow writes a checkpoint, timing, route, DRC and utilization reports to `build/vivado/`. Check setup, hold and unconstrained endpoints. Hardware Manager can program `build/vivado/reaction_game.bit` manually. Record a normal round with both score pages, early press, timeout and reset before claiming board verification.
