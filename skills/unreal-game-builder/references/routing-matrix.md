# Game-building routing matrix

Load a domain Skill when its trigger is present; require the listed output before leaving that domain.

| Skill | Trigger | Required output |
| --- | --- | --- |
| `unreal-project-context` | New/resumed project or uncertain live state | Project/map/framework/capability inventory with unknowns |
| `unreal-asset-management` | Reuse, import, move, rename, dependency, or licensing decision | Asset plan and dependency/save boundary |
| `unreal-blueprint-cpp-authoring` | New or repaired Blueprint/C++ implementation | Route decision, compile plan, verification target |
| `unreal-gameplay-framework` | GameMode/Controller/Pawn/state ownership changes | Ownership table and lifecycle contract |
| `unreal-player-controls` | Input, possession, camera, cursor, movement | Runtime input/control contract |
| `unreal-objectives-interactions` | Interaction, progress, win/fail, restart | Transition table and reset snapshot |
| `unreal-level-design` | Layout, room, arena, dungeon, route | Metrics, critical path, blockout gates |
| `unreal-terrain-pcg` | Landscape, water, foliage, PCG | Layer/pass plan and generated-result checks |
| `unreal-world-composition` | Village/city, weather, lighting, streaming, dressing | World pass plan and readability/performance checks |
| `unreal-ai-navigation` | Enemy/NPC perception, movement, decisions | Closed AI loop and navigation proof |
| `unreal-combat-systems` | Weapon, hit, damage, health, death | Combat event contract and runtime proof |
| `unreal-ui-umg` | HUD, menu, prompt, result screen | UI ownership/lifecycle contract and live values |
| `unreal-animation` | AnimBP, montage, state, socket, locomotion | Animation state contract and runtime observation |
| `unreal-materials-lighting` | Materials, lighting, post process | Visual brief and readability proof |
| `unreal-vfx-audio` | Niagara, particles, sound, feedback | Event-to-feedback map with cleanup rules |
| `unreal-performance-profiling` | Hitch, low FPS, memory or budget target | Reproducible capture and bottleneck classification |
| `unreal-playtest-delivery` | Runtime milestone or final delivery | Gate verdicts with evidence |

If several triggers apply, preserve the build order from the entry Skill. Domain Skills refine one ledger; they do not create competing plans.
