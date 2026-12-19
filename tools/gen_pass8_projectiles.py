#!/usr/bin/env python3
"""Pass-8 projectile sprite generator (original art, navy+gold language).

The reference ships a Ball and a Wave flight form per element
(`ParticleArrowType` / `Arrows.glb`); this pass renders our own five
original projectiles for the event-driven flight layer:

    assets/fx/proj-default.png     pale steel orb (untyped ranged)
    assets/fx/proj-fire.png        fire Ball — spiked molten orb
    assets/fx/proj-lightning.png   lightning Ball — crackling violet orb
    assets/fx/proj-frost.png       frost Wave — cyan crystal crescent
    assets/fx/proj-poison.png      poison Wave — green bubble arc

Every output is probed for center alpha and transparent corners before
the script reports success. Requires ImageMagick 6 (`convert`). Run:

    python3 tools/gen_pass8_projectiles.py
"""
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FAILURES = []


def run(args):
    # ImageMagick 6.9.11 here lacks -stroke-width; it accepts -strokewidth.
    translated = []
    skip = False
    for i, a in enumerate(args):
        if skip:
            skip = False
            continue
        if a == "-stroke-width":
            translated.append("-strokewidth")
            if i + 1 < len(args):
                translated.append(args[i + 1])
                skip = True
            continue
        if a == "-stroke-linecap":
            skip = True
            continue
        translated.append(a)
    cmd = ["convert"] + translated
    res = subprocess.run(cmd, cwd=ROOT, capture_output=True, text=True)
    if res.returncode != 0:
        FAILURES.append(" ".join(args[:8]) + " ... -> " + res.stderr.strip()[:300])
    return res.returncode == 0


def probe(path, points):
    for (x, y, ch, lo, hi) in points:
        res = subprocess.run(
            ["convert", path, "-format", "%%[fx:p{%d,%d}.%s]" % (x, y, ch), "info:"],
            cwd=ROOT, capture_output=True, text=True)
        try:
            val = float(res.stdout.strip())
        except ValueError:
            FAILURES.append("%s probe unreadable at (%d,%d): %r" % (path, x, y, res.stdout))
            continue
        if not (lo <= val <= hi):
            FAILURES.append("%s (%d,%d).%s = %.3f not in [%.2f, %.2f]"
                            % (path, x, y, ch, val, lo, hi))


def ensure(path):
    full = os.path.join(ROOT, path)
    os.makedirs(os.path.dirname(full), exist_ok=True)
    return path


# --------------------------------------------------------------------------
# Shared staging: glow body on transparent canvas, 96x96.

def stage_base(size=96):
    return ["-size", "%dx%d" % (size, size), "xc:none"]


def add_glow(color, radius, cx=48, cy=48, core_r=20, core_color=None):
    """Soft radial glow + optional bright core; drawn on the current canvas."""
    steps = ["-fill", "rgba(0,0,0,0)"]
    # Halo: concentric fading circles (IM6-safe, no 8-digit hex stops).
    for i in range(radius, core_r, -2):
        alpha = 0.05 + 0.10 * (1.0 - (i - core_r) / float(radius - core_r + 1))
        steps += ["-fill", "%s%.2f)" % (color, min(alpha, 0.28)),
                  "-draw", "circle %d,%d %d,%d" % (cx, cy, cx + i, cy)]
    steps += ["-fill", color + "0.95)", "-draw", "circle %d,%d %d,%d" % (cx, cy, cx + core_r, cy)]
    if core_color:
        steps += ["-fill", core_color + "1)",
                  "-draw", "circle %d,%d %d,%d" % (cx, cy, cx + core_r * 2 // 3, cy)]
    return steps


def finalize(out, blur="0.8x0.8"):
    return run(stage_base() + ["-blur", blur] + ["-", out])


# --------------------------------------------------------------------------
# Individual projectiles.

def gen_default(out):
    # Untyped ranged shot: pale steel orb with a soft cool halo.
    steps = stage_base()
    steps += add_glow("rgba(176,196,224,", 30, core_r=17, core_color="rgba(235,242,250,")
    steps += ["-stroke", "rgba(120,140,170,0.9)", "-strokewidth", "2",
              "-fill", "none", "-draw", "circle 48,48 48,66"]
    return run(steps + [out])


def gen_fire(out):
    # Fire Ball: spiked molten orb — orange body, yellow-white core, flame tips.
    steps = stage_base()
    steps += add_glow("rgba(255,120,40,", 34, core_r=20, core_color="rgba(255,215,120,")
    # Flame spikes around the rim.
    steps += ["-fill", "rgba(255,150,50,0.95)"]
    import math
    for k in range(8):
        ang = math.pi * 2 * k / 8.0
        tipx = 48 + int(round(44 * math.cos(ang)))
        tipy = 48 + int(round(44 * math.sin(ang)))
        l1 = ang - 0.30
        l2 = ang + 0.30
        b1x = 48 + int(round(24 * math.cos(l1)))
        b1y = 48 + int(round(24 * math.sin(l1)))
        b2x = 48 + int(round(24 * math.cos(l2)))
        b2y = 48 + int(round(24 * math.sin(l2)))
        steps += ["-draw", "path 'M %d,%d L %d,%d L %d,%d Z'"
                  % (b1x, b1y, tipx, tipy, b2x, b2y)]
    # Re-lay the body so the spikes tuck behind the rim.
    steps += ["-fill", "rgba(255,110,30,0.98)",
              "-draw", "circle 48,48 48,70",
              "-fill", "rgba(255,190,80,1)",
              "-draw", "circle 48,48 48,60",
              "-fill", "rgba(255,245,190,1)",
              "-draw", "circle 48,48 48,53"]
    return run(steps + [out])


def gen_lightning(out):
    # Lightning Ball: violet orb with white core and jagged bolt sparks.
    steps = stage_base()
    steps += add_glow("rgba(190,120,255,", 32, core_r=19, core_color="rgba(240,225,255,")
    steps += ["-stroke", "rgba(250,245,255,0.95)", "-strokewidth", "3",
              "-fill", "none",
              "-draw", "path 'M 48,6 L 42,26 L 52,24 L 44,44'",
              "-draw", "path 'M 90,52 L 70,46 L 72,56 L 54,50'",
              "-draw", "path 'M 22,80 L 34,62 L 26,60 L 40,48'",
              "-draw", "path 'M 74,84 L 62,68 L 70,66 L 58,54'"]
    steps += ["-fill", "rgba(255,255,255,1)",
              "-draw", "circle 48,48 48,55",
              "-fill", "rgba(226,204,255,1)",
              "-draw", "circle 48,48 48,64"]
    return run(steps + [out])


def gen_frost(out):
    # Frost Wave: elongated cyan crystal crescent travelling flat.
    steps = stage_base()
    steps += ["-fill", "rgba(120,230,255,0.85)",
              "-draw", "path 'M 6,52 Q 48,10 90,52 Q 48,30 6,52 Z'"]
    # Crystal nubs along the crest.
    steps += ["-fill", "rgba(190,245,255,0.95)",
              "-draw", "polygon 26,38 32,22 38,40",
              "-draw", "polygon 44,30 50,12 56,32",
              "-draw", "polygon 62,38 68,24 74,42"]
    steps += ["-fill", "rgba(235,252,255,0.98)",
              "-draw", "path 'M 14,50 Q 48,22 82,50 Q 48,34 14,50 Z'"]
    steps += ["-fill", "rgba(255,255,255,0.9)",
              "-draw", "circle 40,42 40,47",
              "-draw", "circle 58,44 58,48"]
    return run(steps + [out])


def gen_poison(out):
    # Poison Wave: green arc carrying bubble blisters.
    steps = stage_base()
    steps += ["-fill", "rgba(110,220,90,0.85)",
              "-draw", "path 'M 6,54 Q 48,14 90,54 Q 48,32 6,54 Z'"]
    steps += ["-fill", "rgba(160,240,120,0.95)",
              "-draw", "circle 34,36 34,46",
              "-draw", "circle 52,30 52,42",
              "-draw", "circle 68,40 68,48"]
    steps += ["-fill", "rgba(215,255,190,0.95)",
              "-draw", "circle 34,36 34,41",
              "-draw", "circle 52,30 52,37",
              "-draw", "circle 68,40 68,45"]
    steps += ["-fill", "rgba(255,255,255,0.85)",
              "-draw", "circle 33,35 33,37",
              "-draw", "circle 51,29 51,32"]
    return run(steps + [out])


def main():
    jobs = [
        ("assets/fx/proj-default.png", gen_default, (48, 48), (64, 48)),
        ("assets/fx/proj-fire.png", gen_fire, (48, 48), (70, 48)),
        ("assets/fx/proj-lightning.png", gen_lightning, (48, 48), (70, 48)),
        ("assets/fx/proj-frost.png", gen_frost, (48, 34), (24, 46)),
        ("assets/fx/proj-poison.png", gen_poison, (52, 31), (24, 43)),
    ]
    for rel, fn, body, arm in jobs:
        out = ensure(rel)
        if not fn(out):
            FAILURES.append("generator failed for " + rel)
            continue
        # Corners transparent, body opaque-ish, arm/halo alive off-center.
        probe(out, [(2, 2, "a", 0.0, 0.05), (94, 94, "a", 0.0, 0.05),
                    (body[0], body[1], "a", 0.55, 1.0),
                    (arm[0], arm[1], "a", 0.10, 1.0)])
    if FAILURES:
        print("PASS8_PROJECTILE_FAILURES")
        for f in FAILURES:
            print("  " + f)
        sys.exit(1)
    print("PASS8_PROJECTILES_OK (%d files)" % len(jobs))


if __name__ == "__main__":
    main()
