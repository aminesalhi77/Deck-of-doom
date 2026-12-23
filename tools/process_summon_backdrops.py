#!/usr/bin/env python3
"""Build runtime-sized summon backdrops from the reference-only source drafts.

The source paintings stay in reference-research/ and out of Godot's import
scan. This tool makes a 1920x1080, opaque RGB production derivative for each
live banner. It performs only a centered 16:9 crop, high-quality resampling,
and restrained sharpening; it does not add labels, costs, rates, or UI.
"""

from pathlib import Path

from PIL import Image, ImageFilter, ImageOps

ROOT = Path(__file__).resolve().parents[1]
SOURCE_DIR = ROOT / "reference-research" / "ui-redesign-references"
OUTPUT_DIR = ROOT / "assets" / "production" / "summon"
BANNERS = ("verdant", "azure", "violet", "rainbow")
TARGET_SIZE = (1920, 1080)


def process_banner(banner: str) -> tuple[Path, tuple[int, int], int]:
    source = SOURCE_DIR / f"generated-summon-{banner}-backdrop-source.png"
    output = OUTPUT_DIR / f"summon-chamber-{banner}.png"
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
    image = image.filter(ImageFilter.UnsharpMask(radius=1.25, percent=32, threshold=4))
    output.parent.mkdir(parents=True, exist_ok=True)
    image.save(output, format="PNG", optimize=True, compress_level=9)

    with Image.open(output) as result:
        if result.size != TARGET_SIZE or result.mode != "RGB":
            raise RuntimeError(f"Bad production derivative: {output} ({result.size}, {result.mode})")
        if "A" in result.getbands():
            raise RuntimeError(f"Summon backdrop must be opaque: {output}")
    return output, image.size, output.stat().st_size


def main() -> None:
    for banner in BANNERS:
        output, size, byte_count = process_banner(banner)
        print(f"{output.relative_to(ROOT)}: {size[0]}x{size[1]} RGB, {byte_count:,} bytes")


if __name__ == "__main__":
    main()
