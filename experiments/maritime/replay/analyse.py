"""Step 3: per-activity F1 trajectory across snapshots.

Restricted to the measured set used in the thesis (the fluent-value rows of
../runs/<model>/maritime_F1.csv). For each activity: the snapshot that first defines it,
its F1 in every snapshot that ran, and the points where that F1 changed.
Prints a report and writes analysis.json.
"""
import csv
import json
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
RUNS = HERE.parent / "runs"


def rows(path):
    return {(r["fluent"], r["value"]): r for r in csv.DictReader(open(path))}


def defines(text, fluent):
    return re.search(rf"(initiatedAt|terminatedAt|holdsFor)\(\s*{fluent}\(", text) is not None


def averages(report, keys):
    tp = fp = fn = 0
    f1s = []
    for k in keys:
        r = report.get(k)
        if r is None:
            f1s.append(0.0)
            continue
        tp, fp, fn = tp + int(r["tp"]), fp + int(r["fp"]), fn + int(r["fn"])
        f1s.append(float(r["f1"]))
    p = tp / (tp + fp) if tp + fp else 0
    rc = tp / (tp + fn) if tp + fn else 0
    return (2 * p * rc / (p + rc) if p + rc else 0), sum(f1s) / len(f1s)


def main():
    out = {}
    for model in ["minimax", "kimi"]:
        keys = [k for k in rows(RUNS / model / "maritime_F1.csv") if k[0] != "avgscores"]
        traj = {k: [] for k in keys}
        curve = []
        for s in json.loads((HERE / "snapshots" / f"{model}_index.json").read_text()):
            d = HERE / "scores" / f"{model}_{s['n']:02d}"
            status = (d / "status.txt").read_text().strip() if (d / "status.txt").exists() else "not scored"
            if status != "ok":
                curve.append({"n": s["n"], "status": status})
                continue
            report = rows(d / "report.csv")
            micro, macro = averages(report, keys)
            curve.append({"n": s["n"], "status": "ok", "micro_f1": round(micro, 3), "macro_f1": round(macro, 3)})
            text = (HERE / s["file"]).read_text()
            for k in keys:
                if defines(text, k[0]):
                    traj[k].append((s["n"], round(float(report[k]["f1"]), 3) if k in report else 0.0))

        print(f"\n== {model}: micro / macro F1 per snapshot (thesis measured set) ==")
        for c in curve:
            print("  ", c)
        print(f"\n== {model}: per activity, first defined -> final ==")
        activities = []
        for k, t in traj.items():
            if not t:
                continue
            changes = [t[i] for i in range(len(t)) if i == 0 or t[i][1] != t[i - 1][1]]
            activities.append({"fluent": k[0], "value": k[1], "first_snapshot": t[0][0],
                               "first_f1": t[0][1], "final_f1": t[-1][1], "changes": changes})
            print(f"  {k[0] + '=' + k[1]:28s} {t[0][1]:5.2f} -> {t[-1][1]:5.2f}   {changes}")
        out[model] = {"curve": curve, "activities": activities}
    (HERE / "analysis.json").write_text(json.dumps(out, indent=1))


if __name__ == "__main__":
    main()
