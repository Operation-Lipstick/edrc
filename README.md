# EDRC: fly Elite Dangerous from your iPhone

EDRC streams your Elite Dangerous window to your iPhone and turns the phone into a controller: your own key binds on buttons, a virtual Xbox pad for the joysticks, and a Territory Advisor page if you use it. The phone connects straight to your PC through a pairing service, with no Tailscale, no port forwarding and no account.

EDRC has two parts:

- **EDRC**, the iPhone app (TestFlight for now).
- **EDRCync**, the PC side: one Windows program in the tray. It films the game window, presses your keys, runs the virtual pad and pairs your phone.

This guide takes you from nothing to flying. It takes about 15 minutes. If you use Claude (Claude Code or the Claude desktop app), it can do most of the checks for you: see [Let Claude set it up](#let-claude-set-it-up).

**EDRC is a beta.** It has been used mostly on one PC with an NVIDIA card so far. AMD and Intel graphics should work but are barely tested, so please say how it goes on yours.

## Contents

- [What you need](#what-you-need)
- [Step 1: install the iPhone app](#step-1-install-the-iphone-app)
- [Step 2: download EDRCync](#step-2-download-edrcync)
- [Step 3: install EDRCync](#step-3-install-edrcync)
- [Step 4: get Elite ready](#step-4-get-elite-ready)
- [Step 5: pair your phone](#step-5-pair-your-phone)
- [Step 6: fly](#step-6-fly)
- [Sound, controllers and button layouts](#sound-controllers-and-button-layouts)
- [Using EDRCync day to day](#using-edrcync-day-to-day)
- [Fixing it from the phone](#fixing-it-from-the-phone)
- [Let Claude set it up](#let-claude-set-it-up)
- [Troubleshooting](#troubleshooting)
- [Security and privacy](#security-and-privacy)
- [Updating and uninstalling](#updating-and-uninstalling)
- [Files in this repo](#files-in-this-repo)

## What you need

- **A Windows gaming PC:** Windows 10 version 2004 (build 19041) or newer, or Windows 11, 64-bit.
- **Microsoft Edge WebView2**, for the EDRCync window. Windows 11 and up-to-date Windows 10 already have it.
- **A graphics card with a hardware H.264 encoder.** Any recent NVIDIA, AMD or Intel graphics has one.
- **Elite Dangerous** (Odyssey or Horizons), from Steam, Epic or Frontier.
- **An iPhone**, and a TestFlight invite for EDRC (a link or an email). Ask whoever shared this guide with you for one.
- **Internet** on both the PC and the phone. They don't need to be on the same network: on strict networks the link goes through Cloudflare's relay, set up by itself.

## Step 1: install the iPhone app

1. Open the TestFlight invite on the iPhone and tap its link.
2. Install **TestFlight** from the App Store if it asks.
3. In TestFlight, install **EDRC**.

Leave the app closed for now. You'll open it in Step 5.

## Step 2: download EDRCync

1. Open the [newest release](https://github.com/Operation-Lipstick/edrc/releases/latest). You don't need a GitHub account.
2. Under **Assets**, download **`EDRCync-Setup-<version>.exe`** and **`CHECKSUMS.txt`**. Or download **`EDRCync-<version>.zip`**, which holds both plus the health check, the restart script and the Claude files from this repo.
3. **Check the download arrived unchanged.** Open PowerShell in your Downloads folder and run:

   ```powershell
   Get-FileHash .\EDRCync-Setup-*.exe -Algorithm SHA256
   ```

   Compare the long number with the one in `CHECKSUMS.txt`. If they differ, don't run the file: download it again, and tell whoever shared it.

## Step 3: install EDRCync

1. **Close Elite Dangerous** if it's running. You'll start it again in Step 4.
2. Run the **`EDRCync-Setup`** file you downloaded.
3. **Windows SmartScreen** may warn that the publisher is unknown, because the installer isn't code-signed yet. Choose **More info**, then **Run anyway**.
4. Leave both boxes ticked:
   - **Install the ViGEmBus game pad driver.** The phone's joysticks need it. Windows asks once for administrator permission. If you already have ViGEmBus (from another controller tool), this box doesn't show.
   - **Start EDRCync when Windows starts.** Recommended: Elite only sees a controller that is plugged in when the game starts, so EDRCync should be running first.
5. Setup may ask for administrator permission once more, to add a Windows Firewall rule that **blocks** incoming connections to EDRCync. That's on purpose: EDRC doesn't need them, and it stops Windows asking about it over your game.
6. Finish the wizard. The **EDRCync window** opens at the end.

What it installed, for your Windows user only:

- `%LOCALAPPDATA%\Programs\EDRC\EDRCync.exe` (the program) and `edrc-restart.ps1`.
- A Start menu entry, **EDRCync**.
- The EDRC icon in the taskbar's tray (bottom right, maybe under the **^** arrow).

No Python, nothing added to your PATH. If you had the older EDRC 1.2.0, this replaces it and keeps your pairing.

## Step 4: get Elite ready

EDRC presses the **keyboard keys** bound in your current Elite bind preset, and drives a **virtual Xbox 360 pad** for the joysticks.

1. **Make sure Elite has a binds file.** If you have never changed a control, Elite hasn't saved one yet. In Elite, open **Options**, then **Controls**, change any bind, and save. Then quit EDRCync (right-click the tray icon, **Quit EDRCync**) and start it again from the Start menu, so it reads the new file.
2. **Give the actions you want on the phone a keyboard key.** An action with no keyboard key can't be pressed from the phone. Menu keys (UI up, down, left, right, select, back), landing gear, cargo scoop, lights, boost, the galaxy and system maps, and the target keys are the most useful.
3. **Bind the pad's sticks** in Elite's controls, if your preset doesn't use a pad already:
   - left stick left and right: **roll**;
   - left stick up and down: **pitch**;
   - right stick left and right: **yaw**.

   Start Elite **after** EDRCync is running, or the game won't see the pad. When binding, move the phone's joystick (after Step 5) to make Elite pick up the axis.
4. **Play in a window or borderless window**, not exclusive full screen, so Windows can film it.

## Step 5: pair your phone

1. Open the **EDRCync window**: it opened after Setup. Later, use the Start menu (**EDRCync**) or click the tray icon.
2. Press **Generate a pairing code**. A QR code appears.
3. Open **EDRC** on the iPhone and tap **Scan pairing code**. Point the phone at the QR code. (The iPhone's Camera app works too: tap the EDRC banner it shows.)
4. The phone shows a **4-digit number**. The same number appears in the EDRCync window under **Phones paired with this PC**. Check it matches, then press **Approve**.

That's it: the phone now shows your game. Closing the EDRCync window keeps EDRCync running in the tray.

A pairing code works once and runs out after 10 minutes. Never approve a number that isn't on your own phone.

## Step 6: fly

1. Start Elite (after EDRCync, so the pad is seen).
2. On the PC, **keep the Elite window in front**. The game only takes keys while it's the active window.
3. On the phone, use the buttons for your binds and the two joysticks for roll, pitch and yaw. The status line at the bottom shows the connection and the video's frame rate.

If buttons or sticks stop doing anything, open **Settings**, **Controls**, **Reset controls** on the phone. It lets go of every key and stick, wakes the virtual pad and brings the game to the front.

If you run two Elite accounts at once, the switch button at the top left of the phone moves the controls and the video between the game windows.

## Sound, controllers and button layouts

All of these are in **Settings** on the phone.

- **Game sound** (Controls, Game sound): plays Elite's own sound on the phone, never other apps' sound. The volume there changes the phone only, not the PC. If the phone is in silent mode, you may only hear the game through headphones.
- **Bluetooth controller** (Controls, Controller): pair a controller with the iPhone in iOS Settings, Bluetooth, then press any button on it. You choose what each button and stick does, with separate presets for flying and docked. This part is new, so tell us if something doesn't work with yours.
- **Button layouts** (Layouts): choose which buttons sit over the game when flying and when docked, and save them as presets.
- **Start menu** (Game, Launch): start Elite from the phone. This needs a setup file on the PC, described in the next section.

## Using EDRCync day to day

- **Tray menu** (right-click the EDRC tray icon):
  - **Pair a phone**: opens the EDRCync window.
  - **Start with Windows**: tick on or off.
  - **Open the log folder**: `edrcync.log`, in `%LOCALAPPDATA%\EDRC`.
  - **Quit EDRCync**: stops it. The virtual pad stays plugged in on purpose, so Elite keeps its joystick.
- **Phones:** the EDRCync window lists every paired phone. **Remove** cuts one off; **Remove every phone** resets the pairing.
- **What a phone can do:** press your game keys, move the pad, the mouse and the game window, and start the game. It can't pair other phones, change settings or install anything.
- **Starting the game from the phone (optional).** The phone's Start buttons need two things set up on the PC, in a file you make at `%LOCALAPPDATA%\EDRC\local.json`: a PowerShell script that starts Elite (`"start_script"`), and, if a second account runs in a second game through min-ed-launcher, that account's details. Example:

  ```json
  {
    "main": "CMDR NAME ON THE MAIN ACCOUNT",
    "start_script": "C:\\Games\\Start-Elite.ps1",
    "second": { "name": "CMDR NAME ON THE SECOND ACCOUNT", "label": "Alt", "launcher": "C:\\...\\Elite Dangerous\\MinEdLauncher.exe",
                "args": ["/frontier", "alt", "/edo", "/autorun", "/autoquit"], "low_graphics": true }
  }
  ```

  The names only label the two game windows on the phone. Without this file the Start buttons say what is missing, and everything else works.
- **Two programs in Task Manager:** `EDRCync.exe` (the app) and a second `EDRCync.exe` (the pad helper). That's normal.

## Fixing it from the phone

This part is optional, for players who already reach their PC remotely.

If the app says **"Waiting for <your PC>: is the Bridge running?"** while you're away from the PC, EDRCync has stopped or lost its link. `edrc-restart.ps1` (installed next to EDRCync, and in this repo) checks and restarts it, and can restart Elite too.

| Command | What it does |
|---|---|
| `edrc-restart.ps1` | Shows what runs: EDRCync, the pad, its ports, each Elite client and whether its ship is docked, and the log's last lines. Changes nothing. |
| `edrc-restart.ps1 -EDRCync` | Restarts EDRCync (or starts it). The pad stays plugged in and the game keeps running, so it's safe mid-flight. |
| `edrc-restart.ps1 -Elite` | Closes Elite and starts it again up to the main menu (`-Horizons` for Horizons). Refuses while a ship is in flight, unless you add `-Force`. |
| `edrc-restart.ps1 -Pad` | Also restarts the virtual pad. Elite then needs `-Elite` for the joystick. |

Two ways to run it:

- **An SSH app** such as Termius, connected to the PC's OpenSSH Server. Turn that on in Windows Settings, System, Optional features, **OpenSSH Server**, and set up its sign-in yourself. Then run:

  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File "$env:LOCALAPPDATA\Programs\EDRC\edrc-restart.ps1" -EDRCync
  ```

- **A Claude session on the PC** that you reach from the phone (for example Claude Code's Remote Control). Copy the [`edrc-skill`](edrc-skill) folder to `%USERPROFILE%\.claude\skills\edrc-restart`, then ask Claude: "EDRC says it's waiting for the PC, fix it". Claude checks first and asks before restarting Elite.

Someone must be signed in to Windows on the PC (a locked screen is fine). The script starts EDRCync and the game in that desktop session through a one-time scheduled task, because a program started straight from SSH can't show a window or film the game.

## Let Claude set it up

Give Claude the downloaded zip's folder (or this repo) and say: **"Set up EDRCync using FOR-CLAUDE.md."** [FOR-CLAUDE.md](FOR-CLAUDE.md) tells it what to check, what to ask you first (the installer, the driver, closing Elite, Windows settings), and what never to touch (your codes and pairing, your binds file without your yes, game input).

## Troubleshooting

Start with the health check. It prints what's working and a **FIX** line for anything that isn't, and changes nothing:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\check-edrc.ps1
```

| What you see | What to do |
|---|---|
| The app says "Waiting for <PC>: is the Bridge running?" | EDRCync isn't running or lost its link. Start it from the Start menu, or run `edrc-restart.ps1 -EDRCync`. Check that the PC has internet. |
| The app keeps waiting although EDRCync runs | On a strict network the link goes through Cloudflare's relay, which EDRCync sets up once a phone is approved. `edrcync.log` says `relay: Cloudflare TURN ready` when it works; if it says `using STUN only`, EDRCync keeps trying in the background for about an hour. Check that the PC has internet, then restart EDRCync. |
| Video works, buttons do nothing | Bring the Elite window to the front on the PC. Check that the action has a keyboard key in Elite. |
| The joystick does nothing | The ViGEmBus driver must be installed, and Elite must have started after EDRCync. Restart Elite. Bind the pad's axes in Elite's controls. |
| Black or no video | Run Elite in a window or borderless window. `edrcync.log` names the window it films and whether the hardware encoder started; "no hardware H.264 encoder" means update the graphics driver. |
| The EDRCync window is blank | Install the Microsoft Edge WebView2 Runtime from Microsoft. |
| "Port 8770 or 8771 is taken" | Another program holds EDRCync's port. The health check names it; that program has to move or stop. |
| No game sound on the phone | Turn it on in the phone's Settings, Controls, Game sound. Turn silent mode off, or use headphones. |
| The picture looks too dark or brown | Update EDRCync to 1.4.6 or newer. |
| You have to pair again after an app update | Update the iPhone app to 1.4.6 or newer, which keeps the pairing. |
| SmartScreen blocks the installer | More info, then Run anyway, after checking the SHA-256 (Step 2). |
| Nothing helps | Uninstall EDRCync, install it again, and pair again. Send `edrcync.log` to whoever shared EDRC, after replacing any `t=...` value with `t=***`. |

## Security and privacy

- **A phone can only drive your game after you approve it on your PC**, and you can remove it at any time.
- **Your codes stay on your PC, encrypted** for your Windows account (Windows' own data protection), so another account, a backup or a copied folder can't use them.
- **EDRCync listens on your own PC only** (127.0.0.1). The phone reaches it only through an encrypted WebRTC link: directly between your PC and your phone, or through Cloudflare's relay when a network blocks that. No port is opened on your PC or router.
- **Wrong codes are limited:** 10 in 10 minutes from one address block that address for an hour.

EDRC sends nothing about you or your game anywhere. It uses these services:

- **The EDRC pairing service**, a small service on Cloudflare. It introduces your phone to your PC and passes the start of each connection (which addresses to try). It also serves the remote page to the app, and EDRCync asks it for the newest version at start and every 6 hours. It never sees the video or your button presses. To skip the version check, start `EDRCync.exe --no-update-check`.
- **Updates are signed.** EDRCync installs an update only when its signature matches the release key built into EDRCync, and only from this repo's releases. The download is checked against the signed fingerprint before it runs. Nothing installs until you press Install.
- **Cloudflare's STUN server** (`stun.cloudflare.com`). EDRCync and the phone ask it for their own internet address, so they can reach each other. To turn it off (then the phone works only on the PC's own network), set the Windows environment variable `EDRC_STUN` to `off`.
- **Cloudflare's TURN relay.** When a network blocks the direct link, the video and controls go through Cloudflare's relay instead. It passes along packets that are already encrypted between your PC and your phone, so it can't see the picture or your presses. EDRCync gets short-lived relay logins (24 hours) from the pairing service once a phone is approved, checks that the relay answers, and tries again by itself if it can't reach it. With `EDRC_STUN` set to `off` it uses no relay either.
- **Otherwise the video and controls go directly between your PC and your phone**, encrypted.

## Updating and uninstalling

- **Updating (1.3.5 and newer):** when a new version is out, EDRCync's tray menu says **Update to x.y.z** and the pairing window shows a line about it. Nothing opens by itself. Click it, press **Update** to download (a bar shows the progress), then **Install**. EDRCync closes for a few seconds and comes back in the tray; the phone reconnects by itself, and the joystick stays plugged in, so Elite needn't restart. Best done while docked.
- **Updating by hand** (from 1.3.2 or older, or any time): download the new release and run its setup over the old one. It stops the running EDRCync, keeps your pairing and settings, and starts EDRCync again at the end.
- **Uninstalling:** Windows Settings, Apps, **EDRCync**. This removes the program, its codes, the pairing and the startup entry. The log folder (`%LOCALAPPDATA%\EDRC`) is kept. The ViGEmBus driver stays: uninstall **Nefarius Virtual Gamepad Emulation Bus Driver** from Apps if nothing else uses it.

## Files in this repo

- `README.md`: this guide.
- [`FOR-CLAUDE.md`](FOR-CLAUDE.md): setup instructions for Claude.
- [`check-edrc.ps1`](check-edrc.ps1): the read-only health check.
- [`edrc-restart.ps1`](edrc-restart.ps1): check or restart EDRCync and Elite, from the PC, an SSH app or a Claude session.
- [`edrc-skill`](edrc-skill): the restart steps as a Claude skill.
- **Releases:** `EDRCync-Setup-<version>.exe`, `CHECKSUMS.txt` and `EDRCync-<version>.zip`.

EDRCync is written in Rust and includes many open-source Rust libraries, and its installer carries the ViGEmBus driver (BSD 3-Clause, Nefarius Software Solutions). Their licences are in `THIRD-PARTY-NOTICES.txt` in the install folder.
