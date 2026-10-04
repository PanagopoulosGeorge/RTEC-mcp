# Maritime experiments: oracle-free synthesis of RTEC event descriptions

Results of the unsupervised phase of the MSc thesis *Applications of Large Language Models in
Event Calculus* (Georgios Panagopoulos, University of the Peloponnese & NCSR "Demokritos", 2026).

A consumer agent receives only a natural-language description of each activity and builds an
RTEC event description through the MCP server in this repository (`mcp_server/`). It can inspect
the event stream and RTEC's background knowledge, compile, run, and look at its **own**
recognitions. The reference (expert) rules are not available to it: they are excluded from the
tools and from the Docker image. They are used once, after synthesis, to score the result.

![Interval-level F1 per activity](figures/f1_per_activity.png)

## Setup

| | |
|---|---|
| Domain | Maritime Situational Awareness (MSA), Brest AIS stream (`brest_critical.csv`) |
| Activities | 17, fed one per turn in dependency order, built into one growing event description |
| Configurations | Goose + `minimax-m3` · Goose + `kimi-k2.7-code` (Ollama cloud) · Claude Code + Opus 5 |
| Evaluation window | `start_time=1443650401`, `end_time=1443844800`, `window = step = 36000` s |
| Scoring | `execution scripts/scoring/evaluate.py`: time-point TP/FP/FN between the intervals recognised by the synthesised and the reference rules; micro (pooled) and macro (mean per fluent–value) F1 |
| Repetitions | **One run per configuration** |

`tugging` was synthesised but has too few instances in the window to be scored, so it is not in
the tables.

## Results

Interval-level F1 of each final program against the reference (`runs/<model>/maritime_F1.csv`):

| Activity | Value | minimax-m3 | kimi-k2.7-code | Opus 5 |
|---|---|---:|---:|---:|
| `gap` | nearPorts | 1.00 | 0.61 | 1.00 |
| `gap` | farFromPorts | 1.00 | 0.91 | 1.00 |
| `lowSpeed` | true | 1.00 | 1.00 | 1.00 |
| `changingSpeed` | true | 1.00 | 1.00 | 1.00 |
| `highSpeedNearCoast` | true | 1.00 | 0.10 | 1.00 |
| `movingSpeed` | below | 0.38 | 0.00 | 0.38 |
| `movingSpeed` | normal | 0.51 | 0.49 | 0.51 |
| `movingSpeed` | above | 0.31 | 0.00 | 0.31 |
| `drifting` | true | 0.06 | 0.06 | 0.06 |
| `tuggingSpeed` | true | 0.52 | 0.52 | 0.52 |
| `trawlSpeed` | true | 0.46 | 0.31 | 0.46 |
| `trawlingMovement` | true | 0.38 | 0.04 | 0.38 |
| `sarSpeed` | true | 0.01 | 0.01 | 0.01 |
| `sarMovement` | true | 0.02 | 0.02 | 0.02 |
| `trawlingMovement` | false | 0.00 | 0.00 | 0.00 |
| `sarMovement` | false | 0.00 | 0.00 | 0.00 |
| `anchoredOrMoored` | true | 1.00 | 0.86 | 0.94 |
| `loitering` | true | 0.99 | 0.33 | 1.00 |
| `pilotOps` | true | 0.00 | 1.00 | 1.00 |
| `trawling` | true | 0.18 | 0.12 | 0.18 |
| `inSAR` | true | 0.01 | 0.00 | 0.00 |
| **micro** | | **0.74** | **0.59** | **0.70** |
| **macro** | | **0.47** | **0.35** | **0.51** |

The activities fall into three groups:

- **Solved.** `lowSpeed` and `changingSpeed` are exact for all three models, `gap` for two.
  Initiation and termination map directly from the description onto single events.
- **Model-dependent.** For example `pilotOps` (0.00 / 1.00 / 1.00) and `highSpeedNearCoast`
  (1.00 / 0.10 / 1.00). One model misses a construct that another finds from the same description.
- **Specification-dependent.** On seven activities minimax and Opus 5 score identically to two
  decimals in P, R and F1, and kimi fails on the same ones. For example, in `sarSpeed` the rule body
  matches the reference, but the grounding lacks `vesselType(V, sar)`. The description implies that
  restriction without stating it. The fluent then fires for every fast vessel: recall 1.00,
  precision 0.01. A program like this compiles, runs and produces plausible intervals, so the
  agent's own checks cannot tell it is wrong.

## Did revision improve the rules? (`replay/`)

The agents revised their programs during synthesis: kimi made 30 compiles and 46 runs for the 17
activities, minimax 25 and 32. To see what that revision achieved, every intermediate program was
rebuilt from the tool-call traces and scored with the same protocol as the final ones. The agent
never saw these scores; they were computed after the experiment.

| Per activity, first runnable version → final | minimax | kimi |
|---|---|---|
| Runtime crash, then fixed | 2 | 2 |
| F1 improved | 0 | 2 (`trawlSpeed` 0.08 → 0.31, `anchoredOrMoored` 0.83 → 0.86) |
| F1 decreased | 0 | 0 |
| Unchanged (first runnable version = final) | all others | all others |

Revision worked as **debugging**. The agent could see a crash and fixed it, but a program that ran
and was semantically wrong was almost never revised: `sarSpeed` stayed at F1 = 0.01 from its first
version. Earlier activities kept their F1 through later versions, including full rewrites of the
program.

The aggregate F1 across snapshots rises and falls as harder activities are added, so it is not a
learning curve. Read the results per activity (`replay/analysis.json`).

## Contents

| Path | What it is |
|---|---|
| `runs/<model>/rules.prolog` | The final event description each configuration produced. |
| `runs/<model>/maritime_F1.csv` | Its P / R / F1 per fluent–value against the reference. |
| `traces/<model>.jsonl` | Every tool call of the Goose sessions in order (tool, arguments, result). One JSON object per line. |
| `replay/extract.py` | Rebuilds the program after every `rtec_compile` from the traces (same overwrite/append semantics as the server). |
| `replay/snapshots/` | The rebuilt programs: `<model>_NN.prolog`, plus `<model>_index.json` (mode, block added, compile status). |
| `replay/score.py` | Compiles, runs and scores each snapshot against the reference. |
| `replay/scores/<model>_NN/` | `report.csv` (same format as `maritime_F1.csv`) and `status.txt` (`ok`, or why it did not run). |
| `replay/analyse.py`, `replay/analysis.json` | Per-activity F1 trajectory across snapshots. |
| `figures/f1_per_activity.png` | The chart above. |

Checks: the last snapshot of each model is byte-identical to `runs/<model>/rules.prolog`, and its
per-activity F1 equals `runs/<model>/maritime_F1.csv`.

## Reproduce

Needs SWI-Prolog (`swipl`) and the dataset at `examples/maritime/dataset/csv/brest_critical.csv`
(download link in `examples/maritime/dataset/csv/dataset_download.txt`).

```bash
cd experiments/maritime/replay
python3 extract.py    # snapshots from ../traces
python3 score.py      # scores snapshots that have no status yet (about 5–20 s each); work files in build/replay/
python3 analyse.py    # per-activity trajectories -> analysis.json
```

To score a final program again, use `scripts/score_fluent.py` from the repository root with the
window above.

## Limitations

- **One run per configuration.** Outputs are non-deterministic. Each table is a single trajectory
  with no variance estimate.
- **Possible training-data leakage.** RTEC has been public on GitHub since 2015 and the MSA event
  description since 2021, before the training cut-off of every model used. Gold isolation controls
  what the agent can read at run time, not what the models saw in pre-training. On the seven
  specification-dependent activities no model reproduced the reference rule.
- **Model and consumer are confounded.** Goose drove the open models; Claude Code drove Opus 5.
- **Opus 5 has no trace or replay here.** Only its final program and scores are included.
- **One domain** in this phase, over a fixed evaluation window.
