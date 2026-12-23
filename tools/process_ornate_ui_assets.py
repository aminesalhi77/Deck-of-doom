#!/usr/bin/env python3
"""Key and size the magenta-backed UI source art for Godot runtime use.

The generated source PNGs stay in reference-research/ui-redesign-references/;
this script writes only the ready-to-import RGBA derivatives into assets/.
It flood-fills magenta-family pixels connected to the canvas edge; for the
standalone sparring prop it also keys matching enclosed background pockets.
"""

from __future__ import annotations

from collections import deque
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
REFERENCE_DIR = ROOT / "reference-research" / "ui-redesign-references"

# The image generator approximates the requested flat chroma-key color, so the
# mask admits modest hue/value drift while excluding gold, wood, steel and navy.
def _is_magenta_family(rgb: tuple[int, int, int]) -> bool:
    red, green, blue = rgb
    return (
        red >= 125
        and blue >= 105
        and green <= 150
        and red - green >= 42
        and blue - green >= 28
    )


def key_edge_connected_magenta(
    path: Path,
    *,
    key_enclosed_matches: bool = False,
    grow_pixels: int = 0,
) -> Image.Image:
    source = Image.open(path).convert("RGB")
    width, height = source.size
    pixels = source.load()
    candidates = bytearray(width * height)
    for y in range(height):
        row = y * width
        for x in range(width):
            if _is_magenta_family(pixels[x, y]):
                candidates[row + x] = 1

    keyed = bytearray(width * height)
    if key_enclosed_matches:
        # The standalone training prop has magenta pockets between its chains
        # and crossbars; they are background too, despite being enclosed.
        keyed[:] = candidates
    else:
        queue: deque[int] = deque()

        def enqueue(index: int) -> None:
            if candidates[index] and not keyed[index]:
                keyed[index] = 1
                queue.append(index)

        for x in range(width):
            enqueue(x)
            enqueue((height - 1) * width + x)
        for y in range(height):
            enqueue(y * width)
            enqueue(y * width + width - 1)

        # Eight-way connectivity avoids leaving one-pixel magenta pinholes
        # along antialiased corners without keying enclosed artwork.
        while queue:
            index = queue.popleft()
            y, x = divmod(index, width)
            for dy in (-1, 0, 1):
                ny = y + dy
                if ny < 0 or ny >= height:
                    continue
                for dx in (-1, 0, 1):
                    if dx == 0 and dy == 0:
                        continue
                    nx = x + dx
                    if 0 <= nx < width:
                        enqueue(ny * width + nx)

    if not all(keyed[index] for index in (0, width - 1, (height - 1) * width, width * height - 1)):
        raise ValueError(f"Expected magenta-family pixels in all four corners: {path}")

    for _ in range(grow_pixels):
        expanded = bytearray(keyed)
        for index, is_keyed in enumerate(keyed):
            if not is_keyed:
                continue
            y, x = divmod(index, width)
            for dy in (-1, 0, 1):
                ny = y + dy
                if ny < 0 or ny >= height:
                    continue
                for dx in (-1, 0, 1):
                    nx = x + dx
                    if 0 <= nx < width:
                        expanded[ny * width + nx] = 1
        keyed = expanded

    rgba = Image.new("RGBA", source.size)
    src = source.load()
    dst = rgba.load()
    keyed_count = sum(keyed)
    if keyed_count < width * height // 100:
        raise ValueError(f"Refusing to key less than 1% of {path}; background may be wrong")
    for y in range(height):
        row = y * width
        for x in range(width):
            red, green, blue = src[x, y]
            dst[x, y] = (red, green, blue, 0) if keyed[row + x] else (red, green, blue, 255)

    print(
        f"keyed {keyed_count:,}/{width * height:,} pixels "
        f"({keyed_count / (width * height):.1%}) from {path.relative_to(ROOT)}"
    )
    return rgba


def resize_premultiplied(image: Image.Image, size: tuple[int, int]) -> Image.Image:
    """LANCZOS-resize in premultiplied-alpha space to avoid magenta fringes."""
    return image.convert("RGBa").resize(size, Image.Resampling.LANCZOS).convert("RGBA")


def trim_alpha_and_resize(image: Image.Image, size: tuple[int, int]) -> Image.Image:
    """Remove broad transparent margins before sizing the nine-slice panel."""
    bounds = image.getchannel("A").getbbox()
    if bounds is None:
        raise ValueError("Cannot trim an image with no visible pixels")
    crop = image.crop(bounds)
    pad_x = max(8, round(crop.width * 0.02))
    pad_y = max(8, round(crop.height * 0.01))
    padded = Image.new("RGBA", (crop.width + 2 * pad_x, crop.height + 2 * pad_y), (0, 0, 0, 0))
    padded.alpha_composite(crop, (pad_x, pad_y))
    # A nine-slice surface is meant to stretch; a slight source aspect change
    # lets its frame sit close to the target rect instead of carrying huge gutters.
    return resize_premultiplied(padded, size)


def save_runtime(
    source_name: str,
    output_name: str,
    output_size: tuple[int, int],
    *,
    grow_pixels: int = 0,
    trim_alpha: bool = False,
) -> None:
    source_path = REFERENCE_DIR / source_name
    output_path = ROOT / output_name
    output_path.parent.mkdir(parents=True, exist_ok=True)
    keyed = key_edge_connected_magenta(source_path, grow_pixels=grow_pixels)
    result = trim_alpha_and_resize(keyed, output_size) if trim_alpha else resize_premultiplied(keyed, output_size)
    result.save(output_path, format="PNG", optimize=True)
    print(f"wrote {output_path.relative_to(ROOT)} {result.size} RGBA")


def save_training_stand() -> None:
    source_path = REFERENCE_DIR / "generated-sparring-training-stand-source-v2.png"
    output_path = ROOT / "assets" / "production" / "sparring" / "training-stand.png"
    output_path.parent.mkdir(parents=True, exist_ok=True)
    image = key_edge_connected_magenta(
        source_path,
        key_enclosed_matches=True,
        grow_pixels=2,
    )
    alpha = image.getchannel("A")
    bounds = alpha.getbbox()
    if bounds is None:
        raise ValueError(f"No foreground remained after keying {source_path}")

    # Trim the broad side margins from the generated prop, then restore a
    # restrained transparent safety margin before fitting the vertical sprite.
    crop = image.crop(bounds)
    pad_x = max(12, round(crop.width * 0.06))
    pad_y = max(12, round(crop.height * 0.025))
    padded = Image.new("RGBA", (crop.width + 2 * pad_x, crop.height + 2 * pad_y), (0, 0, 0, 0))
    padded.alpha_composite(crop, (pad_x, pad_y))
    result = resize_premultiplied(padded, (288, 512))
    result.save(output_path, format="PNG", optimize=True)
    print(f"wrote {output_path.relative_to(ROOT)} {result.size} RGBA; source bounds {bounds}")


def main() -> None:
    save_runtime(
        "generated-primary-button-source.png",
        "assets/ui/buttons/primary-ornate.png",
        (480, 120),
        grow_pixels=2,
    )
    save_runtime(
        "generated-secondary-button-source.png",
        "assets/ui/buttons/secondary-ornate.png",
        (480, 120),
        grow_pixels=2,
    )
    save_runtime(
        "generated-ornate-panel-source.png",
        "assets/ui/kit/ornate-panel-9.png",
        (1024, 512),
        grow_pixels=2,
        trim_alpha=True,
    )
    save_training_stand()


if __name__ == "__main__":
    main()
