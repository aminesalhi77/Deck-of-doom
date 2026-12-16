#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
CPP_DIR="$ROOT/third_party/godot-cpp"
CPP_COMMIT=d5cc777a89d899665fb61f1650ef0dc0cf6488c4

if [ ! -f "$CPP_DIR/SConstruct" ]; then
  mkdir -p "$ROOT/third_party"
  TMP=$(mktemp)
  trap 'rm -f "$TMP"' EXIT HUP INT TERM
  curl -fL --retry 3 "https://codeload.github.com/godotengine/godot-cpp/tar.gz/$CPP_COMMIT" -o "$TMP"
  mkdir -p "$CPP_DIR"
  tar -xzf "$TMP" -C "$CPP_DIR" --strip-components=1
fi

printf 'godot-cpp ready: %s\n' "$CPP_COMMIT"
