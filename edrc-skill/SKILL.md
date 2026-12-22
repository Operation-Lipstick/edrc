---
name: edrc-restart
description: Check, restart or start EDRCync and Elite Dangerous on this Windows PC when the EDRC iPhone app says "Waiting for <PC>: is the Bridge running?", shows no video, or the joystick does nothing. Use when the player asks from their phone (a remote Claude session) to fix EDRC, restart EDRCync, or restart Elite.
---

# EDRC restart

The player is away from the PC, playing Elite Dangerous from the EDRC iPhone app. EDRCync is the PC side. The script `edrc-restart.ps1` (in EDRCync's folder, `%LOCALAPPDATA%\Programs\EDRC`) checks and restarts it and the game.

## Steps

1. Look first, change nothing:

   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "$env:LOCALAPPDATA\Programs\EDRC\edrc-restart.ps1"
   ```

2. Read the result to the player in a few lines and pick the fix:
   - **EDRCync NOT running, or ports closed:** `-EDRCync`. Safe while flying: the pad stays plugged in and the game keeps running. The phone reconnects by itself within a minute.
   - **EDRCync running but the phone still waits:** `-EDRCync` once. If that doesn't help, the PC or phone has lost its internet connection; say so.
   - **"Elite started before the pad", or the joystick does nothing:** `-Elite`.
   - **Pad not answering:** `-EDRCync -Pad`, then `-Elite`.
3. **Ask the player before `-Elite`**, and say what it does: it closes every Elite client and starts the game again up to the main menu (Odyssey; `-Horizons` for Horizons). The script refuses when a ship is not docked or landed. Never add `-Force` unless the player says the ship may be left in space.
4. Run the fix, e.g.:

   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "$env:LOCALAPPDATA\Programs\EDRC\edrc-restart.ps1" -EDRCync
   ```

5. Tell the player what changed from the script's closing status. After `-Elite`, they choose the game mode on the phone (arrows and select).

## Rules

- Never read, print or send `token.dat`, `tester.dat`, `%APPDATA%\EDRC Bridge\pairing.dat`, or a `t=` code. The script masks codes in log lines.
- Don't send keys or mouse input to the game; the player flies from the phone.
- If the script says nobody is signed in to Windows, stop: programs can't start without a desktop session.
- A second account started with another launcher is not restarted by the script; say so.
