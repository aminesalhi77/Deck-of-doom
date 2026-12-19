# oil-ui design study — motion, ambient and layout takeaways for Deck of Doom

Source: `github.com/oil-oil/oil-ui` (cloned for study; version tag in `SKILL.md` 0.37.0).
oil-ui is a **UI design skill corpus for AI coding agents**: a workflow (`SKILL.md`), a set
of reference manuals (`references/`) and a motion-pattern library
(`skills/oil-motion-effect/references/patterns-*.md`). Nothing from it ships in our repo —
it is a design-methodology study, like our Black Deck studies. Tags: `[oil-ui]` = their
rule, `[project decision]` = how Deck of Doom applies it.

## 1. Motion philosophy (`references/motion.md`)

### The three motions every screen must have `[oil-ui]`

1. **Primary action feedback** — press responds instantly; completion hands back a result
   (button sinks and returns, a check draws, a number rolls to its new value).
2. **State-change provenance** — selection, expand, view swap, list add/remove must show
   where the thing came from and where it went.
3. **First-entry entrance** — the protagonist arrives first, the rest follow in reading
   order with 40–80 ms stagger, total ≤ 600 ms, played **only on first entry** (never on
   re-render or state restore).

Any motion beyond these must earn its place as feedback, guidance, continuity or brand
expression; scroll-fade-ins, parallax, mouse-followers and decorative loops are the usual
noise.

### Feel = action + material, with spring numbers `[oil-ui]`

| Action | Material reference | stiffness / damping | Use |
|---|---|---|---|
| click | magnet snap, latch | 350–400 / 10–15 | buttons, switches, dropdowns |
| slide | door closer, drawer damper | 250–300 / 20–25 | sheets, drawers |
| flow | pouring honey, drifting fog | 150–200 / 30–40 | page transitions, hero reveals |
| slam | hammer, heavy on table | 400–500 / 5–10 | confirmations, completion |
| bounce | rubber ball, trampoline | 300 / 8 | celebration, game feel |
| float | helium balloon, drifting seed | 100 / 25 | idle loops, dreamy scenes |

Heavy materials (stone, metal) lean click/slam; light ones (paper, cloth, fog) lean
float/flow. High-frequency actions get short motions. **Overshoot scales with area**:
full pages/panels ≤ 1–2 % overshoot; small badges may pop 10–20 %.

### Echo: motions must connect (`呼应`) `[oil-ui]`

- A change travels **the same path** it was caused on: the end of one motion is the start
  of the next; nothing animates independently of what caused it.
- Start **from the operated element** (the thing you clicked is the origin of the motion).
- **One switch = one direction**; mixed directions read as unrelated animations.
- **Protagonist first**, followers 40–80 ms later with smaller amplitude.
- **Shape handoff**: the clicked element becomes the hero of the next screen (shared
  element), so users see it is the same thing.

### Screen transitions `[oil-ui]`

- **Direction consistency**: next screen enters from the right, previous from the left;
  open/close are inverse processes; side panels slide from their own side. Arbitrary
  directions confuse more than no animation.
- **Shape-only changes must not crossfade** (the two differently-scaled copies ghost);
  only content replacement fades.
- **Leave / join / stay are handled separately** (remove fades out, new fades in, staying
  items slide to their new positions) — one shared fade makes whole lists flicker.
- **Selected indicator = one moving slab** that slides to the new item (segmented
  controls, tabs, list current-item), never "old off + new on". Width changes animate too.
- **Prepare the destination first** — preload/pre-render before the transition, never
  animate into a white frame.
- **Exit is faster than enter**: exit ≈ 60–70 % of enter duration with an accelerating
  curve; enter decelerates.
- **Edge feedback**: at the first/last item, a small bounce (10–15 px round trip) instead
  of a dead stop.
- Page-transition strategies ranked by risk: **Curtain/Wipe** (safest — cover, swap,
  uncover), **Overlapping** (both pages present, push/offset), **Shared-element**
  (smoothest, most fragile — always keep a show-in-place fallback).

### Durations `[oil-ui]`

| Target | Duration |
|---|---|
| press / toggle / selected indicator | 150–300 ms (press scale 0.96–0.98) |
| dropdown / bubble / hint | 180–250 ms (scale from ~0.96, never from 0) |
| panel / drawer / sidebar | 250–400 ms by travel distance |
| **page or view switch** | **350–500 ms** (over 500 ms feels like waiting) |
| first-entry stagger | 40–80 ms per item, ≤ 600 ms total |

### Other rules worth keeping `[oil-ui]`

- Announce invisible results with a short notice that states **the actual result**
  ("Copied: …" not "Success").
- Animations must be **interruptible**: a new gesture continues from the current value;
  business state updates immediately, never waits for the animation.
- Reduced motion: all state lands immediately, nothing required waits for playback.
- Check by operating at normal speed, then reversing, then rapid-firing: no ghosts, no
  jumps, no stuck mid-states.

## 2. Ambient & background motion (`patterns-ambient.md`) `[oil-ui]`

Hard performance/quality ceilings (their "every card must obey"):

1. **At most ONE ambient motion per viewport** — never stack fluid gradient + aurora +
   floating particles.
2. **Pause when off-screen / hidden tab.**
3. **Low-end devices fall back to the static first frame.**
4. **Reduced motion freezes everything** to static composition.

Patterns studied:

- **Restrained fluid gradient**: two low-saturation blobs drifting on a 14–20 s sine,
  displacement ≤ 12 % of the container, animate only `translate`/`scale` (blur is
  precomputed once). Wrong: five neon balls colliding every 2 s.
- **Grain**: static fractal-noise tile at opacity 0.04–0.07 to kill gradient banding;
  at most one grain layer; never recompute the noise seed per frame.
- **Aurora ribbon**: ONE soft light band, slow arc/tilt, played on first entry or theme
  change — not a continuous disco.
- **Pointer/gyro parallax card**: foreground/background shift a few pixels in opposite
  directions, clamped to ±8 px / ±3.5°, damped follow, glide back on leave.

## 3. Card motion (`patterns-card.md`) `[oil-ui]`

- **Hover tilt + sheen**: `perspective(800px)`, max tilt **±3.5°**, a radial gloss whose
  position follows the pointer; press scales to 0.985; leave glides back; disabled on
  touch and under reduced motion. Wrong: 15° tilts (text goes soft), sheen not following
  the tilt, tilting a row of six dense text cards.
- **Card expands to full page**: the clicked card keeps its container and grows into the
  page (shared element); siblings shift 12 px and fade; content fades in 60 ms later;
  exit is faster and drops 8 px + scales to 0.94.
- Card-to-card handoffs (fan spread, ring carousel, swipe-away) all keep one direction
  and one protagonist.

## 4. Navigation (`patterns-navigation.md`) `[oil-ui]`

- **Tab/pill switching**: the indicator is an independent layer that **slides** between
  slots (`snap` feel); the newly selected icon pops to at most 1.12× and settles; the old
  icon only drops opacity (it must not bounce backwards). Reduced motion jumps the slab
  instantly and skips the icon pop.

## 5. Light (`references/light-path.md`) and layout (`references/layout-and-viewport.md`)

- Their light-path workflow: write six lines of intent → implement → **screenshot, look,
  change** → independent review → deliver. (We cannot screenshot in headless CI; our
  equivalent is probes + honest "pending visual verification" notes in GAME_RULES.)
- Layout: precise reproduction first; validate at the target viewport, not by stretching.

## 6. Project decisions for pass 9 `[project decision]`

| oil-ui rule | Our application |
|---|---|
| Direction-consistent transitions + exit faster than enter | Modal navigation gets a **directional gold-edged wipe** (curtain strategy — safest) whose sweep direction follows the nav rail order, with the **page backdrop panning along** (parallax ~35 %) so the world feels connected across the swipe. |
| One moving slab for selection | The nav rail's active indicator becomes a **slab that slides** between rail slots (snap feel, icon pop ≤1.12×, old item only dims). |
| Three motions per screen / first-entry entrance | Deck builder plays a one-time entrance: hero portrait first, then deck cards with 40–80 ms stagger (motion-gated). |
| Ambient ceilings | Modal backdrop keeps ONE ambient system (mist bands + shaft + torch breathing are one layered system); the deck hero gets a single slow sheen sweep (entrance-adjacent, not stacked loops elsewhere). |
| Card hover tilt ±3.5° + pointer gloss | Deck-grid cards tilt ≤ ~3° equivalent (rotation ≤ 0.05 rad) with a pointer-following gloss rectangle; press 0.985; reduced motion = border brighten only. |
| Page switch 350–500 ms | Existing `transition_duration = 0.32 s` stays (inside budget at the fast end). |
| Exit 60–70 % of enter | The wipe's uncover phase runs at ~0.7× the cover phase duration. |
| Announce actual results | Existing `notice` lines already state results ("Lineup order saved.") — kept and extended for new actions. |
| Reduced motion lands instantly | All new motion (slab, tilt, stagger, wipe, pan) is gated behind `game.reduced_motion`. |

## 7. Explicit non-claims

- oil-ui is a web/CSS skill; spring constants and durations are transferred as *feel*
  guidance, not as literal CSS. Our implementation uses eased GDScript timers and one
  native spring core (pass 9) with hand-chosen equivalents.
- We did not adopt their screenshot-review loop (no display in this environment); visual
  acceptance remains pending real screenshots, as noted in GAME_RULES §39.
- No oil-ui code, assets or brand text ships in Deck of Doom.
