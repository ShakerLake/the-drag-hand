#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/game" "$tmp/data"
cp -R project.godot main.tscn art fonts sound src tests "$tmp/game/"
cd "$tmp/game"
export XDG_DATA_HOME="$tmp/data"
godot --headless --import
for suite in ${SUITES:-smoke camp_guard save_guard herd_guard watch_rules sky day field search loyalty layout ledger rustle scenery stampede}; do
  echo "Testing $suite"
  TRAIL_TEST=1 XDG_DATA_HOME="$(mktemp -d "$tmp/test.XXXXXX")" timeout 180 godot --headless --script "tests/$suite.gd" 2>&1 | tee "$tmp/$suite.log"
  # Godot exits 0 after a script error inside a callback such as _draw. Fail on it here.
  if grep -qE "SCRIPT ERROR|Parse Error" "$tmp/$suite.log"; then
    echo "Script error in $suite"
    exit 1
  fi
done
