#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME=$tmp
src="$tmp/Moon Sweepers"
acf=$tmp/appmanifest_5335510.acf
mkdir -p "$tmp/bin" "$src/MoonSweepers_Data/il2cpp_data/Metadata"
for f in MoonSweepers.exe GameAssembly.dll MoonSweepers_Data/il2cpp_data/Metadata/global-metadata.dat; do echo fixture > "$src/$f"; done
reject() {
    if bash moon.sh "$@" > "$tmp/out" 2>&1; then echo "Unexpected success: $1"; exit 1; fi
    grep -Fq "$reason" "$tmp/out"
}
printf '"appid" "5335510"\n"buildid" "26317497"\n' > "$acf"
reason='Unexpected buildid' reject prepare "$src" "$acf"
sed -i s/26317497/27596448/ "$acf"
bash moon.sh game "$src" "$acf"
touch "$src/version.dll"
reason='unmodified' reject game "$src" "$acf"
rm "$src/version.dll"
cat > "$tmp/bin/docker" <<'MOCK'
#!/bin/bash
echo "$*" >> "$HOME/calls"
case $1 in
 context) echo unix:///var/run/docker.sock ;;
 info) echo 'linux x86_64' ;;
esac
MOCK
cat > "$tmp/bin/curl" <<'MOCK'
#!/bin/bash
case ${!#} in
 *.sha256) sha256sum "$HOME/bundle.zip" > "${!#}" ;;
 *) cp "$HOME/bundle.zip" "${!#}" ;;
esac
MOCK
echo 'echo 1000' > "$tmp/bin/id"
chmod +x "$tmp/bin/"*
export PATH="$tmp/bin:$PATH"
unset DOCKER_HOST MOON_LAN_IP
python3 -c 'import zipfile,os; zipfile.ZipFile(os.environ["HOME"]+"/bundle.zip","w").writestr("VERSION.txt","0.2.7")'
bash moon.sh prepare "$src" "$acf" <<< 76561198000000000 >/dev/null
root=$HOME/.local/share/moon-trial-27596448
reason='fresh trial' reject prepare "$src" "$acf"
for op in start status save backup stop; do bash moon.sh "$op" >/dev/null; done
grep -q '127.0.0.1:27026:27026/udp' "$tmp/calls"
grep -q 'stop -t 150' "$tmp/calls"
MOON_LAN_IP=0.0.0.0 reason="private LAN" reject start
echo MOON_ALLOWED_STEAM_IDS= >> "$root/private.env"
reason='Unexpected settings' reject start
echo modified >> "$root/game/GameAssembly.dll"
reason='FAILED' reject start
[[ $(grep -c '^run ' "$tmp/calls") == 1 ]]
echo 'Offline checks passed.'
