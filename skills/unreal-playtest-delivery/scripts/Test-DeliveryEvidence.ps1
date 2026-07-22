[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$Path,

    [switch]$Json
)

$ErrorActionPreference = 'Stop'
$requiredGates = @(
    'compile',
    'pie_player_path',
    'save_reopen',
    'package',
    'launch',
    'packaged_smoke'
)
$allowedStatuses = @('PASS', 'FAILED', 'BLOCKED', 'UNVERIFIED')
$errors = [System.Collections.Generic.List[string]]::new()

if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
    $errors.Add("Delivery evidence file does not exist: $Path")
}
else {
    try {
        $document = Get-Content -Raw -LiteralPath $Path | ConvertFrom-Json
    }
    catch {
        $errors.Add("Delivery evidence is invalid JSON: $($_.Exception.Message)")
    }
}

if ($null -ne $document) {
    if ($document.schema_version -ne 1) {
        $errors.Add('schema_version must equal 1.')
    }
    if ($document.completion_claimed -isnot [bool]) {
        $errors.Add('completion_claimed must be a JSON boolean.')
    }
    if ($null -eq $document.gates) {
        $errors.Add('gates must be an object containing the six delivery gates.')
    }
    else {
        $actualGates = @($document.gates.PSObject.Properties.Name | Sort-Object)
        if (($actualGates -join '|') -ne (($requiredGates | Sort-Object) -join '|')) {
            $errors.Add('gates must contain exactly compile, pie_player_path, save_reopen, package, launch, and packaged_smoke.')
        }
        foreach ($gate in $requiredGates) {
            $status = $document.gates.$gate
            if ($status -notin $allowedStatuses) {
                $errors.Add("Gate '$gate' must be PASS, FAILED, BLOCKED, or UNVERIFIED.")
            }
            elseif ($document.completion_claimed -eq $true -and $status -ne 'PASS') {
                $errors.Add("Completion is claimed but gate '$gate' is $status.")
            }
        }
    }
    if ($null -ne $document.evidence) {
        foreach ($item in @($document.evidence)) {
            if ([string]::IsNullOrWhiteSpace([string]$item.gate) -or $item.gate -notin $requiredGates) {
                $errors.Add('Every evidence item must name one of the six delivery gates.')
            }
            if ([string]::IsNullOrWhiteSpace([string]$item.path)) {
                $errors.Add('Every evidence item must provide a non-empty path.')
            }
        }
    }
}

$report = [ordered]@{
    schema_version = 1
    passed = $errors.Count -eq 0
    completion_claimed = if ($null -ne $document) { $document.completion_claimed } else { $false }
    gates = if ($null -ne $document) { $document.gates } else { $null }
    errors = @($errors)
}

if ($Json) {
    $report | ConvertTo-Json -Depth 6
}
elseif ($report.passed) {
    Write-Output 'Delivery evidence: PASS'
}
else {
    foreach ($message in $errors) {
        Write-Error $message
    }
}

if (-not $report.passed) {
    exit 1
}
