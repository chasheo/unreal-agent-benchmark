[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$suitePath = Join-Path $repoRoot 'benchmark/suite-v0.1.json'
$readmePath = Join-Path $repoRoot 'README.md'
$testPath = Join-Path $repoRoot 'tests/benchmark_scripts.tests.ps1'
$publicSkillTestPath = Join-Path $repoRoot 'scripts/Test-PublicSkills.ps1'
$resultTestPath = Join-Path $repoRoot 'scripts/Test-RunResult.ps1'

$requiredFiles = @(
    $suitePath,
    $readmePath,
    $testPath,
    $publicSkillTestPath,
    $resultTestPath,
    (Join-Path $repoRoot 'schemas/run-result.schema.json'),
    (Join-Path $repoRoot 'scripts/Benchmark.Common.psm1'),
    (Join-Path $repoRoot 'scripts/Test-BenchmarkEnvironment.ps1'),
    (Join-Path $repoRoot 'scripts/New-BenchmarkProject.ps1'),
    (Join-Path $repoRoot 'scripts/New-BenchmarkRun.ps1'),
    (Join-Path $repoRoot 'scripts/Install-EpicOpenEcosystem.ps1'),
    (Join-Path $repoRoot 'scripts/Test-UnrealMcp.ps1'),
    (Join-Path $repoRoot 'scripts/Test-AgentRunConfiguration.ps1'),
    (Join-Path $repoRoot 'scripts/Test-EpicOpenEcosystem.ps1'),
    (Join-Path $repoRoot 'benchmark/configurations/epic-open-ecosystem-v0.1.json'),
    (Join-Path $repoRoot 'benchmark/configurations/epic-open-ecosystem.AGENTS.md'),
    (Join-Path $repoRoot 'skills/epic-unreal-mcp/upstream.json'),
    (Join-Path $repoRoot 'skills/public-suite.json'),
    (Join-Path $repoRoot 'THIRD_PARTY_NOTICES.md'),
    (Join-Path $repoRoot 'results/README.md')
)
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
foreach ($skillName in $expectedRuntimeSkills) {
    $requiredFiles += Join-Path $repoRoot "skills/$skillName/SKILL.md"
}
foreach ($requiredPath in $requiredFiles) {
    if (-not (Test-Path -LiteralPath $requiredPath -PathType Leaf)) {
        throw "Required file is missing: $requiredPath"
    }
}

$suite = Get-Content -Raw -LiteralPath $suitePath | ConvertFrom-Json
if ($suite.engine.version -ne '5.8.0' -or [int64]$suite.engine.changelist -ne 55116800) {
    throw 'The suite must freeze UE 5.8.0 CL 55116800.'
}
if (@($suite.tasks).Count -ne 3 -or @($suite.configurations).Count -ne 2 -or $suite.runs_per_task_configuration -ne 1) {
    throw 'The initial suite must contain three tasks, two configurations, and one run per cell.'
}
$expectedTasks = @('arena-bot-v0.1', 'coastal-village-explorer-v0.1', 'dungeon-escape-v0.1')
$expectedConfigurations = @('epic-open-ecosystem', 'seele-agent-system')
if ((@($suite.tasks.id | Sort-Object) -join ',') -ne ($expectedTasks -join ',')) { throw 'Suite task IDs drifted.' }
if ((@($suite.configurations.id | Sort-Object) -join ',') -ne ($expectedConfigurations -join ',')) { throw 'Suite configuration IDs drifted.' }

$ecosystemLockPath = Join-Path $repoRoot 'benchmark/configurations/epic-open-ecosystem-v0.1.json'
$ecosystemLock = Get-Content -Raw -LiteralPath $ecosystemLockPath | ConvertFrom-Json
$expectedIncludedComponents = @('db-lyon-ue-mcp', 'epic-native-mcp', 'soft-ue-cli', 'unreal-api-mcp', 'unreal-motion-graphics-mcp', 'vibeue')
$expectedExcludedComponents = @('monolith', 'unreal-agent-player')
if ($ecosystemLock.lock_id -ne 'epic-open-ecosystem-v0.1' -or $ecosystemLock.canary_acceptance.result -ne 'pass') {
    throw 'The open-ecosystem lock is not the accepted Canary v0.1 configuration.'
}
if ((@($ecosystemLock.components.id | Sort-Object) -join ',') -ne ($expectedIncludedComponents -join ',')) {
    throw 'The admitted open-ecosystem component set drifted.'
}
if ((@($ecosystemLock.excluded_components.id | Sort-Object) -join ',') -ne ($expectedExcludedComponents -join ',')) {
    throw 'The rejected Canary component set drifted.'
}
if ($ecosystemLock.endpoints.epic_mcp -ne 'http://127.0.0.1:8000/mcp' -or $ecosystemLock.execute_python_policy.mode -ne 'allowed_and_audited') {
    throw 'The open-ecosystem endpoint or Python audit policy drifted.'
}

$requiredDimensions = @(
    'core_loop',
    'engineering_validity',
    'packaging_delivery',
    'autonomous_verification_recovery',
    'visual_interaction_quality',
    'efficiency'
)
foreach ($taskId in $expectedTasks) {
    $taskRoot = Join-Path $repoRoot "benchmark/$taskId"
    $taskPath = Join-Path $taskRoot 'task.md'
    $rubricPath = Join-Path $taskRoot 'rubric.json'
    foreach ($path in @($taskPath, $rubricPath)) {
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw "Task contract file is missing: $path" }
    }
    $rubric = Get-Content -Raw -LiteralPath $rubricPath | ConvertFrom-Json
    $pointSum = ($rubric.dimensions | Measure-Object -Property points -Sum).Sum
    if ($rubric.benchmark_id -ne $taskId -or $rubric.total_points -ne 100 -or $pointSum -ne 100) {
        throw "Rubric must identify $taskId and total 100 points."
    }
    if ((@($rubric.dimensions.id) -join ',') -ne ($requiredDimensions -join ',')) {
        throw "Rubric dimensions drifted for $taskId."
    }
    if (@($rubric.hard_gates).Count -ne 4) { throw "Rubric must retain four hard gates for $taskId." }
}

$readme = Get-Content -Raw -LiteralPath $readmePath
$requiredReadmeTokens = @(
    'coastal-village-explorer-v0.1',
    'dungeon-escape-v0.1',
    'arena-bot-v0.1',
    'epic-open-ecosystem',
    'epic-open-ecosystem-v0.1',
    '87ec7e63fd3552d65ac6c2d793ee2b675061a2da',
    'ff3edabd86243f6cf9bb6bcab2d92e645241d962',
    '319635a1ffa31f9ece21193f500265e5c1cfad78',
    'adab2ead1eda523cdeb358e89b5478488551904e',
    'seele-agent-system',
    'EpicGames/unreal-engine-skills-for-claude-code-plugin',
    '766fb42370d9e251f7524fffb12cfdbc5b11a426',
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
    'unreal-playtest-delivery',
    'THIRD_PARTY_NOTICES.md',
    'public-suite.json',
    'AllToolsets',
    'Test-PublicSkills.ps1',
    'Install-EpicOpenEcosystem.ps1',
    'Test-AgentRunConfiguration.ps1',
    'Test-EpicOpenEcosystem.ps1',
    'Test-RunResult.ps1',
    '-BenchmarkId'
)
foreach ($token in $requiredReadmeTokens) {
    if (-not $readme.Contains($token, [System.StringComparison]::Ordinal)) {
        throw "README.md does not document required suite token: $token"
    }
}

$textFiles = Get-ChildItem -LiteralPath $repoRoot -Recurse -File |
    Where-Object {
        $_.FullName -notmatch '[\\/]\.git[\\/]' -and
        $_.FullName -notmatch '[\\/]\.local[\\/]' -and
        $_.FullName -ne $PSCommandPath -and
        $_.Extension -in @('.md', '.json', '.ps1', '.yml', '.yaml')
    }
$forbiddenPatterns = @(
    '(?i)(?:^|["''\s])(?:[A-Z]:[\\/]|\\\\[^\\]+\\[^\\]+)',
    '(?i)(?:^|[\\/])\.claude[\\/]skills[\\/]',
    '(?i)(?:^|[\\/])Plugins[\\/][^\\/]+[\\/]Source[\\/]'
)
foreach ($file in $textFiles) {
    $content = Get-Content -Raw -LiteralPath $file.FullName
    foreach ($pattern in $forbiddenPatterns) {
        if ($content -match $pattern) {
            throw "Forbidden machine-local or internal path found in $($file.FullName): $pattern"
        }
    }
}

& $publicSkillTestPath
if (-not $?) { throw 'Public Skill validation failed.' }

& $testPath
if (-not $?) { throw 'Benchmark script tests failed.' }

$committedResults = @(Get-ChildItem -LiteralPath (Join-Path $repoRoot 'results') -Recurse -File -Filter 'result.json')
foreach ($resultFile in $committedResults) {
    & $resultTestPath -Path $resultFile.FullName
    if (-not $?) { throw "Run result validation failed: $($resultFile.FullName)" }
}

Write-Output 'Repository validation passed.'
Write-Output "Suite: $($suite.suite_id)"
Write-Output "Tasks: $(@($suite.tasks.id) -join ', ')"
Write-Output "Configurations: $(@($suite.configurations.id) -join ', ')"
Write-Output "Runs per cell: $($suite.runs_per_task_configuration)"
exit 0
