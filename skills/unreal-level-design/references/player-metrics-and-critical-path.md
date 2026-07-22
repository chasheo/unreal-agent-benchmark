# Player metrics and critical path

## Measure the real pawn

Record the player capsule or collision bounds, standing camera height, walk/sprint speed, acceleration, braking, step height, jump reach, interaction range, weapon range, and camera field of view. Derive corridors, doors, cover, ledges, stairs, and encounter distances from these values rather than generic dimensions.

## Blockout sequence

1. Place a safe start with correct orientation and clearance.
2. Place the goal and a direct temporary connection.
3. Divide the path into readable beats: orient, choose, act, recover, confirm progress.
4. Add only the geometry needed to test each beat.
5. Run the path at player speed and record traversal time, hesitation, dead ends, and accidental skips.
6. Add alternate paths only when they serve a named choice or recovery function.

## Critical-path proof

- The player can identify an immediate next action from the start.
- Every required objective is reachable in the intended order.
- Locked routes communicate why they are locked and what changes them.
- Falls and wrong turns have a recovery path or an intentional failure result.
- Spawn, checkpoints, and restart never place the player inside collision or outside the playable space.
- Completion is observable without relying on editor selection or debug-only labels.

Keep a graybox version or recovery point until the full loop passes.
