param(
    [string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
)

Add-Type -AssemblyName System.Drawing

function New-RoundedPath {
    param(
        [float]$X,
        [float]$Y,
        [float]$Width,
        [float]$Height,
        [float]$Radius
    )

    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $diameter = $Radius * 2
    $path.AddArc($X, $Y, $diameter, $diameter, 180, 90)
    $path.AddArc($X + $Width - $diameter, $Y, $diameter, $diameter, 270, 90)
    $path.AddArc(
        $X + $Width - $diameter,
        $Y + $Height - $diameter,
        $diameter,
        $diameter,
        0,
        90
    )
    $path.AddArc($X, $Y + $Height - $diameter, $diameter, $diameter, 90, 90)
    $path.CloseFigure()
    return $path
}

function New-AppIcon {
    param(
        [string]$Path,
        [int]$Size
    )

    $directory = Split-Path -Parent $Path
    New-Item -ItemType Directory -Force -Path $directory | Out-Null
    $bitmap = New-Object System.Drawing.Bitmap(
        $Size,
        $Size,
        [System.Drawing.Imaging.PixelFormat]::Format32bppArgb
    )
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.InterpolationMode =
        [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $graphics.CompositingQuality =
        [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
    $graphics.ScaleTransform($Size / 1024.0, $Size / 1024.0)

    $backgroundRect = [System.Drawing.RectangleF]::new(0, 0, 1024, 1024)
    $background = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
        $backgroundRect,
        [System.Drawing.Color]::FromArgb(79, 55, 139),
        [System.Drawing.Color]::FromArgb(140, 109, 215),
        45
    )
    $backgroundPath = New-RoundedPath 0 0 1024 1024 224
    $graphics.FillPath($background, $backgroundPath)

    $paperPath = New-Object System.Drawing.Drawing2D.GraphicsPath
    $paperPath.AddPolygon(
        [System.Drawing.PointF[]]@(
            [System.Drawing.PointF]::new(266, 196),
            [System.Drawing.PointF]::new(648, 196),
            [System.Drawing.PointF]::new(776, 324),
            [System.Drawing.PointF]::new(776, 762),
            [System.Drawing.PointF]::new(266, 762)
        )
    )
    $paper = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
        [System.Drawing.RectangleF]::new(266, 196, 510, 566),
        [System.Drawing.Color]::White,
        [System.Drawing.Color]::FromArgb(234, 228, 255),
        45
    )
    $graphics.FillPath($paper, $paperPath)

    $fold = New-Object System.Drawing.Drawing2D.GraphicsPath
    $fold.AddPolygon(
        [System.Drawing.PointF[]]@(
            [System.Drawing.PointF]::new(648, 196),
            [System.Drawing.PointF]::new(776, 324),
            [System.Drawing.PointF]::new(648, 324)
        )
    )
    $graphics.FillPath(
        (New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(215, 201, 255))),
        $fold
    )

    $lineBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(103, 80, 164))
    $mutedBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(163, 141, 224))
    $graphics.FillPath($lineBrush, (New-RoundedPath 350 412 270 34 17))
    $graphics.FillPath($mutedBrush, (New-RoundedPath 350 492 206 34 17))
    $graphics.FillPath($mutedBrush, (New-RoundedPath 350 572 242 34 17))

    $bubbleBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(103, 80, 164))
    $graphics.FillEllipse($bubbleBrush, 604, 532, 268, 268)
    $graphics.FillPolygon(
        $bubbleBrush,
        [System.Drawing.PointF[]]@(
            [System.Drawing.PointF]::new(792, 738),
            [System.Drawing.PointF]::new(884, 795),
            [System.Drawing.PointF]::new(815, 670)
        )
    )
    $dotBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
    $graphics.FillEllipse($dotBrush, 644, 654, 48, 48)
    $graphics.FillEllipse($dotBrush, 714, 654, 48, 48)
    $graphics.FillEllipse($dotBrush, 784, 654, 48, 48)

    $bitmap.Save($Path, [System.Drawing.Imaging.ImageFormat]::Png)
    $dotBrush.Dispose()
    $bubbleBrush.Dispose()
    $mutedBrush.Dispose()
    $lineBrush.Dispose()
    $fold.Dispose()
    $paper.Dispose()
    $paperPath.Dispose()
    $background.Dispose()
    $backgroundPath.Dispose()
    $graphics.Dispose()
    $bitmap.Dispose()
}

$androidSizes = @{
    'mipmap-mdpi' = 48
    'mipmap-hdpi' = 72
    'mipmap-xhdpi' = 96
    'mipmap-xxhdpi' = 144
    'mipmap-xxxhdpi' = 192
}
foreach ($entry in $androidSizes.GetEnumerator()) {
    New-AppIcon (Join-Path $Root "android/app/src/main/res/$($entry.Key)/ic_launcher.png") $entry.Value
}

$iosSizes = @{
    'Icon-App-20x20@1x.png' = 20
    'Icon-App-20x20@2x.png' = 40
    'Icon-App-20x20@3x.png' = 60
    'Icon-App-29x29@1x.png' = 29
    'Icon-App-29x29@2x.png' = 58
    'Icon-App-29x29@3x.png' = 87
    'Icon-App-40x40@1x.png' = 40
    'Icon-App-40x40@2x.png' = 80
    'Icon-App-40x40@3x.png' = 120
    'Icon-App-60x60@2x.png' = 120
    'Icon-App-60x60@3x.png' = 180
    'Icon-App-76x76@1x.png' = 76
    'Icon-App-76x76@2x.png' = 152
    'Icon-App-83.5x83.5@2x.png' = 167
    'Icon-App-1024x1024@1x.png' = 1024
}
$iosDirectory = Join-Path $Root 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
foreach ($entry in $iosSizes.GetEnumerator()) {
    New-AppIcon (Join-Path $iosDirectory $entry.Key) $entry.Value
}
