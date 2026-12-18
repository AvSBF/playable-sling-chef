param(
	[string]$ProjectRoot = "D:\Side Project\Godot\playable-sling-chef"
)

$ErrorActionPreference = "Stop"
$ff = "C:\Users\Avs\AppData\Local\Temp\opencode\ffmpeg\ffmpeg-9.1-essentials_build\bin\ffmpeg.exe"
$out = Join-Path $ProjectRoot "art/audio"

# Each entry: expression body (aevalsrc), duration, output fades.
$defs = @(
	@{ name = "pull";    d = 0.16; expr = "0.5*sin(2*PI*(220+1500*t)*t)*exp(-6*t)"; af = "afade=t=in:st=0:d=0.004,afade=t=out:st=0.12:d=0.04,volume=1.6" },
	@{ name = "launch";  d = 0.24; expr = "0.6*(random(0)-0.5)"; af = "highpass=f=600,lowpass=f=5200,afade=t=in:st=0:d=0.012,afade=t=out:st=0.06:d=0.18,volume=2.4" },
	@{ name = "hit";     d = 0.30; expr = "0.4*sin(2*PI*900*t)*exp(-16*t)+0.23*sin(2*PI*1350*t)*exp(-22*t)+0.14*sin(2*PI*2600*t)*exp(-70*t)"; af = "afade=t=in:st=0:d=0.003,afade=t=out:st=0.2:d=0.1,volume=1.0" },
	@{ name = "miss";    d = 0.32; expr = "0.5*sin(2*PI*(480-450*t)*t)*exp(-7*t)"; af = "afade=t=in:st=0:d=0.006,afade=t=out:st=0.24:d=0.08,volume=1.8" },
	@{ name = "combo";   d = 0.36; expr = "0.42*sin(2*PI*700*t)*exp(-9*t)+0.42*if(gt(t,0.1),1,0)*sin(2*PI*1050*t)*exp(-9*max(0,t-0.1))"; af = "afade=t=in:st=0:d=0.004,afade=t=out:st=0.26:d=0.1,volume=1.6" },
	@{ name = "endcard"; d = 0.60; expr = "0.34*(sin(2*PI*523*t)+0.7*sin(2*PI*784*t))*exp(-4*t)"; af = "afade=t=in:st=0:d=0.012,afade=t=out:st=0.42:d=0.18,volume=1.7" }
)

foreach ($def in $defs) {
	$target = Join-Path $out "$($def.name).mp3"
	$src = "aevalsrc='$($def.expr)':d=$($def.d):s=22050"
	& $ff -y -hide_banner -loglevel error -f lavfi -i $src -af $def.af -ac 1 -ar 22050 -c:a libmp3lame -b:a 64k $target
	if ($LASTEXITCODE -ne 0) { throw "ffmpeg failed for $($def.name)" }
	$bytes = (Get-Item -LiteralPath $target).Length
	$ErrorActionPreference = "Continue"
	$peak = (& $ff -hide_banner -i $target -af volumedetect -f null NUL 2>&1 | Select-String 'max_volume').ToString()
	$ErrorActionPreference = "Stop"
	Write-Output ("{0,-8} {1,5} bytes  {2}" -f $def.name, $bytes, $peak.Trim())
}

# Godot caches imports by hash, so drop the stale MP3 and WAV entries.
$imported = Join-Path $ProjectRoot ".godot/imported"
if (Test-Path -LiteralPath $imported) {
	Get-ChildItem -LiteralPath $imported -Include "*.mp3-*", "*.mp3str", "*.sample", "*.wav-*" | Remove-Item -Force
}
