[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$benchmarkRoot = Join-Path $repoRoot 'benchmark/arena-bot-v0.1'

$baselinePath = Join-Path $benchmarkRoot 'baseline.json'
$rubricPath = Join-Path $benchmarkRoot 'rubric.json'
$taskPath = Join-Path $benchmarkRoot 'task.md'

foreach ($requiredPath in @($baselinePath, $rubricPath, $taskPath)) {
    if (-not (Test-Path -LiteralPath $requiredPath -PathType Leaf)) {
        throw "Required file is missing: $requiredPath"
    }
}

$baseline = Get-Content -Raw -LiteralPath $baselinePath | ConvertFrom-Json
$rubric = Get-Content -Raw -LiteralPath $rubricPath | ConvertFrom-Json

if ($baseline.benchmark_id -ne 'arena-bot-v0.1') {
    throw 'baseline.json has an unexpected benchmark_id.'
}

if ($baseline.engine.version -ne '5.8.0') {
    throw 'baseline.json must freeze Unreal Engine 5.8.0.'
}

if ($baseline.open_configurations.Count -ne 2) {
    throw 'baseline.json must contain exactly two initial open configurations.'
}

$configurationIds = @($baseline.open_configurations | ForEach-Object { $_.id })
foreach ($requiredId in @('epic-prompt-baseline', 'epic-public-skill')) {
    if ($requiredId -notin $configurationIds) {
        throw "Missing open configuration: $requiredId"
    }
}

$pointSum = ($rubric.dimensions | Measure-Object -Property points -Sum).Sum
if ($rubric.total_points -ne 100 -or $pointSum -ne 100) {
    throw "Rubric points must total 100; declared=$($rubric.total_points), dimensions=$pointSum."
}

$requiredDimensions = @(
    'core_loop',
    'engineering_validity',
    'packaging_delivery',
    'autonomous_verification_recovery',
    'visual_interaction_quality',
    'efficiency'
)
$dimensionIds = @($rubric.dimensions | ForEach-Object { $_.id })
foreach ($requiredDimension in $requiredDimensions) {
    if ($requiredDimension -notin $dimensionIds) {
        throw "Missing rubric dimension: $requiredDimension"
    }
}

$textFiles = Get-ChildItem -LiteralPath $repoRoot -Recurse -File |
    Where-Object {
        $_.FullName -notmatch '[\\/]\.git[\\/]' -and
        $_.FullName -ne $PSCommandPath -and
        $_.Extension -in @('.md', '.json', '.ps1', '.yml', '.yaml')
    }

$forbiddenPatterns = @(
    'C:\SeeleAI\',
    'MCPUnrealProject/Plugins/UnrealMCP/Source',
    'MCPUnrealProject\Plugins\UnrealMCP\Source',
    '.claude/skills/unreal-',
    '.claude\skills\unreal-'
)

foreach ($file in $textFiles) {
    $content = Get-Content -Raw -LiteralPath $file.FullName
    foreach ($pattern in $forbiddenPatterns) {
        if ($content.Contains($pattern, [System.StringComparison]::OrdinalIgnoreCase)) {
            throw "Forbidden machine-local or internal path found in $($file.FullName): $pattern"
        }
    }
}

Write-Output 'Repository validation passed.'
Write-Output "Benchmark: $($baseline.benchmark_id)"
Write-Output "Rubric points: $pointSum"
Write-Output "Open configurations: $($configurationIds -join ', ')"
