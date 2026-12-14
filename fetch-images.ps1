$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$imgDir = Join-Path $root 'assets\img'
New-Item -ItemType Directory -Force $imgDir | Out-Null

$items = @(
  @{ out='cricket-hero.jpg';        file='Cricket match and Marina Bay Sands Hotel in Singapore.jpg'; credit='Basile Morin'; license='CC BY-SA 4.0'; licenseUrl='https://creativecommons.org/licenses/by-sa/4.0'; page='https://commons.wikimedia.org/wiki/File:Cricket_match_and_Marina_Bay_Sands_Hotel_in_Singapore.jpg' },
  @{ out='cricket-stadium.jpg';     file='Sheikh Zayed Cricket Stadium-01.jpg'; credit='Dominic Scaglioni'; license='CC BY 2.0'; licenseUrl='https://creativecommons.org/licenses/by/2.0'; page='https://commons.wikimedia.org/wiki/File:Sheikh_Zayed_Cricket_Stadium-01.jpg' },
  @{ out='cricket-action.jpg';      file='Manly Oval international cricket match September 2018.jpg'; credit='CamV8'; license='CC BY-SA 4.0'; licenseUrl='https://creativecommons.org/licenses/by-sa/4.0'; page='https://commons.wikimedia.org/wiki/File:Manly_Oval_international_cricket_match_September_2018.jpg' },
  @{ out='cricket-celebration.jpg'; file='CWC 2015 celebrations.jpg'; credit='Storm machine'; license='CC BY-SA 4.0'; licenseUrl='https://creativecommons.org/licenses/by-sa/4.0'; page='https://commons.wikimedia.org/wiki/File:CWC_2015_celebrations.jpg' },
  @{ out='cricket-crowd.jpg';       file='Dhaka stadium cricket Crowd.jpg'; credit='Wanoola'; license='CC BY 2.0'; licenseUrl='https://creativecommons.org/licenses/by/2.0'; page='https://commons.wikimedia.org/wiki/File:Dhaka_stadium_cricket_Crowd.jpg' },
  @{ out='football-action.jpg';     file='Match de football UAC09.jpg'; credit='Keystone.ajh'; license='CC BY-SA 4.0'; licenseUrl='https://creativecommons.org/licenses/by-sa/4.0'; page='https://commons.wikimedia.org/wiki/File:Match_de_football_UAC09.jpg' },
  @{ out='football-stadium.jpg';    file='Inside Old Trafford Football Stadium - geograph.org.uk - 1777320.jpg'; credit='Anthony Parkes'; license='CC BY-SA 2.0'; licenseUrl='https://creativecommons.org/licenses/by-sa/2.0'; page='https://commons.wikimedia.org/wiki/File:Inside_Old_Trafford_Football_Stadium_-_geograph.org.uk_-_1777320.jpg' },
  @{ out='football-ground.jpg';     file='Incheon Soccer Stadium 2.JPG'; credit='Waka77'; license='CC0'; licenseUrl='http://creativecommons.org/publicdomain/zero/1.0/deed.en'; page='https://commons.wikimedia.org/wiki/File:Incheon_Soccer_Stadium_2.JPG' },
  @{ out='football-night.jpg';      file='Wembley, the stadium floodlit - geograph.org.uk - 1500423.jpg'; credit='Chris Downer'; license='CC BY-SA 2.0'; licenseUrl='https://creativecommons.org/licenses/by-sa/2.0'; page='https://commons.wikimedia.org/wiki/File:Wembley,_the_stadium_floodlit_-_geograph.org.uk_-_1500423.jpg' },
  @{ out='badminton.jpg';           file='India badminton player.jpg'; credit='Jackshots256'; license='CC BY-SA 4.0'; licenseUrl='https://creativecommons.org/licenses/by-sa/4.0'; page='https://commons.wikimedia.org/wiki/File:India_badminton_player.jpg' },
  @{ out='badminton-2.jpg';         file='Badminton IMG 2589.jpg'; credit='Tom Page'; license='CC BY-SA 2.0'; licenseUrl='https://creativecommons.org/licenses/by-sa/2.0'; page='https://commons.wikimedia.org/wiki/File:Badminton_IMG_2589.jpg' },
  @{ out='wrestling.jpg';           file='Professional wrestling ladder match.jpg'; credit='Randall Chancellor'; license='CC BY-SA 2.0'; licenseUrl='https://creativecommons.org/licenses/by-sa/2.0'; page='https://commons.wikimedia.org/wiki/File:Professional_wrestling_ladder_match.jpg' },
  @{ out='esports.jpg';             file='SK Gaming vs. G2 Esports - ESL One Cologne 2016 groups.jpg'; credit='VaKarM'; license='CC BY 3.0'; licenseUrl='https://creativecommons.org/licenses/by/3.0'; page='https://commons.wikimedia.org/wiki/File:SK_Gaming_vs._G2_Esports_-_ESL_One_Cologne_2016_groups.jpg' },
  @{ out='esports-crowd.jpg';       file='Spectators at IEM Toronto 2014.jpg'; credit='Intel Free Press'; license='CC BY-SA 2.0'; licenseUrl='https://creativecommons.org/licenses/by-sa/2.0'; page='https://commons.wikimedia.org/wiki/File:Spectators_at_IEM_Toronto_2014.jpg' }
)

$credits = @()
foreach ($it in $items) {
  $dest = Join-Path $imgDir $it.out
  if (Test-Path $dest) {
    Write-Host "skip $($it.out)"
  } else {
    $src = 'https://commons.wikimedia.org/wiki/Special:FilePath/' + [uri]::EscapeDataString($it.file) + '?width=1600'
    $tmp = Join-Path $env:TEMP ('cv-' + $it.out)
    Write-Host "download $($it.file) ..."
    curl.exe -sS -L --max-time 120 -A "CricVoroDemo/1.0 (template demo)" -o $tmp $src
    if (-not (Test-Path $tmp) -or (Get-Item $tmp).Length -lt 10000) { throw "download failed: $($it.file)" }
    $img = [System.Drawing.Image]::FromFile($tmp)
    $w = [math]::Min(1600, $img.Width)
    $h = [int]($img.Height * ($w / $img.Width))
    $bmp = New-Object System.Drawing.Bitmap($w, $h)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.DrawImage($img, 0, 0, $w, $h)
    $codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
    $enc = New-Object System.Drawing.Imaging.EncoderParameters(1)
    $enc.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, 82)
    $bmp.Save($dest, $codec, $enc)
    $g.Dispose(); $bmp.Dispose(); $img.Dispose()
    Remove-Item $tmp -Force
    Write-Host "  -> $($it.out) $([math]::Round((Get-Item $dest).Length/1KB)) KB"
  }
  $credits += [pscustomobject]@{
    file = $it.out
    title = $it.file
    author = $it.credit
    license = $it.license
    licenseUrl = $it.licenseUrl
    source = $it.page
  }
}
$credits | ConvertTo-Json -Depth 4 | Set-Content -Path (Join-Path $imgDir 'credits.json') -Encoding UTF8
Write-Host "done: $($credits.Count) images"
