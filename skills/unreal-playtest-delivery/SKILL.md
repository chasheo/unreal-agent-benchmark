---
name: unreal-playtest-delivery
description: Use when Unreal Engine work must be compiled, exercised in PIE, saved and reopened, packaged, launched, smoke-tested, or triaged from logs before a completion or delivery claim.
---

# Unreal Playtest and Delivery

Completion is an evidence claim. Read `references/pie-persistence-package.md` for the verification ladder and `references/failure-triage.md` when a gate fails. Track results in `assets/templates/verification-matrix.md` and preserve the first causal failure with `assets/templates/failure-record.md`.

1. Define the exact player path and delivery target before testing.
2. Follow `epic-unreal-mcp` to discover live compile, PIE, save, and editor operations; confirm schemas before calls.
3. Run gates in order: compile, PIE player path, save/reopen, package, launch, packaged smoke.
4. Record each gate as `PASS`, `FAILED`, `BLOCKED`, or `UNVERIFIED` with direct evidence. Use `scripts/Test-DeliveryEvidence.ps1` to reject an unsupported completion claim.
5. On failure, stop downstream polish, preserve logs and command context, identify the first causal error, repair the smallest owner, and rerun the failed gate plus affected earlier/later gates.

Do not treat asset existence, editor appearance, Blueprint compile alone, package creation alone, or a screenshot alone as proof of the requested player outcome. If any required completion gate lacks direct evidence, report `UNVERIFIED`; if an external prerequisite prevents a run, report `BLOCKED`. Return the verification matrix, evidence paths, failure records, changed files/assets, and an honest completion verdict.
