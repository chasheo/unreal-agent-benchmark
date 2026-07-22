# Enhanced Input and possession

## Possession chain

Verify this chain in the active map: GameMode selects PlayerController and default Pawn -> a valid PlayerStart is chosen -> Pawn spawns -> Controller possesses it -> camera view resolves -> input mode and viewport focus allow events.

## Enhanced Input chain

1. Define an Input Action with the correct value type.
2. Map physical inputs in an Input Mapping Context.
3. Add the context to the local player's Enhanced Input subsystem at the correct priority.
4. Bind the action in the possessed Pawn/Character or Controller according to ownership.
5. Convert input into intent, then call movement/look or request a gameplay action.
6. Remove or replace contexts on mode changes and teardown.

Use Started for one-shot presses, Triggered for continuous values, Completed for release/end, and Canceled for interrupted gestures. Choose triggers and modifiers deliberately; do not repair inverted or scaled movement with unrelated actor transforms.

## Runtime proof

- Log or observe the action value and the resulting movement/state change.
- Test spawn, movement, look, required action, pause/menu focus, unpause, death or pawn replacement, and restart.
- Confirm a repeated initialization does not add a second context or binding.
- Confirm movement respects collision, ground, and camera-relative intent where required.

Input events without the player-visible result are diagnostic evidence, not completion.
