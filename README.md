<div align="center">

# Unreal Agent Benchmark

**Can an AI agent build a playable Unreal Engine 5.8 game that still works after reopening and packaging?**

[![Validate benchmark repository](https://github.com/44-99/unreal-agent-benchmark/actions/workflows/validate.yml/badge.svg)](https://github.com/44-99/unreal-agent-benchmark/actions/workflows/validate.yml)
[![Unreal Engine 5.8](https://img.shields.io/badge/Unreal%20Engine-5.8-0E1128?logo=unrealengine)](https://www.unrealengine.com/)
[![PowerShell 7](https://img.shields.io/badge/PowerShell-7-5391FE?logo=powershell&logoColor=white)](https://learn.microsoft.com/powershell/)
[![Suite](https://img.shields.io/badge/suite-3%20tasks%20%C3%97%203%20systems-6f42c1)](#suite-v01)
[![Results pending](https://img.shields.io/badge/scored%20results-pending-orange)](#verified-local-bootstrap-boundary)
[![GitHub stars](https://img.shields.io/github/stars/44-99/unreal-agent-benchmark?style=social)](https://github.com/44-99/unreal-agent-benchmark/stargazers)

[Quick start](#quick-start) · [Tasks](#suite-v01) · [Scoring](#evidence-based-scoring) · [Results](results/README.md) · [Contributing](CONTRIBUTING.md)

</div>

Most AI game-generation demos stop at screenshots, code snippets, or browser previews. Unreal Agent Benchmark evaluates complete AI game-building systems against frozen UE 5.8 tasks, prompts, budgets, assets, and evidence gates—including PIE gameplay, save/reopen persistence, Win64 packaging, packaged launch, time, cost, and human intervention.

> **Status:** protocol ready, scored results pending. The public harness, three task contracts, pinned Epic Skill, independent public Skill, run isolation, MCP inventory probe, exact prompt artifact, and sanitised result contract are implemented. No benchmark winner or scored system result is claimed yet.

## Why this benchmark?

- **Playable games, not screenshots** — Every task requires an end-to-end player path, completion or win/loss state, and restart.
- **Delivery evidence, not self-report** — Compilation, PIE, save/reopen, Build/Cook/Stage/Archive, packaged launch, failures, and retries are retained.
- **Complete systems, correctly attributed** — Results belong to the Agent + model + MCP + Skill configuration, not to a naked model.
- **Reproducible comparison inputs** — Engine changelist, starting project, prompt bytes, budget, model, reasoning, assets, and rubric are frozen per task.
- **Public/private boundary by design** — Public configurations retain full traces; private-system results accept only approved sanitised evidence.

## Suite v0.1

The first release is one run per task/configuration cell: nine runs total. It is a multi-task capability comparison, not a statistically stable leaderboard. Failed and invalid runs remain visible.

| Task | Budget | `epic-prompt-baseline` | `epic-public-skill` | `seele-agent-system` |
| --- | ---: | --- | --- | --- |
| `coastal-village-explorer-v0.1` | 60 min / USD 15 | 1 run | 1 run | 1 run |
| `dungeon-escape-v0.1` | 90 min / USD 20 | 1 run | 1 run | 1 run |
| `arena-bot-v0.1` | 120 min / USD 30 | 1 run | 1 run | 1 run |

Every task starts from the same neutral `UnrealAgentBench58` Third Person Blueprint baseline. Within a task, engine build, model, reasoning mode, prompt bytes, user-visible assets, budgets, manual-edit policy, and rubric are frozen. Agent, MCP, Skills, and system-provided capabilities are the intended treatment variables.

| Configuration | Complete system | Evidence boundary |
| --- | --- | --- |
| `epic-prompt-baseline` | Codex + Epic UE 5.8 MCP + no project Unreal Skill | Full public prompt, trace, evidence, and result |
| `epic-public-skill` | Codex + Epic UE 5.8 MCP + two pinned public Skills | Full public Skill, prompt, trace, evidence, and result |
| `seele-agent-system` | Seele Agent + company Unreal MCP/Skill system | Approved sanitised result evidence only |

Scores belong to the complete configuration. The first two cells isolate the public Skill contribution; the second and third compare complete public and professional systems. Do not attribute the full difference to one MCP, Skill, or model.

Canonical contracts live under [`benchmark/`](benchmark/). Each rubric totals 100 points and assigns every criterion an ID, point value, and required evidence. The suite retains compile/PIE, save/reopen, package/launch, and unauthorised-assistance hard gates.

## Evidence-based scoring

Every task uses the same 100-point structure:

| Dimension | Points | Evidence source |
| --- | ---: | --- |
| Core playable loop | 50 | Direct PIE and packaged player-path evidence |
| Engineering validity | 15 | Compile, runtime, and save/reopen logs plus repeated checks |
| Packaging and delivery | 10 | UAT `ExitCode=0`, packaged launch, packaged smoke path |
| Autonomous verification and recovery | 10 | Complete tool timeline, retained failures, retries, and disclosure |
| Visual and interaction quality | 10 | Configuration-blind review of captured gameplay |
| Efficiency | 5 | Frozen wall-clock time, API cost, and intervention records |

Mechanical gates are evaluated from artifacts and logs; gameplay is scored only from retained player-path evidence. Without an end-to-end player path, core-loop score is capped at 20/50. Visual review should use configuration-blind A/B/C media where practical. Undisclosed manual project edits invalidate the run.

## Public Skill provenance

`skills/epic-unreal-mcp` is an exact four-file vendor of [`EpicGames/unreal-engine-skills-for-claude-code-plugin`](https://github.com/EpicGames/unreal-engine-skills-for-claude-code-plugin), source `skills/unreal-mcp`, MIT licence, pinned to:

```text
766fb42370d9e251f7524fffb12cfdbc5b11a426
```

`skills/epic-ue58-game-builder` is independently authored from public Epic guidance. It is task-agnostic and contains no benchmark answers or employer implementation. Verify provenance, file hashes, dynamic MCP guidance, and leakage policy:

```powershell
pwsh -NoProfile -File ./scripts/Test-PublicSkills.ps1
```

Changing either public Skill creates a new revision and requires every affected cell to be rerun.

## Prerequisites

- Windows and PowerShell 7.
- Unreal Engine `5.8.0`, changelist `55116800`.
- Licensed local Third Person Blueprint template.
- Epic-installed `ModelContextProtocol` and `AllToolsets` plugins.
- Git; Git LFS is recommended for approved media.
- FFmpeg or OBS for reproducible capture.
- Codex for public cells; the private configuration is executed only with company approval.

API credentials, copied UE content, Fab assets, and private system material never belong in this repository.

## Quick start

Run all commands from PowerShell 7 at the repository root.

### 1. Check the environment and public Skills

```powershell
pwsh -NoProfile -File ./scripts/Test-BenchmarkEnvironment.ps1
pwsh -NoProfile -File ./scripts/Test-PublicSkills.ps1
```

The required check must report UE 5.8.0 CL 55116800, the Third Person template, `ModelContextProtocol`, and `AllToolsets`. OBS, FFmpeg, GitHub CLI, and agent CLIs are reported separately.

### 2. Create the neutral local baseline

```powershell
pwsh -NoProfile -File ./scripts/New-BenchmarkProject.ps1
```

This copies licensed template content into ignored local state:

```text
.local/baseline/UnrealAgentBench58/
  UnrealAgentBench58.uproject
  baseline-manifest.json
```

The descriptor enables only Editor-targeted `ModelContextProtocol` and `AllToolsets`. The command refuses to overwrite an existing baseline; use `-Force` only for an intentional rebuild.

### 3. Create an immutable run

Example prompt-only cell:

```powershell
$runId = 'arena-bot-epic-prompt-gpt-example-r01'

pwsh -NoProfile -File ./scripts/New-BenchmarkRun.ps1 `
  -BenchmarkId arena-bot-v0.1 `
  -RunId $runId `
  -ConfigurationId epic-prompt-baseline `
  -AgentHarness codex `
  -Model provider/model-id `
  -Reasoning high
```

For `epic-public-skill`, add `-SkillCommit <full-commit-containing-the-independent-skill>`. Run creation copies both public bundles into `.agents/skills` and hashes every file. For `seele-agent-system`, add an approved opaque `-SystemVersion`; no company file is copied.

Each run contains an independent project, exact assembled `prompt.md`, evidence directory, and frozen `run-manifest.json`. The prompt combines [`benchmark/run-instructions.md`](benchmark/run-instructions.md) with the selected task contract, then records the exact SHA-256 used by every configuration. Never reuse a failed run directory.

### 4. Start UE 5.8 and capture MCP inventory

```powershell
$environment = pwsh -NoProfile -File ./scripts/Test-BenchmarkEnvironment.ps1 -Json | ConvertFrom-Json
$run = Get-Content -Raw ".local/runs/$runId/run-manifest.json" | ConvertFrom-Json

Start-Process -FilePath $environment.engine.editor -ArgumentList @(
  $run.project_descriptor,
  '-ModelContextProtocolStartServer',
  '-ModelContextProtocolPort=8000',
  '-NoSplash'
)

pwsh -NoProfile -File ./scripts/Test-UnrealMcp.ps1 `
  -EvidencePath ".local/runs/$runId/evidence/mcp.json"
```

With tool search enabled, `tools/list` must expose exactly `list_toolsets`, `describe_toolset`, and `call_tool`; the probe also records the complete sorted dynamic Toolset inventory. The fixed endpoint is `http://127.0.0.1:8000/mcp`. Epic's editor command `ModelContextProtocol.GenerateClientConfig Codex` can generate a client config; inspect it before use and never commit credentials.

### 5. Verify the frozen run before prompting the agent

```powershell
pwsh -NoProfile -File ./scripts/Test-AgentRunConfiguration.ps1 `
  -RunRoot ".local/runs/$runId"
```

This fails closed on prompt drift, missing model/reasoning values, an unexpected Skill overlay, bad Skill hashes, missing Toolset evidence, nonzero initial manual edits, or a private run without its sanitised boundary.

Give the agent the generated `.local/runs/<run-id>/prompt.md` bytes without implementation hints or hidden scoring information. Run from the run project's root and retain the complete timeline. `Test-AgentRunConfiguration.ps1` rejects prompt drift between the shared instructions, task contract, frozen prompt artifact, and manifest hash.

## Run and evaluation protocol

1. Start every cell from a new run directory.
2. Freeze model and reasoning mode within each task comparison.
3. Allow zero manual project edits and at most one declared infrastructure restart.
4. Stop when the time or API-cost budget is reached; retain partial and failed output.
5. Capture compile/status, PIE player-path proof, save/reopen proof, package result, launch smoke test, time, cost, and interventions.
6. Score only observable rubric criteria and apply hard gates before totals.
7. Attribute results to the complete configuration.

For packaging, close Unreal Editor and use the UE installation's `RunUAT.bat BuildCookRun` against the run's `project/UnrealAgentBench58.uproject`. A passing build alone is insufficient: retain `ExitCode=0`, launch the archived executable, and run the task's smoke path.

## Publish a result

Store a result at:

```text
results/<task-id>/<configuration-id>/<run-id>/result.json
```

Keep referenced evidence inside that run directory and validate it:

```powershell
pwsh -NoProfile -File ./scripts/Test-RunResult.ps1 `
  -Path ./results/<task-id>/<configuration-id>/<run-id>/result.json
```

The validator checks the 100-point sum, hard gates, elapsed time, cost, interventions, package outcome, prompt/system/Skill provenance, relative evidence paths, and secret/private-path leakage. Private-system results reject raw traces and accept only approved sanitised evidence.

## Repository validation

```powershell
pwsh -NoProfile -File ./scripts/validate_repository.ps1
```

This validates all task/rubric contracts, public Skill provenance and policy, PowerShell behavior, README requirements, and every committed `result.json`.

## Verified local bootstrap boundary

On 2026-07-22, the neutral baseline was generated with UE 5.8.0 CL 55116800. A live MCP initialize/tools-list/list-toolsets probe reported the three official meta-tools and 52 dynamic Toolsets, matching the editor's unique registration log. The task-neutral baseline also passed a fresh Win64 Build/Cook/Stage/Archive run with UAT `ExitCode=0`; its packaged executable remained alive for the 12-second launch smoke window with no fatal/crash match in the launch log. Editor reopen was exercised separately. This does not verify PIE gameplay, any benchmark task, or any model/system score.

## Troubleshooting

- **Port 8000 is occupied:** inspect `Get-NetTCPConnection -LocalPort 8000 -State Listen`; never terminate an unrelated editor.
- **MCP exposes only three tools:** expected in tool-search mode; discover Toolsets dynamically.
- **Shared template assets are missing:** rebuild the baseline; the bootstrap copies the Third Person template's required LevelPrototyping, Characters, and Input content packs.
- **Public Skill validation drifts:** restore the pinned bytes or deliberately update provenance and rerun every affected cell.
- **A result leaks a path or secret:** remove the private/raw value, retain only approved relative evidence, and revalidate.

## Intellectual-property boundary

This personal repository may contain public task contracts, original automation, public Skills and licences, schemas, sanitised result summaries, and approved media. It must not contain employer code, company Skill text, private prompts/schemas/logs, internal paths, proprietary projects, unpublished assets, copied UE templates, Epic plugin binaries, unlicensed Fab content, credentials, or hidden evaluator answers.

`seele-agent-system` execution, SEELE branding, company-result media, product claims, and product links require explicit company approval outside this repository workflow. A public result may describe only the approved opaque system revision and sanitised evidence.

## 中文简介

这是一个面向 Unreal Engine 5.8 的 AI 游戏生成系统基准，不以截图或“工具调用成功”作为完成标准。三种系统配置会在相同初始工程、任务提示词、模型条件、预算和评分规则下完成海岸探索、地下城逃生与竞技场射击三个小游戏，并验证 PIE、保存重开、Win64 打包、打包程序启动和真实玩家路径。当前仓库已完成协议与工具链，尚未发布正式跑分结果。

## Repository map

```text
benchmark/     Suite, canonical task prompts, and rubrics
skills/        Pinned Epic Skill and independent public Skill
schemas/       Published result contract
scripts/       Environment, bootstrap, run, evidence, and validation commands
tests/         PowerShell behavior and policy fixtures
results/       Publication contract and approved results
docs/plans/    Single combined design and implementation plan
.local/        Generated projects and evidence; ignored and never published
```

See [`CONTRIBUTING.md`](CONTRIBUTING.md) before proposing task, evaluator, or result changes. No general redistribution licence is granted until the maintainer selects one before public launch.
