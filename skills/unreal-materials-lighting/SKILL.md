---
name: unreal-materials-lighting
description: Use when an Unreal Engine scene needs materials, instances, landscape or mesh shading, decals, lighting, exposure, fog, reflections, post-process, visual hierarchy, or repair of unreadable and overly expensive rendering.
---

# Unreal Materials and Lighting

Use rendering to communicate gameplay first. Read `references/materials-lighting-postprocess.md` and fill `assets/templates/visual-brief.md` before a broad visual pass.

1. Define focal subjects, navigational hierarchy, required environment states, target hardware, and measurable visual problems.
2. Inspect existing master materials, instances, texture sets, lights, exposure, reflection method, fog, post-process volumes, scalability, and performance evidence.
3. Follow `epic-unreal-mcp` and confirm live schemas before creating or changing assets.
4. Build a small representative view. Prefer instances and shared parameter conventions; change light and post-process settings in bounded passes.
5. Validate from the gameplay camera in bright/dark and indoor/outdoor extremes, then check shader complexity, overdraw, shadows, reflections, and packaged consistency.

Keep objective, threat, interactable, and path readability above decorative uniformity. Stop on missing material dependencies, uncontrolled exposure, a post-process change that hides feedback, unbounded shader permutations, or performance changes without before/after evidence. Return the visual brief, asset/settings changes, comparison captures, readability checks, and performance risks.
