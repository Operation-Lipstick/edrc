# EDRCync health check: prints what is installed and running, and what to fix. Changes nothing.
# Never prints the remote's code (token.dat) or the pairing (pairing.dat); both are encrypted anyway.
#   powershell -NoProfile -ExecutionPolicy Bypass -File check-edrc.ps1

$ErrorActionPreference = 'SilentlyContinue'
$app  = Join-Path $env:LOCALAPPDATA 'Programs\EDRC'
$logs = Join-Path $env:LOCALAPPDATA 'EDRC'
$bad  = 0
function Ok($m)   { Write-Output "OK    $m" }
function Fix($m)  { Write-Output "FIX   $m"; $script:bad++ }
function Info($m) { Write-Output "INFO  $m" }

# Installed
if (Test-Path "$app\EDRCync.exe") {
    Ok "EDRCync $((Get-Item "$app\EDRCync.exe").VersionInfo.ProductVersion) installed in $app"
} else { Fix "EDRCync is not installed: run EDRCync-Setup-*.exe" }
if (Test-Path "$app\runtime") { Info "an old EDRC (Python) runtime folder is still there: running EDRCync-Setup again removes it" }
$wv = Get-ItemProperty 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}', 'HKCU:\Software\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}'
if ($wv) { Ok "WebView2 present (for the EDRCync window)" } else { Fix "Microsoft Edge WebView2 Runtime missing: the EDRCync window stays blank without it" }

# Windows
$os = [Environment]::OSVersion.Version
if ($os.Build -ge 19041) { Ok "Windows build $($os.Build)" } else { Fix "Windows build $($os.Build) is too old (needs 19041 or newer)" }
if (Get-Service ViGEmBus) { Ok "ViGEmBus pad driver installed" } else { Fix "ViGEmBus pad driver missing: run EDRCync-Setup again and tick the driver (joystick needs it)" }
$run = (Get-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Run).EDRCync
if ($run) { Ok "starts with Windows" } else { Info "does not start with Windows (then start EDRCync from the Start menu before Elite; tray menu, Start with Windows, turns it on)" }
$enc = Get-CimInstance Win32_VideoController | Select-Object -ExpandProperty Name
Info "graphics: $($enc -join ', ') (needs a hardware H.264 encoder: NVIDIA, AMD or Intel)"

# Running
$procs  = Get-CimInstance Win32_Process | Where-Object { $_.ExecutablePath -like "$app\EDRCync.exe" }
$main   = $procs | Where-Object { $_.CommandLine -notlike '*--pad*' }
$pad    = $procs | Where-Object { $_.CommandLine -like '*--pad*' }
$old    = Get-CimInstance Win32_Process | Where-Object { ($_.Name -like 'python*.exe' -and $_.CommandLine -like '*edremote.py*') -or $_.Name -eq 'edrc-bridge.exe' }
if ($main) { Ok "EDRCync running (pid $($main.ProcessId -join ','))" } else { Fix "EDRCync not running: Start menu, EDRCync" }
if ($pad)  { Ok "pad helper running (pid $($pad.ProcessId -join ','))" } else { Fix "pad helper not running (EDRCync starts it; check the ViGEmBus driver and edrcync.log)" }
if ($old)  { Fix "the old EDRC (edremote.py or edrc-bridge.exe) is still running (pid $($old.ProcessId -join ',')): it holds EDRCync's ports. Restart the PC, or stop it with the player's yes" }
foreach ($p in 8770, 8771) {
    $l = Get-NetTCPConnection -State Listen -LocalPort $p
    if (-not $l) { Fix "nothing listens on port $p"; continue }
    $own = (Get-Process -Id $l[0].OwningProcess).Path
    if ($l.LocalAddress -notcontains '127.0.0.1') { Info "port $p listens on $($l.LocalAddress -join ',') (expected 127.0.0.1 only)" }
    if ($own -and $own -notlike "$app*") { Fix "port $p is taken by $own, not EDRCync" } else { Ok "port $p listening" }
}
$u = New-Object System.Net.Sockets.UdpClient; $u.Client.ReceiveTimeout = 1000
$b = [Text.Encoding]::ASCII.GetBytes('ping'); [void]$u.Send($b, $b.Length, '127.0.0.1', 8772)
try { $ep = New-Object Net.IPEndPoint([Net.IPAddress]::Any, 0); $r = [Text.Encoding]::ASCII.GetString($u.Receive([ref]$ep))
      if ($r -eq 'pong') { Ok "virtual pad plugged in" } else { Fix "pad program says: $r" } } catch { Fix "pad program does not answer on UDP 8772" }

# Elite
$binds = Join-Path $env:LOCALAPPDATA 'Frontier Developments\Elite Dangerous\Options\Bindings'
$bf = Get-ChildItem "$binds\*.binds" | Sort-Object LastWriteTime | Select-Object -Last 1
if ($bf) { Ok "Elite keybinds file: $($bf.Name)" } else { Fix "no Elite keybinds file yet: in Elite, Options, Controls, change any bind and save, then restart EDRCync" }
$game = Get-Process EliteDangerous64
if ($game) {
    Ok "Elite running (started $($game[0].StartTime))"
    if ($pad -and $pad[0].CreationDate -gt $game[0].StartTime) { Fix "Elite started BEFORE the pad was plugged in: restart Elite so it sees the joystick" }
} else { Info "Elite not running" }

# Pairing service reachable
try { $r = Invoke-WebRequest 'https://edrc-pair.ed-territory-sync.workers.dev/app/' -UseBasicParsing -TimeoutSec 10; Ok "pairing service reachable ($($r.StatusCode))" }
catch { Fix "pairing service not reachable: check the internet connection or firewall" }

# Log (last lines, codes masked)
$p = Join-Path $logs 'edrcync.log'
if (Test-Path $p) { Info "last lines of edrcync.log:"; Get-Content $p -Tail 12 | ForEach-Object { '        ' + ($_ -replace 't=[A-Za-z0-9_\-]+', 't=***') } }
Write-Output ""
if ($bad) { Write-Output "$bad thing(s) to fix." } else { Write-Output "All checks passed." }
