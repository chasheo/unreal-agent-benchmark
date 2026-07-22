Set-StrictMode -Version Latest

function Get-BenchmarkPluginReferences {
    [CmdletBinding()]
    param()

    @(
        [ordered]@{ Name = 'ModelContextProtocol'; Enabled = $true; TargetAllowList = @('Editor') }
        [ordered]@{ Name = 'AllToolsets'; Enabled = $true; TargetAllowList = @('Editor') }
    ) | ForEach-Object { [pscustomobject]$_ }
}

function Get-EpicOpenEcosystemPluginReferences {
    [CmdletBinding()]
    param()

    @(
        [ordered]@{ Name = 'VibeUE'; Enabled = $true; TargetAllowList = @('Editor') }
        [ordered]@{ Name = 'UE_MCP_Bridge'; Enabled = $true; TargetAllowList = @('Editor') }
        [ordered]@{ Name = 'SoftUEBridge'; Enabled = $true }
        [ordered]@{ Name = 'ChaosClothAsset'; Enabled = $true; TargetAllowList = @('Editor') }
        [ordered]@{ Name = 'GameplayInsights'; Enabled = $true; TargetAllowList = @('Editor') }
        [ordered]@{ Name = 'UmgMcp'; Enabled = $true; TargetAllowList = @('Editor') }
    ) | ForEach-Object { [pscustomobject]$_ }
}

function New-BenchmarkProjectDescriptor {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [psobject]$BaseDescriptor
    )

    $pluginsByName = [ordered]@{}
    foreach ($plugin in @($BaseDescriptor.Plugins)) {
        $pluginsByName[$plugin.Name] = $plugin
    }
    foreach ($plugin in @(Get-BenchmarkPluginReferences)) {
        $pluginsByName[$plugin.Name] = $plugin
    }

    [ordered]@{
        FileVersion = if ($null -ne $BaseDescriptor.FileVersion) { $BaseDescriptor.FileVersion } else { 3 }
        EngineAssociation = '5.8'
        Category = 'Agent Benchmark'
        Description = 'Task-neutral Unreal Agent Bench v0.1 baseline.'
        Plugins = @($pluginsByName.Values)
    } | ForEach-Object { [pscustomobject]$_ }
}

function Test-BenchmarkLocalPath {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$RepositoryRoot,

        [Parameter(Mandatory)]
        [string]$Path
    )

    $repositoryFullPath = [System.IO.Path]::GetFullPath($RepositoryRoot).TrimEnd([System.IO.Path]::DirectorySeparatorChar, [System.IO.Path]::AltDirectorySeparatorChar)
    $localRoot = [System.IO.Path]::GetFullPath((Join-Path $repositoryFullPath '.local')).TrimEnd([System.IO.Path]::DirectorySeparatorChar, [System.IO.Path]::AltDirectorySeparatorChar)
    $targetFullPath = [System.IO.Path]::GetFullPath($Path).TrimEnd([System.IO.Path]::DirectorySeparatorChar, [System.IO.Path]::AltDirectorySeparatorChar)
    $localPrefix = $localRoot + [System.IO.Path]::DirectorySeparatorChar

    return $targetFullPath.StartsWith($localPrefix, [System.StringComparison]::OrdinalIgnoreCase)
}

function Assert-BenchmarkLocalPath {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$RepositoryRoot,

        [Parameter(Mandatory)]
        [string]$Path
    )

    if (-not (Test-BenchmarkLocalPath -RepositoryRoot $RepositoryRoot -Path $Path)) {
        throw "Benchmark output must be a child of the repository .local directory: $Path"
    }
}

function Find-ExecutableFile {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][AllowEmptyCollection()][string[]]$Roots,
        [Parameter(Mandatory)][string[]]$Names
    )

    foreach ($root in $Roots) {
        if ([string]::IsNullOrWhiteSpace($root) -or -not (Test-Path -LiteralPath $root -PathType Container)) {
            continue
        }
        foreach ($name in $Names) {
            $directPath = Join-Path $root $name
            if (Test-Path -LiteralPath $directPath -PathType Leaf) {
                return [System.IO.Path]::GetFullPath($directPath)
            }
            $match = Get-ChildItem -LiteralPath $root -Recurse -File -Filter $name -ErrorAction SilentlyContinue | Select-Object -First 1
            if ($null -ne $match) {
                return $match.FullName
            }
        }
    }
    return $null
}

function New-BenchmarkRunManifest {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][ValidateSet('coastal-village-explorer-v0.1', 'dungeon-escape-v0.1', 'arena-bot-v0.1')][string]$BenchmarkId,
        [Parameter(Mandatory)][string]$RunId,
        [Parameter(Mandatory)][ValidateSet('epic-open-ecosystem', 'seele-agent-system')][string]$ConfigurationId,
        [Parameter(Mandatory)][string]$AgentHarness,
        [Parameter(Mandatory)][string]$Model,
        [Parameter(Mandatory)][string]$Reasoning,
        [Parameter(Mandatory)][string]$PromptSha256,
        [Parameter(Mandatory)][string]$RepositoryCommit,
        [Parameter(Mandatory)][int]$WallClockMinutes,
        [Parameter(Mandatory)][decimal]$MaxApiCostUsd,
        [AllowNull()][string]$SkillCommit = $null,
        [AllowNull()][string]$SystemVersion = $null,
        [AllowEmptyCollection()][object[]]$SkillFiles = @(),
        [AllowNull()][string]$EpicUpstreamCommit = $null
    )

    if ($RunId -notmatch '^[a-z0-9][a-z0-9._-]{2,127}$') {
        throw 'RunId must be 3-128 lowercase letters, digits, dots, underscores, or hyphens and must start with a letter or digit.'
    }
    if ($PromptSha256 -notmatch '^[a-fA-F0-9]{64}$') {
        throw 'PromptSha256 must contain exactly 64 hexadecimal characters.'
    }
    if ($RepositoryCommit -notmatch '^[a-fA-F0-9]{40}$') {
        throw 'RepositoryCommit must contain exactly 40 hexadecimal characters.'
    }
    if ($ConfigurationId -eq 'epic-open-ecosystem' -and [string]::IsNullOrWhiteSpace($SkillCommit)) {
        throw 'SkillCommit is required for epic-open-ecosystem runs.'
    }
    if ($ConfigurationId -eq 'epic-open-ecosystem' -and $SkillCommit -notmatch '^[a-fA-F0-9]{40}$') {
        throw 'SkillCommit must be a full 40-character Git commit for epic-open-ecosystem runs.'
    }
    if ($ConfigurationId -eq 'seele-agent-system' -and [string]::IsNullOrWhiteSpace($SystemVersion)) {
        throw 'SystemVersion is required for seele-agent-system runs.'
    }
    if ($ConfigurationId -ne 'epic-open-ecosystem' -and @($SkillFiles).Count -ne 0) {
        throw 'SkillFiles are permitted only for epic-open-ecosystem runs.'
    }
    if ($WallClockMinutes -le 0 -or $MaxApiCostUsd -lt 0) {
        throw 'Run budgets must use a positive wall-clock limit and a non-negative API cost limit.'
    }

    [ordered]@{
        schema_version = 1
        benchmark_id = $BenchmarkId
        run_id = $RunId
        configuration_id = $ConfigurationId
        agent_harness = $AgentHarness
        model = $Model
        reasoning = $Reasoning
        prompt_sha256 = $PromptSha256.ToLowerInvariant()
        skill_commit = if ([string]::IsNullOrWhiteSpace($SkillCommit)) { $null } else { $SkillCommit.ToLowerInvariant() }
        epic_upstream_commit = if ([string]::IsNullOrWhiteSpace($EpicUpstreamCommit)) { $null } else { $EpicUpstreamCommit.ToLowerInvariant() }
        skill_files = @($SkillFiles)
        system_version = if ([string]::IsNullOrWhiteSpace($SystemVersion)) { $null } else { $SystemVersion }
        evidence_policy = if ($ConfigurationId -eq 'seele-agent-system') { 'sanitised-private-system' } else { 'full-public' }
        repository_commit = $RepositoryCommit.ToLowerInvariant()
        wall_clock_minutes = $WallClockMinutes
        max_api_cost_usd = $MaxApiCostUsd
        manual_project_edits = 0
        infrastructure_interventions = 0
        status = 'created'
        created_at_utc = [DateTime]::UtcNow.ToString('o')
    } | ForEach-Object { [pscustomobject]$_ }
}

function ConvertFrom-McpResponseBody {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Body
    )

    $trimmed = $Body.Trim()
    if ($trimmed.StartsWith('{')) {
        return $trimmed | ConvertFrom-Json
    }

    foreach ($line in ($Body -split "`r?`n")) {
        if ($line.StartsWith('data:', [System.StringComparison]::OrdinalIgnoreCase)) {
            $payload = $line.Substring(5).Trim()
            if ($payload.StartsWith('{')) {
                return $payload | ConvertFrom-Json
            }
        }
    }

    throw 'The MCP response did not contain a JSON or SSE JSON-RPC payload.'
}

function Get-McpToolsetNames {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [psobject]$ToolCallResult
    )

    if ($ToolCallResult.PSObject.Properties.Name -contains 'error' -and $null -ne $ToolCallResult.error) {
        throw "MCP list_toolsets call failed: $($ToolCallResult.error | ConvertTo-Json -Compress)"
    }
    if ($null -eq $ToolCallResult.result) {
        throw 'MCP list_toolsets response is missing its result.'
    }
    $content = @($ToolCallResult.result.content)
    $errorText = @($content | Where-Object type -eq 'text' | ForEach-Object text) -join "`n"
    if ($ToolCallResult.result.PSObject.Properties.Name -contains 'isError' -and $ToolCallResult.result.isError -eq $true) {
        throw "MCP list_toolsets call failed: $errorText"
    }

    $names = @(@(
        foreach ($line in ($errorText -split "`r?`n")) {
            if ($line.Trim() -match '^-\s+([A-Za-z0-9_]+(?:\.[A-Za-z0-9_]+)+):') {
                $matches[1].Trim()
            }
        }
    ) | Sort-Object -Unique)
    if ($names.Count -eq 0) {
        throw 'MCP list_toolsets returned an empty or malformed toolset catalog.'
    }
    return $names
}

function New-BenchmarkPromptText {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$RunInstructions,
        [Parameter(Mandatory)][string]$TaskContract
    )

    $instructions = $RunInstructions.Replace("`r`n", "`n").Trim()
    $task = $TaskContract.Replace("`r`n", "`n").Trim()
    if ([string]::IsNullOrWhiteSpace($instructions) -or [string]::IsNullOrWhiteSpace($task)) {
        throw 'Benchmark prompt sources must not be empty.'
    }
    return "$instructions`n`n---`n`n$task`n"
}

Export-ModuleMember -Function @(
    'Get-BenchmarkPluginReferences',
    'Get-EpicOpenEcosystemPluginReferences',
    'New-BenchmarkProjectDescriptor',
    'Test-BenchmarkLocalPath',
    'Assert-BenchmarkLocalPath',
    'Find-ExecutableFile',
    'New-BenchmarkRunManifest',
    'ConvertFrom-McpResponseBody',
    'Get-McpToolsetNames',
    'New-BenchmarkPromptText'
)
