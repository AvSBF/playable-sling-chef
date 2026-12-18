param(
	[string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = "Stop"

$assets = @{
	wall         = "art/svg/kitchen-wall.svg"
	floor        = "art/svg/kitchen-floor.svg"
	steam        = "art/svg/kitchen-steam.svg"
	shelf        = "art/svg/shelf.svg"
	jarTeal      = "art/svg/jar-teal.svg"
	jarYellow    = "art/svg/jar-yellow.svg"
	jarTomato    = "art/svg/jar-tomato.svg"
	jarDark      = "art/svg/jar-dark-teal.svg"
	scoreBg      = "art/ui/score-bg.svg"
	scoreStar    = "art/svg/ui-score-star.svg"
	timerBg      = "art/svg/ui-timer-bg.svg"
	comboBg      = "art/ui/combo-bg.svg"
	chef         = "art/sprites/chef.svg"
	dumpling     = "art/sprites/dumpling.svg"
	bowl         = "art/sprites/bowl.svg"
	ring         = "art/svg/target-ring.svg"
	trajectory   = "art/svg/throw-trajectory.svg"
	hand         = "art/svg/hint-hand.svg"
	arrow        = "art/svg/hint-arrow.svg"
	ctaBg        = "art/svg/ui-cta-bg.svg"
	secondaryBg  = "art/svg/ui-secondary-cta-bg.svg"
	star         = "art/sprites/star.svg"
	endcardBg    = "art/svg/endcard-background.svg"
	endcardDecor = "art/svg/endcard-decoration.svg"
	pull         = "art/audio/pull.mp3"
	launch       = "art/audio/launch.mp3"
	hit          = "art/audio/hit.mp3"
	miss         = "art/audio/miss.mp3"
	combo        = "art/audio/combo.mp3"
	endcard      = "art/audio/endcard.mp3"
}

$templatePath = Join-Path $ProjectRoot "web/template.html"
$outputPath = Join-Path $ProjectRoot "index.html"
$html = Get-Content -LiteralPath $templatePath -Raw -Encoding UTF8

foreach ($name in $assets.Keys) {
	$path = Join-Path $ProjectRoot $assets[$name]
	if (-not (Test-Path -LiteralPath $path)) {
		throw "Missing asset: $path"
	}
	$mime = if ($path.EndsWith(".svg")) { "image/svg+xml" } else { "audio/mpeg" }
	# Strip the UTF-8 BOM so the SVG parser sees the XML declaration first.
	$bytes = [System.IO.File]::ReadAllBytes($path)
	if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
		$bytes = $bytes[3..($bytes.Length - 1)]
	}
	$dataUri = "data:$mime;base64,$([Convert]::ToBase64String($bytes))"
	$html = $html.Replace("@@$name@@", $dataUri)
}

$leftover = [regex]::Matches($html, "@@[a-zA-Z]+@@")
if ($leftover.Count -gt 0) {
	throw "Unresolved placeholders: $($leftover.Value -join ', ')"
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($outputPath, $html, $utf8NoBom)

$size = (Get-Item -LiteralPath $outputPath).Length
Write-Output "index.html written: $size bytes"

# Dev helper: opens the ad inside a 1920x1080 frame scaled to the browser window.
$preview = @'
<!doctype html>
<html>
<head>
<meta charset="utf-8">
<title>Sling Chef - 1920x1080 preview</title>
<style>
html, body { margin: 0; height: 100%; overflow: hidden; background: #111; }
iframe { position: absolute; left: 0; top: 0; width: 1920px; height: 1080px; border: 0; transform-origin: top left; }
</style>
</head>
<body>
<iframe id="game" src="index.html"></iframe>
<script>
const frame = document.getElementById("game");
function fit() {
  const s = Math.min(innerWidth / 1920, innerHeight / 1080);
  frame.style.transform = `translate(${(innerWidth - 1920 * s) / 2}px, ${(innerHeight - 1080 * s) / 2}px) scale(${s})`;
}
addEventListener("resize", fit);
fit();
</script>
</body>
</html>
'@
[System.IO.File]::WriteAllText((Join-Path $ProjectRoot "preview.html"), $preview, $utf8NoBom)
Write-Output "preview.html written"
