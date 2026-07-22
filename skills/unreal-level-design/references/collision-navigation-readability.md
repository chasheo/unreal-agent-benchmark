# Collision, navigation, and readability

## Collision pass

- Visualize collision and test floors, walls, ceilings, doors, props, cover, stairs, slopes, and world boundaries.
- Confirm collision complexity and channels fit the intended object role.
- Test player movement from multiple approach angles, including corners and narrow transitions.
- Verify interactive traces and projectiles hit the intended channel and ignore decorative blockers where appropriate.
- Re-test after scaling, replacing, or merging meshes.

## Navigation pass

- Build or update navigation only after walkable geometry is stable.
- Inspect reachable areas, agent radius/height, step height, slope, links, dynamic obstacles, and destination projection.
- Test representative start/destination pairs at runtime. A green editor overlay alone does not prove the AI loop.
- Confirm blocked paths yield a defined fallback instead of an idle actor.

## Readability pass

Use composition, lighting contrast, landmarks, motion, sound, and restrained signs to clarify the next meaningful action. Validate from the player camera at gameplay speed. Remove visual noise that competes with objectives, threats, or interactables.

If collision, navigation, and visual affordance disagree, repair the space before adding polish.
