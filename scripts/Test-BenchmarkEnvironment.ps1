[CmdletBinding()]
param(
    [string]$EngineRoot,
    [switch]$Json
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
Import-Module (Join-Path $repoRoot 'scripts/Benchmark.Common.psm1') -Force

function Resolve-EngineRoot {
    param([string]$RequestedRoot)

    $candidates = [System.Collections.Generic.List[string]]::new()
    if (-not [string]::IsNullOrWhiteSpace($RequestedRoot)) {
        $candidates.Add($RequestedRoot)
    }

    $launcherManifestRoot = Join-Path $env:ProgramData 'Epic/EpicGamesLauncher/Data/Manifests'
    if (Test-Path -LiteralPath $launcherManifestRoot -PathType Container) {
        foreach ($manifestPath in Get-ChildItem -LiteralPath $launcherManifestRoot -Filter '*.item' -File -ErrorAction SilentlyContinue) {
            try {
                $manifest = Get-Content -Raw -LiteralPath $manifestPath.FullName | ConvertFrom-Json
                if ($manifest.AppName -match '^UE_5\.8' -or $manifest.DisplayName -match '5\.8') {
                    if (-not [string]::IsNullOrWhiteSpace($manifest.InstallLocation)) {
                        $candidates.Add($manifest.InstallLocation)
                    }
                }
            }
            catch {
                Write-Verbose "Ignoring unreadable Epic Launcher manifest: $($manifestPath.FullName)"
            }
        }
    }

    $candidates.Add((Join-Path $env:ProgramFiles 'Epic Games/UE_5.8'))
    foreach ($candidate in $candidates) {
        $editorPath = Join-Path $candidate 'Engine/Binaries/Win64/UnrealEditor.exe'
        if (Test-Path -LiteralPath $editorPath -PathType Leaf) {
            return [System.IO.Path]::GetFullPath($candidate)
        }
    }

    if (-not [string]::IsNullOrWhiteSpace($RequestedRoot)) {
        throw "The requested UE root does not contain Engine/Binaries/Win64/UnrealEditor.exe: $RequestedRoot"
    }
    throw 'Unreal Engine 5.8 was not found. Pass -EngineRoot with the UE_5.8 installation directory.'
}

function Get-CommandStatus {
    param(
        [Parameter(Mandatory)][string[]]$Names,
        [string[]]$FallbackPaths = @(),
        [string[]]$FallbackSearchRoots = @()
    )

    foreach ($name in $Names) {
        $command = Get-Command $name -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($null -ne $command) {
            return [ordered]@{ present = $true; command = $name; path = $command.Source }
        }
    }
    foreach ($fallbackPath in $FallbackPaths) {
        if (-not [string]::IsNullOrWhiteSpace($fallbackPath) -and (Test-Path -LiteralPath $fallbackPath -PathType Leaf)) {
            return [ordered]@{ present = $true; command = $null; path = [System.IO.Path]::GetFullPath($fallbackPath) }
        }
    }
    $fallbackExecutable = Find-ExecutableFile -Roots $FallbackSearchRoots -Names $Names
    if ($null -ne $fallbackExecutable) {
        return [ordered]@{ present = $true; command = $Names[0]; path = $fallbackExecutable }
    }
    return [ordered]@{ present = $false; command = $Names[0]; path = $null }
}

$resolvedEngineRoot = Resolve-EngineRoot -RequestedRoot $EngineRoot
$versionPath = Join-Path $resolvedEngineRoot 'Engine/Build/Build.version'
if (-not (Test-Path -LiteralPath $versionPath -PathType Leaf)) {
    throw "UE Build.version is missing: $versionPath"
}
$buildVersion = Get-Content -Raw -LiteralPath $versionPath | ConvertFrom-Json
$engineVersion = "$($buildVersion.MajorVersion).$($buildVersion.MinorVersion).$($buildVersion.PatchVersion)"

$requiredPluginLocations = [ordered]@{
    ModelContextProtocol = 'Engine/Plugins/Experimental/ModelContextProtocol/ModelContextProtocol.uplugin'
    AllToolsets = 'Engine/Plugins/Experimental/Toolsets/AllToolsets/AllToolsets.uplugin'
}

$requiredPlugins = @(
    foreach ($entry in $requiredPluginLocations.GetEnumerator()) {
        $pluginPath = Join-Path $resolvedEngineRoot $entry.Value
        [ordered]@{
            name = $entry.Key
            present = Test-Path -LiteralPath $pluginPath -PathType Leaf
            path = $pluginPath
        }
    }
)

$templatePath = Join-Path $resolvedEngineRoot 'Templates/TP_ThirdPersonBP/TP_ThirdPersonBP.uproject'
$versionMatches = $engineVersion -eq '5.8.0' -and [int64]$buildVersion.Changelist -eq 55116800
$templatePresent = Test-Path -LiteralPath $templatePath -PathType Leaf
$pluginsPresent = @($requiredPlugins | Where-Object present -eq $false).Count -eq 0
$requiredChecksPass = $versionMatches -and $templatePresent -and $pluginsPresent

$wingetLinks = Join-Path $env:LOCALAPPDATA 'Microsoft/WinGet/Links'
$wingetPackages = Join-Path $env:LOCALAPPDATA 'Microsoft/WinGet/Packages'
$ffmpegPackageRoots = @(
    Get-ChildItem -LiteralPath $wingetPackages -Directory -Filter 'Gyan.FFmpeg_*' -ErrorAction SilentlyContinue |
        Select-Object -ExpandProperty FullName
)
$opencodeCliPackageRoots = @(
    Get-ChildItem -LiteralPath $wingetPackages -Directory -Filter 'SST.opencode_*' -ErrorAction SilentlyContinue |
        Select-Object -ExpandProperty FullName
)
$kimiCliPackageRoots = @(
    Get-ChildItem -LiteralPath $wingetPackages -Directory -Filter 'MoonshotAI.KimiCodeCLI_*' -ErrorAction SilentlyContinue |
        Select-Object -ExpandProperty FullName
)
$obsFallback = Join-Path $env:ProgramFiles 'obs-studio/bin/64bit/obs64.exe'
$opencodeDesktopFallback = Join-Path $env:LOCALAPPDATA 'Programs/@opencode-aidesktop/OpenCode.exe'
$kimiFallbacks = @(
    (Join-Path $env:USERPROFILE '.local/bin/kimi.exe'),
    (Join-Path $env:APPDATA 'npm/kimi.cmd')
)

$report = [ordered]@{
    schema_version = 1
    required_checks_pass = $requiredChecksPass
    engine = [ordered]@{
        root = $resolvedEngineRoot
        editor = Join-Path $resolvedEngineRoot 'Engine/Binaries/Win64/UnrealEditor.exe'
        version = $engineVersion
        changelist = [int64]$buildVersion.Changelist
        expected_version = '5.8.0'
        expected_changelist = 55116800
        matches_baseline = $versionMatches
    }
    template = [ordered]@{
        name = 'TP_ThirdPersonBP'
        present = $templatePresent
        path = $templatePath
    }
    required_plugins = $requiredPlugins
    optional_tools = [ordered]@{
        pwsh = Get-CommandStatus -Names @('pwsh')
        git = Get-CommandStatus -Names @('git')
        git_lfs = Get-CommandStatus -Names @('git-lfs')
        github_cli = Get-CommandStatus -Names @('gh') -FallbackPaths @((Join-Path $env:ProgramFiles 'GitHub CLI/gh.exe'))
        ffmpeg = Get-CommandStatus -Names @('ffmpeg.exe', 'ffmpeg') -FallbackPaths @((Join-Path $wingetLinks 'ffmpeg.exe')) -FallbackSearchRoots $ffmpegPackageRoots
        obs = Get-CommandStatus -Names @('obs64') -FallbackPaths @($obsFallback)
        opencode_desktop = Get-CommandStatus -Names @('OpenCode.exe') -FallbackPaths @($opencodeDesktopFallback)
    }
    agents = [ordered]@{
        codex = Get-CommandStatus -Names @('codex')
        claude = Get-CommandStatus -Names @('claude')
        opencode = Get-CommandStatus -Names @('opencode.exe', 'opencode.cmd', 'opencode.ps1', 'opencode') -FallbackSearchRoots $opencodeCliPackageRoots
        kimi = Get-CommandStatus -Names @('kimi.exe', 'kimi.cmd', 'kimi.ps1', 'kimi', 'kimi-cli') -FallbackPaths $kimiFallbacks -FallbackSearchRoots $kimiCliPackageRoots
    }
}

if ($Json) {
    $report | ConvertTo-Json -Depth 8
}
else {
    Write-Output "Required checks: $(if ($requiredChecksPass) { 'PASS' } else { 'FAIL' })"
    Write-Output "Unreal Engine: $engineVersion (CL $($buildVersion.Changelist))"
    Write-Output "Engine root: $resolvedEngineRoot"
    Write-Output "Third Person template: $(if ($templatePresent) { 'present' } else { 'missing' })"
    foreach ($plugin in $requiredPlugins) {
        Write-Output ("Plugin {0}: {1}" -f $plugin.name, $(if ($plugin.present) { 'present' } else { 'missing' }))
    }
    foreach ($entry in $report.optional_tools.GetEnumerator()) {
        Write-Output ("Optional tool {0}: {1}" -f $entry.Key, $(if ($entry.Value.present) { $entry.Value.path } else { 'not found' }))
    }
    foreach ($entry in $report.agents.GetEnumerator()) {
        Write-Output ("Agent {0}: {1}" -f $entry.Key, $(if ($entry.Value.present) { $entry.Value.path } else { 'not found' }))
    }
}

if (-not $requiredChecksPass) {
    exit 1
}
