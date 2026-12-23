#!/usr/bin/env python3
"""Build consistent runtime plates from the reference-only biome paintings.

Each source stays under reference-research/ and out of the Godot import path.
The production copies are centered 16:9, dark-fantasy graded for live route
markers and UI overlays, and contain no baked labels or progression data.
"""

from pathlib import Path

from PIL import Image, ImageEnhance, ImageFilter, ImageOps

ROOT = Path(__file__).resolve().parents[1]
SOURCE_DIR = ROOT / "reference-research" / "ui-redesign-references"
OUTPUT_DIR = ROOT / "assets" / "production" / "campaign" / "routes"
BIOMES = (
    "city",
    "wasteland",
    "forest",
    "desert",
    "mountain",
    "swamp",
    "temple",
    "crypt",
    "island",
    "abyss",
)
TARGET_SIZE = (1920, 1080)


def process_biome(biome: str) -> tuple[Path, int]:
    source = SOURCE_DIR / f"generated-campaign-route-{biome}-source.png"
    output = OUTPUT_DIR / f"{biome}-route-backdrop.png"
    if not source.is_file():
        raise FileNotFoundError(f"Missing source draft: {source}")

    with Image.open(source) as opened:
        image = opened.convert("RGB")
    source_ratio = image.width / image.height
    target_ratio = TARGET_SIZE[0] / TARGET_SIZE[1]
    if abs(source_ratio / target_ratio - 1.0) > 0.025:
        raise ValueError(f"Unexpected aspect ratio for {source.name}: {image.size}")

    image = ImageOps.fit(
        image,
        TARGET_SIZE,
        method=Image.Resampling.LANCZOS,
        centering=(0.5, 0.5),
    )
    image = ImageEnhance.Color(image).enhance(0.95)
    image = ImageEnhance.Contrast(image).enhance(1.04)
    image = ImageEnhance.Brightness(image).enhance(0.94)
    veil = Image.new("RGB", TARGET_SIZE, (8, 15, 23))
    image = Image.blend(image, veil, 0.08)
    image = image.filter(ImageFilter.UnsharpMask(radius=1.25, percent=30, threshold=4))

    output.parent.mkdir(parents=True, exist_ok=True)
    image.save(output, format="PNG", optimize=True, compress_level=9)
    with Image.open(output) as result:
        if result.size != TARGET_SIZE or result.mode != "RGB" or "A" in result.getbands():
            raise RuntimeError(f"Bad production derivative: {output} ({result.size}, {result.mode})")
    return output, output.stat().st_size


def main() -> None:
    for biome in BIOMES:
        output, byte_count = process_biome(biome)
        print(f"{output.relative_to(ROOT)}: 1920x1080 RGB, {byte_count:,} bytes")


if __name__ == "__main__":
    main()
