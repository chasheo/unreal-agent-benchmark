---
name: unreal-project-context
description: Use when beginning or resuming Unreal Engine work and the active project, maps, framework, plugins, content, compile state, logs, or available MCP capabilities are not yet established.
---

# Unreal Project Context

Establish the real target before mutation. Unknown live state must remain explicit.

1. Run `scripts/Scan-UnrealProject.ps1` for a read-only filesystem inventory when a `.uproject` is available.
2. Read `references/project-inspection.md` for the live-editor checks the scanner cannot prove.
3. Fill `assets/templates/context-report.json`; cite the source of every non-obvious conclusion.
4. Follow `epic-unreal-mcp` to discover live Toolsets and project Agent Skills. Do not import method names from another MCP.

The stage passes only when project identity, active/default map, player-control chain, relevant state owners, input path, reusable assets, compile/PIE health, recovery point, and next required capabilities are known. Stop on a wrong target, initializing editor, unresolved blocking compile error, or unclear owner.

End with three decisions: **reuse**, **create/change**, and **blockers**. Preserve unrelated dirty work and never use a destructive reset to manufacture a clean context.
