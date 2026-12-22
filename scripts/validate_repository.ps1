[CmdletBinding()]
param([string]$Python = 'python')

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$required = @(
    'README.md', 'README.zh-CN.md', 'results/README.md',
    'benchmark/v0.2/README.md', 'benchmark/v0.2/suite.json',
    'benchmark/v0.2/config.example.json', 'tests/test_v02.py',
    'scripts/v02/bench.py', 'scripts/v02/controller.py', 'scripts/v02/fixture.py',
    'scripts/v02/review.py', 'scripts/v02/station.py', 'scripts/v02/inspect_build.py'
)
foreach ($relative in $required) {
    if (-not (Test-Path -LiteralPath (Join-Path $repoRoot $relative) -PathType Leaf)) {
        throw "Missing required file $relative"
    }
}

# Public files must not expose workstation paths or private implementation directories.
$forbidden = @(
    '(?i)(?:^|["''\s])(?:[A-Z]:[\\/]|\\\\[^\\]+\\[^\\]+)',
    '(?i)(?:^|[\\/])\.claude[\\/]skills[\\/]',
    '(?i)(?:^|[\\/])Plugins[\\/][^\\/]+[\\/]Source[\\/]'
)
Get-ChildItem -LiteralPath $repoRoot -Recurse -File -Force |
    Where-Object {
        $_.FullName -notmatch '[\\/](\.git|\.local|__pycache__)[\\/]' -and
        $_.FullName -ne $PSCommandPath -and
        $_.Extension -in @('.md', '.json', '.ps1', '.py', '.yml', '.yaml')
    } | ForEach-Object {
        $content = Get-Content -Raw -LiteralPath $_.FullName
        foreach ($pattern in $forbidden) {
            if ($content -match $pattern) { throw "Private path in $($_.FullName)" }
        }
    }

& $Python (Join-Path $repoRoot 'tests/test_v02.py')
if ($LASTEXITCODE -ne 0) { throw 'UE 5.9 protocol regression failed.' }
& $Python (Join-Path $repoRoot 'scripts/v02/bench.py') validate
if ($LASTEXITCODE -ne 0) { throw 'UE 5.9 pair validation failed.' }
Write-Output 'UE 5.9 repository validation passed.'
