# Unreal Agent Benchmark

A reproducible benchmark for AI coding agents that build complete, playable games in Unreal Engine 5.8 through Epic's Unreal MCP and public tooling.

> Status: private bootstrap. The task contract and repository validation are present; the UE project, public Skill, runner, evaluator, and benchmark results have not been implemented yet.

## Why this project exists

Most AI game-generation comparisons stop at screenshots, code snippets, or browser demos. This project asks a harder question: can an agent deliver a small Unreal game that remains playable after the project is saved and reopened, and can it produce a launchable Win64 build without undisclosed human edits?

The first benchmark, `ArenaBot v0.1`, requires a third-person arena shooter with combat, enemies, HUD, win/loss states, restart behavior, persistence, and packaging evidence.

## Initial scope

The repository starts with two open, reproducible configurations:

1. **Epic Prompt Baseline** — Epic Unreal MCP plus the complete task prompt, without a Skill.
2. **Epic Public Skill** — the same Epic MCP environment plus a versioned, independently developed public Unreal Skill.

The public Skill does not exist yet. It will be designed from failures observed in the prompt-only baseline and must use only public Epic interfaces and public references.

Closed or proprietary systems are outside the initial repository scope. Their results may be added later only with explicit authorization and clear non-reproducible labeling.

## Repository map

```text
benchmark/arena-bot-v0.1/
  task.md       Human-readable delivery contract
  baseline.json Frozen environment and run budget
  rubric.json   Machine-readable scoring and hard gates
scripts/
  validate_repository.ps1
.github/workflows/
  validate.yml
```

Additional directories will be added only when their implementation exists. Planned components are a clean UE 5.8 bootstrap, public Skill, run orchestrator, public evaluator, and structured result reports.

## Validate the current repository

From PowerShell 7:

```powershell
pwsh -NoProfile -File ./scripts/validate_repository.ps1
```

The validator checks JSON parsing, the 100-point rubric, required benchmark metadata, and accidental inclusion of selected machine-local or internal source paths.

## Reproducibility rules

- Freeze the exact UE build, initial project snapshot, enabled Toolsets, agent or harness version, model, Skill commit, task prompt, time budget, and cost limit.
- Start every run from the same clean project snapshot and use a separate output directory.
- Run every configuration three times and retain failed runs.
- Do not allow manual project edits during a run. Infrastructure recovery must be recorded.
- Treat compilation, PIE, save/reopen, and Win64 packaging as evidence gates rather than agent self-reports.
- Publish the relationship between model, agent harness, MCP, Skill, and assets; do not attribute a complete system result to the model alone.

## Intellectual-property boundary

This repository must not contain:

- proprietary employer code, Skills, prompts, schemas, logs, projects, or unpublished assets;
- Epic Unreal MCP source or binaries marked as non-redistributable;
- marketplace or Fab assets that cannot be redistributed;
- API keys, platform tokens, cookies, or private evaluator cases.

The maintainer is an employee of SEELE AI. This is a personal repository and is not an official company repository. Any future company-system result or product link requires the relevant authorization and an explicit affiliation disclosure.

## License status

No redistribution license is granted during the private bootstrap stage. An open-source code license and documentation/content license will be selected before the repository is made public.

## 中文说明

本项目用于公开、可复现地测评 AI 编程智能体能否通过 Epic 官方 Unreal MCP，在 UE 5.8 中交付可玩、可重开、可打包的完整小游戏。首期只建设公开工具链，不包含公司 UnrealMCP、公司 Skill、SeeleShooter 或其他未公开工作成果。
