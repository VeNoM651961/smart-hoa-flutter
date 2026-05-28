Add-Type -AssemblyName System.Drawing

$outputDir = "C:\android studio project\Curs_project_Antigravity\Презентация\Slides"
if (-not (Test-Path $outputDir)) {
    New-Item -ItemType Directory -Path $outputDir | Out-Null
}

$width = 1920
$height = 1080

$jsonPath = "C:\android studio project\Curs_project_Antigravity\Презентация\slides.json"
$slides = Get-Content -Raw -Encoding UTF8 -Path $jsonPath | ConvertFrom-Json

$bgBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 15, 14, 46))
$purpleBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 123, 44, 191))
$textBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
$bulletBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 230, 230, 240))
$footerBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::DarkGray)

$titleFont = New-Object System.Drawing.Font("Arial", 70, [System.Drawing.FontStyle]::Bold)
$bodyFont = New-Object System.Drawing.Font("Arial", 45, [System.Drawing.FontStyle]::Regular)
$footerFont = New-Object System.Drawing.Font("Arial", 25, [System.Drawing.FontStyle]::Regular)

for ($i = 0; $i -lt $slides.Length; $i++) {
    $bitmap = New-Object System.Drawing.Bitmap($width, $height)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAlias

    # Background
    $graphics.FillRectangle($bgBrush, 0, 0, $width, $height)
    $graphics.FillRectangle($purpleBrush, 0, 0, $width, 20)
    $graphics.FillRectangle($purpleBrush, 0, $height - 60, $width, 60)

    # Title
    $title = $slides[$i].Title
    $graphics.DrawString($title, $titleFont, $textBrush, 100, 100)
    $graphics.FillRectangle($purpleBrush, 100, 230, 1720, 5)

    # Bullets
    $y = 330
    foreach ($bullet in $slides[$i].Bullets) {
        $graphics.DrawString("• $bullet", $bodyFont, $bulletBrush, 120, $y)
        $y += 100
    }

    # Footer
    $num = $i + 1
    $footerText = "Smart HOA | Slide $num of 15"
    $graphics.DrawString($footerText, $footerFont, $footerBrush, 100, $height - 45)

    $filename = "Slide_{0:D2}.png" -f $num
    $filepath = Join-Path $outputDir $filename
    $bitmap.Save($filepath, [System.Drawing.Imaging.ImageFormat]::Png)

    $graphics.Dispose()
    $bitmap.Dispose()
}

$bgBrush.Dispose()
$purpleBrush.Dispose()
$textBrush.Dispose()
$bulletBrush.Dispose()
$footerBrush.Dispose()
$titleFont.Dispose()
$bodyFont.Dispose()
$footerFont.Dispose()

Write-Host "15 slides generated in $outputDir"
