#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME=$tmp
src="$tmp/test game"
meta="$src/MoonSweepers_Data/il2cpp_data/Metadata"
mkdir -p "$meta" "$tmp/bin"
reject() {
    if bash moon.sh "$@" >"$tmp/log" 2>&1; then echo "Unexpected success: $1"; exit 1; fi
    grep -q "$reason" "$tmp/log"
}
reason='Missing MoonSweepers' reject game "$src"
touch "$src/MoonSweepers.exe" "$src/GameAssembly.dll" "$meta/global-metadata.dat"
reason='Build mismatch' reject game "$src"
touch "$src/version.dll"
reason='clean copy' reject game "$src"
rm "$src/version.dll"
# Fake external programs for control-flow tests only. Never call a real Docker engine.
cat > "$tmp/bin/docker" <<'MOCK'
#!/bin/bash
case "$1" in
    context) echo unix:///var/run/docker.sock ;;
    info) echo 'linux x86_64' ;;
    compose) echo "$*" >> "$HOME/calls" ;;
    *) exit 1 ;;
esac
MOCK
echo 'echo 14f711a6a3b1b7cd803a03f85cc6c6201c5b546ab9b90329533f5cb8ae2e7f13' > "$tmp/bin/sha256sum"
echo 'if [[ $3 == rev-parse ]]; then echo 5132f8a5e755da84b3eb62279f32c951badf972d; fi' > "$tmp/bin/git"
chmod +x "$tmp/bin/"*
export PATH="$tmp/bin:$PATH"
unset DOCKER_HOST
reason='Wrong metadata' reject game "$src"
printf '\xaf\x1b\xb1\xfa\x6c\x00\x00\x00' > "$meta/global-metadata.dat"
bash moon.sh game "$src"
DOCKER_HOST=tcp://invalid reason='local Docker socket' reject check
repo=$HOME/.local/share/moon-private-trial/upstream
mkdir -p "$repo"
echo MOON_ALLOWED_STEAM_IDS= > "$repo/.server.env"
reason='Existing configuration' reject prepare "$src"
reason='Missing allowlist' reject start
! grep -q 'up -d' "$tmp/calls" || exit 1
echo MOON_ALLOWED_STEAM_IDS=76561198000000000 > "$repo/.server.env"
echo MOON_ALLOWED_STEAM_IDS= >> "$repo/.server.env"
reason='Ambiguous allowlist' reject start
sed -i '2d' "$repo/.server.env"
for op in start status save stop; do bash moon.sh "$op" >/dev/null; done
for suffix in 'up -d --build' 'entrypoint status' 'entrypoint save' 'yaml stop'; do
    grep -q "compose -p moon-private-trial .*$suffix$" "$tmp/calls"
done
echo 'Offline checks passed.'
