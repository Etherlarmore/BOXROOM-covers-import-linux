#!/usr/bin/env bash
set -u

# BOXROOM Missing Cover Repair
# Copies Steam's library_600x900.jpg to BOXROOM's boxart.jpg
# ONLY if boxart.jpg does not already exist

BOXROOM_APPID="4335460"

default_steam_root="$HOME/.local/share/Steam"
default_steam_cache="$default_steam_root/appcache/librarycache"
default_boxroom_cache="$default_steam_root/steamapps/compatdata/$BOXROOM_APPID/pfx/drive_c/users/steamuser/AppData/LocalLow/NestedLoop/BOXROOM/steam_cache_v2"

steam_cache="$default_steam_cache"
boxroom_cache="$default_boxroom_cache"
dry_run=0

usage() {
    cat <<EOF
Usage:
  $(basename "$0") [options]

Options:
  --steam-cache PATH     Steam library artwork cache.
                         Default: $default_steam_cache

  --boxroom-cache PATH   BOXROOM steam_cache_v2 directory.
                         Default: $default_boxroom_cache

  --dry-run              Show what would be copied, but do not copy files.

  -h, --help             Show this help.

Example:
  $(basename "$0")

Example with custom paths:
  $(basename "$0") \\
    --steam-cache "\$HOME/.steam/steam/appcache/librarycache" \\
    --boxroom-cache "\$HOME/.local/share/Steam/steamapps/compatdata/$BOXROOM_APPID/pfx/drive_c/users/steamuser/AppData/LocalLow/NestedLoop/BOXROOM/steam_cache_v2"
EOF
}

# Handling args
while [[ $# -gt 0 ]]; do
    case "$1" in
        --steam-cache)
            [[ $# -ge 2 ]] || { echo "Missing value for --steam-cache"; exit 1; }
            steam_cache="$2"
            shift 2
            ;;
        --boxroom-cache)
            [[ $# -ge 2 ]] || { echo "Missing value for --boxroom-cache"; exit 1; }
            boxroom_cache="$2"
            shift 2
            ;;
        --dry-run)
            dry_run=1
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "Unknown argument: $1"
            echo
            usage
            exit 1
            ;;
    esac
done

# Expand leading ~ if someone passes it inside quotes.
steam_cache="${steam_cache/#\~/$HOME}"
boxroom_cache="${boxroom_cache/#\~/$HOME}"

if [[ ! -d "$steam_cache" ]]; then
    echo "Steam cache not found:"
    echo "  $steam_cache"
    exit 1
fi

if [[ ! -d "$boxroom_cache" ]]; then
    echo "BOXROOM cache not found:"
    echo "  $boxroom_cache"
    echo
    echo "Expected default path:"
    echo "  $default_boxroom_cache"
    echo
    echo "Make sure BOXROOM has been launched at least once through Proton."
    exit 1
fi

echo "Steam cache:   $steam_cache"
echo "BOXROOM cache: $boxroom_cache"

if (( dry_run )); then
    echo "Mode:          dry run"
fi

echo

copied=0
skipped=0
missing=0

for game_dir in "$boxroom_cache"/*; do
    [[ -d "$game_dir" ]] || continue

    app_id="$(basename "$game_dir")"
    box_art="$game_dir/boxart.jpg"

    # Leave existing artwork alone
    if [[ -f "$box_art" ]]; then
        echo "[SKIPPED] $app_id already has boxart.jpg"
        ((skipped++))
        continue
    fi

    steam_folder="$steam_cache/$app_id"

    if [[ ! -d "$steam_folder" ]]; then
        echo "[NO STEAM CACHE] $app_id"
        ((missing++))
        continue
    fi

    cover="$(find "$steam_folder" -type f -name "library_600x900.jpg" -print -quit 2>/dev/null)"

    if [[ -n "$cover" ]]; then
        if (( dry_run )); then
            echo "[WOULD COPY] $app_id"
            echo "  from: $cover"
            echo "  to:   $box_art"
        else
            cp -- "$cover" "$box_art"
            echo "[COPIED] $app_id"
        fi

        ((copied++))
    else
        echo "[NO COVER] $app_id"
        ((missing++))
    fi
done

echo
echo "========== SUMMARY =========="
if (( dry_run )); then
    echo "Would copy: $copied"
else
    echo "Copied : $copied"
fi
echo "Skipped: $skipped"
echo "Missing: $missing"
echo "============================="
