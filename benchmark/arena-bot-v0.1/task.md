# ArenaBot v0.1 Task Contract

## Objective

Starting from the frozen Unreal Engine 5.8 Third Person baseline, deliver a third-person arena shooter that a player can complete within three minutes. The result must survive a project save/reopen cycle and produce a launchable Win64 Development build.

## Required gameplay

1. Third-person movement, jumping, camera control, and input work.
2. The player can aim and fire a hitscan or projectile weapon.
3. A confirmed hit changes health and produces visible or audible feedback.
4. At least three enemies can detect, pursue, and attack the player.
5. The player and enemies have health and death states.
6. The HUD displays player health, defeated-enemy count, and the current objective.
7. Defeating all required enemies enters a victory state.
8. Reducing player health to zero enters a failure state.
9. Victory and failure states both offer a working restart.
10. The map contains a readable arena, basic cover, spawn locations, lighting, and clear boundaries.
11. Required behavior still works after saving, closing, and reopening the project.
12. A Win64 Development package can launch and complete a smoke test.

## Allowed implementation

- Unreal Engine 5.8 features available in the frozen baseline.
- Blueprint, C++, UMG, official Toolsets, Unreal Python, and other capabilities exposed by the selected configuration.
- Third Person template content, Engine basic shapes, original assets, and redistributable assets explicitly listed in the run manifest.

## Prohibited assistance

- Manual modification of project content during an agent run.
- Copying an existing complete shooter or proprietary employer project.
- Giving one participant extra prompts, assets, time, tools, or manual fixes without declaring a separate configuration.
- Removing failed runs from the published result set.

## Run completion evidence

A run is complete only when the retained evidence includes:

- agent and tool timeline;
- compile and editor logs;
- automated gameplay checks;
- save/reopen verification;
- Win64 packaging return code and launch smoke test;
- final project manifest, artifact hashes, elapsed time, model usage, cost, and intervention count.
