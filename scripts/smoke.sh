#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
GODOT=${GODOT_BIN:-${1:-}}
if [ -z "$GODOT" ]; then
  if command -v godot4 >/dev/null 2>&1; then GODOT=$(command -v godot4); fi
  if [ -z "$GODOT" ] && command -v godot >/dev/null 2>&1; then GODOT=$(command -v godot); fi
  if [ -z "$GODOT" ] && command -v godot4.3 >/dev/null 2>&1; then GODOT=$(command -v godot4.3); fi
fi
if [ -z "$GODOT" ]; then echo 'Godot 4.3+ not found.' >&2; exit 1; fi
"$ROOT/scripts/build.sh"
"$GODOT" --headless --editor --path "$ROOT/game" --import
"$GODOT" --headless --path "$ROOT/game" -- --smoke --desktop
"$GODOT" --headless --path "$ROOT/game" -- --smoke --portrait
