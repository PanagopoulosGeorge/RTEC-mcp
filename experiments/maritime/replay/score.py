"""Step 2: score every snapshot against the reference, exactly like the final evaluation.

For each snapshot: compile with RTEC's compiler, run recognition over the thesis evaluation
window, and compare the recognised intervals with those of the reference event description
using `execution scripts/scoring/evaluate.py` (time-point P/R/F1).

Writes scores/<model>_NN/{status.txt, report.csv}. Intermediate RTEC files go to build/replay/
(gitignored). Snapshots that already have a report are skipped.
Needs swipl and examples/maritime/dataset/csv/brest_critical.csv.
"""
import json
import re
import shutil
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[2]
sys.path.insert(0, str(REPO))
from mcp_server import rtec_runner as rr  # noqa: E402

APP = "maritime"
ST, ET, W, S = 1443650401, 1443844800, 36000, 36000  # evaluation window used in the thesis
SCORES = HERE / "scores"
BUILD = REPO / "build" / "replay"

cfg = rr._app_config(APP)
BG = [rr._resolve(p) for p in cfg["background_knowledge"]]
PROVIDERS = rr._prolog_list([rr._resolve(p) for p in cfg["input_providers"]])
REF = rr._resolve(cfg["event_description"]).parent / "compiled_rules.prolog"


def compile_snapshot(src: Path, d: Path):
    d.mkdir(parents=True, exist_ok=True)
    rules = d / "rules.prolog"
    shutil.copy(src, rules)
    p = subprocess.run(["swipl", "-l", rr.COMPILER_REL, "-g", f"compileED('{rules}',withoutOptimisation),halt."],
                       cwd=rr.EXEC_DIR, capture_output=True, text=True, timeout=300)
    out = (p.stdout or "") + (p.stderr or "")
    compiled = d / "compiled_rules.prolog"
    if p.returncode != 0 or any(l.startswith("ERROR:") for l in out.splitlines()) or not compiled.exists():
        return None, "compile_error"
    if "cachingOrder2(" not in compiled.read_text():
        return None, "degenerate"
    return compiled, "ok"


def run(compiled: Path, res: Path):
    res.mkdir(parents=True, exist_ok=True)
    ed = rr._prolog_list([compiled] + BG)
    params = (f"window_size={W}, step={S}, start_time={ST}, end_time={ET}, "
              f"event_description_files={ed}, input_mode=csv, input_providers={PROVIDERS}, "
              f"results_directory='{res}', nodynamicgrounding, stream_rate={cfg.get('stream_rate', 1)}")
    p = subprocess.run(["swipl", "-l", rr.CONTINUOUS_QUERIES, "-g", f"continuousQueries({APP},[{params}]),halt."],
                       cwd=rr.EXEC_DIR, capture_output=True, text=True, timeout=1800)
    f = res / f"log-swi-{W}-{S}-csv-file-recognised-intervals.txt"
    if p.returncode != 0 or not f.exists():
        # keep only the Prolog error itself (e.g. "vpair/2: Unknown procedure"), no local paths
        m = re.findall(r"(?:^|\s)([\w'<>-]+/\d+: [^\n]+)", p.stderr or "")
        return None, "run_error: " + (m[-1].strip() if m else "see build/replay log")
    return f, "ok"


def evaluate(gold: Path, test: Path, out: Path):
    subprocess.run([sys.executable, "evaluate.py", "--gt", str(gold), "--test", str(test), "--out", str(out)],
                   cwd=rr.EXEC_DIR / "scoring", check=True, capture_output=True)


def main():
    BUILD.mkdir(parents=True, exist_ok=True)
    link = BUILD / "resources"  # the compiler resolves ../resources/... relative to the rules file
    if not link.exists():
        link.symlink_to(REPO / "examples" / APP / "resources")
    gold = BUILD / "gold" / f"log-swi-{W}-{S}-csv-file-recognised-intervals.txt"
    if not gold.exists():
        gold, status = run(REF, BUILD / "gold")
        if gold is None:
            sys.exit(f"reference run failed: {status}")
    for model in ["minimax", "kimi"]:
        for s in json.loads((HERE / "snapshots" / f"{model}_index.json").read_text()):
            name = f"{model}_{s['n']:02d}"
            out = SCORES / name
            if (out / "report.csv").exists() or (out / "status.txt").exists():
                continue
            out.mkdir(parents=True, exist_ok=True)
            compiled, status = compile_snapshot(HERE / s["file"], BUILD / name)
            if compiled:
                res, status = run(compiled, BUILD / name / "results")
                if res:
                    evaluate(gold, res, out / "report.csv")
            (out / "status.txt").write_text(status)
            print(name, status, flush=True)


if __name__ == "__main__":
    main()
