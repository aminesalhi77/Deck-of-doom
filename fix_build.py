#!/usr/bin/env python3
"""
fix_build.py — Batch 1 C# build fixer.
Run from repo root:  python3 fix_build.py
Then:                dotnet build

Fixes:
  1. Excludes MyGame/ + thirdparty/ + backup dir from Godot .csproj
     (removes ~44 errors from Stride sample project + duplicate top-level)
  2. Renames Godot 3 / GDScript type names to Godot 4 C# equivalents
     PackedVector2Array -> Vector2[], AABB -> Aabb, Vector2i -> Vector2I, etc.
  3. Adds `new` to Desktop._focus_campaign_frontier (CS0108 warning)
  4. Deletes stale .godot/mono/temp/obj + bin/obj
Backs up every modified file to _backup_build_fix/ (itself excluded from build).
"""
import re
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parent
BACKUP = ROOT / "_backup_build_fix"
BACKUP.mkdir(exist_ok=True)

def backup(path: Path):
    rel = path.relative_to(ROOT)
    dst = BACKUP / rel
    dst.parent.mkdir(parents=True, exist_ok=True)
    if not dst.exists():
        shutil.copy2(path, dst)
    print(f"  backed up: {rel}")

# ---------- 1. Patch .csproj to exclude non-game C# trees ----------
csproj = next(ROOT.glob("*.csproj"), None)
if csproj is None:
    print("ERROR: no .csproj found at repo root"); raise SystemExit(1)

backup(csproj)
text = csproj.read_text()
if "MyGame/**/*.cs" not in text:
    block = (
        '  <ItemGroup>\n'
        '    <Compile Remove="MyGame/**/*.cs" />\n'
        '    <Compile Remove="thirdparty/**/*.cs" />\n'
        '    <Compile Remove="_backup_build_fix/**/*.cs" />\n'
        '  </ItemGroup>\n'
    )
    m = re.search(r'(<Project[^>]*>\s*\n)', text)
    if m:
        text = text[:m.end()] + block + text[m.end():]
    else:
        text = text.replace("</Project>", block + "</Project>")
    csproj.write_text(text)
    print(f"✓ {csproj.name}: excluded MyGame + thirdparty + backup")
else:
    print(f"✓ {csproj.name}: exclusions already present")

# ---------- 2. Godot type name fixes ----------
TYPE_FIXES = [
    (r'\bPackedVector2Array\b', 'Vector2[]'),
    (r'\bPackedVector3Array\b', 'Vector3[]'),
    (r'\bPackedStringArray\b', 'string[]'),
    (r'\bPackedInt32Array\b',  'int[]'),
    (r'\bPackedInt64Array\b',  'long[]'),
    (r'\bPackedFloat32Array\b','float[]'),
    (r'\bPackedFloat64Array\b','double[]'),
    (r'\bPackedColorArray\b',  'Color[]'),
    (r'\bAABB\b',              'Aabb'),
    (r'\bVector2i\b',          'Vector2I'),
    (r'\bVector3i\b',          'Vector3I'),
]

for f in [ROOT / "scripts" / "Desktop.cs", ROOT / "scripts" / "Hub.cs"]:
    if not f.exists():
        print(f"  SKIP (not found): {f.name}"); continue
    backup(f)
    t = f.read_text()
    n = 0
    for pat, repl in TYPE_FIXES:
        t, c = re.subn(pat, repl, t)
        n += c
    f.write_text(t)
    print(f"✓ {f.name}: {n} type-name replacements")

# ---------- 3. CS0108 fix: `new` on Desktop._focus_campaign_frontier ----------
desktop = ROOT / "scripts" / "Desktop.cs"
t = desktop.read_text()
pat = re.compile(
    r'(\b(?:public|protected|private|internal)\s+)'
    r'(?!new\b|override\b|virtual\b|static\b|abstract\b)'
    r'([\w<>\[\],\s?]*?_focus_campaign_frontier\s*\()'
)
t2, n = pat.subn(r'\1new \2', t, count=1)
if n:
    desktop.write_text(t2)
    print("✓ Desktop.cs: added `new` to _focus_campaign_frontier (CS0108)")
else:
    print("  _focus_campaign_frontier: already fixed or not found")

# ---------- 4. Clean stale build state ----------
for p in [
    ROOT / "bin",
    ROOT / "obj",
    ROOT / ".godot" / "mono" / "temp" / "obj",
    ROOT / ".godot" / "mono" / "temp" / "bin",
]:
    if p.exists():
        shutil.rmtree(p)
        print(f"✓ removed {p.relative_to(ROOT)}")

print("\nAll mechanical fixes applied. Backups in _backup_build_fix/.")
print("Now run:  dotnet build")
