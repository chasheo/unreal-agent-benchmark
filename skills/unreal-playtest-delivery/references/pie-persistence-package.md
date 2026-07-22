# PIE, persistence, and package verification

## Verification ladder

| Gate | Required proof | Common false positive |
| --- | --- | --- |
| Compile | affected native target and/or Blueprint assets compile without blocking errors | hot reload or one Blueprint succeeds |
| PIE player path | real PlayerStart, control, core loop, terminal state, and restart execute | map opens or actors exist |
| Save/reopen | changed assets save, editor/map reloads, and behavior repeats | save command reports success |
| Package | intended target/config cooks and packages with no blocking error | output directory exists |
| Launch | packaged executable starts into the intended map/state | process briefly exists |
| Packaged smoke | required player path works in the packaged build | editor PIE worked |

## Test discipline

- Freeze project/map, build configuration, platform, command, settings, and player path.
- Preserve raw logs plus a concise evidence record tied to each gate.
- Exercise invalid input/failure, terminal state, restart, and the main happy path where required.
- After save/reopen, re-query class defaults, map actors, and changed assets before replay.
- Package from a clean process when module/reflection or editor-state uncertainty exists.
- Launch the exact packaged artifact and verify map, input, gameplay state, UI, audio/VFX, and exit behavior.

Run gates in order because later success cannot repair an earlier unproven contract. A gate is `PASS` only when its named behavior is directly observed.
