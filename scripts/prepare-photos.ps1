# Make optimized Disha photo copies and trim phone screenshot framing where needed.
# Originals in this folder stay untouched.
Add-Type -AssemblyName System.Drawing

$sourceDirectory = $PSScriptRoot
$outputDirectory = Join-Path $PSScriptRoot '..\dist\assets\photos'
$photoMap = @(
  [pscustomobject]@{ Source = 'Media.jpg';     Name = 'disha1.jpg'; Crop = $null }
  [pscustomobject]@{ Source = 'Media (6).jpg'; Name = 'disha2.jpg'; Crop = $null }
  [pscustomobject]@{ Source = 'Media (1).jpg'; Name = 'disha3.jpg'; Crop = $null }
  [pscustomobject]@{ Source = 'Media (3).jpg'; Name = 'disha4.jpg'; Crop = '0,0,1076,1300' }
  [pscustomobject]@{ Source = 'Media (5).jpg'; Name = 'disha5.jpg'; Crop = '229,307,621,1047' }
  [pscustomobject]@{ Source = 'Media (2).jpg'; Name = 'disha6.jpg'; Crop = '150,58,780,1220' }
  [pscustomobject]@{ Source = 'Media (4).jpg'; Name = 'disha7.jpg'; Crop = '28,448,1024,1484' }
  [pscustomobject]@{ Source = 'Media (7).jpg'; Name = 'disha8.jpg'; Crop = $null }
)

$missing = @($photoMap | Where-Object { -not (Test-Path -LiteralPath (Join-Path $sourceDirectory $_.Source)) })
if ($missing.Count -gt 0) {
  throw "Missing supplied photo files: $(($missing | ForEach-Object Source) -join ', ')"
}

New-Item -ItemType Directory -Path $outputDirectory -Force | Out-Null
$jpegEncoder = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() |
  Where-Object { $_.MimeType -eq 'image/jpeg' } |
  Select-Object -First 1
$encoderParameters = New-Object System.Drawing.Imaging.EncoderParameters(1)
$encoderParameters.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter(
  [System.Drawing.Imaging.Encoder]::Quality,
  [long]86
)

try {
  foreach ($photo in $photoMap) {
    $sourcePath = Join-Path $sourceDirectory $photo.Source
    $outputPath = Join-Path $outputDirectory $photo.Name
    $source = [System.Drawing.Image]::FromFile($sourcePath)
    try {
      if ($photo.Crop) {
        $parts = @($photo.Crop -split ',' | ForEach-Object { [int]$_.Trim() })
        $sourceRect = New-Object System.Drawing.Rectangle($parts[0], $parts[1], $parts[2], $parts[3])
        if ($sourceRect.X -lt 0 -or $sourceRect.Y -lt 0 -or
            $sourceRect.Right -gt $source.Width -or $sourceRect.Bottom -gt $source.Height) {
          throw "Crop rectangle for $($photo.Source) exceeds its image bounds."
        }
      } else {
        $sourceRect = New-Object System.Drawing.Rectangle(0, 0, $source.Width, $source.Height)
      }

      $scale = [Math]::Min(1.0, [Math]::Min(1800.0 / $sourceRect.Width, 2000.0 / $sourceRect.Height))
      $width = [Math]::Max(1, [int][Math]::Round($sourceRect.Width * $scale))
      $height = [Math]::Max(1, [int][Math]::Round($sourceRect.Height * $scale))
      $bitmap = New-Object System.Drawing.Bitmap($width, $height)
      try {
        $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
        try {
          $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
          $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
          $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
          $destinationRect = New-Object System.Drawing.Rectangle(0, 0, $width, $height)
          $graphics.DrawImage($source, $destinationRect, $sourceRect, [System.Drawing.GraphicsUnit]::Pixel)
        } finally {
          $graphics.Dispose()
        }
        $bitmap.Save($outputPath, $jpegEncoder, $encoderParameters)
      } finally {
        $bitmap.Dispose()
      }
    } finally {
      $source.Dispose()
    }
  }
} finally {
  $encoderParameters.Dispose()
}

Get-ChildItem -LiteralPath $outputDirectory -Filter 'disha*.jpg' -File |
  Sort-Object Name |
  Select-Object Name, Length
