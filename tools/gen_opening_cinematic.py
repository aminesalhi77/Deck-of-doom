#!/usr/bin/env python3
"""Generate the deterministic 2D assets for the opening cinematic.

The title sequence reuses the game's original painted world panels and adds
these original, transparent overlays:
  assets/production/intro/ash-wind.png  flowing wind and drifting ash
  assets/production/intro/road-sigil.png a fine gilt wayfinding seal

Pure Python / standard library only; run from any working directory with:
    python3 tools/gen_opening_cinematic.py
"""
import math
import os
import struct
import zlib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets", "production", "intro")


def write_png(path, width, height, pixels):
    stride = width * 4
    body = bytearray()
    for y in range(height):
        body.append(0)
        body.extend(pixels[y * stride:(y + 1) * stride])

    def chunk(kind, payload):
        encoded = struct.pack(">I", len(payload)) + kind + payload
        return encoded + struct.pack(">I", zlib.crc32(kind + payload) & 0xFFFFFFFF)

    png = b"\x89PNG\r\n\x1a\n"
    png += chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0))
    png += chunk(b"IDAT", zlib.compress(bytes(body), 9))
    png += chunk(b"IEND", b"")
    with open(path, "wb") as handle:
        handle.write(png)


def stamp_gaussian(pixels, width, height, x, y, sigma, color, peak_alpha):
    """Soft, antialiased point stamp composited over an RGBA bytearray."""
    reach = max(1, int(math.ceil(sigma * 3.2)))
    cx, cy = int(round(x)), int(round(y))
    sigma_sq = max(0.25, sigma * sigma)
    for py in range(max(0, cy - reach), min(height, cy + reach + 1)):
        dy = py - y
        for px in range(max(0, cx - reach), min(width, cx + reach + 1)):
            dx = px - x
            alpha = peak_alpha * math.exp(-(dx * dx + dy * dy) / (2.0 * sigma_sq))
            if alpha < 0.8:
                continue
            offset = (py * width + px) * 4
            new_alpha = min(255, int(round(alpha)))
            # A soft stroke is stamped many times along its path. Keep the
            # strongest sample at each pixel instead of accumulating opacity
            # until the long transparent ribbon becomes a solid stripe.
            if new_alpha <= pixels[offset + 3]:
                continue
            pixels[offset] = color[0]
            pixels[offset + 1] = color[1]
            pixels[offset + 2] = color[2]
            pixels[offset + 3] = new_alpha


def cubic(p0, p1, p2, p3, t):
    inv = 1.0 - t
    return (
        inv * inv * inv * p0[0] + 3 * inv * inv * t * p1[0]
        + 3 * inv * t * t * p2[0] + t * t * t * p3[0],
        inv * inv * inv * p0[1] + 3 * inv * inv * t * p1[1]
        + 3 * inv * t * t * p2[1] + t * t * t * p3[1],
    )


def draw_curve(pixels, width, height, points, color, sigma, alpha, phase=0.0, wobble=0.0):
    p0, p1, p2, p3 = points
    length_hint = math.hypot(p3[0] - p0[0], p3[1] - p0[1])
    steps = max(48, int(length_hint / 3.5))
    for index in range(steps + 1):
        t = index / steps
        x, y = cubic(p0, p1, p2, p3, t)
        envelope = 0.22 + 0.78 * (math.sin(math.pi * t) ** 0.42)
        wave = math.sin(t * math.pi * 5.0 + phase) * wobble
        stamp_gaussian(pixels, width, height, x, y + wave, sigma, color, alpha * envelope)


def generate_wind():
    width, height = 1536, 512
    pixels = bytearray(width * height * 4)
    curves = [
        ((-40, 142), (360, 44), (790, 245), (1580, 102)),
        ((-30, 202), (360, 134), (860, 310), (1580, 194)),
        ((-40, 322), (380, 245), (890, 421), (1580, 306)),
        ((-40, 382), (380, 328), (870, 485), (1580, 395)),
        ((-60, 254), (380, 195), (860, 92), (1580, 266)),
    ]
    for index, points in enumerate(curves):
        # A broad, cool haze with a thin moonlit edge gives each ribbon depth.
        draw_curve(pixels, width, height, points, (128, 166, 181), 15.0, 20.0,
                   phase=index * 0.83, wobble=12.0)
        draw_curve(pixels, width, height, points, (202, 214, 211), 3.4, 46.0,
                   phase=index * 0.83, wobble=12.0)
        if index in (1, 3):
            draw_curve(pixels, width, height, points, (226, 194, 132), 1.6, 20.0,
                       phase=index * 0.83 + 1.1, wobble=9.0)

    # A quiet trail of wind-borne ash, deterministic so the generated PNG is
    # byte-identical from run to run. Its apparent movement comes from the UI.
    state = 0xA5E4
    for index in range(150):
        state = (1664525 * state + 1013904223) & 0xFFFFFFFF
        x = 24 + (state % (width - 48))
        state = (1664525 * state + 1013904223) & 0xFFFFFFFF
        y = 72 + (state % (height - 144))
        state = (1664525 * state + 1013904223) & 0xFFFFFFFF
        radius = 1.0 + (state % 4) * 0.45
        color = (227, 193, 135) if index % 5 == 0 else (169, 195, 202)
        stamp_gaussian(pixels, width, height, x, y, radius, color, 20 + state % 42)

    path = os.path.join(OUT, "ash-wind.png")
    write_png(path, width, height, pixels)
    return path


def draw_line(pixels, width, height, a, b, color, sigma=1.2, alpha=150.0):
    dx, dy = b[0] - a[0], b[1] - a[1]
    length = math.hypot(dx, dy)
    steps = max(2, int(length / 2.0))
    for index in range(steps + 1):
        t = index / steps
        stamp_gaussian(pixels, width, height, a[0] + dx * t, a[1] + dy * t,
                       sigma, color, alpha)


def draw_arc(pixels, width, height, cx, cy, radius, start, end, color, sigma, alpha):
    span = end - start
    steps = max(8, int(abs(span * radius) / 2.3))
    for index in range(steps + 1):
        angle = start + span * index / steps
        stamp_gaussian(pixels, width, height, cx + math.cos(angle) * radius,
                       cy + math.sin(angle) * radius, sigma, color, alpha)


def generate_sigil():
    width = height = 512
    pixels = bytearray(width * height * 4)
    cx = cy = 255.5
    gold = (218, 185, 117)
    pale = (243, 224, 174)
    teal = (130, 201, 202)

    # Soft aura under an intricate, compass-like road seal.
    stamp_gaussian(pixels, width, height, cx, cy, 67.0, (206, 174, 102), 12.0)
    for radius, color, sigma, alpha in [
        (224.0, gold, 1.5, 112.0), (214.0, pale, 1.0, 76.0),
        (178.0, gold, 1.25, 94.0), (171.0, teal, 0.85, 56.0),
        (123.0, gold, 1.4, 98.0), (91.0, gold, 1.15, 76.0),
    ]:
        draw_arc(pixels, width, height, cx, cy, radius, 0.0, math.tau,
                 color, sigma, alpha)

    # Interrupted outer ring and finely ruled compass ticks.
    for sector in range(8):
        base = sector * math.tau / 8.0
        draw_arc(pixels, width, height, cx, cy, 197.0,
                 base + 0.12, base + math.tau / 8.0 - 0.12,
                 pale if sector % 2 == 0 else gold, 1.15, 102.0)
        for tick in range(1, 6):
            angle = base + tick * math.tau / 48.0
            inner = 202.0 if tick % 2 else 205.0
            outer = 211.0 if tick % 2 else 208.0
            draw_line(pixels, width, height,
                      (cx + math.cos(angle) * inner, cy + math.sin(angle) * inner),
                      (cx + math.cos(angle) * outer, cy + math.sin(angle) * outer),
                      gold, 0.8, 76.0)

    # Eight long bearings and small broken inner spokes.
    for sector in range(8):
        angle = sector * math.tau / 8.0
        direction = (math.cos(angle), math.sin(angle))
        normal = (-direction[1], direction[0])
        outer = 170.0 if sector % 2 == 0 else 151.0
        inner = 130.0
        draw_line(pixels, width, height,
                  (cx + direction[0] * inner, cy + direction[1] * inner),
                  (cx + direction[0] * outer, cy + direction[1] * outer),
                  gold, 1.05, 86.0)
        tip = (cx + direction[0] * 185.0, cy + direction[1] * 185.0)
        left = (cx + direction[0] * 164.0 + normal[0] * 5.0,
                cy + direction[1] * 164.0 + normal[1] * 5.0)
        right = (cx + direction[0] * 164.0 - normal[0] * 5.0,
                 cy + direction[1] * 164.0 - normal[1] * 5.0)
        draw_line(pixels, width, height, left, tip, pale, 0.9, 114.0)
        draw_line(pixels, width, height, tip, right, pale, 0.9, 114.0)
        draw_line(pixels, width, height, right, left, gold, 0.8, 80.0)

    # Eight abstract waymarks, made from short engraved strokes rather than
    # alphabetic runes, so the seal remains original and legible at any scale.
    for sector in range(8):
        angle = sector * math.tau / 8.0 + math.pi / 8.0
        radial = (math.cos(angle), math.sin(angle))
        tangent = (-radial[1], radial[0])
        center = (cx + radial[0] * 147.0, cy + radial[1] * 147.0)
        a = (center[0] - tangent[0] * 8.0, center[1] - tangent[1] * 8.0)
        b = (center[0] + tangent[0] * 8.0, center[1] + tangent[1] * 8.0)
        c = (center[0] + radial[0] * 9.0, center[1] + radial[1] * 9.0)
        draw_line(pixels, width, height, a, b, pale, 1.0, 100.0)
        draw_line(pixels, width, height, a, c, gold, 0.9, 82.0)

    # Central road-knot: nested diamonds, a split needle and a small teal heart.
    for radius, color, alpha in [(66.0, gold, 110.0), (52.0, pale, 80.0), (29.0, teal, 90.0)]:
        points = [
            (cx, cy - radius), (cx + radius * 0.68, cy),
            (cx, cy + radius), (cx - radius * 0.68, cy),
        ]
        for index in range(4):
            draw_line(pixels, width, height, points[index], points[(index + 1) % 4],
                      color, 1.2, alpha)
    draw_line(pixels, width, height, (cx, cy - 34.0), (cx, cy + 34.0), pale, 1.0, 95.0)
    draw_line(pixels, width, height, (cx - 21.0, cy), (cx + 21.0, cy), gold, 1.0, 85.0)

    path = os.path.join(OUT, "road-sigil.png")
    write_png(path, width, height, pixels)
    return path


def main():
    os.makedirs(OUT, exist_ok=True)
    for path in (generate_wind(), generate_sigil()):
        print("wrote", os.path.relpath(path, ROOT))


if __name__ == "__main__":
    main()
