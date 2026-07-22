# Complete-game acceptance gates

Use every gate that applies to the request:

- A player-controlled pawn starts safely and required input works.
- The objective is visible or otherwise understandable in play.
- Required interactions produce immediate readable feedback.
- Progression state advances only when its gameplay condition is met.
- Victory and failure states are reachable where required.
- Restart returns the game to a valid initial state.
- No undisclosed manual project edits occur during the run.
- Compilation and PIE complete without blocking errors.
- Required behavior survives save/reopen.
- The requested package builds, launches, and passes a player-path smoke test.
- Evidence preserves failures, retries, interventions, logs, and artifact hashes.

Do not claim a gate that was inferred from asset existence or tool-call success. Record it as unverified when direct proof is unavailable.
