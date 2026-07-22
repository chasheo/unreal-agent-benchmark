# PCG and procedural layout

## Deterministic contract

Record graph/asset version, seed, input bounds, source data, filters, exclusion zones, output folders, and cleanup ownership. The same inputs must produce an equivalent playable result.

## Graph stages

1. Gather bounded source points or surfaces.
2. Filter by biome, slope, height, tags, masks, and gameplay exclusions.
3. Transform points with constrained randomization.
4. Resolve spacing and overlaps before spawning.
5. Select assets by named rule and verified class.
6. Emit output into an owned layer/folder/component.
7. Validate counts, bounds, collisions, and runtime cost.

Keep structural gameplay objects outside random decoration unless the task explicitly defines procedural rules and acceptance evidence for them. Separate deterministic layout from presentation noise so failures can be reproduced.

## Regeneration safety

- Preview counts and bounds before a large generation.
- Remove only output owned by the graph/pass.
- Preserve hand-authored actors and unrelated layers.
- Re-run with the same seed, then with a different seed, to distinguish deterministic bugs from a single bad sample.
- Revalidate collision, navigation, objective access, save/reopen, and cook references after regeneration.
