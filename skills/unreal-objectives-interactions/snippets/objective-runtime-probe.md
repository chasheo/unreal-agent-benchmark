# Objective runtime probe

Define these project-specific fields before PIE:

```text
owner class/label:
state getter/property:
progress getter/property:
terminal transition count:
interactable consumed/enabled field:
restart command exposed to the player:
```

Probe sequence:

1. Read initial owner state, progress, terminal count, and interactable state.
2. Perform one invalid player interaction; read the same fields and require no progress or terminal transition.
3. Perform the legitimate interaction path; read after every step and require only the declared transition.
4. Repeat the terminal action; terminal count and reward/score must remain unchanged.
5. Use the real player restart control; require the exact initial state and no duplicated owner, binding, timer, prompt, or interactable.

Use typed runtime getters such as db-lyon `editor.get_runtime_values`. `invoke_function` is acceptable only for a side-effect-free getter. Direct state setters, actor deletion, teleport, or MCP input injection invalidate the result.
