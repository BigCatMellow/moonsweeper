# Current Steam build · private trial

Use the **public branch only**. On December 23, 2026 the target was 1.1.2, build 27596448. Compare the installed build with [SteamDB](https://steamdb.info/app/5335510/depots/) before testing. If Steam advances, stop and verify compatibility with the new release. Never switch to an older branch.

## Linux host

From the updated repository on your Linux PC run the read-only check.

```bash
bash moon.sh check
```

The trial assumes local x86-64 Docker with standard UID mapping and Linux user 1000. Confirm the PC stays awake on AC. Check that there is room for a duplicate game installation, image, Wine prefix and backups.

Close the game. Privately copy the clean Windows Steam folder and its matching steamapps/appmanifest_5335510.acf from the same library to the Linux PC. The manifest can contain account information. Keep both outside Git. Example paths below assume both are under your home directory.

```bash
game="$HOME/Moon Sweepers"
```

```bash
acf="$HOME/appmanifest_5335510.acf"
```

```bash
bash moon.sh game "$game" "$acf"
```

The manifest check cannot establish binary provenance. Verify Steam files and confirm 1.1.2 in game on each PC. A matching manifest from another installation is insufficient.

## Isolated setup

Review the [third-party release](https://github.com/MarsPatrick/moon-sweepers-dedicated-server/releases/tag/v0.2.7) before using it. The following downloads both archives and checks their publisher-provided SHA-256 files. These detect corruption but cannot establish publisher trust. It builds the image, copies the game into a separate writable directory, prompts for allowed SteamID64s and generates a private join password. The upstream entrypoint downloads BepInEx be.793 at runtime. With the copied executable present it skips SteamCMD login. Stop if prompted for Steam credentials.

```bash
bash moon.sh prepare "$game" "$acf"
```

Keep ~/.local/share/moon-trial-27596448 private. It contains private.env, the client ZIP, game copy and persistent data. Never share raw logs, IDs, manifests or environment files.

## Boot test

```bash
bash moon.sh start
```

```bash
bash moon.sh logs
```

```bash
bash moon.sh status
```

Require READY, game version 1.1.2, the intended new world and an active Steam server. The default UDP bindings are loopback only. Stop before changing bindings.

```bash
bash moon.sh stop
```

## Private LAN and persistence

On a trusted network with no router forwarding, substitute the Linux PC's actual private IPv4 address. This explicitly binds UDP 27025 and 27026 on that interface. Skip this step on shared or untrusted networks.

```bash
MOON_LAN_IP=192.168.1.50 bash moon.sh start
```

Check readiness again. Each licensed Windows player needs the verified moon-client.zip from this trial. Use a clean separate test installation and follow the [fork's client instructions](https://github.com/MarsPatrick/moon-sweepers-dedicated-server/tree/v0.2.7). Keep the original installation and worlds untouched. Select JOIN SERVER → Add server and enter the Linux PC address with query port 27026. Test wrong-password and nonmember rejection. Then join with an allowed account, clean a recognizable patch and record the balance.

```bash
bash moon.sh save
```

```bash
bash moon.sh backup
```

Check logs for SAVED and BACKUP. Stop gracefully and verify the backup under data/backups. Repeat the LAN start and rejoin to verify progress. Retire the client by switching back to the untouched install. This trial does not enable automatic restart or remote exposure. Off-site access, concurrent play, off-host restore and unattended reboot remain separate roadmap checks.

## Verification limits

Run `bash test.sh` for offline regression checks. Simulated downloads, Docker commands and placeholder game files test wrapper behavior only. The real packages, runtime downloads, host and multiplayer session have not been exercised here.
