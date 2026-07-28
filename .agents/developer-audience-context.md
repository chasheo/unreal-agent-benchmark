# Developer Audience Context

Last updated: 2026-07-27

## Product Overview

Unreal Agent Benchmark is a personal, reproducible benchmark for evaluating whether coding agents can deliver complete Unreal Engine 5.8 games through Epic's official Unreal MCP and public tooling. The repository contains task contracts, bootstrap automation, evidence collection, scoring rules, and public result data; it does not redistribute Epic or employer-owned code and assets.

## Developer Persona

The primary reader is an intermediate-to-senior Unreal, AI tooling, or developer-relations engineer on Windows. They already understand source control and basic UE project structure, but should not need prior MCP benchmark experience. Secondary readers are model vendors and technical creators who want an auditable alternative to screenshot-only game-generation comparisons.

## Where They Hang Out

- GitHub repositories, issues, releases, and Unreal-related awesome lists.
- Epic Developer Community and Unreal Engine forums.
- YouTube, Bilibili, Zhihu, CSDN, X, Reddit, and developer Discord communities.
- Model and coding-agent communities discussing Codex, Claude Code, OpenCode, and Kimi Code.

## Problems & Pain Points

- Existing AI game demos often compare visual impressions without freezing tools, budgets, prompts, or starting assets.
- A screenshot does not prove that the project compiles, survives save/reopen, packages, or remains playable.
- Model, agent harness, MCP, Skill, assets, and human intervention are frequently mixed into one unsupported claim.
- UE benchmark setup is expensive and difficult to reproduce across machines.

## Current Alternatives

- Browser-game and WebGL generation comparisons that do not exercise Unreal workflows.
- One-off social videos without project manifests or failed-run retention.
- General coding benchmarks that do not evaluate editor state, packaging, or interactive gameplay.
- Private internal evaluations that cannot be reproduced externally.

## Key Differentiators

- Same clean UE 5.8 baseline, task contract, shared private asset access, budgets, and evidence gates for every run.
- Complete-game delivery rather than isolated editor commands.
- Correct attribution to the full model-agent-MCP-Skill system.
- Windows bootstrap from a legal local UE installation without redistributing Epic content.
- Failed runs, interventions, costs, save/reopen checks, and package smoke tests remain visible.

## Verbatim Developer Language

Use direct, falsifiable phrases such as "Can it build a playable UE game?", "Does it still work after reopening?", "Can the packaged build launch?", and "What changed besides the model?" Avoid claims such as "best model" unless the published protocol and result data support them.

## Technical Trust Signals

- Frozen engine changelist, public Toolset list, repository commit, model, harness, public prompt and Skill revision, time, and cost.
- Machine-readable public manifests, sanitised evaluator output, gameplay media, and retained failed outcomes.
- Repository validation and copy-pasteable Windows commands with expected output.
- Clear separation between public benchmark code, Epic-installed content, and non-public company systems.

## Conversion Actions

- Awareness: watch or read a result, visit the repository, and inspect the protocol.
- Consideration: star or clone the repository and run the environment check.
- Trial: bootstrap the baseline and complete one prompt-only run.
- Contribution: submit a reproducible result, evaluator improvement, or public Skill change.
- Company interest: only through an explicitly authorized, disclosed SEELE AI comparison or link; never imply that the personal repository is an official company project.

## Voice & Tone

Technical, evidence-first, concise, and transparent about limitations. English is the repository's primary discovery language; Chinese summaries should preserve the same methodology and legal boundaries.
