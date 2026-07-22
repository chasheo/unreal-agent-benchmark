# Project inspection

## Filesystem evidence

Inspect the `.uproject`, Config files, Source modules, plugin declarations, map filenames, and project-local Skill folders. The scanner reports presence, not runtime correctness.

## Live-editor evidence

Confirm separately through dynamically discovered Epic Toolsets:

- connected editor and exact loaded project;
- current level, game default map, editor startup map, and world overrides;
- GameInstance, GameMode, GameState, PlayerController, possessed Pawn/Character, and PlayerStarts;
- active Enhanced Input contexts and runtime bindings;
- asset registry readiness, dirty packages, compile/shader state, PIE state, and latest blocking logs;
- relevant project Agent Skills and callable Toolset schemas.

## Interpretation rules

- A class or asset name is not ownership evidence; trace defaults, parents, placed overrides, and runtime possession.
- An Input Action existing is not proof that its Mapping Context is active.
- A map file existing is not proof that it is the startup map or included in cook.
- A clean compile does not prove runtime behavior.
- Mark facts that require PIE as `UNKNOWN` until observed.

Return a source-control recovery point and distinguish pre-existing warnings/dirty files from changes made during the current run.
