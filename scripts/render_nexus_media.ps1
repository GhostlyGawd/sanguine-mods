param(
    [Parameter(Mandatory = $true)]
    [string]$RepositoryRoot,

    [Parameter(Mandatory = $true)]
    [string]$GeneratedImageRoot
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

Add-Type -AssemblyName System.Drawing

function Add-TextBlock {
    param(
        [Parameter(Mandatory = $true)]
        [System.Drawing.Graphics]$Graphics,

        [Parameter(Mandatory = $true)]
        [string]$Text,

        [Parameter(Mandatory = $true)]
        [float]$Size,

        [Parameter(Mandatory = $true)]
        [System.Drawing.RectangleF]$Bounds,

        [Parameter(Mandatory = $true)]
        [System.Drawing.Color]$Color,

        [System.Drawing.FontStyle]$Style = [System.Drawing.FontStyle]::Regular,

        [System.Drawing.StringAlignment]$Alignment = [System.Drawing.StringAlignment]::Near
    )

    $font = [System.Drawing.Font]::new(
        "Arial",
        $Size,
        $Style,
        [System.Drawing.GraphicsUnit]::Pixel
    )
    $brush = [System.Drawing.SolidBrush]::new($Color)
    $format = [System.Drawing.StringFormat]::new()
    $format.Alignment = $Alignment
    $format.LineAlignment = [System.Drawing.StringAlignment]::Near
    $format.Trimming = [System.Drawing.StringTrimming]::EllipsisWord

    try {
        $Graphics.DrawString($Text, $font, $brush, $Bounds, $format)
    }
    finally {
        $format.Dispose()
        $brush.Dispose()
        $font.Dispose()
    }
}

function Add-Panel {
    param(
        [Parameter(Mandatory = $true)]
        [System.Drawing.Graphics]$Graphics,

        [Parameter(Mandatory = $true)]
        [System.Drawing.RectangleF]$Bounds,

        [Parameter(Mandatory = $true)]
        [System.Drawing.Color]$Fill,

        [Parameter(Mandatory = $true)]
        [System.Drawing.Color]$Border
    )

    $fillBrush = [System.Drawing.SolidBrush]::new($Fill)
    $borderPen = [System.Drawing.Pen]::new($Border, 3)

    try {
        $Graphics.FillRectangle($fillBrush, $Bounds)
        $Graphics.DrawRectangle(
            $borderPen,
            $Bounds.X,
            $Bounds.Y,
            $Bounds.Width,
            $Bounds.Height
        )
    }
    finally {
        $borderPen.Dispose()
        $fillBrush.Dispose()
    }
}

function New-LaunchImage {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Background,

        [Parameter(Mandatory = $true)]
        [string]$Output,

        [Parameter(Mandatory = $true)]
        [scriptblock]$Draw
    )

    $source = [System.Drawing.Image]::FromFile($Background)
    $canvas = [System.Drawing.Bitmap]::new(1920, 1080)
    $graphics = [System.Drawing.Graphics]::FromImage($canvas)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $graphics.InterpolationMode =
        [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $graphics.TextRenderingHint =
        [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit

    try {
        $graphics.DrawImage($source, 0, 0, 1920, 1080)
        & $Draw $graphics
        $canvas.Save($Output, [System.Drawing.Imaging.ImageFormat]::Png)
    }
    finally {
        $graphics.Dispose()
        $canvas.Dispose()
        $source.Dispose()
    }
}

$assetRoot = Join-Path $RepositoryRoot "docs\assets\nexus"
New-Item -ItemType Directory -Path $assetRoot -Force | Out-Null

$white = [System.Drawing.Color]::FromArgb(255, 239, 242, 244)
$yellow = [System.Drawing.Color]::FromArgb(255, 246, 221, 94)
$cyan = [System.Drawing.Color]::FromArgb(255, 63, 224, 239)
$red = [System.Drawing.Color]::FromArgb(255, 244, 65, 75)
$muted = [System.Drawing.Color]::FromArgb(255, 174, 190, 195)
$panel = [System.Drawing.Color]::FromArgb(210, 4, 8, 12)

New-LaunchImage `
    -Background (Join-Path $GeneratedImageRoot "call_ne8vV6Ajz4yw6Giy3HWumNx5.png") `
    -Output (Join-Path $assetRoot "sanguine-adaptation-hero.png") `
    -Draw {
        param($graphics)
        Add-TextBlock $graphics "SANGUINE ADAPTATION" 104 `
            ([System.Drawing.RectangleF]::new(90, 55, 1740, 130)) $yellow `
            ([System.Drawing.FontStyle]::Bold) `
            ([System.Drawing.StringAlignment]::Center)
        Add-TextBlock $graphics "GROW STRONGER. KILL BY KILL." 38 `
            ([System.Drawing.RectangleF]::new(90, 180, 1740, 60)) $white `
            ([System.Drawing.FontStyle]::Bold) `
            ([System.Drawing.StringAlignment]::Center)
        Add-TextBlock $graphics "PUBLIC BETA  |  v0.1.0" 28 `
            ([System.Drawing.RectangleF]::new(90, 1005, 1740, 40)) $cyan `
            ([System.Drawing.FontStyle]::Bold) `
            ([System.Drawing.StringAlignment]::Center)
    }

New-LaunchImage `
    -Background (Join-Path $GeneratedImageRoot "call_KxNoGiKmWUhZk5UpP036lWTq.png") `
    -Output (Join-Path $assetRoot "sanguine-adaptation-progression.png") `
    -Draw {
        param($graphics)
        Add-TextBlock $graphics "THREE METHODS. ONE ADAPTATION." 72 `
            ([System.Drawing.RectangleF]::new(90, 55, 1740, 95)) $yellow `
            ([System.Drawing.FontStyle]::Bold) `
            ([System.Drawing.StringAlignment]::Center)
        Add-TextBlock $graphics "FIREARM" 30 `
            ([System.Drawing.RectangleF]::new(70, 675, 360, 50)) $cyan `
            ([System.Drawing.FontStyle]::Bold) `
            ([System.Drawing.StringAlignment]::Center)
        Add-TextBlock $graphics "MELEE" 30 `
            ([System.Drawing.RectangleF]::new(450, 675, 430, 50)) $cyan `
            ([System.Drawing.FontStyle]::Bold) `
            ([System.Drawing.StringAlignment]::Center)
        Add-TextBlock $graphics "QUICKHACK" 30 `
            ([System.Drawing.RectangleF]::new(840, 675, 440, 50)) $cyan `
            ([System.Drawing.FontStyle]::Bold) `
            ([System.Drawing.StringAlignment]::Center)
        Add-TextBlock $graphics "PERMANENT HEALTH" 30 `
            ([System.Drawing.RectangleF]::new(1295, 675, 550, 50)) $red `
            ([System.Drawing.FontStyle]::Bold) `
            ([System.Drawing.StringAlignment]::Center)
        Add-TextBlock $graphics `
            "Eligible player kills feed one capped health progression track." 30 `
            ([System.Drawing.RectangleF]::new(150, 935, 1620, 55)) $white `
            ([System.Drawing.FontStyle]::Regular) `
            ([System.Drawing.StringAlignment]::Center)
    }

New-LaunchImage `
    -Background (Join-Path $GeneratedImageRoot "call_6p3lyw4OSxvLn5L9ejpokOfz.png") `
    -Output (Join-Path $assetRoot "sanguine-adaptation-settings-preview.png") `
    -Draw {
        param($graphics)
        Add-TextBlock $graphics "CONFIGURATION PREVIEW" 54 `
            ([System.Drawing.RectangleF]::new(135, 125, 770, 70)) $yellow `
            ([System.Drawing.FontStyle]::Bold)
        Add-TextBlock $graphics `
            "ENABLED`n`nPRESET  BALANCED`n`n25 KILLS / MILESTONE`n`n+1 HEALTH / MILESTONE`n`nMAXIMUM BONUS  +20" `
            34 ([System.Drawing.RectangleF]::new(155, 245, 720, 520)) $white `
            ([System.Drawing.FontStyle]::Bold)
        Add-TextBlock $graphics "HARDCORE" 34 `
            ([System.Drawing.RectangleF]::new(1325, 165, 380, 50)) $red `
            ([System.Drawing.FontStyle]::Bold) `
            ([System.Drawing.StringAlignment]::Center)
        Add-TextBlock $graphics "50 kills  |  +1 health  |  max +10" 23 `
            ([System.Drawing.RectangleF]::new(1250, 235, 530, 45)) $muted `
            ([System.Drawing.FontStyle]::Regular) `
            ([System.Drawing.StringAlignment]::Center)
        Add-TextBlock $graphics "BALANCED" 34 `
            ([System.Drawing.RectangleF]::new(1325, 465, 380, 50)) $cyan `
            ([System.Drawing.FontStyle]::Bold) `
            ([System.Drawing.StringAlignment]::Center)
        Add-TextBlock $graphics "25 kills  |  +1 health  |  max +20" 23 `
            ([System.Drawing.RectangleF]::new(1250, 535, 530, 45)) $muted `
            ([System.Drawing.FontStyle]::Regular) `
            ([System.Drawing.StringAlignment]::Center)
        Add-TextBlock $graphics "ACCELERATED" 34 `
            ([System.Drawing.RectangleF]::new(1260, 765, 510, 50)) $yellow `
            ([System.Drawing.FontStyle]::Bold) `
            ([System.Drawing.StringAlignment]::Center)
        Add-TextBlock $graphics "10 kills  |  +2 health  |  max +40" 23 `
            ([System.Drawing.RectangleF]::new(1250, 835, 530, 45)) $muted `
            ([System.Drawing.FontStyle]::Regular) `
            ([System.Drawing.StringAlignment]::Center)
        Add-TextBlock $graphics `
            "STYLIZED SETTINGS MOCKUP - NOT AN IN-GAME SCREENSHOT" 22 `
            ([System.Drawing.RectangleF]::new(120, 990, 1680, 35)) $cyan `
            ([System.Drawing.FontStyle]::Bold) `
            ([System.Drawing.StringAlignment]::Center)
    }

New-LaunchImage `
    -Background (Join-Path $GeneratedImageRoot "call_jy8FXFbymn3lKPtzQPWwwuQs.png") `
    -Output (Join-Path $assetRoot "sanguine-adaptation-public-beta.png") `
    -Draw {
        param($graphics)
        Add-TextBlock $graphics "PUBLIC BETA" 88 `
            ([System.Drawing.RectangleF]::new(100, 75, 900, 110)) $yellow `
            ([System.Drawing.FontStyle]::Bold)
        Add-TextBlock $graphics "YOUR REPORTS DRIVE UPDATES" 40 `
            ([System.Drawing.RectangleF]::new(105, 195, 920, 60)) $white `
            ([System.Drawing.FontStyle]::Bold)
        Add-Panel $graphics `
            ([System.Drawing.RectangleF]::new(105, 300, 800, 430)) $panel $red
        Add-TextBlock $graphics `
            "TRANSPARENT LAUNCH`n`n- No maintainer gameplay test`n- Offline contract checks passed`n- No automatic telemetry`n- Use a disposable save first" `
            30 ([System.Drawing.RectangleF]::new(150, 345, 700, 350)) $white `
            ([System.Drawing.FontStyle]::Bold)
        Add-TextBlock $graphics "POST ON NEXUS" 39 `
            ([System.Drawing.RectangleF]::new(1405, 345, 350, 55)) $cyan `
            ([System.Drawing.FontStyle]::Bold) `
            ([System.Drawing.StringAlignment]::Center)
        Add-TextBlock $graphics `
            "Game version`nFramework versions`nWhat happened`nSteps to reproduce`nReviewed log excerpt" `
            29 ([System.Drawing.RectangleF]::new(1360, 435, 440, 290)) $white `
            ([System.Drawing.FontStyle]::Regular)
        Add-TextBlock $graphics "PROMOTIONAL ARTWORK - NOT AN IN-GAME SCREENSHOT" 21 `
            ([System.Drawing.RectangleF]::new(100, 1005, 1720, 35)) $muted `
            ([System.Drawing.FontStyle]::Bold) `
            ([System.Drawing.StringAlignment]::Center)
    }

Get-ChildItem -LiteralPath $assetRoot -Filter "*.png" |
    Sort-Object Name |
    ForEach-Object {
        $hash = Get-FileHash -Algorithm SHA256 -LiteralPath $_.FullName
        "{0}  {1}" -f $hash.Hash.ToLowerInvariant(), $_.Name
    }
