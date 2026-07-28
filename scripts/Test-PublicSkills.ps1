[CmdletBinding()]
param([switch]$Json)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$errors = [System.Collections.Generic.List[string]]::new()

function Add-PolicyError {
    param([Parameter(Mandatory)][string]$Message)
    $errors.Add($Message)
}

$attributesPath = Join-Path $repoRoot '.gitattributes'
if (-not (Test-Path -LiteralPath $attributesPath -PathType Leaf)) {
    Add-PolicyError 'Missing .gitattributes required for reproducible public Skill hashes.'
}
else {
    $attributesText = Get-Content -Raw -LiteralPath $attributesPath
    if ($attributesText -notmatch '(?m)^skills/\*\* text eol=lf\s*$') {
        Add-PolicyError 'Public Skill files must be checked out with LF endings: skills/** text eol=lf'
    }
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

$publicSuitePath = Join-Path $repoRoot 'skills/public-suite.json'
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
$expectedSources = @(
    'EpicGames/unreal-engine-skills-for-claude-code-plugin|766fb42370d9e251f7524fffb12cfdbc5b11a426|MIT',
    'db-lyon/ue-mcp|ff3edabd86243f6cf9bb6bcab2d92e645241d962|MIT',
    'gamedev-skills/awesome-gamedev-agent-skills|cbe63eec0b36871d6bee53b44889fa63bfe1033c|Apache-2.0',
    'quodsoler/unreal-engine-skills|231c8571be6f3335685edc566a28ec6f9621361d|MIT',
    'kevinpbuckley/VibeUE|87ec7e63fd3552d65ac6c2d793ee2b675061a2da|MIT'
)

if (Test-Path -LiteralPath (Join-Path $repoRoot 'skills/epic-ue58-game-builder/SKILL.md') -PathType Leaf) {
    Add-PolicyError 'Obsolete public Skill entry still exists: skills/epic-ue58-game-builder/SKILL.md'
}
foreach ($obsoleteSkill in @('unreal-gameplay-architecture', 'unreal-level-production')) {
    if (Test-Path -LiteralPath (Join-Path $repoRoot "skills/$obsoleteSkill/SKILL.md") -PathType Leaf) {
        Add-PolicyError "Superseded interim Skill entry still exists: skills/$obsoleteSkill/SKILL.md"
    }
}
if (-not (Test-Path -LiteralPath (Join-Path $repoRoot 'THIRD_PARTY_NOTICES.md') -PathType Leaf)) {
    Add-PolicyError 'Missing public-source attribution: THIRD_PARTY_NOTICES.md'
}
if (-not (Test-Path -LiteralPath $publicSuitePath -PathType Leaf)) {
    Add-PolicyError "Missing public Skill suite manifest: $publicSuitePath"
}
else {
    try {
        $publicSuite = Get-Content -Raw -LiteralPath $publicSuitePath | ConvertFrom-Json
    }
    catch {
        Add-PolicyError "Public Skill suite manifest is invalid JSON: $($_.Exception.Message)"
    }
}

$independentTexts = [System.Collections.Generic.List[string]]::new()
if ($null -ne $publicSuite) {
    if ($publicSuite.schema_version -ne 1) { Add-PolicyError 'Public Skill suite schema_version must be 1.' }
    $actualRuntimeNames = @($publicSuite.runtime_skills.name | Sort-Object)
    if (($actualRuntimeNames -join '|') -ne (($expectedRuntimeSkills | Sort-Object) -join '|')) {
        Add-PolicyError 'Public Skill suite must declare exactly the nineteen approved runtime Skills.'
    }
    $actualSources = @($publicSuite.sources | ForEach-Object { "$($_.repository)|$($_.commit)|$($_.license)" } | Sort-Object)
    if (($actualSources -join '|') -ne (($expectedSources | Sort-Object) -join '|')) {
        Add-PolicyError 'Public Skill suite source repositories, revisions, or licences differ from the approved source map.'
    }

    foreach ($skill in @($publicSuite.runtime_skills)) {
        if ($skill.name -notin $expectedRuntimeSkills) { continue }
        $expectedPath = "skills/$($skill.name)"
        if ($skill.path -ne $expectedPath) { Add-PolicyError "Runtime Skill path must equal '$expectedPath'." }
        $expectedEntryName = if ($skill.name -eq 'epic-unreal-mcp') { 'unreal-mcp' } else { $skill.name }
        if ($skill.entry_name -ne $expectedEntryName) { Add-PolicyError "Runtime Skill entry_name must equal '$expectedEntryName'." }
        $skillRoot = Join-Path $repoRoot $skill.path
        $skillPath = Join-Path $skillRoot 'SKILL.md'
        if (-not (Test-Path -LiteralPath $skillPath -PathType Leaf)) {
            Add-PolicyError "Runtime Skill entry file is missing: $expectedPath/SKILL.md"
            continue
        }
        $skillText = Get-Content -Raw -LiteralPath $skillPath
        $frontmatterMatch = [regex]::Match($skillText, '(?ms)\A---\r?\n(.*?)\r?\n---')
        $frontmatterLines = if ($frontmatterMatch.Success) { @($frontmatterMatch.Groups[1].Value -split '\r?\n') } else { @() }
        $frontmatterKeys = @($frontmatterLines | ForEach-Object { ($_ -split ':', 2)[0].Trim() })
        $frontmatterName = @($frontmatterLines | Where-Object { $_ -match '^name\s*:' } | ForEach-Object { ($_ -split ':', 2)[1].Trim() })
        if (-not $frontmatterMatch.Success -or $frontmatterName.Count -ne 1 -or $frontmatterName[0] -ne $skill.entry_name -or (($frontmatterKeys | Sort-Object) -join '|') -ne 'description|name') {
            Add-PolicyError "Runtime Skill frontmatter name or shape is invalid: $($skill.name)"
        }
        if ($skill.name -ne 'epic-unreal-mcp') { $independentTexts.Add($skillText) }

        $declaredFiles = @($skill.files.path | Sort-Object)
        $actualFiles = @(
            Get-ChildItem -LiteralPath $skillRoot -Recurse -File |
                ForEach-Object { [System.IO.Path]::GetRelativePath($skillRoot, $_.FullName).Replace('\', '/') } |
                Sort-Object
        )
        if (($declaredFiles -join '|') -ne ($actualFiles -join '|')) {
            Add-PolicyError "Runtime Skill file list drifted: $($skill.name)"
        }
        if ($skill.name -ne 'epic-unreal-mcp') {
            if ($skill.origin -ne 'independent') { Add-PolicyError "Independent runtime Skill origin is invalid: $($skill.name)" }
            if ($actualFiles.Count -lt 2) { Add-PolicyError "Independent runtime Skill has no non-entry resource: $($skill.name)" }
            foreach ($directory in @(Get-ChildItem -LiteralPath $skillRoot -Recurse -Directory)) {
                if (@(Get-ChildItem -LiteralPath $directory.FullName -Recurse -File).Count -eq 0) {
                    Add-PolicyError "Runtime Skill contains an empty resource directory: $($skill.name)/$([System.IO.Path]::GetRelativePath($skillRoot, $directory.FullName).Replace('\', '/'))"
                }
            }
            foreach ($resourcePath in @($actualFiles | Where-Object { $_ -ne 'SKILL.md' -and $_ -match '\.md$' })) {
                if (-not $skillText.Contains($resourcePath, [System.StringComparison]::Ordinal)) {
                    Add-PolicyError "Runtime Skill does not link Markdown resource: $($skill.name)/$resourcePath"
                }
            }
        }
        elseif ($skill.origin -ne 'vendored') {
            Add-PolicyError 'Epic runtime Skill origin must remain vendored.'
        }
        foreach ($file in @($skill.files)) {
            $filePath = Join-Path $skillRoot $file.path
            if (-not (Test-Path -LiteralPath $filePath -PathType Leaf)) {
                Add-PolicyError "Declared runtime Skill file is missing: $($skill.name)/$($file.path)"
                continue
            }
            $actualHash = (Get-FileHash -LiteralPath $filePath -Algorithm SHA256).Hash.ToLowerInvariant()
            if ($file.sha256 -notmatch '^[a-f0-9]{64}$' -or $file.sha256 -ne $actualHash) {
                Add-PolicyError "Runtime Skill file hash drifted: $($skill.name)/$($file.path)"
            }
        }
    }
}

$independentText = $independentTexts -join "`n"
if (-not [string]::IsNullOrWhiteSpace($independentText)) {
    $forbiddenPublicSkillPatterns = @(
        '(?i)(?:^|["''\s])(?:[A-Z]:[\\/]|\\\\[^\\]+\\[^\\]+)', '(?i)(?:^|[\\/])\.claude[\\/]skills[\\/]',
        '(?i)(?:^|[\\/])Plugins[\\/][^\\/]+[\\/]Source[\\/]',
        'coastal-village-explorer-v0.1', 'dungeon-escape-v0.1', 'arena-bot-v0.1',
        '(?i)\bthree\s+enemies\b', '(?i)\b3\s+enemies\b', '(?i)\b[xyz]\s*=\s*-?\d+',
        'VibeUE', 'PerformanceService', 'TransactionService', 'EditorAutomationSubsystem'
    )
    foreach ($pattern in $forbiddenPublicSkillPatterns) {
        if ($independentText -match $pattern) {
            Add-PolicyError "Independent public Skill contains forbidden, coupled, or answer-specific content matching: $pattern"
        }
    }
    foreach ($requiredPattern in @(
        'unreal-project-context', 'unreal-asset-management', 'unreal-blueprint-cpp-authoring', 'unreal-gameplay-framework',
        'unreal-player-controls', 'unreal-objectives-interactions', 'unreal-level-design', 'unreal-terrain-pcg',
        'unreal-world-composition', 'unreal-ai-navigation', 'unreal-combat-systems', 'unreal-ui-umg',
        'unreal-animation', 'unreal-materials-lighting', 'unreal-vfx-audio', 'unreal-performance-profiling',
        'unreal-playtest-delivery', '(?i)player outcomes?', '(?i)vertical slice', '(?i)GameMode', '(?i)state owner',
        '(?i)input', '(?i)AI', '(?i)UI', '(?i)blockout', '(?i)collision', '(?i)navigation', '(?i)Landscape',
        '(?i)PIE', '(?i)save/reopen', '(?i)package', '(?i)launch', '(?i)evidence', '(?i)unverified'
    )) {
        if ($independentText -notmatch $requiredPattern) {
            Add-PolicyError "Independent public Skill suite is missing operational guidance matching: $requiredPattern"
        }
    }
}

$report = [ordered]@{
    schema_version = 1
    passed = $errors.Count -eq 0
    epic_commit = if ($null -ne $upstream) { $upstream.commit } else { $null }
    public_suite = if ($null -ne $publicSuite) { $publicSuite.suite_id } else { $null }
    runtime_skills = $expectedRuntimeSkills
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
