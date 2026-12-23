# Moon Sweepers private server

**Finish line** — A friend joins our shared Moon from another network while the owner's gaming PC is off. They clean a distinctive patch, sell dust and leave. After the Linux host reboots unattended, they can get back in and see the same terrain and balance. The owner can join alongside them using their usual Steam account. A failed update costs us no more than the agreed backup window.

**Status · 23 December 2026** — Proposed roadmap. No server deployed. Home Linux selected for the first trial. [Run the host check](TRIAL.md) next. The 1.0.5 branch matches the server on paper. Actual host inventory, Steam account branch availability and live play remain unverified. No purchase or deployment made.

## Work backward from launch

Read down to see what each outcome depends on. Execute from **0** upward. Two concurrent players is the proposed minimum test. Raise it to the intended crew size before claiming greater capacity.

| Step | What must be true | Proof needed before moving up |
|---|---|---|
| **6 · Hand over** | A friend can play without the owner available. | Repeat the finish-line scenario using only the player guide. Have a second person review the results and recovery instructions. |
| **5 · Recover** | A restart or bad update cannot strand the crew. | Reboot without desktop login. Verify automatic start and successful rejoin. Restore an off-host backup into an isolated instance and check the same terrain and balance. |
| **4 · Play together** | Only invited players enter, and changes agree across clients. | Reject a wrong password and a nonmember when using an allowlist. Connect two licensed accounts simultaneously, one off-site. Take turns sweeping and selling, compare both views, then have the owner quit and power off their PC. The other player must keep playing and reconnect alone. |
| **3 · Persist** | The server owns the world independently of any client. | One client joins a disposable world, makes a visible change and disconnects. Confirm save completion, cleanly stop, recreate the service with the same data and verify the change after rejoining. |
| **2 · Start headless** | A repeatable Linux install can load a world without a player login. | Start on a clean test directory without a monitor or Steam desktop. Record the loaded build, world, Steam registration and connection method. A running container alone fails this check. |
| **1 · Establish compatibility** | All machines can obtain a supported combination. | Record exact builds, source links, install requirements and the selected route. Resolve any mismatch before provisioning. |
| **0 · Choose host** | A candidate fits the budget and availability goal. | Compare recurring cost and upkeep. Record the initial choice and what would change it. |

## Step 0 · Choose where to host

**Start at home.** For a small private crew, the existing Linux PC avoids a recurring bill while we test the experimental server. A self-managed VPS still requires the same installation, updates, troubleshooting and save recovery. Its main advantage is that friends can play through home power or internet outages.

| Option | Monthly cost | Decision |
|---|---|---|
| Existing Linux PC | About $2.34–$5.26 for an extra 20–40 W around the clock | Preferred if it can stay awake, connected and available without disrupting other uses. |
| [OVHcloud US VPS-2](https://us.ovhcloud.com/vps/) | From $8.50 for 4 vCores, 8 GB RAM, 75 GB NVMe | First rental candidate if testing shows adequate headroom. |
| OVHcloud US VPS-3 | From $12.32 for 6 vCores, 12 GB RAM, 100 GB NVMe | Consider if measured memory demand warrants it. |

Estimates checked 23 December 2026. Home examples use 730 hours and [Dominion's typical Virginia residential rate](https://www.dominionenergy.com/virginia/rates-and-tariffs/off-peak-plan) of $0.16–$0.18/kWh. Measure extra wall power over normal use, including any time the machine would otherwise be off. Rental rates are advertised starting prices. Confirm monthly term, region, taxes, backup costs and renewal total before committing. Neither plan has been benchmarked for this game.

- [ ] Inventory the available Linux machine's architecture, OS, CPU, free RAM, disk, available container runtime and sleep settings. Record actual values before estimating capacity.
- [ ] Confirm unattended uptime and whether home outages are acceptable. If the machine cannot stay on or the crew needs independence from the home connection, select a VPS provisionally. Otherwise keep the home choice. Check compatibility before paying either way.

## Step 1 · Establish compatibility

[SteamDB](https://steamdb.info/app/5335510/depots/) lists branch 1.0.5 at build 26317497. Selected hexonMD v0.1.0-alpha.2 for an isolated trial only. See [exact versions, setup and test limits](TRIAL.md). The default Steam build remains incompatible with that adapter.

- [ ] Read the installed Steam build ID from the active library's `steamapps/appmanifest_5335510.acf` and the version shown in game. Repeat for the second player. Record OS and existing mods, especially any `version.dll`. Keep account details private.
- [x] Recheck [Steam announcements](https://steamcommunity.com/app/5335510/allnews/) for a supported dedicated host and both release feeds below for matching builds. Prefer official support if it now meets the finish line.
- [ ] Record one candidate with game version and build ID, server tag, client tag, loader or patcher versions if applicable, download sources and checksums. Confirm each player can install and remove the client component without losing their original setup.
- [ ] Confirm the permitted source of the Windows game files and whether the host needs another paid license. The Docker project describes importing owned files and using anonymous server authentication. That does not grant access to the game download. Plan for one licensed account per player. Do not purchase another copy on speculation.

**Decision** — If supported versions match, proceed to a disposable trial once implementation is authorized. If they differ, check for an officially available matching Steam branch usable by everyone. Treat older gameplay as a separate choice. Never force a version check, downgrade a live save or silently commit the crew to an older release. If no acceptable match exists, record the missing build pair and revisit on a compatible release. Developing a port would be a separate project.

## Candidate routes

Steam lists **1.1.2** on the [community hub](https://steamcommunity.com/app/5335510/). Both projects below document **1.0.5**. These are upstream reports. Neither route has passed our tests.

| Candidate | Why try it | What could rule it out |
|---|---|---|
| [hexonMD](https://github.com/hexonMD/moon-sweepers-dedicated-server) · [releases](https://github.com/hexonMD/moon-sweepers-dedicated-server/releases) | First choice if compatible. Ubuntu x86-64, Docker Compose and Wine, CPU only. Steam relay uses a server Steam ID and password with no published inbound ports by default. | Specifies build 26317497. Each PC needs its matching module. Upstream reports one live player. Simultaneous clients and the live password prompt still need proof. Check for ID changes on restart. |
| [MystifiedSky](https://github.com/MystifiedSky/moon-sweepers-dedicated-server) · [releases](https://github.com/MystifiedSky/moon-sweepers-dedicated-server/releases) | Fallback if compatible and the first option fails. In-game browser, Wine and Xvfb on Linux, matching client and server with BepInEx and game patcher. | Verify Linux startup and remote UDP query reachability. Configure access restrictions before remote testing. Never reuse the other route's connection instructions. |

## Build and operate after compatibility passes

**Steps 2–3 · Trial.** Use the host selected in step 0. Use an isolated service account, read-only source files where supported, private configuration and persistent storage with one writer per world. Document the pinned installation, readiness check, graceful stop and restart. Keep game files, saves, passwords, player IDs, connection details and raw logs outside this public repository.

**Step 4 · Validate the host.** Run a proposed 60-minute session at target concurrency including busy cleaning and selling. Measure peak memory, CPU saturation, disk growth, disconnects and visible delays. Require no crashes, unexplained disconnects or divergent progress. Keep the home host if it passes and can stay online. Consider a short billed VPS trial for capacity, connectivity or uptime problems. Size it from those measurements, obtain a spending limit first and repeat steps 2–5 there. A VPS cannot fix a build mismatch.

**Step 5 · Recovery drill.** Proposed target is at most one hour of lost progress and recovery within 30 minutes. Schedule verified, consistent off-host backups accordingly. Clean-stop archives alone leave long sessions exposed. Alert on stale backups, failed saves, low disk or repeated restart failures. Test an interrupted session on disposable data and time the restore. Stage upgrades against a copy, retaining the prior binaries, configuration and matching pre-upgrade save together. Rehearse rollback before using a valued world. If the server ID rotates, provide a private way for players to find the new ID without waiting for the owner.

**Step 6 · Release evidence.** Provide a short player guide covering install, join, rejoin and uninstall, plus an operator guide covering startup, health, saves, restore and rollback. For each step record date, build set, host type, expected result, actual result, redacted evidence and pass or blocker. Retest affected steps after changes. Only mark the server live when the final scenario passes on the chosen host.

## Scope

This project follows [MAPSL project bootstrap](https://github.com/BigCatMellow/MAPSL/blob/main/playbook/PROJECT_BOOTSTRAP.md). It covers planning for a private shared world. Work to date covers research, trial tooling and offline verification. Spending, public exposure and live save migration remain outside scope. Start with a fresh test world and keep any existing world untouched.
