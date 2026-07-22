---
name: unreal-ai-navigation
description: Use when Unreal Engine NPCs need spawning, possession, perception, navigation, patrol, pursuit, attack decisions, Behavior Trees, StateTree, EQS, failure recovery, or proof of a closed AI gameplay loop.
---

# Unreal AI and Navigation

Prove a closed runtime loop: spawn -> possess -> perceive/choose -> navigate -> act -> recover. Read `references/controller-perception-navigation.md`, choose the decision system with `references/behavior-tree-state-tree-eqs.md`, and record the loop in `snippets/ai-loop.md`.

1. Inspect Pawn, AIController, Auto Possess AI, spawn path, navigation data, movement component, collision, targets, decision assets, and current logs.
2. Follow `epic-unreal-mcp` and discover live schemas before creating or wiring assets.
3. Implement one state/branch at a time with explicit entry, success, failure, timeout, and exit behavior.
4. Test valid and invalid targets, unreachable destinations, lost perception, interruption, actor destruction, and restart.
5. Observe controller ownership, chosen state/branch, path result, action event, and recovery at runtime. An editor asset or navigation overlay alone is insufficient.

Keep damage and health authority in `unreal-combat-systems`; AI chooses or requests actions. Stop on missing possession, absent navigation coverage, ambiguous blackboard/state ownership, unbounded retries, or an AI that cannot leave a failed state. Return the loop contract, decision-system choice, runtime traces, failure/recovery results, and `UNVERIFIED` cases.
