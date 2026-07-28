# Public MCP playbook: world composition

Compose one reversible world slice around a proven route: hierarchy, landmark, settlement cluster, environment state, bounded dressing, and streaming ownership.

## Toolset search terms

Search `SceneTools`, `ActorTools`, `level`, `streaming sublevel`, `World Partition`, `data layer`, `world settings`, `light`, `fog`, `sky`, `weather`, `spline`, `road`, `HISM`, `bounds`, `tags`, `capture`, `performance`, and `PIE`. Use `list_toolsets` -> `describe_toolset` -> `call_tool` before mutation.

## Applicable public MCPs

| Surface | Use it for |
| --- | --- |
| Epic native MCP | Actor/asset/world placement, transforms, lighting/materials, viewport capture, PIE and logs. |
| Epic-registered extension Toolsets | `MapBlockoutService` for bounded roads/POIs/materialization and specialized environment or profiling Toolsets when present. |
| db-lyon UE MCP | Typed level actors, lights/fog, splines, HISM instances, tags, streaming sublevels, world settings, capture/performance/build readback. |
| SoftUEBridge | Batch placement/capture, PIE/runtime inspection, recovery, and evidence collection. |
| unreal-api-mcp | UE 5.8 World Partition, Data Layers, streaming, lighting, weather actor, and instancing API lookup. |

## Mutation sequence

1. Read current world hierarchy, persistent actors, streaming/sublevel or World Partition setup, data layers, route/terrain constraints, landmarks, lights/fog/sky, performance baseline, and reusable assets.
2. Fill the world-pass plan. Assign every actor/pass to a region/layer/tag/folder and define cleanup plus protected gameplay exclusions.
3. Discover schemas via `list_toolsets`, `describe_toolset`, and `call_tool`. Prefer typed batch placement/instances and explicit streaming ownership.
4. Build one slice in order: primary route edges, landmark, small settlement/structure cluster, environment state, then bounded dressing. Read bounds and collision after each structural pass.
5. Configure sublevel/data-layer visibility or World Partition ownership; keep global/persistent actors unique. Save and reload/stream transitions while observing actor counts.
6. Traverse in PIE under the intended weather/lighting, capture decision points, inspect navigation/collision/exposure/performance, restart, save/reopen, and repeat before expanding another region.

## Readback

- World structure: Epic Scene/Actor tools or db-lyon `level.get_outliner`, actor tags/bounds/component trees, `get_current_edit_level`, and streaming-sublevel reads.
- Placement: spline info, HISM/ISMC instance transforms, actor/material/light/fog properties, and traces.
- Runtime/streaming: actor counts by class/tag across transitions, duplicate persistent-actor checks, PIE captures/logs, route/navigation evidence.
- Environment/performance: light/fog/world settings, viewport exposure/readability, frame/performance capture where available.
- Persistence: save/reopen and re-run actor, streaming, environment, and route probes.

## C++ fallback

Use native code only for a reusable world subsystem, weather controller, streaming coordinator, or high-volume instancing actor absent from typed tools. Query UE 5.8 APIs first, expose data-driven inputs, compile, place/configure through typed tools, and read runtime ownership/state back. Avoid hard-coded world coordinates and one-off placement code.

## Blueprint fallback

Use reusable settlement/road/environment Blueprint actors or components with exposed parameters and explicit owner tags. Author and compile through typed graph tools, place one instance, inspect component trees/bounds, then batch/instance. Keep weather state in one owner and make presentation subscribe to it.

## Audited Python fallback

Python may perform deterministic, tagged, bounded placement or missing data-layer/editor operations. It must declare owned actors, protected exclusions, seed and cleanup; record typed-tool search/rejections and full script evidence; then use typed actor/streaming/bounds queries for readback. It cannot serve as runtime streaming proof.

## Reusable probe

Adapt `snippets/world-pass-probe.md` for every region. Do not mark a visual pass complete from a beauty capture alone.
