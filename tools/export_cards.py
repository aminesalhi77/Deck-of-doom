#!/usr/bin/env python3
"""Export every card in scripts/game_state.gd to data/cards/<id>.json.

One JSON file per card — follows Black Deck RE's Shard_<name>.json
one-file-per-card convention, but carries real card data instead of
sprite metadata. Rerun after any roster change:
    python3 tools/export_cards.py
"""
import json, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "scripts", "game_state.gd")
OUT = os.path.join(ROOT, "data", "cards")


def _effect_label(a: dict) -> str:
    fx = a.get("fx", {})
    labels = {"shield": "+%d SHIELD", "crit": "+%d%% CRIT CHANCE",
              "protect": "+%d%% PROTECTION", "thorns": "+%d THORNS",
              "evade": "+%d%% EVADE", "lifesteal": "+%d%% LIFESTEAL",
              "regen": "+%d REGEN"}
    for key, value in fx.items():
        if key in labels:
            return labels[key] % int(value)
    return ""


def main():
    src = open(SRC).read()
    consts = dict(re.findall(r'const ([A-Z_]+) = \{"id": "([a-z_]+)"', src))
    m = re.search(r"const HEROES := \[([^\]]*)\]", src)
    if not m:
        sys.exit("HERES const not found")
    hero_ids = {consts[n.strip()] for n in m.group(1).split(",")}
    cards = {}
    for mm in re.finditer(r'\{"id": "([a-z_]+)", ([^}]*)\}', src):
        cid = mm.group(1)
        body = mm.group(0)
        if cid in cards or '"strength"' not in body:
            continue
        def field(key, cast=str):
            f = re.search(r'"%s": "?([^",}]+)"?' % key, body)
            return cast(f.group(1)) if f else None
        cards[cid] = {
            "id": cid,
            "name": field("name"),
            "category": field("category"),
            "type": field("type"),
            "element": field("element"),
            "strength": field("strength", int),
            "rarity": field("rarity"),
            "passive": field("passive"),
            "family": field("family"),
            "hero": cid in hero_ids,
            "portrait": f"assets/production/units/{cid}.png",
        }
    os.makedirs(OUT, exist_ok=True)
    for cid, card in cards.items():
        with open(os.path.join(OUT, cid + ".json"), "w") as f:
            json.dump(card, f, indent=2, ensure_ascii=False)
            f.write("\n")
    n_hero = sum(1 for c in cards.values() if c["hero"])
    print(f"exported {len(cards)} cards ({n_hero} heroes) to data/cards/")
    export_equipment(src)

def export_equipment(src):
    """One JSON per equipment piece: data/equipment/<id>.json."""
    import re as _re
    m = _re.search(r"const ARTIFACTS = \[\n(.*?)\n\]", src, _re.S)
    if not m:
        sys.exit("ARTIFACTS const not found")
    out = os.path.join(ROOT, "data", "equipment")
    os.makedirs(out, exist_ok=True)
    n = 0
    for dm in _re.finditer(r'\{"id": "([a-z_]+)", ([^}]*)\}', m.group(1)):
        body = dm.group(0)
        def field(key, cast=str):
            f = _re.search(r'"%s": "?([^",}]+)"?' % key, body)
            return cast(f.group(1)) if f else None
        fx = {}
        fm = _re.search(r'"fx": \{([^}]*)\}', body)
        if fm:
            for km in _re.finditer(r'"([a-z]+)": (\d+)', fm.group(1)):
                fx[km.group(1)] = int(km.group(2))
        piece = {
            "id": dm.group(1),
            "name": field("name"),
            "flat": field("flat", int),
            "percent": field("percent", int),
            "price": field("price", int),
            "rarity": field("rarity"),
            "set": field("set"),
            "ability": field("ability"),
            "fx": fx,
            "effect": _effect_label({"fx": fx}),
            "icon": f"assets/production/equipment/{dm.group(1)}.png",
        }
        with open(os.path.join(out, piece["id"] + ".json"), "w") as f:
            json.dump(piece, f, indent=2, ensure_ascii=False)
            f.write("\n")
        n += 1
    print(f"exported {n} equipment pieces to data/equipment/")


if __name__ == "__main__":
    main()
