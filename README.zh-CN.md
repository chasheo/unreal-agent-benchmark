<div align="center">

# Unreal Agent Benchmark

<p align="center">
  <a href="README.md">English</a> &middot;
  <strong>简体中文</strong>
</p>

**一个可复现的 Unreal Engine 5.8 基准，用于检验 AI Agent 能否构建、重开、打包并启动真正可玩的游戏。**

[![仓库验证](https://github.com/44-99/unreal-agent-benchmark/actions/workflows/validate.yml/badge.svg)](https://github.com/44-99/unreal-agent-benchmark/actions/workflows/validate.yml)
[![Unreal Engine 5.8](https://img.shields.io/badge/Unreal%20Engine-5.8-0E1128?logo=unrealengine)](https://www.unrealengine.com/)
[![PowerShell 7](https://img.shields.io/badge/PowerShell-7-5391FE?logo=powershell&logoColor=white)](https://learn.microsoft.com/powershell/)

[SEELE AI 官方 Unreal 游戏创建](https://www.seeles.ai/features/create/unreal-game) · [评测任务](benchmark/) · [评测结果](results/README.md) · [参与贡献](CONTRIBUTING.md)

</div>

## 使用 SEELE AI 创建 Unreal 游戏

这个仓库是个人维护的公开 benchmark。如果你希望直接使用 SEELE AI 创建 Unreal 游戏，而不是自行搭建整套评测环境，请访问官方产品页面：

### [体验 SEELE AI Unreal 游戏创建 →](https://www.seeles.ai/features/create/unreal-game)

## 评测什么？

很多 AI 游戏生成演示只展示截图、代码片段或编辑器操作。本 benchmark 验证完整的游戏交付链路：

- 玩家可以实际操控的游戏循环；
- 明确可观察的目标和胜利/失败状态；
- 编译和 PIE 游戏过程；
- 保存并重新打开后的持久性；
- Win64 打包和打包程序启动；
- 时间、API 成本、失败、重试及人工干预。

评分归属于完整的 **模型 + Agent + MCP + Skill** 系统配置，而不是所谓的“裸模型能力”。

> **当前状态：**UE 5.8 Canary 编译和累计共存测试已经通过，`epic-open-ecosystem-v0.1` 已冻结；目前还没有发布正式跑分结果。

## 对比设计

每个任务都从相同的 Unreal Engine `5.8.0` Third Person Blueprint 干净工程开始。同一任务的提示词字节、初始工程、模型条件、推理等级、时间预算、成本预算、人工编辑规则、共享资产访问能力和评分标准保持一致。

| 配置 | 被测系统 | 公开证据 |
| --- | --- | --- |
| `epic-open-ecosystem` | Codex + 通过验收的 UE 5.8 公开 MCP/CLI 生态 + 公开 Unreal Skill 套件 + 共享私有资产访问 | 公开工具链与 Skills；脱敏结果证据 |
| `seele-agent-system` | SEELE Agent + Unreal 专业生产系统 | 仅公开经批准的脱敏证据 |

### 共享资产访问与保密边界

两组配置均获得由 SeeleAI（全灵（深圳）网络有限公司）提供的同等私有资产检索能力。其实现、内部元数据及运行细节属于保密内容，不在本仓库或公开测评中披露。

共享能力可以提供模型、材质、贴图、植被、建筑、道具、角色、动画、音频、VFX 和 UI 素材等源资产，但不能提供已经完成的 Benchmark 关卡、已经实现的玩法循环、任务专用答案包或完整游戏。资产发现、选择、导入、适配、摆放和集成都计入限时运行，也是被测系统能力的一部分。

如需体验 SeeleAI 的 Unreal 游戏生成系统，请访问[官方 Unreal 游戏创建页面](https://www.seeles.ai/features/create/unreal-game)。

第一版每个“任务 × 配置”只运行一次，共六次运行。它是透明的多任务对比，不是具有统计稳定性的排行榜。

| 任务 | 主要能力 | 预算 |
| --- | --- | ---: |
| `coastal-village-explorer-v0.1` | 探索、地形、交互和世界可读性 | 60 分钟 / 15 美元 |
| `dungeon-escape-v0.1` | 关卡流程、目标、危险、UI 和重开 | 90 分钟 / 20 美元 |
| `arena-bot-v0.1` | 玩家控制、AI 导航、战斗、胜负和重玩 | 120 分钟 / 30 美元 |

正式任务提示词和评分标准位于 [`benchmark/`](benchmark/)。

## 证据与评分

每个任务总分为 100 分：

| 评分维度 | 分值 |
| --- | ---: |
| 核心可玩循环 | 50 |
| 工程有效性 | 15 |
| 打包与交付 | 10 |
| 自主验证与失败恢复 | 10 |
| 视觉与交互质量 | 10 |
| 效率 | 5 |

声称任务完成必须提供六道验证门的直接证据：

1. 编译；
2. PIE 玩家路径；
3. 保存并重新打开；
4. 打包；
5. 启动打包程序；
6. 打包后的玩家路径冒烟测试。

失败和未完成的运行也会保留。截图、编辑器中存在资产或打包命令成功，都不能单独证明游戏真正可玩。

公开证据采用严格白名单：最终截图和视频、玩法验收结果、编译/PIE/保存重开/打包结论、脱敏耗时与资产数量统计，以及不含私有实现的失败摘要。原始 Agent 轨迹、完整终端日志、Skill 加载记录、资产服务响应、内部路径、端点、标识符、下载地址、私有源码，以及私有系统的哈希或版本均不得公开。

## 冻结的 UE 5.8 公开生态

公开配置先在一次性 UE `5.8.0` Canary 工程中逐项验收。每个组件必须先通过独立编译/运行检查，再通过累计共存门槛：本地回环端点、类型化写入回查、受审计 Python、PIE 启动/输入/停止、保存/关闭/重开以及清理持久化。

| 组件 | 冻结版本 | 作用 |
| --- | --- | --- |
| Epic 原生 MCP + AllToolsets | UE `5.8.0` CL `55116800` | 主要的编辑器原生 MCP 与 Toolsets |
| VibeUE | `87ec7e63fd3552d65ac6c2d793ee2b675061a2da` | 原生 Toolset 扩展和受审计 Python |
| db-lyon `ue-mcp` | `ff3edabd86243f6cf9bb6bcab2d92e645241d962` | 广覆盖编辑器与构建网关 |
| soft-ue-cli | `319635a1ffa31f9ece21193f500265e5c1cfad78` | PIE 输入、CLI、取证与恢复 |
| unreal-api-mcp | `21559e3932fc31db57cb383fd0f3172a18177934` | UE 5.8 C++ API 查询 |
| UnrealMotionGraphicsMCP | `adab2ead1eda523cdeb358e89b5478488551904e` | 专门的 UMG/BlueCode 后备能力 |

Monolith 和 UnrealAgentPlayer 被明确排除在 v0.1 之外：Monolith 没有通过 UnrealGame 构建与仅回环监听安全门；UnrealAgentPlayer 没有通过 UE 5.8 UHT 编译。完整的准入记录、端点、能力路由、已知问题、数量和 Python 审计字段固定在 [`epic-open-ecosystem-v0.1.json`](benchmark/configurations/epic-open-ecosystem-v0.1.json)。

## 公开 Unreal Skill 套件

`epic-open-ecosystem` 配置使用一个原样引入的 Epic Skill，以及十八个独立编写的 Unreal 生产 Skill。

| 领域 | Skills |
| --- | --- |
| 入口与上下文 | `unreal-game-builder`、`unreal-project-context`、`unreal-asset-management` |
| 开发与框架 | `unreal-blueprint-cpp-authoring`、`unreal-gameplay-framework` |
| 玩家循环 | `unreal-player-controls`、`unreal-objectives-interactions` |
| 关卡与世界 | `unreal-level-design`、`unreal-terrain-pcg`、`unreal-world-composition` |
| AI 与战斗 | `unreal-ai-navigation`、`unreal-combat-systems` |
| 表现层 | `unreal-ui-umg`、`unreal-animation`、`unreal-materials-lighting`、`unreal-vfx-audio` |
| 验证 | `unreal-performance-profiling`、`unreal-playtest-delivery` |

`skills/epic-unreal-mcp` 原样保留 [`EpicGames/unreal-engine-skills-for-claude-code-plugin`](https://github.com/EpicGames/unreal-engine-skills-for-claude-code-plugin) 中经过批准的文件，并固定到以下 commit：

```text
766fb42370d9e251f7524fffb12cfdbc5b11a426
```

[`skills/public-suite.json`](skills/public-suite.json) 固定了全部 19 个运行时 Skill 目录及其文件哈希。[`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md) 记录了五个公开参考来源、版本、许可证、借鉴范围和 API 排除边界。

验证公开 Skill 套件：

```powershell
pwsh -NoProfile -File ./scripts/Test-PublicSkills.ps1
```

## 快速开始

### 环境要求

- Windows 和 PowerShell 7；
- Unreal Engine `5.8.0`，changelist `55116800`；
- 本地合法安装的 Third Person Blueprint 模板；
- Epic 的 `ModelContextProtocol` 和 `AllToolsets` 插件；
- Visual Studio 2022 C++ 工具链、Git、Codex、Node.js、Python 和 `uv`；
- 用于录制证据的 FFmpeg 或 OBS。

不要提交 API 凭据、复制的 Unreal 内容、Fab 资产或私有系统材料。

### 1. 检查环境

```powershell
pwsh -NoProfile -File ./scripts/Test-BenchmarkEnvironment.ps1
pwsh -NoProfile -File ./scripts/Test-PublicSkills.ps1
```

### 2. 创建本地基线工程

```powershell
pwsh -NoProfile -File ./scripts/New-BenchmarkProject.ps1
```

脚本会把本地已授权的 Unreal 内容复制到 Git 忽略的 `.local/baseline/UnrealAgentBench58/`。仓库不会重新分发这些内容。

### 3. 创建隔离运行

```powershell
$runId = 'arena-bot-epic-open-ecosystem-r01'

pwsh -NoProfile -File ./scripts/New-BenchmarkRun.ps1 `
  -BenchmarkId arena-bot-v0.1 `
  -RunId $runId `
  -ConfigurationId epic-open-ecosystem `
  -AgentHarness codex `
  -Model provider/model-id `
  -Reasoning high `
  -SkillCommit <public-suite-commit>
```

每次运行都拥有独立工程、精确的 `prompt.md`、证据目录和固定的 `run-manifest.json`。公开生态运行还会获得一份固定的工程根 `AGENTS.md`，用于发现复制进工程的 Skill 套件、把实现任务路由到已准入的公开 MCP/CLI 层，并在提交完成证据前要求生成实现过程产物。

把已经通过 UE 5.8 Canary 验收的项目插件安装到新运行工程：

```powershell
pwsh -NoProfile -File ./scripts/Install-EpicOpenEcosystem.ps1 `
  -RunRoot ".local/runs/$runId"
```

### 4. 记录 MCP 清单并验证运行配置

启动 `127.0.0.1:8000` 的 Epic MCP 和 `127.0.0.1:8080` 的 SoftUEBridge。验证脚本会从 `Saved/UE_MCP_Bridge/port.json` 发现 db-lyon 的工程专属回环端口，并从存活实例记录中发现 UmgMcp 端点，然后执行：

```powershell
pwsh -NoProfile -File ./scripts/Test-EpicOpenEcosystem.ps1 `
  -ProjectFile ".local/runs/$runId/project/UnrealAgentBench58.uproject" `
  -EvidencePath ".local/runs/$runId/evidence/open-ecosystem.json"

pwsh -NoProfile -File ./scripts/Test-UnrealMcp.ps1 `
  -EvidencePath ".local/runs/$runId/evidence/mcp.json"

pwsh -NoProfile -File ./scripts/Test-AgentRunConfiguration.ps1 `
  -RunRoot ".local/runs/$runId"
```

以生成的工程作为公开 Agent 的工作目录，再将生成的提示词原样交给 Agent，不要添加针对具体任务的实现提示。工程根 `AGENTS.md` 为该配置下的所有任务提供相同的身份、Skill 和工具路由。完整评测记录只保留在受控的本地运行目录；对外只发布上文允许的脱敏白名单证据。

## 发布评测结果

结果保存到：

```text
results/<task-id>/<configuration-id>/<run-id>/result.json
```

然后执行验证：

```powershell
pwsh -NoProfile -File ./scripts/Test-RunResult.ps1 `
  -Path ./results/<task-id>/<configuration-id>/<run-id>/result.json
```

提交评测结果或协议修改前，运行完整仓库验证：

```powershell
pwsh -NoProfile -File ./scripts/validate_repository.ps1
```

提交任务、评分器、公开 Skill 或结果修改前，请先阅读 [`CONTRIBUTING.md`](CONTRIBUTING.md)。

## 仓库结构

```text
benchmark/     固定的任务、提示词、预算和评分标准
skills/        Epic Skill、独立公开 Skills 和来源清单
schemas/       机器可读的结果格式
scripts/       环境、基线工程、运行和验证工具
tests/         PowerShell 行为与策略测试
results/       评测结果格式和经过批准的证据
docs/plans/    Benchmark 设计与实施计划
.local/        生成的工程与证据，由 Git 忽略
```

## 项目与知识产权边界

这是个人 benchmark 仓库，不是 SEELE AI 官方产品仓库。仓库可以包含原创评测自动化、公开任务、公开 Skills、许可证、数据格式和经过批准的脱敏结果证据，但不能包含雇主源代码、公司 Skill 名称或正文、私有 MCP Schema、私有提示词或原始日志、专有工程、未公开资产、内部路径或服务细节、私有系统哈希或版本、Unreal 模板内容、插件二进制、未授权 Fab 内容或凭据。

执行 SEELE Agent、发布公司系统结果媒体、使用品牌宣传结论或披露非公开系统细节，都需要另行取得公司批准。

在仓库维护者正式选择并添加许可证前，本仓库不授予通用再分发许可。
