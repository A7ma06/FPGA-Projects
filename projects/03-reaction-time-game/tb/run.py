"""Run from the project directory with python tb/run.py."""
import os
import sys
from pathlib import Path

from cocotb_tools.runner import get_runner, get_results

ROOT = Path(__file__).resolve().parents[1]
TOP = "reaction_game"


def main():
    sim = os.getenv("SIM", "icarus")
    runner = get_runner(sim)
    build = ROOT / "build" / sim
    sys.path.insert(0, str(ROOT / "tb"))
    runner.build(
        sources=[ROOT / "rtl" / f"{name}.sv" for name in ("clean_button", TOP)],
        hdl_toplevel=TOP,
        parameters={"CLKS_PER_MS": 4},
        build_dir=build,
        always=True,
    )
    result = runner.test(hdl_toplevel=TOP, test_module="test_game", build_dir=build)
    total, failed = get_results(result)
    if not total or failed:
        raise SystemExit(f"{failed} failures in {total} tests")


if __name__ == "__main__":
    main()
