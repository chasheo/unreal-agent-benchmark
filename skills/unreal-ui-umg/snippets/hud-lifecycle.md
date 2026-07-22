# HUD lifecycle

```text
Local presentation owner starts
  if root widget is absent: create it with an owning player
  add it to the intended viewport layer once
  query current gameplay state
  render initial values
  subscribe once to typed state events

State event arrives
  validate the widget and source identity
  update only the affected presentation fields

Mode changes
  set visibility, focus, cursor, pause policy, and input mode together
  on close, restore gameplay focus and input mode

Owner ends or widget is replaced
  unsubscribe all events
  remove the owned widget
  clear references
```

Proof: open/close repeatedly, replace the Pawn or state source, restart PIE, and verify one root widget, one subscription set, correct initial values, and restored player control.
