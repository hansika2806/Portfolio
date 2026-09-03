Add-Type -AssemblyName System.Drawing

$assetDir = Join-Path (Get-Location) 'assets'
New-Item -ItemType Directory -Force -Path $assetDir | Out-Null

function ColorFromHex([string]$hex, [int]$alpha = 255) {
  $clean = $hex.TrimStart('#')
  $r = [Convert]::ToInt32($clean.Substring(0, 2), 16)
  $g = [Convert]::ToInt32($clean.Substring(2, 2), 16)
  $b = [Convert]::ToInt32($clean.Substring(4, 2), 16)
  return [System.Drawing.Color]::FromArgb($alpha, $r, $g, $b)
}

function Draw-SoftGrid($g, $w, $h, $step, $color) {
  $pen = New-Object System.Drawing.Pen $color, 1
  for ($x = 0; $x -le $w; $x += $step) { $g.DrawLine($pen, $x, 0, $x, $h) }
  for ($y = 0; $y -le $h; $y += $step) { $g.DrawLine($pen, 0, $y, $w, $y) }
  $pen.Dispose()
}

function Save-Bitmap($bmp, [string]$name) {
  $path = Join-Path $assetDir $name
  $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  Write-Output $path
}

function New-HeroLattice {
  $w = 1600
  $h = 1000
  $bmp = New-Object System.Drawing.Bitmap $w, $h
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit

  $bg = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
    (New-Object System.Drawing.Rectangle 0, 0, $w, $h),
    (ColorFromHex '#fffdf7'),
    (ColorFromHex '#eefaf3'),
    [System.Drawing.Drawing2D.LinearGradientMode]::ForwardDiagonal
  )
  $g.FillRectangle($bg, 0, 0, $w, $h)
  $bg.Dispose()

  Draw-SoftGrid $g $w $h 80 (ColorFromHex '#0f1714' 18)

  $rnd = New-Object System.Random 2806
  $threadColors = @(
    (ColorFromHex '#0aa6a6' 170),
    (ColorFromHex '#ff5a3d' 160),
    (ColorFromHex '#b4f240' 180),
    (ColorFromHex '#11120f' 105)
  )

  for ($i = 0; $i -lt 34; $i++) {
    $pen = New-Object System.Drawing.Pen $threadColors[$i % $threadColors.Count], (2 + ($i % 5))
    $points = New-Object 'System.Drawing.PointF[]' 4
    $points[0] = New-Object System.Drawing.PointF (($rnd.NextDouble() * 120) - 40), ($rnd.NextDouble() * $h)
    $points[1] = New-Object System.Drawing.PointF ($rnd.NextDouble() * $w * .45), ($rnd.NextDouble() * $h)
    $points[2] = New-Object System.Drawing.PointF ($w * .48 + $rnd.NextDouble() * $w * .2), ($rnd.NextDouble() * $h)
    $points[3] = New-Object System.Drawing.PointF ($w + 40), ($rnd.NextDouble() * $h)
    $g.DrawCurve($pen, $points, .55)
    $pen.Dispose()
  }

  $ink = ColorFromHex '#11120f'
  $muted = ColorFromHex '#11120f' 145
  $titleFont = New-Object System.Drawing.Font 'Segoe UI Semibold', 42
  $labelFont = New-Object System.Drawing.Font 'Segoe UI', 24
  $smallFont = New-Object System.Drawing.Font 'Consolas', 18
  $inkBrush = New-Object System.Drawing.SolidBrush $ink
  $mutedBrush = New-Object System.Drawing.SolidBrush $muted
  $limeBrush = New-Object System.Drawing.SolidBrush (ColorFromHex '#d6ff64')
  $tealBrush = New-Object System.Drawing.SolidBrush (ColorFromHex '#0aa6a6')
  $coralBrush = New-Object System.Drawing.SolidBrush (ColorFromHex '#ff5a3d')
  $panelBrush = New-Object System.Drawing.SolidBrush (ColorFromHex '#fffaf0' 235)
  $panelPen = New-Object System.Drawing.Pen (ColorFromHex '#11120f'), 3

  $g.FillRectangle($panelBrush, 950, 120, 520, 310)
  $g.DrawRectangle($panelPen, 950, 120, 520, 310)
  $g.FillRectangle($limeBrush, 985, 152, 76, 76)
  $g.FillRectangle($tealBrush, 985, 258, 76, 76)
  $g.FillRectangle($coralBrush, 985, 362, 76, 38)
  $g.DrawString('agentic AI', $titleFont, $inkBrush, 1095, 146)
  $g.DrawString('RAG + OCR + speech', $labelFont, $mutedBrush, 1098, 218)
  $g.DrawString('FastAPI / React / CI', $labelFont, $mutedBrush, 1098, 282)
  $g.DrawString('human approval loop', $labelFont, $mutedBrush, 1098, 346)

  $nodes = @(
    @(190, 210, 'listen'),
    @(390, 420, 'parse'),
    @(595, 255, 'retrieve'),
    @(780, 520, 'reason'),
    @(610, 720, 'guard'),
    @(925, 690, 'ship')
  )
  foreach ($edge in @(@(0,1),@(1,2),@(2,3),@(3,4),@(4,5),@(1,4),@(2,5))) {
    $pen = New-Object System.Drawing.Pen (ColorFromHex '#11120f' 125), 5
    $a = $nodes[$edge[0]]
    $b = $nodes[$edge[1]]
    $g.DrawLine($pen, $a[0], $a[1], $b[0], $b[1])
    $pen.Dispose()
  }
  foreach ($node in $nodes) {
    $g.FillEllipse((New-Object System.Drawing.SolidBrush (ColorFromHex '#fffdf7')), $node[0] - 52, $node[1] - 52, 104, 104)
    $g.DrawEllipse((New-Object System.Drawing.Pen (ColorFromHex '#11120f'), 4), $node[0] - 52, $node[1] - 52, 104, 104)
    $size = $g.MeasureString($node[2], $smallFont)
    $g.DrawString($node[2], $smallFont, $inkBrush, $node[0] - ($size.Width / 2), $node[1] - 11)
  }

  $g.Dispose()
  Save-Bitmap $bmp 'hero-lattice.png'
  $bmp.Dispose()
}

function New-ProjectPanel([string]$name, [string]$title, [string]$tag, [string]$theme) {
  $w = 900
  $h = 560
  $bmp = New-Object System.Drawing.Bitmap $w, $h
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit

  $bg = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
    (New-Object System.Drawing.Rectangle 0, 0, $w, $h),
    (ColorFromHex '#fffdf7'),
    (ColorFromHex '#f2fbff'),
    [System.Drawing.Drawing2D.LinearGradientMode]::Horizontal
  )
  $g.FillRectangle($bg, 0, 0, $w, $h)
  $bg.Dispose()
  Draw-SoftGrid $g $w $h 45 (ColorFromHex '#11120f' 20)

  $ink = New-Object System.Drawing.SolidBrush (ColorFromHex '#11120f')
  $muted = New-Object System.Drawing.SolidBrush (ColorFromHex '#11120f' 145)
  $titleFont = New-Object System.Drawing.Font 'Segoe UI Semibold', 36
  $tagFont = New-Object System.Drawing.Font 'Segoe UI', 21
  $mono = New-Object System.Drawing.Font 'Consolas', 18
  $penInk = New-Object System.Drawing.Pen (ColorFromHex '#11120f'), 3
  $teal = New-Object System.Drawing.SolidBrush (ColorFromHex '#0aa6a6')
  $coral = New-Object System.Drawing.SolidBrush (ColorFromHex '#ff5a3d')
  $lime = New-Object System.Drawing.SolidBrush (ColorFromHex '#d6ff64')
  $soft = New-Object System.Drawing.SolidBrush (ColorFromHex '#ffffff' 210)

  $g.FillRectangle($soft, 38, 36, 824, 488)
  $g.DrawRectangle($penInk, 38, 36, 824, 488)
  $g.DrawString($title, $titleFont, $ink, 70, 62)
  $g.DrawString($tag, $tagFont, $muted, 72, 112)

  if ($theme -eq 'med') {
    $wavePen = New-Object System.Drawing.Pen (ColorFromHex '#0aa6a6'), 6
    $last = New-Object System.Drawing.PointF 82, 285
    for ($x = 82; $x -le 430; $x += 10) {
      $y = 285 + [Math]::Sin($x / 22) * 54 + [Math]::Sin($x / 7) * 16
      $next = New-Object System.Drawing.PointF $x, $y
      $g.DrawLine($wavePen, $last, $next)
      $last = $next
    }
    $wavePen.Dispose()
    $g.FillRectangle($lime, 498, 178, 255, 52)
    $g.FillRectangle($teal, 498, 252, 190, 52)
    $g.FillRectangle($coral, 498, 326, 235, 52)
    $g.DrawString('speech', $mono, $ink, 112, 196)
    $g.DrawString('OCR', $mono, $ink, 524, 192)
    $g.DrawString('RAG', $mono, $ink, 524, 266)
    $g.DrawString('ICD-10', $mono, $ink, 524, 340)
  } elseif ($theme -eq 'uidai') {
    for ($row = 0; $row -lt 5; $row++) {
      for ($col = 0; $col -lt 9; $col++) {
        $pick = ($row * 9 + $col) % 3
        $brush = @($teal, $lime, $coral)[$pick]
        $g.FillRectangle($brush, 82 + $col * 58, 184 + $row * 48, 40, 30)
      }
    }
    $trend = New-Object System.Drawing.Pen (ColorFromHex '#11120f'), 5
    $g.DrawLines($trend, [System.Drawing.Point[]]@(
      (New-Object System.Drawing.Point 640, 394),
      (New-Object System.Drawing.Point 685, 340),
      (New-Object System.Drawing.Point 730, 352),
      (New-Object System.Drawing.Point 775, 246),
      (New-Object System.Drawing.Point 820, 212)
    ))
    $trend.Dispose()
    $g.DrawString('4 indices', $mono, $ink, 630, 184)
    $g.DrawString('drift watch', $mono, $ink, 630, 232)
    $g.DrawString('50+ tests', $mono, $ink, 630, 280)
  } else {
    $g.FillEllipse($teal, 98, 188, 270, 112)
    $g.FillEllipse($lime, 272, 286, 292, 116)
    $g.FillEllipse($coral, 544, 198, 218, 100)
    $g.DrawString('rooms', $mono, $ink, 162, 230)
    $g.DrawString('direct messages', $mono, $ink, 324, 328)
    $g.DrawString('auth', $mono, $ink, 612, 236)
    $shieldPen = New-Object System.Drawing.Pen (ColorFromHex '#11120f'), 5
    $g.DrawPolygon($shieldPen, [System.Drawing.Point[]]@(
      (New-Object System.Drawing.Point 702, 348),
      (New-Object System.Drawing.Point 770, 376),
      (New-Object System.Drawing.Point 756, 454),
      (New-Object System.Drawing.Point 702, 486),
      (New-Object System.Drawing.Point 648, 454),
      (New-Object System.Drawing.Point 634, 376)
    ))
    $shieldPen.Dispose()
    $g.DrawString('JWT', $mono, $ink, 678, 408)
  }

  $g.Dispose()
  Save-Bitmap $bmp $name
  $bmp.Dispose()
}

New-HeroLattice
New-ProjectPanel 'medscribe-panel.png' 'MedScribe' 'clinical documentation copilot' 'med'
New-ProjectPanel 'uidai-panel.png' 'UIDAI Framework' 'governance intelligence pipeline' 'uidai'
New-ProjectPanel 'chatroom-panel.png' 'Guest Chat' 'real-time full-stack messaging' 'chat'
