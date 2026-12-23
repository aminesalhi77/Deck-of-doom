# Interface links and PC navigation — first implementation batch

> **Historical project snapshot:** the route notes below describe an earlier four-item desktop bottom bar. The current desktop has five primary destinations; use `README.md` and `reference-research/WHOLE_GAME_DESIGN_AND_IMPLEMENTATION_STUDY.md` for the current source baseline. The reference-declaration caveats below remain relevant.

## Evidence and limits

Reference examined: `black_deck_re` revision `16d344fad82b741779e8fe5505907d87e524aaca`. This is a focused first pass, not a complete map of 55,000 files. The exported C# declarations named below have empty/default bodies. A method or field name establishes a declared UI element or entry point, **not** the actual destination, routing mechanism, placement, transition or runtime sequence.

### Reference main menu

- `unity-scripts/BlackDeck.UI/BlackDeck/UI/MainMenuWindow.cs` declares a `TopPanel`, `MainMenuWindowButtons`, a `TwoPageSwapScroll`, theme images, snow particle, `OnBack`, page-changed, open-window and after-close-window callbacks. Their bodies are empty in this export. We cannot infer exact back behavior, positions, whether snow is active, or the contents of each page.
- `unity-scripts/BlackDeck.UI/BlackDeck/UI/MainMenuWindowButtons.cs` declares named click methods for campaign, arena, dungeons, guilds, town hall, forge, market, deck manager, summon, quests, shop and other destinations. It also declares different button backgrounds, lock text/icons and alert objects. This establishes a menu inventory and input entry points, not confirmed source-to-destination calls or layout.
- `unity-scripts/BlackDeck.UI/BlackDeck/UI/MainMenuWindowAnim.cs` declares a logo dissolve, canvas groups, bird objects, tween collections, load and skip hooks. None of the exported bodies show the actual motion, ordering, timing or artwork.
- `unity-scripts/BlackDeck/BlackDeck/IFeatureMainMenu.cs` declares opening and exit-to-main-menu operations. `unity-scripts/BlackDeck.Feature/BlackDeck/Features/FeatureMainMenu.cs` declares async open/popups and pre-battle window features, but the exported methods/state-machine bodies are stubs. A connection to a particular screen cannot be proven merely by the field names.

**Reference edges verified from these declarations:** none at the implementation-call level in this batch. Click-handler names are *candidate* edges for later caller/ISIL review. Do not present them as recovered routing.

## Deck of Doom: implemented routes in current GDScript

These are **our project's existing/current code paths**, not reference behavior. `scripts/desktop.gd` owns the current modal string and screen drawing; `scripts/hub.gd` supplies shared state, assets and input context. Four routes are in the bottom bar:

| Source | Control | Destination/guard | State and effect |
|---|---|---|---|
| Any normal desktop screen | World / Campaign / Your Deck / Artifacts bottom button or keys 1–4 | Requested route, except unfinished battle prompts for retreat | `_navigate` clears history; current selection, equipment and progress stay in `game`. |
| World | World marker | Named route; several show an unavailable message | World scrolling is visual; unused destinations are not implemented. |
| Campaign | Unlocked stage | Battle only if deck ready and `battle.start` succeeds | Sets stage index, resets displayed reward. Locked/invalid deck gives notice. |
| Campaign | Edit your deck | Deck | Does not create a new battle. |
| Deck | Campaign | Campaign | Existing selection toggles save through game state. |
| Artifacts | previous/next, equip and upgrade | Same screen | Existing game state handles equipment/save; not a new inventory system. |
| Battle | bottom route or Escape before battle ends | Retreat confirmation → cancel or destination | Leaving is explicitly confirmed; no claim that this is the reference's flow. |
| Battle | Attack / return | Same battle until resolved; then campaign | Existing battle is limited and not yet the planned multi-slot decision system. |
| Battle | History / H | History overlay | Close/back returns to battle; wheel/arrows scroll. |
| Other unimplemented destination | Return | World | Shows unavailable status rather than pretending a feature is complete. |

Transitions are currently a project-owned 0.32-second fade with a modal change halfway. Reduced motion changes immediately. There is no general route stack; Escape uses explicit rules (`battle` → campaign, otherwise world). The existing navigation is hand-drawn in a single large Control, and keyboard shortcuts are not a complete accessible focus-navigation solution. Back-stack, focus, proper scene ownership, and cancellation remain future work.

## This batch's interface change

- Replaced the desktop left navigation rail with four bottom buttons and retained 1–4 shortcuts. Reused existing project icons; newly generated icon candidates are **not integrated** because their opaque black backgrounds and legibility need preparation and in-context review.
- Moved the reduced-motion toggle into the bottom bar, preserving the existing save operation and confirmation message.
- Removed desktop portrait preloads and replaced all `_draw_portrait` rendering calls with neutral framed empty space. Character data is untouched. This addresses display, not a deletion of existing files or character data.
- The content layout still uses coordinates designed around a left margin; a quiet background fills that space rather than falsely claiming the complete desktop has been redesigned. Atmospheric assets and transitions require real visual review.
- Existing campaign/deck/inventory/battle behavior is preserved in intent, but compatibility and appearance are unverified until the game/tests run in Godot 4.7 with a renderer.

## Outstanding navigation/design work

1. Trace more reference links using actual call sites/ISIL and record unsupported instructions; examine exported hierarchies and real screenshots separately for placement.
2. Complete a coherent desktop composition without a wasted margin, not just relocate controls; preserve independent world backgrounds and the approved battle concept direction.
3. Prepare original candidate images with usable alpha/crop and create remaining required icons/button states. Inspect rendering at real scale before adopting them.
4. Replace modal-string routing with an explicit, tested route/back model where useful; preserve state, handle focus and cancel transitions when appropriate.
5. Add real keyboard focus/activation, screen announcements as appropriate, and verify reduced motion, retreat confirmation and save errors.
6. Test on Godot 4.7 and perform actual graphical review; no available headless test can certify visual quality.
