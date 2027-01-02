#!/bin/zsh
set -eu
cd "${0:A:h}"
engine="$(command -v godot || true)"
for app in "../../../../../../Godot.app" "../../../../../Godot.app" /Applications/Godot.app "$HOME/Applications/Godot.app"; do
  if [[ -x "$app/Contents/MacOS/Godot" ]]; then
    engine="$app/Contents/MacOS/Godot"
    break
  fi
done
if [[ -z "$engine" ]]; then
  echo "Cần có Godot 4.8 trong Applications hoặc trên PATH."
  exit 1
fi
temp="$(mktemp -d)"
trap 'rm -f "$temp/Journey.pck"; rmdir "$temp"' EXIT
gzip -dc journey.bin >"$temp/Journey.pck"
root_args=()
if [[ "${1:-}" == "--full-story" ]]; then
  shift
else
  root_args+=(--root-preview)
fi
"$engine" --main-pack "$temp/Journey.pck" "$@" -- "${root_args[@]}"
