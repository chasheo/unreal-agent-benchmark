---
name: unreal-ui-umg
description: Use when an Unreal Engine game needs UMG HUD, menus, prompts, crosshairs, objective or health display, input-mode changes, viewport lifecycle, responsive layout, or repair of stale and duplicated widgets.
---

# Unreal UI and UMG

Project authoritative gameplay state into UI; never make a widget the state owner. Read `references/umg-state-projection.md`, adapt `snippets/hud-lifecycle.md`, and fill `assets/templates/ui-contract.md`.

1. Identify each displayed value's owner, change event, local-player scope, widget owner, and required input mode.
2. Inspect existing Widget Blueprints, HUD/Controller creation path, anchors, DPI rules, focus, bindings, and viewport layers.
3. Follow `epic-unreal-mcp` to discover live widget/Blueprint operations and schemas.
4. Create each root widget once per intended owner. Bind on creation/activation, unbind on teardown, initialize from current state, and update from typed events.
5. Test spawn, value changes, terminal states, pause/menu open-close, focus recovery, pawn replacement, restart, viewport resize, and save/reopen.

Avoid per-frame property bindings for state that already emits events. Stop on unknown authority, duplicate root widgets, focus that traps gameplay input, inaccessible contrast/scale, or UI that only works after a state changes once. Return the UI contract, lifecycle owner, event subscriptions, screenshots/log evidence, and `UNVERIFIED` resolutions or devices.
