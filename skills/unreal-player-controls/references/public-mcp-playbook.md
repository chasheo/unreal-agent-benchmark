# Public MCP playbook: player controls

This playbook authors a real Enhanced Input path. Creating `InputAction` and `InputMappingContext` assets alone is incomplete: the runtime must install the context, bind actions, possess the intended pawn, and produce visible motion from physical input.

## Toolset search terms

Search `input`, `enhanced input`, `mapping context`, `pawn`, `character`, `controller`, `possession`, `camera`, `game mode`, `blueprint`, `runtime value`, `PIE`, and `logs`. Begin with `list_toolsets`; use `describe_toolset` on every candidate and only then use `call_tool` with the returned schema.

Likely Epic names include `EditorToolset.BlueprintTools`, `EditorToolset.AssetTools`, `EditorToolset.ObjectTools`, `EditorToolset.SceneTools`, `EditorToolset.EditorAppToolset`, and `EditorToolset.LogsToolset`. Also search registered extension Toolsets for `InputService`.

## Applicable public MCPs

| Surface | Use it for |
| --- | --- |
| Epic native MCP | Discover assets/classes, author and compile Blueprint graphs, inspect defaults, start PIE, capture and read logs. |
| Epic-registered extension Toolsets | `InputService` creation and readback of actions, contexts, keys, modifiers, and triggers. |
| db-lyon UE MCP | Typed `gameplay` actions such as `create_input_action`, `create_input_mapping`, `read_imc`, `add_imc_mapping`, `get_applied_imcs`, `get_framework_info`; `editor.get_pie_pawn` and runtime reads. |
| SoftUEBridge | PIE lifecycle, screenshots, logs, and secondary runtime inspection. Its injected `trigger-input` is diagnostic only and cannot prove physical controls. |
| unreal-api-mcp | Confirm UE 5.8 C++ signatures/includes before native fallback. |

## Mutation sequence

1. Read current level framework classes, world GameMode override, real PlayerStart, pawn/controller defaults, existing input assets, and Blueprint/C++ implementation. Do not create parallel defaults without explaining why reuse is impossible.
2. Discover exact schemas with `list_toolsets` -> `describe_toolset` -> `call_tool`. On db-lyon, search its semantic tool catalog before selecting `gameplay`, `blueprint`, or `editor` actions.
3. Create or reuse actions and one mapping context; add keyboard/mouse mappings and any required modifiers/triggers.
4. Author the runtime half: install the mapping context through the local player's Enhanced Input subsystem, bind actions on the possessed pawn/controller, and route handlers to movement, look, jump, interaction, or restart outcomes.
5. Set the GameMode/default pawn/controller and PlayerStart path only after reading their current values. Compile every touched Blueprint or native target, save assets and level, and stop at the first compile failure.
6. Start PIE. Read the controlled pawn and applied mapping contexts before behavioral tests. Test physical keyboard/mouse in a focused PIE or packaged window using `snippets/physical-input-smoke.md`.

## Readback

- Asset readback: `InputService.GetInputActionInfo`, `GetMappingContextInfo`, `GetMappings`, modifiers/triggers, or db-lyon `gameplay.read_imc`.
- Graph/default readback: Epic Blueprint/Object tools or db-lyon `blueprint.read`, `read_graph_summary`, `get_execution_flow`, and `get_component_property`.
- Runtime readback: db-lyon `editor.get_pie_pawn`, `gameplay.get_applied_imcs`, `editor.get_runtime_value(s)`, `level.read_actor_motion`, plus PIE logs and captures.
- Reopen readback: reload the map/assets and repeat the above queries. A successful mutation response is not evidence that it persisted.

## C++ fallback

Use a small project-owned Character/Controller class when graph authoring cannot express reliable binding. Query UE 5.8 APIs first, then implement `SetupPlayerInputComponent`, mapping-context installation in the appropriate local-player lifecycle, visible handlers, and explicit restart. Compile through Live Coding only when safe; otherwise build the Editor target and restart. Blueprint children should hold tunable assets, not duplicate binding logic.

## Blueprint fallback

Use typed Blueprint graph tools to create nodes and connections, compile, then re-read the graph. Prefer a single Controller/Pawn owner. Required graph evidence includes mapping-context installation, Enhanced Input action events, movement/look calls, jump start/stop, and restart routing. A graph with unconnected nodes or unresolved pins is failure.

## Audited Python fallback

Use Python only for editor asset/default operations that typed tools cannot perform. First discover Python modules/classes/functions, record why every typed candidate is insufficient, execute the smallest idempotent script, capture script text/hash/stdout/error, then read the asset back through a typed tool. Python cannot prove runtime keyboard focus, possession, or physical input.

## Reusable probe

Adapt `snippets/physical-input-smoke.md` after compile and again on the packaged executable. Do not substitute MCP input injection, pawn teleport, or direct property mutation for an operating-system keyboard/mouse test.
