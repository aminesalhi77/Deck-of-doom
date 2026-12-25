# Archived 3D Summon portal base models

These four generated GLBs are retained for provenance only; the current game does not load them. The desktop Summon renderer now selects one of four approved integrated 1376 × 768 world plates by the banner's featured rarity; each plate already contains its own gateway. A transparent 2D aperture shader re-samples that opening and a bounded additive radial sprite supplies local bloom—no separate doorway or chamber is composited. The files below document the earlier 3D experiment: they share a portal aperture and floor footprint, with a different carved motif per tier:

| Existing banner | Existing featured rarity | Base GLB | Motif |
| --- | --- | --- | --- |
| Verdant | `uncommon` | `summon-portal-verdant.glb` | Leaf crest and branch reliefs |
| Azure | `rare` | `summon-portal-azure.glb` | Ice-crystal crown and side spires |
| Violet | `epic` | `summon-portal-violet.glb` | Arcane crest and inset rune panels |
| Rainbow | `legendary` | `summon-portal-rainbow.glb` | Celestial compass crown and diamonds |

The game also has a `common` card rarity, but it has no fifth banner/reference. This mapping uses each existing banner's authoritative `featured` field; it does not change rarity labels, rates, guarantees, or prices. The portal selector reads that field from `game_state.gd`.

The archived GLBs use PBR albedo/metallic/roughness only and contain no emissive material factors. Each model batches its opaque geometry into four material meshes (with non-rendering named markers for important parts). Their former glow/motion layers are no longer constructed; they are preserved here with the models strictly as historical source. Rebuild the archived model set from the repository root with:

```sh
python3 tools/gen_summon_portals.py
```
