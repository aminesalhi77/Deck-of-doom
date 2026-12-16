#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
GODOT=${GODOT_BIN:-}
if [ -z "$GODOT" ] && [ -n "${1:-}" ] && [ "${1#-}" = "$1" ]; then
  GODOT=$1
  shift
fi
if [ -z "$GODOT" ]; then
  if command -v godot4 >/dev/null 2>&1; then GODOT=$(command -v godot4); fi
  if [ -z "$GODOT" ] && command -v godot >/dev/null 2>&1; then GODOT=$(command -v godot); fi
  if [ -z "$GODOT" ] && command -v godot4.3 >/dev/null 2>&1; then GODOT=$(command -v godot4.3); fi
fi
if [ -z "$GODOT" ]; then
  echo 'Godot 4.3+ was not found. Pass its path to this script or set GODOT_BIN.' >&2
  exit 1
fi
"$ROOT/scripts/build.sh"
# Always refresh imports so a pull that adds assets also works in an existing checkout.
"$GODOT" --headless --editor --path "$ROOT/game" --import
exec "$GODOT" --path "$ROOT/game" "$@"
