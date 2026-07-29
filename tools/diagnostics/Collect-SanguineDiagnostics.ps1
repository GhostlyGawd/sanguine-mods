[CmdletBinding()]
param(
    [string] $GameRoot,
    [string] $OutputDirectory,
    [switch] $NonInteractive
)

$ErrorActionPreference = "Stop"

Import-Module (Join-Path $PSScriptRoot "SanguineDiagnostics.psm1") -Force

try {
    $result = Invoke-SanguineDiagnosticCollection `
        -GameRoot $GameRoot `
        -OutputDirectory $OutputDirectory `
        -NonInteractive:$NonInteractive
    if ($null -eq $result) {
        exit 0
    }
}
catch {
    Write-Error $_.Exception.Message
    exit 1
}
