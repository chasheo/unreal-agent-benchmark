[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Title,
    [Parameter(Mandatory)][string]$OutputDirectory,
    [switch]$Json
)

$ErrorActionPreference = 'Stop'
$OutputDirectory = [System.IO.Path]::GetFullPath($OutputDirectory)
if (Test-Path -LiteralPath $OutputDirectory) {
    throw "Plan destination already exists: $OutputDirectory"
}

$templateRoot = Join-Path (Split-Path -Parent $PSScriptRoot) 'assets/templates'
$templates = [ordered]@{
    'game-brief.md' = Join-Path $templateRoot 'game-brief.md'
    'build-ledger.md' = Join-Path $templateRoot 'build-ledger.md'
}
foreach ($template in $templates.Values) {
    if (-not (Test-Path -LiteralPath $template -PathType Leaf)) {
        throw "Required plan template is missing: $template"
    }
}

New-Item -ItemType Directory -Path $OutputDirectory | Out-Null
foreach ($entry in $templates.GetEnumerator()) {
    $content = (Get-Content -Raw -LiteralPath $entry.Value).Replace('{{GAME_TITLE}}', $Title)
    [System.IO.File]::WriteAllText((Join-Path $OutputDirectory $entry.Key), $content, [System.Text.UTF8Encoding]::new($false))
}

$result = [ordered]@{
    created = $true
    title = $Title
    output_directory = $OutputDirectory
    files = @($templates.Keys)
}
if ($Json) { $result | ConvertTo-Json -Depth 3 } else { $result }
