#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
mkdir -p "$ROOT/build"
for asset in \
  "$ROOT/game/assets/backgrounds/hub-world.webp" \
  "$ROOT/game/assets/backgrounds/hub-world-desktop.webp" \
  "$ROOT/game/assets/backgrounds/campaign-route.webp" \
  "$ROOT/game/assets/ui/button-ashen.png" \
  "$ROOT/game/assets/ui/panel-ashen.png" \
  "$ROOT/game/assets/ui/circle-button.png" \
  "$ROOT/game/assets/ui/frame-common.png" \
  "$ROOT/game/assets/ui/frame-uncommon.png" \
  "$ROOT/game/assets/ui/frame-rare.png" \
  "$ROOT/game/assets/ui/frame-epic.png" \
  "$ROOT/game/assets/ui/frame-legendary.png"; do
  if [ ! -f "$asset" ]; then echo "Missing asset: $asset" >&2; exit 1; fi
done
${CXX:-g++} -std=c++17 -Wall -Wextra -Werror -I"$ROOT/src" \
  "$ROOT/tests/core_tests.cpp" "$ROOT/src/core/battle.cpp" -o "$ROOT/build/core-tests"
"$ROOT/build/core-tests"
