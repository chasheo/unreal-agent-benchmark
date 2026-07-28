[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateSet('coastal-village-explorer-v0.1', 'dungeon-escape-v0.1', 'arena-bot-v0.1')][string]$BenchmarkId,
    [Parameter(Mandatory)][string]$RunId,
    [Parameter(Mandatory)][ValidateSet('epic-open-ecosystem', 'seele-agent-system')][string]$ConfigurationId,
    [Parameter(Mandatory)][string]$AgentHarness,
    [Parameter(Mandatory)][string]$Model,
    [Parameter(Mandatory)][string]$Reasoning,
    [string]$SkillCommit,
    [string]$BaselineProject,
    [string]$Destination,
    [switch]$Json
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
Import-Module (Join-Path $repoRoot 'scripts/Benchmark.Common.psm1') -Force

$suitePath = Join-Path $repoRoot 'benchmark/suite-v0.1.json'
$suite = Get-Content -Raw -LiteralPath $suitePath | ConvertFrom-Json
$publicSuitePath = Join-Path $repoRoot 'skills/public-suite.json'
if (-not (Test-Path -LiteralPath $publicSuitePath -PathType Leaf)) {
    throw "Public Skill suite manifest is missing: $publicSuitePath"
}
$publicSuite = Get-Content -Raw -LiteralPath $publicSuitePath | ConvertFrom-Json
$ecosystemLockPath = Join-Path $repoRoot 'benchmark/configurations/epic-open-ecosystem-v0.1.json'
$ecosystemLock = Get-Content -Raw -LiteralPath $ecosystemLockPath | ConvertFrom-Json
$ecosystemLockSha256 = (Get-FileHash -LiteralPath $ecosystemLockPath -Algorithm SHA256).Hash.ToLowerInvariant()
$publicAgentInstructionsSource = Join-Path $repoRoot 'benchmark/configurations/epic-open-ecosystem.AGENTS.md'
$publicSkillEntries = @($publicSuite.runtime_skills)
if ($publicSuite.schema_version -ne 1 -or $publicSkillEntries.Count -eq 0) {
    throw 'Public Skill suite manifest is empty or has an unsupported schema.'
}
foreach ($skill in $publicSkillEntries) {
    if ($skill.name -notmatch '^[a-z0-9-]+$' -or $skill.path -ne "skills/$($skill.name)") {
        throw "Unsafe or inconsistent public Skill entry: $($skill.name) / $($skill.path)"
    }
}
$taskEntry = @($suite.tasks | Where-Object id -eq $BenchmarkId)
$configurationEntry = @($suite.configurations | Where-Object id -eq $ConfigurationId)
if ($taskEntry.Count -ne 1 -or $configurationEntry.Count -ne 1) {
    throw "Unknown suite task or configuration: $BenchmarkId / $ConfigurationId"
}

$promptPath = Join-Path $repoRoot "benchmark/$BenchmarkId/task.md"
$runInstructionsPath = Join-Path $repoRoot 'benchmark/run-instructions.md'
foreach ($requiredPromptSource in @($runInstructionsPath, $promptPath)) {
    if (-not (Test-Path -LiteralPath $requiredPromptSource -PathType Leaf)) {
        throw "Canonical prompt source is missing: $requiredPromptSource"
    }
}
if ([string]::IsNullOrWhiteSpace($BaselineProject)) {
    $BaselineProject = Join-Path $repoRoot '.local/baseline/UnrealAgentBench58'
}
if ([string]::IsNullOrWhiteSpace($Destination)) {
    $Destination = Join-Path $repoRoot ".local/runs/$RunId"
}

$BaselineProject = [System.IO.Path]::GetFullPath($BaselineProject)
$Destination = [System.IO.Path]::GetFullPath($Destination)
Assert-BenchmarkLocalPath -RepositoryRoot $repoRoot -Path $BaselineProject
Assert-BenchmarkLocalPath -RepositoryRoot $repoRoot -Path $Destination

if (Test-Path -LiteralPath $Destination) {
    throw "Run destination already exists; benchmark runs are immutable: $Destination"
}
$baselineDescriptor = Join-Path $BaselineProject 'UnrealAgentBench58.uproject'
foreach ($requiredPath in @($BaselineProject, $baselineDescriptor)) {
    if (-not (Test-Path -LiteralPath $requiredPath)) {
        throw "Required run input is missing: $requiredPath"
    }
}

$baselineSkillRoot = Join-Path $BaselineProject '.agents/skills'
foreach ($publicSkillName in @($publicSkillEntries.name)) {
    if (Test-Path -LiteralPath (Join-Path $baselineSkillRoot $publicSkillName)) {
        throw "The neutral baseline must not contain a public Skill overlay: $publicSkillName"
    }
}
if ($ConfigurationId -eq 'epic-open-ecosystem' -and [string]::IsNullOrWhiteSpace($SkillCommit)) {
    throw 'SkillCommit is required for epic-open-ecosystem runs.'
}
if ($ConfigurationId -eq 'epic-open-ecosystem' -and -not (Test-Path -LiteralPath $publicAgentInstructionsSource -PathType Leaf)) {
    throw "Public Agent instructions are missing: $publicAgentInstructionsSource"
}

$projectDestination = Join-Path $Destination 'project'
$evidenceDestination = Join-Path $Destination 'evidence'
New-Item -ItemType Directory -Path $projectDestination -Force | Out-Null
New-Item -ItemType Directory -Path $evidenceDestination -Force | Out-Null

$promptText = New-BenchmarkPromptText `
    -RunInstructions (Get-Content -Raw -LiteralPath $runInstructionsPath) `
    -TaskContract (Get-Content -Raw -LiteralPath $promptPath)
$frozenPromptPath = Join-Path $Destination 'prompt.md'
[System.IO.File]::WriteAllText($frozenPromptPath, $promptText, [System.Text.UTF8Encoding]::new($false))

$excludedDirectories = @('Binaries', 'DerivedDataCache', 'Intermediate', 'Saved', '.vs')
foreach ($item in Get-ChildItem -LiteralPath $BaselineProject -Force) {
    if ($item.PSIsContainer -and $item.Name -in $excludedDirectories) {
        continue
    }
    Copy-Item -LiteralPath $item.FullName -Destination $projectDestination -Recurse -Force
}

if ($ConfigurationId -eq 'epic-open-ecosystem') {
    $runDescriptorPath = Join-Path $projectDestination 'UnrealAgentBench58.uproject'
    $runDescriptor = Get-Content -Raw -LiteralPath $runDescriptorPath | ConvertFrom-Json
    $pluginsByName = [ordered]@{}
    foreach ($plugin in @($runDescriptor.Plugins)) { $pluginsByName[$plugin.Name] = $plugin }
    foreach ($plugin in @(Get-EpicOpenEcosystemPluginReferences)) { $pluginsByName[$plugin.Name] = $plugin }
    $runDescriptor.Plugins = @($pluginsByName.Values)
    $runDescriptor | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $runDescriptorPath -Encoding utf8NoBOM
}

$skillFiles = @()
$epicUpstreamCommit = $null
if ($ConfigurationId -eq 'epic-open-ecosystem') {
    $projectSkillRoot = Join-Path $projectDestination '.agents/skills'
    New-Item -ItemType Directory -Path $projectSkillRoot -Force | Out-Null
    foreach ($skill in $publicSkillEntries) {
        $skillName = $skill.name
        $sourceRoot = Join-Path $repoRoot $skill.path
        if (-not (Test-Path -LiteralPath (Join-Path $sourceRoot 'SKILL.md') -PathType Leaf)) {
            throw "Required public Skill is missing: $sourceRoot"
        }
        $declaredSourceFiles = @($skill.files.path | Sort-Object)
        $actualSourceFiles = @(
            Get-ChildItem -LiteralPath $sourceRoot -Recurse -File |
                ForEach-Object { [System.IO.Path]::GetRelativePath($sourceRoot, $_.FullName).Replace('\', '/') } |
                Sort-Object
        )
        if (($declaredSourceFiles -join '|') -ne ($actualSourceFiles -join '|')) {
            throw "Public Skill file list differs from public-suite.json: $skillName"
        }
        foreach ($file in @($skill.files)) {
            $filePath = Join-Path $sourceRoot $file.path
            $actualHash = (Get-FileHash -LiteralPath $filePath -Algorithm SHA256).Hash.ToLowerInvariant()
            if ($actualHash -ne $file.sha256) {
                throw "Public Skill hash differs from public-suite.json: $skillName/$($file.path)"
            }
        }
        $targetRoot = Join-Path $projectSkillRoot $skillName
        Copy-Item -LiteralPath $sourceRoot -Destination $targetRoot -Recurse -Force
        $skillFiles += @(
            foreach ($file in Get-ChildItem -LiteralPath $targetRoot -Recurse -File | Sort-Object FullName) {
                [ordered]@{
                    path = [System.IO.Path]::GetRelativePath($projectDestination, $file.FullName).Replace('\', '/')
                    sha256 = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
                }
            }
        )
    }
    $epicUpstream = Get-Content -Raw -LiteralPath (Join-Path $repoRoot 'skills/epic-unreal-mcp/upstream.json') | ConvertFrom-Json
    $epicUpstreamCommit = $epicUpstream.commit
    Copy-Item -LiteralPath $publicAgentInstructionsSource -Destination (Join-Path $projectDestination 'AGENTS.md') -Force
}

$promptSha256 = (Get-FileHash -LiteralPath $frozenPromptPath -Algorithm SHA256).Hash.ToLowerInvariant()
$repositoryCommit = (& git -C $repoRoot rev-parse HEAD).Trim()
if ($LASTEXITCODE -ne 0) {
    throw 'Unable to read the repository commit with git rev-parse HEAD.'
}

$runManifest = New-BenchmarkRunManifest `
    -BenchmarkId $BenchmarkId `
    -RunId $RunId `
    -ConfigurationId $ConfigurationId `
    -AgentHarness $AgentHarness `
    -Model $Model `
    -Reasoning $Reasoning `
    -PromptSha256 $promptSha256 `
    -RepositoryCommit $repositoryCommit `
    -WallClockMinutes $taskEntry[0].wall_clock_minutes `
    -MaxApiCostUsd $taskEntry[0].max_api_cost_usd `
    -SkillCommit $SkillCommit `
    -SkillFiles $skillFiles `
    -EpicUpstreamCommit $epicUpstreamCommit

$baselineManifestPath = Join-Path $BaselineProject 'baseline-manifest.json'
$baselineManifestSha256 = if (Test-Path -LiteralPath $baselineManifestPath -PathType Leaf) {
    (Get-FileHash -LiteralPath $baselineManifestPath -Algorithm SHA256).Hash.ToLowerInvariant()
}
else {
    $null
}
$runManifest | Add-Member -NotePropertyName baseline_manifest_sha256 -NotePropertyValue $baselineManifestSha256
$runManifest | Add-Member -NotePropertyName engine -NotePropertyValue ([ordered]@{
    version = $suite.engine.version
    changelist = [int64]$suite.engine.changelist
})
$runManifest | Add-Member -NotePropertyName mcp_url -NotePropertyValue 'http://127.0.0.1:8000/mcp'
$runManifest | Add-Member -NotePropertyName prompt_path -NotePropertyValue 'prompt.md'
$runManifest | Add-Member -NotePropertyName public_skill_suite -NotePropertyValue $(if ($ConfigurationId -eq 'epic-open-ecosystem') { $publicSuite.suite_id } else { $null })
$runManifest | Add-Member -NotePropertyName ecosystem_lock -NotePropertyValue $(if ($ConfigurationId -eq 'epic-open-ecosystem') { [ordered]@{ id = $ecosystemLock.lock_id; sha256 = $ecosystemLockSha256; path = 'benchmark/configurations/epic-open-ecosystem-v0.1.json' } } else { $null })
$runManifest | Add-Member -NotePropertyName agent_instructions -NotePropertyValue $(if ($ConfigurationId -eq 'epic-open-ecosystem') { [ordered]@{ path = 'project/AGENTS.md'; source = 'benchmark/configurations/epic-open-ecosystem.AGENTS.md'; sha256 = (Get-FileHash -LiteralPath $publicAgentInstructionsSource -Algorithm SHA256).Hash.ToLowerInvariant() } } else { $null })
$runManifest | Add-Member -NotePropertyName canonical_prompt_sources -NotePropertyValue @(
    [System.IO.Path]::GetRelativePath($repoRoot, $runInstructionsPath).Replace('\', '/'),
    [System.IO.Path]::GetRelativePath($repoRoot, $promptPath).Replace('\', '/')
)
$runManifest | Add-Member -NotePropertyName project_descriptor -NotePropertyValue (Join-Path $projectDestination 'UnrealAgentBench58.uproject')

$runManifestPath = Join-Path $Destination 'run-manifest.json'
$runManifest | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $runManifestPath -Encoding utf8NoBOM

$result = [ordered]@{
    created = $true
    benchmark_id = $BenchmarkId
    run_id = $RunId
    root = $Destination
    project = Join-Path $projectDestination 'UnrealAgentBench58.uproject'
    manifest = $runManifestPath
    evidence = $evidenceDestination
    mcp_url = 'http://127.0.0.1:8000/mcp'
}
if ($Json) {
    $result | ConvertTo-Json -Depth 5
}
else {
    Write-Output 'Benchmark run created.'
    Write-Output "Task: $BenchmarkId"
    Write-Output "Run: $RunId"
    Write-Output "Project: $($result.project)"
    Write-Output "Manifest: $runManifestPath"
    Write-Output "Evidence: $evidenceDestination"
}
