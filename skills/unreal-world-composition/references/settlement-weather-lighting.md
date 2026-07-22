# Settlement, weather, and lighting

## Settlement layout

- Start with circulation: entry, primary route, secondary loops, service paths, plazas, interiors, exits, and recovery paths.
- Place landmarks at decision points and use building massing to frame the next meaningful destination.
- Reserve gameplay clearances before placing modular architecture, props, or vegetation.
- Check doors, stairs, thresholds, cover, interiors, roofs, and navigation against real player/AI metrics.
- Reuse modular kits consistently; track pivot, grid, scale, collision, material, and dependency assumptions.

## Weather and time of day

Define a finite set of named states and transitions. For each state record visibility, light direction, exposure, fog, precipitation, wind, wetness, audio, gameplay effects, and transition duration. Keep gameplay authority separate from visual controllers.

Test the critical path in the darkest, foggiest, and most visually active required state. Objectives, threats, interactables, and hazards must remain readable. Verify repeated state changes do not accumulate components, sounds, particles, or timers.

## Lighting pass

Establish key direction and exposure first, then skylight/fill, local guidance lights, reflections, fog, and post-process. Check indoor/outdoor transitions, camera adaptation, shadow stability, and packaged consistency.
