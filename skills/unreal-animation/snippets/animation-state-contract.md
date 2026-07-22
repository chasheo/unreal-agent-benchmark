# Animation state contract

| Presentation state/action | Gameplay source | Entry rule | Exit/interruption rule | Asset/slot | Timing event | Cleanup | Runtime proof |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Locomotion | velocity/movement state |  |  |  | none |  |  |
| Primary action | action owner | request accepted | completed/canceled |  |  |  |  |
| Hit reaction | health event | valid damage | blend-out/death |  | none |  |  |
| Death | health owner | death transition once | restart only |  | none |  |  |

Record skeleton, mesh, Anim Blueprint, root-motion policy, required montage sections, and behavior when an asset cannot play. Prove rapid transitions and repeated reset do not leave the character locked.
