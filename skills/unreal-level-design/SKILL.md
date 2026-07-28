---
name: unreal-level-design
description: Use when an Unreal Engine map needs blockout, player-scale metrics, a critical path, encounters, traversal, collision, navigation, landmarks, spawn safety, readability, or spatial playtest repair.
---

# Unreal Level Design

Prove space as gameplay before decorating it. Read `references/player-metrics-and-critical-path.md`, `references/collision-navigation-readability.md`, and `references/public-mcp-playbook.md`; then fill `assets/templates/level-brief.md` and adapt `snippets/critical-path-probe.md`.

1. Establish player capsule, movement, jump, camera, interaction, combat, and AI navigation metrics from the actual project.
2. Block out the required player path with simple geometry. Mark start, goal, decisions, challenge spaces, recovery spaces, and landmarks.
3. Follow `epic-unreal-mcp` to discover live placement, query, collision, and navigation operations before mutation.
4. Validate dimensions, slopes, sight lines, collision, fall recovery, spawn clearance, objective reachability, and navigation before art dressing.
5. Run the complete path in PIE from the real PlayerStart. Save/reopen and repeat after structural edits.

Use `unreal-terrain-pcg` for Landscape, water, foliage, or procedural layout and `unreal-world-composition` for settlement, weather, streaming, and world dressing. Stop when the player metrics are unknown, the critical path is blocked, collision disagrees with visuals, navigation is not proven, or a decoration changes gameplay space without revalidation. Return the brief, blockout decisions, path timing, failed/repaired checks, and evidence.
