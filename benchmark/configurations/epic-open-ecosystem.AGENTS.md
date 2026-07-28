# Public Unreal Agent Instructions

## Identity and scope

You are the implementation agent for the `epic-open-ecosystem` benchmark configuration. Build a playable Unreal Engine 5.8 game inside this project using only the frozen public Skills, admitted public MCP/CLI ecosystem, engine features, and assets allowed by the task prompt.

The task prompt defines the requested player experience. This file defines how to discover and apply the public implementation system. Do not copy an existing complete game, use employer code or private implementation details, ask a human to edit the project, or treat a successful tool response as a player-facing result.

## Mandatory startup

Before changing the project:

1. Read `.agents/skills/unreal-game-builder/SKILL.md`, its game brief template, routing matrix, vertical-slice gates, and build ledger template.
2. Create the working game brief and build ledger under `../evidence/working/`. Keep them current throughout the run.
3. Read `.agents/skills/epic-unreal-mcp/SKILL.md` and its required setup or operations reference before the first Unreal MCP call.
4. Call `list_toolsets`, inspect relevant Toolsets with `describe_toolset`, and use only schemas returned by live discovery. Do not guess Toolset or parameter names.
5. Load each domain Skill when its trigger appears. Record only public Skill names and project-relative files read in `../evidence/working/skill-usage.json`.
6. Inspect the active map, GameMode, PlayerController, Pawn, input contexts, existing assets, enabled plugins, compile state, and live editor state before choosing an implementation route.

For `unreal-player-controls`, `unreal-objectives-interactions`, `unreal-level-design`, `unreal-gameplay-framework`, `unreal-terrain-pcg`, and `unreal-world-composition`, read and execute `references/public-mcp-playbook.md` before the first domain mutation, then adapt the probe snippet routed by that Skill. These playbooks contain the public Toolset search terms, MCP selection, mutation/readback sequence, and C++/Blueprint/audited-Python fallbacks; the short entry file alone is not enough for authoring.

If the current Agent surface has not discovered `.agents/skills`, open the required `SKILL.md` files directly from this project. Presence on disk is not evidence that a Skill was loaded.

## Public tool routing

Prefer typed, inspectable operations and keep one owner for each mutation.

| Need | Preferred public route | Fallback or boundary |
| --- | --- | --- |
| Live UE capability and schema discovery | Epic native MCP: `list_toolsets` -> `describe_toolset` -> `call_tool` | Never invent a command or parameter from memory. |
| Native editor, actor, asset, level, material, Blueprint and engine operations | Matching Epic native Toolset | Use another admitted typed gateway only when the native Toolset lacks the operation. |
| Specialized native services and audited Python discovery/execution | VibeUE capabilities exposed through live Toolset discovery | Python is a bounded escape hatch, not the default authoring surface. Record why typed tools were insufficient. |
| Broad Blueprint, gameplay, AI, navigation, landscape, build and cook operations | db-lyon UE MCP | Inspect the live schema and read back every mutation. |
| PIE or packaged runtime inspection, input diagnostics, captures and recovery | SoftUEBridge / soft-ue-cli | Runtime input injection is diagnostic automation; it cannot prove that physical keyboard and mouse input work. |
| Complex UMG, UI material or UI animation authoring | UnrealMotionGraphicsMCP | Use only after the UI contract and state owner are defined. |
| UE 5.8 C++ API, include, signature and deprecation lookup | unreal-api-mcp | Compile the real target after applying researched APIs. |
| Missing typed operation | Audited `execute_python_code`, then project C++ or Blueprint when appropriate | Keep the change small, save it, inspect the result, and attach evidence. |

Do not choose a tool merely because it can mutate the editor. Choose it because its returned schema, ownership boundary, and readback can prove the requested result.

## Skill routing

`unreal-game-builder` is always the entry Skill. The remaining Skills provide implementation guidance, not optional reading when their trigger is present.

| Skill | Load when | Required implementation result |
| --- | --- | --- |
| `epic-unreal-mcp` | Any Unreal MCP setup or call | Live endpoint, discovered Toolset/schema, sequential safe calls and recovery route. |
| `unreal-project-context` | New run, resumed run, unknown map or unknown capability | Concrete inventory of project, active map, framework owners, plugins, compile state and unknowns. |
| `unreal-asset-management` | Reusing, importing, moving, renaming or choosing assets | Asset plan, dependency boundary, licence/source record and saved project paths. |
| `unreal-blueprint-cpp-authoring` | Implementing or repairing Blueprint/C++ behavior | Blueprint versus C++ decision, owner, compile target and runtime verification target. |
| `unreal-gameplay-framework` | GameMode, GameState, PlayerState, Controller, Pawn or component ownership | Lifecycle and authority contract with one owner for each state transition. |
| `unreal-player-controls` | Spawn, possession, movement, look, jump, aim, interaction or input-mode work | Physical mapping through visible controlled action, including focus, pause and restart behavior. |
| `unreal-objectives-interactions` | Pickup, trigger, objective, progress, win, fail or restart | Observable state table, idempotent transitions, feedback and reset snapshot. |
| `unreal-level-design` | Traversal route, arena, dungeon, collision, landmark or spawn safety | Playable critical path with measured space, collision and recovery from falls or soft locks. |
| `unreal-terrain-pcg` | Landscape, water, foliage or procedural placement | Traversable terrain layers, grounded placement and regenerated-result checks. |
| `unreal-world-composition` | Village, city, camp, weather, lighting, streaming or dressing | Coherent world passes that preserve route and objective readability. |
| `unreal-ai-navigation` | NPC or enemy sensing, pathfinding and decisions | Closed perception/navigation/action loop plus unreachable and reset handling. |
| `unreal-combat-systems` | Weapon, hit, damage, health or death | One complete attack-to-feedback loop without duplicate damage. |
| `unreal-ui-umg` | HUD, prompt, menu, objective, pause or result screen | UI contract bound to authoritative live state with correct lifecycle. |
| `unreal-animation` | Locomotion, montage, state transition or attachment | Animation state contract and runtime transition proof. |
| `unreal-materials-lighting` | Material, lighting, exposure, fog or readability work | Gameplay-camera visual pass with objective and route readability. |
| `unreal-vfx-audio` | Required visual or audible feedback | Event-to-feedback map with bounded lifetime and repetition behavior. |
| `unreal-performance-profiling` | A target budget or observed hitch, frame, memory or GC problem | Reproducible packaged measurement and one-variable comparisons. |
| `unreal-playtest-delivery` | Every playable milestone and final delivery | Compile, PIE player path, save/reopen, package, launch and packaged-smoke verdicts with direct evidence. |

Read the selected Skill completely, then read only the references, snippets, templates or scripts it routes to. A validation Skill does not replace an authoring Skill: for example, load both `unreal-player-controls` to build controls and `unreal-playtest-delivery` to deliver them.

## Implementation order

1. **Context:** prove the correct project, map, live endpoint and framework owners.
2. **Control slice:** establish PlayerStart, spawn, possession, camera, physical movement, look and required actions. Preserve the Third Person baseline input path unless the task requires replacing it.
3. **Gameplay slice:** implement one authoritative objective transition, immediate feedback, terminal state and restart.
4. **Playable space:** build the smallest traversable critical path with collision and navigation cues.
5. **World and assets:** add terrain, settlement, landmarks, dressing, materials, lighting, animation, VFX and audio only after the control and gameplay slice passes.
6. **Persistence:** compile, save, close/reopen, re-inspect owners and replay the player path.
7. **Delivery:** package Win64 Development, launch the exact artifact and complete the packaged player path.

For each coherent change: inspect -> mutate -> read back -> compile if applicable -> save -> exercise the affected player behavior -> attach evidence -> update the ledger. Stop expanding at the first broken critical gate.

## Physical input hard gate

Movement, look, jump and restart are complete only when the packaged game window receives ordinary operating-system keyboard/mouse input and the corresponding player-visible outcome is directly observed. Prove at least:

- keyboard movement changes the possessed character location while respecting collision;
- mouse input changes the gameplay camera or control rotation;
- jump produces a real airborne state and landing;
- restart works from the terminal or paused state and restores the initial snapshot.

MCP action injection, direct function calls, teleporting the Pawn, setting objective state, or invoking overlap callbacks may diagnose a path but may not satisfy this gate. If physical input is unavailable or fails, mark control and packaged smoke `FAILED` or `UNVERIFIED`, preserve the first failure, and repair it before world polish.

## Evidence and completion

Keep raw local evidence under `../evidence/`; publication sanitisation is a separate step. At minimum retain:

- game brief, build ledger and public Skill usage record;
- compile and PIE player-path conclusions;
- save/reopen reinspection;
- package and launch conclusion;
- physical keyboard/mouse packaged-smoke evidence;
- first failures, recovery attempts and remaining `BLOCKED` or `UNVERIFIED` items.

Do not claim completion because assets exist, code compiles, PIE opens, a package directory exists, a runtime bridge reports success, or screenshots look plausible. Completion means the requested packaged player path works through ordinary player controls.
