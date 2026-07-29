Set-StrictMode -Version Latest

$script:ReportSchemaVersion = 1
$script:HelperVersion = "0.1.0"
$script:ModVersion = "0.1.0-mvp"
$script:MaximumInputBytes = 1MB
$script:MaximumExcerptLines = 512
$script:RelevantPattern = "(?i)Sanguine Adaptation|SanguineAdaptation|sanguine_adaptation"

function Test-SanguineReparsePoint {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Path
    )

    if (-not (Test-Path -LiteralPath $Path)) {
        return $false
    }

    $item = Get-Item -LiteralPath $Path -Force
    return [bool]($item.Attributes -band [IO.FileAttributes]::ReparsePoint)
}

function Assert-SanguineSafeInputPath {
    param(
        [Parameter(Mandatory = $true)]
        [string] $GameRoot,

        [Parameter(Mandatory = $true)]
        [string] $Path
    )

    $root = [IO.Path]::GetFullPath($GameRoot).TrimEnd('\', '/')
    $candidate = [IO.Path]::GetFullPath($Path)
    $prefix = $root + [IO.Path]::DirectorySeparatorChar

    if (-not $candidate.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Diagnostic input is outside the selected game root."
    }

    if (Test-SanguineReparsePoint -Path $root) {
        throw "The selected game root is a filesystem reparse point."
    }

    $relative = $candidate.Substring($prefix.Length)
    $current = $root
    foreach ($segment in $relative.Split([IO.Path]::DirectorySeparatorChar)) {
        if ([string]::IsNullOrWhiteSpace($segment)) {
            continue
        }

        $current = Join-Path $current $segment
        if ((Test-Path -LiteralPath $current) -and (Test-SanguineReparsePoint -Path $current)) {
            throw "Diagnostic input contains a filesystem reparse point."
        }
    }
}

function Resolve-SanguineGameRoot {
    param(
        [AllowNull()]
        [string] $GameRoot
    )

    $candidates = New-Object Collections.Generic.List[string]
    if (-not [string]::IsNullOrWhiteSpace($GameRoot)) {
        $candidates.Add($GameRoot)
    }
    else {
        $candidates.Add((Get-Location).Path)
        $candidates.Add($PSScriptRoot)
    }

    foreach ($candidate in $candidates) {
        try {
            $resolved = [IO.Path]::GetFullPath($candidate).TrimEnd('\', '/')
        }
        catch {
            continue
        }

        $executable = Join-Path $resolved "bin\x64\Cyberpunk2077.exe"
        if (Test-Path -LiteralPath $executable -PathType Leaf) {
            Assert-SanguineSafeInputPath -GameRoot $resolved -Path $executable
            return $resolved
        }
    }

    throw "Cyberpunk 2077 was not found. Run the helper with -GameRoot <path>."
}

function Read-SanguineBoundedText {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Path
    )

    $stream = $null
    $reader = $null
    try {
        $stream = [IO.File]::Open(
            $Path,
            [IO.FileMode]::Open,
            [IO.FileAccess]::Read,
            [IO.FileShare]::ReadWrite
        )
        $start = [Math]::Max(0, $stream.Length - $script:MaximumInputBytes)
        [void]$stream.Seek($start, [IO.SeekOrigin]::Begin)
        $reader = New-Object IO.StreamReader($stream, [Text.Encoding]::UTF8, $true)
        if ($start -gt 0) {
            [void]$reader.ReadLine()
        }

        return [pscustomobject]@{
            Text = $reader.ReadToEnd()
            Truncated = ($start -gt 0)
        }
    }
    finally {
        if ($null -ne $reader) {
            $reader.Dispose()
        }
        elseif ($null -ne $stream) {
            $stream.Dispose()
        }
    }
}

function Protect-SanguineText {
    param(
        [AllowEmptyString()]
        [string] $Text
    )

    $result = $Text
    if (-not [string]::IsNullOrWhiteSpace($env:USERPROFILE)) {
        $result = [regex]::Replace(
            $result,
            [regex]::Escape($env:USERPROFILE),
            "[REDACTED_USER_PROFILE]",
            [Text.RegularExpressions.RegexOptions]::IgnoreCase
        )
    }

    $result = [regex]::Replace($result, '(?i)"[A-Z]:\\[^"\r\n]+"', '"[REDACTED_PATH]"')
    $result = [regex]::Replace($result, "(?i)'[A-Z]:\\[^'\r\n]+'", "'[REDACTED_PATH]'")
    $result = [regex]::Replace($result, '(?i)\b[A-Z]:\\[^\s,;)\]]+', '[REDACTED_PATH]')
    $result = [regex]::Replace($result, '(?i)\\\\[^\\\s]+\\[^\s,;)\]]+', '[REDACTED_UNC_PATH]')
    $result = [regex]::Replace(
        $result,
        '(?i)\b[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}\b',
        '[REDACTED_EMAIL]'
    )
    $result = [regex]::Replace(
        $result,
        '\b(?:(?:25[0-5]|2[0-4]\d|1?\d?\d)\.){3}(?:25[0-5]|2[0-4]\d|1?\d?\d)\b',
        '[REDACTED_IP]'
    )
    $result = [regex]::Replace(
        $result,
        '(?i)\b(?:[A-F0-9]{1,4}:){2,}[A-F0-9]{0,4}\b',
        '[REDACTED_IP]'
    )
    $result = [regex]::Replace(
        $result,
        '(?i)\b(authorization|token|secret|password|api[_-]?key)\s*[:=]\s*\S+',
        '$1=[REDACTED]'
    )
    return $result
}

function Get-SanguineSanitizedExcerpt {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Text,

        [int] $ContextLines = 2
    )

    $lines = [regex]::Split($Text, "\r?\n")
    $indexes = New-Object Collections.Generic.SortedSet[int]
    $matchCount = 0

    for ($index = 0; $index -lt $lines.Count; $index++) {
        if ($lines[$index] -notmatch $script:RelevantPattern) {
            continue
        }

        $matchCount += 1
        $first = [Math]::Max(0, $index - $ContextLines)
        $last = [Math]::Min($lines.Count - 1, $index + $ContextLines)
        for ($contextIndex = $first; $contextIndex -le $last; $contextIndex++) {
            [void]$indexes.Add($contextIndex)
        }
    }

    $selected = New-Object Collections.Generic.List[string]
    foreach ($index in $indexes) {
        if ($selected.Count -ge $script:MaximumExcerptLines) {
            break
        }
        $selected.Add((Protect-SanguineText -Text $lines[$index]))
    }

    return [pscustomobject]@{
        Lines = $selected.ToArray()
        MatchedLineCount = $matchCount
        ExcerptTruncated = ($indexes.Count -gt $script:MaximumExcerptLines)
    }
}

function Get-SanguineVersionFromText {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Text,

        [Parameter(Mandatory = $true)]
        [string] $ProductPattern
    )

    $match = [regex]::Match(
        $Text,
        "(?im)(?:$ProductPattern)[^\r\n]*?\b(v?\d+\.\d+(?:\.\d+)?)\b"
    )
    if ($match.Success) {
        return $match.Groups[1].Value.TrimStart('v')
    }
    return $null
}

function Get-SanguineLogResult {
    param(
        [Parameter(Mandatory = $true)]
        [string] $GameRoot,

        [Parameter(Mandatory = $true)]
        [string] $RelativePath,

        [Parameter(Mandatory = $true)]
        [string] $VersionPattern
    )

    $path = Join-Path $GameRoot $RelativePath
    Assert-SanguineSafeInputPath -GameRoot $GameRoot -Path $path
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        return [pscustomobject]@{
            Status = "missing"
            Lines = @()
            MatchedLineCount = 0
            InputTruncated = $false
            ExcerptTruncated = $false
            Version = $null
        }
    }

    $bounded = Read-SanguineBoundedText -Path $path
    $excerpt = Get-SanguineSanitizedExcerpt -Text $bounded.Text
    return [pscustomobject]@{
        Status = "available"
        Lines = $excerpt.Lines
        MatchedLineCount = $excerpt.MatchedLineCount
        InputTruncated = $bounded.Truncated
        ExcerptTruncated = $excerpt.ExcerptTruncated
        Version = Get-SanguineVersionFromText -Text $bounded.Text -ProductPattern $VersionPattern
    }
}

function Write-SanguineUtf8File {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Path,

        [AllowEmptyString()]
        [string] $Text
    )

    $encoding = New-Object Text.UTF8Encoding($false)
    [IO.File]::WriteAllText($Path, $Text, $encoding)
}

function Invoke-SanguineDiagnosticCollection {
    [CmdletBinding()]
    param(
        [AllowNull()]
        [string] $GameRoot,

        [AllowNull()]
        [string] $OutputDirectory,

        [switch] $NonInteractive,

        [scriptblock] $ConfirmationHandler
    )

    $resolvedRoot = Resolve-SanguineGameRoot -GameRoot $GameRoot
    $redscript = Get-SanguineLogResult `
        -GameRoot $resolvedRoot `
        -RelativePath "r6\logs\redscript_rCURRENT.log" `
        -VersionPattern "redscript"
    $cet = Get-SanguineLogResult `
        -GameRoot $resolvedRoot `
        -RelativePath "bin\x64\plugins\cyber_engine_tweaks\cyber_engine_tweaks.log" `
        -VersionPattern "Cyber Engine Tweaks|CET"

    Write-Host "Sanguine diagnostic preview"
    Write-Host "  Redscript log: $($redscript.Status), $($redscript.MatchedLineCount) matching lines"
    Write-Host "  CET log:       $($cet.Status), $($cet.MatchedLineCount) matching lines"
    Write-Host "  Network upload: disabled"

    $confirmed = $NonInteractive.IsPresent
    if (-not $confirmed) {
        if ($null -ne $ConfirmationHandler) {
            $confirmed = [bool](& $ConfirmationHandler)
        }
        else {
            $answer = Read-Host "Create this local sanitized report? [y/N]"
            $confirmed = ($answer -match '^(?i)y(?:es)?$')
        }
    }

    if (-not $confirmed) {
        Write-Host "Diagnostic report cancelled. No report was created."
        return $null
    }

    if ([string]::IsNullOrWhiteSpace($OutputDirectory)) {
        $OutputDirectory = [Environment]::GetFolderPath("Desktop")
        if ([string]::IsNullOrWhiteSpace($OutputDirectory)) {
            $OutputDirectory = [IO.Path]::GetTempPath()
        }
        $OutputDirectory = Join-Path $OutputDirectory "SanguineDiagnostics"
    }

    $resolvedOutput = [IO.Path]::GetFullPath($OutputDirectory).TrimEnd('\', '/')
    $rootPrefix = $resolvedRoot.TrimEnd('\', '/') + [IO.Path]::DirectorySeparatorChar
    if (
        $resolvedOutput.Equals($resolvedRoot, [StringComparison]::OrdinalIgnoreCase) -or
        $resolvedOutput.StartsWith($rootPrefix, [StringComparison]::OrdinalIgnoreCase)
    ) {
        throw "The report output directory must be outside the game installation."
    }
    if ((Test-Path -LiteralPath $resolvedOutput) -and (Test-SanguineReparsePoint -Path $resolvedOutput)) {
        throw "The report output directory must not be a filesystem reparse point."
    }

    [void](New-Item -ItemType Directory -Path $resolvedOutput -Force)
    $reportId = [guid]::NewGuid().ToString("N")
    $createdAt = [DateTime]::UtcNow.ToString("o")
    $temporaryDirectory = Join-Path $resolvedOutput ".sanguine-diagnostics-$reportId.tmp"
    $archivePath = Join-Path $resolvedOutput (
        "SanguineDiagnostics-{0}-{1}.zip" -f
        ([DateTime]::UtcNow.ToString("yyyyMMddTHHmmssZ")),
        $reportId.Substring(0, 8)
    )

    try {
        [void](New-Item -ItemType Directory -Path $temporaryDirectory)
        $temporaryArchive = Join-Path $temporaryDirectory "__report.zip"

        $gameVersion = $null
        try {
            $executable = Get-Item -LiteralPath (
                Join-Path $resolvedRoot "bin\x64\Cyberpunk2077.exe"
            )
            $gameVersion = $executable.VersionInfo.ProductVersion
        }
        catch {
            $gameVersion = $null
        }

        $report = [ordered]@{
            reportSchemaVersion = $script:ReportSchemaVersion
            helperVersion = $script:HelperVersion
            modVersion = $script:ModVersion
            reportId = $reportId
            createdAtUtc = $createdAt
            gameVersion = $gameVersion
            redscriptVersion = $redscript.Version
            cetVersion = $cet.Version
            redscript = [ordered]@{
                status = $redscript.Status
                matchedLineCount = $redscript.MatchedLineCount
                inputTruncated = $redscript.InputTruncated
                excerptTruncated = $redscript.ExcerptTruncated
            }
            cet = [ordered]@{
                status = $cet.Status
                matchedLineCount = $cet.MatchedLineCount
                inputTruncated = $cet.InputTruncated
                excerptTruncated = $cet.ExcerptTruncated
            }
            networkUpload = $false
        }

        Write-SanguineUtf8File `
            -Path (Join-Path $temporaryDirectory "report.json") `
            -Text ($report | ConvertTo-Json -Depth 5)
        Write-SanguineUtf8File `
            -Path (Join-Path $temporaryDirectory "redscript.txt") `
            -Text ($redscript.Lines -join [Environment]::NewLine)
        Write-SanguineUtf8File `
            -Path (Join-Path $temporaryDirectory "cet.txt") `
            -Text ($cet.Lines -join [Environment]::NewLine)

        Compress-Archive `
            -LiteralPath (
                (Join-Path $temporaryDirectory "report.json"),
                (Join-Path $temporaryDirectory "redscript.txt"),
                (Join-Path $temporaryDirectory "cet.txt")
            ) `
            -DestinationPath $temporaryArchive `
            -CompressionLevel Optimal
        Move-Item -LiteralPath $temporaryArchive -Destination $archivePath
    }
    finally {
        if (Test-Path -LiteralPath $temporaryDirectory) {
            Remove-Item -LiteralPath $temporaryDirectory -Recurse -Force
        }
    }

    Write-Host "Created sanitized report: $archivePath"
    Write-Host "Review the three files in the ZIP before sharing it."
    return $archivePath
}

Export-ModuleMember -Function Invoke-SanguineDiagnosticCollection
