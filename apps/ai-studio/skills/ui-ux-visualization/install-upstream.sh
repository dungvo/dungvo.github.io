#!/bin/sh
# Run explicitly in a trusted local environment; does not execute upstream code.
set -eu
dest="${1:?Usage: sh install-upstream.sh /path/to/new-checkout}"
test ! -e "$dest"
git clone https://github.com/viettranx/3dviz-pro-max.git "$dest"
git -C "$dest" checkout --detach d077e0e68915c25be8e71d74684d3144fd1c2aca
test "$(git -C "$dest" rev-parse HEAD)" = "d077e0e68915c25be8e71d74684d3144fd1c2aca"
test -f "$dest/skills/3dviz-pro-max/SKILL.md"
printf '%s\n' "Read $dest/skills/3dviz-pro-max/SKILL.md and LICENSE before use."
