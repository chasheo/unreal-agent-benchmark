# Damage, weapons, and health

## Ownership

- Attack owner: validates availability, cooldown, resources, and interruption.
- Hit resolver: trace/projectile/overlap logic, collision channels, filtering, and hit identity.
- Health owner: clamps values, rejects invalid damage, performs one death transition, and emits typed changes.
- Credit owner: assigns score/objective progress from the authoritative damage/death event.

## Attack routes

| Route | Required proof |
| --- | --- |
| Instant trace | start/end source, obstruction, channel/filter, miss and hit |
| Projectile | spawn transform, collision, lifetime, ownership, impact once |
| Melee window | animation-independent authority, enabled window, unique victim set |
| Area effect | origin, radius/shape, occlusion rule, unique targets, falloff |

## Event discipline

Give each attack attempt an identity or otherwise guard repeated callbacks. Validate target lifetime and team/friendly-fire rules at hit time. Apply damage once, clamp health, transition to dead once, then disable or route further requests explicitly.

## Verification

Correlate request, attack start, hit/miss, damage before/after, death, credit, feedback, and recovery. Test zero/negative/excess damage policy, already-dead targets, self-hit, obstruction, interruption, cooldown spam, simultaneous hits, and full reset.
