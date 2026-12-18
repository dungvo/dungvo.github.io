#!/usr/bin/env bash
# PROPOSED: run real Godot regression and existing Lab suites before export.
set -euo pipefail
cd "$(dirname "$0")"
engine="${GODOT_BIN:-godot}"
bash ./run_visual_regression.sh
for suite in test_skill.gd test_legacy.gd test_bout.gd; do
  log="$(mktemp)"
  status=0
  timeout 120 "$engine" --headless --path . --script "res://$suite" >"$log" 2>&1 || status=$?
  cat "$log"
  if grep -Eq 'SCRIPT ERROR:|ERROR:|Parse Error:' "$log"; then
    status=1
  fi
  rm -f "$log"
  if (( status != 0 )); then
    echo "FAIL $suite ($status)" >&2
    exit "$status"
  fi
  echo "PASS $suite"
done
echo "PASS: presentation smoke and three Lab suites"
