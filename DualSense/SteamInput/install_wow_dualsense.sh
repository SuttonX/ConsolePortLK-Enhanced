#!/usr/bin/env bash
# Install a separate Steam Input template; never rewrite an existing layout.
set -euo pipefail

filename=controller_ps5_wow_consoleportlk.vdf
here="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
source_file="$here/$filename"

die() { printf 'Error: %s\n' "$*" >&2; exit 1; }

[[ -f "$source_file" ]] || die "Put $filename in the same folder as this script."
if (( $# > 1 )); then
  die "Usage: bash $(basename "$0") [Steam root directory]"
fi

if command -v pgrep >/dev/null && pgrep -u "$(id -u)" -x steam >/dev/null; then
  die "Exit Steam fully (Steam > Exit), then run this script again."
fi

if (( $# == 1 )); then
  roots=("$1")
else
  roots=("$HOME/.local/share/Steam" "$HOME/.steam/steam" "$HOME/.steam/root" "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam")
fi

declare -a found=()
for root in "${roots[@]}"; do
  [[ -d "$root/controller_base/templates" ]] || continue
  canonical="$(cd -- "$root/controller_base/templates" && pwd -P)"
  unique=1
  for candidate in "${found[@]}"; do
    if [[ "$candidate" == "$canonical" ]]; then unique=0; break; fi
  done
  if (( unique )); then found+=("$canonical"); fi
done
if (( ${#found[@]} == 0 )); then
  die "Steam template directory not found. Run again with your Steam root as the argument."
elif (( ${#found[@]} > 1 )); then
  printf 'Multiple Steam installations found; run again with the correct Steam root:\n' >&2
  for candidate in "${found[@]}"; do printf '  %s\n' "${candidate%/controller_base/templates}" >&2; done
  exit 1
fi

target="${found[0]}/$filename"
if [[ -L "$target" ]]; then
  die "Destination is a symlink; refusing to overwrite it: $target"
fi
if [[ -e "$target" ]]; then
  if [[ -f "$target" ]] && cmp -s -- "$source_file" "$target"; then
    printf 'Already installed: %s\n' "$target"
  else
    die "A different file already exists at $target. Move it to a backup location before retrying."
  fi
else
  # Noclobber protects a file created concurrently.
  (set -o noclobber; cat -- "$source_file" > "$target") || die "Could not install template: $target"
  cmp -s -- "$source_file" "$target" || die "Installed copy did not match the source."
  printf 'Installed new template: %s\n' "$target"
fi

printf '\nStart Steam, open WoW > Controller Layout > Browse Layouts > Templates.\n'
printf 'Select "WoW 3.3.5 ConsolePortLK - DualSense" and Apply Layout.\n'
printf 'No existing templates or active profiles were modified.\n'
