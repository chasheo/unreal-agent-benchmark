# Unreal Agent Benchmark 中文指南

[English homepage](README.md) · [运行手册](benchmark/v0.2/README.md) · [原始题面与验收项](benchmark/v0.2/suite.json) · [结果规范](results/README.md)

面对相同的制作和续改需求，Codex 与 SEELE Agent 各花多久、花多少钱，交付的 UE 5.9 游戏实际能玩到什么程度？

| 初始条件 | Codex | SEELE Agent |
| --- | --- | --- |
| 引擎 | UE 5.9 | 同一补丁与构建版本 |
| 工程 | Epic 官方第三人称蓝图模板 | SimpleGame |
| MCP | 官方 | 官方及自研 |
| Skills、插件与脚本 | 无额外预装 | 完整生产配置 |
| 资产 | Fab | 多种生产来源 |
| 自主扩展 | 允许 | 允许 |

首轮有塔防与林地生存两题。先交付可玩的工程，封存后再给同一会话发送续改要求。塔防需要保留升级并实现自由布防，生存游戏需要保留可编辑工程和原树木，交付可实玩的 Windows 版本。

**各轮不设时间上限。** 从发送请求起记录各自耗时，包含工具安装、素材获取、编译、重试与修复。单列每轮和总耗时、真实账单与估算费用。独立验收检查编译、PIE 玩法、重开、打包、启动和包内玩法。画面另做盲评。

使用 Python 3.12 及以上版本和 PowerShell 7，在仓库根目录运行离线示例。

```powershell
$trial = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
python scripts/v02/bench.py demo $trial --task R1 --pair 1
python scripts/v02/bench.py report "$trial/controller"
```

示例只验证流程。真实运行需准备独立环境并完成资格核验。参见[中文设计说明](docs/plans/2026-12-21-ue59-v0.2-benchmark-design.zh-CN.md)。
