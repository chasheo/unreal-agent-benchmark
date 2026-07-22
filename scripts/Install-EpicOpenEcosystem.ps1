[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$RunRoot,
    [string]$SourceProject,
    [switch]$Json
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
Import-Module (Join-Path $repoRoot 'scripts/Benchmark.Common.psm1') -Force

$RunRoot = [System.IO.Path]::GetFullPath($RunRoot)
Assert-BenchmarkLocalPath -RepositoryRoot $repoRoot -Path $RunRoot
if ([string]::IsNullOrWhiteSpace($SourceProject)) {
    $SourceProject = Join-Path $repoRoot '.local/canary/UnrealOpenEcosystem58'
}
$SourceProject = [System.IO.Path]::GetFullPath($SourceProject)
Assert-BenchmarkLocalPath -RepositoryRoot $repoRoot -Path $SourceProject

$manifestPath = Join-Path $RunRoot 'run-manifest.json'
$projectRoot = Join-Path $RunRoot 'project'
$projectDescriptor = Join-Path $projectRoot 'UnrealAgentBench58.uproject'
$sourceDescriptor = Get-ChildItem -LiteralPath $SourceProject -Filter '*.uproject' -File | Select-Object -First 1
foreach ($requiredPath in @($manifestPath, $projectDescriptor)) {
    if (-not (Test-Path -LiteralPath $requiredPath -PathType Leaf)) {
        throw "Required run file is missing: $requiredPath"
    }
}
if ($null -eq $sourceDescriptor) {
    throw "Canary project descriptor is missing under: $SourceProject"
}

$manifest = Get-Content -Raw -LiteralPath $manifestPath | ConvertFrom-Json
if ($manifest.configuration_id -ne 'epic-open-ecosystem') {
    throw "The installer only accepts epic-open-ecosystem runs: $($manifest.configuration_id)"
}

$lockPath = Join-Path $repoRoot 'benchmark/configurations/epic-open-ecosystem-v0.1.json'
$lock = Get-Content -Raw -LiteralPath $lockPath | ConvertFrom-Json
$localPluginNames = @(
    $lock.components |
        Where-Object { -not [string]::IsNullOrWhiteSpace($_.plugin) } |
        Select-Object -ExpandProperty plugin -Unique
)
$pluginsRoot = Join-Path $projectRoot 'Plugins'
New-Item -ItemType Directory -Path $pluginsRoot -Force | Out-Null

$installed = @()
foreach ($pluginName in $localPluginNames) {
    $sourcePlugin = Join-Path $SourceProject "Plugins/$pluginName"
    $sourcePluginDescriptor = Join-Path $sourcePlugin "$pluginName.uplugin"
    $destinationPlugin = Join-Path $pluginsRoot $pluginName
    if (-not (Test-Path -LiteralPath $sourcePluginDescriptor -PathType Leaf)) {
        throw "Admitted Canary plugin is missing: $sourcePluginDescriptor"
    }
    if (Test-Path -LiteralPath $destinationPlugin) {
        throw "Run plugin destination already exists: $destinationPlugin"
    }

    New-Item -ItemType Directory -Path $destinationPlugin | Out-Null
    foreach ($item in Get-ChildItem -LiteralPath $sourcePlugin -Force) {
        if ($item.Name -eq 'Intermediate') { continue }
        Copy-Item -LiteralPath $item.FullName -Destination $destinationPlugin -Recurse -Force
    }

    $installedDescriptor = Join-Path $destinationPlugin "$pluginName.uplugin"
    $installed += [ordered]@{
        name = $pluginName
        descriptor_sha256 = (Get-FileHash -LiteralPath $installedDescriptor -Algorithm SHA256).Hash.ToLowerInvariant()
        file_count = @(Get-ChildItem -LiteralPath $destinationPlugin -File -Recurse).Count
    }
}

$evidence = [ordered]@{
    schema_version = 1
    configuration_id = 'epic-open-ecosystem'
    lock_id = $lock.lock_id
    source_project = $sourceDescriptor.FullName
    source_project_sha256 = (Get-FileHash -LiteralPath $sourceDescriptor.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
    installed_at_utc = [DateTime]::UtcNow.ToString('o')
    plugins = $installed
}
$evidencePath = Join-Path $RunRoot 'evidence/ecosystem-install.json'
$evidence | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $evidencePath -Encoding utf8NoBOM

if ($Json) {
    $evidence | ConvertTo-Json -Depth 6
}
else {
    Write-Output "Epic open ecosystem installed: $($installed.Count) project plugins"
    Write-Output "Evidence: $evidencePath"
}
