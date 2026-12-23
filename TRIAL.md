# Home trial · operating guide

**Next action** — Run the read-only host check on the Linux PC. No administrator access is needed to inspect it. From a terminal in your home directory, use a fresh checkout or open the existing repo.

```bash
git clone https://github.com/BigCatMellow/moonsweeper.git
```

```bash
cd moonsweeper
```

```bash
bash moon.sh check
```

Share only the OS, CPU, RAM, disk, idle action and tool results. Unknown idle action requires checking desktop power settings. Confirm the computer stays awake on AC. The target is x86-64 Linux with Git, Python 3, local Docker Engine and Compose v2. Ubuntu is the upstream test platform. Mint remains unverified. The inventory cannot prove player capacity.

## Exact match for a disposable test

[SteamDB branches](https://steamdb.info/app/5335510/depots/) listed public build 27596448 and branch 1.0.5 build 26317497 on December 23, 2026. Only the latter matches [hexonMD v0.1.0-alpha.2](https://github.com/hexonMD/moon-sweepers-dedicated-server/releases/tag/v0.1.0-alpha.2). The script checks the upstream commit 5132f8a5e755da84b3eb62279f32c951badf972d and the [upstream game fingerprint](https://github.com/hexonMD/moon-sweepers-dedicated-server/blob/5132f8a5e755da84b3eb62279f32c951badf972d/scripts/server_setup.py). No separate BepInEx loader is needed for this route.

Use the Steam version selector on an isolated licensed test installation. Confirm 1.0.5 is selectable on each account and verify build 26317497 in the Steam app manifest. If unavailable, stop. Keep newer worlds and cloud saves out of the trial. Never load a newer world on this branch. Keep the original installation intact. Each player needs their own licensed copy. The host imports owned files without signing in to Steam.

Copy only the clean Windows game folder to a private location on the Linux PC outside both repositories. The example assumes ~/Moon Sweepers. Keep it there for restarts. Check the copy before client mods are installed.

```bash
bash moon.sh game "$HOME/Moon Sweepers"
```

## Private startup

Use a fresh trial project and volume. If an earlier moon-private-trial deployment exists, inspect it before proceeding. Prepare downloads the pinned source, prompts for comma-separated player SteamID64s and generates a private password. No inbound ports need to be forwarded. Never share the environment file, raw status or credentials in issues or chat.

```bash
bash moon.sh prepare "$HOME/Moon Sweepers"
```

```bash
bash moon.sh start
```

```bash
bash moon.sh status
```

Require ready=true, a heartbeat at most 15 seconds old and a current anonymous server ID. Check the world slot. The join password is in ~/.local/share/moon-private-trial/upstream/.server.env. Give invited players the password and current server ID privately. Recheck the ID after a restart.

## Windows players

Use the packaged client from the matching release and its [installer instructions](https://github.com/hexonMD/moon-sweepers-dedicated-server/tree/5132f8a5e755da84b3eb62279f32c951badf972d#connect-each-windows-player). Close the game first. Check for an existing version.dll or BepInEx and stop if present. Use the test folder and current ID. Join through the desktop shortcut. Use the installer's Shortcut action after an ID change and Uninstall to remove the module before switching versions. Test a wrong password and a nonmember before accepting the session.

## Persistence and shutdown

Record a distinctive cleaned area and the balance, then disconnect.

```bash
bash moon.sh save
```

```bash
bash moon.sh status
```

Confirm a new successful save with save_pending=false and save_failed=false. A queued request alone proves nothing.

```bash
bash moon.sh stop
```

Allow 180 seconds and verify a fresh archive under /data/backups in the container volume. If the wrapper is unavailable, confirm the exact container name locally with docker ps before using this emergency graceful stop.

```bash
docker stop -t 180 moon-private-trial-server-1
```

Repeat start and status, reconnect and compare the same area and balance. Never remove the volume. Follow the [upstream recovery notes](https://github.com/hexonMD/moon-sweepers-dedicated-server/blob/5132f8a5e755da84b3eb62279f32c951badf972d/SERVER.md) for a separate restore drill. Stop-time archives share a disk with the world. Hourly off-host recovery, unattended reboot and simultaneous play remain unproven.

## Evidence

Run bash test.sh for offline regression checks. It uses temporary fixtures, simulated Docker and Git, and a simulated matching digest for positive paths. No live game, connection, image build or backup is tested. Record only redacted outcomes against the [roadmap](README.md).
