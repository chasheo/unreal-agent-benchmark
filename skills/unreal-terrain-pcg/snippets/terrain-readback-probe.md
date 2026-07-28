# Terrain readback probe

```text
landscape/proxy label:
representative cell bounds:
fixed seed:
route sample locations:
flat/build-zone sample locations:
water surface and crossings:
PCG component/graph:
owned output tag/folder:
expected count/density band:
cleanup operation:
```

For the same saved sample set, record before mutation, after generation, after cleanup/regeneration, and after save/reopen:

- loaded proxy coverage, height, slope, layer weights, surface trace and collision;
- water surface/shore crossing behavior;
- PCG graph identity/seed, generated actor or instance counts, bounds and exclusions;
- foliage type/count/density and distance from excluded zones;
- nav projection/path and physical player traversal.

PASS requires equivalent results for the fixed inputs, no owned output inside exclusions, successful cleanup without unrelated deletion, and a traversable route. A viewport image without numeric/spatial readback is insufficient.
