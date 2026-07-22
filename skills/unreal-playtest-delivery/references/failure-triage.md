# Failure triage

## Preserve first evidence

Record gate, timestamp, exact command/action, project/map/build identity, expected result, actual result, first causal error, surrounding log lines, recent scoped changes, and recovery point. Do not overwrite the failing artifact with a second speculative run.

## Diagnose by gate

| Gate | First checks |
| --- | --- |
| Compile | first compiler/UHT/linker error, module dependency, generated/reflection state, Blueprint compile chain |
| PIE | active map, GameMode/Pawn/Controller, input focus, runtime log, objective owner, collision/navigation |
| Save/reopen | dirty packages, save result, redirectors/references, load warnings, default/map persistence |
| Package | first cook/stage/build error, missing runtime dependency, editor-only reference, target/config |
| Launch | executable/log path, required runtime files, startup map, crash report, platform dependency |
| Packaged smoke | input/config differences, cooked assets, runtime authority/lifecycle, scalability/performance |

## Repair loop

Fix the smallest causal owner. Rerun the failed gate until its original reproduction passes, then rerun any earlier gate affected by the fix and every downstream gate required for completion. Keep unrelated warnings separate and never convert missing evidence into a pass.
