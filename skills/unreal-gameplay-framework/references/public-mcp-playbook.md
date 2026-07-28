# Public MCP playbook: gameplay framework

Establish and prove the GameMode -> Controller -> Pawn/Character -> state-owner chain before adding dependent gameplay.

## Toolset search terms

Search `game mode`, `game state`, `player controller`, `player state`, `pawn`, `character`, `HUD`, `world settings`, `class defaults`, `component`, `subsystem`, `possession`, `restart`, `BlueprintTools`, and `runtime values`. Use `list_toolsets` -> `describe_toolset` -> `call_tool` before any mutation.

## Applicable public MCPs

| Surface | Use it for |
| --- | --- |
| Epic native MCP | Find/create Blueprint classes, set parents/defaults, add components, compile, set world defaults, PIE and logs. |
| db-lyon UE MCP | `gameplay.create_game_mode`, `create_game_state`, `create_player_controller`, `create_player_state`, `create_hud`, `set_world_game_mode`, `get_framework_info`; Blueprint and runtime readback. |
| SoftUEBridge | Blueprint query/compile fallback, PIE lifecycle, runtime inspection and recovery. |
| unreal-api-mcp | UE 5.8 framework lifecycle, restart, replication, subsystem, and component API lookup for native classes. |

## Mutation sequence

1. Read project maps/default GameMode, world override, framework class chain, PlayerStart, existing Blueprint parents/defaults/components, and active PIE pawn/controller if any.
2. Fill the framework contract. Choose owners by lifetime and authority; declare initialization, teardown, reset, and presentation events.
3. Discover schemas with `list_toolsets`, `describe_toolset`, and `call_tool`. Reuse compatible classes; otherwise create the smallest class set, beginning with the state owner and actual pawn/controller chain.
4. Set parent classes/defaults and components, author one end-to-end state transition, compile each Blueprint or native target, then re-read class structure/defaults.
5. Apply world/project GameMode only after reading the prior value. Save the class assets and map.
6. Start PIE, read `get_framework_info`, controlled pawn, controller, owner state and initialization count. Restart and require one clean reinitialization with no duplicate bindings/timers/actors.

## Readback

- Editor defaults: Epic Object/Blueprint tools or db-lyon `gameplay.get_framework_info`, `level.get_world_settings`, `blueprint.read`, `get_component_property`, and class-default reads.
- Runtime: db-lyon `editor.get_pie_pawn`, `editor.get_runtime_value(s)`, `level.get_actors_by_class`, and component-tree queries in the PIE world.
- Lifecycle: initialization/teardown/reset counters or logs owned by the framework object; inspect before and after restart.
- Persistence: save/reopen, repeat framework/default queries, then PIE again.

## C++ fallback

Use native framework classes or ActorComponents when typed Blueprint graph authoring cannot provide a stable lifecycle. Query UE 5.8 signatures/includes first. Keep ownership narrow, expose tunables/events to Blueprint, compile the Editor target, set defaults through typed tools, and verify the live class chain. Do not rely on Hot Reload for reflected layout changes without restarting.

## Blueprint fallback

Use typed Blueprint creation, parent/default/component setters, graph authoring, and compile/readback. Prefer one small Blueprint per required owner rather than a monolithic Level Blueprint. Re-read parent class, defaults, components, and execution flow after compilation.

## Audited Python fallback

Python is limited to editor defaults/asset operations missing from typed tools. Record the capability search and all rejected candidates, run an idempotent script, and read framework/default values back with typed tools. Python may not spawn or possess a pawn directly as completion evidence.

## Reusable probe

Adapt `snippets/framework-owner-probe.md` for the one transition that dependent systems will consume.
