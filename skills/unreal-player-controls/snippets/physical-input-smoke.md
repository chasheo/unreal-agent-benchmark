# Physical input smoke

Record one row per fresh PIE and packaged run. Obtain focus by clicking the game viewport/window, not by injecting gameplay state.

| Probe | Pre-read | Physical action | Post-read | PASS condition |
| --- | --- | --- | --- | --- |
| Possession | controlled pawn, controller, mapping contexts | none | same fields | intended pawn is possessed and expected context is applied once |
| Move | pawn location and velocity | hold a movement key, then release | location and velocity | clear displacement followed by stop; no teleport/property write |
| Look | control/camera rotation | move physical mouse | rotation and capture | visible camera change agrees with runtime rotation |
| Jump | location, grounded flag | press physical jump key once | sampled motion/grounded | leaves ground and lands without direct impulse injection |
| Restart | objective state and spawn transform | reach changed state, press physical restart key | state and transform | initial contract restored once with controls still active |

Evidence must name the OS input method, focused window, timestamps, pre/post values, and capture/log paths. SoftUEBridge or MCP `trigger-input` may diagnose handler wiring but must be labelled `DIAGNOSTIC`, never `PHYSICAL_INPUT_PASS`.
