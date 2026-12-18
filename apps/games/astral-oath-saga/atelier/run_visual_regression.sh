#!/usr/bin/env bash
# Run from any directory; requires Godot 4.4.1 and GNU timeout.
set -euo pipefail
cd "$(dirname "$0")"
engine="${GODOT_BIN:-godot}"
version="$("$engine" --version)"
case "$version" in
  4.4.1.stable*) ;;
  *) echo "Expected Godot 4.4.1 stable, got $version" >&2; exit 2 ;;
esac
command -v timeout >/dev/null
run_checked() {
  local log status=0
  log="$(mktemp)"
  timeout 120 "$engine" --headless --path . "$@" >"$log" 2>&1 || status=$?
  cat "$log"
  if grep -Eq 'SCRIPT ERROR:|ERROR:|Parse Error:' "$log"; then
    status=1
  fi
  rm -f "$log"
  return "$status"
}
run_checked --editor --import
run_checked --script res://test_visual_preview_smoke.gd
