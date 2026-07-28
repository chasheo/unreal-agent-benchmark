---
name: unreal-player-controls
description: Use when an Unreal Engine player cannot reliably spawn, possess, move, look, jump, aim, interact, switch input modes, or recover control after restart, or when Enhanced Input and camera ownership must be established.
---

# Unreal Player Controls

Prove the complete path from physical input to a visible controlled action. Read `references/enhanced-input-and-possession.md`, execute `references/public-mcp-playbook.md`, record the contract in `snippets/input-contract.md`, and finish with `snippets/physical-input-smoke.md`.

1. Inspect the active GameMode, default Pawn, PlayerController, PlayerStart, possession policy, Enhanced Input assets, mapping-context installation, camera, collision, and current input mode.
2. Follow `epic-unreal-mcp` to discover live Toolsets and schemas before creating or wiring assets.
3. Implement one action at a time: input action, mapping, context install, binding, handler, state change, and player feedback.
4. Test keyboard/mouse or the required device, focus loss, pause/menu transitions, pawn replacement, and restart. Confirm contexts and bindings are not duplicated.
5. Keep raw input in the local Controller/Pawn path and request authoritative gameplay changes from the owning gameplay system.

Stop on missing possession, an unfocused viewport, conflicting mapping contexts, absent collision, invalid camera ownership, or a handler that fires without producing the player outcome. Return the input contract, possession chain, tested actions/devices, runtime evidence, and any `UNVERIFIED` platform behavior.
