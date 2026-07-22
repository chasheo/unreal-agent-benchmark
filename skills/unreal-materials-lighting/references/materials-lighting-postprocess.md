# Materials, lighting, and post-process

## Material discipline

- Reuse a master only when its shading model, blend mode, vertex requirements, and parameter surface fit the asset.
- Use material instances for per-asset variation; keep parameter names and units consistent.
- Verify texture color space, channel packing, normal format, UV scale, mip behavior, and virtual-texture expectations.
- Treat translucent, masked, world-position-offset, and layered materials as explicit performance decisions.

## Lighting order

1. Establish key direction and time/environment intent.
2. Set exposure policy and test adaptation transitions.
3. Add skylight/fill and reflections.
4. Add local lights that guide play or explain sources.
5. Add fog, atmosphere, and post-process last.

## Player-camera proof

Check the critical route, objectives, threats, interaction prompts, characters, water/terrain edges, interiors, and terminal feedback in every required environment state. Inspect shadow acne/leaks, temporal instability, reflection errors, emissive clipping, and adaptation delays while moving.

Measure representative views before optimization. Reduce unnecessary material features, overlapping lights, shadow cost, transparency, and post-process layers only after identifying the limiting pass.
