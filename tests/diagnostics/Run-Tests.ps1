Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$repositoryRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot "..\.."))
$modulePath = Join-Path $repositoryRoot "tools\diagnostics\SanguineDiagnostics.psm1"
$entryPath = Join-Path $repositoryRoot "tools\diagnostics\Collect-SanguineDiagnostics.ps1"
$testRoot = Join-Path ([IO.Path]::GetTempPath()) (
    "sanguine-diagnostics-tests-" + [guid]::NewGuid().ToString("N")
)
$assertionCount = 0

function Assert-True {
    param(
        [bool] $Condition,
        [string] $Message
    )
    $script:assertionCount += 1
    if (-not $Condition) {
        throw "Assertion failed: $Message"
    }
}

function Assert-Contains {
    param(
        [string] $Text,
        [string] $Expected,
        [string] $Message
    )
    Assert-True -Condition $Text.Contains($Expected) -Message $Message
}

function Assert-NotContains {
    param(
        [string] $Text,
        [string] $Unexpected,
        [string] $Message
    )
    Assert-True -Condition (-not $Text.Contains($Unexpected)) -Message $Message
}

function New-SyntheticGameRoot {
    param(
        [string] $Name
    )

    $root = Join-Path $testRoot $Name
    [void](New-Item -ItemType Directory -Path (
        Join-Path $root "bin\x64\plugins\cyber_engine_tweaks"
    ) -Force)
    [void](New-Item -ItemType Directory -Path (Join-Path $root "r6\logs") -Force)
    [IO.File]::WriteAllBytes(
        (Join-Path $root "bin\x64\Cyberpunk2077.exe"),
        [byte[]]@()
    )
    return $root
}

function Expand-DiagnosticReport {
    param(
        [string] $ArchivePath,
        [string] $Name
    )

    $destination = Join-Path $testRoot $Name
    Expand-Archive -LiteralPath $ArchivePath -DestinationPath $destination
    return $destination
}

try {
    [void](New-Item -ItemType Directory -Path $testRoot)
    Import-Module $modulePath -Force

    $gameRoot = New-SyntheticGameRoot -Name "game-complete"
    $redscriptPath = Join-Path $gameRoot "r6\logs\redscript_rCURRENT.log"
    $cetPath = Join-Path $gameRoot (
        "bin\x64\plugins\cyber_engine_tweaks\cyber_engine_tweaks.log"
    )
    $redscriptFixture = @"
redscript v0.5.31 initialized
unrelated preface



[SanguineAdaptation] compile error in C:\Users\Alice\Games\Cyberpunk\r6\scripts\Sanguine.reds token=super-secret
contact alice@example.com from 203.0.113.42
context after match



[OtherMod] unrelated failure must not be included
"@
    $cetFixture = @"
Cyber Engine Tweaks v1.37.0 initialized



[Sanguine Adaptation] runtime warning at \\server\private\report.txt api_key=private-value
IPv6 2001:db8:85a3::8a2e:370:7334
"@
    [IO.File]::WriteAllText($redscriptPath, $redscriptFixture)
    [IO.File]::WriteAllText($cetPath, $cetFixture)
    $redscriptHashBefore = (Get-FileHash -LiteralPath $redscriptPath -Algorithm SHA256).Hash
    $cetHashBefore = (Get-FileHash -LiteralPath $cetPath -Algorithm SHA256).Hash

    $output = Join-Path $testRoot "output-complete"
    $archive = Invoke-SanguineDiagnosticCollection `
        -GameRoot $gameRoot `
        -OutputDirectory $output `
        -NonInteractive
    Assert-True -Condition (Test-Path -LiteralPath $archive -PathType Leaf) `
        -Message "the complete fixture produces a report"

    $expanded = Expand-DiagnosticReport -ArchivePath $archive -Name "expanded-complete"
    $archiveFiles = @(
        Get-ChildItem -LiteralPath $expanded -File |
            ForEach-Object { $_.Name } |
            Sort-Object
    )
    Assert-True -Condition (
        ($archiveFiles -join ",") -eq "cet.txt,redscript.txt,report.json"
    ) -Message "the report contains exactly the three allowed files"

    $redscriptText = Get-Content -LiteralPath (
        Join-Path $expanded "redscript.txt"
    ) -Raw
    $cetText = Get-Content -LiteralPath (Join-Path $expanded "cet.txt") -Raw
    $combinedText = $redscriptText + $cetText
    Assert-Contains -Text $redscriptText -Expected "[SanguineAdaptation]" `
        -Message "Sanguine Redscript entries are retained"
    Assert-Contains -Text $cetText -Expected "[Sanguine Adaptation]" `
        -Message "Sanguine CET entries are retained"
    Assert-NotContains -Text $combinedText -Unexpected "[OtherMod]" `
        -Message "unrelated mod entries are excluded"
    foreach ($privateValue in @(
        "Alice",
        "alice@example.com",
        "203.0.113.42",
        "2001:db8:85a3::8a2e:370:7334",
        "super-secret",
        "private-value",
        "\\server\private\report.txt"
    )) {
        Assert-NotContains -Text $combinedText -Unexpected $privateValue `
            -Message "private value '$privateValue' is redacted"
    }
    foreach ($marker in @(
        "[REDACTED_PATH]",
        "[REDACTED_EMAIL]",
        "[REDACTED_IP]",
        "[REDACTED_UNC_PATH]",
        "[REDACTED]"
    )) {
        Assert-Contains -Text $combinedText -Expected $marker `
            -Message "redaction marker '$marker' is present"
    }

    $report = Get-Content -LiteralPath (Join-Path $expanded "report.json") -Raw |
        ConvertFrom-Json
    Assert-True -Condition ($report.reportSchemaVersion -eq 1) `
        -Message "the report schema version is recorded"
    Assert-True -Condition ($report.networkUpload -eq $false) `
        -Message "the report records that upload is disabled"
    Assert-True -Condition ($report.redscriptVersion -eq "0.5.31") `
        -Message "the Redscript version is detected"
    Assert-True -Condition ($report.cetVersion -eq "1.37.0") `
        -Message "the CET version is detected"
    Assert-True -Condition (
        (Get-FileHash -LiteralPath $redscriptPath -Algorithm SHA256).Hash -eq
        $redscriptHashBefore
    ) -Message "the Redscript source log is unchanged"
    Assert-True -Condition (
        (Get-FileHash -LiteralPath $cetPath -Algorithm SHA256).Hash -eq
        $cetHashBefore
    ) -Message "the CET source log is unchanged"

    $entryOutput = Join-Path $testRoot "output-entry"
    & powershell.exe `
        -NoProfile `
        -ExecutionPolicy Bypass `
        -File $entryPath `
        -GameRoot $gameRoot `
        -OutputDirectory $entryOutput `
        -NonInteractive
    Assert-True -Condition ($LASTEXITCODE -eq 0) `
        -Message "the packaged entry-point command succeeds"
    Assert-True -Condition (
        @(Get-ChildItem -LiteralPath $entryOutput -Filter "*.zip").Count -eq 1
    ) -Message "the entry point creates one local report"

    $gameOutputRejected = $false
    try {
        Invoke-SanguineDiagnosticCollection `
            -GameRoot $gameRoot `
            -OutputDirectory (Join-Path $gameRoot "diagnostic-output") `
            -NonInteractive
    }
    catch {
        $gameOutputRejected = $_.Exception.Message -match "outside the game"
    }
    Assert-True -Condition $gameOutputRejected `
        -Message "report output inside the game installation is rejected"

    $missingRoot = New-SyntheticGameRoot -Name "game-missing-logs"
    $missingArchive = Invoke-SanguineDiagnosticCollection `
        -GameRoot $missingRoot `
        -OutputDirectory (Join-Path $testRoot "output-missing") `
        -NonInteractive
    $missingExpanded = Expand-DiagnosticReport `
        -ArchivePath $missingArchive `
        -Name "expanded-missing"
    $missingReport = Get-Content -LiteralPath (
        Join-Path $missingExpanded "report.json"
    ) -Raw | ConvertFrom-Json
    Assert-True -Condition ($missingReport.redscript.status -eq "missing") `
        -Message "a missing Redscript log is recorded"
    Assert-True -Condition ($missingReport.cet.status -eq "missing") `
        -Message "a missing CET log is recorded"

    $cancelRoot = New-SyntheticGameRoot -Name "game-cancel"
    $cancelOutput = Join-Path $testRoot "output-cancel"
    $cancelResult = Invoke-SanguineDiagnosticCollection `
        -GameRoot $cancelRoot `
        -OutputDirectory $cancelOutput `
        -ConfirmationHandler { return $false }
    Assert-True -Condition ($null -eq $cancelResult) `
        -Message "declined confirmation returns no report"
    Assert-True -Condition (
        -not (Test-Path -LiteralPath $cancelOutput)
    ) -Message "declined confirmation creates no output directory"

    $boundedRoot = New-SyntheticGameRoot -Name "game-bounded"
    $boundedRedscript = Join-Path $boundedRoot "r6\logs\redscript_rCURRENT.log"
    $boundedCet = Join-Path $boundedRoot (
        "bin\x64\plugins\cyber_engine_tweaks\cyber_engine_tweaks.log"
    )
    [IO.File]::WriteAllText(
        $boundedRedscript,
        (("x" * (1MB + 2048)) + "`n[SanguineAdaptation] retained tail")
    )
    [IO.File]::WriteAllBytes(
        $boundedCet,
        [byte[]](0xff, 0xfe, 0x00, 0x01, 0x02, 0x03)
    )
    $boundedArchive = Invoke-SanguineDiagnosticCollection `
        -GameRoot $boundedRoot `
        -OutputDirectory (Join-Path $testRoot "output-bounded") `
        -NonInteractive
    $boundedExpanded = Expand-DiagnosticReport `
        -ArchivePath $boundedArchive `
        -Name "expanded-bounded"
    $boundedReport = Get-Content -LiteralPath (
        Join-Path $boundedExpanded "report.json"
    ) -Raw | ConvertFrom-Json
    $boundedText = Get-Content -LiteralPath (
        Join-Path $boundedExpanded "redscript.txt"
    ) -Raw
    Assert-True -Condition ($boundedReport.redscript.inputTruncated -eq $true) `
        -Message "oversized input is bounded"
    Assert-Contains -Text $boundedText -Expected "retained tail" `
        -Message "the relevant end of an oversized log is retained"

    $reparseRoot = New-SyntheticGameRoot -Name "game-reparse"
    $outsideLogs = Join-Path $testRoot "outside-logs"
    [void](New-Item -ItemType Directory -Path $outsideLogs)
    [IO.File]::WriteAllText(
        (Join-Path $outsideLogs "redscript_rCURRENT.log"),
        "[SanguineAdaptation] must not be read"
    )
    Remove-Item -LiteralPath (Join-Path $reparseRoot "r6\logs") -Recurse
    [void](New-Item `
        -ItemType Junction `
        -Path (Join-Path $reparseRoot "r6\logs") `
        -Target $outsideLogs)
    $reparseRejected = $false
    try {
        Invoke-SanguineDiagnosticCollection `
            -GameRoot $reparseRoot `
            -OutputDirectory (Join-Path $testRoot "output-reparse") `
            -NonInteractive
    }
    catch {
        $reparseRejected = $_.Exception.Message -match "reparse point"
    }
    Assert-True -Condition $reparseRejected `
        -Message "reparse-point input is rejected"

    $source = (
        (Get-Content -LiteralPath $modulePath -Raw) +
        (Get-Content -LiteralPath $entryPath -Raw)
    )
    foreach ($forbiddenCapability in @(
        "Invoke-WebRequest",
        "Invoke-RestMethod",
        "System.Net",
        "HttpClient",
        "Start-Process",
        "Register-ScheduledTask",
        "New-ScheduledTask"
    )) {
        Assert-NotContains -Text $source -Unexpected $forbiddenCapability `
            -Message "forbidden capability '$forbiddenCapability' is absent"
    }

    Write-Host "PASS: $assertionCount diagnostic-helper assertions"
}
finally {
    if (Test-Path -LiteralPath $testRoot) {
        Remove-Item -LiteralPath $testRoot -Recurse -Force
    }
}
