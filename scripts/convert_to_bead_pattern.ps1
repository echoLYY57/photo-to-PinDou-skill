[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateScript({ Test-Path -LiteralPath $_ -PathType Leaf })]
    [string]$InputImage,

    [Parameter(Mandatory = $true)]
    [ValidateRange(8, 500)]
    [int]$Columns,

    [Parameter(Mandatory = $true)]
    [ValidateRange(8, 500)]
    [int]$Rows,

    [Parameter(Mandatory = $true)]
    [string]$OutputBase,

    [ValidateSet('person', 'building')]
    [string]$SubjectType = 'person',

    [ValidateRange(0, 24)]
    [int]$PaletteSize = 0,

    [ValidateRange(8, 64)]
    [int]$CellSize = 24,

    [ValidateRange(0, 3)]
    [int]$CleanupPasses = 1,

    [switch]$WriteMatrix
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

function Convert-HexColor {
    param([string]$Name, [string]$Hex)
    $clean = $Hex.TrimStart('#')
    [pscustomobject]@{
        Name = $Name
        Hex  = "#$clean"
        R    = [Convert]::ToInt32($clean.Substring(0, 2), 16)
        G    = [Convert]::ToInt32($clean.Substring(2, 2), 16)
        B    = [Convert]::ToInt32($clean.Substring(4, 2), 16)
    }
}

function Get-DistanceSquared {
    param($A, $B)
    $dr = [double]$A.R - [double]$B.R
    $dg = [double]$A.G - [double]$B.G
    $db = [double]$A.B - [double]$B.B
    return (0.30 * $dr * $dr) + (0.59 * $dg * $dg) + (0.11 * $db * $db)
}

function Get-NearestPaletteIndex {
    param($Pixel, $Colors)
    $best = 0
    $bestDistance = [double]::PositiveInfinity
    for ($i = 0; $i -lt $Colors.Count; $i++) {
        $distance = Get-DistanceSquared $Pixel $Colors[$i]
        if ($distance -lt $bestDistance) {
            $bestDistance = $distance
            $best = $i
        }
    }
    return $best
}

function Apply-ExifOrientation {
    param([System.Drawing.Image]$Image)
    try {
        $orientation = $Image.GetPropertyItem(0x0112).Value[0]
        switch ($orientation) {
            2 { $Image.RotateFlip([System.Drawing.RotateFlipType]::RotateNoneFlipX) }
            3 { $Image.RotateFlip([System.Drawing.RotateFlipType]::Rotate180FlipNone) }
            4 { $Image.RotateFlip([System.Drawing.RotateFlipType]::Rotate180FlipX) }
            5 { $Image.RotateFlip([System.Drawing.RotateFlipType]::Rotate90FlipX) }
            6 { $Image.RotateFlip([System.Drawing.RotateFlipType]::Rotate90FlipNone) }
            7 { $Image.RotateFlip([System.Drawing.RotateFlipType]::Rotate270FlipX) }
            8 { $Image.RotateFlip([System.Drawing.RotateFlipType]::Rotate270FlipNone) }
        }
    } catch {
        # Orientation metadata is optional.
    }
}

$palette = @(
    Convert-HexColor 'White'     'F7F7F2'
    Convert-HexColor 'Cream'     'F2E2B6'
    Convert-HexColor 'LightGold' 'F6D857'
    Convert-HexColor 'Gold'      'F2B705'
    Convert-HexColor 'Orange'    'F28C28'
    Convert-HexColor 'Red'       'D93A36'
    Convert-HexColor 'DarkRed'   '8F2D2D'
    Convert-HexColor 'Pink'      'F39AB5'
    Convert-HexColor 'Purple'    '8D5BBE'
    Convert-HexColor 'Blue'      '3E78C2'
    Convert-HexColor 'DarkBlue'  '254A73'
    Convert-HexColor 'Cyan'      '55B8C6'
    Convert-HexColor 'LightBlue' '9ED7E5'
    Convert-HexColor 'Green'     '48A868'
    Convert-HexColor 'DarkGreen' '28613C'
    Convert-HexColor 'LightGreen' 'A6CF76'
    Convert-HexColor 'Brown'     '8A5A3B'
    Convert-HexColor 'DarkBrown' '4E3529'
    Convert-HexColor 'Tan'       'C99C6B'
    Convert-HexColor 'Black'     '222222'
    Convert-HexColor 'DarkGray'  '555B61'
    Convert-HexColor 'Gray'      '93989C'
    Convert-HexColor 'LightGray' 'D2D5D6'
    Convert-HexColor 'Peach'     'EBB091'
)

$source = [System.Drawing.Image]::FromFile((Resolve-Path -LiteralPath $InputImage))
Apply-ExifOrientation $source
$sampled = New-Object System.Drawing.Bitmap($Columns, $Rows, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
$sampleGraphics = [System.Drawing.Graphics]::FromImage($sampled)
$sampleGraphics.Clear([System.Drawing.Color]::FromArgb(247, 247, 242))
$sampleGraphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$sampleGraphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
$sampleGraphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality

$scale = [Math]::Min($Columns / [double]$source.Width, $Rows / [double]$source.Height)
$drawWidth = [Math]::Max(1, [int][Math]::Round($source.Width * $scale))
$drawHeight = [Math]::Max(1, [int][Math]::Round($source.Height * $scale))
$drawX = [int][Math]::Floor(($Columns - $drawWidth) / 2)
$drawY = [int][Math]::Floor(($Rows - $drawHeight) / 2)
$sampleGraphics.DrawImage($source, $drawX, $drawY, $drawWidth, $drawHeight)
$sampleGraphics.Dispose()
$source.Dispose()

$pixels = New-Object 'object[,]' $Rows, $Columns
$sumR = 0.0; $sumG = 0.0; $sumB = 0.0
for ($y = 0; $y -lt $Rows; $y++) {
    for ($x = 0; $x -lt $Columns; $x++) {
        $color = $sampled.GetPixel($x, $y)
        $pixel = [pscustomobject]@{ R = [int]$color.R; G = [int]$color.G; B = [int]$color.B }
        $pixels[$y, $x] = $pixel
        $sumR += $pixel.R; $sumG += $pixel.G; $sumB += $pixel.B
    }
}

$cellCount = $Columns * $Rows
$meanR = $sumR / $cellCount; $meanG = $sumG / $cellCount; $meanB = $sumB / $cellCount
$variance = 0.0; $edgeCount = 0; $edgeTotal = 0
for ($y = 0; $y -lt $Rows; $y++) {
    for ($x = 0; $x -lt $Columns; $x++) {
        $pixel = $pixels[$y, $x]
        $variance += (($pixel.R - $meanR) * ($pixel.R - $meanR) + ($pixel.G - $meanG) * ($pixel.G - $meanG) + ($pixel.B - $meanB) * ($pixel.B - $meanB)) / 3.0
        if ($x + 1 -lt $Columns) {
            $edgeTotal++
            $rightPixel = $pixels[$y, ($x + 1)]
            if ((Get-DistanceSquared $pixel $rightPixel) -gt 2025) { $edgeCount++ }
        }
        if ($y + 1 -lt $Rows) {
            $edgeTotal++
            $lowerPixel = $pixels[($y + 1), $x]
            if ((Get-DistanceSquared $pixel $lowerPixel) -gt 2025) { $edgeCount++ }
        }
    }
}
$variance /= $cellCount
$edgeRatio = if ($edgeTotal -gt 0) { $edgeCount / [double]$edgeTotal } else { 0.0 }

if ($PaletteSize -eq 0) {
    if ($cellCount -le 2500 -and $variance -lt 1800 -and $edgeRatio -lt 0.12) {
        $PaletteSize = 12
    } elseif ($cellCount -le 5000 -and $variance -lt 3000 -and $edgeRatio -lt 0.20) {
        $PaletteSize = 16
    } elseif ($variance -lt 8000 -and $edgeRatio -lt 0.35) {
        $PaletteSize = 20
    } else {
        $PaletteSize = 24
    }
}
if ($PaletteSize -lt 12) { $PaletteSize = 12 }

$usage = New-Object int[] $palette.Count
for ($y = 0; $y -lt $Rows; $y++) {
    for ($x = 0; $x -lt $Columns; $x++) {
        $nearest = Get-NearestPaletteIndex $pixels[$y, $x] $palette
        $usage[$nearest]++
    }
}

$ranked = 0..($palette.Count - 1) | Sort-Object -Property @{ Expression = { $usage[$_] }; Descending = $true }, @{ Expression = { $_ }; Descending = $false }
$selectedIndices = New-Object System.Collections.Generic.List[int]
foreach ($forced in @(0, 19)) {
    if (-not $selectedIndices.Contains($forced)) { $selectedIndices.Add($forced) }
}
foreach ($index in $ranked) {
    if ($selectedIndices.Count -ge $PaletteSize) { break }
    if (-not $selectedIndices.Contains($index)) { $selectedIndices.Add($index) }
}
$selectedPalette = @($selectedIndices | ForEach-Object { $palette[$_] })

$matrix = New-Object 'int[,]' $Rows, $Columns
for ($y = 0; $y -lt $Rows; $y++) {
    for ($x = 0; $x -lt $Columns; $x++) {
        $matrix[$y, $x] = Get-NearestPaletteIndex $pixels[$y, $x] $selectedPalette
    }
}
$sampled.Dispose()

for ($pass = 0; $pass -lt $CleanupPasses; $pass++) {
    $next = $matrix.Clone()
    for ($y = 0; $y -lt $Rows; $y++) {
        for ($x = 0; $x -lt $Columns; $x++) {
            $counts = @{}
            $current = $matrix[$y, $x]
            $same = 0
            $validNeighbors = 0
            for ($dy = -1; $dy -le 1; $dy++) {
                for ($dx = -1; $dx -le 1; $dx++) {
                    if ($dx -eq 0 -and $dy -eq 0) { continue }
                    $nx = $x + $dx; $ny = $y + $dy
                    if ($nx -lt 0 -or $ny -lt 0 -or $nx -ge $Columns -or $ny -ge $Rows) { continue }
                    $validNeighbors++
                    $neighbor = $matrix[$ny, $nx]
                    if ($neighbor -eq $current) { $same++ }
                    if (-not $counts.ContainsKey($neighbor)) { $counts[$neighbor] = 0 }
                    $counts[$neighbor]++
                }
            }
            if ($same -eq 0 -and $counts.Count -gt 0) {
                $majority = $counts.GetEnumerator() | Sort-Object Value -Descending | Select-Object -First 1
                $isBoundary = ($x -eq 0 -or $y -eq 0 -or $x -eq ($Columns - 1) -or $y -eq ($Rows - 1))
                $requiredMajority = if ($isBoundary) { [Math]::Ceiling($validNeighbors * 0.75) } else { 5 }
                if ($majority.Value -ge $requiredMajority) {
                    $contrast = Get-DistanceSquared $selectedPalette[$current] $selectedPalette[[int]$majority.Key]
                    if ($isBoundary -or $contrast -lt 8100) { $next[$y, $x] = [int]$majority.Key }
                }
            }
        }
    }
    $matrix = $next
}

$outputDirectory = Split-Path -Parent $OutputBase
if ([string]::IsNullOrWhiteSpace($outputDirectory)) { $outputDirectory = (Get-Location).Path }
[System.IO.Directory]::CreateDirectory($outputDirectory) | Out-Null
$pngPath = "$OutputBase.png"
$svgPath = "$OutputBase.svg"

$canvasWidth = $Columns * $CellSize
$canvasHeight = $Rows * $CellSize
$png = [System.Drawing.Bitmap]::new(
    ($canvasWidth + 1),
    ($canvasHeight + 1),
    [System.Drawing.Imaging.PixelFormat]::Format24bppRgb
)
$graphics = [System.Drawing.Graphics]::FromImage($png)
$graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::None
$graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::None
$graphics.Clear([System.Drawing.Color]::White)
for ($y = 0; $y -lt $Rows; $y++) {
    for ($x = 0; $x -lt $Columns; $x++) {
        $entry = $selectedPalette[$matrix[$y, $x]]
        $brush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb($entry.R, $entry.G, $entry.B))
        $graphics.FillRectangle($brush, $x * $CellSize, $y * $CellSize, $CellSize, $CellSize)
        $brush.Dispose()
    }
}
$gridPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(184, 189, 195), 1)
for ($x = 0; $x -le $Columns; $x++) { $graphics.DrawLine($gridPen, $x * $CellSize, 0, $x * $CellSize, $canvasHeight) }
for ($y = 0; $y -le $Rows; $y++) { $graphics.DrawLine($gridPen, 0, $y * $CellSize, $canvasWidth, $y * $CellSize) }
$gridPen.Dispose(); $graphics.Dispose()
$png.Save($pngPath, [System.Drawing.Imaging.ImageFormat]::Png)
$png.Dispose()

$culture = [System.Globalization.CultureInfo]::InvariantCulture
$svg = New-Object System.Text.StringBuilder
[void]$svg.AppendLine('<?xml version="1.0" encoding="UTF-8"?>')
[void]$svg.AppendLine("<svg xmlns=`"http://www.w3.org/2000/svg`" width=`"$canvasWidth`" height=`"$canvasHeight`" viewBox=`"0 0 $canvasWidth $canvasHeight`" shape-rendering=`"crispEdges`">")
for ($y = 0; $y -lt $Rows; $y++) {
    for ($x = 0; $x -lt $Columns; $x++) {
        $entry = $selectedPalette[$matrix[$y, $x]]
        [void]$svg.AppendLine("  <rect x=`"$($x * $CellSize)`" y=`"$($y * $CellSize)`" width=`"$CellSize`" height=`"$CellSize`" fill=`"$($entry.Hex)`"/>")
    }
}
[void]$svg.AppendLine("  <path d=`"$(for ($x = 0; $x -le $Columns; $x++) { `"M $($x * $CellSize) 0 V $canvasHeight `" })$(for ($y = 0; $y -le $Rows; $y++) { `"M 0 $($y * $CellSize) H $canvasWidth `" })`" fill=`"none`" stroke=`"#B8BDC3`" stroke-width=`"1`"/>")
[void]$svg.AppendLine('</svg>')
[System.IO.File]::WriteAllText($svgPath, $svg.ToString(), [System.Text.UTF8Encoding]::new($false))

$used = New-Object System.Collections.Generic.HashSet[int]
for ($y = 0; $y -lt $Rows; $y++) {
    for ($x = 0; $x -lt $Columns; $x++) {
        $usedIndex = [int]$matrix[$y, $x]
        [void]$used.Add($usedIndex)
    }
}

if ($WriteMatrix) {
    $matrixRows = for ($y = 0; $y -lt $Rows; $y++) {
        $row = for ($x = 0; $x -lt $Columns; $x++) { $selectedPalette[$matrix[$y, $x]].Hex }
        ,$row
    }
    $matrixDocument = [ordered]@{
        columns = $Columns
        rows = $Rows
        palette_cap = $PaletteSize
        used_colors = $used.Count
        cells = $matrixRows
    }
    $matrixDocument | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath "$OutputBase.matrix.json" -Encoding UTF8
}

[pscustomobject]@{
    Columns = $Columns
    Rows = $Rows
    TotalBeads = $cellCount
    PaletteCap = $PaletteSize
    UsedColors = $used.Count
    Png = (Resolve-Path -LiteralPath $pngPath).Path
    Svg = (Resolve-Path -LiteralPath $svgPath).Path
}
