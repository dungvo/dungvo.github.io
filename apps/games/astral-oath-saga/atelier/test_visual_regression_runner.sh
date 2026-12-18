#!/usr/bin/env bash
# Contract test for run_visual_regression.sh; no Godot required.
set -euo pipefail
runner="$(cd "$(dirname "$0")" && pwd)/run_visual_regression.sh"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cat > "$tmp/godot" <<'EOF'
#!/usr/bin/env bash
if [[ "$1" == --version ]]; then
  echo "${FAKE_VERSION:-4.4.1.stable.official}"
  exit 0
fi
echo "$*" >> "$CALLS"
case "$*" in
  *--import*) [[ "${MODE:-ok}" != import_fail ]] || exit 7 ;;
  *--script*)
    case "${MODE:-ok}" in
      script_error) echo 'SCRIPT ERROR: synthetic regression' ;;
      script_fail) exit 9 ;;
    esac ;;
esac
EOF
chmod +x "$tmp/godot"
export GODOT_BIN="$tmp/godot" CALLS="$tmp/calls"
check() {
  local mode="$1" expected="$2" count="$3" version="$4" status=0
  : > "$CALLS"
  MODE="$mode" FAKE_VERSION="$version" bash "$runner" > "$tmp/log" 2>&1 || status=$?
  if [[ "$status" != "$expected" || "$(wc -l < "$CALLS" | tr -d ' ')" != "$count" ]]; then
    cat "$tmp/log"
    echo "FAIL $mode: status=$status expected=$expected" >&2
    exit 1
  fi
  echo "PASS $mode ($version)"
}
check ok 0 2 4.4.1.stable.official
check ok 2 0 4.5.stable.official
check import_fail 7 1 4.4.1.stable.official
check script_error 1 2 4.4.1.stable.official
check script_fail 9 2 4.4.1.stable.official
