# Ambil prakiraan cuaca BMKG untuk Direksi Keet Bumi Karsa (Desa Geparang, Kec. Purwodadi, Purworejo)
# dan simpan arsip per tanggal di folder data\.
#   data\YYYY-MM-DD.json  : cuaca per 3 jam untuk tanggal itu
#   data\latest.json      : prakiraan terbaru (3 hari ke depan)
#   data\index.json       : daftar tanggal yang tersimpan
param([string]$Root = $PSScriptRoot)
$ErrorActionPreference = 'Stop'

$adm4    = '33.06.03.2012'   # Desa Geparang, Kec. Purwodadi
$dataDir = Join-Path $Root 'data'
New-Item -ItemType Directory -Force $dataDir | Out-Null
$enc = New-Object System.Text.UTF8Encoding($false)

function Save-Json($path, $obj) { [IO.File]::WriteAllText($path, ($obj | ConvertTo-Json -Depth 10 -Compress), $enc) }
function Format-Waktu($x) { if ($x -is [DateTime]) { $x.ToString('yyyy-MM-ddTHH:mm:ss') } else { [string]$x } }
function Read-JsonFile($path) { if (Test-Path $path) { [IO.File]::ReadAllText($path, $enc) | ConvertFrom-Json } }

$now    = [DateTime]::UtcNow.AddHours(7)
$nowStr = $now.ToString('yyyy-MM-ddTHH:mm:ss') + '+07:00'

$res = Invoke-RestMethod "https://api.bmkg.go.id/publik/prakiraan-cuaca?adm4=$adm4" -TimeoutSec 60
$lok = $res.data[0].lokasi

$items = @()
foreach ($g in $res.data[0].cuaca) { foreach ($c in $g) { $items += $c } }
if ($items.Count -eq 0) { throw 'BMKG tidak mengirim data cuaca.' }

$records = foreach ($c in $items) {
    $ld = $c.local_datetime
    $dt = if ($ld -is [DateTime]) { $ld } else { [DateTime]::ParseExact([string]$ld, 'yyyy-MM-dd HH:mm:ss', [Globalization.CultureInfo]::InvariantCulture) }
    [ordered]@{
        tanggal = $dt.ToString('yyyy-MM-dd')
        jam     = $dt.ToString('HH:mm')
        t       = $c.t
        hu      = $c.hu
        tp      = $c.tp
        ws      = $c.ws
        wd      = $c.wd
        tcc     = $c.tcc
        kode    = $c.weather
        desc    = $c.weather_desc
        analisis = (Format-Waktu $c.analysis_date)
        diambil = $nowStr
    }
}

# Simpan / perbarui arsip per tanggal
foreach ($grp in ($records | Group-Object { $_.tanggal })) {
    $path = Join-Path $dataDir ($grp.Name + '.json')
    $slots = [ordered]@{}
    $old = Read-JsonFile $path
    if ($old -and $old.slot) {
        # PowerShell 7 (GitHub) mengubah teks tanggal jadi DateTime saat membaca JSON; kembalikan ke teks.
        foreach ($p in $old.slot.PSObject.Properties) {
            $v = $p.Value
            $slots[$p.Name] = [ordered]@{
                tanggal = $grp.Name; jam = $p.Name
                t = $v.t; hu = $v.hu; tp = $v.tp; ws = $v.ws; wd = $v.wd; tcc = $v.tcc; kode = $v.kode; desc = $v.desc
                analisis = (Format-Waktu $v.analisis); diambil = (Format-Waktu $v.diambil)
            }
        }
    }
    foreach ($r in $grp.Group) { $slots[$r.jam] = $r }
    $sorted = [ordered]@{}
    foreach ($k in ($slots.Keys | Sort-Object)) { $sorted[$k] = $slots[$k] }
    Save-Json $path ([ordered]@{ tanggal = $grp.Name; diperbarui = $nowStr; slot = $sorted })
}

$lokasi = [ordered]@{
    nama = 'Direksi Keet Bumi Karsa'; desa = $lok.desa; kecamatan = $lok.kecamatan
    kotkab = $lok.kotkab; provinsi = $lok.provinsi; lat = $lok.lat; lon = $lok.lon; adm4 = $adm4
}
Save-Json (Join-Path $dataDir 'latest.json') ([ordered]@{ diperbarui = $nowStr; lokasi = $lokasi; prakiraan = @($records) })

$dates = @(Get-ChildItem $dataDir -Filter '????-??-??.json' | ForEach-Object { $_.BaseName } | Sort-Object)
Save-Json (Join-Path $dataDir 'index.json') ([ordered]@{ diperbarui = $nowStr; tanggal = $dates })

Add-Content -Path (Join-Path $Root 'ambil-cuaca.log') -Value "$nowStr OK $($records.Count) data" -Encoding UTF8
"OK $nowStr : $($records.Count) data, $($dates.Count) tanggal tersimpan"
