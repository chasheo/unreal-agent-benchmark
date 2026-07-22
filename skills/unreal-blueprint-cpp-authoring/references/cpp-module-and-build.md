# C++ module and build discipline

## Establish the build boundary

- Identify the target module from the nearest `.Build.cs`, not from the folder name alone.
- Inspect module type, public/private include paths, dependency lists, target files, plugin descriptor, and API export macro.
- Reuse the project's naming, logging, reflection, ownership, and error-handling conventions.

## Authoring contract

- Put stable declarations in headers and implementation details in source files.
- Add reflection macros only when the type must participate in Unreal reflection, serialization, Blueprint exposure, replication, or editor editing.
- Prefer `TObjectPtr` or project-established object references for reflected ownership and weak references for non-owning lifetimes.
- Validate world and actor lifetime before timers, delegates, or async callbacks run.
- Bind and unbind delegates symmetrically; make initialization and reset idempotent.
- Add only the module dependencies required by included or linked APIs.

## Verification ladder

1. Compile the smallest affected module or editor target.
2. Read the first causal compiler or linker error, not the final summary.
3. Restart the editor when module loading, reflection layout, or hot-reload state is uncertain.
4. Confirm the class loads and any Blueprint child compiles.
5. Exercise construction, runtime behavior, teardown, and restart.
6. Package when the change touches runtime modules, assets, reflection, or cook behavior.

Do not claim success from hot reload alone. A clean editor compile does not prove a clean process restart or packaged build.
