---
name: unreal-world-composition
description: Use when an Unreal Engine level needs settlements, roads, districts, streaming, World Partition, data layers, weather, time of day, large-scale dressing, landmarks, or a cohesive world pass beyond blockout and terrain.
---

# Unreal World Composition

Compose the world around the proven gameplay path. Read `references/settlement-weather-lighting.md`, `references/streaming-and-dressing.md`, and `references/public-mcp-playbook.md`; then fill `assets/templates/world-pass-plan.md` and adapt `snippets/world-pass-probe.md`.

1. Begin from a playable blockout and explicit terrain constraints. Do not use dressing to hide an unproven route.
2. Establish world hierarchy: regions, districts, landmarks, travel links, gameplay spaces, background layers, and streaming boundaries.
3. Follow `epic-unreal-mcp` to discover live actor, level, world, data-layer, and environment operations before mutation.
4. Build one representative world slice: primary route, landmark, settlement/structure cluster, weather-lighting state, and bounded dressing.
5. Validate player readability, collision, navigation, streaming transitions, spawn/reset, lighting exposure, weather gameplay impact, and performance.
6. Expand by region, keeping each pass owned and reversible. Save/reopen and replay the critical path after streaming or environment changes.

Use `unreal-level-design` for player metrics and path proof and `unreal-terrain-pcg` for Landscape, water, foliage, and procedural scattering. Stop on unknown streaming ownership, duplicated persistent actors, weather that breaks visibility or gameplay, inaccessible settlement geometry, or dressing that blocks navigation. Return the pass plan, region ownership, environment states, streaming evidence, and remaining risks.
