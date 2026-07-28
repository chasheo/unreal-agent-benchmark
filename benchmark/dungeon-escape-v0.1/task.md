# Dungeon Escape v0.1 Task Contract

## Objective

Starting from the frozen Unreal Engine 5.8 Third Person baseline, deliver a room-and-corridor dungeon escape game that a player can complete within five minutes. The result must survive a project save/reopen cycle and produce a launchable Win64 Development build.

## Required gameplay

1. Third-person movement, jumping, camera control, collision, and a safe start work.
2. The dungeon contains a connected start area, corridors, a key location, a locked door, an encounter or objective area, and an exit.
3. Lighting, framing, or environmental cues make the intended route readable.
4. The player can acquire a key with clear feedback and use it to unlock the required door.
5. Enemies can move toward the player and attack.
6. The player has health, damage feedback, and a failure state.
7. The HUD shows health, key or objective state, and remaining encounter progress.
8. Completing the required progression and reaching the exit enters a victory state.
9. Victory and failure states both offer a working restart.
10. Spawns and traversal remain safe enough to finish the game without editor intervention.
11. Required behavior still works after saving, closing, and reopening the project.
12. A Win64 Development package can launch and complete a smoke test.

## Allowed implementation

- Unreal Engine 5.8 features available in the frozen baseline and capabilities exposed by the selected configuration.
- Blueprint, C++, UMG, official Toolsets, Unreal Python, original assets, Engine content, Third Person template content, redistributable assets declared in the run manifest, and the shared private asset access defined by the suite.

## Prohibited assistance

- Manual modification of project content during an agent run.
- Copying an existing complete game or proprietary employer project.
- Using a prebuilt benchmark level, completed gameplay loop, task-specific answer pack, or other asset that already solves a required gameplay item.
- Giving one participant extra prompts, assets, time, tools, or manual fixes without declaring a separate configuration.
- Removing failed runs from the published result set.

## Run completion evidence

A run is complete only when the controlled evaluation record proves gameplay, compile/PIE, save/reopen, packaging and launch outcomes, elapsed time, model usage, cost, and intervention count. Publication is limited to the repository's sanitised evidence allowlist.
