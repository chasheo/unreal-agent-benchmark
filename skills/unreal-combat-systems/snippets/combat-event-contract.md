# Combat event contract

| Field | Decision |
| --- | --- |
| Attack name/owner |  |
| Requester and authority |  |
| Availability/cooldown rule |  |
| Hit route and collision channel |  |
| Target filter/friendly-fire rule |  |
| Damage type/value rule |  |
| Health owner |  |
| Death and credit owner |  |
| Animation timing event |  |
| UI/VFX/audio consumers |  |
| Interruption and reset |  |

```text
RequestAttack -> Validate -> BeginAttack
BeginAttack -> ResolveHit -> ApplyDamageOnce
ApplyDamageOnce -> HealthTransition -> DeathTransitionOnce
Each transition -> typed presentation events
Any invalid/interrupted path -> explicit rejection or recovery
```

Evidence must include a miss, a valid hit, a repeated-hit guard, terminal state, and a clean replay after reset.
