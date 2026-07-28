# Public MCP playbook: level design

Author a traversable blockout from measured player metrics. Do not begin art dressing until the real PlayerStart-to-goal route passes.

## Toolset search terms

Search `SceneTools`, `ActorTools`, `PrimitiveTools`, `StaticMeshTools`, `level`, `spawn actor`, `bounds`, `collision`, `line trace`, `navigation`, `volume`, `PlayerStart`, `viewport`, `capture`, and `PIE`. Use `list_toolsets`, then `describe_toolset`, then `call_tool` with the returned schema.

## Applicable public MCPs

| Surface | Use it for |
| --- | --- |
| Epic native MCP | Scene actor/primitive placement, transforms/bounds, asset selection, viewport capture, PIE and logs. |
| Epic-registered extension Toolsets | `MapBlockoutService` when available for bounded roads, POIs, stage snapshots, and materialized blockout passes. |
| db-lyon UE MCP | Typed `level.place_actor`, `get_actor_bounds`, `line_trace`, `snap_actor_to_floor`, batch placement, volumes, actor readback; `gameplay.rebuild_navigation`, `find_nav_path`, `project_to_nav`. |
| SoftUEBridge | Secondary batch placement, capture, PIE probe/recovery, runtime query. |
| unreal-api-mcp | UE 5.8 collision, navigation, level, and component API lookup for native fallback. |

## Mutation sequence

1. Read the controlled pawn capsule, movement/jump/camera metrics, PlayerStart bounds, objective positions, current actors, world settings, collision and navigation state.
2. Fill the level brief and mark start, goal, critical path, decisions, hazards, recovery, and exclusion zones.
3. Discover exact schemas through `list_toolsets` -> `describe_toolset` -> `call_tool`; on db-lyon, use semantic search before choosing `level` or `gameplay` actions.
4. Place a minimal primitive blockout in tagged, reversible batches. Read bounds after placement. Snap only actors intended to sit on traced ground.
5. Configure collision explicitly, place navigation bounds/modifiers as required, rebuild navigation, project checkpoints, and query paths. A nav-path result does not replace player traversal.
6. Start at the real PlayerStart and traverse to the goal using real controls. Capture decision points and failures. Repair geometry, then repeat save/reopen and traversal before dressing.

## Readback

- Structure: Epic Scene/Actor tools or db-lyon `level.get_outliner`, `get_actor_details`, `get_actor_bounds`, `get_component_tree`, and actor tags.
- Surface/collision: `level.line_trace`, component collision fields, spawn-clearance traces, and bounds comparisons.
- Navigation: db-lyon `gameplay.get_navmesh_info`, `project_to_nav`, `find_nav_path`, plus AI traversal where required.
- Runtime: `level.read_actor_motion`, PIE captures/logs, path duration and recovery evidence.
- Persistence: map save, reload, repeat outliner/bounds/path queries.

## C++ fallback

Use native code only for reusable procedural/blockout actors or measurement components that typed placement cannot express. Query UE 5.8 APIs, keep geometry parameters exposed, compile, place through a typed tool, and read component trees/bounds back. Do not hard-code a one-off level layout in C++.

## Blueprint fallback

Use construction-script or reusable blockout Blueprint actors for repeated assemblies. Author with typed Blueprint nodes, compile, place one instance, inspect component transforms/bounds, then expand. Keep gameplay collision visible and parameterized; do not hide an invalid path behind decorative meshes.

## Audited Python fallback

Python may perform deterministic batch placement when typed batch tools are insufficient. The script must use named/tagged owned actors, support dry-run or cleanup, avoid touching unrelated actors, record full code/output, and be followed by typed outliner/bounds/collision readback.

## Reusable probe

Adapt `snippets/critical-path-probe.md` before decoration and after every structural or navigation pass.
