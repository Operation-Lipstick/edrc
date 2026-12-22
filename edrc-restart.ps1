# EDRCync and Elite Dangerous: check, restart or start them, for when the phone says
# "Waiting for <PC>: is the Bridge running?". Made to run from far away: an SSH app on the phone
# (Termius and the like, to the PC's OpenSSH Server) or a Claude session on the PC.
#
#   edrc-restart.ps1                 what runs now (changes nothing)
#   edrc-restart.ps1 -EDRCync        restart EDRCync (start it if it isn't running); the pad stays plugged in
#   edrc-restart.ps1 -Elite          restart Elite Dangerous (start it if it isn't running), up to the main menu
#   edrc-restart.ps1 -EDRCync -Elite both, EDRCync first
#   edrc-restart.ps1 -Pad            also restart the pad helper (then Elite needs a restart for the joystick)
#
# Options: -Horizons (start Horizons instead of Odyssey), -Force (close Elite even when the ship isn't docked),
#          -App <folder> (EDRCync's folder, default %LOCALAPPDATA%\Programs\EDRC).
#
# Programs started from SSH would run outside the desktop, where they can't show a window or film the game.
# So this script starts them through a one-time scheduled task in the signed-in user's desktop session.
# Someone must be signed in to Windows on the PC (a locked screen is fine).
# Never prints the remote's code or the pairing.
param(
    [switch]$EDRCync,
    [switch]$Elite,
    [switch]$Pad,
    [switch]$Horizons,
    [switch]$Force,
    [string]$App = (Join-Path $env:LOCALAPPDATA 'Programs\EDRC')
)
$ErrorActionPreference = 'Stop'
$exe  = Join-Path $App 'EDRCync.exe'
$ed   = Join-Path $env:USERPROFILE 'Saved Games\Frontier Developments\Elite Dangerous'
function Say($m) { Write-Output $m }

# The desktop session: the one Explorer runs in for this user.
function Get-DesktopSession {
    $me = [Security.Principal.WindowsIdentity]::GetCurrent().Name.Split('\')[-1]
    foreach ($p in Get-CimInstance Win32_Process -Filter "Name='explorer.exe'") {
        $o = Invoke-CimMethod -InputObject $p -MethodName GetOwner
        if ($o.User -eq $me) { return $p.SessionId }
    }
    return $null
}

# Start a program in the desktop session, directly when we are already in it, else by a scheduled task.
function Start-OnDesktop([string]$File, [string]$Arguments, [string]$Dir) {
    $desk = Get-DesktopSession
    if ($null -eq $desk) { throw "Nobody is signed in to Windows on this PC, so there is no desktop to start $File on." }
    if ((Get-Process -Id $PID).SessionId -eq $desk) {
        if ($Arguments) { Start-Process -FilePath $File -ArgumentList $Arguments -WorkingDirectory $Dir }
        else { Start-Process -FilePath $File -WorkingDirectory $Dir }
        return
    }
    $name = 'EDRC start ' + [guid]::NewGuid().ToString('N').Substring(0, 8)
    $act  = if ($Arguments) { New-ScheduledTaskAction -Execute $File -Argument $Arguments -WorkingDirectory $Dir }
            else { New-ScheduledTaskAction -Execute $File -WorkingDirectory $Dir }
    $who  = New-ScheduledTaskPrincipal -UserId ([Security.Principal.WindowsIdentity]::GetCurrent().Name) -LogonType Interactive -RunLevel Limited
    $set  = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit ([TimeSpan]::Zero)
    Register-ScheduledTask -TaskName $name -Action $act -Principal $who -Settings $set | Out-Null
    try { Start-ScheduledTask -TaskName $name; Start-Sleep -Seconds 3 }
    finally { Unregister-ScheduledTask -TaskName $name -Confirm:$false }
}

function Get-EDRCync {
    $all = @(Get-CimInstance Win32_Process -Filter "Name='EDRCync.exe'")
    [pscustomobject]@{
        Main = @($all | Where-Object { $_.CommandLine -notlike '*--pad*' -and $_.CommandLine -notlike '* tester*' })
        Pad  = @($all | Where-Object { $_.CommandLine -like '*--pad*' })
    }
}

function Test-Pad {
    $u = New-Object System.Net.Sockets.UdpClient
    try {
        $u.Client.ReceiveTimeout = 1000
        $b = [Text.Encoding]::ASCII.GetBytes('ping'); [void]$u.Send($b, $b.Length, '127.0.0.1', 8772)
        $ep = New-Object Net.IPEndPoint([Net.IPAddress]::Any, 0)
        return [Text.Encoding]::ASCII.GetString($u.Receive([ref]$ep))
    } catch { return $null } finally { $u.Close() }
}

# Each running game client: its commander, from the newest journal that client writes, and whether it is docked.
function Get-Ships {
    $out = @()
    $games = @(Get-Process EliteDangerous64 -ErrorAction SilentlyContinue)
    if (-not $games) { return $out }
    $since = ($games | Measure-Object StartTime -Minimum).Minimum.AddMinutes(-2)
    foreach ($j in Get-ChildItem (Join-Path $ed 'Journal.*.log') -ErrorAction SilentlyContinue | Where-Object { $_.LastWriteTime -gt $since }) {
        $hit  = Select-String -Path $j.FullName -Pattern '"event":"Commander".*?"Name":"([^"]*)"' | Select-Object -Last 1
        $cmdr = if ($hit) { $hit.Matches[0].Groups[1].Value } else { $null }
        $last = Select-String -Path $j.FullName -Pattern '"event":"(Docked|Undocked|Touchdown|Liftoff|SupercruiseEntry|FSDJump|Location|Shutdown|Died)"' | Select-Object -Last 1
        $ev = if ($last) { [regex]::Match($last.Line, '"event":"([^"]+)"').Groups[1].Value } else { 'none yet' }
        $safe = $ev -in 'Docked', 'Touchdown', 'Shutdown', 'none yet' -or ($ev -eq 'Location' -and $last.Line -match '"Docked":true')
        $out += [pscustomobject]@{ Cmdr = $(if ($cmdr) { $cmdr } else { '?' }); Last = $ev; Safe = $safe }
    }
    return $out
}

function Show-State {
    $r = Get-EDRCync
    if ($r.Main) { Say "EDRCync      running (pid $($r.Main.ProcessId -join ','))" } else { Say "EDRCync      NOT running" }
    $p = Test-Pad
    if ($p -eq 'pong') { Say "pad          plugged in (pid $($r.Pad.ProcessId -join ','))" } elseif ($p) { Say "pad          says: $p" } else { Say "pad          not answering" }
    foreach ($port in 8770, 8771) { Say ("port $port    " + $(if (Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue) { 'listening' } else { 'closed' })) }
    $g = @(Get-Process EliteDangerous64 -ErrorAction SilentlyContinue)
    if ($g) {
        Say "Elite        running ($($g.Count) client(s), started $(($g | ForEach-Object { $_.StartTime.ToString('HH:mm') }) -join ', '))"
        foreach ($s in Get-Ships) { Say ("  {0,-20} last: {1}{2}" -f $s.Cmdr, $s.Last, $(if ($s.Safe) { '' } else { '  (in flight)' })) }
        if ($r.Pad -and $g[0].StartTime -lt $r.Pad[0].CreationDate) { Say "  Elite started before the pad: restart Elite for the joystick (-Elite)" }
    } else { Say "Elite        not running" }
    $log = Join-Path $env:LOCALAPPDATA 'EDRC\edrcync.log'
    if (Test-Path $log) {
        Say "edrcync.log  last lines:"
        Get-Content $log -Tail 6 | ForEach-Object { '  ' + (($_ -replace 't=[A-Za-z0-9_\-]+', 't=***') -replace '^(.{0,160}).*', '$1') }
    }
}

function Find-Launcher {
    $run = Get-CimInstance Win32_Process -Filter "Name='EDLaunch.exe'" | Select-Object -First 1
    if ($run -and $run.ExecutablePath) { return $run.ExecutablePath }
    $roots = @()
    $steam = (Get-ItemProperty 'HKCU:\Software\Valve\Steam' -ErrorAction SilentlyContinue).SteamPath
    if ($steam) {
        $roots += $steam
        $vdf = Join-Path $steam 'steamapps\libraryfolders.vdf'
        if (Test-Path $vdf) { $roots += [regex]::Matches((Get-Content $vdf -Raw), '"path"\s+"([^"]+)"') | ForEach-Object { $_.Groups[1].Value -replace '\\\\', '\' } }
    }
    foreach ($r in $roots | Select-Object -Unique) {
        $p = Join-Path $r 'steamapps\common\Elite Dangerous\EDLaunch.exe'
        if (Test-Path $p) { return $p }
    }
    foreach ($p in "$env:ProgramFiles\Frontier\EDLaunch\EDLaunch.exe", "${env:ProgramFiles(x86)}\Frontier\EDLaunch\EDLaunch.exe", "$env:ProgramFiles\Epic Games\EliteDangerous\EDLaunch.exe") {
        if (Test-Path $p) { return $p }
    }
    return $null
}

if (-not ($EDRCync -or $Elite -or $Pad)) { Show-State; return }

if ($Elite) {
    $ships = @(Get-Ships)
    $flying = @($ships | Where-Object { -not $_.Safe })
    if ($flying -and -not $Force) {
        Say "Not closing Elite: $(($flying | ForEach-Object { "$($_.Cmdr) ($($_.Last))" }) -join ', ') is not docked or landed."
        Say "Closing in flight leaves the ship in space and can count as combat logging. Dock first, or add -Force."
        exit 2
    }
}

if ($EDRCync -or $Pad) {
    if (-not (Test-Path $exe)) { throw "EDRCync is not at $exe (give its folder with -App)." }
    $r = Get-EDRCync
    $stop = @($r.Main) + $(if ($Pad) { @($r.Pad) } else { @() })
    foreach ($p in $stop) { Stop-Process -Id $p.ProcessId -Force -ErrorAction SilentlyContinue }
    if ($stop) { Say "stopped EDRCync$(if ($Pad) { ' and the pad helper' })"; Start-Sleep -Seconds 2 }
    Start-OnDesktop $exe '--hidden' $App
    for ($i = 0; $i -lt 15 -and -not (Get-NetTCPConnection -State Listen -LocalPort 8771 -ErrorAction SilentlyContinue); $i++) { Start-Sleep -Seconds 1 }
    Say $(if (Get-NetTCPConnection -State Listen -LocalPort 8771 -ErrorAction SilentlyContinue) { "EDRCync started" } else { "EDRCync did not open its ports within 15 s: see edrcync.log" })
    if ($Pad) { Say "the pad was unplugged and plugged in again: restart Elite (-Elite) for the joystick" }
}

if ($Elite) {
    $launcher = Find-Launcher
    if (-not $launcher) { throw "Elite's launcher (EDLaunch.exe) was not found." }
    $games = @(Get-Process EliteDangerous64 -ErrorAction SilentlyContinue)
    foreach ($g in $games) { [void]$g.CloseMainWindow() }
    foreach ($g in $games) { if (-not $g.WaitForExit(30000)) { Stop-Process -Id $g.Id -Force -ErrorAction SilentlyContinue } }
    Get-Process EDLaunch -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    if ($games) { Say "closed Elite ($($games.Count) client(s))"; Start-Sleep -Seconds 3 }
    $largs = @()
    if ($launcher -like '*steamapps*') { $largs += '/Steam' }
    elseif ($launcher -like '*Epic Games*') { $largs += '/Epic' }
    $largs += $(if ($Horizons) { '/edh4' } else { '/edo' }), '/autorun', '/autoquit'
    Start-OnDesktop $launcher ($largs -join ' ') (Split-Path $launcher)
    Say "Elite's launcher started ($($largs -join ' ')). It signs in and starts the game; this takes a minute or two."
    for ($i = 0; $i -lt 120 -and -not (Get-Process EliteDangerous64 -ErrorAction SilentlyContinue); $i++) { Start-Sleep -Seconds 2 }
    if (Get-Process EliteDangerous64 -ErrorAction SilentlyContinue) {
        Say "Elite is running. At the main menu, choose the game mode from the phone (arrows and select)."
    } else {
        Say "Elite has not started after 4 minutes: the launcher may be waiting for a sign-in or an update on the PC."
    }
    if ($games.Count -gt 1) { Say "Only the first account was started again. Start the others the way you normally do." }
}

Say ""
Show-State
