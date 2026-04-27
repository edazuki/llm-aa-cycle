param(
    [Parameter(Mandatory)][string]$InputFile,
    [Parameter(Mandatory)][string]$OutputFile,
    [int]$FontSize = 22
)

Add-Type -AssemblyName System.Drawing

$lines = Get-Content -Path $InputFile -Encoding UTF8
$font  = New-Object System.Drawing.Font('Consolas', $FontSize,
             [System.Drawing.FontStyle]::Regular,
             [System.Drawing.GraphicsUnit]::Pixel)

$probe = New-Object System.Drawing.Bitmap 1,1
$g     = [System.Drawing.Graphics]::FromImage($probe)

$maxW = 0
foreach ($line in $lines) {
    $sz = $g.MeasureString($line, $font, 10000,
              [System.Drawing.StringFormat]::GenericTypographic)
    if ($sz.Width -gt $maxW) { $maxW = [Math]::Ceiling($sz.Width) }
}
$lh  = [Math]::Ceiling($font.GetHeight($g) * 1.25)
$pad = 24
$g.Dispose(); $probe.Dispose()

$bmp = New-Object System.Drawing.Bitmap ([Math]::Max(1,$maxW+$pad*2)), ([Math]::Max(1,$lines.Count*$lh+$pad*2))
$g   = [System.Drawing.Graphics]::FromImage($bmp)
$g.Clear([System.Drawing.Color]::White)
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::SingleBitPerPixelGridFit

for ($i=0; $i -lt $lines.Count; $i++) {
    $g.DrawString($lines[$i], $font, [System.Drawing.Brushes]::Black,
        $pad, $pad + $i*$lh, [System.Drawing.StringFormat]::GenericTypographic)
}
$bmp.Save($OutputFile, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose(); $font.Dispose()
Write-Host "Rendered: $OutputFile"
