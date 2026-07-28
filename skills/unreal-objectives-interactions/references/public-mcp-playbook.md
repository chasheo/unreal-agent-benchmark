# Public MCP playbook: objectives and interactions

Build one authoritative, observable state machine and one complete valid/invalid interaction path before multiplying objectives.

## Toolset search terms

Search `BlueprintTools`, `ActorTools`, `SceneTools`, `ObjectTools`, `DataTable`, `component`, `overlap`, `trace`, `interface`, `event dispatcher`, `game state`, `widget`, `runtime value`, `PIE`, and `logs`. Use `list_toolsets` -> `describe_toolset` -> `call_tool`; schemas from memory are not sufficient.

## Applicable public MCPs

| Surface | Use it for |
| --- | --- |
| Epic native MCP | Blueprint/component/interface authoring, actor placement, defaults, DataTables/DataAssets, UMG projections, PIE and logs. |
| db-lyon UE MCP | `blueprint` graph/variable/component authoring and readback, `level` placement/collision, `editor.invoke_function` and runtime-value reads. |
| SoftUEBridge | Runtime inspection, capture, Blueprint query/compile fallback, PIE recovery. |
| UnrealMotionGraphicsMCP | Complex objective HUD or prompt authoring after the state owner works without UI. |
| unreal-api-mcp | UE 5.8 overlap, interface, component, timer, restart, and delegate API lookup for native fallback. |

## Mutation sequence

1. Fill the objective state table. Read existing GameMode/GameState/PlayerState/Pawn/components, candidate interactables, collision channels, UI, and restart path.
2. Choose one authoritative owner and explicit states. Define request, eligibility, transition, feedback event, idempotence guard, and reset for both a valid and rejected interaction.
3. Discover live schemas. Prefer typed Blueprint authoring: create/reuse the owner, add state variables/functions/components, create interface or overlap/trace entry, connect the transition graph, and compile immediately.
4. Place exactly enough actors to exercise start -> progress -> terminal and one invalid request. Configure collision using typed collision operations, not visual proximity assumptions.
5. Connect UI/world feedback as a projection of owner state. Save, start PIE, invoke only legitimate player-facing paths, and repeat terminal inputs to prove idempotence.
6. Restart through the actual game path, save/reopen, and run again.

## Readback

- Structure: Epic Blueprint/Object tools or db-lyon `blueprint.read`, `list_variables`, `read_graph_summary`, `get_execution_flow`, and `get_dependencies`.
- World: db-lyon `level.get_outliner`, `get_actor_details`, `get_component_tree`, and bounds/collision reads.
- Runtime: db-lyon `editor.get_runtime_value(s)` or `invoke_function` only for observational getters; inspect owner state, progress, terminal count, interactable consumed/enabled state, and prompt projection.
- Persistence: compile response, saved asset readback, map reopen, and a second runtime probe.

## C++ fallback

When graph tooling cannot safely build the transition owner, create a focused ActorComponent or framework class with an enum state, guarded transition functions, delegates for presentation, and reset teardown. Query UE 5.8 signatures first. Expose only necessary BlueprintCallable/Assignable seams, compile, then keep placed actors and UI in Blueprint.

## Blueprint fallback

Create a Blueprint owner with explicit state variables and functions such as request, validate, transition, and reset. Use graph readback to prove every exec/data pin. Compile after each functional slice. Avoid Level Blueprint ownership unless the behavior is intentionally level-local and restart semantics are documented.

## Audited Python fallback

Python may place actors, set defaults, or create data assets when typed surfaces are missing. It must not directly set runtime objective state as proof. Record typed-tool search and rejection, execute an idempotent editor-only mutation, and read back through typed actor/asset queries.

## Reusable probe

Adapt `snippets/objective-runtime-probe.md` to the chosen owner. The probe must observe state rather than manufacture it.
