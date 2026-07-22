[CmdletBinding()]
param(
    [string]$EngineRoot,
    [string]$Destination,
    [switch]$Force,
    [switch]$Json
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
Import-Module (Join-Path $repoRoot 'scripts/Benchmark.Common.psm1') -Force

function Get-TreeFingerprint {
    param([Parameter(Mandatory)][string]$Root)

    $files = @(Get-ChildItem -LiteralPath $Root -Recurse -File | Sort-Object FullName)
    $hashLines = @(
        foreach ($file in $files) {
            $relativePath = [System.IO.Path]::GetRelativePath($Root, $file.FullName).Replace('\', '/')
            $fileHash = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
            "$relativePath`t$fileHash"
        }
    )
    $hashBytes = [System.Text.Encoding]::UTF8.GetBytes(($hashLines -join "`n"))
    [ordered]@{
        file_count = $files.Count
        aggregate_sha256 = [System.Convert]::ToHexString([System.Security.Cryptography.SHA256]::HashData($hashBytes)).ToLowerInvariant()
    }
}

if ([string]::IsNullOrWhiteSpace($Destination)) {
    $Destination = Join-Path $repoRoot '.local/baseline/UnrealAgentBench58'
}
$Destination = [System.IO.Path]::GetFullPath($Destination)
Assert-BenchmarkLocalPath -RepositoryRoot $repoRoot -Path $Destination

if ([string]::IsNullOrWhiteSpace($EngineRoot)) {
    $environmentJson = & (Join-Path $PSScriptRoot 'Test-BenchmarkEnvironment.ps1') -Json
    $environment = $environmentJson | ConvertFrom-Json
    $EngineRoot = $environment.engine.root
}
$EngineRoot = [System.IO.Path]::GetFullPath($EngineRoot)

$versionPath = Join-Path $EngineRoot 'Engine/Build/Build.version'
$editorPath = Join-Path $EngineRoot 'Engine/Binaries/Win64/UnrealEditor.exe'
$templateRoot = Join-Path $EngineRoot 'Templates/TP_ThirdPersonBP'
$templateDescriptorPath = Join-Path $templateRoot 'TP_ThirdPersonBP.uproject'
foreach ($requiredPath in @($versionPath, $editorPath, $templateDescriptorPath)) {
    if (-not (Test-Path -LiteralPath $requiredPath -PathType Leaf)) {
        throw "Required UE 5.8 file is missing: $requiredPath"
    }
}

$buildVersion = Get-Content -Raw -LiteralPath $versionPath | ConvertFrom-Json
$actualVersion = "$($buildVersion.MajorVersion).$($buildVersion.MinorVersion).$($buildVersion.PatchVersion)"
if ($actualVersion -ne '5.8.0' -or [int64]$buildVersion.Changelist -ne 55116800) {
    throw "UE build mismatch. Expected 5.8.0 CL 55116800, found $actualVersion CL $($buildVersion.Changelist)."
}

$requiredPluginRelativePaths = @(
    'Engine/Plugins/Experimental/ModelContextProtocol/ModelContextProtocol.uplugin',
    'Engine/Plugins/Experimental/Toolsets/AllToolsets/AllToolsets.uplugin'
)
foreach ($relativePluginPath in $requiredPluginRelativePaths) {
    $pluginPath = Join-Path $EngineRoot $relativePluginPath
    if (-not (Test-Path -LiteralPath $pluginPath -PathType Leaf)) {
        throw "Required Epic plugin is missing: $pluginPath"
    }
}

$sharedContentPacks = @(
    [ordered]@{ name = 'LevelPrototyping'; root = Join-Path $EngineRoot 'Templates/TemplateResources/High/LevelPrototyping/Content' }
    [ordered]@{ name = 'Characters'; root = Join-Path $EngineRoot 'Templates/TemplateResources/High/Characters/Content' }
    [ordered]@{ name = 'Input'; root = Join-Path $EngineRoot 'Templates/TemplateResources/High/Input/Content' }
)
foreach ($pack in $sharedContentPacks) {
    if (-not (Test-Path -LiteralPath $pack.root -PathType Container)) {
        throw "Required Third Person shared content pack is missing: $($pack.root)"
    }
}

if (Test-Path -LiteralPath $Destination) {
    if (-not $Force) {
        throw "Destination already exists. Choose a new path or pass -Force: $Destination"
    }
    Assert-BenchmarkLocalPath -RepositoryRoot $repoRoot -Path $Destination
    Remove-Item -LiteralPath $Destination -Recurse -Force
}

$templateFingerprint = Get-TreeFingerprint -Root $templateRoot
$sharedContentFingerprints = @(
    foreach ($pack in $sharedContentPacks) {
        $fingerprint = Get-TreeFingerprint -Root $pack.root
        [ordered]@{
            name = $pack.name
            detail_level = 'High'
            file_count = $fingerprint.file_count
            aggregate_sha256 = $fingerprint.aggregate_sha256
        }
    }
)

New-Item -ItemType Directory -Path $Destination -Force | Out-Null
Copy-Item -Path (Join-Path $templateRoot '*') -Destination $Destination -Recurse -Force
foreach ($pack in $sharedContentPacks) {
    $mountDestination = Join-Path $Destination "Content/$($pack.name)"
    New-Item -ItemType Directory -Path $mountDestination -Force | Out-Null
    Copy-Item -Path (Join-Path $pack.root '*') -Destination $mountDestination -Recurse -Force
}

$copiedTemplateDescriptor = Join-Path $Destination 'TP_ThirdPersonBP.uproject'
$projectDescriptorPath = Join-Path $Destination 'UnrealAgentBench58.uproject'
$baseDescriptor = Get-Content -Raw -LiteralPath $copiedTemplateDescriptor | ConvertFrom-Json
$projectDescriptor = New-BenchmarkProjectDescriptor -BaseDescriptor $baseDescriptor
$projectDescriptor | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $projectDescriptorPath -Encoding utf8NoBOM
Remove-Item -LiteralPath $copiedTemplateDescriptor -Force

$defaultEnginePath = Join-Path $Destination 'Config/DefaultEngine.ini'
$defaultEngine = Get-Content -Raw -LiteralPath $defaultEnginePath
$defaultEngine = $defaultEngine -replace '(?m)^GameName=.*$', 'GameName=UnrealAgentBench58'
$defaultEngine | Set-Content -LiteralPath $defaultEnginePath -Encoding utf8NoBOM

$defaultGamePath = Join-Path $Destination 'Config/DefaultGame.ini'
$defaultGame = Get-Content -Raw -LiteralPath $defaultGamePath
$defaultGame = $defaultGame -replace '(?m)^ProjectID=.*$', 'ProjectID=(A=1932091741,B=160866415,C=1436898772,D=803401214)'
$defaultGame = $defaultGame -replace '(?m)^ProjectName=.*$', 'ProjectName=Unreal Agent Bench 58'
$gameFeatureAssetRule = @'

[/Script/Engine.AssetManagerSettings]
+PrimaryAssetTypesToScan=(PrimaryAssetType="GameFeatureData",AssetBaseClass=/Script/GameFeatures.GameFeatureData,bHasBlueprintClasses=False,bIsEditorOnly=False,Directories=,SpecificAssets=,Rules=(Priority=-1,ChunkId=-1,bApplyRecursively=True,CookRule=AlwaysCook))
'@
($defaultGame.TrimEnd() + $gameFeatureAssetRule + [Environment]::NewLine) |
    Set-Content -LiteralPath $defaultGamePath -Encoding utf8NoBOM

$editorSettingsPath = Join-Path $Destination 'Config/DefaultEditorPerProjectUserSettings.ini'
$editorSettings = if (Test-Path -LiteralPath $editorSettingsPath -PathType Leaf) {
    Get-Content -Raw -LiteralPath $editorSettingsPath
}
else {
    ''
}
$mcpSettingsSection = @'

[/Script/ModelContextProtocolEngine.ModelContextProtocolSettings]
ServerUrlPath=/mcp
ServerPortNumber=8000
bAutoStartServer=False
bEnableToolSearch=True
'@
($editorSettings.TrimEnd() + $mcpSettingsSection + [Environment]::NewLine) |
    Set-Content -LiteralPath $editorSettingsPath -Encoding utf8NoBOM

foreach ($templateOnlyPath in @(
    (Join-Path $Destination 'Config/config.ini'),
    (Join-Path $Destination 'Config/TemplateDefs.ini'),
    (Join-Path $Destination 'Media')
)) {
    if (Test-Path -LiteralPath $templateOnlyPath) {
        Remove-Item -LiteralPath $templateOnlyPath -Recurse -Force
    }
}

$manifestPath = Join-Path $Destination 'baseline-manifest.json'
$manifest = [ordered]@{
    schema_version = 1
    suite_id = 'unreal-agent-bench-v0.1'
    engine = [ordered]@{
        version = $actualVersion
        changelist = [int64]$buildVersion.Changelist
    }
    template = [ordered]@{
        name = 'TP_ThirdPersonBP'
        file_count = $templateFingerprint.file_count
        aggregate_sha256 = $templateFingerprint.aggregate_sha256
    }
    shared_content_packs = $sharedContentFingerprints
    project = [ordered]@{
        name = 'UnrealAgentBench58'
        descriptor = $projectDescriptorPath
    }
    plugins = @((Get-BenchmarkPluginReferences).Name)
    mcp = [ordered]@{
        transport = 'streamable-http'
        url = 'http://127.0.0.1:8000/mcp'
        tool_search = $true
    }
    created_at_utc = [DateTime]::UtcNow.ToString('o')
}
$manifest | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $manifestPath -Encoding utf8NoBOM

$result = [ordered]@{
    created = $true
    project = $projectDescriptorPath
    manifest = $manifestPath
    engine_root = $EngineRoot
    mcp_url = 'http://127.0.0.1:8000/mcp'
}
if ($Json) {
    $result | ConvertTo-Json -Depth 5
}
else {
    Write-Output 'Benchmark baseline created.'
    Write-Output "Project: $projectDescriptorPath"
    Write-Output "Manifest: $manifestPath"
    Write-Output 'Next: start UnrealEditor with -ModelContextProtocolStartServer -ModelContextProtocolPort=8000.'
}
