#!/usr/bin/env python3
"""Pass-7 FX asset generator (original art, navy+gold language).

Generates currency/medal/chest/elemental-burst/glow assets for the
presentation layer (GAME_RULES section 37). Every output is probed for
corner/center alpha before the script reports success. Requires
ImageMagick 6 (`convert`). Run from the repository root:

    python3 tools/gen_pass7_fx.py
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
        FAILURES.append(" ".join(args[:6]) + " ... -> " + res.stderr.strip()[:300])
    return res.returncode == 0


def probe_mean(path, crop, lo, hi, tag=""):
    res = subprocess.run(
        ["convert", path, "-crop", crop, "-alpha", "extract", "-format", "%[fx:mean]", "info:"],
        cwd=ROOT, capture_output=True, text=True)
    try:
        val = float(res.stdout.strip())
    except ValueError:
        FAILURES.append("%s mean probe unreadable %r" % (path, res.stdout))
        return
    if not (lo <= val <= hi):
        FAILURES.append("%s mean.a(%s) = %.4f not in [%.3f, %.3f]"
                        % (path, tag or crop, val, lo, hi))


def probe(path, points):
    """points: list of (x, y, channel, lo, hi) assertions via %[fx:p{x,y}.c]."""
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
# Currency: gold coin (64) + 8-frame spin strip (512x64).
# --------------------------------------------------------------------------
def gen_coins():
    ensure("assets/ui/coins/coin-64.png")
    ensure("assets/ui/coins/coin-spin.png")
    # Single coin: gold disc, dark rim, inner ring, four-point star mark.
    run([
        "-size", "64x64", "xc:none",
        "-fill", "#8a5f1d", "-stroke", "none",
        "-draw", "circle 32,32 32,4",
        "-fill", "#f2cd74", "-stroke", "#6d4715",
        "-strokewidth", "2",
        "-draw", "circle 32,32 32,7",
        "-stroke", "none",
        "-fill", "#7a531e",
        "-draw", "polygon 32,15 36,28 49,32 36,36 32,49 28,36 15,32 28,28",
        "-fill", "#f7dc8a",
        "-draw", "polygon 32,20 34,30 44,32 34,34 32,44 30,34 20,32 30,30",
        "-fill", "none", "-stroke", "#6d4715", "-strokewidth", "2",
        "-draw", "circle 32,32 32,6",
        "assets/ui/coins/coin-64.png",
    ])
    # Spin strip: squash the coin horizontally across 8 phases.
    frames = []
    for i in range(8):
        factor = abs(round(0.12 + 0.88 * abs(__import__("math").cos(i * 3.14159265 / 8)), 3))
        w = max(4, int(64 * factor))
        frames.append("/tmp/coin_f%d.png" % i)
        run(["assets/ui/coins/coin-64.png", "-resize", "%dx64!" % w,
             "-background", "none", "-gravity", "center", "-extent", "64x64", frames[-1]])
    run(frames + ["+append", "assets/ui/coins/coin-spin.png"])
    for f in frames:
        if os.path.exists(os.path.join(ROOT, f)):
            os.remove(os.path.join(ROOT, f))
    probe("assets/ui/coins/coin-64.png", [
        (32, 32, "a", 0.9, 1.01), (1, 1, "a", 0.0, 0.05),
        (32, 6, "r", 0.4, 1.01),
    ])
    probe("assets/ui/coins/coin-spin.png", [
        (32, 32, "a", 0.9, 1.01), (449, 1, "a", 0.0, 0.06),
    ])


# --------------------------------------------------------------------------
# Arena medals (64): metal roundel, navy field, laurel arcs, star.
# --------------------------------------------------------------------------
def gen_medals():
    specs = {
        "bronze": ("#d9954f", "#8a5426", "#5b3416"),
        "silver": ("#eef3f6", "#9fabb5", "#5f6a72"),
        "gold": ("#f4d67f", "#b98d3c", "#7a531e"),
    }
    for name, (hi, mid, dark) in specs.items():
        out = ensure("assets/ui/medals/medal-%s.png" % name)
        run([
            "-size", "64x64", "xc:none",
            "-fill", dark, "-stroke", "none", "-draw", "circle 32,32 32,3",
            "-fill", hi, "-draw", "circle 32,32 32,5",
            "-fill", mid, "-draw", "circle 32,32 32,8",
            "-fill", "#101e25", "-draw", "circle 32,32 32,13",
            "-stroke", hi, "-stroke-width", "3", "-fill", "none",
            "-draw", "path 'M 14,44 Q 10,32 16,20'",
            "-draw", "path 'M 50,44 Q 54,32 48,20'",
            "-stroke", "none", "-fill", hi,
            "-draw", "polygon 32,22 35,29 43,30 37,35 39,43 32,39 25,43 27,35 21,30 29,29",
            "-fill", "#101e25",
            "-draw", "polygon 32,26 34,31 39,32 34,34 32,39 30,34 25,32 30,31",
            out,
        ])
        probe(out, [(32, 32, "a", 0.9, 1.01), (1, 1, "a", 0.0, 0.05)])


# --------------------------------------------------------------------------
# Reward chest (256): closed and open-with-glow pair.
# --------------------------------------------------------------------------
def gen_chests():
    closed = ensure("assets/production/fx/chest-closed.png")
    run([
        "-size", "256x256", "xc:none",
        "-fill", "#1a2d32", "-stroke", "#0c171b", "-stroke-width", "4",
        "-draw", "roundrectangle 34,110 222,220 14,14",
        "-fill", "#24404a", "-stroke", "none",
        "-draw", "roundrectangle 42,118 214,212 10,10",
        "-fill", "#16272d",
        "-draw", "roundrectangle 34,58 222,124 18,18",
        "-fill", "#24404a",
        "-draw", "roundrectangle 44,66 212,118 12,12",
        "-fill", "#d9b978", "-stroke", "#7a531e", "-stroke-width", "3",
        "-draw", "roundrectangle 112,58 144,220 6,6",
        "-fill", "#f4d67f", "-stroke", "#6d4715",
        "-draw", "circle 128,132 128,114",
        "-fill", "#7a531e", "-stroke", "none",
        "-draw", "circle 128,132 128,122",
        "-fill", "#f4d67f",
        "-draw", "polygon 128,120 131,129 140,132 131,135 128,144 125,135 116,132 125,129",
        "-fill", "#d9b978", "-stroke", "#6d4715", "-stroke-width", "3",
        "-draw", "roundrectangle 30,52 226,72 8,8",
        "-fill", "#8a5f1d",
        "-draw", "roundrectangle 36,160 62,206 6,6",
        "-draw", "roundrectangle 194,160 220,206 6,6",
        "-stroke", "#f4d67f", "-stroke-width", "2", "-fill", "none",
        "-draw", "roundrectangle 46,76 210,114 8,8",
        closed,
    ])
    openf = ensure("assets/production/fx/chest-open.png")
    glow_layer = "/tmp/chest_glow_layer.png"
    run([
        "-size", "256x256", "xc:#ffe9a8",
        "(", "-size", "256x256", "radial-gradient:white-black", ")",
        "-compose", "CopyOpacity", "-composite",
        "(", "-size", "256x256", "xc:none", "-fill", "white",
        "-draw", "ellipse 128,120 76,58 0,360", "-blur", "0x22", ")",
        "-compose", "Multiply", "-composite",
        glow_layer,
    ])
    run([
        glow_layer,
        "-fill", "#f4d67f", "-stroke", "none",
        "-draw", "circle 104,140 104,132",
        "-draw", "circle 128,134 128,126",
        "-draw", "circle 150,142 150,134",
        "-draw", "circle 116,148 116,141",
        "-draw", "circle 140,150 140,143",
        "-fill", "#1a2d32", "-stroke", "#0c171b", "-stroke-width", "4",
        "-draw", "roundrectangle 34,150 222,224 14,14",
        "-fill", "#24404a", "-stroke", "none",
        "-draw", "roundrectangle 42,158 214,216 10,10",
        # Open lid tilted above the box.
        "-fill", "#16272d", "-stroke", "#0c171b",
        "-draw", "polygon 40,60 216,40 224,104 46,124",
        "-fill", "#24404a", "-stroke", "none",
        "-draw", "polygon 52,68 206,51 211,98 57,115",
        "-fill", "#d9b978", "-stroke", "#7a531e", "-stroke-width", "3",
        "-draw", "roundrectangle 116,44 148,118 6,6",
        "-fill", "#f4d67f", "-stroke", "#6d4715",
        "-draw", "circle 132,86 132,70",
        "-fill", "#7a531e", "-stroke", "none",
        "-draw", "circle 132,86 132,78",
        "-fill", "#8a5f1d", "-stroke", "#0c171b", "-stroke-width", "3",
        "-draw", "roundrectangle 36,190 62,218 6,6",
        "-draw", "roundrectangle 194,190 220,218 6,6",
        openf,
    ])
    for p in (closed, openf):
        probe(p, [(4, 4, "a", 0.0, 0.05), (128, 180, "a", 0.9, 1.01)])
    probe(openf, [(128, 136, "r", 0.55, 1.01), (128, 136, "a", 0.9, 1.01)])


# --------------------------------------------------------------------------
# Elemental burst atlases: 4 frames x 128 = 512x128.
# --------------------------------------------------------------------------
def gen_bursts():
    # FIRE: layered flame tongues, growing + fading across frames.
    run([
        "-size", "512x128", "xc:none", "-stroke", "none",
        *sum([[
            "-fill", "rgba(239,120,40,%s)" % a,
            "-draw", "polygon %d,%d %d,%d %d,%d %d,%d %d,%d" % (
                x, 118, x - s // 2, 96, x, 96 - s, x + s // 2, 96, x + 3, 118),
            "-fill", "rgba(255,196,92,%s)" % a2,
            "-draw", "polygon %d,118 %d,102 %d,%d %d,102 %d,118" % (
                x, x - s // 4, x, 104 - s // 2, x + s // 4, x + 2),
        ] for (i, (x, s, a, a2)) in enumerate([
            (64, 54, 0.95, 0.95), (192, 70, 0.75, 0.8), (320, 84, 0.5, 0.6), (448, 96, 0.3, 0.4),
        ])], []),
        "assets/production/fx/burst-fire.png",
    ])
    # FROST: six-spoke snow shards.
    frost = ["-size", "512x128", "xc:none"]
    for (i, (x, r, w, a)) in enumerate([
            (64, 34, 5, 0.95), (192, 44, 4, 0.75), (320, 54, 3, 0.5), (448, 62, 2, 0.3)]):
        frost += ["-stroke", "rgba(191,238,245,%s)" % a, "-strokewidth", str(w),
                  "-draw", "line %d,%d %d,%d" % (x, 64 - r, x, 64 + r),
                  "-draw", "line %d,%d %d,%d" % (x - r, 64, x + r, 64),
                  "-draw", "line %d,%d %d,%d" % (x - r // 2, 64 - r // 2, x + r // 2, 64 + r // 2),
                  "-draw", "line %d,%d %d,%d" % (x - r // 2, 64 + r // 2, x + r // 2, 64 - r // 2),
                  "-draw", "line %d,%d %d,%d" % (x - 8, 64 - r + 8, x, 64 - r + 16),
                  "-draw", "line %d,%d %d,%d" % (x + 8, 64 - r + 8, x, 64 - r + 16)]
    frost += ["assets/production/fx/burst-frost.png"]
    run(frost)
    # LIGHTNING: jagged forks.
    run([
        "-size", "512x128", "xc:none", "-stroke", "none",
        *sum([[
            "-fill", "rgba(213,199,255,%s)" % a,
            "-draw", "polygon %d,14 %d,58 %d,50 %d,114 %d,62 %d,70 %d,20 %d,28" % (
                x - 6, x + 8, x - 2, x + 14, x - 4, x + 6, x - 12, x - 2),
            "-fill", "rgba(255,255,255,%s)" % a,
            "-draw", "polygon %d,22 %d,58 %d,52 %d,104 %d,58 %d,64 %d,26" % (
                x - 2, x + 6, x, x + 9, x - 1, x + 4, x - 7),
        ] for (x, a) in [(64, 0.95), (192, 0.72), (320, 0.48), (448, 0.28)]], []),
        "assets/production/fx/burst-lightning.png",
    ])
    # POISON: rising bubbles.
    run([
        "-size", "512x128", "xc:none", "-stroke", "none",
        *sum([[
            "-fill", "rgba(143,211,118,%s)" % a,
            "-draw", "circle %d,%d %d,%d" % (x, y, x, y - r),
            "-stroke", "rgba(206,244,190,%s)" % a, "-stroke-width", "2", "-fill", "none",
            "-draw", "circle %d,%d %d,%d" % (x, y, x, y - r),
            "-stroke", "none",
        ] for (x, y, r, a) in [
            (52, 96, 16, 0.9), (76, 66, 10, 0.9), (66, 40, 6, 0.9),
            (184, 100, 20, 0.7), (206, 64, 12, 0.7), (196, 36, 7, 0.7),
            (316, 102, 24, 0.45), (342, 62, 14, 0.45), (330, 32, 8, 0.45),
            (446, 104, 27, 0.26), (474, 60, 15, 0.26), (460, 28, 9, 0.26),
        ]], []),
        "assets/production/fx/burst-poison.png",
    ])
    for name in ("fire", "frost", "lightning", "poison"):
        p = "assets/production/fx/burst-%s.png" % name
        probe(p, [(500, 4, "a", 0.0, 0.08)])
        probe_mean(p, "128x128+0+0", 0.03, 1.01, "frame0")
        probe_mean(p, "128x128+384+0", 0.0, 0.9, "frame3-fades")


# --------------------------------------------------------------------------
# Combat status sprites: shield hex, hit spark, star burst, arrows.
# --------------------------------------------------------------------------
def gen_combat_sprites():
    run([
        "-size", "128x128", "xc:none", "-stroke", "#78c6c6", "-stroke-width", "7",
        "-fill", "rgba(120,198,198,0.14)",
        "-draw", "polygon 64,8 112,36 112,92 64,120 16,92 16,36",
        "-stroke", "#f4d67f", "-stroke-width", "3", "-fill", "none",
        "-draw", "polygon 64,20 102,42 102,86 64,108 26,86 26,42",
        "-stroke", "#e9dfcb", "-stroke-width", "4",
        "-draw", "line 64,44 64,84",
        "-draw", "line 44,56 84,56",
        "assets/production/fx/shield-hex.png",
    ])
    run([
        "-size", "96x96", "xc:none", "-stroke", "none",
        "-fill", "rgba(255,244,214,0.95)",
        "-draw", "polygon 48,2 55,38 90,48 55,56 48,94 41,56 6,48 41,38",
        "-fill", "rgba(244,214,127,0.85)",
        "-draw", "polygon 48,14 53,42 82,48 53,53 48,82 43,53 14,48 43,42",
        "-fill", "rgba(255,255,255,0.95)",
        "-draw", "circle 48,48 48,34",
        "-stroke", "rgba(255,244,214,0.6)", "-stroke-width", "3",
        "-draw", "line 48,4 48,20", "-draw", "line 48,76 48,92",
        "-draw", "line 4,48 20,48", "-draw", "line 76,48 92,48",
        "assets/production/fx/hit-spark.png",
    ])
    run([
        "-size", "96x96", "xc:none", "-stroke", "none",
        "-fill", "rgba(244,214,127,0.95)",
        "-draw", "polygon 48,0 56,38 96,48 56,56 48,96 40,56 0,48 40,38",
        "-fill", "rgba(255,250,230,0.98)",
        "-draw", "polygon 48,16 53,43 80,48 53,53 48,80 43,53 16,48 43,43",
        "-fill", "rgba(255,255,255,1)",
        "-draw", "circle 48,48 48,40",
        "-stroke", "rgba(244,214,127,0.55)", "-stroke-width", "2",
        "-draw", "line 70,26 78,18", "-draw", "line 26,70 18,78",
        "-draw", "line 70,70 78,78", "-draw", "line 26,26 18,18",
        "assets/production/fx/star-burst.png",
    ])
    run([
        "-size", "64x64", "xc:none", "-stroke", "none",
        "-fill", "#78ce9b",
        "-draw", "polygon 32,8 54,34 42,34 42,56 22,56 22,34 10,34",
        "-fill", "#101e25",
        "-draw", "polygon 32,18 44,32 38,32 38,48 26,48 26,32 20,32",
        "assets/production/fx/arrow-up.png",
    ])
    run([
        "-size", "64x64", "xc:none", "-stroke", "none",
        "-fill", "#df9d8b",
        "-draw", "polygon 32,56 10,30 22,30 22,8 42,8 42,30 54,30",
        "-fill", "#101e25",
        "-draw", "polygon 32,46 20,32 26,32 26,16 38,16 38,32 44,32",
        "assets/production/fx/arrow-down.png",
    ])
    probe("assets/production/fx/shield-hex.png", [(2, 2, "a", 0.0, 0.05), (64, 48, "a", 0.10, 1.01)])
    probe("assets/production/fx/hit-spark.png", [(2, 2, "a", 0.0, 0.05), (48, 48, "a", 0.8, 1.01)])
    probe("assets/production/fx/star-burst.png", [(2, 2, "a", 0.0, 0.05), (48, 48, "a", 0.8, 1.01)])
    probe("assets/production/fx/arrow-up.png", [(2, 2, "a", 0.0, 0.05), (32, 40, "a", 0.5, 1.01)])
    probe("assets/production/fx/arrow-down.png", [(2, 2, "a", 0.0, 0.05), (32, 24, "a", 0.5, 1.01)])


# --------------------------------------------------------------------------
# Rarity glow pools: recolor the proven fx-glow-gold alpha mask.
# --------------------------------------------------------------------------
def gen_glows():
    src_alpha = "/tmp/glow_mask.png"
    run(["assets/production/fx/fx-glow-gold.png", "-alpha", "extract", src_alpha])
    for name, color in (("green", "#78ce9b"), ("blue", "#66c9e8"), ("steel", "#a9b9c5"),
                        ("ember", "#f2a24f")):
        out = ensure("assets/production/fx/fx-glow-%s.png" % name)
        run(["-size", "256x256", "xc:" + color, src_alpha,
             "-compose", "CopyOpacity", "-composite", out])
        probe(out, [(128, 128, "a", 0.85, 1.01), (2, 2, "a", 0.0, 0.06)])
    if os.path.exists(os.path.join(ROOT, src_alpha)):
        os.remove(os.path.join(ROOT, src_alpha))


def main():
    os.chdir(ROOT)
    gen_coins()
    gen_medals()
    gen_chests()
    gen_bursts()
    gen_combat_sprites()
    gen_glows()
    if FAILURES:
        print("FAILURES (%d):" % len(FAILURES))
        for f in FAILURES:
            print(" -", f)
        sys.exit(1)
    print("PASS7_FX_ASSETS_OK")


if __name__ == "__main__":
    main()
