#!/usr/bin/env bash
# Read-only by default. Prepare and start are separate, explicit operations.
set -euo pipefail
umask 077
pin=5132f8a5e755da84b3eb62279f32c951badf972d
project=moon-private-trial
root=$HOME/.local/share/moon-private-trial
repo=$root/upstream
tag=v0.1.0-alpha.2

fail() { echo "$*" >&2; exit 1; }
host_check() {
    local bad=0
    uname -sm
    grep '^PRETTY_NAME=' /etc/os-release || true
    LC_ALL=C lscpu 2>/dev/null | grep -m1 "^Model name:" || true
    if command -v gsettings >/dev/null; then
        printf "Desktop AC idle action: "
        gsettings get org.cinnamon.settings-daemon.plugins.power sleep-inactive-ac-type 2>/dev/null || echo unknown
    fi
    printf 'Available CPU threads: '; nproc
    free -h | head -2
    df -h "$HOME" | awk 'NR==2 {print "Home disk available:", $4}'
    [[ $(uname -sm) == 'Linux x86_64' ]] || bad=1
    for tool in git python3 docker; do
        command -v "$tool" >/dev/null || { echo "Missing $tool"; bad=1; }
    done
    if command -v docker >/dev/null; then
        docker compose version || bad=1
        if [[ $(docker context inspect --format '{{.Endpoints.docker.Host}}' 2>/dev/null) != unix://* || -n ${DOCKER_HOST:-} ]]; then
            echo 'Select a local Docker socket and unset DOCKER_HOST.'
            bad=1
        elif ! docker info --format '{{.OSType}} {{.Architecture}}' 2>/dev/null | grep -Ex 'linux (amd64|x86_64)'; then
            echo 'Local Linux x86-64 Docker engine unavailable.'
            bad=1
        fi
    fi
    (( bad == 0 )) || fail 'Host prerequisites incomplete.'
    echo 'Host tools available. Verify power settings and uptime separately.'
}
game_check() {
    local src=$1
    for file in MoonSweepers.exe GameAssembly.dll MoonSweepers_Data/il2cpp_data/Metadata/global-metadata.dat; do
        [[ -f "$src/$file" ]] || fail "Missing $file"
    done
    [[ ! -e $src/version.dll && ! -e $src/BepInEx ]] || fail 'Use a clean copy without mods.'
    [[ $(sha256sum < "$src/GameAssembly.dll" | cut -d' ' -f1) == 14f711a6a3b1b7cd803a03f85cc6c6201c5b546ab9b90329533f5cb8ae2e7f13 ]] || fail 'Build mismatch. Need 1.0.5 build 26317497.'
    [[ $(od -An -N8 -tx1 "$src/MoonSweepers_Data/il2cpp_data/Metadata/global-metadata.dat" | tr -d '[:space:]') == af1bb1fa6c000000 ]] || fail 'Wrong metadata.'
    echo 'Game assembly and metadata match.'
}
verify_repo() {
    [[ $(git -C "$repo" rev-parse HEAD) == "$pin" ]] || fail 'Unexpected source revision.'
    git -C "$repo" diff --quiet HEAD -- || fail 'Tracked upstream files changed.'
}
compose() {
    (cd "$repo" && docker compose -p "$project" --env-file .server.env -f compose.server.yaml -f ../trial.yaml "$@")
}
case ${1:-check} in
    check) host_check ;;
    game) game_check "${2:?Specify a clean Windows game folder}" ;;
    prepare)
        host_check
        src=$(realpath "${2:?Specify a clean Windows game folder}")
        game_check "$src"
        [[ $src != *'$'* && $src != *$'\n'* ]] || fail 'Use a simple source path.'
        mkdir -p "$root"
        [[ ! -e $repo/.server.env ]] || fail 'Existing configuration preserved.'
        if [[ ! -e $repo ]]; then
            git clone --depth 1 --branch "$tag" https://github.com/hexonMD/moon-sweepers-dedicated-server.git "$repo"
        fi
        verify_repo
        read -r -p 'Allowed SteamID64s, comma separated: ' ids
        [[ $ids =~ ^[0-9]{17}(,[0-9]{17})*$ ]] || fail 'A private allowlist is required.'
        printf 'services:\n  server:\n    image: moon-private-trial:local\n' > "$root/trial.yaml"
        python3 "$repo/scripts/server_setup.py" --game-source "$src" --steam-ids "$ids" --timezone America/New_York > /dev/null
        echo 'Prepared. Read the password privately in ~/.local/share/moon-private-trial/upstream/.server.env'
        ;;
    start|status|stop|save)
        # Never let shell overrides silently replace the trial configuration.
        for key in ${!MOON_@}; do unset "$key"; done
        host_check
        verify_repo
        [[ -s $repo/.server.env ]] || fail 'Run prepare first.'
        case $1 in
            start)
                [[ $(grep -Ec '^[[:space:]]*(export[[:space:]]+)?MOON_ALLOWED_STEAM_IDS([[:space:]=:]|$)' "$repo/.server.env") == 1 ]] || fail 'Ambiguous allowlist.'
                grep -Eq '^MOON_ALLOWED_STEAM_IDS=[0-9]{17}(,[0-9]{17})*$' "$repo/.server.env" || fail 'Missing allowlist.'
                compose up -d --build ;;
            stop) compose stop ;;
            status|save) compose exec -T server /opt/moon/bin/entrypoint "$1" ;;
        esac ;;
    *) fail 'Use check, game DIR, prepare DIR, start, status, save or stop.' ;;
esac
