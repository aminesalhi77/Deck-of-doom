#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
"$ROOT/scripts/setup.sh"
cd "$ROOT"
if [ -z "${JOBS:-}" ]; then
  JOBS=$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 2)
  if [ "$JOBS" -gt 4 ]; then JOBS=4; fi
fi
if command -v scons >/dev/null 2>&1; then
  scons -j"$JOBS" platform=linux target=template_debug "$@"
else
  python3 -m SCons -j"$JOBS" platform=linux target=template_debug "$@"
fi
