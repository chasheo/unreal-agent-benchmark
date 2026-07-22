# UMG state projection

## Data flow

Use authoritative owner -> typed change event -> local presentation owner -> widget update. On widget creation, query the current value before subscribing so late creation shows correct state immediately.

| UI element | Source example | Update trigger | Never own |
| --- | --- | --- | --- |
| Health bar | Health component | health-changed event | current health |
| Objective text | Objective owner | progress/terminal event | objective progress |
| Crosshair state | weapon/interaction query | targeting/action event | hit adjudication |
| Pause menu | PlayerController | explicit mode transition | gameplay pause rules |

## Layout and accessibility

- Anchor and size from the intended screen region, not from one editor resolution.
- Check DPI scaling, safe zones, localization expansion, long labels, and font readability.
- Maintain contrast against the most difficult required background and lighting state.
- Provide more than color alone for critical status.
- Keep prompts short, action-oriented, and consistent with actual mappings.

## Runtime checks

Test initial state, rapid updates, owner destruction/replacement, terminal state, menu transitions, resize/aspect changes, and restart. Count root widgets and event subscriptions after repeated initialization. UI appearance without correct lifecycle and data flow is not completion.
