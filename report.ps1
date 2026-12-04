<#
.SYNOPSIS
    Export a beautiful, colorful computer configuration report to HTML.
#>
[CmdletBinding()]
param(
    [string]$OutputDir,
    [switch]$OpenAfter
)

$ErrorActionPreference = 'Stop'

# --- Determine output directory ---
if (-not $OutputDir -or $OutputDir.Trim() -eq '') {
    $OutputDir = [Environment]::GetFolderPath('Desktop')
    if (-not $OutputDir) { $OutputDir = Join-Path $env:USERPROFILE 'Desktop' }
}
if (-not (Test-Path -LiteralPath $OutputDir)) {
    New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
}

$timestamp = Get-Date -Format 'yyyyMMdd_HHmmss'
$htmlPath  = Join-Path $OutputDir ("ComputerReport_{0}_{1}.html" -f $env:COMPUTERNAME, $timestamp)

# --- Helper functions ---
function Safe-Get {
    param([scriptblock]$Script, $Default = '(unknown)')
    try { & $Script } catch { $Default }
}

function HtmlEncode($s) {
    if ($null -eq $s) { return '' }
    return [System.Net.WebUtility]::HtmlEncode("$s")
}

# ================= COLLECT DATA =================
# --- System ---
$os  = Safe-Get { Get-CimInstance Win32_OperatingSystem -ErrorAction Stop } $null
$cs  = Safe-Get { Get-CimInstance Win32_ComputerSystem -ErrorAction Stop } $null
$cpu = Safe-Get { Get-CimInstance Win32_Processor -ErrorAction Stop | Select-Object -First 1 } $null
$bios = Safe-Get { Get-CimInstance Win32_BIOS -ErrorAction Stop } $null
$tz  = Safe-Get { Get-TimeZone } $null
$hotfix = Safe-Get { Get-HotFix -ErrorAction SilentlyContinue | Sort-Object InstalledOn -Descending | Select-Object -First 1 } $null

$uptimeText = 'unknown'
$uptimeDays = 0
if ($os -and $os.LastBootUpTime) {
    $u = (Get-Date) - $os.LastBootUpTime
    $uptimeDays = $u.Days
    $uptimeText = "{0} ngày {1} giờ {2} phút" -f $u.Days, $u.Hours, $u.Minutes
}

# --- RAM ---
$mem = Safe-Get { Get-CimInstance Win32_PhysicalMemory -ErrorAction Stop } @()
$ramTotalGB = 0; $ramSlots = 0; $ramDetail = @()
if ($mem) {
    $ramTotalGB = [math]::Round(($mem | Measure-Object -Property Capacity -Sum).Sum / 1GB, 2)
    $ramSlots = ($mem | Measure-Object).Count
    $i = 1
    foreach ($m in $mem) {
        $ramDetail += [pscustomobject]@{
            Slot = "Khe $i"
            Size = "{0} GB" -f [math]::Round($m.Capacity/1GB,2)
            Speed = if ($m.Speed) { "$($m.Speed) MHz" } else { '?' }
            Vendor = if ($m.Manufacturer) { $m.Manufacturer } else { '?' }
        }
        $i++
    }
}

# --- Physical disks ---
$disks = Safe-Get { Get-CimInstance Win32_DiskDrive -ErrorAction Stop } @()
$diskDetail = @()
$i = 1
foreach ($d in $disks) {
    $diskDetail += [pscustomobject]@{
        Index = $i
        Model = $d.Model
        SizeGB = [math]::Round($d.Size/1GB,2)
        Interface = $d.InterfaceType
    }
    $i++
}

# --- Logical volumes ---
$vols = Safe-Get { Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" -ErrorAction Stop } @()
$volDetail = @()
foreach ($v in $vols) {
    $tot = [math]::Round($v.Size/1GB,2)
    $free = [math]::Round($v.FreeSpace/1GB,2)
    $usedPct = 0
    if ($tot -gt 0) { $usedPct = [math]::Round((($tot - $free) / $tot) * 100, 1) }
    $volDetail += [pscustomobject]@{
        Drive = $v.DeviceID
        TotalGB = $tot
        FreeGB = $free
        UsedPct = $usedPct
    }
}

# --- GPU ---
$gpus = Safe-Get { Get-CimInstance Win32_VideoController -ErrorAction Stop } @()
$gpuDetail = @()
$i = 1
foreach ($g in $gpus) {
    $vram = 0
    if ($g.AdapterRAM) { $vram = [math]::Round($g.AdapterRAM/1MB,0) }
    $gpuDetail += [pscustomobject]@{
        Index = $i
        Name = $g.Name
        VRAM = $vram
    }
    $i++
}

# --- Network ---
$ips = Safe-Get { Get-CimInstance Win32_NetworkAdapterConfiguration -Filter "IPEnabled=True" -ErrorAction Stop } @()
$netDetail = @()
foreach ($n in $ips) {
    $ipv4 = ($n.IPAddress | Where-Object { $_ -match '^\d+\.\d+\.\d+\.\d+$' }) -join ', '
    if ($ipv4 -or $n.MACAddress) {
        $netDetail += [pscustomobject]@{
            Description = if ($n.Description) { $n.Description } else { '(adapter)' }
            IPv4 = $ipv4
            Gateway = if ($n.DefaultIPGateway) { $n.DefaultIPGateway -join ', ' } else { '' }
            DNS = if ($n.DNSServerSearchOrder) { $n.DNSServerSearchOrder -join ', ' } else { '' }
            MAC = if ($n.MACAddress) { $n.MACAddress } else { '' }
        }
    }
}

# --- WiFi ---
$wifiName = 'Chưa kết nối WiFi'
$wifiPass = '(không có)'
try {
    $wlan = netsh wlan show interfaces 2>$null
    $line = $wlan | Where-Object { $_ -match '^\s*SSID\s*:' } | Select-Object -First 1
    if ($line) {
        $wifiName = ($line -split ':', 2)[1].Trim()
        $prof = netsh wlan show profile name="$wifiName" key=clear 2>$null
        $kp = $prof | Where-Object { $_ -match 'Key Content' } | Select-Object -First 1
        if ($kp) { $wifiPass = ($kp -split ':', 2)[1].Trim() }
    }
} catch {}

# --- Location ---
$lat = $null; $lon = $null; $locSrc = ''
try {
    Add-Type -AssemblyName System.Device
    $w = New-Object System.Device.Location.GeoCoordinateWatcher([System.Device.Location.GeoPositionAccuracy]::High)
    [void]$w.TryStart($false, [TimeSpan]::FromSeconds(10))
    for ($i = 0; $i -lt 12 -and $w.Position.Location.IsUnknown; $i++) { Start-Sleep -Seconds 1 }
    if (-not $w.Position.Location.IsUnknown) {
        $lat = $w.Position.Location.Latitude
        $lon = $w.Position.Location.Longitude
        $locSrc = 'Windows Location Service'
    }
    try { $w.Stop() } catch {}
} catch {}
if ($null -eq $lat) {
    try {
        $ipinfo = Invoke-RestMethod -Uri 'https://ipinfo.io/json' -TimeoutSec 15
        $p = $ipinfo.loc -split ','
        $lat = $p[0]; $lon = $p[1]
        $locSrc = "IP ($($ipinfo.ip) - $($ipinfo.city), $($ipinfo.region), $($ipinfo.country))"
    } catch {}
}
$locText = if ($null -ne $lat) { "$lat, $lon  (Nguồn: $locSrc)" } else { 'Không lấy được vị trí' }
$mapUrl  = if ($null -ne $lat) { "https://www.google.com/maps?q=$lat,$lon" } else { '' }

# --- Installed Software ---
$softwareList = @()
$regPaths = @(
    'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
    'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
    'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*'
)

foreach ($path in $regPaths) {
    $items = Get-ItemProperty -Path $path -ErrorAction SilentlyContinue
    foreach ($item in $items) {
        if ($item.DisplayName -and $item.DisplayName.Trim() -ne '') {
            $softwareList += [pscustomobject]@{
                Name = $item.DisplayName.Trim()
                Version = if ($item.DisplayVersion) { $item.DisplayVersion.Trim() } else { '' }
                Publisher = if ($item.Publisher) { $item.Publisher.Trim() } else { '' }
                InstallDate = if ($item.InstallDate) { $item.InstallDate.Trim() } else { '' }
            }
        }
    }
}
$softwareList = $softwareList | Sort-Object -Property Name -Unique


# ================= HTML BUILD =================
$sb = New-Object System.Text.StringBuilder

# --- SVG icons ---
$iconOS   = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="12" rx="1"/><path d="M8 20h8M12 16v4"/></svg>'
$iconCpu  = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="7" y="7" width="10" height="10" rx="1"/><path d="M9 3v2M15 3v2M9 19v2M15 19v2M3 9h2M3 15h2M19 9h2M19 15h2"/></svg>'
$iconRam  = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="7" width="18" height="10" rx="1"/><path d="M7 7V5M11 7V5M15 7V5M19 7V5M7 17v2M11 17v2M15 17v2M19 17v2"/></svg>'
$iconDisk = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="16" rx="2"/><circle cx="12" cy="12" r="3"/><path d="M7 16h.01M17 16h.01"/></svg>'
$iconGpu  = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="6" width="18" height="12" rx="1"/><circle cx="9" cy="12" r="2"/><path d="M17 10h2M17 14h2M3 9H1M3 15H1"/></svg>'
$iconNet  = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M5 12.55a11 11 0 0 1 14.08 0M1.42 9a16 16 0 0 1 21.16 0M8.53 16.11a6 6 0 0 1 6.95 0M12 20h.01"/></svg>'
$iconWifi = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M5 12.55a11 11 0 0 1 14.08 0M1.42 9a16 16 0 0 1 21.16 0M8.53 16.11a6 6 0 0 1 6.95 0M12 20h.01"/></svg>'
$iconPin  = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 21s-7-6.5-7-12a7 7 0 1 1 14 0c0 5.5-7 12-7 12z"/><circle cx="12" cy="9" r="2.5"/></svg>'
$iconInfo = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="9"/><path d="M12 8h.01M11 12h1v4h1"/></svg>'
$iconApp  = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="14" y="14" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/></svg>'

# --- Build HTML ---
[void]$sb.AppendLine('<!DOCTYPE html>')
[void]$sb.AppendLine('<html lang="vi"><head><meta charset="UTF-8">')
[void]$sb.AppendLine('<meta name="viewport" content="width=device-width,initial-scale=1">')
[void]$sb.AppendLine("<title>Báo cáo cấu hình - $(HtmlEncode $env:COMPUTERNAME)</title>")
[void]$sb.AppendLine(@'
<style>
  :root{
    --bg:#f1f5f9; --card:#ffffff; --ink:#0f172a; --muted:#64748b;
    --line:#e2e8f0; --brand:#2563eb;
    --ok:#16a34a; --warn:#f59e0b; --bad:#dc2626;
    --grad:linear-gradient(135deg,#2563eb 0%,#7c3aed 100%);
    --shadow:0 4px 6px -1px rgba(0,0,0,.05), 0 2px 4px -2px rgba(0,0,0,.05);
    --shadow-hover:0 10px 15px -3px rgba(0,0,0,.1), 0 4px 6px -4px rgba(0,0,0,.1);
  }
  *{box-sizing:border-box}
  body{
    margin:0; padding:30px 20px 60px; color:var(--ink);
    font-family:'Segoe UI',system-ui,-apple-system,sans-serif;
    background:var(--bg); min-height:100vh; font-size:14px;
  }
  .wrap{max-width:1100px;margin:0 auto}

  /* ---------- HERO ---------- */
  .hero{
    background:var(--card); border-radius:14px; padding:24px 28px;
    box-shadow:var(--shadow); border-left:6px solid var(--brand);
    display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:16px;
    margin-bottom:20px;
  }
  .hero-title h1{margin:0 0 6px; font-size:24px; color:var(--ink); letter-spacing:-0.5px}
  .hero-title p{margin:0; color:var(--muted); font-size:14px}
  .hero-date{background:#e0e7ff; color:#3730a3; padding:8px 16px; border-radius:8px; font-weight:700; font-size:13px}

  /* ---------- QUICK STATS (Thu gọn) ---------- */
  .stats{display:grid; grid-template-columns:repeat(auto-fit,minmax(200px,1fr)); gap:16px; margin-bottom:20px}
  .stat{
    background:var(--card); border-radius:12px; padding:16px; box-shadow:var(--shadow);
    display:flex; align-items:center; gap:16px; border:1px solid var(--line);
    transition:transform 0.2s, box-shadow 0.2s;
  }
  .stat:hover{transform:translateY(-2px); box-shadow:var(--shadow-hover)}
  .stat .ico{background:#eff6ff; color:var(--brand); padding:12px; border-radius:10px}
  .stat.g .ico{background:#f0fdf4; color:#16a34a}
  .stat.p .ico{background:#fdf4ff; color:#d946ef}
  .stat .info .lbl{font-size:11px; color:var(--muted); text-transform:uppercase; letter-spacing:.5px; font-weight:700; margin-bottom:4px}
  .stat .info .val{font-size:15px; font-weight:700; color:var(--ink); line-height:1.2}
  .stat .info .sub{font-size:12px; color:var(--muted); margin-top:2px}

  /* ---------- GRID LAYOUT ---------- */
  .grid{display:grid; grid-template-columns:repeat(auto-fit,minmax(400px,1fr)); gap:20px}
  
  .card{
    background:var(--card); border-radius:12px; box-shadow:var(--shadow);
    border:1px solid var(--line); overflow:hidden; display:flex; flex-direction:column;
  }
  .card .head{
    padding:14px 20px; display:flex; align-items:center; gap:10px;
    border-bottom:1px solid var(--line); background:#f8fafc;
  }
  .card .head h2{margin:0; font-size:14px; letter-spacing:.3px; text-transform:uppercase; color:var(--ink); font-weight:800}
  .card .head .ico{color:var(--brand); display:flex}
  .card .body{padding:16px 20px; flex-grow:1}
  
  /* Specific Card Colors */
  .card.cpu .head .ico{color:#7c3aed}
  .card.ram .head .ico{color:#0ea5e9}
  .card.disk .head .ico{color:#16a34a}
  .card.gpu .head .ico{color:#ec4899}
  .card.net .head .ico{color:#06b6d4}
  .card.wifi .head .ico{color:#f59e0b}
  .card.loc .head .ico{color:#dc2626}
  .card.apps .head .ico{color:#8b5cf6}

  /* ---------- DATA ROWS ---------- */
  .row{display:flex; padding:8px 0; border-bottom:1px dashed var(--line); font-size:13.5px; align-items:flex-start}
  .row:last-child{border-bottom:0; padding-bottom:0}
  .row .k{color:var(--muted); width:120px; min-width:120px; font-weight:600; padding-right:10px}
  .row .v{color:var(--ink); flex-grow:1; word-break:break-word}
  
  /* ---------- BADGES / BARS ---------- */
  .badge{display:inline-block; padding:2px 8px; border-radius:6px; font-size:11px; font-weight:700; margin-right:4px}
  .badge.info{background:#dbeafe; color:#1e40af}
  .badge.ok{background:#dcfce7; color:#166534}
  .badge.warn{background:#fef3c7; color:#92400e}
  .badge.bad{background:#fee2e2; color:#991b1b}
  
  .bar{height:6px; border-radius:6px; background:#e2e8f0; overflow:hidden; margin-top:6px}
  .bar > span{display:block; height:100%; border-radius:6px}
  .bar.ok > span{background:#22c55e}
  .bar.warn > span{background:#f59e0b}
  .bar.bad > span{background:#ef4444}

  /* ---------- TABLES ---------- */
  table{width:100%; border-collapse:collapse; font-size:13px; margin-top:4px}
  th{text-align:left; padding:10px; background:#f8fafc; color:var(--muted); font-weight:700; border-bottom:1px solid var(--line); font-size:12px; text-transform:uppercase}
  td{padding:10px; border-bottom:1px solid var(--line); color:var(--ink)}
  tr:last-child td{border-bottom:0}
  tr:hover td{background:#f8fafc}

  /* Software specific */
  .app-search{width:100%; padding:12px 16px; border:1px solid #cbd5e1; border-radius:8px; margin-bottom:16px; font-family:inherit; font-size:14px; outline:none; transition:border-color 0.2s; box-shadow:inset 0 1px 2px rgba(0,0,0,.05)}
  .app-search:focus{border-color:var(--brand); box-shadow:0 0 0 3px #bfdbfe}
  .app-table-container{max-height:400px; overflow-y:auto; border:1px solid var(--line); border-radius:8px}
  .app-table-container::-webkit-scrollbar{width:8px}
  .app-table-container::-webkit-scrollbar-track{background:#f1f5f9; border-radius:8px}
  .app-table-container::-webkit-scrollbar-thumb{background:#cbd5e1; border-radius:8px}

  /* ---------- MAP BUTTON ---------- */
  .mapbtn{display:inline-block; margin-top:10px; padding:10px 16px; border-radius:8px; background:var(--grad); color:#fff;
    text-decoration:none; font-size:13px; font-weight:700; box-shadow:0 4px 6px -1px rgba(37,99,235,.3)}
  .mapbtn:hover{filter:brightness(1.1)}

  /* ---------- FOOTER ---------- */
  .foot{text-align:center; color:var(--muted); font-size:12px; margin-top:30px; padding-top:20px; border-top:1px solid var(--line)}

  @media (max-width:640px){
    .hero{flex-direction:column; align-items:flex-start}
    .row{flex-direction:column}
    .row .k{width:100%; margin-bottom:4px}
    .grid{grid-template-columns:1fr}
  }
</style></head><body>
'@)

[void]$sb.AppendLine('<div class="wrap">')

# ===== HERO =====
$now = Get-Date -Format 'dd/MM/yyyy HH:mm:ss'
[void]$sb.AppendLine("<div class='hero'>")
[void]$sb.AppendLine("  <div class='hero-title'>")
[void]$sb.AppendLine("    <h1>💻 $(HtmlEncode $env:COMPUTERNAME)</h1>")
[void]$sb.AppendLine("    <p>👤 Người dùng: <b>$(HtmlEncode $env:USERNAME)</b> &nbsp;|&nbsp; 🪟 $(HtmlEncode $os.Caption)</p>")
[void]$sb.AppendLine("  </div>")
[void]$sb.AppendLine("  <div class='hero-date'>🕒 $now</div>")
[void]$sb.AppendLine("</div>")

# ===== QUICK STATS (Thu nhỏ) =====
$cpuName = if ($cpu) { ($cpu.Name -replace '\s+',' ').Trim() } else { '(unknown)' }
$cores = if ($cpu) { "$($cpu.NumberOfCores) nhân / $($cpu.NumberOfLogicalProcessors) luồng" } else { '?' }
$totalDiskGB = 0
foreach ($v in $volDetail) { $totalDiskGB += $v.TotalGB }
$upBadge = if ($uptimeDays -ge 7) { "<span class='badge warn'>$($uptimeDays) ngày</span>" } else { "<span class='badge ok'>$($uptimeDays) ngày</span>" }

[void]$sb.AppendLine("<div class='stats'>")
# 1. CPU
[void]$sb.AppendLine("<div class='stat'><div class='ico'>$iconCpu</div><div class='info'><div class='lbl'>CPU</div><div class='val'>$(HtmlEncode $cpuName)</div><div class='sub'>$cores</div></div></div>")
# 2. RAM
[void]$sb.AppendLine("<div class='stat'><div class='ico'>$iconRam</div><div class='info'><div class='lbl'>RAM</div><div class='val'>$ramTotalGB GB</div><div class='sub'>$ramSlots thanh</div></div></div>")
# 3. Storage
[void]$sb.AppendLine("<div class='stat g'><div class='ico'>$iconDisk</div><div class='info'><div class='lbl'>Ổ cứng</div><div class='val'>$([math]::Round($totalDiskGB,0)) GB</div><div class='sub'>$($diskDetail.Count) ổ vật lý</div></div></div>")
# 4. Uptime
[void]$sb.AppendLine("<div class='stat p'><div class='ico'>$iconOS</div><div class='info'><div class='lbl'>Thời gian bật máy</div><div class='val'>$uptimeDays ngày</div><div class='sub'>$uptimeText</div></div></div>")
[void]$sb.AppendLine("</div>")

# ===== GRID DATA =====
[void]$sb.AppendLine("<div class='grid'>")

# --- Cột 1: Hardware (CPU, RAM, Disk, GPU) ---
[void]$sb.AppendLine("<div class='card cpu'>")
[void]$sb.AppendLine("<div class='head'><span class='ico'>$iconCpu</span><h2>Vi xử lý (CPU)</h2></div>")
[void]$sb.AppendLine("<div class='body'>")
if ($cpu) {
    [void]$sb.AppendLine("<div class='row'><div class='k'>Tên CPU</div><div class='v'><b>$(HtmlEncode (($cpu.Name -replace '\s+',' ').Trim()))</b></div></div>")
    [void]$sb.AppendLine("<div class='row'><div class='k'>Nhân / Luồng</div><div class='v'><span class='badge info'>$($cpu.NumberOfCores) nhân</span> <span class='badge info'>$($cpu.NumberOfLogicalProcessors) luồng</span></div></div>")
    [void]$sb.AppendLine("<div class='row'><div class='k'>Xung nhịp tối đa</div><div class='v'>$($cpu.MaxClockSpeed) MHz</div></div>")
}
[void]$sb.AppendLine("</div></div>")

[void]$sb.AppendLine("<div class='card ram'>")
[void]$sb.AppendLine("<div class='head'><span class='ico'>$iconRam</span><h2>Bộ nhớ (RAM)</h2></div>")
[void]$sb.AppendLine("<div class='body'>")
[void]$sb.AppendLine("<div class='row'><div class='k'>Tổng dung lượng</div><div class='v'><b>$ramTotalGB GB</b> <span class='badge info'>$ramSlots thanh</span></div></div>")
if ($ramDetail.Count -gt 0) {
    [void]$sb.AppendLine("<table><thead><tr><th>Khe</th><th>Dung lượng</th><th>Tốc độ</th></tr></thead><tbody>")
    foreach ($r in $ramDetail) {
        [void]$sb.AppendLine("<tr><td>$(HtmlEncode $r.Slot)</td><td>$(HtmlEncode $r.Size)</td><td>$(HtmlEncode $r.Speed)</td></tr>")
    }
    [void]$sb.AppendLine("</tbody></table>")
}
[void]$sb.AppendLine("</div></div>")

[void]$sb.AppendLine("<div class='card disk'>")
[void]$sb.AppendLine("<div class='head'><span class='ico'>$iconDisk</span><h2>Lưu trữ (Storage)</h2></div>")
[void]$sb.AppendLine("<div class='body'>")
foreach ($v in $volDetail) {
    $barClass = 'ok'
    if ($v.UsedPct -ge 90) { $barClass = 'bad' } elseif ($v.UsedPct -ge 70) { $barClass = 'warn' }
    [void]$sb.AppendLine("<div class='row'><div class='k'>Ổ $($v.Drive)</div><div class='v'><b>$($v.FreeGB) GB trống</b> / $($v.TotalGB) GB <span class='badge $barClass'>$($v.UsedPct)%</span><div class='bar $barClass'><span style='width:$($v.UsedPct)%'></span></div></div></div>")
}
[void]$sb.AppendLine("</div></div>")

[void]$sb.AppendLine("<div class='card gpu'>")
[void]$sb.AppendLine("<div class='head'><span class='ico'>$iconGpu</span><h2>Đồ họa (GPU)</h2></div>")
[void]$sb.AppendLine("<div class='body'>")
if ($gpuDetail.Count -eq 0) {
    [void]$sb.AppendLine("<div class='row'><div class='k'>GPU</div><div class='v'>(Không có)</div></div>")
} else {
    foreach ($g in $gpuDetail) {
        [void]$sb.AppendLine("<div class='row'><div class='k'>Card $($g.Index)</div><div class='v'><b>$(HtmlEncode $g.Name)</b> <span class='badge info'>VRAM $($g.VRAM) MB</span></div></div>")
    }
}
[void]$sb.AppendLine("</div></div>")


# --- Cột 2: Network / WiFi / Location / OS Info ---
[void]$sb.AppendLine("<div class='card net'>")
[void]$sb.AppendLine("<div class='head'><span class='ico'>$iconNet</span><h2>Mạng (Network)</h2></div>")
[void]$sb.AppendLine("<div class='body'>")
if ($netDetail.Count -eq 0) {
    [void]$sb.AppendLine("<div class='row'><div class='k'>Adapter</div><div class='v'>(Không có)</div></div>")
} else {
    foreach ($n in $netDetail) {
        [void]$sb.AppendLine("<div class='row' style='flex-direction:column; align-items:flex-start'>")
        [void]$sb.AppendLine("  <div style='font-weight:600; margin-bottom:6px; color:var(--brand)'>$(HtmlEncode $n.Description)</div>")
        if ($n.IPv4)    { [void]$sb.AppendLine("<div>IPv4: <span class='badge info'>$(HtmlEncode $n.IPv4)</span></div>") }
        if ($n.Gateway) { [void]$sb.AppendLine("<div style='font-size:12px; color:var(--muted)'>Gateway: $(HtmlEncode $n.Gateway)</div>") }
        if ($n.MAC)     { [void]$sb.AppendLine("<div style='font-size:12px; color:var(--muted)'>MAC: $(HtmlEncode $n.MAC)</div>") }
        [void]$sb.AppendLine("</div>")
    }
}
[void]$sb.AppendLine("</div></div>")

[void]$sb.AppendLine("<div class='card wifi'>")
[void]$sb.AppendLine("<div class='head'><span class='ico'>$iconWifi</span><h2>WiFi</h2></div>")
[void]$sb.AppendLine("<div class='body'>")
[void]$sb.AppendLine("<div class='row'><div class='k'>Tên (SSID)</div><div class='v'><b>$(HtmlEncode $wifiName)</b></div></div>")
[void]$sb.AppendLine("<div class='row'><div class='k'>Mật khẩu</div><div class='v'><span class='badge info'>$(HtmlEncode $wifiPass)</span></div></div>")
[void]$sb.AppendLine("</div></div>")

[void]$sb.AppendLine("<div class='card loc'>")
[void]$sb.AppendLine("<div class='head'><span class='ico'>$iconPin</span><h2>Vị trí (Location)</h2></div>")
[void]$sb.AppendLine("<div class='body'>")
[void]$sb.AppendLine("<div class='row'><div class='k'>Tọa độ</div><div class='v'>$(HtmlEncode $locText)</div></div>")
if ($mapUrl) {
    [void]$sb.AppendLine("<a class='mapbtn' href='$mapUrl' target='_blank'>📍 Mở Google Maps</a>")
}
[void]$sb.AppendLine("</div></div>")

[void]$sb.AppendLine("<div class='card info'>")
[void]$sb.AppendLine("<div class='head'><span class='ico'>$iconInfo</span><h2>Thông tin phần cứng</h2></div>")
[void]$sb.AppendLine("<div class='body'>")
if ($os) {
    [void]$sb.AppendLine("<div class='row'><div class='k'>Hệ điều hành</div><div class='v'>$(HtmlEncode $os.Caption)</div></div>")
    [void]$sb.AppendLine("<div class='row'><div class='k'>Phiên bản</div><div class='v'>$(HtmlEncode $os.Version) (Build $(HtmlEncode $os.BuildNumber))</div></div>")
}
if ($cs) {
    [void]$sb.AppendLine("<div class='row'><div class='k'>Hãng SX</div><div class='v'>$(HtmlEncode $cs.Manufacturer)</div></div>")
}
if ($bios) {
    [void]$sb.AppendLine("<div class='row'><div class='k'>Số Serial</div><div class='v'>$(HtmlEncode $bios.SerialNumber)</div></div>")
    [void]$sb.AppendLine("<div class='row'><div class='k'>Phiên bản BIOS</div><div class='v'>$(HtmlEncode $bios.SMBIOSBIOSVersion)</div></div>")
}
[void]$sb.AppendLine("</div></div>")

[void]$sb.AppendLine("</div>") # close grid

# ===== SOFTWARE =====
[void]$sb.AppendLine("<div class='card apps' style='margin-top:20px'>")
[void]$sb.AppendLine("<div class='head'><span class='ico'>$iconApp</span><h2>Phần mềm đã cài đặt</h2></div>")
[void]$sb.AppendLine("<div class='body'>")
[void]$sb.AppendLine("<div style='margin-bottom:12px; color:var(--muted); font-size:14px'>Tìm thấy <b>$($softwareList.Count)</b> ứng dụng.</div>")
[void]$sb.AppendLine("<input type='text' id='appSearch' class='app-search' onkeyup='filterApps()' placeholder='🔍 Tìm kiếm phần mềm (Tên hoặc Nhà phát triển)...'>")
[void]$sb.AppendLine("<div class='app-table-container'>")
[void]$sb.AppendLine("<table id='appTable'><thead><tr><th>Phần mềm</th><th>Phiên bản</th><th>Nhà phát triển</th><th>Ngày cài</th></tr></thead><tbody>")

foreach ($app in $softwareList) {
    $name = HtmlEncode $app.Name
    $ver = HtmlEncode $app.Version
    $pub = HtmlEncode $app.Publisher
    $date = HtmlEncode $app.InstallDate
    [void]$sb.AppendLine("<tr><td><b>$name</b></td><td>$ver</td><td>$pub</td><td>$date</td></tr>")
}

[void]$sb.AppendLine("</tbody></table></div></div></div>")

# ===== FOOTER =====
[void]$sb.AppendLine("<div class='foot'>Report generated automatically by <b>DKhoa78</b> &nbsp;|&nbsp; ♥ $now</div>")
[void]$sb.AppendLine("</div>")

# --- Add JavaScript for Search Filter ---
[void]$sb.AppendLine(@'
<script>
function filterApps() {
    var input = document.getElementById("appSearch");
    var filter = input.value.toLowerCase();
    var table = document.getElementById("appTable");
    var tr = table.getElementsByTagName("tr");

    for (var i = 1; i < tr.length; i++) {
        var tdName = tr[i].getElementsByTagName("td")[0];
        var tdPub = tr[i].getElementsByTagName("td")[2];
        if (tdName || tdPub) {
            var txtValueName = tdName.textContent || tdName.innerText;
            var txtValuePub = tdPub.textContent || tdPub.innerText;
            if (txtValueName.toLowerCase().indexOf(filter) > -1 || txtValuePub.toLowerCase().indexOf(filter) > -1) {
                tr[i].style.display = "";
            } else {
                tr[i].style.display = "none";
            }
        }       
    }
}
</script>
'@)

[void]$sb.AppendLine("</body></html>")

# ================= WRITE FILE =================
try {
    $sb.ToString() | Out-File -LiteralPath $htmlPath -Encoding UTF8 -Force
    Write-Output "HTML report created: $htmlPath"
} catch {
    Write-Output "Failed to write HTML file: $($_.Exception.Message)"
    throw
}

if ($OpenAfter) {
    try { Start-Process -FilePath $htmlPath } catch {}
}