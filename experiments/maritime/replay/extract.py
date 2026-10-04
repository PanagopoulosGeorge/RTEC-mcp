"""Step 1: rebuild the agent's program after every rtec_compile call.

Reads the tool-call traces (../traces/<model>.jsonl) in order and applies each compile with the
same overwrite/append semantics as mcp_server/rtec_runner.compile_event_description, so every
snapshot is the WHOLE workspace program as it stood after that compile.

Writes snapshots/<model>_NN.prolog and snapshots/<model>_index.json.
"""
import json
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
TRACES = HERE.parent / "traces"
OUT = HERE / "snapshots"
MODELS = ["minimax", "kimi"]


def main():
    OUT.mkdir(exist_ok=True)
    for model in MODELS:
        rules, snaps = None, []
        for line in (TRACES / f"{model}.jsonl").read_text().splitlines():
            call = json.loads(line)
            if call["tool"] != "rtec_compile":
                continue
            args = call["arguments"]
            new, mode = args.get("rules"), args.get("mode", "overwrite")
            if new is not None:
                if mode == "append" and rules is not None:
                    rules = rules.rstrip() + "\n\n% ── appended fluent ──\n" + new + "\n"
                else:
                    rules = new
            n = len(snaps)
            path = OUT / f"{model}_{n:02d}.prolog"
            path.write_text(rules or "")
            snaps.append({
                "model": model, "n": n, "trace_step": call["step"], "mode": mode,
                "new_block": sorted(set(re.findall(r"^% --- (\w+)", new or "", re.M))),
                "agent_compile_status": "error" if '\\"status\\": \\"error\\"' in call.get("result", "") else "ok",
                "file": f"snapshots/{path.name}", "chars": len(rules or ""),
            })
        (OUT / f"{model}_index.json").write_text(json.dumps(snaps, indent=1))
        print(f"{model}: {len(snaps)} snapshots")


if __name__ == "__main__":
    main()
