# Reviewed UE 5.9 results

Store a reviewed pair at `results/v0.2/<campaign>/<task>/<pair>/pair.json`. Each pair includes the initial request and follow-up for both systems. Retain all attempts, including failures. Keep raw logs, game files, private identifiers and unlicensed media outside Git.

Publish a review note with the registered sample size, model revisions, starting conditions, evidence access, interventions and reproduction scope. Disclose the time spent per turn and in total, measured bills, estimates and missing data. A longer run remains eligible for review.

```powershell
python scripts/v02/bench.py validate
python scripts/v02/bench.py summary $firstPair $secondPair
```

The validator rejects simulated pairs. The [protocol](../benchmark/v0.2/README.md) describes the independent evidence each check requires. Only publish media and product comparisons cleared for release.
