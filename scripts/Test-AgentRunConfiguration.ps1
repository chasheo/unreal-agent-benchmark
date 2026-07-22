[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$RunRoot,
    [string]$McpEvidencePath,
    [switch]$Json
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
Import-Module (Join-Path $repoRoot 'scripts/Benchmark.Common.psm1') -Force
$errors = [System.Collections.Generic.List[string]]::new()
$publicSuitePath = Join-Path $repoRoot 'skills/public-suite.json'
if (-not (Test-Path -LiteralPath $publicSuitePath -PathType Leaf)) {
    throw "Public Skill suite manifest is missing: $publicSuitePath"
}
$publicSuite = Get-Content -Raw -LiteralPath $publicSuitePath | ConvertFrom-Json
$publicSkillEntries = @($publicSuite.runtime_skills)

function Add-ConfigurationError {
    param([Parameter(Mandatory)][string]$Message)
    $errors.Add($Message)
}

$RunRoot = [System.IO.Path]::GetFullPath($RunRoot)
Assert-BenchmarkLocalPath -RepositoryRoot $repoRoot -Path $RunRoot
$manifestPath = Join-Path $RunRoot 'run-manifest.json'
$projectRoot = Join-Path $RunRoot 'project'
if (-not (Test-Path -LiteralPath $manifestPath -PathType Leaf)) {
    Add-ConfigurationError "Run manifest is missing: $manifestPath"
}
else {
    $manifest = Get-Content -Raw -LiteralPath $manifestPath | ConvertFrom-Json
}

if ($null -ne $manifest) {
    $suite = Get-Content -Raw -LiteralPath (Join-Path $repoRoot 'benchmark/suite-v0.1.json') | ConvertFrom-Json
    $task = @($suite.tasks | Where-Object id -eq $manifest.benchmark_id)
    $configuration = @($suite.configurations | Where-Object id -eq $manifest.configuration_id)
    if ($task.Count -ne 1) { Add-ConfigurationError "Unknown benchmark_id: $($manifest.benchmark_id)" }
    if ($configuration.Count -ne 1) { Add-ConfigurationError "Unknown configuration_id: $($manifest.configuration_id)" }

    $runInstructions = Join-Path $repoRoot 'benchmark/run-instructions.md'
    $taskContract = Join-Path $repoRoot "benchmark/$($manifest.benchmark_id)/task.md"
    $frozenPrompt = Join-Path $RunRoot 'prompt.md'
    if (-not (Test-Path -LiteralPath $runInstructions -PathType Leaf) -or -not (Test-Path -LiteralPath $taskContract -PathType Leaf)) {
        Add-ConfigurationError 'One or more canonical prompt sources are missing.'
    }
    elseif (-not (Test-Path -LiteralPath $frozenPrompt -PathType Leaf)) {
        Add-ConfigurationError "Frozen prompt artifact is missing: $frozenPrompt"
    }
    else {
        $expectedPrompt = New-BenchmarkPromptText `
            -RunInstructions (Get-Content -Raw -LiteralPath $runInstructions) `
            -TaskContract (Get-Content -Raw -LiteralPath $taskContract)
        $actualPrompt = [System.IO.File]::ReadAllText($frozenPrompt)
        if ($actualPrompt -ne $expectedPrompt) { Add-ConfigurationError 'Frozen prompt bytes differ from the canonical prompt sources.' }
        $promptHash = (Get-FileHash -LiteralPath $frozenPrompt -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($promptHash -ne $manifest.prompt_sha256) { Add-ConfigurationError 'Frozen prompt hash does not match the run manifest.' }
        if ($manifest.prompt_path -ne 'prompt.md') { Add-ConfigurationError 'Run manifest does not identify the frozen prompt artifact.' }
    }
    if ([string]::IsNullOrWhiteSpace($manifest.model)) { Add-ConfigurationError 'Model must be frozen in the run manifest.' }
    if ([string]::IsNullOrWhiteSpace($manifest.reasoning)) { Add-ConfigurationError 'Reasoning mode must be frozen in the run manifest.' }
    if ($manifest.mcp_url -ne 'http://127.0.0.1:8000/mcp') { Add-ConfigurationError 'MCP URL does not match the frozen suite endpoint.' }
    if ($manifest.manual_project_edits -ne 0) { Add-ConfigurationError 'Manual project edits must start at zero.' }
    if (-not (Test-Path -LiteralPath $manifest.project_descriptor -PathType Leaf)) { Add-ConfigurationError 'Run project descriptor is missing.' }

    $skillRoot = Join-Path $projectRoot '.agents/skills'
    if ($manifest.configuration_id -eq 'epic-prompt-baseline') {
        foreach ($skillName in @($publicSkillEntries.name)) {
            if (Test-Path -LiteralPath (Join-Path $skillRoot $skillName)) { Add-ConfigurationError "Prompt-only run contains a public Skill: $skillName" }
        }
        if (@($manifest.skill_files).Count -ne 0) { Add-ConfigurationError 'Prompt-only run declares Skill files.' }
        if ($null -ne $manifest.public_skill_suite) { Add-ConfigurationError 'Prompt-only run declares a public Skill suite.' }
    }
    elseif ($manifest.configuration_id -eq 'epic-public-skill') {
        if ($manifest.skill_commit -notmatch '^[a-f0-9]{40}$') { Add-ConfigurationError 'Public Skill repository commit is missing or malformed.' }
        if ($manifest.epic_upstream_commit -ne '766fb42370d9e251f7524fffb12cfdbc5b11a426') { Add-ConfigurationError 'Epic upstream Skill commit is not the frozen revision.' }
        if ($manifest.public_skill_suite -ne $publicSuite.suite_id) { Add-ConfigurationError 'Public Skill suite ID does not match the frozen manifest.' }
        $actualOverlayNames = if (Test-Path -LiteralPath $skillRoot -PathType Container) {
            @(Get-ChildItem -LiteralPath $skillRoot -Directory | Select-Object -ExpandProperty Name | Sort-Object)
        }
        else { @() }
        $expectedOverlayNames = @($publicSkillEntries.name | Sort-Object)
        if (($actualOverlayNames -join '|') -ne ($expectedOverlayNames -join '|')) { Add-ConfigurationError 'Public Skill overlay directory set differs from the frozen suite.' }
        $actualSkillFiles = @(
            foreach ($skillName in @($publicSkillEntries.name)) {
                $root = Join-Path $skillRoot $skillName
                if (-not (Test-Path -LiteralPath (Join-Path $root 'SKILL.md') -PathType Leaf)) {
                    Add-ConfigurationError "Required public Skill overlay is missing: $skillName"
                    continue
                }
                foreach ($file in Get-ChildItem -LiteralPath $root -Recurse -File | Sort-Object FullName) {
                    [ordered]@{
                        path = [System.IO.Path]::GetRelativePath($projectRoot, $file.FullName).Replace('\', '/')
                        sha256 = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
                    }
                }
            }
        )
        $declared = @($manifest.skill_files | ForEach-Object { "$($_.path)|$($_.sha256)" } | Sort-Object)
        $actual = @($actualSkillFiles | ForEach-Object { "$($_.path)|$($_.sha256)" } | Sort-Object)
        if (($declared -join "`n") -ne ($actual -join "`n")) { Add-ConfigurationError 'Public Skill file hashes do not match the run overlay.' }
        $frozen = @(
            foreach ($skill in $publicSkillEntries) {
                foreach ($file in @($skill.files)) {
                    ".agents/skills/$($skill.name)/$($file.path)|$($file.sha256)"
                }
            }
        ) | Sort-Object
        if (($actual -join "`n") -ne ($frozen -join "`n")) { Add-ConfigurationError 'Public Skill overlay differs from public-suite.json.' }
    }
    elseif ($manifest.configuration_id -eq 'seele-agent-system') {
        if ([string]::IsNullOrWhiteSpace($manifest.system_version)) { Add-ConfigurationError 'Private-system run is missing its opaque system version.' }
        if ($manifest.evidence_policy -ne 'sanitised-private-system') { Add-ConfigurationError 'Private-system evidence policy is not sanitised-private-system.' }
        if ($null -ne $manifest.public_skill_suite) { Add-ConfigurationError 'Private-system run declares a public Skill suite.' }
        if (Test-Path -LiteralPath $skillRoot -PathType Container) { Add-ConfigurationError 'Private-system run contains a copied project Skill directory.' }
        if (@($manifest.skill_files).Count -ne 0) { Add-ConfigurationError 'Private-system run declares copied Skill files.' }
    }
}

if ([string]::IsNullOrWhiteSpace($McpEvidencePath)) {
    $McpEvidencePath = Join-Path $RunRoot 'evidence/mcp.json'
}
$McpEvidencePath = [System.IO.Path]::GetFullPath($McpEvidencePath)
Assert-BenchmarkLocalPath -RepositoryRoot $repoRoot -Path $McpEvidencePath
if (-not (Test-Path -LiteralPath $McpEvidencePath -PathType Leaf)) {
    Add-ConfigurationError "MCP inventory evidence is missing: $McpEvidencePath"
}
else {
    $mcpEvidence = Get-Content -Raw -LiteralPath $McpEvidencePath | ConvertFrom-Json
    if ($mcpEvidence.success -ne $true) { Add-ConfigurationError 'MCP inventory evidence did not pass.' }
    if ($null -ne $manifest -and $mcpEvidence.url -ne $manifest.mcp_url) { Add-ConfigurationError 'MCP evidence URL differs from the run manifest.' }
    if (@($mcpEvidence.toolsets).Count -eq 0) { Add-ConfigurationError 'MCP inventory contains no dynamic toolsets.' }
    $topLevelNames = @($mcpEvidence.tools.name | Sort-Object)
    if (($topLevelNames -join ',') -ne 'call_tool,describe_toolset,list_toolsets') {
        Add-ConfigurationError 'Tool-search mode must expose exactly the three official meta-tools at top level.'
    }
}

$report = [ordered]@{
    schema_version = 1
    passed = $errors.Count -eq 0
    run_id = if ($null -ne $manifest) { $manifest.run_id } else { $null }
    benchmark_id = if ($null -ne $manifest) { $manifest.benchmark_id } else { $null }
    configuration_id = if ($null -ne $manifest) { $manifest.configuration_id } else { $null }
    errors = @($errors)
}
if ($Json) {
    $report | ConvertTo-Json -Depth 5
}
elseif ($report.passed) {
    Write-Output "Agent run configuration: PASS ($($report.run_id))"
}
else {
    foreach ($errorMessage in $errors) { Write-Error $errorMessage }
}
if (-not $report.passed) { exit 1 }
