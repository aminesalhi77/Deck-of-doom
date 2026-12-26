# GDScript to C# Migration Status — UNVERIFIED

This is a source-only translation log. No compilation, runtime checks, converter, or toolchain checks were performed. The migrated script paths in `scenes/desktop.tscn` and `scenes/main.tscn` were updated without changing existing UID values; the user will re-save both scenes in the Godot editor to refresh UIDs.

## Source counts and chunk accounting

- `scripts/hub.gd`: 1,231 physical source lines; one chunk, H1.
- `scripts/desktop.gd`: 12,431 physical source lines; all 21 Desktop chunks complete (D1a/D1b through D20).
- Combined source total: 13,662 lines. The user-provided 13,662 count matches the combined files; the current `desktop.gd` itself is 12,431 lines.
- Overall work plan: 22 chunks (H1 + 21 Desktop chunks). Desktop D1 is split into D1a/D1b because its declaration/`_Ready()` span is larger than the 800-line chunk limit. D14 now starts at line 8,027 and includes `_unhandled_input`/`_unhandled_key_input` (8,027–8,459); D14–D19 were rebalanced at method boundaries after this correction.
- Desktop D20 is complete and uses non-contiguous ranges: deferred `_process` (1,061–1,116; 56 lines), deferred `_gui_input` (7,846–7,915; 70 lines), and its own final section (11,977–12,431; 455 lines). Total: 581 source lines (126 deferred + 455 own), within the 1,500-line budget. The 8,027–8,459 input callbacks are assigned to D14, not D20. All 22 planned chunks are complete (13,662 / 13,662 combined source lines).

## Pinned checklist

- [x] D20 includes deferred `desktop.gd` lines 1,061-1,116 (56 lines)
- [x] D20 includes deferred `desktop.gd` lines 7,846-7,915 (70 lines)
- [x] D20 combined source budget is <= 1,500 lines (own range 11,977-12,431 = 455; deferred = 126; total = 581)
- [x] Deferred-to-D20 is resolved: both deferred ranges are translated and each D20 header marker appears once
- [x] All 22 planned chunks are complete: 13,662 / 13,662 combined source lines
- [x] `scenes/desktop.tscn` and `scenes/main.tscn` now reference the migrated C# scripts; existing UID values were preserved. User will re-save both scenes in Godot to refresh UIDs.

## Full Desktop chunk plan

| Chunk | Planned source lines | Section / method cluster |
|---|---:|---|
| D1a | 1–746 | Script header, constants/state, and early texture helpers; first part of D1 split |
| D1b | 747–918 | Remaining initial state, `_uses_mobile_feedback()`, and `_ready()`; completes split D1 |
| D2 | 919–1,060 | Preview lighting, feedback helpers, and opening-intro setup |
| D3 | 1,117–1,872 | Page transitions, viewport setup, drawing helpers, and shared shell header |
| D4 | 1,873–2,613 | Navigation, audio settings, and world-map helpers |
| D5 | 2,614–3,367 | World expedition/markers and dungeon/campaign map helpers |
| D6 | 3,368–4,099 | Campaign node/details and deck-builder helpers |
| D7 | 4,100–4,829 | Card-info and deck/battle presentation method cluster |
| D8 | 4,830–5,545 | Battle presentation and combat interaction helpers |
| D9 | 5,546–6,281 | Battle screens, card details, and associated interactions |
| D10 | 6,282–7,004 | Card-info, codex, and battle-related method cluster |
| D11 | 7,005–7,728 | Remaining card-info/codex and retreat helpers |
| D12 | 7,729–7,845 | Codex/navigation tail immediately before deferred GUI input callback |
| D13 | 7,916–8,026 | Controller navigation helpers between deferred input callbacks |
| D14 | 8,027–8,795 | Deferred unhandled-input callbacks, pointer handling, desktop routing, and dungeon interactions |
| D15 | 8,796–9,503 | Campaign/deck/inventory/battle click routing, shared drawing, and card-info focus helpers |
| D16 | 9,504–10,185 | Card-info activation/interactivity, history/guide, and opening summon helpers |
| D17 | 10,186–10,999 | Summon screen, reveal, portal, result presentation, and initial market helpers |
| D18 | 11,000–11,530 | Market interaction tail and sparring setup |
| D19 | 11,531–11,976 | Sparring info/picker, market crates, and store-heading helpers |
| D20 | 1,061–1,116; 7,846–7,915; 11,977–12,431 | Deferred `_process`/`_gui_input` plus D20's final store/shop/summon-portal section |

## Progress log

| Chunk | State | Source lines converted | Gaps / assumptions |
|---|---|---:|---|
| H1 | Done (H1 1/1; overall chunk 1/22) | 1,231 / 1,231; lines 1–1,231 | `preload` assets mapped to `GD.Load`; script preloads mapped to C# type aliases (`GameState`, `Battle`, `FxDirector`); dynamic Variant conversions and Godot API mappings are inferred and unvalidated. |
| D1a | Done (overall chunk 2/22) | 746 / 746; lines 1–746 | `preload` assets/resources mapped to `GD.Load`; script preloads mapped to type aliases (`UiDesignSystem`, `WorldAtlasStage`); dynamic maps/arrays translated to Godot.Collections; inferred Variant conversions and Godot API mappings remain unverified. |
| D1b | Done (overall chunk 3/22) | 172 / 172; lines 747–918 | `preload` textures mapped to `GD.Load`; Godot node/resource types and dynamic state collections inferred; `AudioManager`/native extension calls and C# override mappings remain unverified. |
| D2 | Done (overall chunk 4/22) | 142 / 142; lines 919–1,060 | Native light-rig calls mapped through `GodotObject.Call`; native return values, Light3D properties/enums, and time/type conversions inferred; unverified. |
| D3 | Done (overall chunk 5/22) | 756 / 756; lines 1,117–1,872 | Includes lines 1,817–1,872; the 56 deferred callbacks are lines 1,061–1,116 and remain assigned to D20. Dynamic Godot dictionary/resource access, viewport enum/API mappings, `AudioManager`, native stage calls, and visuals remain unverified. |
| D4 | Done (merged turn D4+D5; overall chunk 6/22) | 741 / 741; lines 1,873–2,613 | Boundary audit: lines 1,817–1,872 contain shell-focus code (`_shell_restore_return_focus`, `_shell_focus_and_navigate`, `_shell_activate_focus`) already translated in D3; D3 ends at 1,872 and D4 starts at 1,873, so no range is missing. The 56 deferred lines are 1,061–1,116 for D20. Translated with D5 in the 1,495-line merged range; Godot drawing/API and dynamic collection mappings remain unverified. |
| D5 | Done (merged turn D4+D5; overall chunk 7/22) | 754 / 754; lines 2,614–3,367 | Translated with D4 in the 1,495-line merged range; Godot drawing/API and dynamic collection mappings remain unverified. |
| D6 | Done (overall chunk 8/22) | 732 / 732; lines 3,368–4,099 | Campaign node/map/details, enemy preview, and deck focus helpers translated; Godot drawing/text APIs, font metrics, dynamic collections, and Variant conversions remain unverified. |
| D7 | Done (overall chunk 9/22) | 730 / 730; lines 4,100–4,829 | Card-info layouts, relic/skill detail popups, click interactions, text wrapping, and deck entrance easing translated; Godot drawing/font APIs, dynamic dictionaries/arrays, game API mappings, and visuals remain unverified. No compilation, runtime checks, or validation performed.
| D8 | Done (overall chunk 10/22) | 716 / 716; lines 4,830–5,545 | Deck presentation, collection cards, inventory layouts, rarity stars, and battle FX helpers translated; drawing/transforms, dynamic collections, and FX mappings remain unverified. |
| D9 | Done (overall chunk 11/22) | 736 / 736; lines 5,546–6,281 | Inventory screen, results/reward overlay, Town Hall services/records/factions, and Arena viewport helpers translated; rendering, node, and game API mappings remain unverified. |
| D10 | Done (overall chunk 12/22) | 723 / 723; lines 6,282–7,004 | Arena and battle drawing, battle FX state/event handling, transitions, and ability cues translated; Godot APIs, native FX, and dynamic Variant mappings remain unverified. |
| D11 | Done (overall chunk 13/22) | 724 / 724; lines 7,005–7,728 | Battle floaters/card presentation, 3D arena setup, portrait rendering, and codex detail helpers translated. The append-only tail after the D11 marker covers source 7,232–7,728; the next method, `_draw_desktop_codex`, starts at 7,729 (D12). All 27 D11 source functions have C# definitions; 3D/rendering APIs and dynamic game-data mappings remain unverified. |
| D12 | Done (merged turn D12+D13; overall chunk 14/22) | 117 / 117; lines 7,729–7,845 | Codex page rendering, retreat confirmation/route handling, and navigation reset translated; drawing, navigation, and dynamic collection mappings remain unverified. |
| D13 | Done (merged turn D12+D13; overall chunk 15/22) | 111 / 111; lines 7,916–8,026 | Controller navigation policy, button/key mapping, dispatch, and repeat/axis navigation translated; input-event behavior and dispatch through D20 key callbacks remain unverified. |
| D14 | Done (merged turn D14+D15; overall chunk 16/22) | 769 / 769; lines 8,027–8,795 | Includes `_unhandled_input`/`_unhandled_key_input` callbacks, controller input, and pointer/dungeon interactions; event/API mappings remain unverified. |
| D15 | Done (merged turn D14+D15; overall chunk 17/22) | 708 / 708; lines 8,796–9,503 | Campaign/deck/inventory/battle click routing, battle keyboard focus, shared drawing, and card-info focus helpers translated; rendering/game API mappings remain unverified. |
| D16 | Done (merged turn D16+D17; overall chunk 18/22) | 682 / 682; lines 9,504–10,185 | Card-info activation/interactivity, history and battle guide, and the first summon update/profile/reveal helpers translated; dynamic Godot collections and rendering/API mappings remain unverified. |
| D17 | Done (merged turn D16+D17; overall chunk 19/22) | 814 / 814; lines 10,186–10,999 | Summon screen, pool/rates, rarity reveal effects, banner navigation, portal/backdrop, reveal results, and market-tab/balance helpers translated. Stopped before `_draw_market_offer_action` at 11,000 to keep the merged range on a complete-method boundary within budget; Godot/game API mappings remain unverified. |
| D18 | Done (merged turn D18+D19; overall chunk 20/22) | 531 / 531; lines 11,000–11,530 | Market offer/store states and labels, full Market screen, and Sparring Pit screen/slot helpers translated; dynamic game/UI APIs remain unverified. |
| D19 | Done (merged turn D18+D19; overall chunk 21/22) | 446 / 446; lines 11,531–11,976 | Sparring info and picker, interactions, token crates, and shared panel/store heading helpers translated; dynamic game/UI APIs remain unverified. |
| D20 | Done (overall chunk 22/22; deferred-to-D20 resolved) | 581 / 581 total; 126 deferred + 455 own (lines 1,061–1,116, 7,846–7,915, 11,977–12,431) | Final store/shop/portal section and deferred `_process`/`_gui_input` callbacks appended to `scripts/Desktop.cs`; source/API translation remains UNVERIFIED, including Godot UI/3D/material/viewport APIs, dynamic Variant collections, native FX, game-model mappings, cursor/input semantics, and lifecycle ordering. |

Turn 1 — CHUNK H1 DONE: Hub source lines 1–1,231 of 1,231 converted (1,231 lines this turn). Gaps/assumptions: `preload` assets mapped to `GD.Load`; script preloads mapped to C# type aliases; Variant coercions and Godot API mappings remain unverified.

Turn 2 — CHUNK D1a DONE: Desktop source lines 1–746 of 12,431 converted (746 lines this turn). Gaps/assumptions: assets mapped through `GD.Load`; script preloads mapped to C# aliases; untyped dictionaries/arrays and engine API types inferred, not validated.

Turn 3 — CHUNK D1b DONE: Desktop source lines 747–918 of 12,431 converted (172 lines this turn). Gaps/assumptions: resource and Godot types inferred; engine override names, native extension calls, and existing `AudioManager` API remain unverified.

Turn 4 — CHUNK D2 DONE: Desktop source lines 919–1,060 of 12,431 converted (142 lines this turn). Gaps/assumptions: native light-rig calls mapped through `GodotObject.Call`; engine property/API mappings remain unverified. Per-turn source budget is now 1,500 lines from D2 onward; the recorded chunk boundaries remain unchanged as instructed and are within that cap.

Turn 5 — CHUNK D3 DONE: Desktop source lines 1,117–1,872 of 12,431 converted (756 lines this turn). D3 was 756 lines, so the `<400` merge condition did not apply; no D4/D5 merge was made. The 1,500-line per-turn budget remains in effect from D3 onward. Gaps/assumptions: dynamic Godot dictionary/resource calls and UI/API mappings remain unverified.

Turn 6 — CHUNK D4+D5 DONE: merged D4 (741 lines, below the 1,000-line threshold) with D5 (754 lines), translating source lines 1,873–3,367 (1,495 lines total, within the 1,500-line per-turn budget). Boundary resolution: lines 1,817–1,872 contain code and are already translated in D3; they are not missing. D3 ends at 1,872 and D4 starts at 1,873. The deferred 56 lines are callbacks at 1,061–1,116, assigned to D20. Desktop source coverage through line 3,367 accounts for 3,311 lines (excluding the D20 range). Appended to `scripts/Desktop.cs`; provenance is marked UNVERIFIED. Gaps/assumptions: Godot drawing/API mappings, native atmosphere calls, dynamic collections, and Variant conversions remain unverified. No compilation, runtime checks, converter, toolchain checks, or validation performed.

Turn 7 — CHUNK D6 DONE: translated Desktop source lines 3,368–4,099 (732 source lines) and appended the port to `scripts/Desktop.cs`, within the 1,500-line per-turn budget. Marked UNVERIFIED; no compilation, runtime checks, converter, toolchain checks, or validation performed. Corrected Desktop accounting through line 4,099 is 4,043 translated source lines, excluding the 56 callbacks at lines 1,061–1,116 deferred to D20.

Turn 8 — CHUNK D7 DONE: translated Desktop source lines 4,100–4,829 (730 source lines) and appended the port to `scripts/Desktop.cs`, within the 1,500-source-line per-turn budget. Marked UNVERIFIED; Godot drawing/font APIs, dynamic collections, game API mappings, and visuals remain unverified. No compilation, runtime checks, converter, toolchain checks, or validation performed. Deferred-to-D20 pending: yes.

Turn 9 — CHUNK D8+D9 DONE: translated Desktop source lines 4,830–6,281 (1,452 source lines) and appended the port to `scripts/Desktop.cs` within the 1,500-source-line budget. Godot drawing/transform APIs, dynamic collections, scene/rendering APIs, and FX mappings remain unverified. No compilation, runtime checks, converter, toolchain checks, or validation performed. Deferred-to-D20 pending: yes.

Turn 10 — CHUNK D10+D11 DONE: translated Desktop source lines 6,282–7,728 (1,447 source lines) and appended the port to `scripts/Desktop.cs`, within the 1,500-source-line budget. Boundary audit confirms the unmarked D11 tail comprises source lines 7,232–7,431 (200 lines) and 7,432–7,728 (297 lines); the next method `_draw_desktop_codex` starts at 7,729 (D12), so no D12 source is included. All 25 D10 and 27 D11 source functions have matching C# definitions. Exact header counts: D8+D9 = 1; D10 = 1. Godot drawing/3D APIs, native FX, dynamic game-data conversions, and visuals remain unverified. No compilation, runtime checks, converter, toolchain checks, or validation performed. Deferred-to-D20 pending: yes.

Turn 11 — CHUNK D12+D13 DONE: translated D12 source lines 7,729–7,845 (117 lines) and D13 lines 7,916–8,026 (111 lines), 228 source lines total, appending to `scripts/Desktop.cs` within the 1,500-line budget. D12 and D13 headers each appear once. Drawing/navigation mappings and controller input-event behavior remain unverified; no compilation, runtime checks, converter, toolchain checks, or validation performed. Deferred-to-D20 pending: yes.

Turn 12 — CHUNK D14+D15 DONE: translated D14 source lines 8,027–8,795 (769 lines) and D15 lines 8,796–9,503 (708 lines), 1,477 source lines total. D14 starts at 8,027; `_unhandled_input`/`_unhandled_key_input` are included in D14. Header counts: D14 = 1; D15 = 1. D20 retains deferred ranges 1,061–1,116 and 7,846–7,915 plus its own final range 11,977–12,431 (455 lines); planned D20 total is 581 / 1,500 (126 deferred + 455 own), so no D20a/D20b split is needed. Input-event, rendering, and game API mappings remain unverified. No compilation, runtime checks, converter, toolchain checks, or validation performed. Deferred-to-D20 pending: yes.

Turn 13 — CHUNK D16+D17 DONE: translated D16 source lines 9,504–10,185 (682 lines) and D17 lines 10,186–10,999 (814 lines), 1,496 source lines total within the 1,500-line turn budget. The budget endpoint would be 11,003, but `_draw_market_offer_action` begins at 11,000, so translation stopped at the previous complete-method boundary; next start is 11,000. D16 and D17 headers each appear once. The D20 ranges 1,061–1,116 and 7,846–7,915 remain unchecked and deferred; the final D20 section is also untouched. Dynamic Godot collections, rendering APIs, and game API mappings remain unverified. No compilation, runtime checks, converter, toolchain checks, or validation performed. Deferred-to-D20 pending: yes.

Turn 14 — CHUNK D18+D19 DONE: translated D18 source lines 11,000–11,530 (531 lines) and D19 lines 11,531–11,976 (446 lines), 977 source lines total. The source-function audit matched 23 D18 and 19 D19 functions to C# declarations (42 total); D18 and D19 headers each appear once. D20 was not started. Its deferred ranges 1,061–1,116 and 7,846–7,915 remain unchecked, along with its own final section 11,977–12,431. No compilation or runtime checks were performed. Deferred-to-D20 pending: yes.

Turn 15 — CHUNK D20 DONE: appended the final store/shop/summon-portal source range 11,977–12,431 (455 lines) and both deferred ranges, `_process` 1,061–1,116 (56 lines) and `_gui_input` 7,846–7,915 (70 lines), to `scripts/Desktop.cs`; D20 total is 581 source lines. Exact header counts: D20 = 1, D20-deferred-1 = 1, D20-deferred-2 = 1. Source-function audit across all chunks matched 558 / 558 GDScript function starts to C# method declarations (0 missing), including all 12 final-range methods and both deferred callbacks. Updated `scenes/desktop.tscn` and `scenes/main.tscn` script paths while preserving existing UID values. Deferred-to-D20 is resolved. Godot UI/3D/material/viewport APIs, dynamic Variant collections, native FX, game-model mappings, cursor/input semantics, and lifecycle ordering remain unverified. No compilation, runtime, or toolchain checks were performed.

Overall: 13,662 / 13,662 combined source lines converted (1,231 Hub + 12,431 Desktop); 22 / 22 chunks done. `scripts/desktop.gd` has 12,431 physical source lines. All planned Desktop source ranges, including both D20 deferred ranges, are accounted for. The migrated `.tscn` references to `scripts/hub.gd` and `scripts/desktop.gd` are zero; the user will re-save `scenes/main.tscn` and `scenes/desktop.tscn` in Godot to refresh UIDs.
