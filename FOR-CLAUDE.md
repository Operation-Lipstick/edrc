# EDRCync setup: instructions for Claude

You are helping a player set up EDRC on their Windows gaming PC. EDRC turns an iPhone into a remote for Elite Dangerous. The PC side is one program, EDRCync. The player gave you this folder (the release zip, or the Operation-Lipstick/edrc repo, whose Releases page has the installer): it holds `EDRCync-Setup-1.3.7.exe` (in the zip), `CHECKSUMS.txt`, `README.md` (the player's own guide), `check-edrc.ps1` (a read-only health check) and `edrc-restart.ps1`. Read `README.md` first.

If you can run commands (Claude Code, or a Claude app with a shell), do the checks yourself. If you can't, walk the player through each step and ask them to paste the output of `check-edrc.ps1`.

## Rules

- **Ask the player before you:**
  - run the installer;
  - install the ViGEmBus driver (it needs administrator rights);
  - close or restart Elite Dangerous;
  - quit or restart EDRCync;
  - change any Windows setting.
- **Never read, print or send these:**
  - `%LOCALAPPDATA%\Programs\EDRC\token.dat` and `tester.dat` (the remote's codes, encrypted for the player's Windows account);
  - the pairing (`%APPDATA%\EDRC Bridge\pairing.dat`, encrypted the same way);
  - any `t=` code in a URL or log.

  `check-edrc.ps1` already masks them. If you show a log line, replace a `t=...` value with `t=***`.
- **Never edit Elite's keybinds file** (`%LOCALAPPDATA%\Frontier Developments\Elite Dangerous\Options\Bindings\*.binds`) without the player's yes for that exact change. Elite must be closed when it changes, or the game overwrites it.
- **Don't send keys or mouse input to the game.** EDRC is for the player to fly.
- **Stop only EDRCync's own processes**, and only with the player's yes: `EDRCync.exe` from `%LOCALAPPDATA%\Programs\EDRC`. There are two: the app, and its pad helper (`EDRCync.exe --pad`).
- **Stopping the pad helper unplugs the virtual pad.** Elite then needs a restart before the joystick works again. Quitting EDRCync from the tray leaves the pad helper running on purpose, so prefer that.

## How it fits together

EDRCync (`%LOCALAPPDATA%\Programs\EDRC\EDRCync.exe`, Rust, no Python) runs in the tray. It holds:

- **The remote** on `127.0.0.1:8770` only. It reads the player's Elite keybinds and presses keys (Windows SendInput) when the phone asks.
- **The Bridge** on `127.0.0.1:8771`. It films the game window with Windows Graphics Capture and the graphics card's H.264 encoder, sends the video to the phone over WebRTC, and passes the phone's button presses to the remote.
- **The pad helper**, a second `EDRCync.exe --pad` process on UDP `127.0.0.1:8772`. It keeps a virtual Xbox 360 pad plugged in through the ViGEmBus driver and answers `ping` with `pong`. It keeps running when EDRCync quits, so the pad stays plugged in.
- **The window** (Edge WebView2) shows the pairing page. Closing it hides it; the tray icon brings it back. Tray menu: Pair a phone, Start with Windows, Open the log folder, Quit EDRCync.

Around it:

- **Pairing service** (`https://edrc-pair.ed-territory-sync.workers.dev`) introduces the phone to the PC, then the link is direct. A pairing code (QR) works once for 10 minutes; the phone then shows a 4-digit number that the player approves in the EDRCync window. Approved phones can press game controls only (a fixed list of control routes), never pair or manage phones. EDRCync also asks the service for the newest version at start and every 6 hours (`--no-update-check` turns it off); an update installs only when the player presses Update and then Install in EDRCync's update window, and only when its signature matches the release key built into EDRCync. EDRCync and the phone use Cloudflare STUN (`stun.cloudflare.com`) unless `EDRC_STUN=off`, and Cloudflare's TURN relay (logins from the pairing service, only for approved phones) when a network blocks direct links.
- **iPhone app EDRC** (TestFlight) is a full-screen view of the remote page. It opens `edrc://pair?...` links from the pairing QR code.
- **Log:** `%LOCALAPPDATA%\EDRC\edrcync.log`.
- **Start with Windows:** registry value `EDRCync` under `HKCU\Software\Microsoft\Windows\CurrentVersion\Run` (`"...\EDRCync.exe" --hidden`). The tray menu switches it on and off.
- **Tester code:** `EDRCync.exe tester show` (prints it in a console, for the player only), `tester new`, `tester on` or `off`, `tester control` or `view`. Only on the player's request.

## Setup steps

1. **Check the basics.**
   - Windows 10 build 19041 or newer, 64-bit.
   - A graphics card with a hardware H.264 encoder.
   - Elite Dangerous installed.

   Run `check-edrc.ps1` to see the current state:

   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .\check-edrc.ps1
   ```

2. **Install.** First compare `Get-FileHash .\EDRCync-Setup-1.3.7.exe` with `CHECKSUMS.txt`; if they differ, stop and tell the player not to run it. Then, with the player's yes, run `EDRCync-Setup-1.3.7.exe` and let the player click through it.
   - SmartScreen may warn about an unknown publisher (More info, then Run anyway).
   - Keep "ViGEmBus game pad driver" and "Start with Windows" ticked.
   - It replaces an older EDRC (1.2.0, the Python version) in place: the old shortcuts and startup entry go, the pairing stays.
   - A silent install is possible, but it skips the driver's permission prompt and the EDRCync window, so prefer the normal wizard.

3. **Run the health check again.** Every FIX line says what to do. All checks should pass except "Elite running", which is fine either way.

4. **Keybinds.** If the check says there is no keybinds file, have the player open Elite, go to Options, then Controls, change any bind and save. Then restart EDRCync (step 7).
   - EDRC only presses actions that have a keyboard key, so suggest keyboard keys for the actions the player wants on the phone.
   - For the joystick, the pad's axes need binding in Elite's controls: left stick for roll and pitch, right stick X for yaw.

5. **Pair the phone.**
   - The EDRCync window opens after Setup. Later: Start menu, EDRCync, or the tray icon.
   - The player presses Generate a pairing code and scans it in the EDRC app (Scan pairing code), or with the iPhone Camera.
   - The phone shows a 4-digit number. They check it against the list in the EDRCync window and press Approve. Never approve a number the player doesn't see on their own phone.
   - A phone they don't recognise: Remove. "Remove every phone" resets the pairing completely.
   - If the window says pairing failed, read the end of `edrcync.log`.

6. **Elite and the pad.** If the check says Elite started before the pad was plugged in, ask the player to restart Elite. Elite only sees controllers that are present when it starts.

7. **Restart EDRCync**, when needed and with the player's yes: tray icon, Quit EDRCync, then Start menu, EDRCync. Or:

   ```powershell
   Get-CimInstance Win32_Process | ? { $_.ExecutablePath -like '*\Programs\EDRC\EDRCync.exe' -and $_.CommandLine -notlike '*--pad*' } | % { Stop-Process -Id $_.ProcessId }
   Start-Process "$env:LOCALAPPDATA\Programs\EDRC\EDRCync.exe" -ArgumentList '--hidden'
   ```

   This leaves the pad helper running, so the pad stays plugged in.

## Troubleshooting

- **The app says "Waiting for <PC>: is the Bridge running?"** Run `edrc-restart.ps1` (this folder, or `%LOCALAPPDATA%\Programs\EDRC`) with no switches to see what runs, then `-EDRCync` to restart EDRCync (the pad stays plugged in). `-Elite` restarts the game to the main menu: ask the player first; it refuses while a ship is in flight. If the player wants this from their phone later, offer to install the `edrc-skill` folder as a Claude skill (`%USERPROFILE%\.claude\skills\edrc-restart`), with their yes.


- **The app says it is waiting for the PC.**
  - Check that EDRCync is running and the pairing service is reachable (`check-edrc.ps1`).
  - The phone and PC need internet access.
  - A strict firewall or network can block the direct link. Try the phone on another network (home Wi-Fi versus mobile data) to tell which side blocks it.
- **Video works, buttons do nothing.**
  - The Elite window must be in front on the PC.
  - Check that the action has a keyboard bind.
  - Check `edrcync.log` for errors.
- **Joystick does nothing.**
  - The ViGEmBus driver must be installed and the pad helper running (`pong` in the check).
  - Elite must have started after the pad was plugged in.
  - The pad's axes must be bound in Elite.
- **Black or no video.**
  - Elite must be running in a window or borderless mode that Windows can capture.
  - `edrcync.log` says which window it films and whether the hardware encoder started. "this PC has no hardware H.264 encoder" means the graphics driver needs updating, or the card has none.
- **Port 8770 or 8771 already in use.** Another program holds the port. The check names it. EDRCync's ports are fixed, so that program has to move or stop.
- **The window is blank.** EDRCync's window needs Microsoft Edge WebView2. Windows 11 has it; on Windows 10 the player can install the WebView2 Runtime from Microsoft (ask first).
- **Start over.** Uninstall EDRCync (Windows Settings, Apps), install again, and pair again.

When everything passes, tell the player what you checked and what you couldn't check (for example, the phone side).
