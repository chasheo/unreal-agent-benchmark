# Blueprint graph patterns

## Read before writing

- Confirm the Blueprint class, parent, implemented interfaces, components, variables, functions, event dispatchers, and current compile status.
- Trace the execution path from its real entry event to the player-visible result.
- Search for an existing function or component before adding a second implementation.

## Graph construction rules

| Need | Preferred shape | Proof |
| --- | --- | --- |
| Reused calculation | Pure or const function with explicit inputs and output | Test representative and boundary inputs |
| Stateful action | Impure function with one clear state owner | Observe before/after state and emitted event |
| Cross-object request | Blueprint Interface or typed component reference | Verify invalid and valid targets |
| Presentation update | Event dispatcher from authority to listener | Recreate listener and prove rebinding |
| Timed sequence | Timer, Timeline, montage, or latent action with cancellation | Interrupt, restart, and verify no duplicate work |

Keep graphs left-to-right, name by intent, group one responsibility per function, and validate references before dereferencing. Prefer events over per-frame polling. Avoid circular dispatcher chains and delay-based synchronization.

## Safe mutation loop

1. Capture the existing graph signature and compile state.
2. Add or change the smallest node region.
3. Reconnect execution and data pins deliberately; do not infer connection success from node creation.
4. Compile and read all errors and warnings.
5. Save, reopen or re-query, and verify the graph still contains the intended links.
6. Run the exact gameplay path, including reset or replay.

Treat an unavailable node, pin-type mismatch, orphaned pin, or failed compile as a blocked graph change, not a successful asset edit.
