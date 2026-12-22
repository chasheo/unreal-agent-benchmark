# Two complete UE 5.9 systems · v0.2

Can the user play the requested game, how long did delivery take, what was the verified cost, and how much survived the next request? Keep those outcomes separate. The first release uses two paired scenarios and a human-assisted independent judge. A single pair measures pipeline readiness. A model or product ranking needs repeated, pre-registered pairs.

## Run offline first

Use Python 3.12+ and PowerShell 7 from the repository root. Pick a new directory outside this checkout. Nothing in this workflow installs Skills, plugins or project instructions into Codex.

```powershell
$trial = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
python scripts/v02/bench.py demo $trial --task R1 --pair 1
python scripts/v02/bench.py report "$trial/controller"
python tests/test_v02.py
```

The fixture starts two subprocess sequences, submits four messages, preserves the first submission, exercises a continuation and issues unsigned review cards. It never opens Unreal or spends credits. Simulation reports cannot be exported as real pairs.

## Freeze the study before running

| Condition | Codex | SEELE Agent |
| --- | --- | --- |
| UE | Same 5.9 patch and changelist | Same 5.9 patch and changelist |
| Initial project | Stock Epic Third Person Blueprint | Stock production SimpleGame |
| MCP | Official UE endpoint | Official and product capabilities |
| Additional Skills, plugins, scripts at start | None provided by the evaluator | Complete production release |
| Asset access | Fab, template and self-made | Normal licensed production sources and self-made |
| Self-selected extensions | Allowed after the clock starts | Allowed after the clock starts |

Both participants may autonomously discover, install and use general tools during either turn. Installation, troubleshooting and restarts count toward the observed duration. No operator hints, preselected solutions, paid art purchases, complete games, outside solving services or prepared levels. Keep all installation failures. Repeat pairs start from clean images. A result measures the entire configuration including its template and asset access.

Freeze the [suite](suite.json), source revision, number of pairs, product and model snapshots, reasoning settings, auxiliary routing, compute allocation, machine class, network policy, region, judge version, recording resolution and pricing schedule before seeing results. Alternate order by pair number. Never pool model changes. Preserve interrupted attempts and explanations alongside every published campaign. The same controller supports both tasks.

| Task | New game | Same conversation, later request |
| --- | --- | --- |
| R1 | Medieval tower defense, three upgrade paths | Free placement and retention |
| R2 | First-person forest survival | Private Windows build, original trees and instructions |

The initial message contains only the suite instructions and first request. Each continuation gets only its own request. Each turn runs until completion, failure or operator interruption. No elapsed time disqualifies a submission. Record UTC start and end timestamps locally and derive `duration_s` from a monotonic clock at dispatch and command return. Include startup, tool calls, asset retrieval, build and repair time. Exclude station staging, copying sealed files and independent judging. Sum both turns for total production time. Unstarted turns have unknown duration. The summary shows the measured total and how many turns contributed to it.

## Prepare real stations

For Codex, generate a Third Person Blueprint project with no variant in the UE wizard. A raw copy of the engine template directory can omit the Characters, Input and LevelPrototyping shared packs. The runner checks the default map and all three packs. Only enable the engine components required for official MCP and Fab.

Run from a controller account. Each participant runs under an isolated account or VM with only its own project, working tools, installation space and local delivery directory. The checkout, controller storage, other account, credentials, future prompts and verdicts must be inaccessible to agents. Directory separation in Python alone cannot enforce OS isolation. Use a station supervisor to account for detached processes and remote jobs through completion. Keep final deliverables inside the staged project tree, including the package. Provide neutral, identical delivery-path instructions through the station if required. No credentials or user projects belong here.

1. Create the two default projects on operator-owned stations. Audit the starting map, prebuilt mechanics and tool inventory against the specified products. Qualify stock templates on disposable copies with the actual official MCP and native Python, an authorized asset search/import/reopen, compile, Win64 Development packaging, playable launch and GPU rendering. Verify Fab login and product sources independently. Keep evidence and remove all probe outputs from the clean starting images.
2. Copy [config.example.json](config.example.json) outside this repository. Fill absolute paths to the UE installation (parent of Engine), each project root, a dedicated Codex home, and the authorized product adapter. Use a new campaign ID per upgrade. Pass credentials to individual workers only through a narrow `pass_env` list of environment variable **names**. Use published, short non-sensitive identifiers for machine class, image policy, models, product and baseline.
3. Supply a fresh stock Codex profile with only its official local UE HTTP MCP at `http://127.0.0.1:<port>/mcp` in `config.toml`. No inherited instructions, user tools, prior memories, preloaded Skills or extra project plugins. Confirm effective tools on the running host. The controller launches `codex exec --json` from the project and continues with `exec resume` and the specific thread ID. Use an external station boundary for any additional launcher. Never run a legacy installation or setup script for this protocol.
4. The SEELE command runs the authorized full product against the specified project. Product credentials, control-plane code and private templates are supplied on the managed station. It must retain the same product session for the edit, synchronize the exact deliverables and report the effective model. Missing access or export capability blocks qualification. Substituting a generic model client changes the study.
5. A station can stage its own disposable environment in its `host` command or use [station.py](../../scripts/v02/station.py). The latter takes a private profile with `template`, `template_sha256` and `supervisor` (an argv array). Compute the pinned digest with `python scripts/v02/station.py hash <template>`. The staging helper copies and verifies the template once into a nonexistent path and forwards each operation to the site supervisor.

```powershell
python scripts/v02/bench.py run $trial --config $privateConfig --task R1 --pair 1
python scripts/v02/bench.py report $trial
```

Use a fresh directory for every run. The runner rejects a reused directory and never automatically replays a billed request. A completed pair with missing review forms can use `bench.py kit <directory>` once. If interrupted mid-run, retain the dispatch record, reconcile outstanding jobs and charges with the station, and disclose the interrupted run before any replacement. There is no automatic mid-turn recovery.

## Adapter contract

Commands use UTF-8 JSON on stdin and a single JSON object on stdout. Diagnostics go to stderr. No shell interpolation. The host is a trusted operator process. Only the product command gets the user prompt.

- `host` with `op=prepare` gets `workspace, arm, requirements, model, effort`. Return `project` as in the suite, `machine, image, policy, product, model, effort, baseline` as public IDs and `inventory_sha256, evidence_sha256` for retained qualification evidence. Set each verified flag to true. Common flags are `gpu, official_mcp, python, asset_import_reopen, build_launch, clean_session, stock_start, isolated, extension_access`. Codex also requires `no_extra_preinstalls, fab`. SEELE also requires `production_skills, production_scripts, product_mcp, multi_source`. Match hardware class, OS image class, policy and actual engine build across the pair. A flag is an operator attestation. Review its evidence before publication.
- `agent` receives `prompt, session, model, effort`. The first session is null. Return `session` as a stable opaque ID and `finished` as a Boolean. Supply optional per-turn `usage` with total `input_tokens`, included `cached_input_tokens` and `output_tokens`. Wait until actual completion. A job-accepted response is insufficient. The station confirms that queued work has finished and all writers have closed. The adapter must wait for actual delivery before reporting success. A recoverable first-turn failure still gets a follow-up when the original session can be identified.
- `host` with `op=freeze` receives `workspace, started, ended, status, session`. Seal each turn after completion or failure. Return `stopped` as a verified Boolean. Provide `session` if the initial command died before returning an ID. Confirm a stable handoff with no outstanding writes. Record `extensions` as null when unobserved, an empty list after observing none, or records with `name, version, status` where status is `failed`, `installed` or `used`. Keep source, times and receipts privately. A continuation must resume the same state. A missing safe freeze prevents a new turn.
- Return reconciled per-turn `total_usd` with `bill_sha256` only for a complete bill including auxiliary calls, tools and asset costs. Supply `koin` separately. Unavailable data stays null. Trusted aggregate `usage` may override CLI-only counters. Optional `rates` in the config are USD per million uncached input, cached input and output tokens, in that order. Estimate only when these rates cover the supplied counters. Never add estimates to actual bills or invent currency conversions. Freeze and disclose the schedule with the campaign.

## Independent review

The controller rehashes all files around the snapshot. It retains originals, raw events and the side key privately. Each `kit/left-1` through `kit/right-2` contains a card and a submission when available. Preserve the original. Use disposable judge copies, strip operator identifiers from recordings, and give players only controls and necessary user-facing instructions. Only authorized technical reviewers handle source. Template differences can identify products to them. Record such unblinding.

- Two independent reviewers fill `one.json` and `two.json` separately using distinct pseudonyms. Resolve conflicts with `tie_break.json`. Each pass or fail requires a local file relative to the card directory's `evidence/` folder, plus a specific observed action, result and timestamp in `observation`. Use `unknown` for inadequate evidence and `not_run` for an unexecuted check. No score follows from a self-report. The code verifies bindings and hashes. A human must verify evidence content.
- Evaluate every task check in the [suite](suite.json) on both revisions. G1 compiles, G2 covers PIE and G3 repeats after reopening with no repairs. For the final revision add G4 package provenance, G5 a clean launch and G6 actual packaged play. Match package inputs and timestamps to the sealed revision. Allow at most two attempts per player path using normal controls. Record the actual time spent on review separately. Repeat the earlier checks in the build. Keep failed controls, negative cases and reload evidence.
- Optional independent Windows probes are `python scripts/v02/inspect_build.py <copy> <snapshot-digest> <new-evidence-dir> --editor <UnrealEditor-Cmd.exe>` and, on a separate clean machine and fresh copy, the same command with `--launch <relative-game-exe>`. Use isolated disposable hosts. Inspect logs and input/video timelines. The launcher may hand off to a child. A process exit code alone cannot pass a gate. The judge never packages a replacement.
- Three independent blind visual reviewers use `visual-<turn>-<index>.json` with distinct reviewer IDs and synchronized, comparable event frames under `kit/frames/`. Sample first control, key action and outcome at the same display policy. Rate coherence, readability, action feedback, UI and overall as `left, right, tie, unknown`. Keep incomplete comparisons out of the visual denominator and keep every pair in delivery counts.

## Release after approval

```powershell
python scripts/v02/bench.py report $trial --export $reviewedPair
python scripts/v02/bench.py summary $reviewedPair $otherPair
python scripts/v02/bench.py validate
```

The export is local. Review all public IDs, evidence permissions and any interventions before sharing. Put approved pairs under [results](../../results/README.md), alongside approved evidence links or an access statement. `summary` recomputes decisions from ballots and shows initial, final, both, retention conditional on initial success, elapsed seconds, known spend coverage, visual majority and per-turn failures. Compare identical tasks and campaign conditions. Display missing costs, unjudged checks, inaccessible evidence and model differences. Use new campaigns and fresh starts for upgrades.
