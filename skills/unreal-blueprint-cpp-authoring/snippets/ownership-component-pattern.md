# Ownership component pattern

Use this contract when several actors need the same stateful rule without making presentation assets authoritative.

```text
Component responsibility
  Own: current state, validation rules, transitions, reset
  Expose: read-only queries, request methods, transition event
  Do not own: HUD widgets, sound playback, camera effects

RequestAction(context)
  reject when owner or context is invalid
  reject when current state disallows action
  apply one atomic transition
  emit Transitioned(previous, current, reason)

Reset()
  cancel timers and pending work
  restore initial state once
  emit at most one reset transition
```

Blueprint or C++ consumers subscribe to the transition event and project it into animation, UI, VFX, or audio. Test valid action, invalid action, owner destruction, repeated reset, and save/reopen behavior.
