# Generates assets\mojojo.ico (16, 32, 48, 256 px PNG-in-ICO) for moJoJo.
param([string]$Out = (Join-Path (Split-Path -Parent $PSScriptRoot) 'assets\mojojo.ico'))
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

function New-RoundedPath([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = $r * 2
    $p.AddArc($x, $y, $d, $d, 180, 90)
    $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
    $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $p.CloseFigure()
    return $p
}

$sizes = @(16, 32, 48, 256)
$pngs = @()
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Out) | Out-Null

foreach ($sz in $sizes) {
    $bmp = New-Object System.Drawing.Bitmap($sz, $sz, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.Clear([System.Drawing.Color]::Transparent)

    $pad = [float]($sz * 0.04)
    $w = [float]($sz - 2 * $pad)
    $r = [float]($sz * 0.24)
    $bgPath = New-RoundedPath $pad $pad $w $w $r

    $pt0 = New-Object System.Drawing.PointF($pad, $pad)
    $pt1 = New-Object System.Drawing.PointF(($pad + $w), ($pad + $w))
    $c0 = [System.Drawing.Color]::FromArgb(255, 255, 114, 52)
    $c1 = [System.Drawing.Color]::FromArgb(255, 53, 116, 240)
    $grad = New-Object System.Drawing.Drawing2D.LinearGradientBrush($pt0, $pt1, $c0, $c1)
    $g.FillPath($grad, $bgPath)

    # Dark inner squircle (JetBrains IDE icon language)
    $ip = [float]($sz * 0.16)
    $iw = [float]($sz - 2 * $ip)
    $ir = [float]($sz * 0.12)
    $inPath = New-RoundedPath $ip $ip $iw $iw $ir
    $darkBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 24, 25, 29))
    $g.FillPath($darkBrush, $inPath)

    # Crisp geometric M
    $penW = [Math]::Max([float]1.5, [float]($sz * 0.082))
    $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::White, $penW)
    $pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $pen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    $x1 = [float]($sz * 0.30)
    $x2 = [float]($sz * 0.50)
    $x3 = [float]($sz * 0.70)
    $yt = [float]($sz * 0.33)
    $ym = [float]($sz * 0.52)
    $yb = [float]($sz * 0.65)
    $pts = [System.Drawing.PointF[]]@(
        (New-Object System.Drawing.PointF($x1, $yb)),
        (New-Object System.Drawing.PointF($x1, $yt)),
        (New-Object System.Drawing.PointF($x2, $ym)),
        (New-Object System.Drawing.PointF($x3, $yt)),
        (New-Object System.Drawing.PointF($x3, $yb))
    )
    $g.DrawLines($pen, $pts)

    # Signature JetBrains underscore cursor bar
    $barW = [Math]::Max([float]1.3, [float]($sz * 0.056))
    $barPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 255, 130, 68), $barW)
    $barPen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $barPen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $by = [float]($sz * 0.75)
    $g.DrawLine($barPen, [float]($sz * 0.30), $by, [float]($sz * 0.53), $by)

    if ($sz -eq 256) {
        $bmp.Save((Join-Path (Split-Path -Parent $Out) 'mojojo-preview.png'), [System.Drawing.Imaging.ImageFormat]::Png)
    }

    $ms = New-Object System.IO.MemoryStream
    $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
    $pngs += ,$ms.ToArray()
    $barPen.Dispose(); $pen.Dispose(); $darkBrush.Dispose(); $grad.Dispose()
    $inPath.Dispose(); $bgPath.Dispose(); $g.Dispose(); $bmp.Dispose(); $ms.Dispose()
}

$fs = [System.IO.File]::Create($Out)
$bw = New-Object System.IO.BinaryWriter($fs)
$bw.Write([uint16]0)
$bw.Write([uint16]1)
$bw.Write([uint16]$sizes.Count)
$offset = 6 + 16 * $sizes.Count
for ($i = 0; $i -lt $sizes.Count; $i++) {
    $s = $sizes[$i]
    $data = $pngs[$i]
    $dim = if ($s -ge 256) { 0 } else { $s }
    $bw.Write([byte]$dim)
    $bw.Write([byte]$dim)
    $bw.Write([byte]0)
    $bw.Write([byte]0)
    $bw.Write([uint16]1)
    $bw.Write([uint16]32)
    $bw.Write([uint32]$data.Length)
    $bw.Write([uint32]$offset)
    $offset += $data.Length
}
foreach ($data in $pngs) { $bw.Write($data) }
$bw.Flush()
$fs.Close()
Write-Output "Generated $Out ($((Get-Item $Out).Length) bytes)"
