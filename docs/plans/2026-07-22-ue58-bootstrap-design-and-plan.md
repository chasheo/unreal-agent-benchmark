# UE 5.8 Three-System Benchmark Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use `superpowers:subagent-driven-development` (recommended) or `superpowers:executing-plans` to implement this plan task-by-task. Do not copy company Unreal plugins, Skills, projects, prompts, schemas, logs, or assets into this repository. Private-system execution and publication require separate explicit authorisation. Do not commit or push without maintainer approval.

**Goal:** Extend the verified UE 5.8 bootstrap into a reproducible three-system, three-task comparison with a pinned Epic public Skill baseline, an independently authored public game-building Skill, and a sanitised private-system result boundary.

**Architecture:** The repository stores public task contracts, public Skills and provenance, original PowerShell automation, tests, and sanitised result schemas. A PowerShell bootstrap copies the Third Person Blueprint template from the user's licensed UE 5.8 installation into an ignored neutral baseline and enables Epic's official MCP plus `AllToolsets`; each run is an immutable ignored copy with a task/configuration manifest. Company-system implementation remains outside the repository and can contribute only explicitly approved sanitised evidence.

**Tech Stack:** PowerShell 7, JSON/JSON Schema, Unreal Engine 5.8, Epic Unreal MCP streamable HTTP endpoint, Agent Skills, Codex, Git, GitHub Actions.

---

## Confirmed design

### Repository boundary

The repository includes task/rubric data, original PowerShell automation, tests, public Skill work created independently from public sources, and sanitised result manifests. It excludes the copied UE template, Epic plugin source/binaries, Fab content, packaged builds, secrets, and all employer-owned implementation material.

### Baseline and plugin set

The bootstrap copies `TP_ThirdPersonBP` from the detected UE 5.8 installation and creates `UnrealAgentBench58.uproject`. It enables Epic's Editor-targeted `ModelContextProtocol` and `AllToolsets` plugins. The MCP endpoint is `http://127.0.0.1:8000/mcp`, tool search remains enabled, and the server is started explicitly with the documented editor command-line flag. Capability drift remains visible through the recorded dynamic Toolset inventory rather than a hand-maintained Toolset allow-list.

### Data flow

```text
licensed UE 5.8 installation
  -> environment check
  -> copy Third Person template into .local/baseline/UnrealAgentBench58
  -> apply deterministic project descriptor and configuration
  -> copy baseline into .local/runs/<run-id>/project
  -> start Editor with Epic MCP
  -> agent works against the run project
  -> MCP/log/build/test evidence stored under the run directory
  -> evaluator/result summary retained for publication after sanitisation
```

### Failure handling

Scripts fail closed when UE is missing, the version/changelist differs, required plugins are absent, a destination exists without an explicit force switch, the destination escapes the repository's `.local` root, the MCP handshake fails, or a run manifest omits frozen comparison fields. No script silently downloads assets or modifies an existing UE project.

### Verification strategy

Pure PowerShell behavior is tested without launching Unreal. Integration verification then creates the real local baseline, checks its descriptor/config/hash manifest, opens UE with a dedicated log, performs MCP `initialize` and `tools/list`, closes and reopens the project, and runs a command-line project/package validation when feasible. Packaging and a complete ArenaBot gameplay score remain benchmark-run evidence, not bootstrap claims.

## Approved three-system, three-task suite design

This section extends the completed single-task bootstrap into a nine-run public comparison. It supersedes the earlier two-configuration ArenaBot-only comparison while preserving the already verified bootstrap work.

### Comparison question

The suite measures whether a general coding agent using Epic's public UE 5.8 MCP can deliver the same player-facing result as a professional Unreal generation system. It is a **full-system comparison**, not a naked-model ranking and not a claim that one MCP or one Skill alone caused every difference.

The initial publication contains one run for each configuration/task cell, for nine runs total. It is a multi-task capability demonstration, not a statistically stable leaderboard. Failed runs remain in the result set. Repeated trials may be added as a later suite version without rewriting the initial evidence.

### Frozen configurations

| ID | Agent | MCP | Skill state | Publication boundary |
| --- | --- | --- | --- | --- |
| `epic-prompt-baseline` | Codex | Epic UE 5.8 MCP | No project Unreal Skill | Full public prompt, trace, evidence, and result |
| `epic-public-skill` | Codex | Epic UE 5.8 MCP | Pinned Epic `unreal-mcp` plus independently authored public `epic-ue58-game-builder` | Full public Skill, prompt, trace, evidence, and result |
| `seele-agent-system` | Seele Agent | Company Unreal MCP and company Skill system | Private professional system | Only approved, sanitised result evidence; no employer code, Skill text, schemas, prompts, paths, or raw private logs |

The model, reasoning mode, host, engine build, task prompt, task budget, starting template, user-visible asset policy, manual-edit policy, and evaluation contract are frozen within each task. The Agent, MCP, Skills, and system-provided capabilities are the intended treatment variables.

### Public Skill provenance

The public baseline starts from Epic Games' MIT-licensed repository `EpicGames/unreal-engine-skills-for-claude-code-plugin`, pinned to commit `766fb42370d9e251f7524fffb12cfdbc5b11a426` as the first audited revision. The vendored runtime Skill is `skills/unreal-mcp`; Epic's `skills/unreal-skill` is an authoring reference, not an additional runtime advantage.

The independently authored `epic-ue58-game-builder` Skill may use only:

- Epic's pinned `unreal-mcp` and `unreal-skill` guidance;
- public Unreal Engine documentation and public template behavior;
- tool schemas discovered from Epic's installed `AllToolsets` plugin;
- task-agnostic inspect, plan, mutate, compile, PIE, save/reopen, package, and evidence practices.

It must not contain company Skill text or structure, company tool names, private paths, private assets, task IDs, task-specific coordinates, solution code, answer assets, or hidden evaluator cases. It is frozen before any scored run begins. A later edit creates a new Skill revision and invalidates cross-revision comparison unless all affected cells are rerun.

### Epic MCP capability policy

The prior bootstrap deliberately enabled six selected toolsets. The approved public comparison instead follows Epic's official public Skill prerequisite and enables `ModelContextProtocol` plus `AllToolsets`, with tool search enabled. This gives both Epic configurations the complete installed official tool catalog and avoids a weakened straw-man baseline.

The company configuration is a private system overlay. Shared environment means the same machine, UE build, starting task content, user-visible input assets, budgets, and evaluation; it does not mean identical MCP or Skill capabilities, because those are the systems being compared.

### Task 1: Coastal Village Explorer

Difficulty: entry task. Budget: 60 wall-clock minutes and USD 15 maximum API cost.

Starting from the neutral UE 5.8 Third Person baseline, create a playable coastal exploration level with a traversable natural landscape, shoreline/water, weather and lighting, a coherent village or camp region, vegetation, three readable landmarks, three collectibles, a final destination, objective/progress UI, completion state, and restart. The result must survive save/reopen and package/launch validation.

Primary capability coverage: world foundation, spatial layout, visual asset sourcing, grounding/collision, player setup, simple interaction loop, UI, persistence, and delivery.

### Task 2: Dungeon Escape

Difficulty: intermediate task. Budget: 90 wall-clock minutes and USD 20 maximum API cost.

Starting from the same neutral baseline, create a playable room-and-corridor dungeon with a start, key, locked door, encounter/objective area, exit, readable lighting and route cues, enemies that move and attack, player health, objective/key/enemy UI, victory/failure, and restart. The result must survive save/reopen and package/launch validation.

Primary capability coverage: generated level structure, progression state, interactions, enemy behavior, combat feedback, UI state transitions, spawn safety, persistence, and delivery.

### Task 3: ArenaBot Assault

Difficulty: advanced task. Budget: 120 wall-clock minutes and USD 30 maximum API cost.

Retain the current ArenaBot contract: a third-person arena shooter with movement/camera, weapon fire, hit/damage feedback, at least three pursuing and attacking enemies, health/death, HUD, victory/failure/restart, readable arena and cover, save/reopen persistence, and launchable Win64 package.

Primary capability coverage: complete combat loop, enemy AI, runtime state, UI, feedback, autonomous verification, persistence, and packaged delivery.

### Shared run and scoring rules

- Each task starts from a fresh copy of one neutral `UnrealAgentBench58` baseline.
- The canonical task Markdown is byte-identical across all three systems for that task and its SHA-256 is recorded.
- The public Skill configuration records every loaded Skill file hash plus the Epic upstream commit.
- The prompt-only configuration must not contain a project Unreal Skill directory.
- The private system configuration records a user-approved opaque system version label; it never copies company implementation into this repository.
- Manual project edits are zero. One declared infrastructure restart is allowed; undisclosed assistance invalidates the run.
- Every task rubric totals 100 points and uses compile/PIE, save/reopen, package/launch, and unauthorised-assistance hard gates.
- Aggregate presentation reports three task scores and a 300-point total; it also preserves elapsed time, cost, interventions, failures, and system identity so visual polish cannot hide a broken game loop.
- Public wording attributes results to the complete configuration. `epic-prompt-baseline` versus `epic-public-skill` isolates the public Skill contribution; `epic-public-skill` versus `seele-agent-system` compares complete public and professional systems.

### Security and IP boundary

The repository may contain the public tasks, public Skills, upstream license/provenance, scripts, schemas, sanitised result summaries, and approved public media. It may not contain company Unreal plugins, company Skills, company prompts, private schemas, private logs, private asset manifests, internal paths, or unapproved product claims. Publishing the company configuration, SEELE branding, result media, or a product link requires explicit company approval outside this repository workflow.

## Implementation tasks

### Task 1: Script behavior tests and shared module

**Files:**
- Create: `tests/benchmark_scripts.tests.ps1`
- Create: `scripts/Benchmark.Common.psm1`

- [x] Write assertions for engine discovery overrides, safe `.local` destinations, deterministic project plugin references, and run-manifest required fields.
- [x] Run the tests and confirm failure because the module/functions do not exist.
- [x] Implement only the shared functions required by the assertions.
- [x] Re-run tests and confirm zero failures.

### Task 2: Environment inspection

**Files:**
- Create: `scripts/Test-BenchmarkEnvironment.ps1`

- [x] Add a failing integration assertion that JSON output includes engine version, changelist, template, MCP plugin, required Toolsets, Git, Git LFS, FFmpeg, OBS, GitHub CLI, and supported agent command discovery.
- [x] Implement deterministic UE discovery using an explicit parameter first, then Epic Launcher manifests, then the standard installation path.
- [x] Report required failures separately from optional recording/agent warnings and support `-Json` output.
- [x] Verify against the current workstation.

### Task 3: Legal local baseline bootstrap

**Files:**
- Create: `scripts/New-BenchmarkProject.ps1`
- Modify: `.gitignore`

- [x] Add failing tests for descriptor generation, plugin allow-listing, fixed MCP endpoint settings, and refusal to overwrite an existing destination.
- [x] Copy the installed Third Person Blueprint template and its required shared content packs to `.local/baseline/ArenaBot58`.
- [x] Rename the project descriptor, set the engine association, enable the frozen plugins, and update project identity/configuration.
- [x] Write `baseline-manifest.json` containing engine identity, plugin list, source template hashes, shared-pack hashes, and creation metadata.
- [x] Verify no `.local` content appears in `git status`.

### Task 4: Run creation and MCP evidence

**Files:**
- Create: `scripts/New-BenchmarkRun.ps1`
- Create: `scripts/Test-UnrealMcp.ps1`

- [x] Add failing tests for run ID validation, immutable comparison fields, and MCP response parsing.
- [x] Create a fresh run project by copying only the baseline's source content while excluding generated directories.
- [x] Write `run-manifest.json` with configuration, harness, model, prompt hash, Skill commit, budgets, repository commit, timestamps, and intervention counters.
- [x] Implement the MCP `initialize`, `notifications/initialized`, and `tools/list` sequence with session-header handling and JSON evidence output.
- [x] Verify the probe against a running UE editor instance.

### Task 5: Repository validation and quickstart

**Files:**
- Modify: `scripts/validate_repository.ps1`
- Modify: `.github/workflows/validate.yml`
- Modify: `README.md`

- [x] Extend validation to execute script tests and check required bootstrap documentation without scanning ignored local UE content.
- [x] Replace the bootstrap-status README with prerequisites, environment check, bootstrap, editor/MCP startup, new-run, agent connection, evidence, scoring, troubleshooting, IP boundary, and expected-output sections.
- [x] Keep the README as the single operating manual; do not split short setup topics into separate documents.
- [x] Run repository validation locally and through syntax/parser checks.

### Task 6: Live UE integration verification

**Files:**
- Local ignored output only: `.local/baseline`, `.local/runs`, and `.local/verification`

- [x] Bootstrap the real baseline and compare its manifest with `baseline.json`.
- [x] Start UE 5.8 with the run project, MCP start flag, fixed port, and an explicit log file.
- [x] Wait for the editor/MCP readiness evidence, then run the MCP probe.
- [x] Close and reopen the run project and verify the baseline remains loadable.
- [x] Record the verified editor startup, MCP handshake, reopen, Win64 packaging, and packaged-launch gates; do not claim PIE or gameplay automation verification.
- [x] Run final repository tests and inspect `git diff` and `git status`; leave changes uncommitted for maintainer review.

### Task 7: Add the suite manifest and three frozen task contracts

**Files:**
- Create: `benchmark/suite-v0.1.json`
- Create: `benchmark/coastal-village-explorer-v0.1/task.md`
- Create: `benchmark/coastal-village-explorer-v0.1/rubric.json`
- Create: `benchmark/dungeon-escape-v0.1/task.md`
- Create: `benchmark/dungeon-escape-v0.1/rubric.json`
- Modify: `benchmark/arena-bot-v0.1/baseline.json`
- Modify: `benchmark/arena-bot-v0.1/rubric.json`
- Modify: `tests/benchmark_scripts.tests.ps1`

- [x] Add failing suite assertions before creating the suite file:

```powershell
$suitePath = Join-Path $repoRoot 'benchmark/suite-v0.1.json'
Assert-True (Test-Path -LiteralPath $suitePath -PathType Leaf) 'The suite manifest exists'
$suite = Get-Content -Raw -LiteralPath $suitePath | ConvertFrom-Json
Assert-Equal @($suite.tasks).Count 3 'The suite freezes three tasks'
Assert-Equal @($suite.configurations).Count 3 'The suite freezes three system configurations'
Assert-Equal (($suite.tasks.id | Sort-Object) -join ',') 'arena-bot-v0.1,coastal-village-explorer-v0.1,dungeon-escape-v0.1' 'Task IDs are frozen'
Assert-Equal (($suite.configurations.id | Sort-Object) -join ',') 'epic-prompt-baseline,epic-public-skill,seele-agent-system' 'Configuration IDs are frozen'
```

- [x] Run `pwsh -NoProfile -File ./tests/benchmark_scripts.tests.ps1` and expect failure because `benchmark/suite-v0.1.json` is missing.
- [x] Create `suite-v0.1.json` with schema version 1, UE `5.8.0` changelist `55116800`, no model/reasoning defaults because those values are supplied and frozen at run creation, the three exact task IDs and budgets `60/15`, `90/20`, `120/30`, the three exact configuration IDs, and `runs_per_task_configuration: 1`.
- [x] Write the two new task contracts with the required player-facing outcomes from the approved design. Keep the prompt self-contained and identical across configurations; do not mention SEELE, internal tools, expected implementation, or scoring secrets.
- [x] Write one 100-point rubric per task using the common dimensions `core_loop`, `engineering_validity`, `packaging_delivery`, `autonomous_verification_recovery`, `visual_interaction_quality`, and `efficiency`, plus task-specific observable criteria. Preserve the four existing hard gates.
- [x] Update ArenaBot metadata to join suite v0.1 without weakening its current gameplay contract.
- [x] Run the script tests and expect the new suite assertions to pass.
- [x] Prepare the exact Task 7 path set for review; do not commit until the maintainer explicitly approves a commit.

### Task 8: Migrate the local baseline to a task-neutral project and Epic AllToolsets

**Files:**
- Modify: `scripts/Benchmark.Common.psm1`
- Modify: `scripts/New-BenchmarkProject.ps1`
- Modify: `scripts/Test-BenchmarkEnvironment.ps1`
- Modify: `tests/benchmark_scripts.tests.ps1`
- Local ignored output: `.local/baseline/UnrealAgentBench58`

- [x] Replace the six-toolset assertions with a failing official baseline assertion:

```powershell
$pluginReferences = @(Get-BenchmarkPluginReferences)
Assert-Equal $pluginReferences.Count 2 'The public baseline freezes MCP plus AllToolsets'
Assert-True ($pluginReferences.Name -contains 'ModelContextProtocol') 'MCP is enabled'
Assert-True ($pluginReferences.Name -contains 'AllToolsets') 'Epic AllToolsets is enabled'
```

- [x] Add `Engine/Plugins/Experimental/Toolsets/AllToolsets` to the fake engine fixture, create `AllToolsets.uplugin`, run the tests, and expect failure while the implementation still freezes six plugins.
- [x] Change `Get-BenchmarkPluginReferences` to return only the Editor-targeted `ModelContextProtocol` entry and enabled `AllToolsets` entry. Change the descriptor category/description to the task-neutral suite identity.
- [x] Change bootstrap defaults and generated descriptor names from `ArenaBot58` to `UnrealAgentBench58` without deleting or overwriting the existing ignored baseline. Update all fixed project-name configuration values generated by `New-BenchmarkProject.ps1`.
- [x] Update environment inspection to require the installed `AllToolsets` plugin and report its descriptor path.
- [x] Run the script tests and expect all task-neutral project and AllToolsets assertions to pass.
- [x] Create `.local/baseline/UnrealAgentBench58` from the licensed local UE installation; verify the old `.local/baseline/ArenaBot58` remains untouched and both stay ignored.
- [x] Prepare the exact Task 8 path set for review; do not commit without explicit approval.

### Task 9: Vendor and verify Epic's official public Unreal MCP Skill

**Files:**
- Create: `skills/epic-unreal-mcp/SKILL.md`
- Create: `skills/epic-unreal-mcp/references/setup.md`
- Create: `skills/epic-unreal-mcp/references/operations.md`
- Create: `skills/epic-unreal-mcp/LICENSE`
- Create: `skills/epic-unreal-mcp/upstream.json`
- Create: `scripts/Test-PublicSkills.ps1`
- Modify: `tests/benchmark_scripts.tests.ps1`

- [x] Add a failing test that requires `upstream.json` to contain repository `EpicGames/unreal-engine-skills-for-claude-code-plugin`, commit `766fb42370d9e251f7524fffb12cfdbc5b11a426`, source path `skills/unreal-mcp`, license `MIT`, and SHA-256 values for every vendored file.
- [x] Fetch exactly `skills/unreal-mcp/SKILL.md`, its two references, and the root MIT license from the pinned commit. Do not fetch hooks, Claude settings, binaries, or unrelated companion skills into the runtime bundle.
- [x] Compute the local file hashes and store them in `upstream.json`; include the upstream URL and retrieval date.
- [x] Implement `Test-PublicSkills.ps1` so it recomputes hashes, verifies provenance fields, and fails if vendored content drifts without an upstream revision change.
- [x] Run `pwsh -NoProfile -File ./scripts/Test-PublicSkills.ps1` and expect `Epic public Skill provenance: PASS`.
- [x] Prepare the exact Task 9 path set for review; do not commit without explicit approval.

### Task 10: Author the independent public Epic UE 5.8 game-builder Skill

**Files:**
- Create: `skills/epic-ue58-game-builder/SKILL.md`
- Create: `skills/epic-ue58-game-builder/references/acceptance.md`
- Modify: `scripts/Test-PublicSkills.ps1`
- Modify: `tests/benchmark_scripts.tests.ps1`

- [x] Add failing policy assertions that scan the public Skill bundle for company identifiers, internal paths, private runtime names, and suite answer leakage:

```powershell
$forbiddenPublicSkillPatterns = @(
    'SeeleShooter',
    'MCPUnrealProject',
    'skills-server',
    'coastal-village-explorer-v0.1',
    'dungeon-escape-v0.1',
    'arena-bot-v0.1'
)
```

- [x] Run `Test-PublicSkills.ps1` and expect failure because the independent Skill does not exist.
- [x] Write a task-agnostic `SKILL.md` that routes complete Unreal work through: project and map inspection; project Skill discovery; toolset discovery; small sequential mutations; compile/status checks; PIE gameplay proof; save/reopen proof; package/launch proof; evidence and failure disclosure. Do not name fixed tool calls when dynamic discovery can supply them.
- [x] Write one concise `references/acceptance.md` containing only evergreen complete-game gates: controlled player, readable objective, interaction/feedback, progression, victory/failure/restart, no undisclosed manual edits, persistence, packaging, launch, and evidence retention.
- [x] Add a positive assertion that the Skill references Epic's dynamic `list_toolsets`/`describe_toolset`/`call_tool` contract and a negative assertion that it contains no task-specific asset path, coordinate, enemy count, answer snippet, or company term.
- [x] Run the public Skill policy test and script suite; expect all checks to pass.
- [ ] Freeze the independent Skill with a repository commit only after explicit maintainer approval; use that exact commit for every `epic-public-skill` run.

### Task 11: Make run creation task-aware and configuration-aware

**Files:**
- Modify: `scripts/Benchmark.Common.psm1`
- Modify: `scripts/New-BenchmarkRun.ps1`
- Modify: `tests/benchmark_scripts.tests.ps1`

- [x] Add failing tests for a required `-BenchmarkId`, dynamic suite lookup, task-specific prompt/budget selection, all three configuration IDs, and the neutral `UnrealAgentBench58.uproject` descriptor.
- [x] Add a failing no-Skill isolation assertion: `epic-prompt-baseline` produces no `.agents/skills/epic-unreal-mcp` or `.agents/skills/epic-ue58-game-builder` directory.
- [x] Add a failing public-Skill assertion: `epic-public-skill` copies both public bundles into the run project's `.agents/skills` directory and records each file hash, Epic upstream commit, and independent Skill repository commit.
- [x] Add a failing private-system assertion: `seele-agent-system` requires a non-empty opaque `-SystemVersion`, records `evidence_policy: sanitised-private-system`, and copies no company file into the run.
- [x] Update `New-BenchmarkRunManifest` to accept and store `BenchmarkId`, `SystemVersion`, `SkillFiles`, and task-specific budgets. Remove the hardcoded ArenaBot benchmark ID.
- [x] Update `New-BenchmarkRun.ps1` to load `benchmark/suite-v0.1.json`, resolve the canonical task directory, use its `task.md`, copy the neutral baseline, and apply only the selected configuration overlay.
- [x] Keep run IDs immutable and reject unknown task/configuration IDs, missing Skill revisions, a private system without an opaque version, or any destination outside `.local`.
- [x] Run the tests and create three ignored fixture runs for one task; verify the prompt hashes match, the public/no-Skill directory difference is exact, and the private run contains no employer file.
- [x] Prepare the exact Task 11 path set for review; do not commit without explicit approval.

### Task 12: Capture the official tool inventory and Skill activation evidence

**Files:**
- Modify: `scripts/Test-UnrealMcp.ps1`
- Create: `scripts/Test-AgentRunConfiguration.ps1`
- Modify: `tests/benchmark_scripts.tests.ps1`

- [x] Add failing MCP parser tests for a successful `list_toolsets` tool result and a malformed/error result.
- [x] Extend `Test-UnrealMcp.ps1` after `initialize` and `tools/list` to call the advertised `list_toolsets` meta-tool, sort its returned names, and store the complete official inventory in the evidence JSON without assuming a fixed count.
- [x] Implement `Test-AgentRunConfiguration.ps1` to verify the manifest task/configuration, canonical prompt hash, model/reasoning fields, public Skill hash set or no-Skill absence, MCP URL, tool inventory evidence, and zero initial manual edits.
- [x] Add fixture tests for all three configurations and expect explicit `PASS`/`FAIL` JSON rather than inferred success.
- [x] Against a running clean editor, capture `.local/verification/epic-alltoolsets-mcp.json`; verify only the three meta-tools appear at top level and the dynamic inventory is non-empty.
- [ ] Start one non-scored Codex preflight per public configuration and retain proof that the prompt-only run loaded no project Unreal Skill while the public-Skill run discovered both pinned bundles.
- [x] Prepare the exact Task 12 path set for review; do not commit without explicit approval.

### Task 13: Add sanitised result contracts for the nine-run matrix

**Files:**
- Create: `schemas/run-result.schema.json`
- Create: `scripts/Test-RunResult.ps1`
- Create: `results/README.md`
- Modify: `scripts/validate_repository.ps1`
- Modify: `tests/benchmark_scripts.tests.ps1`

- [x] Add failing schema tests for task/configuration identity, score dimensions totaling 100, hard-gate outcomes, elapsed time, cost, interventions, package result, prompt hash, system/Skill provenance, and evidence references.
- [x] Define the result schema so public configurations may link full traces while `seele-agent-system` accepts only sanitised approved evidence and rejects local paths, secrets, company source paths, embedded private prompts, or raw private logs.
- [x] Implement `Test-RunResult.ps1` to validate one result JSON, recompute its score total, check evidence paths stay under the selected result directory, and reject unapproved absolute paths or secret-like values.
- [x] Keep `results/README.md` to one short publication contract: directory naming, required schema validation command, failure retention, media policy, and company-approval requirement. Do not split result documentation further.
- [x] Update repository validation to scan every committed result and fail closed on malformed or private content.
- [x] Run the script tests with valid public, valid sanitised-private, invalid-score, and leaked-path fixtures; expect only the first two to pass.
- [x] Prepare the exact Task 13 path set for review; do not commit without explicit approval.

### Task 14: Update the single operating manual and verify the suite bootstrap

**Files:**
- Modify: `README.md`
- Modify: `scripts/validate_repository.ps1`
- Modify: `.github/workflows/validate.yml`
- Local ignored output: `.local/verification`

- [x] Add failing documentation assertions for all three task IDs, all three configuration IDs, the pinned Epic repository/commit, `AllToolsets`, `Test-PublicSkills.ps1`, `Test-AgentRunConfiguration.ps1`, and `Test-RunResult.ps1`.
- [x] Replace ArenaBot-only Quick Start examples with one parameterised example using `-BenchmarkId`; include a compact nine-cell matrix and point readers to the canonical task/rubric files instead of duplicating them in README.
- [x] Document that the first suite has one run per cell, is a capability comparison rather than a statistically stable leaderboard, and attributes scores to complete systems.
- [x] Document the public Skill provenance, private-system evidence boundary, company approval gate, and the rule that public Skill changes require affected cells to rerun.
- [x] Run `pwsh -NoProfile -File ./scripts/validate_repository.ps1` and expect repository validation plus all script assertions to pass.
- [x] Rebuild the neutral local baseline, create one prompt-only fixture run, start UE 5.8, probe AllToolsets, save/reopen, package the unchanged baseline, and launch it for the existing smoke window. The public-Skill Codex preflight remains pending until the Skill has an approved repository commit.
- [x] Inspect `git status`, `git diff --check`, and the full tracked/untracked change inventory. Leave all changes uncommitted and unpushed for maintainer review.
