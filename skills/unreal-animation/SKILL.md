---
name: unreal-animation
description: Use when an Unreal Engine character needs an Animation Blueprint, locomotion state machine, blend space, montage, slot, notify, root motion, retargeting, hit reaction, death animation, or animation/runtime synchronization repair.
---

# Unreal Animation

Make animation consume gameplay state and emit precisely scoped timing events; do not let pose presentation become the authority for combat or objectives. Read `references/animation-blueprint-and-montage.md` and fill `snippets/animation-state-contract.md`.

1. Inspect skeleton compatibility, mesh, Animation Blueprint, movement source, state variables, montages, slots, notifies, root-motion policy, and existing compile state.
2. Follow `epic-unreal-mcp` to discover live asset and Blueprint schemas before editing.
3. Build locomotion from measured runtime values and explicit transition rules. Use montages for interruptible actions layered through named slots.
4. Define who requests an action, which state locks/unlocks it, which notify emits timing, and what happens on interruption, blend-out, death, or owner destruction.
5. Compile, save, run in PIE, and test idle/move transitions, rapid direction changes, action interruption, terminal state, reset, and save/reopen.

Stop on skeleton mismatch, missing slot path, transition oscillation, root-motion conflict, a notify that can apply an authoritative result more than once, or an action with no interruption cleanup. Return the state contract, asset chain, timing-event evidence, transition edge cases, and remaining risks.
