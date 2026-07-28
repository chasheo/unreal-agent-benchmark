---
name: unreal-gameplay-framework
description: Use when defining or repairing Unreal Engine GameMode, GameState, PlayerState, Controller, Pawn, Character, subsystem, component, or replicated gameplay ownership and lifecycle boundaries.
---

# Unreal Gameplay Framework

Assign every rule and mutable value to one authoritative owner before adding behavior. Read `references/framework-ownership.md` and `references/public-mcp-playbook.md`, fill `assets/templates/framework-contract.md`, and adapt `snippets/framework-owner-probe.md` for a feature spanning more than one framework class.

1. Inspect project and map defaults, spawn path, possession, framework classes, components, replication intent, and restart flow.
2. Select owners by lifetime and authority: rules and spawn policy in GameMode, shared observable match state in GameState, per-player persistent match state in PlayerState, input intent in Controller, embodied movement in Pawn or Character, reusable feature state in components, and cross-world services only in an appropriate subsystem.
3. Follow `epic-unreal-mcp` to discover live operations and read current defaults before mutation.
4. Implement one end-to-end state transition. Compile, save, run in PIE, restart, and confirm initialization occurs once and teardown leaves no duplicate bindings or timers.
5. Make presentation consume authoritative state through events or queries; do not let HUD, animation, or effects decide gameplay results.

Stop when the default map/class chain is unknown, two objects can author the same state, authority differs between editor and runtime, or reset ownership is undefined. Output the filled contract, owner/lifetime/authority decisions, event flow, evidence, and unresolved risks.
