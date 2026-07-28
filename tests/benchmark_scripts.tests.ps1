[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$modulePath = Join-Path $repoRoot 'scripts/Benchmark.Common.psm1'

Import-Module $modulePath -Force

$script:assertionCount = 0

function Assert-True {
    param([bool]$Condition, [string]$Message)
    $script:assertionCount++
    if (-not $Condition) {
        throw "Assertion failed: $Message"
    }
}

function Assert-Equal {
    param($Actual, $Expected, [string]$Message)
    $script:assertionCount++
    if ($Actual -ne $Expected) {
        throw "Assertion failed: $Message. Expected '$Expected', got '$Actual'."
    }
}

function Assert-Throws {
    param([scriptblock]$Action, [string]$Message, [string]$ErrorPattern)
    $script:assertionCount++
    try {
        & $Action
    }
    catch {
        if (-not [string]::IsNullOrWhiteSpace($ErrorPattern) -and $_.Exception.Message -notlike $ErrorPattern) {
            throw "Assertion failed: $Message. Exception '$($_.Exception.Message)' did not match '$ErrorPattern'."
        }
        return
    }
    throw "Assertion failed: $Message. Expected an exception."
}

function Write-FixtureMcpEvidence {
    param([Parameter(Mandatory)][string]$RunRoot)
    $evidencePath = Join-Path $RunRoot 'evidence/mcp.json'
    [ordered]@{
        schema_version = 1
        url = 'http://127.0.0.1:8000/mcp'
        success = $true
        tools = @(
            [ordered]@{ name = 'deep_research'; description = 'research' },
            [ordered]@{ name = 'execute_python_code'; description = 'python' },
            [ordered]@{ name = 'discover_python_module'; description = 'module' },
            [ordered]@{ name = 'discover_python_class'; description = 'class' },
            [ordered]@{ name = 'discover_python_function'; description = 'function' },
            [ordered]@{ name = 'list_python_subsystems'; description = 'subsystems' },
            [ordered]@{ name = 'terrain_data'; description = 'terrain' },
            [ordered]@{ name = 'list_toolsets'; description = 'list' },
            [ordered]@{ name = 'describe_toolset'; description = 'describe' },
            [ordered]@{ name = 'call_tool'; description = 'call' }
        )
        toolsets = @('ActorToolset', 'BlueprintToolset')
    } | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $evidencePath -Encoding utf8NoBOM
    $manifest = Get-Content -Raw -LiteralPath (Join-Path $RunRoot 'run-manifest.json') | ConvertFrom-Json
    if ($manifest.configuration_id -eq 'epic-open-ecosystem') {
        [ordered]@{
            schema_version = 1
            configuration_id = 'epic-open-ecosystem'
            lock_id = $manifest.ecosystem_lock.id
            lock_sha256 = $manifest.ecosystem_lock.sha256
            success = $true
            endpoints = [ordered]@{
                epic_mcp = [ordered]@{ available = $true }
                db_lyon_bridge = [ordered]@{ available = $true }
                soft_ue_bridge = [ordered]@{ available = $true }
                umg_mcp = [ordered]@{ available = $true }
            }
        } | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $RunRoot 'evidence/open-ecosystem.json') -Encoding utf8NoBOM
    }
    return $evidencePath
}

$suitePath = Join-Path $repoRoot 'benchmark/suite-v0.1.json'
Assert-True (Test-Path -LiteralPath $suitePath -PathType Leaf) 'The suite manifest exists'
$suite = Get-Content -Raw -LiteralPath $suitePath | ConvertFrom-Json
Assert-Equal @($suite.tasks).Count 3 'The suite freezes three tasks'
Assert-Equal @($suite.configurations).Count 2 'The suite freezes two system configurations'
Assert-Equal (($suite.tasks.id | Sort-Object) -join ',') 'arena-bot-v0.1,coastal-village-explorer-v0.1,dungeon-escape-v0.1' 'Task IDs are frozen'
Assert-Equal (($suite.configurations.id | Sort-Object) -join ',') 'epic-open-ecosystem,seele-agent-system' 'Configuration IDs are frozen'

$ecosystemLockPath = Join-Path $repoRoot 'benchmark/configurations/epic-open-ecosystem-v0.1.json'
Assert-True (Test-Path -LiteralPath $ecosystemLockPath -PathType Leaf) 'The accepted open-ecosystem lock exists'
$ecosystemLock = Get-Content -Raw -LiteralPath $ecosystemLockPath | ConvertFrom-Json
Assert-Equal $ecosystemLock.canary_acceptance.result 'pass' 'The frozen ecosystem passed Canary acceptance'
Assert-Equal ((@($ecosystemLock.components.id) | Sort-Object) -join ',') 'db-lyon-ue-mcp,epic-native-mcp,soft-ue-cli,unreal-api-mcp,unreal-motion-graphics-mcp,vibeue' 'Only accepted public components are admitted'
Assert-Equal ((@($ecosystemLock.excluded_components.id) | Sort-Object) -join ',') 'monolith,unreal-agent-player' 'Failed or unsafe Canary components remain excluded'
Assert-Equal $ecosystemLock.canary_acceptance.gates.pie_start_input_stop 'pass' 'PIE and input coexistence passed'
Assert-Equal $ecosystemLock.canary_acceptance.gates.save_close_reopen 'pass' 'Save and reopen coexistence passed'

$runInstructionsPath = Join-Path $repoRoot 'benchmark/run-instructions.md'
Assert-True (Test-Path -LiteralPath $runInstructionsPath -PathType Leaf) 'Shared run instructions exist'
$runInstructions = Get-Content -Raw -LiteralPath $runInstructionsPath
foreach ($requiredInstruction in @('current project', 'manual', 'time or cost limit', 'save/reopen', 'Win64', 'failed')) {
    Assert-True $runInstructions.Contains($requiredInstruction, [System.StringComparison]::OrdinalIgnoreCase) "Shared run instructions cover $requiredInstruction"
}

foreach ($taskId in @('coastal-village-explorer-v0.1', 'dungeon-escape-v0.1', 'arena-bot-v0.1')) {
    $taskPath = Join-Path $repoRoot "benchmark/$taskId/task.md"
    $rubricPath = Join-Path $repoRoot "benchmark/$taskId/rubric.json"
    $rubric = Get-Content -Raw -LiteralPath $rubricPath | ConvertFrom-Json
    foreach ($dimension in @($rubric.dimensions)) {
        Assert-True (@($dimension.criteria).Count -gt 0) "$taskId/$($dimension.id) has observable criteria"
        Assert-True (@($dimension.criteria | Where-Object { $_.id -and $_.evidence -and [double]$_.points -gt 0 }).Count -eq @($dimension.criteria).Count) "$taskId/$($dimension.id) criteria freeze IDs, points, and evidence"
        Assert-Equal (($dimension.criteria | Measure-Object -Property points -Sum).Sum) $dimension.points "$taskId/$($dimension.id) criterion points total the dimension"
    }
    Assert-True ($null -ne $rubric.score_caps.core_loop_not_proven) "$taskId freezes a core-loop evidence cap"
}

$arenaTask = Get-Content -Raw -LiteralPath (Join-Path $repoRoot 'benchmark/arena-bot-v0.1/task.md')
Assert-True (-not $arenaTask.Contains('selected public toolchain', [System.StringComparison]::OrdinalIgnoreCase)) 'Arena task does not privilege the public configuration in its wording'
Assert-True $arenaTask.Contains('selected configuration', [System.StringComparison]::OrdinalIgnoreCase) 'Arena task uses configuration-neutral capability wording'

$epicSkillRoot = Join-Path $repoRoot 'skills/epic-unreal-mcp'
$epicUpstreamPath = Join-Path $epicSkillRoot 'upstream.json'
Assert-True (Test-Path -LiteralPath $epicUpstreamPath -PathType Leaf) 'Epic public Skill provenance exists'
$epicUpstream = Get-Content -Raw -LiteralPath $epicUpstreamPath | ConvertFrom-Json
Assert-Equal $epicUpstream.repository 'EpicGames/unreal-engine-skills-for-claude-code-plugin' 'Epic Skill repository is pinned'
Assert-Equal $epicUpstream.commit '766fb42370d9e251f7524fffb12cfdbc5b11a426' 'Epic Skill commit is pinned'
Assert-Equal $epicUpstream.source_path 'skills/unreal-mcp' 'Epic Skill source path is pinned'
Assert-Equal $epicUpstream.license 'MIT' 'Epic Skill license is recorded'
Assert-True (@($epicUpstream.files).Count -eq 4) 'Epic provenance hashes every vendored file'
Assert-True (@($epicUpstream.files | Where-Object { $_.sha256 -notmatch '^[a-f0-9]{64}$' }).Count -eq 0) 'Every vendored file has a SHA-256 hash'

$publicSuitePath = Join-Path $repoRoot 'skills/public-suite.json'
Assert-True (Test-Path -LiteralPath $publicSuitePath -PathType Leaf) 'Public Skill suite manifest exists'
$publicSuite = Get-Content -Raw -LiteralPath $publicSuitePath | ConvertFrom-Json
$expectedRuntimeSkills = @(
    'epic-unreal-mcp',
    'unreal-game-builder',
    'unreal-project-context',
    'unreal-asset-management',
    'unreal-blueprint-cpp-authoring',
    'unreal-gameplay-framework',
    'unreal-player-controls',
    'unreal-objectives-interactions',
    'unreal-level-design',
    'unreal-terrain-pcg',
    'unreal-world-composition',
    'unreal-ai-navigation',
    'unreal-combat-systems',
    'unreal-ui-umg',
    'unreal-animation',
    'unreal-materials-lighting',
    'unreal-vfx-audio',
    'unreal-performance-profiling',
    'unreal-playtest-delivery'
)
Assert-Equal ((@($publicSuite.runtime_skills.name) | Sort-Object) -join ',') (($expectedRuntimeSkills | Sort-Object) -join ',') 'Public suite freezes the exact nineteen runtime Skills'
Assert-Equal @($publicSuite.sources).Count 5 'Public suite records the five audited design sources'
Assert-True (Test-Path -LiteralPath (Join-Path $repoRoot 'THIRD_PARTY_NOTICES.md') -PathType Leaf) 'Public-source attribution exists'
Assert-True (-not (Test-Path -LiteralPath (Join-Path $repoRoot 'skills/epic-ue58-game-builder/SKILL.md') -PathType Leaf)) 'Obsolete game-builder entry is removed'
Assert-True (-not (Test-Path -LiteralPath (Join-Path $repoRoot 'skills/unreal-gameplay-architecture/SKILL.md') -PathType Leaf)) 'Interim gameplay architecture entry is removed'
Assert-True (-not (Test-Path -LiteralPath (Join-Path $repoRoot 'skills/unreal-level-production/SKILL.md') -PathType Leaf)) 'Interim level production entry is removed'
foreach ($skillName in $expectedRuntimeSkills) {
    Assert-True (Test-Path -LiteralPath (Join-Path $repoRoot "skills/$skillName/SKILL.md") -PathType Leaf) "Runtime Skill exists: $skillName"
}
$authoringPlaybooks = [ordered]@{
    'unreal-player-controls' = 'snippets/physical-input-smoke.md'
    'unreal-objectives-interactions' = 'snippets/objective-runtime-probe.md'
    'unreal-level-design' = 'snippets/critical-path-probe.md'
    'unreal-gameplay-framework' = 'snippets/framework-owner-probe.md'
    'unreal-terrain-pcg' = 'snippets/terrain-readback-probe.md'
    'unreal-world-composition' = 'snippets/world-pass-probe.md'
}
foreach ($authoringSkill in $authoringPlaybooks.Keys) {
    $skillRoot = Join-Path $repoRoot "skills/$authoringSkill"
    $skillEntry = Get-Content -Raw -LiteralPath (Join-Path $skillRoot 'SKILL.md')
    $playbookPath = Join-Path $skillRoot 'references/public-mcp-playbook.md'
    $snippetRelativePath = $authoringPlaybooks[$authoringSkill]
    $snippetPath = Join-Path $skillRoot $snippetRelativePath

    Assert-True (Test-Path -LiteralPath $playbookPath -PathType Leaf) "$authoringSkill ships a public MCP authoring playbook"
    Assert-True (Test-Path -LiteralPath $snippetPath -PathType Leaf) "$authoringSkill ships its reusable runtime/readback probe"
    Assert-True $skillEntry.Contains('references/public-mcp-playbook.md', [System.StringComparison]::Ordinal) "$authoringSkill routes authoring work to the public MCP playbook"
    Assert-True $skillEntry.Contains($snippetRelativePath, [System.StringComparison]::Ordinal) "$authoringSkill routes verification to its reusable probe"

    if (Test-Path -LiteralPath $playbookPath -PathType Leaf) {
        $playbook = Get-Content -Raw -LiteralPath $playbookPath
        foreach ($requiredPlaybookToken in @(
            'Toolset search terms',
            'Applicable public MCPs',
            'Mutation sequence',
            'Readback',
            'C++ fallback',
            'Blueprint fallback',
            'Audited Python fallback',
            'list_toolsets',
            'describe_toolset',
            'call_tool',
            $snippetRelativePath
        )) {
            Assert-True $playbook.Contains($requiredPlaybookToken, [System.StringComparison]::OrdinalIgnoreCase) "$authoringSkill playbook covers $requiredPlaybookToken"
        }
    }
}
$builderText = Get-Content -Raw -LiteralPath (Join-Path $repoRoot 'skills/unreal-game-builder/SKILL.md')
foreach ($companionSkill in @($expectedRuntimeSkills | Where-Object { $_ -notin @('epic-unreal-mcp', 'unreal-game-builder') })) {
    Assert-True $builderText.Contains($companionSkill, [System.StringComparison]::Ordinal) "Game builder routes to $companionSkill"
}
foreach ($skill in @($publicSuite.runtime_skills | Where-Object name -ne 'epic-unreal-mcp')) {
    Assert-True (@($skill.files | Where-Object path -ne 'SKILL.md').Count -gt 0) "$($skill.name) declares at least one non-entry resource"
}

$skillFixtureRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("unreal-public-skill-fixture-" + [guid]::NewGuid().ToString('N'))
try {
    New-Item -ItemType Directory -Path $skillFixtureRoot -Force | Out-Null

    $planScript = Join-Path $repoRoot 'skills/unreal-game-builder/scripts/New-UnrealGamePlan.ps1'
    $planOutput = Join-Path $skillFixtureRoot 'plan'
    $planResult = (& $planScript -Title 'Fixture Game' -OutputDirectory $planOutput -Json) | ConvertFrom-Json
    Assert-True $planResult.created 'Game plan generator reports creation'
    Assert-True (Test-Path -LiteralPath (Join-Path $planOutput 'game-brief.md') -PathType Leaf) 'Game plan generator creates the game brief'
    Assert-True (Test-Path -LiteralPath (Join-Path $planOutput 'build-ledger.md') -PathType Leaf) 'Game plan generator creates the build ledger'
    Assert-Throws { & $planScript -Title 'Fixture Game' -OutputDirectory $planOutput -Json } 'Game plan generator refuses to overwrite its destination'

    $fixtureProjectRoot = Join-Path $skillFixtureRoot 'FixtureProject'
    New-Item -ItemType Directory -Path (Join-Path $fixtureProjectRoot 'Config'), (Join-Path $fixtureProjectRoot 'Source/FixtureGame'), (Join-Path $fixtureProjectRoot 'Content/Maps') -Force | Out-Null
    [ordered]@{
        FileVersion = 3
        EngineAssociation = '5.8'
        Modules = @([ordered]@{ Name = 'FixtureGame'; Type = 'Runtime' })
        Plugins = @([ordered]@{ Name = 'EnhancedInput'; Enabled = $true })
    } | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $fixtureProjectRoot 'FixtureGame.uproject') -Encoding utf8NoBOM
    '[/Script/EngineSettings.GameMapsSettings]' | Set-Content -LiteralPath (Join-Path $fixtureProjectRoot 'Config/DefaultEngine.ini') -Encoding utf8NoBOM
    'using UnrealBuildTool;' | Set-Content -LiteralPath (Join-Path $fixtureProjectRoot 'Source/FixtureGame/FixtureGame.Build.cs') -Encoding utf8NoBOM
    New-Item -ItemType File -Path (Join-Path $fixtureProjectRoot 'Content/Maps/FixtureMap.umap') | Out-Null
    $scanScript = Join-Path $repoRoot 'skills/unreal-project-context/scripts/Scan-UnrealProject.ps1'
    $scan = (& $scanScript -Project (Join-Path $fixtureProjectRoot 'FixtureGame.uproject') -Json) | ConvertFrom-Json
    Assert-Equal $scan.engine_association '5.8' 'Project scanner reports the engine association'
    Assert-Equal @($scan.modules).Count 1 'Project scanner reports descriptor modules'
    Assert-Equal @($scan.plugins).Count 1 'Project scanner reports descriptor plugins'
    Assert-Equal @($scan.config_files).Count 1 'Project scanner reports Config files'
    Assert-Equal @($scan.map_files).Count 1 'Project scanner reports map filenames'
    Assert-True (@($scan.live_editor_unknowns).Count -gt 0) 'Project scanner keeps live editor state explicit and unknown'

    $deliveryScript = Join-Path $repoRoot 'skills/unreal-playtest-delivery/scripts/Test-DeliveryEvidence.ps1'
    $deliveryPath = Join-Path $skillFixtureRoot 'delivery-evidence.json'
    [ordered]@{
        schema_version = 1
        completion_claimed = $true
        gates = [ordered]@{
            compile = 'PASS'
            pie_player_path = 'PASS'
            save_reopen = 'PASS'
            package = 'PASS'
            launch = 'PASS'
            packaged_smoke = 'PASS'
        }
        evidence = @([ordered]@{ gate = 'pie_player_path'; path = 'evidence/pie.txt' })
    } | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $deliveryPath -Encoding utf8NoBOM
    $delivery = (& $deliveryScript -Path $deliveryPath -Json) | ConvertFrom-Json
    Assert-True $delivery.passed 'Delivery evidence validator accepts a truthful complete fixture'

    $invalidDeliveryPath = Join-Path $skillFixtureRoot 'invalid-delivery-evidence.json'
    $invalidDelivery = Get-Content -Raw -LiteralPath $deliveryPath | ConvertFrom-Json -AsHashtable
    $invalidDelivery.gates.package = 'UNVERIFIED'
    $invalidDelivery | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $invalidDeliveryPath -Encoding utf8NoBOM
    $null = & pwsh -NoProfile -File $deliveryScript -Path $invalidDeliveryPath -Json 2>&1
    Assert-True ($LASTEXITCODE -ne 0) 'Delivery evidence validator rejects a false complete claim'
}
finally {
    if (Test-Path -LiteralPath $skillFixtureRoot) {
        Remove-Item -LiteralPath $skillFixtureRoot -Recurse -Force
    }
}

Assert-True (Test-Path -LiteralPath (Join-Path $repoRoot 'schemas/run-result.schema.json') -PathType Leaf) 'Run result schema exists'
Assert-True (Test-Path -LiteralPath (Join-Path $repoRoot 'scripts/Test-RunResult.ps1') -PathType Leaf) 'Run result validator exists'

$pluginReferences = @(Get-BenchmarkPluginReferences)
Assert-Equal $pluginReferences.Count 2 'The public baseline freezes MCP plus AllToolsets'
Assert-True ($pluginReferences.Name -contains 'ModelContextProtocol') 'MCP is enabled'
Assert-True ($pluginReferences.Name -contains 'AllToolsets') 'Epic AllToolsets is enabled'
Assert-Equal @($pluginReferences | Where-Object Name -eq 'ModelContextProtocol')[0].TargetAllowList[0] 'Editor' 'MCP is restricted to Editor targets'
Assert-Equal @($pluginReferences | Where-Object Name -eq 'AllToolsets')[0].TargetAllowList[0] 'Editor' 'AllToolsets is restricted to Editor targets'
$ecosystemPluginReferences = @(Get-EpicOpenEcosystemPluginReferences)
Assert-Equal $ecosystemPluginReferences.Count 6 'The accepted public ecosystem freezes six project plugin references'
Assert-Equal (($ecosystemPluginReferences.Name | Sort-Object) -join ',') 'ChaosClothAsset,GameplayInsights,SoftUEBridge,UE_MCP_Bridge,UmgMcp,VibeUE' 'Only Canary-accepted project plugins are enabled'

$descriptor = New-BenchmarkProjectDescriptor -BaseDescriptor ([pscustomobject]@{
    FileVersion = 3
    EngineAssociation = ''
    Category = ''
    Description = ''
    Plugins = @([pscustomobject]@{ Name = 'ModelingToolsEditorMode'; Enabled = $true })
})
Assert-Equal $descriptor.EngineAssociation '5.8' 'The descriptor targets UE 5.8'
Assert-True ($descriptor.Plugins.Name -contains 'ModelingToolsEditorMode') 'Template plugins are preserved'
Assert-True ($descriptor.Plugins.Name -contains 'ModelContextProtocol') 'MCP is enabled'
Assert-Equal (@($descriptor.Plugins | Where-Object Name -eq 'ModelContextProtocol')).Count 1 'Plugins are de-duplicated'

$fakeRepoRoot = Join-Path ([System.IO.Path]::GetTempPath()) 'unreal-agent-benchmark-tests'
$safePath = Join-Path $fakeRepoRoot '.local/baseline/UnrealAgentBench58'
Assert-True (Test-BenchmarkLocalPath -RepositoryRoot $fakeRepoRoot -Path $safePath) 'A child of .local is safe'
Assert-Throws { Assert-BenchmarkLocalPath -RepositoryRoot $fakeRepoRoot -Path (Join-Path $fakeRepoRoot 'outside') } 'A path outside .local is rejected'
Assert-Throws { Assert-BenchmarkLocalPath -RepositoryRoot $fakeRepoRoot -Path $fakeRepoRoot } 'The repository root is rejected'

$executableFixture = Join-Path ([System.IO.Path]::GetTempPath()) ("benchmark-executable-" + [guid]::NewGuid().ToString('N'))
try {
    $nestedExecutableRoot = Join-Path $executableFixture 'package/tools/bin'
    New-Item -ItemType Directory -Path $nestedExecutableRoot -Force | Out-Null
    $expectedExecutable = Join-Path $nestedExecutableRoot 'sample-tool.exe'
    New-Item -ItemType File -Path $expectedExecutable | Out-Null
    $foundExecutable = Find-ExecutableFile -Roots @($executableFixture) -Names @('sample-tool.exe')
    Assert-Equal $foundExecutable ([System.IO.Path]::GetFullPath($expectedExecutable)) 'Executable discovery searches controlled fallback roots'
    Assert-Equal (Find-ExecutableFile -Roots @($executableFixture) -Names @('missing.exe')) $null 'Missing fallback executables return null'
}
finally {
    if (Test-Path -LiteralPath $executableFixture) {
        Remove-Item -LiteralPath $executableFixture -Recurse -Force
    }
}

$manifest = New-BenchmarkRunManifest `
    -BenchmarkId 'arena-bot-v0.1' `
    -RunId 'epic-open-ecosystem-gpt-test-r01' `
    -ConfigurationId 'epic-open-ecosystem' `
    -AgentHarness 'opencode' `
    -Model 'test/model' `
    -Reasoning 'high' `
    -PromptSha256 ('a' * 64) `
    -RepositoryCommit ('b' * 40) `
    -WallClockMinutes 120 `
    -MaxApiCostUsd 30 `
    -SkillCommit ('c' * 40)
Assert-Equal $manifest.benchmark_id 'arena-bot-v0.1' 'The run manifest freezes the benchmark ID'
Assert-Equal $manifest.reasoning 'high' 'The run manifest freezes the reasoning mode'
Assert-Equal $manifest.manual_project_edits 0 'Manual edits start at zero'
Assert-Equal $manifest.infrastructure_interventions 0 'Infrastructure interventions start at zero'
Assert-Throws {
    New-BenchmarkRunManifest -BenchmarkId 'arena-bot-v0.1' -RunId 'bad id' -ConfigurationId 'epic-open-ecosystem' -AgentHarness 'x' -Model 'y' -Reasoning 'high' -PromptSha256 ('a' * 64) -RepositoryCommit ('b' * 40) -WallClockMinutes 120 -MaxApiCostUsd 30 -SkillCommit ('c' * 40)
} 'Run IDs with spaces are rejected'
$privateManifestFixture = New-BenchmarkRunManifest -BenchmarkId 'arena-bot-v0.1' -RunId 'private-test-r01' -ConfigurationId 'seele-agent-system' -AgentHarness 'seele-agent' -Model 'test/model' -Reasoning 'high' -PromptSha256 ('a' * 64) -RepositoryCommit ('b' * 40) -WallClockMinutes 120 -MaxApiCostUsd 30
Assert-Equal $privateManifestFixture.evidence_policy 'sanitised-private-system' 'Private-system manifests use sanitised publication evidence'

$sse = "event: message`ndata: {`"jsonrpc`":`"2.0`",`"id`":1,`"result`":{`"tools`":[]}}`n`n"
$parsed = ConvertFrom-McpResponseBody -Body $sse
Assert-Equal $parsed.jsonrpc '2.0' 'SSE MCP responses are parsed'
Assert-Equal @($parsed.result.tools).Count 0 'Empty tool lists remain valid'
$toolsetResult = [pscustomobject]@{
    result = [pscustomobject]@{
        isError = $false
        content = @([pscustomobject]@{ type = 'text'; text = "- Example.BetaToolset: second`n- Data access for reading and writing properties`n- FindNiagaraScripts: description bullet`n- Example.AlphaToolset: first`n" })
    }
}
$toolsetNames = @(Get-McpToolsetNames -ToolCallResult $toolsetResult)
Assert-Equal ($toolsetNames -join ',') 'Example.AlphaToolset,Example.BetaToolset' 'Toolset catalog names are parsed and sorted'
Assert-Throws {
    Get-McpToolsetNames -ToolCallResult ([pscustomobject]@{ result = [pscustomobject]@{ isError = $true; content = @([pscustomobject]@{ type = 'text'; text = 'failed' }) } })
} 'MCP tool errors are rejected' '*failed*'
Assert-Throws {
    Get-McpToolsetNames -ToolCallResult ([pscustomobject]@{ result = [pscustomobject]@{ isError = $false; content = @() } })
} 'Malformed empty toolset catalogs are rejected' '*catalog*'
$mcpProbeScript = Join-Path $repoRoot 'scripts/Test-UnrealMcp.ps1'
Assert-Throws {
    & $mcpProbeScript -Url 'http://127.0.0.1:1/mcp' -EvidencePath (Join-Path $repoRoot 'unsafe-mcp-evidence.json') -Json
} 'MCP evidence outside .local is rejected before any request' '*.local*'

$fixtureRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("ue58-benchmark-fixture-" + [guid]::NewGuid().ToString('N'))
try {
    $requiredDirectories = @(
        'Engine/Binaries/Win64',
        'Engine/Build',
        'Templates/TP_ThirdPersonBP',
        'Templates/TP_ThirdPersonBP/Config',
        'Templates/TP_ThirdPersonBP/Content',
        'Templates/TemplateResources/High/LevelPrototyping/Content',
        'Templates/TemplateResources/High/Characters/Content',
        'Templates/TemplateResources/High/Input/Content',
        'Engine/Plugins/Experimental/ModelContextProtocol',
        'Engine/Plugins/Experimental/Toolsets/EditorToolset',
        'Engine/Plugins/Experimental/Toolsets/AIModuleToolset',
        'Engine/Plugins/Experimental/Toolsets/AutomationTestToolset',
        'Engine/Plugins/Experimental/Toolsets/LiveCodingToolset',
        'Engine/Plugins/Experimental/Toolsets/UMGToolSet',
        'Engine/Plugins/Experimental/Toolsets/AllToolsets'
    )
    foreach ($relativeDirectory in $requiredDirectories) {
        New-Item -ItemType Directory -Path (Join-Path $fixtureRoot $relativeDirectory) -Force | Out-Null
    }
    New-Item -ItemType File -Path (Join-Path $fixtureRoot 'Engine/Binaries/Win64/UnrealEditor.exe') | Out-Null
    @{
        MajorVersion = 5
        MinorVersion = 8
        PatchVersion = 0
        Changelist = 55116800
    } | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $fixtureRoot 'Engine/Build/Build.version') -Encoding utf8
    @{
        FileVersion = 3
        EngineAssociation = ''
        Category = ''
        Description = ''
        Plugins = @(@{ Name = 'ModelingToolsEditorMode'; Enabled = $true })
    } | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $fixtureRoot 'Templates/TP_ThirdPersonBP/TP_ThirdPersonBP.uproject') -Encoding utf8
    "[URL]`nGameName=TP_ThirdPersonBP`n" | Set-Content -LiteralPath (Join-Path $fixtureRoot 'Templates/TP_ThirdPersonBP/Config/DefaultEngine.ini') -Encoding utf8
    "[/Script/EngineSettings.GeneralProjectSettings]`nProjectID=(A=1,B=2,C=3,D=4)`nProjectName=Third Person BP Game Template`n" | Set-Content -LiteralPath (Join-Path $fixtureRoot 'Templates/TP_ThirdPersonBP/Config/DefaultGame.ini') -Encoding utf8
    "[/Script/UnrealEd.EditorPerProjectUserSettings]`nbDisplayUIExtensionPoints=False`n" | Set-Content -LiteralPath (Join-Path $fixtureRoot 'Templates/TP_ThirdPersonBP/Config/DefaultEditorPerProjectUserSettings.ini') -Encoding utf8
    'fixture content' | Set-Content -LiteralPath (Join-Path $fixtureRoot 'Templates/TP_ThirdPersonBP/Content/Fixture.txt') -Encoding utf8
    'level content' | Set-Content -LiteralPath (Join-Path $fixtureRoot 'Templates/TemplateResources/High/LevelPrototyping/Content/FixtureLevel.txt') -Encoding utf8
    'character content' | Set-Content -LiteralPath (Join-Path $fixtureRoot 'Templates/TemplateResources/High/Characters/Content/FixtureCharacter.txt') -Encoding utf8
    'input content' | Set-Content -LiteralPath (Join-Path $fixtureRoot 'Templates/TemplateResources/High/Input/Content/FixtureInput.txt') -Encoding utf8
    foreach ($pluginName in @('ModelContextProtocol', 'EditorToolset', 'AIModuleToolset', 'AutomationTestToolset', 'LiveCodingToolset', 'UMGToolSet', 'AllToolsets')) {
        $pluginRoot = if ($pluginName -eq 'ModelContextProtocol') {
            Join-Path $fixtureRoot 'Engine/Plugins/Experimental/ModelContextProtocol'
        }
        else {
            Join-Path $fixtureRoot "Engine/Plugins/Experimental/Toolsets/$pluginName"
        }
        @{ FileVersion = 3; FriendlyName = $pluginName } | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $pluginRoot "$pluginName.uplugin") -Encoding utf8
    }

    $environmentScript = Join-Path $repoRoot 'scripts/Test-BenchmarkEnvironment.ps1'
    $environmentJson = & $environmentScript -EngineRoot $fixtureRoot -Json
    $environment = $environmentJson | ConvertFrom-Json
    Assert-True $environment.required_checks_pass 'The fixture satisfies all required environment checks'
    Assert-Equal $environment.engine.version '5.8.0' 'Environment output reports UE 5.8.0'
    Assert-Equal $environment.engine.changelist 55116800 'Environment output reports the frozen changelist'
    Assert-Equal @($environment.required_plugins | Where-Object present -eq $false).Count 0 'All frozen plugins are detected'
    Assert-True ($null -ne $environment.optional_tools.git) 'Optional tool output includes Git'
    Assert-True ($null -ne $environment.agents.opencode) 'Agent output includes OpenCode discovery'
    Assert-True ($null -ne $environment.agents.kimi) 'Agent output includes Kimi discovery'

    $bootstrapDestination = Join-Path $repoRoot ('.local/tests/' + [guid]::NewGuid().ToString('N') + '/UnrealAgentBench58')
    try {
        $bootstrapScript = Join-Path $repoRoot 'scripts/New-BenchmarkProject.ps1'
        $bootstrapJson = & $bootstrapScript -EngineRoot $fixtureRoot -Destination $bootstrapDestination -Json
        $bootstrap = $bootstrapJson | ConvertFrom-Json
        Assert-True $bootstrap.created 'Bootstrap reports a created project'
        Assert-True (Test-Path -LiteralPath (Join-Path $bootstrapDestination 'UnrealAgentBench58.uproject') -PathType Leaf) 'Bootstrap renames the project descriptor'
        Assert-True (Test-Path -LiteralPath (Join-Path $bootstrapDestination 'Content/Fixture.txt') -PathType Leaf) 'Bootstrap copies template content'
        Assert-True (Test-Path -LiteralPath (Join-Path $bootstrapDestination 'Content/LevelPrototyping/FixtureLevel.txt') -PathType Leaf) 'Bootstrap mounts LevelPrototyping shared content'
        Assert-True (Test-Path -LiteralPath (Join-Path $bootstrapDestination 'Content/Characters/FixtureCharacter.txt') -PathType Leaf) 'Bootstrap mounts Characters shared content'
        Assert-True (Test-Path -LiteralPath (Join-Path $bootstrapDestination 'Content/Input/FixtureInput.txt') -PathType Leaf) 'Bootstrap mounts Input shared content'
        $bootstrappedDescriptor = Get-Content -Raw -LiteralPath (Join-Path $bootstrapDestination 'UnrealAgentBench58.uproject') | ConvertFrom-Json
        Assert-Equal $bootstrappedDescriptor.EngineAssociation '5.8' 'Bootstrapped descriptor targets UE 5.8'
        Assert-Equal @($bootstrappedDescriptor.Plugins | Where-Object Name -eq 'ModelContextProtocol').Count 1 'Bootstrapped descriptor enables MCP once'
        Assert-Equal @($bootstrappedDescriptor.Plugins | Where-Object Name -eq 'AllToolsets').Count 1 'Bootstrap enables AllToolsets once'
        $mcpSettings = Get-Content -Raw -LiteralPath (Join-Path $bootstrapDestination 'Config/DefaultEditorPerProjectUserSettings.ini')
        Assert-True $mcpSettings.Contains('ServerUrlPath=/mcp') 'Bootstrap freezes the MCP URL path'
        Assert-True $mcpSettings.Contains('ServerPortNumber=8000') 'Bootstrap freezes the MCP port'
        Assert-True $mcpSettings.Contains('bEnableToolSearch=True') 'Bootstrap enables MCP tool search'
        $bootstrappedGameConfig = Get-Content -Raw -LiteralPath (Join-Path $bootstrapDestination 'Config/DefaultGame.ini')
        Assert-True $bootstrappedGameConfig.Contains('PrimaryAssetType="GameFeatureData"') 'Bootstrap configures the GameFeatureData asset type required by AllToolsets'
        Assert-True $bootstrappedGameConfig.Contains('CookRule=AlwaysCook') "GameFeatureData uses Epic's required AlwaysCook rule"
        Assert-True (Test-Path -LiteralPath $bootstrap.manifest -PathType Leaf) 'Bootstrap writes a baseline manifest'
        Assert-Equal (Split-Path -Parent $bootstrap.manifest) $bootstrapDestination 'Each baseline keeps its own manifest'
        $baselineManifest = Get-Content -Raw -LiteralPath $bootstrap.manifest | ConvertFrom-Json
        Assert-Equal @($baselineManifest.shared_content_packs).Count 3 'Baseline manifest freezes three shared content packs'
        Assert-Equal @($baselineManifest.shared_content_packs | Where-Object { $_.aggregate_sha256 -match '^[a-f0-9]{64}$' }).Count 3 'Shared content pack hashes are recorded'
        Assert-Throws { & $bootstrapScript -EngineRoot $fixtureRoot -Destination $bootstrapDestination -Json } 'Bootstrap refuses to overwrite an existing destination'

        $runId = 'epic-open-ecosystem-test-r01'
        $runRoot = Join-Path (Split-Path -Parent $bootstrapDestination) "runs/$runId"
        $newRunScript = Join-Path $repoRoot 'scripts/New-BenchmarkRun.ps1'
        $runJson = & $newRunScript `
            -BenchmarkId 'arena-bot-v0.1' `
            -RunId $runId `
            -ConfigurationId 'epic-open-ecosystem' `
            -AgentHarness 'codex' `
            -Model 'test/model' `
            -Reasoning 'high' `
            -SkillCommit ('c' * 40) `
            -BaselineProject $bootstrapDestination `
            -Destination $runRoot `
            -Json
        $run = $runJson | ConvertFrom-Json
        Assert-True $run.created 'Run creation reports success'
        Assert-True (Test-Path -LiteralPath $run.project -PathType Leaf) 'Run creation copies the project descriptor'
        Assert-True (Test-Path -LiteralPath $run.manifest -PathType Leaf) 'Run creation writes a manifest'
        Assert-True (Test-Path -LiteralPath $run.evidence -PathType Container) 'Run creation prepares an evidence directory'
        $frozenPromptPath = Join-Path $runRoot 'prompt.md'
        Assert-True (Test-Path -LiteralPath $frozenPromptPath -PathType Leaf) 'Run creation writes the exact assembled prompt'
        $frozenPrompt = Get-Content -Raw -LiteralPath $frozenPromptPath
        Assert-True $frozenPrompt.Contains('# Benchmark run instructions', [System.StringComparison]::Ordinal) 'Assembled prompt begins with shared instructions'
        Assert-True $frozenPrompt.Contains('# ArenaBot v0.1 Task Contract', [System.StringComparison]::Ordinal) 'Assembled prompt contains the selected task contract'
        $runManifest = Get-Content -Raw -LiteralPath $run.manifest | ConvertFrom-Json
        Assert-Equal $runManifest.run_id $runId 'Run manifest records the run ID'
        Assert-Equal $runManifest.configuration_id 'epic-open-ecosystem' 'Run manifest records the configuration'
        Assert-Equal $runManifest.wall_clock_minutes 120 'Run manifest uses the frozen wall-clock budget'
        Assert-Equal $runManifest.max_api_cost_usd 30 'Run manifest uses the frozen cost budget'
        Assert-True ($runManifest.prompt_sha256 -match '^[a-f0-9]{64}$') 'Run manifest hashes the canonical task prompt'
        Assert-Equal $runManifest.prompt_sha256 (Get-FileHash -LiteralPath $frozenPromptPath -Algorithm SHA256).Hash.ToLowerInvariant() 'Run manifest hashes the exact assembled prompt artifact'
        Assert-Equal $runManifest.prompt_path 'prompt.md' 'Run manifest records the frozen prompt artifact'
        Assert-Equal $runManifest.benchmark_id 'arena-bot-v0.1' 'Run creation records the selected task'
        $publicManifest = $runManifest
        $publicRunRoot = $runRoot
        $publicOverlayNames = @(Get-ChildItem -LiteralPath (Join-Path $runRoot 'project/.agents/skills') -Directory | Select-Object -ExpandProperty Name | Sort-Object)
        Assert-Equal ($publicOverlayNames -join ',') (($expectedRuntimeSkills | Sort-Object) -join ',') 'Public runs copy exactly the frozen public Skill suite'
        $publicAgentInstructionsPath = Join-Path $runRoot 'project/AGENTS.md'
        Assert-True (Test-Path -LiteralPath $publicAgentInstructionsPath -PathType Leaf) 'Public runs install root AGENTS.md instructions for Skill discovery and routing'
        $publicAgentInstructions = Get-Content -Raw -LiteralPath $publicAgentInstructionsPath
        Assert-True $publicAgentInstructions.Contains('unreal-game-builder', [System.StringComparison]::Ordinal) 'Public Agent instructions require the game-builder entry Skill'
        Assert-True $publicAgentInstructions.Contains('unreal-player-controls', [System.StringComparison]::Ordinal) 'Public Agent instructions route physical input work to player controls'
        Assert-True $publicAgentInstructions.Contains('list_toolsets', [System.StringComparison]::Ordinal) 'Public Agent instructions begin MCP work with live Toolset discovery'
        Assert-True $publicAgentInstructions.Contains('references/public-mcp-playbook.md', [System.StringComparison]::Ordinal) 'Public Agent instructions require executable authoring playbooks before domain mutation'
        Assert-True (@($publicManifest.skill_files).Count -ge 10) 'Public runs record every copied Skill and provenance file hash'
        Assert-Equal $publicManifest.epic_upstream_commit '766fb42370d9e251f7524fffb12cfdbc5b11a426' 'Public runs record the Epic upstream commit'
        Assert-Equal $publicManifest.public_skill_suite 'public-unreal-game-builder-v1' 'Public runs record the frozen public suite ID'
        Assert-Equal $publicManifest.ecosystem_lock.id 'epic-open-ecosystem-v0.1' 'Public runs record the frozen ecosystem lock ID'
        Assert-Equal $publicManifest.ecosystem_lock.sha256 (Get-FileHash -LiteralPath $ecosystemLockPath -Algorithm SHA256).Hash.ToLowerInvariant() 'Public runs record the frozen ecosystem lock hash'
        $publicRunDescriptor = Get-Content -Raw -LiteralPath $run.project | ConvertFrom-Json
        foreach ($requiredPlugin in @($ecosystemLock.project_plugins)) {
            Assert-Equal @($publicRunDescriptor.Plugins | Where-Object { $_.Name -eq $requiredPlugin -and $_.Enabled -eq $true }).Count 1 "Public run enables $requiredPlugin exactly once"
        }
        $canarySource = Join-Path (Split-Path -Parent $bootstrapDestination) 'canary-source'
        New-Item -ItemType Directory -Path $canarySource -Force | Out-Null
        '{}' | Set-Content -LiteralPath (Join-Path $canarySource 'Canary.uproject') -Encoding utf8NoBOM
        $localPluginNames = @(
            $ecosystemLock.components |
                Where-Object { -not [string]::IsNullOrWhiteSpace($_.plugin) } |
                Select-Object -ExpandProperty plugin -Unique
        )
        foreach ($pluginName in $localPluginNames) {
            $pluginRoot = Join-Path $canarySource "Plugins/$pluginName"
            New-Item -ItemType Directory -Path (Join-Path $pluginRoot 'Source') -Force | Out-Null
            '{}' | Set-Content -LiteralPath (Join-Path $pluginRoot "$pluginName.uplugin") -Encoding utf8NoBOM
            'fixture source' | Set-Content -LiteralPath (Join-Path $pluginRoot 'Source/Fixture.txt') -Encoding utf8NoBOM
        }
        $ecosystemInstaller = Join-Path $repoRoot 'scripts/Install-EpicOpenEcosystem.ps1'
        $installReport = (& $ecosystemInstaller -RunRoot $runRoot -SourceProject $canarySource -Json) | ConvertFrom-Json
        Assert-Equal @($installReport.plugins).Count $localPluginNames.Count 'Open ecosystem installer copies every admitted project plugin'
        foreach ($pluginName in $localPluginNames) {
            Assert-True (Test-Path -LiteralPath (Join-Path $runRoot "project/Plugins/$pluginName/$pluginName.uplugin") -PathType Leaf) "Open ecosystem installer copies $pluginName files"
        }
        Assert-True (Test-Path -LiteralPath (Join-Path $runRoot 'evidence/ecosystem-install.json') -PathType Leaf) 'Open ecosystem installer records local installation evidence'
        Assert-Throws {
            & $ecosystemInstaller -RunRoot $runRoot -SourceProject $canarySource -Json
        } 'Open ecosystem installer refuses to overwrite an installed run plugin'

        $privateRunId = 'seele-agent-system-test-r01'
        $privateRunRoot = Join-Path (Split-Path -Parent $bootstrapDestination) "runs/$privateRunId"
        $privateRun = (& $newRunScript `
            -BenchmarkId 'arena-bot-v0.1' `
            -RunId $privateRunId `
            -ConfigurationId 'seele-agent-system' `
            -AgentHarness 'seele-agent' `
            -Model 'test/model' `
            -Reasoning 'high' `
            -BaselineProject $bootstrapDestination `
            -Destination $privateRunRoot `
            -Json) | ConvertFrom-Json
        $privateManifest = Get-Content -Raw -LiteralPath $privateRun.manifest | ConvertFrom-Json
        Assert-Equal $privateManifest.evidence_policy 'sanitised-private-system' 'Private runs freeze the sanitised evidence policy'
        Assert-True (-not (Test-Path -LiteralPath (Join-Path $privateRunRoot 'project/.agents/skills') -PathType Container)) 'Private runs copy no company Skill files'
        Assert-Equal $runManifest.prompt_sha256 $privateManifest.prompt_sha256 'Prompt hash matches between public and private runs'
        $runConfigurationScript = Join-Path $repoRoot 'scripts/Test-AgentRunConfiguration.ps1'
        Assert-True (Test-Path -LiteralPath $runConfigurationScript -PathType Leaf) 'Run configuration validator exists'
        foreach ($fixtureRunRoot in @($runRoot, $privateRunRoot)) {
            Write-FixtureMcpEvidence -RunRoot $fixtureRunRoot | Out-Null
            $configurationReport = (& $runConfigurationScript -RunRoot $fixtureRunRoot -Json) | ConvertFrom-Json
            Assert-True $configurationReport.passed "Run configuration passes for $($configurationReport.configuration_id)"
        }
        $originalPublicAgentInstructions = Get-Content -Raw -LiteralPath $publicAgentInstructionsPath
        "${originalPublicAgentInstructions}`nmutation" | Set-Content -LiteralPath $publicAgentInstructionsPath -Encoding utf8NoBOM
        $mutatedAgentReport = (& $runConfigurationScript -RunRoot $runRoot -Json) | ConvertFrom-Json
        Assert-True (-not $mutatedAgentReport.passed) 'Run configuration rejects mutated public AGENTS.md instructions'
        [System.IO.File]::WriteAllText($publicAgentInstructionsPath, $originalPublicAgentInstructions, [System.Text.UTF8Encoding]::new($false))

        $resultValidator = Join-Path $repoRoot 'scripts/Test-RunResult.ps1'
        $resultFixtureRoot = Join-Path (Split-Path -Parent $bootstrapDestination) 'result-fixtures'
        $publicResultRoot = Join-Path $resultFixtureRoot 'public'
        $privateResultRoot = Join-Path $resultFixtureRoot 'private'
        foreach ($resultRoot in @($publicResultRoot, $privateResultRoot)) {
            New-Item -ItemType Directory -Path (Join-Path $resultRoot 'evidence') -Force | Out-Null
            'sanitised fixture evidence' | Set-Content -LiteralPath (Join-Path $resultRoot 'evidence/summary.txt') -Encoding utf8NoBOM
        }
        $scoreFixture = [ordered]@{
            core_loop = 40
            engineering_validity = 12
            packaging_delivery = 8
            autonomous_verification_recovery = 8
            visual_interaction_quality = 8
            efficiency = 4
            total = 80
        }
        $gateFixture = [ordered]@{
            compile_or_pie_failure = 'pass'
            save_reopen_failure = 'pass'
            package_launch_failure = 'pass'
            unauthorized_assistance = 'pass'
        }
        $metricsFixture = [ordered]@{
            elapsed_seconds = 1200
            api_cost_usd = 2.5
            infrastructure_interventions = 0
            manual_project_edits = 0
            package_result = 'pass'
        }
        $publicResult = [ordered]@{
            schema_version = 1
            suite_id = 'unreal-agent-bench-v0.1'
            benchmark_id = 'arena-bot-v0.1'
            run_id = 'epic-open-ecosystem-test-r01'
            configuration_id = 'epic-open-ecosystem'
            status = 'completed'
            evidence_policy = 'sanitised-shared-private-assets'
            score = $scoreFixture
            hard_gates = $gateFixture
            metrics = $metricsFixture
            provenance = [ordered]@{
                prompt_sha256 = ('a' * 64)
                repository_commit = ('b' * 40)
                model = 'test/model'
                reasoning = 'high'
                skill_commit = ('c' * 40)
                epic_upstream_commit = '766fb42370d9e251f7524fffb12cfdbc5b11a426'
                ecosystem_lock_sha256 = (Get-FileHash -LiteralPath $ecosystemLockPath -Algorithm SHA256).Hash.ToLowerInvariant()
            }
            evidence = @([ordered]@{ type = 'test_report'; path = 'evidence/summary.txt' })
        }
        $publicResultPath = Join-Path $publicResultRoot 'result.json'
        $publicResult | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $publicResultPath -Encoding utf8NoBOM
        $null = & pwsh -NoProfile -File $resultValidator -Path $publicResultPath -Json 2>&1
        Assert-Equal $LASTEXITCODE 0 'Valid public result passes validation'

        $privateResult = ($publicResult | ConvertTo-Json -Depth 10 | ConvertFrom-Json -AsHashtable)
        $privateResult.run_id = 'seele-agent-system-test-r01'
        $privateResult.configuration_id = 'seele-agent-system'
        $privateResult.evidence_policy = 'sanitised-private-system'
        $privateResult.provenance.Remove('skill_commit')
        $privateResult.provenance.Remove('epic_upstream_commit')
        $privateResult.provenance.Remove('ecosystem_lock_sha256')
        $privateResult.evidence[0].type = 'sanitised_log'
        $privateResultPath = Join-Path $privateResultRoot 'result.json'
        $privateResult | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $privateResultPath -Encoding utf8NoBOM
        $null = & pwsh -NoProfile -File $resultValidator -Path $privateResultPath -Json 2>&1
        Assert-Equal $LASTEXITCODE 0 'Valid sanitised private result passes validation'

        $invalidScore = ($publicResult | ConvertTo-Json -Depth 10 | ConvertFrom-Json -AsHashtable)
        $invalidScore.score.total = 79
        $invalidScorePath = Join-Path $publicResultRoot 'invalid-score.json'
        $invalidScore | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $invalidScorePath -Encoding utf8NoBOM
        $null = & pwsh -NoProfile -File $resultValidator -Path $invalidScorePath -Json 2>&1
        Assert-True ($LASTEXITCODE -ne 0) 'A mismatched score total is rejected'

        $leakedPath = ($publicResult | ConvertTo-Json -Depth 10 | ConvertFrom-Json -AsHashtable)
        $leakedPath.evidence[0].path = [char]67 + [char]58 + [char]92 + 'private' + [char]92 + 'raw.log'
        $leakedPathPath = Join-Path $publicResultRoot 'leaked-path.json'
        $leakedPath | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $leakedPathPath -Encoding utf8NoBOM
        $null = & pwsh -NoProfile -File $resultValidator -Path $leakedPathPath -Json 2>&1
        Assert-True ($LASTEXITCODE -ne 0) 'An absolute private evidence path is rejected'

        $rawTrace = ($publicResult | ConvertTo-Json -Depth 10 | ConvertFrom-Json -AsHashtable)
        $rawTrace.evidence[0].type = 'trace'
        $rawTracePath = Join-Path $publicResultRoot 'raw-trace.json'
        $rawTrace | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $rawTracePath -Encoding utf8NoBOM
        $null = & pwsh -NoProfile -File $resultValidator -Path $rawTracePath -Json 2>&1
        Assert-True ($LASTEXITCODE -ne 0) 'Raw Agent trace evidence is rejected for every configuration'

        $privateEvidenceLeak = 'internal source path ' + [char]67 + [char]58 + [char]92 + 'private-company' + [char]92 + 'plugin-source'
        $privateEvidenceLeak | Set-Content -LiteralPath (Join-Path $publicResultRoot 'evidence/summary.txt') -Encoding utf8NoBOM
        $null = & pwsh -NoProfile -File $resultValidator -Path $publicResultPath -Json 2>&1
        Assert-True ($LASTEXITCODE -ne 0) 'Private implementation terms inside referenced evidence are rejected'
        'sanitised fixture evidence' | Set-Content -LiteralPath (Join-Path $publicResultRoot 'evidence/summary.txt') -Encoding utf8NoBOM

        Assert-Throws {
            & $newRunScript -BenchmarkId 'arena-bot-v0.1' -RunId $runId -ConfigurationId 'epic-open-ecosystem' -AgentHarness 'codex' -Model 'test/model' -Reasoning 'high' -SkillCommit ('c' * 40) -BaselineProject $bootstrapDestination -Destination $runRoot -Json
        } 'Run creation refuses to overwrite an existing run'
    }
    finally {
        $bootstrapTestRoot = Split-Path -Parent $bootstrapDestination
        if (Test-Path -LiteralPath $bootstrapTestRoot) {
            Remove-Item -LiteralPath $bootstrapTestRoot -Recurse -Force
        }
    }
}
finally {
    if (Test-Path -LiteralPath $fixtureRoot) {
        Remove-Item -LiteralPath $fixtureRoot -Recurse -Force
    }
}

Write-Output "Benchmark script tests passed: $script:assertionCount assertions."
