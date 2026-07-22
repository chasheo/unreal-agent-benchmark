[CmdletBinding()]
param(
    [uri]$Url = 'http://127.0.0.1:8000/mcp',
    [string]$EvidencePath,
    [ValidateRange(1, 300)][int]$TimeoutSeconds = 30,
    [switch]$Json
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
Import-Module (Join-Path $repoRoot 'scripts/Benchmark.Common.psm1') -Force

if ([string]::IsNullOrWhiteSpace($EvidencePath)) {
    $timestamp = [DateTime]::UtcNow.ToString('yyyyMMddTHHmmssZ')
    $EvidencePath = Join-Path $repoRoot ".local/verification/mcp-probe-$timestamp.json"
}
$EvidencePath = [System.IO.Path]::GetFullPath($EvidencePath)
Assert-BenchmarkLocalPath -RepositoryRoot $repoRoot -Path $EvidencePath
New-Item -ItemType Directory -Path (Split-Path -Parent $EvidencePath) -Force | Out-Null

$requestHeaders = @{ Accept = 'application/json, text/event-stream' }
$sessionId = $null
$startedAt = [DateTime]::UtcNow
$evidence = [ordered]@{
    schema_version = 1
    url = $Url.AbsoluteUri
    started_at_utc = $startedAt.ToString('o')
    success = $false
    protocol_version = $null
    server_info = $null
    session_id = $null
    tool_count = 0
    tools = @()
    toolset_count = 0
    toolsets = @()
    error = $null
    completed_at_utc = $null
}

try {
    $initializeRequest = [ordered]@{
        jsonrpc = '2.0'
        id = 1
        method = 'initialize'
        params = [ordered]@{
            protocolVersion = '2025-06-18'
            capabilities = @{}
            clientInfo = [ordered]@{
                name = 'unreal-agent-benchmark-probe'
                version = '0.1.0'
            }
        }
    } | ConvertTo-Json -Depth 8 -Compress

    $initializeResponse = Invoke-WebRequest `
        -Uri $Url `
        -Method Post `
        -Headers $requestHeaders `
        -ContentType 'application/json' `
        -Body $initializeRequest `
        -TimeoutSec $TimeoutSeconds
    $initialize = ConvertFrom-McpResponseBody -Body $initializeResponse.Content
    if ($null -ne $initialize.error) {
        throw "MCP initialize failed: $($initialize.error | ConvertTo-Json -Compress)"
    }

    $sessionHeader = $initializeResponse.Headers['Mcp-Session-Id']
    if ($null -eq $sessionHeader) {
        throw 'MCP initialize response is missing the Mcp-Session-Id header.'
    }
    $sessionId = [string](@($sessionHeader)[0])
    if ([string]::IsNullOrWhiteSpace($sessionId)) {
        throw 'MCP initialize returned an empty session ID.'
    }
    $sessionHeaders = @{
        Accept = 'application/json, text/event-stream'
        'Mcp-Session-Id' = $sessionId
    }

    $initializedNotification = [ordered]@{
        jsonrpc = '2.0'
        method = 'notifications/initialized'
        params = @{}
    } | ConvertTo-Json -Depth 5 -Compress
    Invoke-WebRequest `
        -Uri $Url `
        -Method Post `
        -Headers $sessionHeaders `
        -ContentType 'application/json' `
        -Body $initializedNotification `
        -TimeoutSec $TimeoutSeconds | Out-Null

    $toolsRequest = [ordered]@{
        jsonrpc = '2.0'
        id = 2
        method = 'tools/list'
        params = @{}
    } | ConvertTo-Json -Depth 5 -Compress
    $toolsResponse = Invoke-WebRequest `
        -Uri $Url `
        -Method Post `
        -Headers $sessionHeaders `
        -ContentType 'application/json' `
        -Body $toolsRequest `
        -TimeoutSec $TimeoutSeconds
    $toolsResult = ConvertFrom-McpResponseBody -Body $toolsResponse.Content
    if ($null -ne $toolsResult.error) {
        throw "MCP tools/list failed: $($toolsResult.error | ConvertTo-Json -Compress)"
    }

    $tools = @($toolsResult.result.tools)
    if ($tools.name -notcontains 'list_toolsets') {
        throw 'MCP tools/list did not advertise the required list_toolsets meta-tool.'
    }

    $toolsetRequest = [ordered]@{
        jsonrpc = '2.0'
        id = 3
        method = 'tools/call'
        params = [ordered]@{
            name = 'list_toolsets'
            arguments = @{}
        }
    } | ConvertTo-Json -Depth 6 -Compress
    $toolsetResponse = Invoke-WebRequest `
        -Uri $Url `
        -Method Post `
        -Headers $sessionHeaders `
        -ContentType 'application/json' `
        -Body $toolsetRequest `
        -TimeoutSec $TimeoutSeconds
    $toolsetResult = ConvertFrom-McpResponseBody -Body $toolsetResponse.Content
    $toolsetNames = @(Get-McpToolsetNames -ToolCallResult $toolsetResult)

    $evidence.success = $true
    $evidence.protocol_version = $initialize.result.protocolVersion
    $evidence.server_info = $initialize.result.serverInfo
    $evidence.session_id = $sessionId
    $evidence.tool_count = $tools.Count
    $evidence.tools = @($tools | ForEach-Object {
        [ordered]@{
            name = $_.name
            description = $_.description
        }
    })
    $evidence.toolset_count = $toolsetNames.Count
    $evidence.toolsets = $toolsetNames
}
catch {
    $evidence.error = $_.Exception.Message
    throw
}
finally {
    $evidence.completed_at_utc = [DateTime]::UtcNow.ToString('o')
    $evidence | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $EvidencePath -Encoding utf8NoBOM
    if (-not [string]::IsNullOrWhiteSpace($sessionId)) {
        try {
            Invoke-WebRequest `
                -Uri $Url `
                -Method Delete `
                -Headers @{ 'Mcp-Session-Id' = $sessionId } `
                -TimeoutSec $TimeoutSeconds | Out-Null
        }
        catch {
            Write-Verbose "MCP session cleanup failed: $($_.Exception.Message)"
        }
    }
}

$result = [ordered]@{
    success = $evidence.success
    url = $evidence.url
    protocol_version = $evidence.protocol_version
    server = $evidence.server_info
    tool_count = $evidence.tool_count
    tool_names = @($evidence.tools.name)
    toolset_count = $evidence.toolset_count
    toolsets = @($evidence.toolsets)
    evidence = $EvidencePath
}
if ($Json) {
    $result | ConvertTo-Json -Depth 8
}
else {
    Write-Output 'Unreal MCP probe passed.'
    Write-Output "Protocol: $($evidence.protocol_version)"
    Write-Output "Tools: $($evidence.tool_count)"
    Write-Output "Toolsets: $($evidence.toolset_count)"
    Write-Output "Evidence: $EvidencePath"
}
