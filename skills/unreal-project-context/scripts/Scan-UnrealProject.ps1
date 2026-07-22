[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Project,
    [switch]$Json
)

$ErrorActionPreference = 'Stop'
$Project = [System.IO.Path]::GetFullPath($Project)
if (-not (Test-Path -LiteralPath $Project -PathType Leaf) -or [System.IO.Path]::GetExtension($Project) -ne '.uproject') {
    throw "Project must identify an existing .uproject file: $Project"
}
$projectRoot = Split-Path -Parent $Project
$descriptor = Get-Content -Raw -LiteralPath $Project | ConvertFrom-Json

function Get-RelativeFiles {
    param([string]$Root, [string]$Filter)
    if (-not (Test-Path -LiteralPath $Root -PathType Container)) { return @() }
    return @(
        Get-ChildItem -LiteralPath $Root -Recurse -File -Filter $Filter |
            ForEach-Object { [System.IO.Path]::GetRelativePath($projectRoot, $_.FullName).Replace('\', '/') } |
            Sort-Object
    )
}

$report = [ordered]@{
    schema_version = 1
    project_file = [System.IO.Path]::GetFileName($Project)
    project_root = $projectRoot
    engine_association = $descriptor.EngineAssociation
    modules = @($descriptor.Modules)
    plugins = @($descriptor.Plugins)
    config_files = @(Get-RelativeFiles -Root (Join-Path $projectRoot 'Config') -Filter '*.ini')
    source_files = @(Get-RelativeFiles -Root (Join-Path $projectRoot 'Source') -Filter '*')
    map_files = @(Get-RelativeFiles -Root (Join-Path $projectRoot 'Content') -Filter '*.umap')
    project_skill_files = @(Get-RelativeFiles -Root (Join-Path $projectRoot '.agents/skills') -Filter 'SKILL.md')
    live_editor_unknowns = @(
        'connected_editor', 'active_map', 'runtime_framework_owners', 'active_input_contexts',
        'compile_state', 'pie_state', 'dirty_packages', 'asset_registry_readiness', 'blocking_logs', 'mcp_toolsets'
    )
}
if ($Json) { $report | ConvertTo-Json -Depth 8 } else { $report }
