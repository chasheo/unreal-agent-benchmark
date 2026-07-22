---
name: unreal-vfx-audio
description: Use when an Unreal Engine game needs Niagara, particles, impact effects, trails, ambience, Sound Cues, MetaSounds, spatial audio, music, UI sounds, or a coordinated feedback pass for gameplay events.
---

# Unreal VFX and Audio

Map feedback to authoritative events and player decisions. Read `references/feedback-stack.md` and fill `snippets/feedback-event-map.md` before adding repeated effects.

1. List gameplay events that need anticipation, confirmation, state, failure, or terminal feedback; rank them by player importance.
2. Inspect existing Niagara systems, audio assets, attenuation/concurrency, sockets, materials, event sources, and lifecycle ownership.
3. Follow `epic-unreal-mcp` to discover live schemas before authoring or placement.
4. Build one feedback stack at a time. Bind to a typed event, set spatial/source ownership, define duration and cleanup, then test repeated and interrupted playback.
5. Validate from the gameplay camera and listener position with required weather, lighting, UI, combat, and performance load.

Effects may confirm a result but never decide it. Stop on unbounded spawn rate, missing pooling/cleanup, duplicated loops, incorrect spatialization, feedback that obscures a higher-priority cue, or an effect whose source event can fire repeatedly without deduplication. Return the event map, asset and attachment decisions, concurrency/lifecycle proof, captures, and remaining accessibility or performance risks.
