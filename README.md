# Unreal Agent Benchmark

[![Repository validation](https://github.com/chasheo/unreal-agent-benchmark/actions/workflows/validate.yml/badge.svg)](https://github.com/chasheo/unreal-agent-benchmark/actions/workflows/validate.yml)
![Unreal Engine 5.9](https://img.shields.io/badge/Unreal%20Engine-5.9-0E1128?logo=unrealengine)
![Protocol v0.2](https://img.shields.io/badge/Protocol-v0.2-32625d)

**How long does it take Codex and SEELE Agent to build the same UE 5.9 game, how much does each run cost, and what can players actually do in the finished build?**

[Run a comparison](benchmark/v0.2/README.md) · [Read the exact prompts](benchmark/v0.2/suite.json) · [Review results](results/README.md) · [Chinese guide](README.zh-CN.md)

## Starting conditions

| | Codex | SEELE Agent |
| --- | --- | --- |
| Engine | UE 5.9 | Same patch and changelist |
| Project | Epic Third Person Blueprint | SimpleGame |
| MCP | Official UE MCP | Official and product MCP |
| Skills | No preinstalled Skills | Full production release |
| Plugins and scripts | No extras preinstalled | Full production release |
| Assets | Fab | Multiple production sources |
| Autonomous extensions | Allowed | Allowed |

The comparison covers each complete system. Both receive identical requests. Each can choose new tools once the run starts. **There is no time limit.** The controller records elapsed time for each turn, including tool setup, asset retrieval, compilation and retries.

## Two requests per game

| Scenario | Initial request | Follow-up in the same session |
| --- | --- | --- |
| R1 · Castle defense | Build a playable medieval defense game with upgrades for towers, infantry and archers. | Allow free tower placement inside the castle and preserve upgrades. |
| R2 · Woodland survival | Create a first-person landscape with gathering, crafting and usable inventory. | Deliver a private Windows build while keeping the editable project and original trees. |

The controller seals the first revision before revealing the next request. Independent reviewers check compilation, play in the editor, persistence after reopening, package provenance, startup and gameplay in the submitted Windows build. Blinded visual comparisons are reported separately.

## Try the offline demo

Use Python 3.12 or newer and PowerShell 7. From the checkout root, run the following commands.

```powershell
$trial = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
python scripts/v02/bench.py demo $trial --task R1 --pair 1
python scripts/v02/bench.py report "$trial/controller"
```

The demo uses local fixtures. It needs no engine installation or credentials. For real runs, follow the [station and adapter guide](benchmark/v0.2/README.md) with a [private configuration](benchmark/v0.2/config.example.json).

## Reading the results

Compare actual time, verified spend, model cost estimates, initial playability, final delivery, retained features and visual votes. Missing bills remain unknown. Failed attempts stay in the denominator. Use a new campaign for every model upgrade and disclose any changes to the starting conditions.

This is an independently maintained project. [Contributing](CONTRIBUTING.md) · [Source and publication notice](NOTICE.md)
