---
name: unreal-asset-management
description: Use when Unreal assets must be searched, reused, imported, moved, renamed, saved, dependency-checked, or evaluated for runtime and licensing suitability.
---

# Unreal Asset Management

Search before creating or importing. Read `references/asset-selection-and-dependencies.md`, then fill `assets/templates/asset-plan.md` for any multi-asset change.

Prefer an existing asset only when class, scale, collision, skeleton, material slots, runtime behavior, dependency closure, and licence fit the requested outcome. Follow `epic-unreal-mcp` and confirm live Asset Tool schemas before operations.

For each mutation: read the target, preserve a recovery point, perform one operation, inspect the result, fix redirectors/references when required, save, reopen or re-query, and verify runtime/cook use. Do not infer success from a file on disk or an asset name.

Stop on an unknown licence, missing dependency, incompatible skeleton/class, ambiguous overwrite, or destination collision. Report rejected candidates and why.
