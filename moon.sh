#!/usr/bin/env bash
set -euo pipefail
umask 077
root=$HOME/.local/share/moon-trial-27596448
url=https://github.com/MarsPatrick/moon-sweepers-dedicated-server/releases/download/v0.2.7
build=27596448
name=moon-private-27596448
fail() { echo "$*" >&2; exit 1; }

local_engine() {
    [[ -z ${DOCKER_HOST:-} && $(docker context inspect --format '{{.Endpoints.docker.Host}}') == unix://* ]] || fail 'Select local Docker.'
    docker info --format '{{.OSType}} {{.Architecture}}' | grep -Ex 'linux (amd64|x86_64)' || fail 'Need local x86-64 Docker.'
}
host_check() {
    uname -sm
    grep '^PRETTY_NAME=' /etc/os-release || true
    grep -m1 'model name' /proc/cpuinfo || true
    free -h
    df -h "$HOME" | awk 'NR==2 {print "Home disk available:", $4}'
    if command -v gsettings >/dev/null; then
        gsettings get org.cinnamon.settings-daemon.plugins.power sleep-inactive-ac-type 2>/dev/null || echo 'Idle action unknown'
    fi
    for tool in curl unzip sha256sum python3 docker; do command -v "$tool" >/dev/null || fail "Missing $tool"; done
    local_engine
    [[ $(id -u) == 1000 ]] || fail 'Bundle writes as UID 1000. Review bind mount ownership first.'
}
game_check() {
    local game=$1 manifest=$2 key expected
    for file in MoonSweepers.exe GameAssembly.dll MoonSweepers_Data/il2cpp_data/Metadata/global-metadata.dat; do
        [[ -s "$game/$file" ]] || fail "Missing $file"
    done
    for file in BepInEx dotnet version.dll winhttp.dll doorstop_config.ini; do
        [[ ! -e "$game/$file" ]] || fail 'Use an unmodified Windows copy.'
    done
    [[ -f $manifest ]] || fail 'Missing local Steam manifest.'
    for key in appid buildid; do
        expected=$build
        if [[ $key == appid ]]; then expected=5335510; fi
        [[ $(awk -F'"' -v key="$key" 'tolower($2)==key {print $4}' "$manifest") == "$expected" ]] || fail "Unexpected $key. Require Moon Sweepers public build $build."
    done
    echo "Manifest matches $build. Verify the in-game version separately."
}
download() {
    local file=$1 hash
    curl -fsSL --proto '=https' "$url/$file.sha256" -o "$file.sha256"
    read -r hash _ < "$file.sha256"
    [[ $hash =~ ^[0-9a-f]{64}$ ]] || fail 'Invalid release checksum.'
    curl -fsSL --proto '=https' "$url/$file" -o "$file"
    printf '%s  %s\n' "$hash" "$file" | sha256sum -c -
}
case ${1:-check} in
    check) host_check ;;
    game|prepare)
        src=$(realpath "${2:?Supply the Windows game folder}")
        game_check "$src" "${3:?Supply appmanifest_5335510.acf}"
        [[ $1 == prepare ]] || exit 0
        host_check
        [[ ! -e $root && $root != "$src/"* ]] || fail 'Use a fresh trial directory outside the game.'
        [[ -z $(find "$src" -type l -print -quit) ]] || fail 'Use a standalone copy without symlinks.'
        read -r -p 'Allowed SteamID64s, comma separated: ' ids
        [[ $ids =~ ^[0-9]{17}(,[0-9]{17}){0,14}$ ]] || fail 'Private allowlist required.'
        mkdir -p "$(dirname "$root")"
        tmp=$(mktemp -d "$root.tmp.XXXXXXXX")
        trap 'rm -rf -- "$tmp"' EXIT
        cd "$tmp"
        download moon-ds-docker.zip
        download moon-client.zip
        unzip -q moon-ds-docker.zip -d bundle
        [[ $(cat bundle/VERSION.txt) == 0.2.7 ]] || fail 'Unexpected server version.'
        chmod -R a+rX bundle
        docker build -t "$name:0.2.7" bundle
        mkdir game data
        cp -r -- "$src/." game/
        printf 'MOON_ALLOWED_STEAM_IDS=%s\n' "$ids" > private.env
        printf 'MOON_SERVER_PASSWORD=' >> private.env
        od -An -N24 -tx1 /dev/urandom | tr -d '[:space:]' >> private.env
        printf '\n' >> private.env
        sha256sum game/GameAssembly.dll game/MoonSweepers.exe > game.sha256
        mv -T "$tmp" "$root"
        trap - EXIT
        echo "Prepared isolated trial in $root. No server running."
        ;;
    start)
        local_engine
        cd "$root"
        sha256sum -c game.sha256
        grep -Exq 'MOON_ALLOWED_STEAM_IDS=[0-9]{17}(,[0-9]{17}){0,14}' private.env || fail 'Missing allowlist.'
        grep -Exq 'MOON_SERVER_PASSWORD=[a-f0-9]{48}' private.env || fail 'Missing password.'
        [[ $(awk 'END{print NR}' private.env) == 2 ]] || fail 'Unexpected settings.'
        bind=${MOON_LAN_IP:-127.0.0.1}
        if [[ $bind != 127.0.0.1 ]]; then
            python3 - "$bind" <<'PYIP'
import ipaddress, sys
ip = ipaddress.IPv4Address(sys.argv[1])
if not any(ip in ipaddress.ip_network(net) for net in ('10.0.0.0/8','172.16.0.0/12','192.168.0.0/16')):
    sys.exit('Use a private LAN address.')
PYIP
            ip -o -4 addr show | awk '{print $4}' | cut -d/ -f1 | grep -Fx "$bind" >/dev/null || fail 'LAN IP must belong to this host.'
        fi
        docker run -d --rm --name "$name" --stop-timeout 150 --env-file private.env \
            -p "$bind:27025:27025/udp" -p "$bind:27026:27026/udp" \
            -v "$root/game:/srv/moon/game" -v "$root/data:/srv/moon/data" "$name:0.2.7"
        ;;
    status|save|backup) local_engine; docker exec "$name" /opt/moon/moon-ds send "$1" ;;
    logs) local_engine; docker logs --tail 80 "$name" ;;
    stop) local_engine; docker stop -t 150 "$name" ;;
    *) fail 'Use check, game DIR MANIFEST, prepare DIR MANIFEST, start, logs, status, save, backup or stop.' ;;
esac
