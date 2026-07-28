---
name: unreal-objectives-interactions
description: Use when an Unreal Engine game needs interactable objects, objective progression, collection, triggers, win/fail states, prompts, scoring, reset, or recovery from invalid and repeated interactions.
---

# Unreal Objectives and Interactions

Model progression as explicit authoritative transitions. Read `references/state-transitions-and-reset.md`, execute `references/public-mcp-playbook.md`, fill `assets/templates/objective-state-table.md`, and adapt `snippets/objective-runtime-probe.md` before wiring a multi-step objective.

1. Define observable start, progress, completion, failure, and restart outcomes.
2. Choose one owner for each objective and interaction state; keep prompts and HUD as projections.
3. Define candidate detection, eligibility validation, request, state transition, feedback, and cleanup. Follow `epic-unreal-mcp` and confirm live schemas before authoring assets or graphs.
4. Build the smallest complete loop with one valid interaction and one rejected interaction.
5. Compile, save, run in PIE, repeat the action, restart, save/reopen, and confirm no duplicate score, bindings, actors, or terminal events.

Make terminal states idempotent: repeated overlap, input, damage, or delayed callbacks must not complete or fail the objective twice. Stop on ambiguous authority, hidden progress, an irreversible test state, or restart that reconstructs a different initial contract. Return the state table, owner/event flow, valid and invalid path evidence, terminal-state proof, and remaining blockers.
