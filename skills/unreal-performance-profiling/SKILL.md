---
name: unreal-performance-profiling
description: Use when an Unreal Engine project has low frame rate, hitches, stalls, memory growth, long loads, excessive draw calls, shader or overdraw cost, expensive AI or Blueprint work, or needs an evidence-based performance budget.
---

# Unreal Performance Profiling

Measure before optimizing. Read `references/profiling-and-budgets.md` and fill `assets/templates/profile-report.md` for each representative scenario.

1. Define target hardware, build type, resolution/scalability, map, player path, warm-up, capture duration, and budget.
2. Reproduce the symptom in a stable scenario and record frame-time distribution, hitches, memory, loading, and visible outcome.
3. Follow `epic-unreal-mcp` to discover available profiling operations; use standard engine statistics and traces supported by the environment without assuming extension-only services.
4. Classify the limit before changing content: Game thread, Render thread, GPU, memory/streaming, loading, or external wait.
5. Form one hypothesis, change one bounded cause, repeat the same capture, compare, and keep the change only when correctness and performance both improve.
6. Replay the full player path, save/reopen, and test the intended packaged configuration.

Stop on incomparable captures, editor-only conclusions for a packaged target, averages that hide hitches, or optimization that breaks visuals/gameplay. Return the report, raw evidence paths, limiting subsystem, tested hypotheses, before/after deltas, regressions, and `UNVERIFIED` platforms.
