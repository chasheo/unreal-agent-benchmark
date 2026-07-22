# Controller, perception, and navigation

## Spawn and possession

- Confirm the Pawn class, AIController class, placed-versus-spawned policy, Auto Possess AI setting, and controller creation at runtime.
- Verify the movement component matches the navigation agent and collision shape.
- Re-run after death/respawn and level restart to detect missing or duplicate controllers.

## Perception and target ownership

Define sensed actor filters, team/faction rules, stimulus age, range, line of sight, and forget behavior. Store the selected target in one decision owner. Revalidate the target before every action; clear it when destroyed, forgotten, invalid, or outside the rule set.

## Navigation request contract

For each move request record source, destination derivation, acceptance radius, projection rule, timeout, success result, partial-path policy, and failure fallback. Test reachable, blocked, dynamic-obstacle, target-moved, and target-destroyed cases.

## Runtime evidence

Capture controller/Pawn identity, current target, decision state, move request result, path completion/failure, requested action, and recovery transition. Diagnose in this order: possession -> navigation data/agent -> target validity -> path request -> movement/collision -> decision logic.
