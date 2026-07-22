# Profiling and budgets

## Reproducible capture

Freeze hardware, power mode, build, map, settings, resolution, camera/player path, seed, warm-up, duration, and background workload. Capture multiple comparable runs when variance is meaningful.

## Triage order

| Symptom | First evidence | Common next split |
| --- | --- | --- |
| Consistently slow frame | Game/Draw/GPU frame times | CPU thread versus GPU pass |
| Hitch | frame-time timeline and trace around spike | asset streaming, shader/PSO, GC, sync load, logic burst |
| Memory growth | memory reports over repeated loop | UObject/assets, render resources, audio/VFX, leaks |
| Long load | load/streaming trace | asset dependencies, synchronous loads, shader work |
| Dense scene slowdown | primitive/draw/material/overdraw stats | visibility, shadows, translucency, LOD/HLOD |

Use percentile frame times and hitch counts in addition to averages. Keep correctness gates: player path, collision, navigation, combat, UI, visuals, audio, persistence, and package behavior.

## Hypothesis loop

State the suspected subsystem and predicted metric change. Make one bounded change, repeat the identical scenario, compare raw and summary evidence, check quality regressions, then keep/revert. If the metric does not move as predicted, reject the hypothesis.
