# Behavior Tree, StateTree, and EQS routing

## Choose the decision system

| Need | Prefer |
| --- | --- |
| Hierarchical selectors/sequences with reusable tasks and services | Behavior Tree with Blackboard |
| Explicit state transitions, evaluators, tasks, and guarded enter/exit behavior | StateTree |
| Spatial candidate generation, filtering, and scoring | EQS called by either decision system |
| Very small deterministic loop | Controller/component logic when a data asset adds no value |

Do not combine systems until one cannot express a named requirement cleanly.

## Behavior Tree checks

Define Blackboard key types and writers, decorator abort behavior, task success/failure, service cadence, and cleanup on abort. Every task must finish, fail, or time out.

## StateTree checks

Define state selection conditions, transition priority, task enter/tick/exit, evaluator data ownership, completion events, and fallback state. Ensure interrupted tasks release movement, timers, and delegates.

## EQS checks

Record generator context, filters, scoring weights, run mode, failure result, and debug evidence. A query that returns no item must cause an intentional fallback rather than a stalled decision.
