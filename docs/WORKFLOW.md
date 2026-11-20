# A small workflow for every build

## While building

1. Keep the design in `rtl/`, its testbench in `tb/`, and XDC in `constraints/`.
2. Save after meaningful steps: working RTL, passing tests, successful implementation, board demo.
3. Record bugs and design decisions in the project README while you still remember them.

## When a build works — a 10-minute evidence pass

1. Save a clear simulation screenshot and a short test summary. Include what was checked, not just "simulation passed".
2. From the implemented Vivado design, save timing and utilisation reports under `results/`. Note the clock constraint, WNS, TNS, hold timing and unconstrained-path checks.
3. Take a board photo or short video showing the behaviour.
4. Fill in `RESULTS.md` with the tool version, target device, configuration and source commit.
5. Write the exact steps that someone would need to run the simulation and rebuild the design.
6. Add one evidence-backed entry to `docs/CV-EVIDENCE.md` and update the project index.

Use "not measured" for missing values. A waveform screenshot alone does not prove every case passes, and a timing result at one requested clock is not a measured maximum frequency.

## Add another project

Create `projects/02-your-project-name/`. Copy `templates/PROJECT-README.md` as its `README.md` and `templates/RESULTS.md` as its `RESULTS.md`. Add folders only when you have files for them, then add a row to the root README.

## Upload through GitHub

Open the relevant folder, choose **Add file → Upload files**, select the reviewed source/evidence files, then commit with a specific message such as `Add LED blinker RTL and reset testbench`.

Upload source files and selected evidence rather than the entire generated Vivado project directory. Check that reports and screenshots contain only information you intend to publish.

## Optional local Git workflow

Clone once into your preferred projects directory:

```powershell
git clone https://github.com/A7ma06/FPGA-Mini-Projects.git
cd FPGA-Mini-Projects
```

After editing a project, stage only its intended files. Example:

```powershell
git status
git add projects/01-led-pattern-generator
git diff --cached
git commit -m "Add LED project source and verification evidence"
git push
```

Stage README or CV-evidence changes separately when you update them. Review the staged diff before committing.
