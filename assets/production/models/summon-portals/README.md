# Summon portal base models

These four generated GLBs are the static, matte architectural bases for the existing four Summon banners. They share a portal aperture and floor footprint, with a different carved motif per reference tier:

| Existing banner | Existing featured rarity | Base GLB | Motif |
| --- | --- | --- | --- |
| Verdant | `uncommon` | `summon-portal-verdant.glb` | Leaf crest and branch reliefs |
| Azure | `rare` | `summon-portal-azure.glb` | Ice-crystal crown and side spires |
| Violet | `epic` | `summon-portal-violet.glb` | Arcane crest and inset rune panels |
| Rainbow | `legendary` | `summon-portal-rainbow.glb` | Celestial compass crown and diamonds |

The game also has a `common` card rarity, but it has no fifth banner/reference. This mapping uses each existing banner's authoritative `featured` field; it does not change rarity labels, rates, guarantees, or prices. The portal selector reads that field from `game_state.gd`.

The GLBs use PBR albedo/metallic/roughness only and contain no emissive material factors. Each model batches its opaque geometry into four material meshes (with non-rendering named markers for important parts) to keep draw-call overhead bounded on mobile. Their glow and motion are separate runtime layers: the portal-face shader, orbit rings, core, caps, particles, lights, and screen-space effects. Rebuild the source models from the repository root with:

```sh
python3 tools/gen_summon_portals.py
```
