---
name: unreal-combat-systems
description: Use when an Unreal Engine game needs weapons, attacks, traces, projectiles, damage, health, hit reactions, death, scoring, cooldowns, targeting, combat reset, or recovery from invalid combat events.
---

# Unreal Combat Systems

Treat combat as an authoritative event pipeline. Read `references/damage-weapons-health.md` and fill `snippets/combat-event-contract.md` for each distinct attack.

1. Define the player-visible combat outcome and one owner each for attack availability, hit validation, health, death, and score/objective credit.
2. Inspect existing components, interfaces, collision channels, sockets, animation events, damage types, and state owners before adding systems.
3. Follow `epic-unreal-mcp` to discover live schemas; do not assume third-party combat operations.
4. Build one complete attack: input/AI request -> validate -> acquire hit -> apply damage once -> transition health/death -> emit feedback -> recover/reset.
5. Test miss, valid hit, repeated/overlapping hit, invalid/dead target, obstruction, cooldown, interruption, attacker destruction, victim destruction, and restart.
6. Compile, save, run in PIE, and correlate attack, hit, damage, death, and scoring evidence.

AI may request an attack but must not own health or adjudicate a hit. UI, animation, VFX, and audio consume combat events and never author the result. Stop on duplicate damage, client/presentation authority, undefined friendly-fire rules, montage timing without a gameplay event contract, or a reset that preserves terminal state. Return contracts, owner flow, edge-case evidence, and remaining risks.
