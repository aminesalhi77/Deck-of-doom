#!/usr/bin/env python3
"""Prepare original UI textures and deterministic, character-free procedural assets.

Pillow is only needed when regenerating artwork. Processed assets are committed.
Raw generated sources are intentionally ignored; rerunning without them preserves
already processed sources and still regenerates the procedural UI kit.
"""
from pathlib import Path
import hashlib
import math
import random

from PIL import Image, ImageDraw, ImageFilter, ImageOps

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "art" / "source"
UI = ROOT / "game" / "assets" / "ui"
BG = ROOT / "game" / "assets" / "backgrounds"
UI.mkdir(parents=True, exist_ok=True)
BG.mkdir(parents=True, exist_ok=True)


def cutout(name: str, output: str, max_size: tuple[int, int]) -> None:
    path = SOURCE / name
    if not path.exists():
        return
    image = Image.open(path).convert("RGBA")
    pixels = image.load()
    for y in range(image.height):
        for x in range(image.width):
            r, g, b, a = pixels[x, y]
            magenta = min(r, b) - g
            if r > 90 and b > 90 and magenta > 35:
                strength = min(1.0, max(0.0, (magenta - 35) / 150.0))
                alpha = int(round(a * (1.0 - strength)))
                if alpha < 255:
                    factor = alpha / 255.0
                    if factor > 0.01:
                        r = max(0, min(255, int((r - 255 * (1.0 - factor)) / factor)))
                        b = max(0, min(255, int((b - 255 * (1.0 - factor)) / factor)))
                    else:
                        r = g = b = 0
                pixels[x, y] = (r, g, b, alpha)
    bounds = image.getchannel("A").getbbox()
    if bounds:
        left, top, right, bottom = bounds
        pad = 8
        image = image.crop((max(0, left-pad), max(0, top-pad), min(image.width, right+pad), min(image.height, bottom+pad)))
    image.thumbnail(max_size, Image.Resampling.LANCZOS)
    image.save(UI / output, optimize=True)
    print(f"processed {output}: {image.size}")


def background(name: str, output: str, size: tuple[int, int]) -> bool:
    path = SOURCE / name
    if not path.exists():
        return False
    image = ImageOps.fit(Image.open(path).convert("RGB"), size, Image.Resampling.LANCZOS, centering=(0.5, 0.5))
    image.save(BG / output, "WEBP", quality=88, method=6)
    print(f"processed {output}: {image.size}")
    return True


def save(image: Image.Image, name: str) -> None:
    image.save(UI / name, optimize=True)
    print(f"generated {name}: {image.size}")


def circle_button() -> None:
    scale = 3
    size = 160
    im = Image.new("RGBA", (size*scale, size*scale), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    def box(v): return tuple(int(x*scale) for x in v)
    d.ellipse(box((6, 6, 154, 154)), fill=(9, 15, 21, 245), outline=(8, 11, 15, 255), width=8*scale)
    d.ellipse(box((13, 13, 147, 147)), outline=(126, 99, 63, 255), width=3*scale)
    d.ellipse(box((20, 20, 140, 140)), outline=(39, 54, 62, 255), width=2*scale)
    d.arc(box((17, 17, 143, 143)), 198, 322, fill=(210, 176, 111, 255), width=3*scale)
    d.arc(box((17, 17, 143, 143)), 18, 142, fill=(47, 76, 82, 255), width=3*scale)
    for a in (0, 90, 180, 270):
        t = math.radians(a)
        x, y = 80 + math.cos(t)*69, 80 + math.sin(t)*69
        d.line(box((x-3, y, x+3, y)), fill=(190, 149, 83, 255), width=2*scale)
    im = im.resize((size, size), Image.Resampling.LANCZOS)
    save(im, "circle-button.png")


def frame(name: str, color: tuple[int, int, int], tier: int) -> None:
    scale = 3
    w, h = 256, 352
    im = Image.new("RGBA", (w*scale, h*scale), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    def pts(values): return [(int(x*scale), int(y*scale)) for x, y in values]
    def line(values, fill, width=2): d.line(pts(values), fill=fill, width=int(width*scale), joint="curve")
    outer = [(24,8),(232,8),(248,24),(248,328),(232,344),(24,344),(8,328),(8,24),(24,8)]
    inner = [(28,18),(228,18),(238,28),(238,324),(228,334),(28,334),(18,324),(18,28),(28,18)]
    line(outer, (7, 11, 15, 255), 8)
    line(outer, color + (255,), 3)
    line(inner, (32, 44, 53, 230), 2)
    # Small corner notches are distinct by rarity; no portraits or character art.
    corners = [((8,54),(8,24),(24,8),(54,8)), ((202,8),(232,8),(248,24),(248,54)),
               ((248,298),(248,328),(232,344),(202,344)), ((54,344),(24,344),(8,328),(8,298))]
    for corner in corners:
        line(corner, color + (235,), 4 if tier >= 2 else 3)
    if tier >= 1:
        line([(34,30),(222,30),(226,34),(226,318),(222,322),(34,322),(30,318),(30,34),(34,30)], color + (95,), 1)
    if tier >= 2:
        for x, y in ((24,24),(232,24),(24,328),(232,328)):
            d.polygon(pts([(x,y-7),(x+7,y),(x,y+7),(x-7,y)]), fill=color + (255,))
    if tier >= 3:
        for x, y, sx, sy in ((18,18,1,1),(238,18,-1,1),(18,334,1,-1),(238,334,-1,-1)):
            line([(x,y),(x+22*sx,y),(x+12*sx,y+10*sy),(x,y+22*sy)], color + (210,), 2)
    if tier >= 4:
        glow = im.copy().filter(ImageFilter.GaussianBlur(5*scale))
        glow = glow.point(lambda v: int(v*0.35))
        im = Image.alpha_composite(glow, im)
        d = ImageDraw.Draw(im)
        for x, y in ((24,24),(232,24),(24,328),(232,328)):
            line([(x-11,y),(x+11,y)], (255, 207, 115, 230), 2)
            line([(x,y-11),(x,y+11)], (255, 207, 115, 230), 2)
    # Dark stat wells keep values legible without covering the center art area.
    d.polygon(pts([(14,286),(76,286),(76,338),(27,338),(14,325)]), fill=(8, 12, 17, 190))
    d.polygon(pts([(180,286),(242,286),(242,325),(229,338),(180,338)]), fill=(8, 12, 17, 190))
    line([(14,286),(76,286)], color + (130,), 1)
    line([(180,286),(242,286)], color + (130,), 1)
    im = im.resize((w, h), Image.Resampling.LANCZOS)
    save(im, f"frame-{name}.png")


def card_backdrop() -> None:
    w, h = 256, 352
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    p = im.load()
    mask = Image.new("L", (w, h), 0)
    ImageDraw.Draw(mask).polygon([(25,10),(231,10),(246,25),(246,327),(231,342),(25,342),(10,327),(10,25)], fill=255)
    m = mask.load()
    randomizer = random.Random(71)
    for y in range(h):
        for x in range(w):
            if not m[x, y]: continue
            nx, ny = (x-w/2)/(w/2), (y-h/2)/(h/2)
            radial = math.exp(-(nx*nx*2.6 + ny*ny*2.2))
            noise = randomizer.randrange(-2, 3)
            base = 11 + int(radial*13) + noise
            p[x, y] = (base, base+7, base+12, 255)
    d = ImageDraw.Draw(im)
    for i in range(-h, w, 28):
        d.line([(i, 0), (i+h, h)], fill=(38, 57, 66, 26), width=1)
    pixels = im.load()
    for y in range(h):
        for x in range(w):
            if not m[x, y]: pixels[x, y] = (0, 0, 0, 0)
    save(im, "card-backdrop.png")


def glow() -> None:
    size = 128
    im = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    p = im.load()
    for y in range(size):
        for x in range(size):
            d = math.hypot((x-63.5)/63.5, (y-63.5)/63.5)
            a = int(220 * max(0.0, 1.0-d) ** 3)
            p[x, y] = (255, 255, 255, a)
    save(im, "glow.png")


def vignette() -> None:
    w, h = 360, 640
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    p = im.load()
    for y in range(h):
        for x in range(w):
            nx, ny = abs((x-w/2)/(w/2)), abs((y-h/2)/(h/2))
            edge = max(nx, ny)
            a = int(120 * max(0.0, (edge-0.48)/0.52) ** 1.8)
            p[x, y] = (3, 7, 12, a)
    save(im, "vignette.png")


def emblem() -> None:
    scale = 3
    size = 256
    im = Image.new("RGBA", (size*scale, size*scale), (0,0,0,0))
    d = ImageDraw.Draw(im)
    def box(v): return tuple(int(x*scale) for x in v)
    d.arc(box((24,24,232,232)), 28, 332, fill=(186,143,78,255), width=8*scale)
    d.arc(box((36,36,220,220)), 198, 342, fill=(76,140,151,255), width=3*scale)
    d.polygon([(128*scale,48*scale),(184*scale,128*scale),(128*scale,208*scale),(72*scale,128*scale)], outline=(225,211,170,255), width=6*scale)
    d.line([(128*scale,72*scale),(128*scale,184*scale)], fill=(225,211,170,255), width=5*scale)
    d.line([(96*scale,128*scale),(160*scale,128*scale)], fill=(225,211,170,255), width=5*scale)
    im = im.resize((size,size), Image.Resampling.LANCZOS)
    save(im, "emblem-ashen.png")


cutout("card-frame.png", "card-frame.png", (360, 480))
cutout("button.png", "button.png", (768, 320))
cutout("crest.png", "crest.png", (384, 384))
cutout("ashen-panel.png", "panel-ashen.png", (384, 384))
cutout("ashen-button.png", "button-ashen.png", (768, 192))
background("battlefield.png", "arena.webp", (960, 640))
background("campaign-map.png", "campaign.webp", (720, 1280))
if not background("ashen-hub-portrait-v2.png", "hub-world.webp", (720, 1280)):
    background("ashen-hub-world.png", "hub-world.webp", (720, 1280))
background("ashen-hub-desktop.png", "hub-world-desktop.webp", (1600, 900))
if not background("ashen-campaign-v2.png", "campaign-route.webp", (1080, 2880)):
    background("ashen-campaign-map.png", "campaign-route.webp", (1080, 2880))

circle_button()
card_backdrop()
glow()
vignette()
emblem()
for name, color, tier in [
    ("common", (115, 128, 139), 0),
    ("uncommon", (99, 148, 112), 1),
    ("rare", (78, 160, 190), 2),
    ("epic", (148, 105, 184), 3),
    ("legendary", (192, 143, 70), 4),
]:
    frame(name, color, tier)


def godot_uid(path: str) -> str:
    value = int.from_bytes(hashlib.sha256(path.encode()).digest()[:8], "big") & 0x7fffffffffffffff
    alphabet = "abcdefghijklmnopqrstuvwxy012345678"
    result = ""
    while value:
        value, digit = divmod(value, 34)
        result = alphabet[digit] + result
    return "uid://" + (result or "b")


def import_metadata(path: Path) -> None:
    metadata = Path(str(path) + ".import")
    if metadata.exists(): return
    resource = "res://" + path.relative_to(ROOT / "game").as_posix()
    digest = hashlib.md5(resource.encode()).hexdigest()
    imported = f"res://.godot/imported/{path.name}-{digest}.ctex"
    metadata.write_text(f'''[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\nuid="{godot_uid(resource)}"\npath="{imported}"\nmetadata={{\n"vram_texture": false\n}}\n\n[deps]\n\nsource_file="{resource}"\ndest_files=["{imported}"]\n\n[params]\n\ncompress/mode=0\ncompress/high_quality=false\ncompress/lossy_quality=0.7\ncompress/hdr_compression=1\ncompress/normal_map=0\ncompress/channel_pack=0\nmipmaps/generate=false\nmipmaps/limit=-1\nroughness/mode=0\nroughness/src_normal=""\nprocess/fix_alpha_border=true\nprocess/premult_alpha=false\nprocess/normal_map_invert_y=false\nprocess/hdr_as_srgb=false\nprocess/hdr_clamp_exposure=false\nprocess/size_limit=0\ndetect_3d/compress_to=1\n''', encoding="utf-8")
    print(f"generated {metadata.relative_to(ROOT)}")


for path in list(UI.glob("*.png")) + list(BG.glob("*.webp")):
    import_metadata(path)
