# Framework owner probe

```text
map and GameMode:
Controller and Pawn/Character:
state owner class:
state field/getter:
initialization counter/log marker:
teardown counter/log marker:
restart path:
presentation consumer:
```

Read and record:

1. Editor framework defaults and Blueprint/native parent chain.
2. PIE GameMode, Controller, possessed Pawn, state-owner instance count, initial state, and initialization count.
3. One legitimate request and the resulting authoritative transition plus presentation event.
4. Restart, followed by instance count, reset state, initialization/teardown counts, binding/timer count, and possession.
5. Save/reopen and repeat.

PASS requires one owner, one transition, one presentation notification, and a clean restart. Directly setting state, possessing a pawn through MCP, or manually spawning the owner invalidates runtime proof.
