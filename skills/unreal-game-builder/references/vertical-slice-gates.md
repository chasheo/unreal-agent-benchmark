# Vertical-slice gates

Use these gates in order. Do not trade later polish for an earlier failure.

1. **Target:** correct project, map, engine state, recovery point, and live capabilities are known.
2. **Control:** intended pawn starts safely; required movement, camera, and input work in PIE.
3. **State:** one authoritative owner changes objective/game state exactly once for the intended event.
4. **Space:** player can traverse the critical path without collision, camera, navigation, or soft-lock failure.
5. **Feedback:** action, progress, damage, success, and failure are readable through required UI/world feedback.
6. **Completion:** required success/failure is reachable; restart restores the initial snapshot without duplicates.
7. **Persistence:** compile/save/reopen preserves the player path.
8. **Delivery:** package exits successfully; the executable launches and passes the packaged smoke path.

For each gate record: precondition, exact player action, expected observation, actual observation, artifact/log reference, verdict, first failure, repair, and retry verdict.
