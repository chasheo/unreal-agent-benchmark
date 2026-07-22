[CmdletBinding()]
param([switch]$Json)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$errors = [System.Collections.Generic.List[string]]::new()

function Add-PolicyError {
    param([Parameter(Mandatory)][string]$Message)
    $errors.Add($Message)
}

$epicRoot = Join-Path $repoRoot 'skills/epic-unreal-mcp'
$upstreamPath = Join-Path $epicRoot 'upstream.json'
if (-not (Test-Path -LiteralPath $upstreamPath -PathType Leaf)) {
    Add-PolicyError "Missing Epic Skill provenance: $upstreamPath"
}
else {
    $upstream = Get-Content -Raw -LiteralPath $upstreamPath | ConvertFrom-Json
    $expectedProvenance = [ordered]@{
        repository = 'EpicGames/unreal-engine-skills-for-claude-code-plugin'
        commit = '766fb42370d9e251f7524fffb12cfdbc5b11a426'
        source_path = 'skills/unreal-mcp'
        license = 'MIT'
    }
    foreach ($entry in $expectedProvenance.GetEnumerator()) {
        if ($upstream.($entry.Key) -ne $entry.Value) {
            Add-PolicyError "Epic provenance field '$($entry.Key)' must equal '$($entry.Value)'."
        }
    }

    $declaredPaths = @($upstream.files.path | Sort-Object)
    $expectedPaths = @('LICENSE', 'references/operations.md', 'references/setup.md', 'SKILL.md') | Sort-Object
    if (($declaredPaths -join '|') -ne ($expectedPaths -join '|')) {
        Add-PolicyError 'Epic provenance must declare exactly the four approved vendored files.'
    }
    foreach ($file in @($upstream.files)) {
        $filePath = Join-Path $epicRoot $file.path
        if (-not (Test-Path -LiteralPath $filePath -PathType Leaf)) {
            Add-PolicyError "Vendored Epic Skill file is missing: $($file.path)"
            continue
        }
        $actualHash = (Get-FileHash -LiteralPath $filePath -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($file.sha256 -notmatch '^[a-f0-9]{64}$' -or $actualHash -ne $file.sha256) {
            Add-PolicyError "Vendored Epic Skill file drifted: $($file.path)"
        }
    }
}

$independentRoot = Join-Path $repoRoot 'skills/epic-ue58-game-builder'
$independentSkillPath = Join-Path $independentRoot 'SKILL.md'
$acceptancePath = Join-Path $independentRoot 'references/acceptance.md'
foreach ($requiredIndependentPath in @($independentSkillPath, $acceptancePath)) {
    if (-not (Test-Path -LiteralPath $requiredIndependentPath -PathType Leaf)) {
        Add-PolicyError "Independent public Skill file is missing: $requiredIndependentPath"
    }
}

if ((Test-Path -LiteralPath $independentSkillPath -PathType Leaf) -and (Test-Path -LiteralPath $acceptancePath -PathType Leaf)) {
    $independentText = (Get-Content -Raw -LiteralPath $independentSkillPath) + "`n" + (Get-Content -Raw -LiteralPath $acceptancePath)
    $forbiddenPublicSkillPatterns = @(
        'SeeleShooter',
        'MCPUnrealProject',
        'skills-server',
        'C:\\SeeleAI',
        'C:/SeeleAI',
        'coastal-village-explorer-v0.1',
        'dungeon-escape-v0.1',
        'arena-bot-v0.1',
        '(?i)\bthree\s+enemies\b',
        '(?i)\b3\s+enemies\b',
        '(?i)\b[xyz]\s*=\s*-?\d+'
    )
    foreach ($pattern in $forbiddenPublicSkillPatterns) {
        if ($independentText -match $pattern) {
            Add-PolicyError "Independent public Skill contains forbidden or answer-specific content matching: $pattern"
        }
    }
    foreach ($requiredPattern in @('list_toolsets', 'describe_toolset', 'call_tool', '(?i)PIE', '(?i)save/reopen', '(?i)package', '(?i)launch')) {
        if ($independentText -notmatch $requiredPattern) {
            Add-PolicyError "Independent public Skill is missing required task-agnostic guidance matching: $requiredPattern"
        }
    }
}

$report = [ordered]@{
    schema_version = 1
    passed = $errors.Count -eq 0
    epic_commit = if ($null -ne $upstream) { $upstream.commit } else { $null }
    independent_skill = 'epic-ue58-game-builder'
    errors = @($errors)
}

if ($Json) {
    $report | ConvertTo-Json -Depth 5
}
elseif ($report.passed) {
    Write-Output 'Epic public Skill provenance: PASS'
}
else {
    foreach ($errorMessage in $errors) {
        Write-Error $errorMessage
    }
}

if (-not $report.passed) {
    exit 1
}
