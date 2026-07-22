# Feedback stack

## Purpose categories

| Purpose | Timing | Examples of channels |
| --- | --- | --- |
| Anticipation | before commitment | animation pose, charge VFX, rising audio |
| Confirmation | authoritative event | impact VFX, transient sound, camera/UI response |
| Persistent state | while state is active | loop, aura, ambience, HUD indicator |
| Failure/rejection | immediately after rejection | dry click, short UI/audio cue |
| Terminal | one state transition | death/completion effect, music/UI change |

Use at least two complementary channels only when the event importance warrants it. Preserve hierarchy so ambient detail cannot mask objectives, threats, or terminal feedback.

## Lifecycle

Define source event, spawn/attach owner, transform/socket, world/local space, duration, loop policy, concurrency, attenuation, stop/fade, owner-destroyed behavior, and reset behavior. Persistent effects must synchronize from current state when a listener or actor appears late.

## Validation

Test normal playback, rapid repeats, simultaneous sources, interruption, source destruction, listener distance, pause, level restart, and packaged playback. Inspect particle count/overdraw and audio voice/concurrency behavior in the densest required moment.
