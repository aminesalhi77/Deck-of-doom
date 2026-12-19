#!/usr/bin/env python3
"""Generate the summon reveal VFX textures (no image model, pure math).

Outputs into assets/production/fx/:
  fx-flare-{uncommon,rare,epic,legendary}.png  radial starburst flares
  fx-card-back.png                             face-down rite card back

Every texture is deterministic and committed so the rite can be re-run
byte-identically. Run:  python3 tools/gen_summon_vfx.py
"""
import math
import os
import struct
import zlib

OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "production", "fx")

RARITY_COLORS = {
    "uncommon": (0x78, 0xCE, 0x9B),
    "rare": (0x66, 0xC9, 0xE8),
    "epic": (0xC2, 0x8F, 0xEA),
    "legendary": (0xF2, 0xC7, 0x75),
}


def write_png(path, w, h, pixels):
    """pixels: flat RGBA bytearray."""
    stride = w * 4
    body = bytearray()
    for y in range(h):
        body.append(0)
        body += pixels[y * stride:(y + 1) * stride]

    def chunk(typ, payload):
        c = struct.pack(">I", len(payload)) + typ + payload
        return c + struct.pack(">I", zlib.crc32(typ + payload) & 0xFFFFFFFF)

    png = b"\x89PNG\r\n\x1a\n"
    png += chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0))
    png += chunk(b"IDAT", zlib.compress(bytes(body), 9))
    png += chunk(b"IEND", b"")
    with open(path, "wb") as fh:
        fh.write(png)


def gen_flare(rarity, size=512):
    """Starburst: soft core glow + eight tapering spikes + faint halo ring."""
    cr, cg, cb = RARITY_COLORS[rarity]
    cx = cy = (size - 1) / 2.0
    pix = bytearray(size * size * 4)
    spikes = 8
    for y in range(size):
        for x in range(size):
            dx, dy = x - cx, y - cy
            r = math.hypot(dx, dy) / cx                      # 0..1
            theta = math.atan2(dy, dx)
            # Core glow.
            core = math.exp(-(r * r) / 0.028)
            # Spikes: |cos| power, fading with radius.
            spike = (abs(math.cos(spikes * theta / 2.0)) ** 14) * math.exp(-r * 3.4)
            # Secondary short rays.
            ray = (abs(math.cos((spikes / 2) * theta + 0.39)) ** 40) * math.exp(-r * 6.5)
            # Halo ring at r ~0.62.
            ring = math.exp(-((r - 0.62) ** 2) / 0.0035) * 0.35
            a = min(1.0, core * 1.15 + spike * 0.95 + ray * 0.6 + ring)
            if a <= 0.004:
                continue
            # White-hot centre fading to the rarity colour.
            heat = max(0.0, min(1.0, core * 1.6 - 0.25))
            rr = int(cr + (255 - cr) * heat)
            gg = int(cg + (255 - cg) * heat)
            bb = int(cb + (255 - cb) * heat)
            o = (y * size + x) * 4
            pix[o] = rr
            pix[o + 1] = gg
            pix[o + 2] = bb
            pix[o + 3] = int(a * 255)
    return pix


def gen_card_back(w=512, h=704):
    """Ink-navy back with a gilt sigil: ring, six spokes, inner diamond."""
    pix = bytearray(w * h * 4)
    cx, cy = w / 2.0, h / 2.0
    for y in range(h):
        for x in range(w):
            # Base navy with a soft centre lift.
            nx = (x - cx) / cx
            ny = (y - cy) / cy
            d = math.hypot(nx, ny)
            base = 0.16 + 0.10 * max(0.0, 1.0 - d)
            r = int(13 + 26 * base)
            g = int(24 + 30 * base)
            b = int(32 + 34 * base)
            a = 255
            # Gilt border.
            edge = min(x, y, w - 1 - x, h - 1 - y)
            if edge < 10:
                r, g, b = (216, 185, 120) if edge >= 6 else (60, 50, 30)
            else:
                dx, dy = x - cx, y - cy
                rad = math.hypot(dx, dy)
                theta = math.atan2(dy, dx)
                gold = (216, 185, 120)
                hit = False
                # Outer ring.
                if abs(rad - 150) < 4:
                    hit = True
                # Inner ring.
                if abs(rad - 96) < 3:
                    hit = True
                # Six spokes between the rings.
                if 96 < rad < 150:
                    for k in range(6):
                        ka = k * math.pi / 3.0
                        # Distance from the ray.
                        cross = abs(math.sin(theta - ka) * rad)
                        if cross < 3.5:
                            hit = True
                            break
                # Centre diamond.
                if abs(abs(dx) + abs(dy) - 44) < 5 and rad < 70:
                    hit = True
                if hit:
                    r, g, b = gold
            o = (y * w + x) * 4
            pix[o] = r
            pix[o + 1] = g
            pix[o + 2] = b
            pix[o + 3] = a
    return pix


def main():
    os.makedirs(OUT, exist_ok=True)
    for rarity in RARITY_COLORS:
        path = os.path.join(OUT, f"fx-flare-{rarity}.png")
        write_png(path, 512, 512, gen_flare(rarity))
        print("wrote", path)
    path = os.path.join(OUT, "fx-card-back.png")
    write_png(path, 512, 704, gen_card_back())
    print("wrote", path)


if __name__ == "__main__":
    main()
