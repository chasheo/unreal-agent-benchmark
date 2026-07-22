[CmdletBinding()]
param(
    [string]$ProjectFile,
    [string]$EvidencePath,
    [uri]$EpicUrl = 'http://127.0.0.1:8000/mcp',
    [uri]$SoftUrl = 'http://127.0.0.1:8080/bridge',
    [ValidateRange(0, 65535)][int]$DbLyonPort = 0,
    [ValidateRange(1, 60)][int]$TimeoutSeconds = 10,
    [switch]$Json
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
Import-Module (Join-Path $repoRoot 'scripts/Benchmark.Common.psm1') -Force

if ([string]::IsNullOrWhiteSpace($EvidencePath)) {
    $timestamp = [DateTime]::UtcNow.ToString('yyyyMMddTHHmmssZ')
    $EvidencePath = Join-Path $repoRoot ".local/verification/open-ecosystem-$timestamp.json"
}
$EvidencePath = [System.IO.Path]::GetFullPath($EvidencePath)
Assert-BenchmarkLocalPath -RepositoryRoot $repoRoot -Path $EvidencePath
New-Item -ItemType Directory -Path (Split-Path -Parent $EvidencePath) -Force | Out-Null

$lockPath = Join-Path $repoRoot 'benchmark/configurations/epic-open-ecosystem-v0.1.json'
$lock = Get-Content -Raw -LiteralPath $lockPath | ConvertFrom-Json
$lockHash = (Get-FileHash -LiteralPath $lockPath -Algorithm SHA256).Hash.ToLowerInvariant()
$epicEvidencePath = Join-Path (Split-Path -Parent $EvidencePath) 'epic-mcp.json'

function Test-LoopbackTcpPort {
    param([Parameter(Mandatory)][int]$Port)

    $client = [System.Net.Sockets.TcpClient]::new()
    try {
        $task = $client.ConnectAsync('127.0.0.1', $Port)
        if (-not $task.Wait([TimeSpan]::FromSeconds($TimeoutSeconds))) { return $false }
        return $client.Connected
    }
    catch { return $false }
    finally { $client.Dispose() }
}

$errors = [System.Collections.Generic.List[string]]::new()
$dbPortRecordPath = $null
if ($DbLyonPort -eq 0 -and -not [string]::IsNullOrWhiteSpace($ProjectFile)) {
    $projectRoot = Split-Path -Parent ([System.IO.Path]::GetFullPath($ProjectFile))
    $dbPortRecordPath = Join-Path $projectRoot 'Saved/UE_MCP_Bridge/port.json'
    if (Test-Path -LiteralPath $dbPortRecordPath -PathType Leaf) {
        try {
            $DbLyonPort = [int]((Get-Content -Raw -LiteralPath $dbPortRecordPath | ConvertFrom-Json).port)
        }
        catch {
            $errors.Add("db-lyon port discovery failed: $($_.Exception.Message)")
        }
    }
    else {
        $errors.Add("db-lyon port discovery record is missing: $dbPortRecordPath")
    }
}
if ($DbLyonPort -eq 0) {
    $errors.Add('db-lyon port was not supplied and could not be discovered from the run project.')
}
$epic = $null
try {
    $epic = (& (Join-Path $repoRoot 'scripts/Test-UnrealMcp.ps1') -Url $EpicUrl -EvidencePath $epicEvidencePath -TimeoutSeconds $TimeoutSeconds -Json) | ConvertFrom-Json
}
catch {
    $errors.Add("Epic MCP probe failed: $($_.Exception.Message)")
}

$requiredEpicTools = @('call_tool', 'deep_research', 'describe_toolset', 'discover_python_class', 'discover_python_function', 'discover_python_module', 'execute_python_code', 'list_python_subsystems', 'list_toolsets', 'terrain_data') | Sort-Object
if ($null -ne $epic -and ((@($epic.tool_names | Sort-Object) -join ',') -ne ($requiredEpicTools -join ','))) {
    $errors.Add('Epic MCP does not match the frozen Epic + VibeUE top-level tool surface.')
}

$softAvailable = $false
try {
    $softResponse = Invoke-WebRequest -Uri $SoftUrl -TimeoutSec $TimeoutSeconds
    $softAvailable = $softResponse.StatusCode -eq 200
}
catch {
    $errors.Add("SoftUEBridge probe failed: $($_.Exception.Message)")
}

$dbAvailable = $DbLyonPort -gt 0 -and (Test-LoopbackTcpPort -Port $DbLyonPort)
if ($DbLyonPort -gt 0 -and -not $dbAvailable) { $errors.Add("db-lyon bridge is not listening on 127.0.0.1:$DbLyonPort.") }

$umgServers = @()
$umgDiscoveryRoot = Join-Path $env:LOCALAPPDATA 'UmgMcp/instances'
if (Test-Path -LiteralPath $umgDiscoveryRoot -PathType Container) {
    foreach ($file in Get-ChildItem -LiteralPath $umgDiscoveryRoot -File -Filter '*.json') {
        try {
            $record = Get-Content -Raw -LiteralPath $file.FullName | ConvertFrom-Json
            $projectMatches = [string]::IsNullOrWhiteSpace($ProjectFile) -or
                ([System.IO.Path]::GetFullPath($record.project_file) -eq [System.IO.Path]::GetFullPath($ProjectFile))
            $processAlive = $null -ne (Get-Process -Id $record.process_id -ErrorAction SilentlyContinue)
            $portAvailable = Test-LoopbackTcpPort -Port ([int]$record.port)
            if ($projectMatches -and $processAlive -and $portAvailable) {
                $umgServers += $record
            }
        }
        catch { Write-Verbose "Ignoring stale UmgMcp discovery record: $($file.FullName)" }
    }
}
if ($umgServers.Count -ne 1) { $errors.Add("Expected exactly one live UmgMcp endpoint for the run project; found $($umgServers.Count).") }

$evidence = [ordered]@{
    schema_version = 1
    configuration_id = 'epic-open-ecosystem'
    lock_id = $lock.lock_id
    lock_sha256 = $lockHash
    checked_at_utc = [DateTime]::UtcNow.ToString('o')
    success = $errors.Count -eq 0
    endpoints = [ordered]@{
        epic_mcp = [ordered]@{ available = $null -ne $epic -and $epic.success; url = $EpicUrl.AbsoluteUri; tool_count = if ($null -ne $epic) { $epic.tool_count } else { 0 }; toolset_count = if ($null -ne $epic) { $epic.toolset_count } else { 0 } }
        db_lyon_bridge = [ordered]@{ available = $dbAvailable; host = '127.0.0.1'; port = $DbLyonPort; discovery_record = $dbPortRecordPath }
        soft_ue_bridge = [ordered]@{ available = $softAvailable; url = $SoftUrl.AbsoluteUri }
        umg_mcp = [ordered]@{ available = $umgServers.Count -eq 1; servers = @($umgServers | ForEach-Object { [ordered]@{ host = $_.host; port = $_.port; project = $_.project; process_id = $_.process_id } }) }
    }
    errors = @($errors)
}
$evidence | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $EvidencePath -Encoding utf8NoBOM

if ($Json) { $evidence | ConvertTo-Json -Depth 10 }
elseif ($evidence.success) { Write-Output "Epic open ecosystem: PASS ($($lock.lock_id))"; Write-Output "Evidence: $EvidencePath" }
else { foreach ($message in $errors) { Write-Error $message } }
if (-not $evidence.success) { exit 1 }
