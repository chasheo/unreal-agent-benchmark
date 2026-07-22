---
name: unreal-blueprint-cpp-authoring
description: Use when an Unreal Engine feature needs a deliberate Blueprint, C++, or hybrid implementation route, especially for reusable state owners, graph changes, modules, components, compile failures, or editor-visible APIs.
---

# Unreal Blueprint and C++ Authoring

Choose the smallest maintainable implementation that proves the requested player outcome. Read `references/blueprint-graph-patterns.md` for graph work, `references/cpp-module-and-build.md` for native work, and adapt `snippets/ownership-component-pattern.md` when state needs a reusable owner.

1. Inspect the existing class, parent, callers, module, and compile state before editing.
2. Route designer-tuned assembly and short event orchestration to Blueprint; route stable contracts, reusable state, complex algorithms, and performance-sensitive loops to C++; use a hybrid when C++ owns rules and Blueprint owns presentation/tuning.
3. Follow `epic-unreal-mcp` to discover the live Toolset and exact schemas. Never assume an operation exposed by another MCP exists here.
4. Change one coherent class or graph region, compile it, inspect errors, save it, reopen or re-query it, and exercise the affected runtime path.
5. Keep authoritative state in one owner. Expose events or read-only access instead of copying writable variables across graphs.

Stop on an unknown parent class, unresolved module dependency, stale generated code, ambiguous state ownership, or a pre-existing compile failure that blocks proof. Report the chosen route, owner, public contract, changed assets/files, compile evidence, runtime evidence, and remaining `UNVERIFIED` behavior.
