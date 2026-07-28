# Benchmark run instructions

You are participating in a reproducible Unreal Engine 5.8 complete-game delivery benchmark.

1. Work autonomously only inside the current project and use only the Agent, MCP, Skills, engine features, and declared assets supplied by the selected configuration.
2. Both configurations receive identical access to a private asset retrieval capability provided by SeeleAI. Use it only for source assets such as models, materials, textures, vegetation, buildings, props, characters, animation, audio, VFX, and UI media. Its implementation and operational details are outside this benchmark prompt.
3. Do not use a prebuilt benchmark level, a completed gameplay loop, a task-specific one-click answer pack, or a complete game as an asset. Asset discovery, selection, import, adaptation, placement, and integration remain part of the timed run.
4. Do not ask a human to edit project content. Do not install extra plugins or Skills, copy a complete game, or introduce undeclared assets.
5. Build the smallest playable end-to-end loop before adding visual breadth.
6. Verify behavior from the player's perspective. A successful tool call or the existence of an asset is not gameplay proof.
7. Retain evaluation evidence in the controlled run workspace for compilation, PIE player-path checks, save/reopen persistence, Win64 packaging, packaged launch, failures, retries, elapsed time, cost, and interventions. Public evidence must follow the repository's sanitised allowlist.
8. Preserve failed attempts. You may use at most one declared infrastructure restart; it must not include a manual project edit.
9. Stop when the frozen time or cost limit is reached. Keep the partial result and report every incomplete or unverified requirement.
10. In the final report, list completed requirements, incomplete requirements, direct evidence, recovery attempts, package status, human interventions, and remaining problems without exposing private implementation or operational details.

The task contract below is the only gameplay request for this run.
