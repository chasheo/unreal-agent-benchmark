---
name: unreal-terrain-pcg
description: Use when an Unreal Engine world needs Landscape terrain, water, foliage, biome masks, splines, procedural placement, PCG graphs, deterministic seeds, or terrain-related collision and performance repair.
---

# Unreal Terrain and PCG

Build terrain from gameplay constraints outward. Read `references/landscape-water-foliage.md`, `references/pcg-and-procedural-layout.md`, and `references/public-mcp-playbook.md`; then fill `assets/templates/terrain-plan.md` and adapt `snippets/terrain-readback-probe.md` before generating a large area.

1. Record playable bounds, required paths, slopes, flat build zones, water crossings, sight lines, biome intent, and performance budget.
2. Inspect existing Landscape, layers, materials, water system, foliage types, PCG graphs, data layers, collision, and reusable assets.
3. Follow `epic-unreal-mcp`; discover the live Toolset and exact schemas. If no suitable operation is exposed, mark the capability blocked rather than importing a third-party method name.
4. Prototype a small representative cell with a fixed seed. Prove player traversal, collision, navigation, exclusion zones, spawn safety, and deterministic regeneration.
5. Expand by bounded passes: terrain shape, playable flattening, material/layers, water, foliage, procedural dressing, then optimization.
6. Save/reopen and run the critical player path in PIE after structural regeneration.

Never let procedural output cover objectives, PlayerStart, roads, interiors, or traversal gates. Stop on destructive regeneration without recovery, unknown seed/bounds, landscape scale mismatch, water collision failures, or unmeasured density. Return the terrain plan, seeds and bounds, excluded zones, generated assets, runtime evidence, and performance risks.
