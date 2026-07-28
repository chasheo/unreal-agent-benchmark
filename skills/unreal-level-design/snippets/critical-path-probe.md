# Critical path probe

```text
player capsule and movement metrics:
PlayerStart label:
goal label/state:
ordered checkpoints:
expected route duration band:
fall/recovery rule:
AI route requirement:
```

For each checkpoint, record actor bounds, ground trace, clearance, projected nav point when applicable, player arrival time, and screenshot. Then:

1. Spawn at the real PlayerStart without repositioning.
2. Traverse the ordered checkpoints using physical controls.
3. Exercise one edge/fall/recovery case.
4. Reach the goal through its legitimate interaction.
5. Save/reopen and repeat the full route.

PASS requires no teleport, direct actor transform, disabled collision, or hidden shortcut. A static screenshot or valid nav polyline alone is insufficient.
