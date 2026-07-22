# Streaming and dressing

## Ownership

Assign each actor to the persistent world, a streaming cell/level, or a data layer according to lifetime. Keep global rules, player-critical managers, and one-off world controllers from being duplicated by streamed content.

## Streaming proof

- Identify load/unload boundaries and the player states allowed at each boundary.
- Test approach, crossing, retreat, teleport/checkpoint entry, death/restart, and rapid direction changes.
- Confirm required collision, navigation, objectives, and visual landmarks are ready before the player depends on them.
- Watch for missing references, duplicated actors, state reset, hitching, and orphaned audio/VFX after unload.

## Dressing passes

1. Structural silhouette and region identity.
2. Gameplay affordances and path framing.
3. Medium props and repeated modular detail.
4. Small accents, decals, foliage, VFX, and audio.
5. Optimization and clutter removal.

Tag or folder each pass so it can be audited and removed without touching unrelated work. Validate from the player camera at gameplay speed. A dense viewport screenshot is not proof of a readable or performant world.
