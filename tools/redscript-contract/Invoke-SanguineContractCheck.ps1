[CmdletBinding()]
param(
    [switch]$Prepare,

    [string]$ToolDirectory,

    [string]$GameBundle,

    [ValidateRange(1, 300)]
    [int]$TimeoutSeconds = 30
)

$ErrorActionPreference = 'Stop'
$repositoryRoot = (
    Resolve-Path (Join-Path $PSScriptRoot '..\..')
).ProviderPath
$scriptPath = Join-Path $repositoryRoot 'scripts\check_redscript_contract.py'

if ([string]::IsNullOrWhiteSpace($ToolDirectory)) {
    $ToolDirectory = Join-Path $repositoryRoot '.tools\redscript-contract'
}

$python = Get-Command 'python' -ErrorAction SilentlyContinue
if ($null -eq $python) {
    throw 'Python 3 was not found on PATH.'
}

$arguments = @(
    $scriptPath,
    '--tool-directory',
    $ToolDirectory,
    '--timeout-seconds',
    $TimeoutSeconds
)

if ($Prepare) {
    $arguments += '--prepare'
}

if (-not [string]::IsNullOrWhiteSpace($GameBundle)) {
    $arguments += @('--game-bundle', $GameBundle)
}

& $python.Source @arguments
exit $LASTEXITCODE
