# User-provided UI redesign references

These images were supplied by the project owner as visual references. They are **reference-only**, not production UI art. This directory sits under `reference-research/` (which has a `.gdignore`) so Godot will not import or preload the 25 MiB reference set at runtime.

| File | Reference area | Design cues to carry into the redesign |
|---|---|---|
| `Gemini_Generated_Image_f978c5338571143f.jpeg` | World hub / main menu | A single illustrated road hub; five readable destinations; compact resource header; persistent bottom navigation; a clear campaign focal point. |
| `image-12.png` | Campaign route after selecting a biome | Breadcrumbs, node completion progress, connected route branches, clear selected-node detail panel, squad preview, and primary battle action. |
| `image-13.png` | Biome world map | Large readable illustrated map, distinct biome silhouettes, lightweight location labels, and selected-biome callout. |
| `image-14.png` | Card information | One strong character portrait, separate equipment and skill areas, obvious stats, readable progression actions, and a clear close affordance. |
| `image-15.png` | Deck builder | Persistent hero/leader panel, lineup strip, collection grid, filters, card rarity hierarchy, and selection state. |
| `image-16.png` | Verdant summon tier | Green tier identity, two preview pedestals, visible pity state, and pull costs. |
| `image-17.png` | Azure summon tier | Blue/ice tier identity and the same reusable altar layout. |
| `image-18.png` | Violet summon tier | Violet/arcane tier identity and the same reusable altar layout. |
| `image-19.png` | Rainbow summon tier | Highest-tier celestial identity, strongest portal treatment, and an explicit guarantee threshold. |
| `image-20.png` | Artifact collection | A focused selected-card rail, owned relic cards, equip/upgrade controls, collection summary, rarity distribution, and set progress. |
| `image-21.png` | Sparring unit picker | Modal unit chooser with availability filters, sorting, readable unit rows, and explicit close action. |
| `image-22.png` | Sparring / training | Six training slots, one active timer, sequential unlock costs, and clear assignment/progression actions. |
| `image-23.png` | Market | Relic/token tabs, rarity-coded item cards, prices, purchase actions, and pagination. |

## Generated UI-art source drafts (reference-only)

`generated-primary-button-source.png`, `generated-secondary-button-source.png`, and `generated-ornate-panel-source.png` are source candidates for the new keyed UI-kit assets. `generated-sparring-training-stand-source-v2.png` is the source for the sparring prop. Their runtime derivatives are built by `tools/process_ornate_ui_assets.py` and live under `assets/ui/` and `assets/production/sparring/`; none of these source images is loaded by the game.

`generated-inventory-vault-backdrop-source.png`, `generated-sparring-yard-backdrop-source.png`, and `generated-market-hall-backdrop-source.png` are full-color, opaque scene sources for the targeted page backgrounds. Their runtime copies are in `assets/production/vault/`, `assets/production/sparring/`, and `assets/production/shop/`; the game does not load these reference-folder copies.

`generated-summon-{verdant,azure,violet,rainbow}-backdrop-source.png` are four reference-only, text-free room paintings made to echo the corresponding summon-tier references. `tools/process_summon_backdrops.py` crops/resamples them to opaque 1920×1080 production plates in `assets/production/summon/` and applies restrained sharpening. `scripts/desktop.gd` requests the selected tier plate asynchronously from the live banner ID, falling back to the legacy chamber until it is ready. The generated sources stay in this reference-only folder; the final compositions have not been reviewed in a running renderer.

`generated-campaign-route-{city,wasteland,forest,desert,mountain,swamp,temple,crypt,island,abyss}-source.png` are ten text-free environment drafts for the selected-region view. A labeled contact sheet was used as a local review aid to verify the filename-to-biome mapping; that temporary sheet is intentionally not part of the committed source set. `tools/process_campaign_route_backdrops.py` center-fits and gently grades the drafts into opaque 1920×1080 RGB plates under `assets/production/campaign/routes/`. The desktop requests the plate for the selected live biome after the overview zoom; campaign nodes, labels, rewards and hit targets remain code/data-driven. The art-to-file mapping was visually checked, but the composed route screen still needs a real renderer review.

Rejected checkerboard-button experiments and the superseded first training-stand draft are local review-only artifacts, not part of the committed source set or runtime. Do not import or use them. The committed runtime-ready button/stand derivatives have transparent alpha; the composed screens still require renderer review.

## Implementation guardrails

- Keep all art plates free of baked-in UI text, prices, progression, or buttons; render live game data with Godot controls.
- Treat screenshot text and numbers as visual examples only. The existing save, summon odds/pity, inventory, deck, and campaign models remain authoritative.
- Reuse a small shared set of panels, buttons, resource pills, card tiles, and navigation rather than making each screen a separate visual language.
- Preserve the project's dark navy/charcoal surfaces, warm brass edges, ivory serif display type, restrained teal accents, and rarity colors.
