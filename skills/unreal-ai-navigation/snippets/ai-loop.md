# AI loop contract

```text
Spawn
  required Pawn and Controller exist
  possession and navigation agent are valid

Observe
  gather candidates
  filter invalid or forgotten targets
  select one authoritative target or none

Decide
  choose a named state/branch
  define success, failure, timeout, and interruption

Navigate
  project/validate destination
  request path
  handle reached, blocked, partial, canceled, and target-lost results

Act
  request gameplay action from the owning system
  wait for typed completion/failure event

Recover
  clear transient state
  choose fallback, reacquire, return, or idle
```

Test: valid target, invalid target, unreachable target, lost perception, interrupted action, death/respawn, and restart. Record one trace spanning the whole loop.
