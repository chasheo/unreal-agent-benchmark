# Landscape, water, and foliage

## Landscape plan

- Choose section/component resolution and world scale from playable area and edit/streaming cost.
- Establish a recovery point before importing height data or applying broad sculpt operations.
- Reserve flat or graded areas for starts, buildings, roads, objectives, and encounter spaces.
- Keep slopes within the verified player and navigation limits.
- Verify collision and surface material behavior after sculpting, resizing, or layer changes.

## Material and layers

Define a small, named layer set with an explicit use: base biome, slope/rock, path, wetness or shoreline, and local accents as needed. Confirm layer info assets, blend mode, UV scale, normals, and runtime shader cost. Test representative near and far views.

## Water

Treat water as gameplay geometry. Record surface level, depth, shore transition, collision, swimming/physics expectation, crossings, and exclusion zones. Test entry, exit, edge cases, and navigation behavior rather than judging only the viewport appearance.

## Foliage

Use foliage types or procedural rules with density, scale, slope, height, collision, cull, and alignment constraints. Exclude roads, starts, objectives, doorways, sight-line corridors, and water where required. Verify shadow and overdraw cost in a dense representative area.
