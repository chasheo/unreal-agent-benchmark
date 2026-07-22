---
name: unreal-game-builder
description: Use when building, completing, or repairing a playable Unreal Engine game or vertical slice that spans several gameplay, world, presentation, testing, and delivery domains.
---

# Unreal Game Builder

Build a verified player experience, not a pile of editor mutations. Keep one build ledger, prove the smallest complete loop first, and stop expansion at the first broken critical gate.

## Start

1. Follow `epic-unreal-mcp` for live Toolset discovery, schema confirmation, sequential calls, save safety, and compile waits.
2. Read `assets/templates/game-brief.md` and fill it from observable player outcomes.
3. Read `references/routing-matrix.md` and load only the domain Skills required by the brief.
4. Read `references/vertical-slice-gates.md`, then create a working ledger from `assets/templates/build-ledger.md`. Use `scripts/New-UnrealGamePlan.ps1` when a filesystem plan artifact is useful.

## Build order

1. Use `unreal-project-context` and `unreal-asset-management` before choosing new assets or architecture.
2. Use `unreal-blueprint-cpp-authoring` and `unreal-gameplay-framework` to establish state ownership and the implementation route.
3. Use `unreal-player-controls` and `unreal-objectives-interactions` to prove control, one objective transition, feedback, completion, and restart.
4. Use `unreal-level-design` to prove the player path. Add `unreal-terrain-pcg` and `unreal-world-composition` only when the requested world needs them.
5. Load `unreal-ai-navigation` and `unreal-combat-systems` only for required runtime challenges.
6. Load `unreal-ui-umg`, `unreal-animation`, `unreal-materials-lighting`, and `unreal-vfx-audio` for required player communication and presentation.
7. Use `unreal-performance-profiling` when measurement or a performance symptom justifies it.
8. Use `unreal-playtest-delivery` after every playable milestone and for final persistence/package proof.

## Mutation loop

For each ledger row: inspect the current target, make one coherent change, check the response, compile, save, exercise the affected runtime behavior, and attach evidence. Never parallelize Unreal calls or infer gameplay success from asset existence.

## Stop rules

- Wrong project/map, unclear state owner, or unknown required capability: stop and resolve context.
- Broken player control or core state transition: stop adding content.
- Broken critical path, collision, or navigation: return to blockout.
- PIE, save/reopen, package, or launch failure: preserve the first causal failure and repair it before polish.
- Missing direct proof: record `UNVERIFIED`, not complete.

## Output

Return the updated brief, ledger, changed asset/file list, failed and repaired gates, and remaining `BLOCKED` or `UNVERIFIED` outcomes. Completion requires the requested packaged player path, not merely editor success.
