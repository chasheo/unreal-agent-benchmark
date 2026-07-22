# Framework ownership

## Ownership matrix

| Concern | Typical owner | Lifetime | Notes |
| --- | --- | --- | --- |
| Game rules, spawn policy, win/fail adjudication | GameMode | Server/world | Not available as shared client state |
| Shared match phase and public scores | GameState | Match/world | Replicate observable state |
| Per-player score or team identity | PlayerState | Player across pawn replacement | Keep avatar-specific state out |
| Input interpretation and menus | PlayerController | Local player/session | Possess or request actions on Pawn |
| Movement, collision, embodied abilities | Pawn or Character | Spawned avatar | Expect destruction and respawn |
| Reusable health, interaction, inventory rule | ActorComponent | Owning actor | Define initialization and reset explicitly |
| Cross-level service | Engine/GameInstance/World subsystem | Scope-specific | Use only when the lifetime truly matches |

## Lifecycle checks

- Trace construction, begin play, possession, player restart, level transition, actor destruction, and end play.
- Identify who creates each object, who may replace it, and who clears references.
- Bind delegates once and unbind on the matching teardown boundary.
- Treat PIE restart as a fresh lifecycle; static or subsystem state must not leak between runs.
- For multiplayer-capable code, distinguish authority, owning client, and simulated observer even when the first test is single-player.

## State flow

Use request -> validate -> transition -> notify. The owner validates the request, performs one transition, and emits a typed event. Consumers may display the outcome but must not independently mutate it.
