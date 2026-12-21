#!/usr/bin/env python3
"""Pack Motion Canvas' four 512 px renders for the promo and Godot runtime."""
from pathlib import Path
import sys

from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
PROJECT = ROOT / "tools" / "visual-prototype"
OUTPUT = PROJECT / "output"
PROMO_ATLAS = PROJECT / "promo" / "assets" / "fx" / "cleave-sequence.png"
GODOT_ATLAS = ROOT / "assets" / "production" / "fx" / "burst-cleave.png"
FRAME_SIZE = (512, 512)
RUNTIME_FRAME_SIZE = (128, 128)
FRAME_COUNT = 4


def exported_frames() -> list[Path]:
    frames = sorted(
        OUTPUT.rglob("*.png"),
        key=lambda path: [int(part) if part.isdigit() else part.lower()
                          for part in path.relative_to(OUTPUT).as_posix().split("/")],
    )
    if len(frames) < FRAME_COUNT:
        raise RuntimeError(
            f"Found {len(frames)} Motion Canvas frame(s) under {OUTPUT}; expected at least {FRAME_COUNT}."
        )
    return frames[:FRAME_COUNT]


def load_frame(path: Path) -> Image.Image:
    image = Image.open(path).convert("RGBA")
    if image.size != FRAME_SIZE:
        raise RuntimeError(f"{path} is {image.size}, expected {FRAME_SIZE}.")
    if image.getchannel("A").getbbox() is None:
        raise RuntimeError(f"{path} is fully transparent; refusing to pack a blank frame.")
    return image


def pack(frames: list[Image.Image], frame_size: tuple[int, int]) -> Image.Image:
    width, height = frame_size
    strip = Image.new("RGBA", (width * len(frames), height), (0, 0, 0, 0))
    for index, frame in enumerate(frames):
        strip.alpha_composite(frame, (index * width, 0))
    return strip


def main() -> int:
    paths = exported_frames()
    frames = [load_frame(path) for path in paths]

    PROMO_ATLAS.parent.mkdir(parents=True, exist_ok=True)
    promo_strip = pack(frames, FRAME_SIZE)
    promo_strip.save(PROMO_ATLAS, format="PNG", optimize=True)

    small_frames = [
        frame.resize(RUNTIME_FRAME_SIZE, Image.Resampling.LANCZOS)
        for frame in frames
    ]
    game_strip = pack(small_frames, RUNTIME_FRAME_SIZE)
    GODOT_ATLAS.parent.mkdir(parents=True, exist_ok=True)
    game_strip.save(GODOT_ATLAS, format="PNG", optimize=True)

    print(f"Godot atlas: {GODOT_ATLAS.relative_to(ROOT)} ({game_strip.width}x{game_strip.height}, RGBA)")
    print(f"Promo strip: {PROMO_ATLAS.relative_to(ROOT)} ({promo_strip.width}x{promo_strip.height}, RGBA)")
    print("Frames:")
    for path in paths:
        print(f"  {path.relative_to(PROJECT)}")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as error:
        print(f"Atlas assembly failed: {error}", file=sys.stderr)
        raise SystemExit(1)
