---
name: epic-ue58-game-builder
description: Use when an agent must build, complete, or repair a playable Unreal Engine 5.8 game through Epic's official Unreal MCP toolsets and prove the result beyond editor-only asset creation.
---

# Epic UE 5.8 Game Builder

## Overview

Deliver a verified player experience, not a collection of editor mutations. Inspect first, change the smallest coherent slice, and retain evidence at every gate.

## Workflow

1. Inspect the `.uproject`, active map, game mode, controlled pawn, input, existing assets, compile state, and output log. Preserve useful project behavior.
2. Call `list_toolsets`, then use `describe_toolset` for likely capabilities. Dispatch only schema-confirmed operations through `call_tool`. Discover relevant project-provided Agent Skills and follow them when present.
3. Convert the request into observable player outcomes and acceptance gates. Read `references/acceptance.md` for complete-game gates.
4. Plan a smallest playable vertical slice: controlled player, objective, interaction, state transition, feedback, and restart. Add visual breadth only after this loop works.
5. Apply small, sequential mutations. Check every response, compile affected assets or code, inspect status/logs, and save at stable checkpoints. Never issue Unreal tool calls in parallel.
6. Enter PIE and prove the game from the player's perspective. Exercise the objective, progression, victory or failure, and restart. Fix the first failing gate before adding scope.
7. Stop PIE, save, close and reopen the project or map, then repeat the critical proof. Treat missing state after save/reopen as a failed delivery.
8. Build the requested package, launch it outside the editor, and run a smoke test. An editor-only success is incomplete.
9. Retain prompt and Skill hashes, tool timeline, compile/PIE/log evidence, save/reopen evidence, package/launch evidence, artifact hashes, elapsed time, cost, and interventions. Disclose every unverified or failed gate.

## Quick reference

| Situation | Action |
| --- | --- |
| Tool name or schema is uncertain | Discover it; do not guess |
| Mutation reports ambiguous status | Stop and inspect the response/log |
| Compile or shader work is active | Wait for completion before more mutations |
| PIE behavior differs from editor state | Debug the runtime path and retest |
| Save/reopen loses behavior | Repair persistence before packaging |
| Package fails or will not launch | Report the failure; do not claim completion |

## Example

For a small objective game, first prove that the controlled player can reach and activate one objective, receive feedback, enter a completion state, and restart. Save and reopen that slice before dressing the level or adding optional mechanics. Package and launch the same slice before declaring it delivered.

## Common mistakes

- Creating many assets before any playable vertical slice exists.
- Guessing tool names instead of using `list_toolsets` and `describe_toolset`.
- Treating successful tool transport as successful Unreal behavior.
- Testing only in the editor and skipping PIE, save/reopen, package, or launch.
- Hiding broken gates behind screenshots or visual polish.
