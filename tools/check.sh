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
for suite in smoke camp_guard save_guard herd_guard watch_rules sky day field search loyalty; do
  echo "Testing $suite"
  TRAIL_TEST=1 XDG_DATA_HOME="$(mktemp -d "$tmp/test.XXXXXX")" godot --headless --script "tests/$suite.gd"
done
