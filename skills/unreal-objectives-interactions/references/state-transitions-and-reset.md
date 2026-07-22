# State transitions and reset

## Interaction pipeline

1. **Detect candidate:** overlap, trace, proximity query, or explicit target selection.
2. **Validate:** target exists, implements the contract, is in range, is available, and the requester may act.
3. **Request:** send intent to the authoritative state owner.
4. **Transition:** apply one legal state change and persist the new value.
5. **Notify:** emit typed progress/terminal events.
6. **Project:** update prompt, UI, animation, VFX, and audio from the event.
7. **Clean up:** remove temporary references, timers, highlights, and prompts.

## Transition rules

- Enumerate states and legal transitions; reject all others explicitly.
- Keep progress monotonic unless the design names a reversible transition.
- Guard terminal states so completion/failure signals fire once.
- Store counts and scores in the authoritative owner, not in widgets or effects.
- Treat destroyed, disabled, out-of-range, or already-consumed targets as expected invalid paths.

## Reset contract

Reset must cancel pending work, restore authoritative initial state, respawn or reactivate required world objects, clear projections, rebind once, and return control to the player. Run reset twice to prove idempotence. Then complete the objective again to prove the loop is replayable.
