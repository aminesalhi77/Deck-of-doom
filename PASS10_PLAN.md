# PASS 10 PLAN — Deck of Doom: combat rebirth, four summons, economy, progression

Status: **DECIDED (§0) — EXECUTE item by item.**
Source: user directive (2026-12-15) + 4 clarifying answers, verbatim intent preserved per item.
Method: follow this file top to bottom; every item has acceptance criteria; finish →
12+ suites green → docs (GAME_RULES §40+) → assets generated → PR merged.
Reference ground rules: `game-ref` is READ-ONLY study material; original navy+gold
assets ship; evidence logged in `reference-research/PASS10_REFERENCE_STUDY.md`.

---

## 0. LOCKED DECISIONS (user answers, verbatim)

- **Q1 squads → "6vs6 3 reserve cards for each side (mine and enemies)"**
  = **9 cards per side: 6 on field, 3 in reserve.** Player: hero + 8 units = 9
  (field = first 6 of the lineup incl. hero, reserve = last 3). Enemy lineups = 9
  (6 field + 3 reserve). Death → random reserve card fills the slot.
- **Q2 combat → "just hp and when melee card attack it do physical contact so it
  hp reduced not like the ranged and no need for button just press the card you
  want to attack with then press card on enemy side you want to attack no button
  needed like guard or whatever… take care some card may have abilities affect
  them like the frozen card that are hit by ice ability so when a melee attack
  them the melee hp didnt reduced cuz the other are frozen"**
  → **HP-only, ZERO action buttons.** Interaction: press own card (select) →
  press enemy card (attack). Melee = physical contact → attacker's HP reduces
  (counter); ranged = no contact → attacker untouched; **frozen (ice) target
  cannot counter → attacker takes no damage.** Damage math (B5): on melee each
  side loses the opponent's pre-hit HP (100 vs 50 → defender dies, attacker at
  50); ranged = defender loses attacker's HP, attacker unchanged.
- **Q3 summon/nav → "the summon should be in that nav in the bottom + its circle
  on the main menu replaced by sparring pit and the market has its own circle too
  and each one ofc has its interface and buttons layout animations etc"**
  → Bottom nav UNCHANGED (WORLD · CAMPAIGN · DECK · **SUMMON** · MARKET ·
  ARTIFACTS). World-map **Summon circle → replaced by SPARRING PIT**; MARKET
  keeps its own circle; every screen gets its own interface/buttons/layout/animation.
- **Q4 shop vs market → TWO screens:** **SHOP** (Daily Offer · Weekly Offer ·
  Supplies — no cards) + **MARKET** (Summon Tokens · Equipment by rarity).

---

## A. Deck builder polish (P10-A)

- **A1. Hover = scale only.** Hovering the hero portrait / card pic must make it get
  a LITTLE BIGGER and nothing else; hover-out returns to normal size.
  NO sideways movement (current tilt/gloss must not translate the card).
- **A2. Detail on CLICK only.** Card details appear when the user CLICKS a card,
  never on hover. Focus = last clicked card; default = first lineup card.
- **A3. Frame beams.** Glowing beam(s) travel around the card frame in a rectangle
  direction, looping, exactly ON the frame path (not inside/outside it).
  - each beam's color = that frame's color (rarity color)
  - the stronger the card, the stronger the beam (brightness / thickness / speed tiers)
  - "cooler but also better" — quality bar: refined, not garish.
  - reduced motion: beams park (static glow).

Acceptance: hover scales ~1.04 with zero lateral shift; detail changes only on
click; beams loop on grid + strip + detail frames, intensity tiers by rarity.

---

## B. Battle redesign (P10-B) — "ITS UGLY AS HELL... follow the reference"

The SAME fight scene in every fight (arena, dungeon, campaign).

- **B1. Fixed sides:** OUR SIDE ALWAYS ON THE LEFT, enemy on the right.
- **B2. 6 cards vs 6 cards + reserve.** When a card dies, a RANDOM reserve card
  takes its place, until one side has no cards left → that side loses.
  Reserve display: card ICONS with a NUMBER ABOVE = remaining cards.
- **B3. Melee:** NO particles, no sword swings (unless added later).
  The card JUMPS / moves forward to the targeted card and attacks.
  If the melee card has an element (fire / ice / poison / lightning), the effect
  appears ON THE ENEMY CARD — never on the attacker's own card.
- **B4. Ranged:** does NOT jump forward — shoots a projectile.
  FOUR glowing detailed attack effects, one per card type/element
  (fire, ice, poison, lightning). Projectile = FX sprite or 3D GLB model
  (decide by what reads best; user open to either).
- **B5. Combat model (pending Q2):** cards have only HP, no shield (except cards
  with an innate shield ability — study Black Deck abilities).
  User example: "my 100 hp card hits another 50 hp card → the other dies and mine
  becomes 50"; ranged: "shoots without physical contact → its hp remains the same
  and the other card's hp reduces".
- **B6. Unified scene:** arena / dungeon / campaign all share this scene and rules.

Acceptance: one battle scene everywhere; left=ours with 6v6+reserve; death triggers
random reserve entry; reserve icons + count; melee jump (no particles) with element
effects on the ENEMY card; ranged stationary shot with 4 distinct glowing element
effects; reduced motion keeps all information.

---

## C. Summon rework (P10-C) — "fix the summon interface"

- **C1. FOUR summons like Black Deck RE:**
  | Banner | Token | Top prize ("the luckiest") |
  |---|---|---|
  | Weak/common summon | **GREEN token** | rare card |
  | Rare summon | **BLUE token** | epic card |
  | Hero summon (heroes only) | **PURPLE token** | legendary hero |
  | Legendary + epic summon | **RAINBOW token** | legendary card |
- **C2. Pity counter per banner (Black Deck style):** spending that banner's
  tokens fills its counter (example: rare summon 0/50). At 50/50 the NEXT summon
  guarantees the banner's top tier. Hitting the top tier EARLY resets the counter
  to 0. Counter visible in the UI.
- **C3. Balance across banners:** pools always include the tiers BELOW the top
  (legendary banner also yields epic UNITS; rare banner yields rare and below;
  common banner's upside is rare) — "so we get balance".
- **C4. Currency:** banners consume their own token (tokens bought in MARKET);
  no direct coin summons.

Acceptance: 4 banners with token costs + visible pity counters + disclosed odds;
commit-before-reveal preserved; deterministic tests for pity math.

---

## D. Shop & Market (P10-D)

- **D1. The shop is "kinda dead" → rebuild with SECTIONS inside, not one flat
  interface.** At least: **Daily Offer** and **Weekly Offer**.
- **D2. The shop does NOT sell cards.** "In the shop we can't buy cards — we buy
  things that help with the game and in the dungeons etc."
- **D3. MARKET ("its not like shop"):** where we buy **summon tokens** and
  **equipment with different rarities** — "also take care of the prices"
  (tiered, documented, balanced).
- **D4. Structure** per Q3/Q4 (nav bar / world circles — user: don't duplicate
  Summon in circles AND bottom section; put Market-type things instead).

Acceptance: sectioned shop UI; zero cards for sale; deterministic daily/weekly
rotation; market sells tokens + star-equipment with rarity-tiered prices.

---

## E. Equipment depth (P10-E) — Black Deck set system

- **E1. Equipment has STARS** — stars show rarity; more stars = rarer and stronger.
- **E2. Equipment has ABILITIES.**
- **E3. Set bonus:** equipping X copies of the SAME equipment (2, 3, 4, …) on
  cards grants that stacking power-up — more pieces = stronger bonus.
- **E4. Source:** MARKET (by rarity) + shop offers.

Acceptance: stars + ability shown in UI; set counter visible; set bonus applied in
battle math with tests.

---

## F. Sparring Pit (P10-F) — circle in the main menu

- **F1. 6 slots: 1 unlocked, 5 LOCKED** (must be unlocked to use).
- **F2. Place a card → it trains for a duration; the RARER the card, the LONGER.**
- **F3. NO auto-upgrade:** when the time is done the user must press **LEVEL UP**;
  after claiming it continues training toward the next level automatically —
  unless the user removes the card from the pit.
- **F4. Removing a card stops its training.**

Acceptance: lock/unlock flow; per-rarity timers; manual claim required; levels
apply to the card and show in deck/battle; reduced motion unaffected (timers real).

---

## G. Town Hall faction levels (P10-G)

- **G1. Cards belong to FACTIONS; Town Hall upgrades a FACTION LEVEL** — every
  card of that faction receives the SAME upgrade.
- **G2. Upgrade = strength % which is the same as HP %** (HP-only model: one
  number, both scale together).

Acceptance: faction upgrade visibly raises all member cards' HP/strength by the
documented %; persists in save.

---

## H. Card skills (P10-H)

- **H1. "The card come with skills — check Black Deck RE for that."** Study the
  reference ability list (including innate SHIELD abilities: "no shield needed
  unless for cards that have shield") and implement original equivalents.
- **H2. Element rules follow B3/B4/B5** (fire/ice/poison/lightning behaviors).

Acceptance: ability catalogue documented in GAME_RULES; battle applies each.

---

## I. Tech, libraries, assets (P10-I)

- **I1. More C/C++ — "they are better":** new native cores for this pass
  (pity/offer RNG, beam motion timing, sparring/offer clocks as fits) plus
  **vendored libraries/binaries that enhance effectiveness** (Black Deck-style).
  Preference: header-only vendored libs so NOTHING needs installing; if a binary
  lib is genuinely better, document exact install steps for the user's PC.
- **I2. Generate assets with the best free AI tools + committed generators:**
  token icons (green/blue/purple/rainbow), 4 summon banner arts, shop/market art,
  sparring pit art, FOUR element attack effects, improved battle backdrop,
  equipment icons (by star rarity), offer art. Probe every alpha; manifest rows.
- **I3. "Give it life":** follow the oil-ui motion study (§39 rules): one ambient
  per screen, press feedback, reduced = instant.

Acceptance: extension builds (both .so), suites green, every asset has a
provenance row in `assets/production/ASSET_MANIFEST.md`.

---

## J. Verification & delivery

- J1. 12+ suites green; update coords for every changed screen; new probes
  (pity math, beams, battle reserve flow).
- J2. Docs: GAME_RULES §40+ (battle rebirth / summons & economy / progression —
  split or combined decided at writing time), ROADMAP pass section, ASSET_MANIFEST
  rows, README paragraph.
- J3. Screenshot review of every reworked screen; PR merged to main.

---

## Reference study checklist (game-ref @ 16d344f, read-only)

- [ ] Battle window layout, reserve display, attack presentation
- [ ] Summon banners: the 4 types, token names/colors, pity counter UI
- [ ] Equipment: stars/rarity, abilities, set-bonus thresholds (2/3/4)
- [ ] Sparring/training pit: slots, unlock costs, timers, claim flow
- [ ] Town hall: faction upgrade structure
- [ ] Ability catalogue incl. shield cards
- [ ] Findings → `reference-research/PASS10_REFERENCE_STUDY.md`
