# Animation Blueprint and montage

## Asset chain

Verify skeletal mesh -> skeleton -> Animation Blueprint class -> animation sequences/blend spaces -> montages -> slot nodes. Confirm retargeting and root-motion settings across the whole chain.

## Locomotion

- Read velocity, grounded/falling state, acceleration, aim/view direction, and other required values from the real Pawn/Character.
- Compute presentation variables in one update path and keep state-machine transitions explicit.
- Give transitions hysteresis or clear thresholds to avoid oscillation.
- Test start, stop, turn, reverse, jump/fall/land, and movement-mode changes at runtime.

## Action montages

Define montage, section, slot, play rate, blend, root-motion policy, gameplay lock, timing notifies, cancellation, and completion. A notify requests a named gameplay event; the authoritative system validates and deduplicates it.

## Failure checks

Test montage rejection, interruption before/after the timing window, repeated request, Pawn destruction, death, and reset. Confirm cleanup restores movement/action availability and removes temporary delegates. Compile success and viewport preview do not prove the runtime AnimInstance and slot path are correct.
