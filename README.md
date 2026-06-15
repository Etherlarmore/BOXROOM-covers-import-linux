# BOXROOM-covers-import-linux
Bash script that fixes missing BOXROOM game covers on Linux.

BOXROOM’s built-in artwork wizard may not work under Proton because it depends on a Windows/WebView2 flow. This script works around that by copying Steam’s already-cached cover art into BOXROOM’s expected cache directory.

It copies Steam’s:

```text
library_600x900.jpg
```

If `library_600x900.jpg` is not fount, then it tries to detect
```text
<hash>/library_capsule.jpg
```

to BOXROOM’s:

```text
boxart.jpg
```

Existing `boxart.jpg` files are not overwritten.

## Requirements

* Linux
* Steam
* BOXROOM installed and launched at least once through Proton
* Bash

## Default paths

Steam artwork cache:

```text
~/.local/share/Steam/appcache/librarycache
```

BOXROOM cache:

```text
~/.local/share/Steam/steamapps/compatdata/4335460/pfx/drive_c/users/steamuser/AppData/LocalLow/NestedLoop/BOXROOM/steam_cache_v2
```

BOXROOM Steam app ID:

```text
4335460
```

## Usage

Make the script executable:

```bash
chmod +x repair-boxroom-covers.sh
```

Preview changes first:

```bash
./repair-boxroom-covers.sh --dry-run
```

Apply the fix:

```bash
./repair-boxroom-covers.sh
```

## Custom paths

If your Steam install uses another path, pass it manually:

```bash
./repair-boxroom-covers.sh \
  --steam-cache "$HOME/.steam/steam/appcache/librarycache" \
  --boxroom-cache "$HOME/.steam/steam/steamapps/compatdata/4335460/pfx/drive_c/users/steamuser/AppData/LocalLow/NestedLoop/BOXROOM/steam_cache_v2"
```

## Options

```text
--steam-cache PATH      Path to Steam's artwork cache
--boxroom-cache PATH    Path to BOXROOM's steam_cache_v2 directory
--dry-run               Show what would be copied without copying files
-h, --help              Show help
```

## Troubleshooting

If BOXROOM’s cache is not found, launch BOXROOM once through Proton and try again.

To locate the cache manually:

```bash
find "$HOME/.local/share/Steam/steamapps/compatdata" \
  -path "*/AppData/LocalLow/NestedLoop/BOXROOM/steam_cache_v2" \
  -type d
```

If many games show `[NO COVER]`, Steam may not have downloaded those covers locally yet. Open your Steam library and scroll through the affected games, then run the script again.

## Safety

The script:

* does not overwrite existing BOXROOM covers
* does not delete files
* does not modify Steam files
* supports `--dry-run`

## Credits 

[MidgetBrony/BOXROOM-CoverArt-Fixer](https://github.com/MidgetBrony/BOXROOM-CoverArt-Fixer) for making the powershell script, that bash script was based off

## License

MIT License.

## Disclaimer

Unofficial community workaround. Not affiliated with BOXROOM, Nested Loop, Valve, Steam, or Proton.