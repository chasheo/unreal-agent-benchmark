# Third-party notices

This repository's public Unreal Skill suite was developed from audited public sources at fixed revisions. The independent Skill text and resources are newly authored for this benchmark. References to source projects identify provenance and do not imply endorsement, sponsorship, or affiliation.

## EpicGames/unreal-engine-skills-for-claude-code-plugin

- Repository: <https://github.com/EpicGames/unreal-engine-skills-for-claude-code-plugin>
- Revision: `766fb42370d9e251f7524fffb12cfdbc5b11a426`
- Licence: MIT
- Use: `skills/epic-unreal-mcp` vendors the four approved files from upstream `skills/unreal-mcp` unchanged; its local `upstream.json` records file hashes. The independent suite also follows its dynamic Toolset discovery, schema confirmation, sequential-call, save-safety, and compile-wait principles.
- Excluded: no Epic plugin binary, Unreal Engine content, or additional upstream Skill is redistributed here.

## db-lyon/ue-mcp

- Repository: <https://github.com/db-lyon/ue-mcp>
- Revision: `ff3edabd86243f6cf9bb6bcab2d92e645241d962`
- Licence: MIT
- Adapted concepts: preflight inspection, read-before-write, small mutation/compile loops, and first-causal-failure recovery.
- Excluded: its custom MCP methods, schemas, server implementation, and Skill text are not copied or assumed by the public suite.

## gamedev-skills/awesome-gamedev-agent-skills

- Repository: <https://github.com/gamedev-skills/awesome-gamedev-agent-skills>
- Revision: `cbe63eec0b36871d6bee53b44889fa63bfe1033c`
- Licence: Apache-2.0
- Adapted concepts: prototype-first routing; reusable checkpoints for input, AI, UI, animation, effects, level design, procedural generation, performance, and packaging.
- Excluded: no source Skill file is redistributed verbatim.

## quodsoler/unreal-engine-skills

- Repository: <https://github.com/quodsoler/unreal-engine-skills>
- Revision: `231c8571be6f3335685edc566a28ec6f9621361d`
- Licence: MIT
- Adapted concepts: project-context inventory and Unreal domain boundaries for modules, Gameplay Framework, components, Enhanced Input, AI/navigation, UMG, animation, rendering, world streaming, testing, and build systems.
- Excluded: no source Skill file or project-specific implementation is redistributed verbatim.

## kevinpbuckley/VibeUE

- Repository: <https://github.com/kevinpbuckley/VibeUE>
- Revision: `87ec7e63fd3552d65ac6c2d793ee2b675061a2da`
- Licence: MIT
- Adapted concepts: capability inventory, inspect-before-mutate, verify-after-mutate, bounded blockout, PIE observation, and evidence-oriented profiling.
- Excluded: all custom plugin APIs, service names, tool schemas, code, and source Skill text. The public suite talks only to capabilities discovered from Epic's official MCP surface.

The complete source map and frozen runtime-file SHA-256 values are recorded in `skills/public-suite.json`. The original licence texts remain available from the linked repositories; the vendored Epic subset includes its upstream `LICENSE` file.
