[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Path,
    [switch]$Json
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$schemaPath = Join-Path $repoRoot 'schemas/run-result.schema.json'
$errors = [System.Collections.Generic.List[string]]::new()
$publishedTextEvidence = [System.Collections.Generic.List[object]]::new()

function Add-ResultError {
    param([Parameter(Mandatory)][string]$Message)
    $errors.Add($Message)
}

$Path = [System.IO.Path]::GetFullPath($Path)
if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
    throw "Run result file is missing: $Path"
}
$raw = Get-Content -Raw -LiteralPath $Path
try {
    if (-not (Test-Json -Json $raw -SchemaFile $schemaPath -ErrorAction Stop)) {
        Add-ResultError 'Run result does not satisfy the JSON schema.'
    }
}
catch {
    Add-ResultError "Run result schema validation failed: $($_.Exception.Message)"
}

try {
    $result = $raw | ConvertFrom-Json
}
catch {
    Add-ResultError "Run result JSON cannot be parsed: $($_.Exception.Message)"
}

if ($null -ne $result) {
    $dimensionTotal = [decimal]$result.score.core_loop +
        [decimal]$result.score.engineering_validity +
        [decimal]$result.score.packaging_delivery +
        [decimal]$result.score.autonomous_verification_recovery +
        [decimal]$result.score.visual_interaction_quality +
        [decimal]$result.score.efficiency
    if ($dimensionTotal -ne [decimal]$result.score.total) {
        Add-ResultError "Score total mismatch: dimensions total $dimensionTotal, declared $($result.score.total)."
    }

    $resultDirectory = [System.IO.Path]::GetDirectoryName($Path).TrimEnd('\', '/')
    $resultPrefix = $resultDirectory + [System.IO.Path]::DirectorySeparatorChar
    foreach ($evidence in @($result.evidence)) {
        if ([System.IO.Path]::IsPathRooted($evidence.path)) {
            Add-ResultError "Evidence path must be relative: $($evidence.path)"
            continue
        }
        $evidenceFullPath = [System.IO.Path]::GetFullPath((Join-Path $resultDirectory $evidence.path))
        if (-not $evidenceFullPath.StartsWith($resultPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
            Add-ResultError "Evidence path escapes the result directory: $($evidence.path)"
            continue
        }
        if (-not (Test-Path -LiteralPath $evidenceFullPath -PathType Leaf)) {
            Add-ResultError "Referenced evidence file is missing: $($evidence.path)"
            continue
        }
        if ($evidence.type -notin @('screenshot', 'video')) {
            $evidenceFile = Get-Item -LiteralPath $evidenceFullPath
            if ($evidenceFile.Length -gt 5MB) {
                Add-ResultError "Published text evidence exceeds the 5 MB sanitised-evidence limit: $($evidence.path)"
                continue
            }
            try {
                $publishedTextEvidence.Add([pscustomobject]@{
                    path = $evidence.path
                    content = [System.IO.File]::ReadAllText($evidenceFullPath)
                })
            }
            catch {
                Add-ResultError "Published text evidence cannot be inspected as text: $($evidence.path)"
            }
        }
    }
}

$forbiddenPatterns = @(
    '(?i)(?:^|["''\s])(?:[A-Za-z]:[\\/]|\\\\[^\\]+\\[^\\]+)',
    '(?i)\b(?:sk-[A-Za-z0-9_-]{12,}|ghp_[A-Za-z0-9]{12,}|github_pat_[A-Za-z0-9_]{12,})\b',
    '(?i)(?:^|[\\/])\.claude[\\/]skills[\\/]|(?:^|[\\/])Plugins[\\/][^\\/]+[\\/]Source[\\/]',
    '(?i)/(?:app/)?(?:inner|private|internal)[-_]?api/',
    '(?i)"(?:api[_-]?key|access[_-]?token|secret)"\s*:\s*"[^"\s]+"'
)
foreach ($pattern in $forbiddenPatterns) {
    if ($raw -match $pattern) {
        Add-ResultError "Run result contains a forbidden local, secret-like, or private-source value matching: $pattern"
    }
    foreach ($publishedEvidence in $publishedTextEvidence) {
        if ($publishedEvidence.content -match $pattern) {
            Add-ResultError "Published evidence contains a forbidden local, secret-like, or private-source value: $($publishedEvidence.path)"
        }
    }
}

$report = [ordered]@{
    schema_version = 1
    passed = $errors.Count -eq 0
    path = $Path
    run_id = if ($null -ne $result) { $result.run_id } else { $null }
    configuration_id = if ($null -ne $result) { $result.configuration_id } else { $null }
    score_total = if ($null -ne $result) { $result.score.total } else { $null }
    errors = @($errors)
}
if ($Json) {
    $report | ConvertTo-Json -Depth 6
}
elseif ($report.passed) {
    Write-Output "Run result: PASS ($($report.run_id))"
}
else {
    foreach ($errorMessage in $errors) { Write-Error $errorMessage }
}
if (-not $report.passed) { exit 1 }
