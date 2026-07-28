# Public MCP playbook: terrain and PCG

Generate one bounded representative cell, read it back numerically, and prove traversal before expanding terrain, water, foliage, or PCG output.

## Toolset search terms

Search `LandscapeService`, `Landscape`, `height`, `slope`, `flatten`, `layer`, `material`, `spline`, `water`, `FoliageService`, `PCGToolset`, `PCG`, `volume`, `graph`, `seed`, `instances`, `line trace`, and `navigation`. Use `list_toolsets` -> `describe_toolset` -> `call_tool`; describe the specialized extension Toolsets because Epic native MCP may not provide Landscape authoring.

## Applicable public MCPs

| Surface | Use it for |
| --- | --- |
| Epic native MCP | PCG graph/tool discovery where enabled, asset/actor operations, screenshots, PIE and logs. |
| Epic-registered extension Toolsets | `LandscapeService` height/layer/slope/flat-area operations, `FoliageService` type/scatter/query/cleanup, and terrain/landcover services when admitted. |
| db-lyon UE MCP | Typed `landscape` create/sample/layers/material, `pcg` graph/import/execute/cleanup/readback, `foliage` type/settings/sample, `level.line_trace`, and navigation queries. |
| SoftUEBridge | Capture, PIE/runtime inspection, recovery, and secondary offline asset inspection. |
| unreal-api-mcp | UE 5.8 Landscape, Water, PCG, foliage, collision, and navigation API lookup for native fallback. |

## Mutation sequence

1. Read current Landscapes/proxies, loaded bounds, scale/resolution, materials/layers, water, PCG components/graphs, foliage, PlayerStart/objectives/routes, collision and navigation.
2. Fill the terrain plan with bounded cell, fixed seed, flat/play zones, route, water level/crossing, exclusion zones, owned output, and cleanup method.
3. Discover exact schemas through `list_toolsets`, `describe_toolset`, and `call_tool`. Prefer specialized Landscape/foliage Toolsets; use db-lyon typed actions for gaps and readback.
4. Create or edit only the representative cell. Apply shape, then flatten the gameplay zone, then material/layers, water, foliage/PCG. Run cleanup before deterministic regeneration.
5. After every mutation, sample height/slope/layers, actor/instance counts, bounds and traces. Confirm loaded World Partition proxy coverage before trusting a query.
6. Rebuild collision/navigation as required, traverse the route in PIE, inspect water entry/exit, save/reopen, repeat numeric readback, and only then expand by bounded passes.

## Readback

- Landscape: extension `ListLandscapes`, `GetLandscapeInfo`, `GetHeightAtLocation`, `GetHeightInRegion`, `GetSlopeAtLocation`, layer/weight reads; or db-lyon `landscape.get_info`, `sample`, `list_layers`, `list_proxies`, `find_proxy_at`.
- PCG: db-lyon `pcg.read_graph`, `read_node_settings`, `get_component_details`, `export_graph`, plus owned generated actor/instance counts before and after cleanup/regeneration.
- Foliage: extension `GetInstanceCount`, `GetFoliageInRadius` or db-lyon `foliage.sample` and settings.
- Gameplay: line traces, collision/component reads, nav projection/path, player traversal, capture/log evidence.
- Persistence: reload map and assets, repeat the same samples and seed/count checks.

## C++ fallback

Use a small editor utility or project-owned procedural component only when public typed surfaces cannot express the operation. Query UE 5.8 APIs first, make bounds/seed/ownership explicit, support cleanup, compile, run on a tiny cell, and read results back through typed Landscape/PCG/actor tools. Do not introduce a hidden one-off generator with no rollback.

## Blueprint fallback

Use PCG graphs, PCG volumes/components, Water/Landscape spline actors, or reusable procedural Blueprint actors. Author graphs through typed PCG/Blueprint tools, compile, execute once, then export/read the graph and inspect generated output. Keep PlayerStart, objectives, roads, and traversal gates in exclusion zones.

## Audited Python fallback

Python may use discovered Unreal editor APIs for a missing bounded Landscape or procedural operation. First run semantic/Toolset discovery and document why candidates fail. Script inputs must include bounds, seed, owned actor/tag/folder and cleanup; capture full script/output; follow with typed height/slope/count/collision readback. Never use Python merely because it is faster to write.

## Reusable probe

Adapt `snippets/terrain-readback-probe.md` for the representative cell and reuse the same sample set after save/reopen.
