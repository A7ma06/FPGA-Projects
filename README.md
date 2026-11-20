# FPGA Mini Projects
**Ahmed Abdel · SystemVerilog · Nexys Video · Vivado**

Small FPGA builds, documented from RTL to simulation and hardware demonstration. Each project will keep its source, verification evidence and measured results together.

## Project index

| Project | Status | Code and evidence |
| --- | --- | --- |
| [01 · LED pattern generator](projects/01-led-pattern-generator/) | In progress; source and evidence upload pending | [Results](projects/01-led-pattern-generator/RESULTS.md) |

This repository currently contains the portfolio structure and documentation templates. RTL, testbenches and measured results have not yet been uploaded.

## Find what you need

- **Browse a build:** open its folder in the project index.
- **Find measurements:** open that project's `RESULTS.md`.
- **Prepare a CV:** use the [CV evidence bank](docs/CV-EVIDENCE.md).
- **Add the next build:** follow the [short workflow](docs/WORKFLOW.md) and copy the [project template](templates/PROJECT-README.md).

## Inside each project

| Path | Contents |
| --- | --- |
| `README.md` | What it does, design decisions, interfaces and how to run it |
| `rtl/` | SystemVerilog design sources |
| `tb/` | Testbenches and verification helpers |
| `constraints/` | Reviewed XDC pin and timing constraints |
| `scripts/` | Build/simulation commands or portable Tcl scripts |
| `results/` | Saved timing/utilisation reports and test summaries |
| `media/` | Waveform screenshots, board photos and short demo clips |
| `RESULTS.md` | Measurements with links to their evidence |

Create folders as files become available. Generated Vivado working directories are excluded by the root `.gitignore`; keep the sources and build instructions needed to reproduce a project.

## Completion checklist

- [ ] Source and constraints committed.
- [ ] Simulation checks documented with pass/fail results.
- [ ] Build instructions include the tool version, FPGA part and top module.
- [ ] Implemented timing and resource reports saved.
- [ ] Board behaviour demonstrated, or explicitly labelled simulation-only.
- [ ] Results linked to the tested commit.
- [ ] A concise explanation of one design decision or bug fixed.

## Larger projects

- [FPGA market engine](https://github.com/A7ma06/FPGA-market-engine)

The larger builds keep their own repositories; this collection is for the smaller practical projects.
