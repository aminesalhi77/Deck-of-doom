#!/usr/bin/env python3
"""Chroma-key generated Summon portal illustrations and add a soft drop shadow.

The raw PNGs have a magenta matte with small color drift. This removes the
edge-connected background, estimates soft edge coverage from nearby foreground
and matte colors, de-spills those pixels, and writes production RGBA assets.

Run from the repository root:
    python3 tools/process_summon_portal_art.py

Requires Pillow (PIL).
"""

from __future__ import annotations

from array import array
from collections import deque
from pathlib import Path

from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
SOURCE_DIR = ROOT / "assets/production/summon/portals/source"
OUTPUT_DIR = ROOT / "assets/production/summon/portals"
TIERS = ("verdant", "azure", "violet", "rainbow")
KEY = (255.0, 0.0, 255.0)
MATTE_TOLERANCE = 24
EDGE_SEARCH_RADIUS = 4
KEY_SAMPLE_RADIUS = 7


def key_delta(rgb: tuple[int, int, int]) -> int:
    """Maximum per-channel distance from pure magenta."""
    r, g, b = rgb
    return max(255 - r, g, 255 - b)


def magenta_candidate(rgb: tuple[int, int, int]) -> bool:
    """Include magenta background and its edge blends, not dark portal stone."""
    r, g, b = rgb
    return r > 100 and b > 100 and g < 180 and (r + b) > (g * 2 + 55) and key_delta(rgb) < 250


def edge_connected_matte(rgb_pixels: list[tuple[int, int, int]], width: int, height: int) -> bytearray:
    """Flood-fill exterior magenta so enclosed dark apertures remain artwork."""
    matte = bytearray(width * height)
    queue: deque[int] = deque()

    def seed(index: int) -> None:
        if not matte[index] and magenta_candidate(rgb_pixels[index]):
            matte[index] = 1
            queue.append(index)

    for x in range(width):
        seed(x)
        seed((height - 1) * width + x)
    for y in range(height):
        seed(y * width)
        seed(y * width + width - 1)

    while queue:
        index = queue.popleft()
        x = index % width
        y = index // width
        if x > 0:
            seed(index - 1)
        if x + 1 < width:
            seed(index + 1)
        if y > 0:
            seed(index - width)
        if y + 1 < height:
            seed(index + width)
    return matte


def nearest_foreground_band(
    matte: bytearray, width: int, height: int
) -> tuple[bytearray, array]:
    """For a few edge pixels only, retain the nearest opaque foreground sample."""
    pixel_count = width * height
    distance = bytearray([255]) * pixel_count
    source_index = array("I", [0]) * pixel_count
    queue: deque[int] = deque()

    # Seed each exterior-matte pixel that touches a non-matte portal pixel.
    for y in range(height):
        row = y * width
        for x in range(width):
            index = row + x
            if matte[index]:
                continue
            if x > 0 and matte[index - 1] and distance[index - 1] == 255:
                distance[index - 1] = 1
                source_index[index - 1] = index
                queue.append(index - 1)
            if x + 1 < width and matte[index + 1] and distance[index + 1] == 255:
                distance[index + 1] = 1
                source_index[index + 1] = index
                queue.append(index + 1)
            if y > 0 and matte[index - width] and distance[index - width] == 255:
                distance[index - width] = 1
                source_index[index - width] = index
                queue.append(index - width)
            if y + 1 < height and matte[index + width] and distance[index + width] == 255:
                distance[index + width] = 1
                source_index[index + width] = index
                queue.append(index + width)

    # Propagate those samples only through the narrow antialias fringe.
    while queue:
        index = queue.popleft()
        next_distance = distance[index] + 1
        if next_distance > EDGE_SEARCH_RADIUS:
            continue
        x = index % width
        y = index // width
        neighbors = (
            index - 1 if x > 0 else -1,
            index + 1 if x + 1 < width else -1,
            index - width if y > 0 else -1,
            index + width if y + 1 < height else -1,
            index - width - 1 if x > 0 and y > 0 else -1,
            index - width + 1 if x + 1 < width and y > 0 else -1,
            index + width - 1 if x > 0 and y + 1 < height else -1,
            index + width + 1 if x + 1 < width and y + 1 < height else -1,
        )
        for neighbor in neighbors:
            if neighbor >= 0 and matte[neighbor] and distance[neighbor] == 255:
                distance[neighbor] = next_distance
                source_index[neighbor] = source_index[index]
                queue.append(neighbor)
    return distance, source_index


def nearest_key_color(
    rgb_pixels: list[tuple[int, int, int]],
    matte: bytearray,
    width: int,
    height: int,
    index: int,
) -> tuple[int, int, int]:
    """Sample a nearby clean patch of the actual magenta matte."""
    x = index % width
    y = index // width
    best_score: tuple[int, int] | None = None
    best_color = (255, 0, 255)
    radius = KEY_SAMPLE_RADIUS
    for sample_y in range(max(0, y - radius), min(height, y + radius + 1)):
        for sample_x in range(max(0, x - radius), min(width, x + radius + 1)):
            sample_index = sample_y * width + sample_x
            if not matte[sample_index]:
                continue
            color = rgb_pixels[sample_index]
            delta = key_delta(color)
            if delta > MATTE_TOLERANCE:
                continue
            distance = max(abs(sample_x - x), abs(sample_y - y))
            score = (delta, distance)
            if best_score is None or score < best_score:
                best_score = score
                best_color = color
    return best_color


def unmatte_edge_pixel(
    color: tuple[int, int, int],
    foreground: tuple[int, int, int],
    background: tuple[int, int, int],
) -> tuple[int, tuple[int, int, int]]:
    """Estimate coverage from local samples, then undo their matte composite."""
    color_delta = tuple(float(color[channel] - background[channel]) for channel in range(3))
    foreground_delta = tuple(float(foreground[channel] - background[channel]) for channel in range(3))
    denominator = sum(value * value for value in foreground_delta)
    if denominator < 64.0:
        return 0, (0, 0, 0)

    coverage = sum(color_delta[channel] * foreground_delta[channel] for channel in range(3)) / denominator
    coverage = max(0.0, min(1.0, coverage))
    if coverage < 0.035:
        return 0, (0, 0, 0)

    clean = tuple(
        max(0, min(255, round(background[channel] + color_delta[channel] / coverage)))
        for channel in range(3)
    )
    return round(coverage * 255.0), clean


def process_one(tier: str) -> None:
    source_path = SOURCE_DIR / f"portal-{tier}-magenta.png"
    output_path = OUTPUT_DIR / f"portal-{tier}.png"
    if not source_path.is_file():
        raise FileNotFoundError(f"Missing magenta source: {source_path}")

    source = Image.open(source_path).convert("RGB")
    width, height = source.size
    pixels = list(source.getdata())
    matte = edge_connected_matte(pixels, width, height)
    edge_distance, foreground_index = nearest_foreground_band(matte, width, height)
    rgba = bytearray(width * height * 4)

    for index, color in enumerate(pixels):
        offset = index * 4
        if not matte[index]:
            rgba[offset : offset + 4] = bytes((*color, 255))
            continue

        alpha = 0
        clean = (0, 0, 0)
        if edge_distance[index] <= EDGE_SEARCH_RADIUS and key_delta(color) > MATTE_TOLERANCE:
            foreground = pixels[foreground_index[index]]
            background = nearest_key_color(pixels, matte, width, height, index)
            alpha, clean = unmatte_edge_pixel(color, foreground, background)
        rgba[offset] = clean[0]
        rgba[offset + 1] = clean[1]
        rgba[offset + 2] = clean[2]
        rgba[offset + 3] = alpha

    art = Image.frombytes("RGBA", (width, height), bytes(rgba))
    alpha_mask = art.getchannel("A")
    # Ground the keyed gate with a subtle, soft drop shadow, kept behind the art.
    shadow = Image.new("RGBA", (width, height), (3, 8, 12, 0))
    shadow_alpha = alpha_mask.point(lambda value: round(value * 0.43))
    shadow.putalpha(shadow_alpha)
    shadow = shadow.filter(ImageFilter.GaussianBlur(radius=max(8, width // 58)))
    shifted = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    shifted.alpha_composite(shadow, (0, max(4, height // 55)))
    shifted.alpha_composite(art)

    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    shifted.save(output_path, format="PNG", optimize=True)

    final_alpha = shifted.getchannel("A")
    corner_alpha = max(
        final_alpha.getpixel(point)
        for point in ((0, 0), (width - 1, 0), (0, height - 1), (width - 1, height - 1))
    )
    if corner_alpha > 2:
        raise RuntimeError(f"{tier}: chroma key left a visible alpha in a corner")
    print(f"{source_path.name} -> {output_path.relative_to(ROOT)} ({width}x{height}, RGBA)")


def main() -> None:
    for tier in TIERS:
        process_one(tier)


if __name__ == "__main__":
    main()
