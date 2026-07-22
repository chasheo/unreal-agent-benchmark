# Objective state table

## Outcome

- Player goal:
- Progress feedback:
- Completion feedback:
- Failure feedback:
- Restart entry:

## Authority

- Objective owner:
- Interaction requester:
- Candidate detector:
- UI/presentation readers:

## Transitions

| Current state | Event/request | Preconditions | Next state | Authoritative mutation | Feedback | Repeated-call result |
| --- | --- | --- | --- | --- | --- | --- |
| Initial |  |  |  |  |  | rejected/no-op |
| Active |  |  |  |  |  |  |
| Complete | any gameplay request | terminal | Complete | none | none | no-op |
| Failed | any gameplay request | terminal | Failed | none | none | no-op |

## Evidence

- Valid interaction:
- Invalid target/out-of-range:
- Repeated interaction:
- Completion or failure fires once:
- Reset twice:
- Complete again after reset:
