extends "res://scripts/hub.gd"
## Landscape interface. Combat and persistence are shared with the hub models.
## All coordinates use the 1920 x 1080 design canvas.

const CARD_FRAMES = {
	"hero-common": preload("res://assets/cards/frames/hero-common.png"),
	"hero-uncommon": preload("res://assets/cards/frames/hero-uncommon.png"),
	"hero-rare": preload("res://assets/cards/frames/hero-rare.png"),
	"hero-epic": preload("res://assets/cards/frames/hero-epic.png"),
	"hero-legendary": preload("res://assets/cards/frames/hero-legendary.png"),
	"unit-common": preload("res://assets/cards/frames/unit-common.png"),
	"unit-uncommon": preload("res://assets/cards/frames/unit-uncommon.png"),
	"unit-rare": preload("res://assets/cards/frames/unit-rare.png"),
	"unit-epic": preload("res://assets/cards/frames/unit-epic.png"),
	"unit-legendary": preload("res://assets/cards/frames/unit-legendary.png"),
}
const UI_DESIGN_SYSTEM = preload("res://scripts/ui_design_system.gd")
const BATTLE_BACKDROP_PATH := "res://assets/production/battle/battle-backdrop-source.png"
const RALLY_ICON = preload("res://assets/production/battle/icon-rally.png")
const FX_SLASH = preload("res://assets/production/battle/fx-slash.png")
const STAR_ICON = preload("res://assets/ui/icons/rank-star.png")
const FX_SHOCKWAVE = preload("res://assets/production/fx/fx-shockwave.png")
const FX_RUNE_MOTE = preload("res://assets/production/fx/fx-rune-mote.png")
const FX_BEAM = preload("res://assets/production/fx/fx-beam.png")
const FX_FLARE := {
	"uncommon": preload("res://assets/production/fx/fx-flare-uncommon.png"),
	"rare": preload("res://assets/production/fx/fx-flare-rare.png"),
	"epic": preload("res://assets/production/fx/fx-flare-epic.png"),
	"legendary": preload("res://assets/production/fx/fx-flare-legendary.png"),
}
const CARD_BACK = preload("res://assets/production/fx/fx-card-back.png")
# The approved world plates already contain their own monumental gateways.
# Keep each aperture's mask and floor-reflection anchors in source-image space;
# a small 2D shader viewport animates only the opening, never a second gate.
const SUMMON_WORLD_SOURCE_SIZE := Vector2(1376.0, 768.0)
const SUMMON_WORLD_PROFILES_BY_RARITY := {
	"uncommon": {
		"path": "res://assets/production/summon/backgrounds/verdant-uncommon.png",
		"aperture_center": Vector2(689.0, 410.0), "aperture_size": Vector2(180.0, 312.0),
		"aperture_shape": 0.0, "reflection_center": Vector2(689.0, 613.0),
		"reflection_size": Vector2(390.0, 82.0),
	},
	"rare": {
		"path": "res://assets/production/summon/backgrounds/azure-rare.png",
		"aperture_center": Vector2(688.0, 372.0), "aperture_size": Vector2(236.0, 266.0),
		"aperture_shape": 0.0, "reflection_center": Vector2(688.0, 562.0),
		"reflection_size": Vector2(430.0, 92.0),
	},
	"epic": {
		"path": "res://assets/production/summon/backgrounds/violet-epic.png",
		"aperture_center": Vector2(688.0, 354.0), "aperture_size": Vector2(238.0, 252.0),
		"aperture_shape": 0.76, "reflection_center": Vector2(688.0, 548.0),
		"reflection_size": Vector2(410.0, 86.0),
	},
	"legendary": {
		"path": "res://assets/production/summon/backgrounds/prismatic-legendary.png",
		"aperture_center": Vector2(690.0, 369.0), "aperture_size": Vector2(138.0, 142.0),
		"aperture_shape": 1.0, "reflection_center": Vector2(690.0, 494.0),
		"reflection_size": Vector2(370.0, 76.0),
	},
}
const SUMMON_APERTURE_SHADER = preload("res://shaders/summon_aperture.gdshader")
const SUMMON_PORTAL_TIER_BY_RARITY := {
	"uncommon": 0,
	"rare": 1,
	"epic": 2,
	"legendary": 3,
}
const DOOM_CHEST = preload("res://assets/production/models/doom-chest.glb")
const BUTTON_PRIMARY_PRESSED = preload("res://assets/ui/buttons/primary-pressed.png")
const BUTTON_SECONDARY_PRESSED = preload("res://assets/ui/buttons/secondary-pressed.png")
const BUTTON_PRIMARY_ORNATE = preload("res://assets/ui/buttons/primary-ornate.png")
const BUTTON_SECONDARY_ORNATE = preload("res://assets/ui/buttons/secondary-ornate.png")
const WORLD_NAV_FRAME = preload("res://assets/production/navigation/button-idle.png")
const CHEST_CLOSED = preload("res://assets/production/fx/chest-closed.png")
const CHEST_OPEN = preload("res://assets/production/fx/chest-open.png")
const MEDALS = {
	"bronze": preload("res://assets/ui/medals/medal-bronze.png"),
	"silver": preload("res://assets/ui/medals/medal-silver.png"),
	"gold": preload("res://assets/ui/medals/medal-gold.png"),
}
# Page-only illustration paths stay out of the boot preload graph; drawing requests each texture asynchronously with a shared fallback.
const TOWN_HALL_PATH := "res://assets/production/town/town-hall-source.png"
const VAULT_BG_PATH := "res://assets/production/vault/vault-backdrop-source.png"
const ARTIFACT_ARCHIVE_BG_PATH := "res://assets/production/vault/artifact-archive-backdrop.png"
const CAMPAIGN_WORLDMAP_PATH := "res://assets/production/campaign/ashen-road-worldmap.png"
const CAMPAIGN_ROUTE_BACKDROP_PATHS := {
	"CITY": "res://assets/production/campaign/routes/city-route-backdrop.png",
	"WASTELAND": "res://assets/production/campaign/routes/wasteland-route-backdrop.png",
	"FOREST": "res://assets/production/campaign/routes/forest-route-backdrop.png",
	"DESERT": "res://assets/production/campaign/routes/desert-route-backdrop.png",
	"MOUNTAIN": "res://assets/production/campaign/routes/mountain-route-backdrop.png",
	"SWAMP": "res://assets/production/campaign/routes/swamp-route-backdrop.png",
	"TEMPLE": "res://assets/production/campaign/routes/temple-route-backdrop.png",
	"CRYPT": "res://assets/production/campaign/routes/crypt-route-backdrop.png",
	"ISLAND": "res://assets/production/campaign/routes/island-route-backdrop.png",
	"ABYSS": "res://assets/production/campaign/routes/abyss-route-backdrop.png",
}
# Presentation-only campaign preview art. Combat roster identity/stats stay in
# game_state/battle; existing biome-themed portraits replace the repeated
# generic silhouette only in the route-detail preview.
const CAMPAIGN_ENEMY_PREVIEW_PROFILES := {
	"CITY": {
		"melee": ["guard", "veteran", "gargoyle", "clockwork_sentry", "iron_scarecrow"],
		"ranged": ["crossbow_captain", "archer", "storm_archer"],
	},
	"WASTELAND": {
		"melee": ["dune_bandit", "ash_hyena", "cactus_brute", "dune_wight", "sulfur_fiend"],
		"ranged": ["cinder_slinger", "sand_vulture", "night_arrow"],
	},
	"FOREST": {
		"melee": ["thorn_beast", "mossback", "antler_wraith", "iron_pangolin", "bunyip"],
		"ranged": ["venom_archer", "bowyer", "glimmerfae"],
	},
	"DESERT": {
		"melee": ["dune_bandit", "mirage_blade", "sandwyrm", "lamassu", "cactus_brute"],
		"ranged": ["sand_vulture", "night_arrow", "slinger"],
	},
	"MOUNTAIN": {
		"melee": ["peak_raider", "glacier_rhino", "frost_mammoth", "storm_lancer", "griffin"],
		"ranged": ["storm_archer", "frost_archer", "storm_slinger"],
	},
	"SWAMP": {
		"melee": ["fen_knight", "mire_hog", "mire_toad", "kelpie", "bog_body"],
		"ranged": ["spore_hag", "jorogumo", "leech_mother"],
	},
	"TEMPLE": {
		"melee": ["noh_mask", "veiled_fist", "taotie", "anubis", "veiled_lance"],
		"ranged": ["sightless_sage", "celestial_loong", "sunwing_gryphon"],
	},
	"CRYPT": {
		"melee": ["grave_duelist", "grave_lancer", "crypt_djinn", "grave_jackal", "fossil_knight"],
		"ranged": ["yurei", "shade_stalker", "howl_spectre"],
	},
	"ISLAND": {
		"melee": ["dock_brawler", "coral_revenant", "salt_reaver", "trench_stalker", "drowned_colossus"],
		"ranged": ["hadal_eel", "tide_wraith", "moray_titan"],
	},
	"ABYSS": {
		"melee": ["leviathan", "scylla", "umbral_devourer", "dagon", "hull_horror"],
		"ranged": ["abyss_phantom", "abzu", "pazuzu"],
	},
}
const FX_STAR_RAYS = preload("res://assets/production/fx/fx-star-rays.png")
const RECORDS_MEDALLION = preload("res://assets/production/models/records-medallion.glb")
const ARENA_BG_PATH := "res://assets/production/arena/arena-source.png"
const ARENA_TOTEM = preload("res://assets/production/models/arena-totem.glb")
const MARKET_HALL_BG_PATH := "res://assets/production/shop/market-hall-backdrop.png"
const SPARRING_YARD_PATH := "res://assets/production/sparring/sparring-yard-backdrop.png"
const SPARRING_TRAINING_STAND = preload("res://assets/production/sparring/training-stand.png")
const STORE_FRONT_PATH := "res://assets/production/store/store-front-source.png"
const FX_COINS = preload("res://assets/production/fx/fx-coins.png")
const PEDESTAL = preload("res://assets/production/models/octagonal-pedestal-blockout.glb")
const RARITY_COLORS = {
	"common": Color("a9b9c5"),
	"uncommon": Color("78ce9b"),
	"rare": Color("66c9e8"),
	"epic": Color("c28fea"),
	"legendary": Color("f2c775"),
}
# Attack-effect palette: the element colour thrown by a strike's C++
# ImpactBurst shower ("" = neutral/physical steel).
const ATTACK_TINT = {
	"": Color("dfe7ee"),
	"fire": Color("ff9a4d"),
	"frost": Color("87dce5"),
	"poison": Color("8fd376"),
	"lightning": Color("ffe08a"),
}
const NAV_ICONS = {
	"town": preload("res://assets/production/navigation/ready/icon-world.png"),
	"deck": preload("res://assets/production/navigation/ready/icon-deck.png"),
	"summon": preload("res://assets/ui/icons/summon.png"),
	"sparring": preload("res://assets/ui/icons/forge.png"),
	"shop": preload("res://assets/ui/icons/shop.png"),
	"inventory": preload("res://assets/production/navigation/ready/icon-inventory.png"),
}
const DECK_ARCHIVE_BACKDROP_PATH := "res://assets/production/deck/collection-hall-backdrop.png"
const SUMMON_WORLD_BACKDROP_BASE := Rect2(50.0, -16.0, 2000.0, 1112.0)
# Tier-authored 2D palette and ambience. C++ computes bounded particle/ring
# timing; this table remains presentation-only and has no game-state inputs.
const SUMMON_PORTAL_PROFILES := {
	"verdant": {"motif": "leaf", "accent": "a4d98a", "secondary": "68b98a", "warm": "d2c995", "inner": "7ec69d",
		"orbit_speed": 0.32, "ambient_count": 14, "mote_speed": 0.46, "surface_speed": 0.78},
	"azure": {"motif": "crystal", "accent": "8bd5ef", "secondary": "5ca8df", "warm": "a9d9ff", "inner": "6ec8e8",
		"orbit_speed": 0.44, "ambient_count": 18, "mote_speed": 0.34, "surface_speed": 0.96},
	"violet": {"motif": "sigil", "accent": "c19add", "secondary": "9d69c4", "warm": "d5acd2", "inner": "a576d0",
		"orbit_speed": 0.56, "ambient_count": 12, "mote_speed": 0.58, "surface_speed": 1.12},
	"rainbow": {"motif": "prism", "accent": "e6c781", "secondary": "92d7db", "warm": "f1dfb1", "inner": "b3a7d7",
		"orbit_speed": 0.68, "ambient_count": 20, "mote_speed": 0.68, "surface_speed": 1.30},
}
const SUMMON_PORTAL_GLOWS := {
	"verdant": preload("res://assets/production/fx/fx-glow-green.png"),
	"azure": preload("res://assets/production/fx/fx-glow-blue.png"),
	"violet": preload("res://assets/production/fx/fx-glow-violet.png"),
	"rainbow": preload("res://assets/production/fx/fx-glow-gold.png"),
}
const SUMMON_POOL_WINDOW := Rect2(195, 484, 1790, 350)
const SUMMON_POOL_ODDS_HEADER_RECT := Rect2(262, 568, 760, 22)
const SUMMON_POOL_HINT_HEADER_RECT := Rect2(1138, 568, 820, 22)
const SUMMON_POOL_CHANCE_FONT_SIZE := 14
const SUMMON_POOL_COUNT_FONT_SIZE := 12
const SUMMON_POOL_HINT_FONT_SIZE := 12
const SUMMON_POOL_SUMMARY_FONT_SIZE := 12
const SUMMON_IDLE_KEYBOARD_HINT_FONT_SIZE := 12
const SUMMON_IDLE_KEYBOARD_HINT_RECT := Rect2(610, 930, 1000, 18)
# The Summon concept is authored at 1600 x 900. Map that reference space back
# into this page's 1920 x 1080 design coordinates after PAGE_CENTER_OFFSET.
const SUMMON_REFERENCE_SCALE := 1.2
const SUMMON_REFERENCE_OFFSET := Vector2(130.0, 0.0)
const SUMMON_PULL_ONE_REFERENCE_RECT := Rect2(576.0, 690.0, 188.0, 48.0)
const SUMMON_PULL_TEN_REFERENCE_RECT := Rect2(790.0, 690.0, 198.0, 48.0)
const SUMMON_POOL_OPEN_RECT := Rect2(290, 832, 300, 52)
const SUMMON_POOL_CLOSE_RECT := Rect2(1941, 494, 42, 40)
const SUMMON_POOL_KEYBOARD_HINT_RECT := Rect2(235, 810, 1710, 16)
const SUMMON_REVEAL_SKIP_RECT := Rect2(1440, 866, 190, 50)
const SUMMON_REVEAL_CLOSE_RECT := Rect2(940, 866, 300, 56)
const SUMMON_REVEAL_STATUS_RECT := Rect2(590, 224, 1000, 20)
const SUMMON_RESULTS_KEYBOARD_HINT_RECT := Rect2(660, 930, 800, 16)
const SUMMON_PORTAL_VIEWPORT_SIZE := Vector2i(520, 520)
const SUMMON_PORTAL_VIEW_CENTER := Vector2(260.0, 260.0)
const PREVIEW_SHADOW_BIAS := 0.04
const PREVIEW_SHADOW_NORMAL_BIAS := 0.20
const PREVIEW_SHADOW_OPACITY := 0.52
const PREVIEW_SHADOW_BLUR := 0.70
const PREVIEW_DIRECTIONAL_SHADOW_MAX_DISTANCE := 12.0
const SUMMON_SIGILS := {
	"verdant": preload("res://assets/ui/kit/sigil-verdant.svg"),
	"azure": preload("res://assets/ui/kit/sigil-azure.svg"),
	"violet": preload("res://assets/ui/kit/sigil-violet.svg"),
	"rainbow": preload("res://assets/ui/kit/sigil-rainbow.svg"),
}
const FX_RING = preload("res://assets/production/fx/fx-ring.png")
const FX_SPARK = preload("res://assets/production/fx/fx-spark.png")
const LIGHT_SHAFT = preload("res://assets/production/fx/light-shaft.png")
const LOCK_ICON = preload("res://assets/ui/icons/locked.png")
const BUTTON_PRIMARY = preload("res://assets/ui/buttons/primary.png")
const BUTTON_PRIMARY_HOVER = preload("res://assets/ui/buttons/primary-hover.png")
const BUTTON_SECONDARY = preload("res://assets/ui/buttons/secondary.png")
const BUTTON_SECONDARY_HOVER = preload("res://assets/ui/buttons/secondary-hover.png")
const TEX_RESOURCE_CHIP = preload("res://assets/ui/kit/resource-chip.svg")
const TEX_ORNATE_PANEL = preload("res://assets/ui/kit/ornate-panel-9.png")
const RELIC_ICON_DIR := "res://assets/production/equipment/"
const WORLD_WILDS = preload("res://assets/production/world/wilds-panel.png")
const WORLD_SETTLEMENT = preload("res://assets/production/world/settlement-leading-fade.png")
const WORLD_ATLAS_STAGE = preload("res://scripts/world_atlas_stage.gd")
const OPENING_SETTLEMENT = preload("res://assets/production/world/settlement-panel.png")
const OPENING_WIND = preload("res://assets/production/intro/ash-wind.png")
const OPENING_SIGIL = preload("res://assets/production/intro/road-sigil.png")
# WORLD_CLOUDS, WORLD_RAYS, WORLD_LIGHT and native_atmosphere are inherited from hub.gd.
const WORLD_OVERLAP := 120.0
# Image coordinates selected from existing illuminated window clusters.
const WORLD_LANTERNS = [
	{"page": 0, "point": Vector2(1036, 538), "radius": 42.0},
	{"page": 1, "point": Vector2(689, 442), "radius": 46.0},
	{"page": 1, "point": Vector2(829, 461), "radius": 40.0},
	{"page": 1, "point": Vector2(971, 469), "radius": 42.0},
	{"page": 1, "point": Vector2(1084, 485), "radius": 48.0},
	{"page": 1, "point": Vector2(982, 338), "radius": 38.0},
	{"page": 1, "point": Vector2(1226, 341), "radius": 38.0},
	{"page": 1, "point": Vector2(1256, 407), "radius": 42.0},
	{"page": 1, "point": Vector2(1129, 209), "radius": 32.0},
]
# Image-space anchors follow visible water; visual alignment needs renderer review.
const WATER_GLINTS = [
	[Vector2(963, 465), Vector2(894, 517), Vector2(853, 531), Vector2(885, 557), Vector2(949, 570), Vector2(960, 597), Vector2(922, 627), Vector2(826, 649), Vector2(688, 684), Vector2(523, 709)],
	[Vector2(305, 464), Vector2(275, 482), Vector2(326, 501), Vector2(371, 523), Vector2(282, 544), Vector2(234, 570), Vector2(260, 596), Vector2(333, 619), Vector2(447, 644), Vector2(564, 660)],
]
const MORE_MENU_BUTTON := Rect2(1600, 985, 130, 64)
const MORE_MENU_PANEL := Rect2(1335, 544, 535, 398)
const MORE_MENU_CLOSE_RECT := Rect2(1810, 552, 42, 40)
const AUDIO_SETTINGS_BUTTON = Rect2(1738, 985, 132, 64)
const SHELL_FOCUS_MORE := 5
const SHELL_FOCUS_AUDIO := 6
const SHELL_FOCUS_WORLD := 7
const SHELL_FOCUS_COUNT := 7
const SHELL_KEYBOARD_HINT_RECT := Rect2(1265, 1058, 330, 16)
const OPENING_SKIP_RECT := Rect2(1722, 72, 158, 48)
const OPENING_BEGIN_RECT := Rect2(770, 790, 380, 66)
const OPENING_TITLE_START := 3.7
const OPENING_BEGIN_START := 4.85
const OPENING_TOTAL_TIME := 6.3
const OPENING_EXIT_TIME := 0.42
const CODEX_KIND_BUTTONS := ["ALL", "HEROES", "UNITS"]
const CODEX_STATUS_BUTTONS := ["ALL RECORDS", "DISCOVERED", "UNDISCOVERED"]
const CODEX_KIND_RECTS := [Rect2(320, 274, 120, 40), Rect2(448, 274, 120, 40), Rect2(576, 274, 120, 40)]
const CODEX_STATUS_RECTS := [Rect2(945, 274, 170, 40), Rect2(1123, 274, 170, 40), Rect2(1301, 274, 170, 40)]
const CODEX_SIDEBAR := Rect2(305, 333, 250, 530)
const CODEX_CATEGORY_ALL_RECT := Rect2(315, 370, 230, 34)
const CODEX_GRID_ORIGIN := Vector2(575, 344)
const CODEX_CARD_SIZE := Vector2(286, 252)
const CODEX_CARD_GAP := Vector2(12, 14)
const CODEX_DETAIL_PANEL := Rect2(1495, 344, 375, 520)
const CODEX_PAGE_BACK := Rect2(1170, 883, 54, 42)
const CODEX_PAGE_NEXT := Rect2(1372, 883, 54, 42)
const CODEX_SUMMON_BUTTON := Rect2(1530, 799, 305, 44)
const MARKET_PAGE_SIZE := 3
const MARKET_PAGE_BACK_RECT := Rect2(666, 844, 48, 36)
const MARKET_PAGE_NEXT_RECT := Rect2(1008, 844, 48, 36)
const MARKET_PAGE_LABEL_RECT := Rect2(728, 844, 260, 36)
const MARKET_RELIC_NOTICE_RECT := Rect2(305, 934, 1565, 20)
const MARKET_TOKEN_NOTICE_RECT := Rect2(305, 700, 1565, 24)
const MARKET_BALANCE_RECT := Rect2(1390, 268, 480, 40)
const MARKET_CONTENT_PANEL := Rect2(305, 302, 1565, 608)
const MARKET_CATEGORY_PANEL := Rect2(320, 322, 190, 568)
const MARKET_CATALOG_PANEL := Rect2(522, 322, 596, 568)
const MARKET_DETAIL_PANEL := Rect2(1130, 322, 740, 568)
const MARKET_CATALOG_TITLE := "RELICS FOR SALE"
const MARKET_STOCK_TITLE := "MARKET STOCK"
const STORE_DAILY_RECT := Rect2(305, 330, 520, 300)
const STORE_DAILY_CLAIM_RECT := Rect2(329, 530, 472, 56)
const STORE_WEEKLY_RECT := Rect2(860, 330, 520, 300)
const STORE_WEEKLY_CLAIM_RECT := Rect2(884, 530, 472, 56)
const STORE_SUPPLIES_RECT := Rect2(1415, 330, 475, 300)
const STORE_BACK_RECT := Rect2(860, 700, 400, 56)
const STORE_NOTICE_RECT := Rect2(500, 790, 1100, 24)
const TOWN_NOTICE_RECT := Rect2(305, 926, 1545, 20)
const INVENTORY_PAGE_SIZE := 12
const INVENTORY_GRID_COLUMNS := 3
const INVENTORY_CARD_ORIGIN := Vector2(210, 372)
const INVENTORY_CARD_SIZE := Vector2(316, 112)
const INVENTORY_CARD_STEP := 344.0
const INVENTORY_CARD_ROW_STEP := 121.0
const INVENTORY_CARD_TITLE_OFFSET := Vector2(62, 4)
const INVENTORY_CARD_TITLE_SIZE := Vector2(246, 24)
const INVENTORY_CARD_STAR_CENTER_OFFSET := Vector2(31, 15)
const INVENTORY_CARD_STAR_SIZE := 10.0
const INVENTORY_CARD_STAR_GAP := 2.0
const INVENTORY_CARD_ICON_OFFSET := Vector2(9, 30)
const INVENTORY_CARD_ICON_SIZE := Vector2(48, 48)
const INVENTORY_CARD_ABILITY_OFFSET := Vector2(64, 29)
const INVENTORY_CARD_BONUS_OFFSET := Vector2(64, 44)
const INVENTORY_CARD_INFO_SIZE := Vector2(244, 14)
const INVENTORY_CARD_OWNER_OFFSET := Vector2(62, 59)
const INVENTORY_CARD_OWNER_SIZE := Vector2(246, 14)
const INVENTORY_CARD_OWNER_TEXT_OFFSET := Vector2(66, 60)
const INVENTORY_CARD_OWNER_TEXT_SIZE := Vector2(238, 12)
const INVENTORY_CARD_SET_OFFSET := Vector2(62, 74)
const INVENTORY_CARD_SET_SIZE := Vector2(246, 12)
const INVENTORY_CARD_SET_FONT_SIZE := 10
const INVENTORY_CARD_SET_MIN_FONT_SIZE := 9
const INVENTORY_CARD_EQUIP_OFFSET := Vector2(8, 86)
const INVENTORY_CARD_UPGRADE_OFFSET := Vector2(162, 86)
const INVENTORY_CARD_ACTION_SIZE := Vector2(146, 22)
const INVENTORY_LEDGER_RECT := Rect2(1245, 372, 735, 488)
const INVENTORY_LEDGER_ICONS := ["inventory", "forge", "upgrade", "gold"]
const INVENTORY_HEADER_LEFT := 210.0
const INVENTORY_SELECTED_PORTRAIT_RECT := Rect2(338, 254, 70, 82)
const INVENTORY_CARD_SELECT_PREVIOUS := Rect2(210, 252, 112, 84)
const INVENTORY_CARD_SELECT_NEXT := Rect2(1872, 252, 108, 84)
const INVENTORY_FOOTER := Rect2(210, 894, 1770, 54)
const INVENTORY_KEYBOARD_HINT_RECT := Rect2(575, 906, 600, 22)
const INVENTORY_KEYBOARD_HINT_FONT_SIZE := 12
const INVENTORY_PAGE_BACK := Rect2(1718, 898, 50, 44)
const INVENTORY_PAGE_NEXT := Rect2(1920, 898, 50, 44)
const SPARRING_PICKER_RECT := Rect2(620, 300, 880, 560)
const SPARRING_PICKER_PAGE_SIZE := 10
const SPARRING_PICKER_PAGE_BACK := Rect2(780, 754, 54, 36)
const SPARRING_PICKER_PAGE_NEXT := Rect2(1086, 754, 54, 36)
const SPARRING_PICKER_KEYBOARD_HINT_RECT := Rect2(660, 370, 800, 14)
const SPARRING_PICKER_CLOSE := Rect2(860, 806, 400, 44)
const AUDIO_SETTINGS_PANEL = Rect2(1300, 500, 570, 430)
const AUDIO_CLOSE_BUTTON = Rect2(1818, 516, 34, 34)
const AUDIO_MUTE_BUTTON = Rect2(1340, 585, 490, 52)
const AUDIO_MUSIC_TRACK = Rect2(1455, 698, 330, 8)
const AUDIO_MUSIC_HIT = Rect2(1440, 680, 360, 44)
const AUDIO_SFX_TRACK = Rect2(1455, 788, 330, 8)
const AUDIO_SFX_HIT = Rect2(1440, 770, 360, 44)
const AUDIO_MUSIC_FOCUS_RECT := Rect2(1334, 675, 518, 54)
const AUDIO_SFX_FOCUS_RECT := Rect2(1334, 765, 518, 54)
const AUDIO_TEST_BUTTON = Rect2(1340, 850, 220, 48)
const AUDIO_DONE_BUTTON = Rect2(1600, 850, 230, 48)
const AUDIO_FOCUS_MUTE := 0
const AUDIO_FOCUS_MUSIC := 1
const AUDIO_FOCUS_SFX := 2
const AUDIO_FOCUS_PREVIEW := 3
const AUDIO_FOCUS_DONE := 4
const AUDIO_FOCUS_CLOSE := 5
const AUDIO_FOCUS_COUNT := 6
const AUDIO_VOLUME_STEP := 0.05
const RETREAT_STAY_BUTTON := Rect2(655, 553, 285, 68)
const RETREAT_LEAVE_BUTTON := Rect2(980, 553, 285, 68)
const RETREAT_FOCUS_STAY := 0
const RETREAT_FOCUS_LEAVE := 1
const RETREAT_FOCUS_COUNT := 2
const SPARRING_INFO_FOCUS_ACTION := 0
const SPARRING_INFO_FOCUS_CLOSE := 1
const SPARRING_INFO_FOCUS_COUNT := 2
const RESULTS_CONTINUE_RECT := Rect2(940, 800, 300, 56)
const RESULTS_KEYBOARD_HINT_RECT := Rect2(880, 864, 420, 18)
const BATTLE_KEYBOARD_HINT_RECT := Rect2(950, 474, 280, 30)
const BATTLE_GUIDE_BODY_RECT := Rect2(650, 373, 620, 28)
const BATTLE_GUIDE_BODY_LINE_STEP := 36.0
const BATTLE_GUIDE_FIRST_HINT_RECT := Rect2(650, 754, 620, 18)
const BATTLE_GUIDE_SECOND_HINT_RECT := Rect2(650, 776, 620, 18)
const BATTLE_GUIDE_RULES := [
	"HP is the only stat: it is both damage and health.",
	"Press one of your cards, then press an enemy card to strike.",
	"MELEE: contact — each side loses the opponent's pre-hit HP.",
	"RANGED: free shot, the attacker takes nothing back.",
	"FROZEN cards cannot act and cannot counter a melee hit.",
	"Six cards fight per side; three reserves wait behind them.",
	"When a card falls, a RANDOM reserve card fills its place.",
	"Fire and poison: 2 damage at turn start for 2 turns each.",
	"Lightning suppresses passives for 2 turns; matching elements are immune.",
	"Wipe the enemy side to win. Lose every card and it is defeat."
]

# The procedural World atlas fills the map field between the World-only shell
# rails; desktop input pans continuously across its two destination regions.
const WORLD_VIEW := Rect2(0, 126, 1920, 832)
const WORLD_PAGE_BACK := Rect2(1505, 510, 160, 60)
const WORLD_PAGE_NEXT := Rect2(1680, 510, 172, 60)
const WORLD_EXPEDITION_PANEL := Rect2(30, 414, 390, 378)
const WORLD_EXPEDITION_BUTTON := Rect2(54, 718, 342, 52)
const WORLD_UNAVAILABLE_DESTINATIONS := {
	"treasure": true, "quests": true, "guild": true, "alchemist": true,
}
# Campaign uses one illustrated world map. PAGE_CENTER_OFFSET shifts this page-
# space viewport onto the visible World field, so its overview hit bounds stop
# above the persistent navigation rail rather than extending beneath it.
const CAMPAIGN_MAP_VIEW := Rect2(130, 126, 1920, 832)
const CAMPAIGN_MAP_SCREEN_RECT := Rect2(188, 126, 1544, 862)
const CAMPAIGN_MAP_SOURCE_SIZE := Vector2(1376, 768)
# Curvature of the world-atlas road between each consecutive biome. These are
# presentation links only; campaign unlocks still come from GAME_STATE.
const CAMPAIGN_WORLD_ROUTE_BENDS := [28.0, -34.0, 24.0, -30.0, 36.0, -26.0, 28.0, -32.0, 24.0]
const CAMPAIGN_OVERVIEW_HUD_RECT := Rect2(170, 146, 490, 146)
const CAMPAIGN_DETAIL_PANEL := Rect2(1534, 150, 436, 786)
const CAMPAIGN_FORMATION_STATUS_RECT := Rect2(1568, 636, 364, 18)
# Keep all nine live enemy identities, strength and attack types visible in
# the narrow route panel; portrait tiles follow the reference's three-column grid.
const CAMPAIGN_ENEMY_PREVIEW_COLUMNS := 3
const CAMPAIGN_ENEMY_PREVIEW_TILE_SIZE := Vector2(116.0, 52.0)
const CAMPAIGN_ENEMY_PREVIEW_COLUMN_GAP := 8.0
const CAMPAIGN_ENEMY_PREVIEW_ROW_GAP := 5.0
const CAMPAIGN_ENEMY_PREVIEW_NAME_FONT_SIZE := 11
const CAMPAIGN_ENEMY_PREVIEW_STAT_FONT_SIZE := 11
const CAMPAIGN_DETAIL_META_FONT_SIZE := 11
const CAMPAIGN_DETAIL_BODY_FONT_SIZE := 12
const CAMPAIGN_DETAIL_SUPPORT_FONT_SIZE := 11
const CAMPAIGN_MAP_META_FONT_SIZE := 11
const CAMPAIGN_MAP_NODE_NAME_FONT_SIZE := 12
const CAMPAIGN_MAP_BIOME_NAME_FONT_SIZE := 13
const CAMPAIGN_BACK_RECT := Rect2(206, 154, 180, 42)
const CAMPAIGN_ENTER_RECT := Rect2(1568, 730, 364, 52)
const CAMPAIGN_EVENT_AID_RECT := Rect2(1568, 730, 177, 52)
const CAMPAIGN_EVENT_TOLL_RECT := Rect2(1755, 730, 177, 52)
const CAMPAIGN_FRONTIER_RECT := Rect2(1568, 798, 364, 44)
const CAMPAIGN_EDIT_DECK_RECT := Rect2(1568, 850, 364, 44)
const CAMPAIGN_NODE_RADIUS := 34.0
const CAMPAIGN_DETAIL_ZOOM := 2.35
const CAMPAIGN_ZOOM_DURATION := 0.62
const CAMPAIGN_KIND_LABELS := {
	"battle": "BATTLE", "elite": "ELITE BATTLE", "event": "TRAVEL EVENT",
	"treasure": "TREASURE CACHE", "rest": "REST STOP", "boss": "BIOME GUARDIAN",
}
# Hand-drawn screen regions follow the distinct terrain in ashen-road-worldmap.
# They are authored in source-image pixels so hit areas and glowing borders move
# together during the biome camera zoom.
var CAMPAIGN_BIOME_POLYGONS: Array[PackedVector2Array] = [
	PackedVector2Array([Vector2(0, 238), Vector2(148, 185), Vector2(282, 197), Vector2(365, 245), Vector2(414, 327), Vector2(379, 430), Vector2(300, 500), Vector2(151, 503), Vector2(0, 473)]),
	PackedVector2Array([Vector2(0, 0), Vector2(410, 0), Vector2(420, 93), Vector2(378, 150), Vector2(365, 245), Vector2(282, 197), Vector2(148, 185), Vector2(0, 238)]),
	PackedVector2Array([Vector2(410, 0), Vector2(685, 0), Vector2(760, 78), Vector2(800, 210), Vector2(748, 324), Vector2(684, 371), Vector2(548, 370), Vector2(457, 326), Vector2(414, 327), Vector2(414, 245), Vector2(378, 150), Vector2(420, 93)]),
	PackedVector2Array([Vector2(685, 0), Vector2(1000, 0), Vector2(1028, 80), Vector2(1002, 127), Vector2(934, 168), Vector2(869, 222), Vector2(800, 210), Vector2(760, 78)]),
	PackedVector2Array([Vector2(1000, 0), Vector2(1376, 0), Vector2(1376, 372), Vector2(1240, 424), Vector2(1118, 394), Vector2(1043, 307), Vector2(1002, 127), Vector2(1028, 80)]),
	PackedVector2Array([Vector2(0, 473), Vector2(151, 503), Vector2(300, 500), Vector2(379, 430), Vector2(450, 456), Vector2(492, 531), Vector2(522, 635), Vector2(480, 768), Vector2(0, 768)]),
	PackedVector2Array([Vector2(379, 430), Vector2(450, 456), Vector2(492, 531), Vector2(522, 635), Vector2(480, 768), Vector2(655, 768), Vector2(730, 728), Vector2(785, 659), Vector2(852, 573), Vector2(852, 488), Vector2(800, 421), Vector2(748, 371), Vector2(684, 371), Vector2(548, 370), Vector2(457, 326), Vector2(414, 327)]),
	PackedVector2Array([Vector2(852, 488), Vector2(952, 425), Vector2(1060, 456), Vector2(1128, 518), Vector2(1120, 628), Vector2(1060, 768), Vector2(655, 768), Vector2(730, 728), Vector2(785, 659), Vector2(852, 573)]),
	PackedVector2Array([Vector2(1128, 518), Vector2(1060, 456), Vector2(1118, 394), Vector2(1240, 424), Vector2(1376, 372), Vector2(1376, 610), Vector2(1245, 634), Vector2(1120, 628)]),
	PackedVector2Array([Vector2(1120, 628), Vector2(1245, 634), Vector2(1376, 610), Vector2(1376, 768), Vector2(1060, 768)]),
]
const CAMPAIGN_BIOME_MAP_CENTERS := [
	Vector2(180, 360), Vector2(105, 185), Vector2(570, 175), Vector2(860, 105), Vector2(1190, 170),
	Vector2(210, 610), Vector2(635, 555), Vector2(930, 595), Vector2(1215, 495), Vector2(1200, 640),
]
# Ten level markers reuse one compact, winding route for each zoomed biome view.
const CAMPAIGN_LEVEL_POSITIONS := [
	Vector2(350, 700), Vector2(485, 555), Vector2(485, 815), Vector2(660, 685), Vector2(780, 625),
	Vector2(890, 575), Vector2(1000, 530), Vector2(1110, 480), Vector2(1215, 430), Vector2(1320, 345),
]
const NAV_ITEMS = [
	{"id": "", "name": "WORLD", "icon": "town", "key": "1"},
	{"id": "deck", "name": "DECK", "icon": "deck", "key": "2"},
	{"id": "summon", "name": "SUMMON", "icon": "summon", "key": "3"},
	{"id": "shop", "name": "MARKET", "icon": "shop", "key": "4"},
	{"id": "inventory", "name": "ARTIFACTS", "icon": "inventory", "key": "5"},
]
const WORLD_PLACES = [
	# These first-page anchors follow the supplied full-width World reference:
	# tower and dungeon flank the central Campaign medallion, with Arena/Quests below.
	{"id": "treasure", "label": "TREASURE TOWER", "pos": Vector2(267, 175), "page": 0},
	{"id": "dungeon", "label": "DUNGEONS", "pos": Vector2(850, 175), "page": 0},
	{"id": "campaign", "label": "CAMPAIGN", "pos": Vector2(569, 375), "page": 0},
	{"id": "arena", "label": "ARENA", "pos": Vector2(298, 628), "page": 0},
	{"id": "quests", "label": "QUESTS", "pos": Vector2(850, 628), "page": 0},
	{"id": "town", "label": "TOWN HALL", "pos": Vector2(200, 165), "page": 1},
	{"id": "guild", "label": "GUILD", "pos": Vector2(915, 165), "page": 1},
	{"id": "forge", "label": "FORGE", "pos": Vector2(335, 380), "page": 1},
	{"id": "alchemist", "label": "ALCHEMIST", "pos": Vector2(800, 380), "page": 1},
	{"id": "sparring", "label": "SPARRING PIT", "pos": Vector2(235, 618), "page": 1},
	{"id": "shop", "label": "MARKET", "pos": Vector2(900, 618), "page": 1},
]
const WORLD_ROUTE_LINKS := [
	[
		{"from": "treasure", "to": "dungeon", "bend": 170.0},
		{"from": "treasure", "to": "campaign", "bend": 80.0},
		{"from": "campaign", "to": "dungeon", "bend": -80.0},
		{"from": "campaign", "to": "arena", "bend": 65.0},
		{"from": "campaign", "to": "quests", "bend": -65.0},
	],
	[
		{"from": "town", "to": "guild", "bend": 150.0},
		{"from": "town", "to": "forge", "bend": -38.0},
		{"from": "guild", "to": "alchemist", "bend": 42.0},
		{"from": "forge", "to": "alchemist", "bend": -90.0},
		{"from": "forge", "to": "sparring", "bend": -45.0},
		{"from": "alchemist", "to": "shop", "bend": 45.0},
	],
]
const PAGE_CENTER_OFFSET := Vector2(-130, 0)
const LAZY_TEXTURE_CACHE_LIMIT := 64
const HOLLOW_PORTRAIT := preload("res://assets/cards/portraits/hollow.png")
const UNIT_PORTRAIT_DIR := "res://assets/production/units/"
const BATTLE_FX_ABOVE_GAP := 44.0
const BATTLE_CARD_HEIGHT := 300.0
const BATTLE_SECOND_ROW_Y := 508.0
const BATTLE_RESERVE_COUNT_Y := 816.0
const BATTLE_RESERVE_ICON_Y := 850.0
const BATTLE_RESERVE_ICON_SIZE := Vector2(60.0, 84.0)
const BATTLE_RESERVE_ICON_STEP := 72.0
var ui_design_system = UI_DESIGN_SYSTEM.new()
var page_draw_active := false
var inventory_relic_page := 0            # three large relics per page beside the fixed collection ledger
var sparring_picker_page := 0
var native_impact: Object
var native_summon_portal_effect: Object = null
var native_light_rig: Object = null
var _fallback_shadow_budget := 0
var _fallback_shadow_lights_used := 0
var desktop_message := ""
var confirm_retreat := false
var retreat_keyboard_focus := false
var retreat_focus_index := RETREAT_FOCUS_STAY
var pending_route := ""
var history_open := false
var battle_guide_open := false
var battle_keyboard_focus := false
var battle_keyboard_focus_side := "player"
var battle_keyboard_focus_slot := -1
var battle_keyboard_last_player_slot := -1
# Deck screen state
var deck_filter := "all"
var deck_page := 0
var deck_keyboard_focus := false
var deck_focus_index := 0
var deck_focus_return_valid := false
var deck_focus_return_index := 0
var deck_focus_return_key := ""
var controller_axis_x := 0.0
var controller_axis_y := 0.0
var controller_axis_direction := KEY_NONE
var controller_repeat_direction := KEY_NONE
var controller_repeat_source := ""
var controller_repeat_timer := 0.0
# Card info window (BDe CardInfoPopUp + SkillInfoPopUp + ArtifactInfoPopUp).
var card_info_open := false
var card_info_id := ""
var card_info_skill := false
var card_info_artifact := ""
var card_info_artifact_page := 0
var card_info_keyboard_focus := false
var card_info_focus_index := 0
var card_info_focus_return_valid := false
var card_info_focus_return_index := 0
# Summon presentation state: commits live in game_state; this only plays receipts.
const SUMMON_CHANNEL_TIME := 0.9
const SUMMON_FLASH_TIME := 0.25
const SUMMON_REVEAL_STEP := 0.12
const SUMMON_SHOCK_TIME := 0.55
const SUMMON_FLY_TIME := 0.45
var summon_phase := "idle"
var summon_phase_t := 0.0
var summon_pool_open := false
var summon_pool_keyboard_focus := false
var summon_results_keyboard_focus := false
var summon_idle_keyboard_focus := false
var summon_idle_focus_index := 0
var inventory_keyboard_focus := false
var inventory_focus_index := 0
var summon_banner := "verdant"          # selected sigil banner (pass-10 C)
var sparring_pick := -1                 # slot awaiting a unit choice (-1 = closed)
var sparring_info := -1                  # slot info popup open (BDe UpgradeSlotPopUp)
var sparring_info_keyboard_focus := false
var sparring_info_focus_index := SPARRING_INFO_FOCUS_CLOSE
var sparring_picker_keyboard_focus := false
var sparring_picker_focus_index := 0
var sparring_ready_seen: Dictionary = {} # transition-only ready notices; presentation, not game state
var _async_texture_cache: Dictionary = {}
var _async_texture_pending: Dictionary = {}
var _async_texture_failed: Dictionary = {}
var _async_texture_last_use: Dictionary = {}
var _async_texture_clock := 0
var _async_texture_request_count := 0
var _async_texture_ready_count := 0
var _viewport_sync_key := ""

const ELEMENT_TINTS := {"fire": "f2766b", "frost": "8fc6e8", "lightning": "f2d479", "poison": "9fd18a"}
# Batch-1 starter portraits (ART_DIRECTION.md): BDe-style busts, wired with
# an aspect-cover draw so vertical art never squashes in wide wells.
func _unit_portrait(id: String) -> Texture2D:
	return _lazy_texture(UNIT_PORTRAIT_DIR + id + ".png", TEX_CARD_FACE)


func _relic_icon(id: String, fallback: Texture2D = null) -> Texture2D:
	var default_icon: Texture2D = ICONS["forge"] if fallback == null else fallback
	return _lazy_texture(RELIC_ICON_DIR + id + ".png", default_icon)


func _lazy_texture(path: String, fallback: Texture2D) -> Texture2D:
	if _async_texture_cache.has(path):
		_touch_lazy_texture(path)
		return _async_texture_cache[path] as Texture2D
	if _async_texture_failed.has(path):
		return fallback
	if not _async_texture_pending.has(path):
		if not ResourceLoader.exists(path):
			_async_texture_failed[path] = true
			return fallback
		var request_error := ResourceLoader.load_threaded_request(path, "Texture2D", true)
		if request_error == OK or request_error == ERR_BUSY:
			_async_texture_pending[path] = true
			_async_texture_request_count += 1
		else:
			_async_texture_failed[path] = true
	return fallback


func _touch_lazy_texture(path: String) -> void:
	_async_texture_clock += 1
	_async_texture_last_use[path] = _async_texture_clock


func _trim_lazy_texture_cache() -> void:
	while _async_texture_cache.size() > LAZY_TEXTURE_CACHE_LIMIT:
		var oldest_path := ""
		var oldest_stamp := -1
		for candidate in _async_texture_cache.keys():
			var stamp := int(_async_texture_last_use.get(candidate, 0))
			if oldest_stamp < 0 or stamp < oldest_stamp:
				oldest_stamp = stamp
				oldest_path = str(candidate)
		if oldest_path == "":
			break
		_async_texture_cache.erase(oldest_path)
		_async_texture_last_use.erase(oldest_path)


func _poll_async_textures() -> void:
	var changed := false
	for raw_path in _async_texture_pending.keys():
		var path := str(raw_path)
		var status := ResourceLoader.load_threaded_get_status(path)
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			var loaded := ResourceLoader.load_threaded_get(path) as Texture2D
			if loaded != null:
				_async_texture_cache[path] = loaded
				_touch_lazy_texture(path)
				_trim_lazy_texture_cache()
				_async_texture_ready_count += 1
			else:
				_async_texture_failed[path] = true
			_async_texture_pending.erase(path)
			changed = true
		elif status == ResourceLoader.THREAD_LOAD_FAILED or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			_async_texture_pending.erase(path)
			_async_texture_failed[path] = true
	if changed:
		_refresh_shop_showcase_icons()
		queue_redraw()


func _refresh_shop_showcase_icons() -> void:
	# A lazy request can finish after a Market SubViewport has captured its
	# initial fallback into a StandardMaterial3D. Update those materials too;
	# the 2D offer wells resolve the cache on every draw, but the 3D showcases
	# otherwise keep the placeholder indefinitely.
	for showcase_value in shop_showcases:
		var showcase: Dictionary = showcase_value
		var relic_id := str(showcase.get("icon_id", ""))
		var icon_material := showcase.get("icon_material") as StandardMaterial3D
		if relic_id.is_empty() or icon_material == null:
			continue
		var icon_path := RELIC_ICON_DIR + relic_id + ".png"
		var icon_texture := _async_texture_cache.get(icon_path) as Texture2D
		if icon_texture == null or icon_material.albedo_texture == icon_texture:
			continue
		icon_material.albedo_texture = icon_texture
		var view := showcase.get("view") as SubViewport
		if view != null and modal == "shop" and shop_tab == "relics":
			# Reduced-motion viewports render once when activated. Re-arm that
			# one frame after changing their material so the cached texture is
			# actually reflected in the displayed viewport texture.
			view.render_target_update_mode = (
				SubViewport.UPDATE_ALWAYS if not game.reduced_motion
				else SubViewport.UPDATE_ONCE
			)


func _draw_art_cover(tex: Texture2D, rect: Rect2, modulate: Color = Color.WHITE) -> void:
	# Aspect-fill crop, biased toward the top so heads stay in frame.
	var tw := float(tex.get_width())
	var th := float(tex.get_height())
	if tw <= 0.0 or th <= 0.0 or rect.size.x <= 0.0 or rect.size.y <= 0.0:
		return
	var ra := rect.size.x / rect.size.y
	var sa := tw / th
	var src := Rect2(0, 0, tw, th)
	if sa > ra:
		var w := th * ra
		src = Rect2((tw - w) * 0.5, 0, w, th)
	else:
		var h := tw / ra
		src = Rect2(0, (th - h) * 0.3, tw, h)
	draw_texture_rect_region(tex, rect, src, modulate)


func _draw_texture_contain(tex: Texture2D, rect: Rect2, modulate: Color = Color.WHITE) -> void:
	# Aspect-fit isolated props so narrow training art is not stretched wide.
	var tw := float(tex.get_width())
	var th := float(tex.get_height())
	if tw <= 0.0 or th <= 0.0 or rect.size.x <= 0.0 or rect.size.y <= 0.0:
		return
	var scale_factor := minf(rect.size.x / tw, rect.size.y / th)
	var draw_size := Vector2(tw, th) * scale_factor
	var draw_rect := Rect2(rect.position + (rect.size - draw_size) * 0.5, draw_size)
	draw_texture_rect(tex, draw_rect, false, modulate)


const SKILL_ICON_PATHS := {
	"SCORCH": "res://assets/production/skills/icon-scorch.png",
	"DEEP CHILL": "res://assets/production/skills/icon-deep-chill.png",
	"VENOM": "res://assets/production/skills/icon-venom.png",
	"SURGE": "res://assets/production/skills/icon-surge.png",
	"REGENERATE": "res://assets/production/skills/icon-regenerate.png",
}
# Portal art is 2D Sprite2D content in a lazy SubViewport. C++ owns the
# presentation-only orbit/spark choreography; the saved summon flow is separate.
var summon_shock_t := SUMMON_SHOCK_TIME
var summon_arrivals: Dictionary = {}
var summon_portal_progress := 0.0
var summon_vortex_time := 0.0
var summon_portal_profile_id := ""
var summon_world_backdrop_rect := SUMMON_WORLD_BACKDROP_BASE
var summon_world_background: Texture2D = null
var summon_portal_viewport_root: Node2D = null
var summon_portal_surface: ColorRect = null
var summon_portal_surface_material: ShaderMaterial = null
var summon_portal_glow: Sprite2D = null
var summon_portal_bloom: Sprite2D = null
var summon_portal_rings: Array[Sprite2D] = []
var summon_portal_particles: Array[Sprite2D] = []
# Results procession (battle payoff) and the Town Hall trophy viewport.
var results_open := false
var results_keyboard_focus := false
var results_t := 0.0
var results_victory := true
var results_reduced_settled := false
var results_reward_audio_played := false
var town_viewport: SubViewport = null
var town_medallion_spin: Node3D = null
# Desktop World uses a lazy-rendered procedural 3D atlas below its 2D controls.
var world_atlas_viewport: SubViewport = null
var world_atlas_stage: Node = null
var _world_atlas_last_scroll := -1.0
# Arena screen: circuit totem viewport.
var arena_viewport: SubViewport = null
var arena_totem_spin: Node3D = null
# Market showcase pedestals and the purchase celebration.
var shop_showcases: Array = []
var shop_page := 0
var town_tab := 0                        # TownHallWindow-style tabs: 0 services, 1 records, 2 factions
var town_keyboard_focus := false
var town_focus_index := 0
var shop_tab := "relics"  # Market categories: relics | token packs
var shop_selected_relic_id := ""
var dungeon_selected := 0
var campaign_selected_stage := 0
var campaign_selected_biome := -1
var campaign_hover_biome := -1
var campaign_biome_open := false
var campaign_zoom_active := false
var campaign_zooming_in := false
var campaign_zoom_elapsed := 0.0
# A one-stage cache keeps the static preview roster out of the per-frame draw
# path. Enemy preview portraits are a separate, presentation-only projection.
var _campaign_enemy_preview_cache_stage := -1
var _campaign_enemy_preview_cache: Array = []
var _campaign_enemy_preview_portrait_ids: Array[String] = []
var _campaign_visual_edges_cache: Array = []
var shop_fx_index := -1
var shop_fx_t := 0.0
# Battle presentation: 3D arena viewport, float-stamp bookkeeping, reserve picker.
var battle_arena: SubViewport = null
var battle_arena_spin: Node3D = null
var fx_spawn: Dictionary = {}
# Pass-8 battle choreography state (presentation-only; rules stay in battle.gd).
var lunge := {"key": "", "target": "", "t": -1.0}    # melee attacker travel
var hit_shake := {}                                 # "p2"/"e0" -> shake start
var hit_tint := {}                                  # "p2"/"e0" -> tint start
var tint_element := {}                               # "fire"/... or "hit"
var target_mark := {"key": "", "t": -1.0}            # defender frame pulse
var impact_tint := Color("dfe7ee")                     # C++ spark shower colour
var status_attach := {}   # "side/element" -> elapsed (sweep-in)
var status_tick := {}     # "side/element" -> elapsed (per-turn countdown pop)
var status_out := {}      # "side/element" -> elapsed (dissolve-out)
var fx_impact_done := {}  # seq -> true once impact-side FX fired
var _fx_max_seq := 0      # highest seen seq; a drop means a fresh battle
const LUNGE_DURATION := 0.45
const ELEMENT_COLORS := {"fire": Color("ef9b64"), "poison": Color("8fd376"),
		"frost": Color("87dce5"), "lightning": Color("d5c7ff")}
# --- Pass 9: deck-builder interface, directional transitions, nav slab ---
const HERO_PORTRAIT := preload("res://assets/production/deck/hero-portrait.png")
const DECK_COLLECTION_PANEL := Rect2(190, 145, 1340, 645)
const DECK_COLLECTION_HEADER := Rect2(202, 153, 1316, 40)
const HERO_PANEL := Rect2(1550, 145, 390, 790)
const DECK_LINEUP_PANEL := Rect2(190, 796, 1340, 138)
const DECK_LINEUP_HEADER := Rect2(202, 804, 1316, 34)
const DECK_GRID_ORIGIN := Vector2(202, 844)
const DECK_GRID_CARD := Vector2(150, 80)
const DECK_GRID_GAP := Vector2(10, 0)
const DECK_FILTER_CHIP_SIZE := Vector2(106, 38)
const DECK_FILTER_CHIP_STEP := 114.0
const DECK_KIND_ROW := Rect2(214, 204, 334, 38)
const DECK_ATTACK_ROW := Rect2(562, 204, 334, 38)
const DECK_COLL_PAGE_BACK_RECT := Rect2(1400, 160, 36, 28)
const DECK_COLL_PAGE_NEXT_RECT := Rect2(1442, 160, 36, 28)
const DECK_VIEW_ARTIFACTS_RECT := Rect2(1090, 804, 150, 34)
const DECK_VIEW_CAMPAIGN_RECT := Rect2(1256, 804, 262, 34)
const DECK_KEYBOARD_HINT_RECT := Rect2(202, 936, 1320, 18)
const COLL_ORIGIN := Vector2(202, 266)
const COLL_CARD := Vector2(200, 246)
const COLL_GAP := 14.0
const COLL_ROW_GAP := 24.0
const COLL_COLUMNS := 6
const COLL_PAGE := 12
var deck_kind := "all"            # "all" | "hero" | "units" (CardType filter)
var deck_hover_scales := {}       # per-card eased hover scale (pass-10 A1)
var deck_draw_dt := 0.016         # frame delta measured across _draw calls
var deck_last_draw_t := -1.0
var deck_entrance := -1.0         # elapsed stamp of the deck screen entrance
var nav_slab_x := -1.0            # eased x of the bottom-nav indicator slab
var bg_pan := 0.0                 # eased backdrop parallax pan (px)
var transition_direction := 1.0   # wipe sweep direction (+1 rightward travel)
var native_slab_spring: Object = null
var native_pan_spring: Object = null
var fx: Node2D = null
var coin_shown := -1.0
var summon_flash := 0.0
var summon_reveal_i := 0
var summon_receipt: Dictionary = {}
var summon_viewport: SubViewport = null
var history_offset := 0
var transition_active := false
var transition_elapsed := 0.0
var transition_duration := 0.32
var transition_switched := false
var transition_destination := ""
# Tests may disable transitions to check interaction state deterministically.
var transitions_enabled := true
var audio_settings_open := false
var audio_keyboard_focus := false
var audio_focus_index := AUDIO_FOCUS_MUTE
var audio_drag_index := -1
var more_menu_open := false
var more_menu_keyboard_focus := false
var more_menu_focus_index := 0
var shell_keyboard_focus := false
var shell_focus_index := 0
var shell_focus_return_valid := false
var shell_focus_return_index := 0
var opening_intro_active := false
var opening_intro_closing := false
var opening_intro_time := 0.0
var opening_exit_elapsed := 0.0
var codex_category := "ALL"
var codex_kind := "all"
var codex_status := "all"
var codex_page := 0
var codex_selected_id := ""

func _uses_mobile_feedback() -> bool:
	# Desktop uses its own full-canvas FxDirector and page-coordinate mapping.
	return false


func _ready() -> void:
	super._ready()
	AudioManager.set_music_track("world")
	# The native extension is optional for gameplay; rules do not depend on it.
	if ClassDB.class_exists("DeckImpactEffect"):
		native_impact = ClassDB.instantiate("DeckImpactEffect")
	if ClassDB.class_exists("DeckSummonPortalEffect"):
		native_summon_portal_effect = ClassDB.instantiate("DeckSummonPortalEffect")
	if ClassDB.class_exists("DeckLightRig"):
		native_light_rig = ClassDB.instantiate("DeckLightRig")
	# Page-only render viewports are created on first visit, not on the boot path.
	# The shared atmosphere instance is created by hub.gd's _ready via super._ready().
	fx = FX_DIRECTOR.new()
	fx.name = "FxDirector"
	add_child(fx)
	fx.setup(game)
	coin_shown = float(game.coins)
	game._ensure_sparring()
	for i in range(GAME_STATE.SPARRING_SLOT_COSTS.size()):
		sparring_ready_seen[i] = game.sparring_ready(i)
	_start_opening_intro()

func _begin_light_group(max_shadow_lights: int = 0) -> void:
	# Small decorative SubViewports share a strict per-rig shadow budget. The
	# default remains zero; Summon alone opts into one key shadow after a
	# reference comparison showed its transparent gate lacked floor contact.
	_fallback_shadow_budget = clampi(max_shadow_lights, 0, 2)
	_fallback_shadow_lights_used = 0
	if native_light_rig != null:
		native_light_rig.begin_group(_fallback_shadow_budget)

func _fallback_shadow_grant(request_shadow: bool) -> bool:
	if not request_shadow or _fallback_shadow_lights_used >= _fallback_shadow_budget:
		return false
	_fallback_shadow_lights_used += 1
	return true

func _configure_preview_shadow(light: Light3D) -> void:
	if not light.shadow_enabled:
		return
	light.shadow_bias = PREVIEW_SHADOW_BIAS
	light.shadow_normal_bias = PREVIEW_SHADOW_NORMAL_BIAS
	light.shadow_opacity = PREVIEW_SHADOW_OPACITY
	light.shadow_blur = PREVIEW_SHADOW_BLUR
	if light is DirectionalLight3D:
		var directional := light as DirectionalLight3D
		directional.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		directional.directional_shadow_max_distance = PREVIEW_DIRECTIONAL_SHADOW_MAX_DISTANCE

func _make_directional_light(
	color: Color,
	energy: float,
	rotation_degrees: Vector3,
	request_shadow: bool = false
) -> DirectionalLight3D:
	if native_light_rig != null:
		var native_light: Object = native_light_rig.make_directional_light(
			color, energy, rotation_degrees, request_shadow
		)
		if native_light is DirectionalLight3D:
			var native_directional := native_light as DirectionalLight3D
			_configure_preview_shadow(native_directional)
			return native_directional
	var light := DirectionalLight3D.new()
	light.light_color = color
	light.light_energy = clampf(energy, 0.0, 64.0)
	light.rotation_degrees = rotation_degrees
	light.shadow_enabled = _fallback_shadow_grant(request_shadow)
	_configure_preview_shadow(light)
	return light

func _make_omni_light(
	color: Color,
	energy: float,
	range: float,
	position: Vector3,
	request_shadow: bool = false
) -> OmniLight3D:
	if native_light_rig != null:
		var native_light: Object = native_light_rig.make_omni_light(
			color, energy, range, position, request_shadow
		)
		if native_light is OmniLight3D:
			var native_omni := native_light as OmniLight3D
			_configure_preview_shadow(native_omni)
			return native_omni
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = clampf(energy, 0.0, 64.0)
	light.omni_range = clampf(range, 0.0, 128.0)
	light.position = position
	light.shadow_enabled = _fallback_shadow_grant(request_shadow)
	_configure_preview_shadow(light)
	return light

func _page_fx_pos(point: Vector2) -> Vector2:
	return point + PAGE_CENTER_OFFSET

func _fx_page_ping(point: Vector2, tint: Color = GOLD, size: float = 96.0) -> void:
	if fx != null:
		fx.ping(_page_fx_pos(point), tint, size)

func _fx_page_reward(point: Vector2, tint: Color = GOLD, glow_kind: String = "gold") -> void:
	if fx == null or game.reduced_motion:
		return
	var root_point := _page_fx_pos(point)
	fx.ping(root_point, tint, 136.0)
	fx.burst("star", root_point, 0.74)
	fx.glow(glow_kind, root_point, 190.0, 0.72)

func _fx_page_spend(point: Vector2, amount: int, count: int = 3) -> void:
	if fx == null or game.reduced_motion:
		return
	var root_point := _page_fx_pos(point)
	fx.coins(Vector2(1560, 46), root_point, count)
	fx.float_text(root_point, "-%d" % amount, Color("df9d8b"), 17)


func _fx_battle_entry(tint: Color = GOLD) -> void:
	# _transition_to clears old page FX, so stamp the new field after it starts.
	_fx_page_ping(Vector2(960, 540), tint, 176.0)

func _start_opening_intro() -> void:
	opening_intro_active = not game.opening_seen
	opening_intro_closing = false
	opening_exit_elapsed = 0.0
	opening_intro_time = OPENING_BEGIN_START + 0.1 if game.reduced_motion else 0.0
	more_menu_open = false
	more_menu_keyboard_focus = false
	more_menu_focus_index = 0

func _process_opening_intro(delta: float) -> void:
	if opening_intro_closing:
		if game.reduced_motion:
			opening_intro_active = false
			opening_intro_closing = false
			return
		opening_exit_elapsed += delta
		if opening_exit_elapsed >= OPENING_EXIT_TIME:
			opening_intro_active = false
			opening_intro_closing = false
		return
	if game.reduced_motion:
		return
	opening_intro_time = minf(OPENING_TOTAL_TIME, opening_intro_time + delta)
	if opening_intro_time >= OPENING_TOTAL_TIME:
		_finish_opening_intro()

func _finish_opening_intro() -> void:
	if not opening_intro_active or opening_intro_closing:
		return
	var saved := game.mark_opening_seen()
	if not saved:
		desktop_message = "The opening could not be saved; it may replay next launch."
	opening_exit_elapsed = 0.0
	if game.reduced_motion:
		opening_intro_active = false
		opening_intro_closing = false
	else:
		opening_intro_closing = true
	more_menu_open = false
	more_menu_keyboard_focus = false
	more_menu_focus_index = 0

func _process(delta: float) -> void:
	super._process(delta)
	_controller_update_repeat(delta)
	_poll_async_textures()
	if opening_intro_active:
		_process_opening_intro(delta)
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if _is_interactive(get_local_mouse_position()) else Control.CURSOR_ARROW
		queue_redraw()
		return
	if modal == "" and world_atlas_viewport == null:
		_build_world_atlas_viewport()
	if fx != null:
		position = fx.shake_offset()
	_coin_roll(delta)
	_atmos_t += delta
	if native_impact != null:
		native_impact.advance(delta)
	_update_summon(delta)
	_update_battle_arena(delta)
	_update_battle_fx()
	_expire_battle_fx_state()
	_update_nav_slab(delta)
	_update_bg_pan(delta)
	_update_world_atlas_motion()
	_update_results(delta)
	_update_town(delta)
	_update_arena(delta)
	_update_shop(delta)
	_update_shop_fx(delta)
	_update_sparring_ready_fx()
	if game.reduced_motion and not dragging and not is_equal_approx(world_offset, target_offset):
		world_offset = target_offset
		queue_redraw()
	if transition_active:
		transition_elapsed = minf(transition_elapsed + delta, transition_duration)
		if not transition_switched and transition_elapsed >= transition_duration * 0.5:
			modal = transition_destination
			transition_switched = true
		if transition_elapsed >= transition_duration:
			transition_active = false
	if campaign_zoom_active:
		campaign_zoom_elapsed = minf(campaign_zoom_elapsed + delta, CAMPAIGN_ZOOM_DURATION)
		if campaign_zoom_elapsed >= CAMPAIGN_ZOOM_DURATION:
			campaign_zoom_active = false
			if not campaign_zooming_in:
				campaign_biome_open = false
				campaign_selected_biome = -1
				campaign_hover_biome = -1
	if modal == "campaign":
		_campaign_update_hover(get_local_mouse_position() - PAGE_CENTER_OFFSET)
	_sync_viewport_updates()
	var hand := _is_interactive(get_local_mouse_position())
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if hand else Control.CURSOR_ARROW
	if not game.reduced_motion or campaign_zoom_active:
		queue_redraw()

func _transition_to(destination: String) -> void:
	if fx != null:
		fx.clear_all()
	if modal == "battle" and destination != "battle" and native_impact != null:
		native_impact.clear()
	# Direction-consistent travel: later nav items sweep rightward, earlier left.
	var cur_i := 0
	var dst_i := -1
	for i in range(NAV_ITEMS.size()):
		if str(NAV_ITEMS[i]["id"]) == modal:
			cur_i = i
		if str(NAV_ITEMS[i]["id"]) == destination:
			dst_i = i
	if dst_i >= 0:
		transition_direction = 1.0 if dst_i >= cur_i else -1.0
	else:
		transition_direction = 1.0
	if destination == "deck":
		deck_entrance = elapsed   # first-entry stagger for the deck screen
	if destination == "campaign":
		_focus_campaign_frontier()
	_ensure_page_viewport(destination)
	if destination == modal:
		return
	AudioManager.play_sfx("ui_click")
	if destination == "battle":
		AudioManager.set_music_track("battle")
		AudioManager.play_sfx("battle_start")
	else:
		AudioManager.set_music_track("world")
	if not transitions_enabled or game.reduced_motion:
		modal = destination
		transition_active = false
		_sync_viewport_updates()
		return
	transition_destination = destination
	transition_elapsed = 0.0
	transition_switched = false
	transition_active = true
	dragging = false


func _ensure_page_viewport(destination: String) -> void:
	match destination:
		"":
			if world_atlas_viewport == null:
				_build_world_atlas_viewport()
		"summon":
			if summon_viewport == null:
				_build_summon_portal_viewport()
		"battle":
			if battle_arena == null:
				_build_battle_arena()
		"town":
			if town_tab == 1 and town_viewport == null:
				_build_town_viewport()
		"arena":
			if arena_viewport == null:
				_build_arena_viewport()
		"shop":
			if shop_tab == "relics" and shop_showcases.is_empty():
				_build_shop_showcases()


func _build_world_atlas_viewport() -> void:
	if world_atlas_viewport != null:
		return
	# Keep the diorama lazy like the other destination viewports: it is built
	# only after the opening sequence or when the player returns to World.
	world_atlas_viewport = SubViewport.new()
	world_atlas_viewport.name = "WorldAtlasViewport"
	world_atlas_viewport.size = Vector2i(1600, 694)
	world_atlas_viewport.own_world_3d = true
	world_atlas_viewport.transparent_bg = false
	world_atlas_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	world_atlas_viewport.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
	add_child(world_atlas_viewport)
	world_atlas_stage = WORLD_ATLAS_STAGE.new()
	world_atlas_stage.name = "WorldAtlasStage"
	world_atlas_viewport.add_child(world_atlas_stage)
	world_atlas_stage.call("set_world_scroll", world_offset / 720.0)
	world_atlas_stage.call("set_reduced_motion", game.reduced_motion)
	world_atlas_stage.call("set_active", false)
	_world_atlas_last_scroll = world_offset / 720.0
	_viewport_sync_key = ""


func _update_world_atlas_motion() -> void:
	if world_atlas_stage == null or world_atlas_viewport == null:
		return
	var scroll := clampf(world_offset / 720.0, 0.0, 1.0)
	if is_equal_approx(scroll, _world_atlas_last_scroll):
		return
	world_atlas_stage.call("set_world_scroll", scroll)
	if game.reduced_motion and modal == "":
		# UPDATE_ONCE stays set as a property after its one render; toggle through
		# Disabled to re-arm a still frame when the player pans the world map.
		world_atlas_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
		world_atlas_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	_world_atlas_last_scroll = scroll


func _set_viewport_update(viewport: SubViewport, active: bool, animated: bool, rearm_once: bool = false) -> void:
	if viewport == null:
		return
	var target_mode := SubViewport.UPDATE_DISABLED
	if active:
		target_mode = SubViewport.UPDATE_ALWAYS if animated else SubViewport.UPDATE_ONCE
	# RenderingServer disables UPDATE_ONCE internally after drawing but the
	# SubViewport property remains UPDATE_ONCE. Toggle through Disabled to arm
	# another static render when the active presentation state changes.
	if active and not animated and rearm_once:
		viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if viewport.render_target_update_mode != target_mode:
		viewport.render_target_update_mode = target_mode


func _sync_viewport_updates() -> void:
	var summon_state_key := "%s/%s" % [summon_banner, summon_phase] if modal == "summon" else ""
	var state_key := "%s|%s|%s|%s|%s" % [modal, shop_tab, str(town_tab), str(game.reduced_motion), summon_state_key]
	if _viewport_sync_key == state_key:
		return
	_viewport_sync_key = state_key
	var rearm_static: bool = game.reduced_motion
	_set_viewport_update(summon_viewport, modal == "summon", modal == "summon" and not game.reduced_motion, rearm_static)
	_set_viewport_update(battle_arena, modal == "battle", modal == "battle" and not game.reduced_motion, rearm_static)
	var world_active := modal == ""
	_set_viewport_update(world_atlas_viewport, world_active, world_active and not game.reduced_motion, rearm_static)
	if world_atlas_stage != null:
		world_atlas_stage.call("set_active", world_active)
		world_atlas_stage.call("set_reduced_motion", game.reduced_motion)
		world_atlas_stage.call("set_world_scroll", clampf(world_offset / 720.0, 0.0, 1.0))
		_world_atlas_last_scroll = clampf(world_offset / 720.0, 0.0, 1.0)
	var town_active := modal == "town" and town_tab == 1
	_set_viewport_update(town_viewport, town_active, town_active and not game.reduced_motion, rearm_static)
	_set_viewport_update(arena_viewport, modal == "arena", modal == "arena" and not game.reduced_motion, rearm_static)
	var shop_active := modal == "shop" and shop_tab == "relics"
	for showcase in shop_showcases:
		_set_viewport_update(showcase.get("view") as SubViewport, shop_active, shop_active and not game.reduced_motion, rearm_static)


func _draw() -> void:
	if fx != null:
		fx.frame_beam_reset()
	if opening_intro_active:
		_draw_opening_intro()
		return
	draw_rect(Rect2(0, 0, 1920, 1080), Color("0a141a"))
	if fx != null:
		fx.set_sheen(Rect2(), null, false)
	# Preserve the painted backdrop on every destination page. The World hub
	# fills its map band with the separate live 3D atlas below, never a screenshot.
	if modal != "":
		draw_texture_rect_region(WORLD_WILDS, Rect2(0, 96, 1920, 862), Rect2(0, 130, 1376, 590), Color(0.19, 0.22, 0.23, 0.30))
	_draw_desktop_header()
	# Directional wipe + content offset: screens travel as one connected
	# world (oil-ui echo rule), backdrop pan rides along via bg_pan.
	var content_dx := _transition_content_offset()
	if modal == "":
		if absf(content_dx) > 0.01:
			draw_set_transform(Vector2(content_dx, 0))
		_draw_desktop_world()
		if absf(content_dx) > 0.01:
			draw_set_transform(Vector2.ZERO)
	else:
		# Center existing content in the full PC canvas without stretching artwork or text.
		page_draw_active = true
		draw_set_transform(PAGE_CENTER_OFFSET + Vector2(content_dx, 0))
		match modal:
			"campaign": _draw_desktop_campaign()
			"deck": _draw_desktop_deck()
			"summon": _draw_desktop_summon()
			"shop": _draw_desktop_shop()
			"store": _draw_desktop_store()
			"sparring": _draw_desktop_sparring()
			"inventory": _draw_desktop_inventory()
			"town": _draw_desktop_town()
			"arena": _draw_desktop_arena()
			"dungeon": _draw_desktop_dungeon()
			"battle": _draw_desktop_battle()
			"codex": _draw_desktop_codex()
			_: _draw_desktop_unavailable()
		draw_set_transform(Vector2.ZERO)
		page_draw_active = false
	_screen_veil()
	_draw_desktop_navigation()
	if card_info_open and modal == "deck":
		_draw_card_info_window()
	if history_open and modal == "battle":
		_draw_history()
	if battle_guide_open and modal == "battle":
		_draw_battle_guide()
	if results_open and modal == "battle":
		_draw_results_overlay()
	if confirm_retreat:
		_draw_retreat_confirmation()
	if audio_settings_open and not transition_active:
		_draw_audio_settings()
	if transition_active:
		# One directional edge sweep travels in the swipe direction; content
		# offset + bg_pan keep the background connected across screens.
		var p := transition_elapsed / maxf(0.001, transition_duration)
		var veil := Color(0.01, 0.018, 0.022, 0.97)
		var edge_x := 0.0
		if p < 0.5:
			var c := ease(p * 2.0, 1.4)
			if transition_direction >= 0.0:
				edge_x = 1920.0 * (1.0 - c)
				draw_rect(Rect2(edge_x, 0, 1920.0 - edge_x, 1080), veil)
				if c < 0.995:
					draw_line(Vector2(edge_x, 0), Vector2(edge_x, 1080),
							Color(GOLD, 0.55 + 0.35 * c), 2.5)
			else:
				edge_x = 1920.0 * c
				draw_rect(Rect2(0, 0, edge_x, 1080), veil)
				if c < 0.995:
					draw_line(Vector2(edge_x, 0), Vector2(edge_x, 1080),
							Color(GOLD, 0.55 + 0.35 * c), 2.5)
		else:
			var u := ease((p - 0.5) * 2.0, -1.5)
			if transition_direction >= 0.0:
				edge_x = 1920.0 * (1.0 - u)
				draw_rect(Rect2(0, 0, edge_x, 1080), veil)
				if u > 0.005:
					draw_line(Vector2(edge_x, 0), Vector2(edge_x, 1080),
							Color(GOLD, 0.55 + 0.35 * u), 2.5)
			else:
				edge_x = 1920.0 * u
				draw_rect(Rect2(edge_x, 0, 1920.0 - edge_x, 1080), veil)
				if u > 0.005:
					draw_line(Vector2(edge_x, 0), Vector2(edge_x, 1080),
							Color(GOLD, 0.55 + 0.35 * u), 2.5)
		if p > 0.455 and p < 0.545:
			var flash := 1.0 - absf(p - 0.5) / 0.09
			draw_rect(Rect2(0, 0, 1920, 1080), Color(Color("b49b66"), 0.16 * flash))

func _opening_smoothstep(value: float) -> float:
	var p := clampf(value, 0.0, 1.0)
	return p * p * (3.0 - 2.0 * p)

func _opening_window_alpha(time_value: float, start: float, hold_end: float, fade: float = 0.45) -> float:
	var fade_in := _opening_smoothstep((time_value - start) / fade)
	var fade_out := 1.0 - _opening_smoothstep((time_value - hold_end) / fade)
	return minf(fade_in, fade_out)

func _draw_opening_panel(texture: Texture2D, alpha: float, zoom: float, drift: Vector2) -> void:
	if alpha <= 0.001:
		return
	var size := Vector2(1920.0, 1080.0) * zoom
	var position := (Vector2(1920.0, 1080.0) - size) * 0.5 + drift
	draw_texture_rect(texture, Rect2(position, size), false, Color(1, 1, 1, alpha))

func _draw_opening_intro() -> void:
	var time_value := opening_intro_time
	var motion_time := 0.0 if game.reduced_motion else time_value
	var fade_in := 1.0 if game.reduced_motion else _opening_smoothstep(time_value / 1.25)
	var settle := _opening_smoothstep((time_value - 3.7) / 2.0)
	var zoom := 1.015 + 0.065 * _opening_smoothstep(time_value / OPENING_TOTAL_TIME)
	var wild_drift := Vector2(sin(motion_time * 0.16) * 18.0, cos(motion_time * 0.11) * 8.0)
	var town_drift := Vector2(sin(motion_time * 0.13 + 1.2) * -22.0, cos(motion_time * 0.09) * 7.0)
	draw_rect(Rect2(0, 0, 1920, 1080), Color("050a0e"))
	_draw_opening_panel(WORLD_WILDS, 1.0 - settle, zoom, wild_drift)
	_draw_opening_panel(OPENING_SETTLEMENT, settle, zoom, town_drift)

	# The storm layer drifts independently of the painted plate. Motion is
	# intentionally broad enough to read at a glance, but low-contrast enough
	# to keep the original world art in command.
	var cloud_size := WORLD_CLOUDS.get_size()
	var cloud_shift := 64.0 + sin(motion_time * 0.23) * 44.0
	draw_texture_rect_region(WORLD_CLOUDS, Rect2(0, -38, 1920, 1156),
			Rect2(cloud_shift, 0, 896, cloud_size.y), Color(1, 1, 1, 0.17 * fade_in))
	var ray_size := WORLD_RAYS.get_size()
	var ray_shift := 64.0 + sin(motion_time * 0.12 + 1.1) * 34.0
	var ray_brightness := 0.48 + 0.18 * sin(motion_time * 0.62)
	draw_texture_rect_region(WORLD_RAYS, Rect2(0, -24, 1920, 1128),
			Rect2(ray_shift, 0, 896, ray_size.y), Color(0.92, 0.96, 1.0, 0.15 * ray_brightness * fade_in))
	_draw_opening_wind(motion_time, fade_in)
	_draw_opening_lights(time_value, motion_time, settle, zoom, wild_drift, town_drift)
	_draw_opening_embers(motion_time, fade_in)
	draw_texture_rect(TEX_VIGNETTE, Rect2(0, 0, 1920, 1080), false, Color(1, 1, 1, 0.78))
	draw_rect(Rect2(0, 655, 1920, 365), Color(0.01, 0.018, 0.022, 0.32 * fade_in))

	var story_one := _opening_window_alpha(time_value, 0.45, 1.55)
	var story_two := _opening_window_alpha(time_value, 2.0, 3.05)
	if story_one > 0.01:
		_text(SANS, "THE ASHEN ROAD", Rect2(260, 711, 1400, 22), 12,
				Color(GOLD, story_one), HORIZONTAL_ALIGNMENT_CENTER)
		_text(SERIF, "The old kingdom fell. The road endured.",
				Rect2(260, 750, 1400, 50), 27, Color(INK, story_one), HORIZONTAL_ALIGNMENT_CENTER)
	if story_two > 0.01:
		_text(SANS, "BEYOND THE PASS", Rect2(260, 711, 1400, 22), 12,
				Color(GOLD, story_two), HORIZONTAL_ALIGNMENT_CENTER)
		_text(SERIF, "One lantern refused the dark.",
				Rect2(260, 750, 1400, 50), 27, Color(INK, story_two), HORIZONTAL_ALIGNMENT_CENTER)

	var title_alpha := _opening_smoothstep((time_value - OPENING_TITLE_START) / 1.1)
	if title_alpha > 0.001:
		var seal_rotation := 0.0 if game.reduced_motion else motion_time * 0.045
		draw_set_transform(Vector2(960, 535), seal_rotation, Vector2.ONE * 0.86)
		draw_texture_rect(OPENING_SIGIL, Rect2(-256, -256, 512, 512), false,
				Color(1.0, 0.91, 0.69, 0.28 * title_alpha))
		draw_set_transform(Vector2.ZERO)
		var title_panel := Rect2(270, 333, 1380, 426)
		draw_rect(title_panel, Color(0.015, 0.027, 0.032, 0.68 * title_alpha))
		draw_rect(title_panel, Color(GOLD, 0.56 * title_alpha), false, 2.0)
		draw_rect(title_panel.grow(-10), Color(GOLD, 0.16 * title_alpha), false, 1.0)
		draw_line(Vector2(500, 394), Vector2(1420, 394), Color(GOLD, 0.64 * title_alpha), 1.0)
		_text(SANS, "THE ASHEN ROAD", Rect2(430, 362, 1060, 22), 12,
				Color(GOLD, title_alpha), HORIZONTAL_ALIGNMENT_CENTER)
		_text(SERIF_BOLD, "DECK OF DOOM", Rect2(340, 429, 1240, 86), 69,
				Color(0.02, 0.03, 0.035, 0.92 * title_alpha), HORIZONTAL_ALIGNMENT_CENTER)
		_text(SERIF_BOLD, "DECK OF DOOM", Rect2(336, 424, 1240, 86), 69,
				Color(0.91, 0.84, 0.68, title_alpha), HORIZONTAL_ALIGNMENT_CENTER)
		var subtitle_alpha := _opening_smoothstep((time_value - OPENING_TITLE_START - 0.45) / 0.75)
		_text(SANS, "A WORLD OF ASH  ·  A ROAD STILL UNCLAIMED",
				Rect2(400, 538, 1120, 24), 14, Color(TEAL, subtitle_alpha * 0.92),
				HORIZONTAL_ALIGNMENT_CENTER)
		draw_line(Vector2(560, 594), Vector2(1360, 594), Color(GOLD, 0.36 * title_alpha), 1.0)
		_text(SERIF, "Every legend begins on a broken road.",
				Rect2(400, 617, 1120, 40), 22, Color(INK, title_alpha * 0.96),
				HORIZONTAL_ALIGNMENT_CENTER)
		if time_value >= OPENING_BEGIN_START:
			_draw_button(OPENING_BEGIN_RECT, "BEGIN YOUR JOURNEY", true)
		else:
			_text(SANS, "THE ROAD OPENS SOON", Rect2(760, 797, 400, 24), 11,
					Color(MUTED, title_alpha * 0.9), HORIZONTAL_ALIGNMENT_CENTER)

	var letterbox := 62.0 * (1.0 if game.reduced_motion else _opening_smoothstep(time_value / 1.1))
	draw_rect(Rect2(0, 0, 1920, letterbox), Color(0.005, 0.008, 0.01, 0.96))
	draw_rect(Rect2(0, 1080 - letterbox, 1920, letterbox), Color(0.005, 0.008, 0.01, 0.96))
	if time_value < OPENING_BEGIN_START:
		_draw_button(OPENING_SKIP_RECT, "SKIP INTRO  ›", false)
	else:
		_text(SANS, "ENTER OR CLICK TO CONTINUE", Rect2(700, 889, 520, 20), 10,
				Color(MUTED, 0.84), HORIZONTAL_ALIGNMENT_CENTER)

	if opening_intro_closing:
		var fade_out := _opening_smoothstep(opening_exit_elapsed / OPENING_EXIT_TIME)
		draw_rect(Rect2(0, 0, 1920, 1080), Color(0.01, 0.017, 0.02, fade_out))

func _draw_opening_wind(time_value: float, alpha: float) -> void:
	if alpha <= 0.001:
		return
	var texture_width := float(OPENING_WIND.get_width())
	for layer in range(2):
		var speed := 42.0 + float(layer) * 23.0
		var phase := fposmod(time_value * speed + float(layer) * 397.0, texture_width)
		var y := -40.0 + float(layer) * 405.0
		var tint := Color(0.86, 0.92, 0.94, (0.16 if layer == 0 else 0.10) * alpha)
		for tile in range(3):
			var x := -phase + float(tile) * texture_width
			draw_texture_rect(OPENING_WIND, Rect2(x, y, texture_width, 390), false, tint)

func _draw_opening_lights(time_value: float, motion_time: float, settle: float, zoom: float,
		wild_drift: Vector2, town_drift: Vector2) -> void:
	for index in range(WORLD_LANTERNS.size()):
		var lamp: Dictionary = WORLD_LANTERNS[index]
		var page := int(lamp["page"])
		var page_alpha := (1.0 - settle) if page == 0 else settle
		if page_alpha <= 0.01:
			continue
		var ignition := 1.0
		if page == 1 and not game.reduced_motion:
			ignition = _opening_smoothstep((time_value - 1.95 - float(index - 1) * 0.10) / 0.48)
		var center_drift := wild_drift if page == 0 else town_drift
		var panel_size := Vector2(1920, 1080) * zoom
		var panel_origin := (Vector2(1920, 1080) - panel_size) * 0.5 + center_drift
		var center := panel_origin + Vector2(lamp["point"]) / Vector2(1376, 768) * panel_size
		var flicker := _world_lantern_intensity(index, motion_time) if ignition > 0.0 else 0.0
		var radius := float(lamp["radius"]) * zoom
		var halo := Rect2(center - Vector2.ONE * radius, Vector2.ONE * radius * 2.0)
		draw_texture_rect(WORLD_LIGHT, halo.grow(radius * 0.65), false,
				Color(1.0, 0.64, 0.31, page_alpha * ignition * flicker * 0.34))
		draw_texture_rect(WORLD_LIGHT, halo, false,
				Color(1.0, 0.72, 0.38, page_alpha * ignition * flicker * 0.48))

func _draw_opening_embers(time_value: float, alpha: float) -> void:
	for index in range(32):
		var phase := fposmod(time_value * (0.045 + float(index % 4) * 0.006) + float(index) * 0.173, 1.0)
		var x := fposmod(float(index) * 83.17 + sin(time_value * 0.18 + float(index)) * 34.0, 1920.0)
		var y := 1080.0 * (0.36 + fposmod(float(index) * 0.37, 0.58)) - phase * 122.0
		var ember_alpha := alpha * (0.12 + 0.24 * sin(phase * PI))
		var radius := 1.0 + float(index % 3) * 0.55
		draw_circle(Vector2(x, y), radius * 3.4, Color(1.0, 0.48, 0.22, ember_alpha * 0.32))
		draw_circle(Vector2(x, y), radius, Color(1.0, 0.79, 0.53, ember_alpha))

func _draw_resource_pill(rect: Rect2, label: String, value: String, icon: Texture2D, tint: Color) -> void:
	var hovered := _hovered(rect)
	var fill := Color("15232d") if not hovered else Color("1b303a")
	var border := Color("50636e", 0.65) if not hovered else Color(TEAL, 0.72)
	_draw_modern_surface(rect, fill, border, 16, 1)
	draw_texture_rect(icon, Rect2(rect.position + Vector2(12, 14), Vector2(28, 28)), false,
			Color(1, 1, 1, 1.0 if hovered else 0.92))
	var value_size := _fit_font_size(SERIF_BOLD, value, rect.size.x - 62.0, 16, 10)
	_text(SERIF_BOLD, value, Rect2(rect.position.x + 48, rect.position.y + 7, rect.size.x - 58, 25),
			value_size, tint if not hovered else INK)
	_text(SANS, label, Rect2(rect.position.x + 49, rect.position.y + 34, rect.size.x - 58, 13),
			9, MUTED)


func _draw_world_resource_pill(rect: Rect2, value: String, icon: Texture2D, tint: Color) -> void:
	var hovered := _hovered(rect)
	_draw_modern_surface(rect, Color("15232d", 0.94), Color(TEAL if hovered else GOLD, 0.54), 24, 1)
	draw_texture_rect(icon, Rect2(rect.position + Vector2(12, 12), Vector2(34, 34)), false)
	var value_size := _fit_font_size(SERIF_BOLD, value, rect.size.x - 64.0, 17, 11)
	_text(SERIF_BOLD, value, Rect2(rect.position.x + 54.0, rect.position.y + 14.0,
			rect.size.x - 64.0, 30.0), value_size, tint)


func _format_resource_count(value: int) -> String:
	var raw := str(maxi(0, value))
	var formatted := ""
	for index in range(raw.length()):
		if index > 0 and (raw.length() - index) % 3 == 0:
			formatted += ","
		formatted += raw.substr(index, 1)
	return formatted


func _draw_resource_capsule_group(
		shown_coins: int, capsule: Rect2 = Rect2(1310, 19, 560, 58),
		font_max: int = 17, icon_max: float = 30.0
) -> void:
	var hovered := _hovered(capsule)
	_draw_modern_surface(capsule,
			Color("17242f", 0.93 if not hovered else 0.98),
			Color("7b909b", 0.34 if not hovered else 0.70),
			int(round(capsule.size.y * 0.5)), 1)
	var values := [
		_format_resource_count(shown_coins),
		_format_resource_count(game.tokens),
		_format_resource_count(game.gems),
	]
	var icons: Array = [ICONS["gold"], ICONS["summon"], ICONS["gems"]]
	var tints: Array[Color] = [Color("efd18c"), Color("89d7df"), Color("cdb5e8")]
	var segment_width := capsule.size.x / 3.0
	var icon_size := minf(icon_max, capsule.size.y - 16.0)
	for index in range(3):
		var segment_x := capsule.position.x + float(index) * segment_width
		if index > 0:
			draw_line(Vector2(segment_x, capsule.position.y + 13.0),
					Vector2(segment_x, capsule.end.y - 13.0), Color("a6b8c0", 0.18), 1.0)
		draw_texture_rect(icons[index], Rect2(segment_x + 13.0,
				capsule.get_center().y - icon_size * 0.5, icon_size, icon_size), false,
				Color(1, 1, 1, 0.96))
		var value_rect := Rect2(segment_x + 51.0,
				capsule.get_center().y - 16.0, segment_width - 59.0, 32.0)
		var value_text := str(values[index])
		var value_size := _fit_font_size(SERIF_BOLD, value_text, value_rect.size.x, font_max, maxi(10, font_max - 7))
		_text(SERIF_BOLD, value_text, value_rect, value_size, tints[index])


func _draw_shared_shell_header(tail_height: float = 0.0) -> void:
	# One persistent header language across World and every destination. The
	# content stays in the same slots; only World/Campaign add a short backdrop
	# fade below the 96px bar so the map can begin at its existing y=126 edge.
	draw_rect(Rect2(0, 0, 1920, 96), Color("0b151e", 0.94))
	draw_rect(Rect2(0, 0, 1920, 2), Color(TEAL, 0.16))
	draw_line(Vector2(0, 95), Vector2(1920, 95), Color("8ba1ab", 0.30), 1.0)
	if tail_height > 0.0:
		var band_count := 4
		var band_height := tail_height / float(band_count)
		for band in range(band_count):
			var fade := 0.16 * (1.0 - float(band) / float(band_count))
			draw_rect(Rect2(0, 96.0 + float(band) * band_height, 1920, band_height),
					Color("0b151e", fade))

	_text(SERIF_BOLD, "DECK OF DOOM", Rect2(74, 18, 405, 37), 29, Color("eee6d7"))
	_text(SANS, "THE ASHEN ROAD", Rect2(78, 57, 320, 16), 10, Color("8acbd0"))
	if game.save_blocked:
		_text_fit(SANS, game.load_error, Rect2(430, 39, 320, 24), 11, 8, Color("ffb4a4"))

	var shell_context := _shell_header_context()
	_text(SANS, str(shell_context["label"]), Rect2(760, 13, 400, 17), 10,
			Color("aebfc5"), HORIZONTAL_ALIGNMENT_CENTER)
	_text_fit(SERIF_BOLD, str(shell_context["value"]), Rect2(760, 31, 400, 24),
			15, 11, INK, HORIZONTAL_ALIGNMENT_CENTER)
	var track := Rect2(785, 68, 350, 5)
	draw_rect(track, Color("070d12", 0.88))
	if bool(shell_context["show_progress"]):
		var progress := clampf(float(shell_context["progress"]), 0.0, 1.0)
		if progress > 0.0:
			draw_rect(Rect2(track.position, Vector2(track.size.x * progress, track.size.y)),
					Color(shell_context["accent"], 0.92))
		draw_rect(track, Color("94a8b0", 0.36), false, 1.0)
	else:
		draw_line(Vector2(track.position.x, track.get_center().y),
				Vector2(track.end.x, track.get_center().y), Color("94a8b0", 0.24), 1.0)
	_draw_resource_capsule_group(game.coins if coin_shown < 0.0 else int(round(coin_shown)))


func _shell_header_context() -> Dictionary:
	var total_stages := maxi(1, GAME_STATE.STAGES.size())
	var completed := clampi(game.completed, 0, total_stages)
	var campaign_progress := float(completed) / float(total_stages)
	var context := {
		"label": "CAMPAIGN PROGRESS",
		"value": "%d / %d NODES" % [completed, total_stages],
		"progress": campaign_progress,
		"show_progress": true,
		"accent": GOLD,
	}
	match modal:
		"deck":
			var selected_count: int = mini(game.selected.size(), 8)
			context["label"] = "FORMATION READINESS"
			context["value"] = "%d / 8 UNITS" % selected_count
			context["progress"] = float(selected_count) / 8.0
			context["accent"] = TEAL if selected_count == 8 else GOLD
		"dungeon":
			var cleared_rooms := 0
			for wing in GAME_STATE.DUNGEON_WINGS:
				var wing_id := str(wing.get("id", ""))
				cleared_rooms += clampi(int(game.dungeon_progress.get(wing_id, -1)) + 1, 0, 3)
			context["label"] = "DUNGEON DEPTHS"
			context["value"] = "%d / 12 ROOMS CLEARED" % cleared_rooms
			context["progress"] = float(cleared_rooms) / 12.0
			context["accent"] = TEAL
		"inventory":
			context["label"] = "ARTIFACT LOADOUT"
			context["value"] = "CHOOSE A CARD  ·  REVIEW ITS RELICS"
			context["show_progress"] = false
			context["accent"] = GOLD
		"shop":
			context["label"] = "THE FIELD MARKET"
			context["value"] = "RELICS  ·  TOKENS  ·  SUPPLIES"
			context["show_progress"] = false
		"store":
			context["label"] = "SUPPLY DEPOT"
			context["value"] = "DAILY GIFTS  ·  WEEKLY BUNDLES"
			context["show_progress"] = false
		"arena":
			context["label"] = "THE ASHEN CIRCUIT"
			context["value"] = "THREE EXHIBITION BOUTS"
			context["show_progress"] = false
		"town":
			context["label"] = "TOWN HALL"
			context["value"] = "SERVICES  ·  RECORDS  ·  FACTIONS"
			context["show_progress"] = false
		"sparring":
			context["label"] = "SPARRING PIT"
			context["value"] = "%d TRAINING SLOTS" % game.sparring_slots.size()
			context["show_progress"] = false
		"codex":
			context["label"] = "FIELD CODEX"
			context["value"] = "HEROES  ·  UNITS  ·  BIOMES"
			context["show_progress"] = false
		"battle":
			context["label"] = "ACTIVE ENCOUNTER"
			if battle_dungeon_id != "":
				var wing := _dungeon_data(battle_dungeon_id)
				context["value"] = str(wing.get("name", "DUNGEON"))
			elif stage_index >= 0 and stage_index < GAME_STATE.STAGES.size():
				context["value"] = str(GAME_STATE.STAGES[stage_index].get("name", "CAMPAIGN"))
			else:
				context["value"] = "THE ASHEN CIRCUIT"
			context["show_progress"] = false
		"campaign", "":
			context["label"] = "CAMPAIGN PROGRESS"
	return context


func _draw_world_resource_slot(rect: Rect2, icon: Texture2D, value: String, label: String, accent: Color) -> void:
	draw_rect(rect, Color("091017", 0.96))
	_nine_slice_flexible(WORLD_NAV_FRAME, rect, 120.0, 74.0,
			Color(1.0, 1.0, 1.0, 0.92), 34.0, 22.0)
	draw_texture_rect(icon, Rect2(rect.position + Vector2(17.0, 21.0), Vector2(40.0, 40.0)), false,
			Color(1.0, 1.0, 1.0, 0.96))
	_text(SERIF_BOLD, value, Rect2(rect.position.x + 65.0, rect.position.y + 13.0,
			rect.size.x - 78.0, 35.0), 23, accent)
	_text(SANS, label, Rect2(rect.position.x + 66.0, rect.position.y + 49.0,
			rect.size.x - 80.0, 17.0), 9, Color("a5b2b8"))


func _draw_world_header() -> void:
	# World-only forged-metal shell, kept separate from the shared modern header
	# used by every other destination.
	var header := Rect2(0.0, 0.0, 1920.0, 126.0)
	draw_rect(header, Color("080e13"))
	draw_rect(Rect2(0.0, 0.0, 1920.0, 126.0), Color("101923", 0.42))
	_nine_slice_flexible(WORLD_NAV_FRAME, Rect2(-10.0, -8.0, 1940.0, 142.0),
			170.0, 78.0, Color(1.0, 1.0, 1.0, 0.96), 54.0, 24.0)
	draw_rect(Rect2(0.0, 122.0, 1920.0, 4.0), Color("060a0e", 0.96))
	draw_line(Vector2(0.0, 123.0), Vector2(1920.0, 123.0), Color("a9bbc0", 0.42), 1.0)

	_text(SERIF_BOLD, "DECK OF DOOM", Rect2(74.0, 20.0, 430.0, 39.0), 29, Color("eee6d7"))
	_text(SANS, "THE ASHEN ROAD", Rect2(78.0, 62.0, 320.0, 16.0), 10, Color("8acbd0"))
	if game.save_blocked:
		_text_fit(SANS, game.load_error, Rect2(425.0, 48.0, 270.0, 22.0), 10, 8, Color("ffb4a4"))

	var context := _shell_header_context()
	var progress_plate := Rect2(724.0, 12.0, 492.0, 35.0)
	_nine_slice_flexible(BUTTON_SECONDARY_ORNATE, progress_plate, 42.0, 13.0,
			Color(0.94, 0.98, 1.0, 0.92))
	_text(SANS, "CAMPAIGN PROGRESS", Rect2(progress_plate.position.x + 8.0,
			progress_plate.position.y + 8.0, progress_plate.size.x - 16.0, 18.0),
			11, Color("e8dfd0"), HORIZONTAL_ALIGNMENT_CENTER)
	_text(SERIF_BOLD, str(context["value"]), Rect2(754.0, 51.0, 432.0, 26.0),
			17, Color("eee5d5"), HORIZONTAL_ALIGNMENT_CENTER)
	var progress_track := Rect2(744.0, 84.0, 452.0, 8.0)
	draw_rect(progress_track.grow(3.0), Color("05090d", 0.92))
	draw_rect(progress_track, Color("26343a", 0.96))
	var progress := clampf(float(context["progress"]), 0.0, 1.0)
	if progress > 0.0:
		draw_rect(Rect2(progress_track.position,
				Vector2(progress_track.size.x * progress, progress_track.size.y)),
				Color("c3a768", 0.98))
	draw_rect(progress_track, Color("a9b8b9", 0.54), false, 1.0)

	var shown_coins: int = game.coins if coin_shown < 0.0 else int(round(coin_shown))
	var resource_values := [
		_format_resource_count(shown_coins),
		_format_resource_count(game.tokens),
		_format_resource_count(game.gems),
	]
	var resource_icons: Array[Texture2D] = [ICONS["gold"], ICONS["summon"], ICONS["gems"]]
	var resource_labels := ["COINS", "TOKENS", "GEMS"]
	var resource_colors: Array[Color] = [Color("efd18c"), Color("8cdee1"), Color("cdb5e8")]
	for index in range(resource_values.size()):
		var slot := Rect2(1252.0 + float(index) * 204.0, 17.0, 194.0, 82.0)
		_draw_world_resource_slot(slot, resource_icons[index], str(resource_values[index]),
				str(resource_labels[index]), resource_colors[index])


func _draw_desktop_header() -> void:
	if modal == "":
		_draw_world_header()
		return
	_draw_shared_shell_header(30.0 if modal == "campaign" else 0.0)

func _nav_rect(index: int) -> Rect2:
	# Five primary destinations are evenly spaced before the overflow menu.
	var left := 55.0
	var right := MORE_MENU_BUTTON.position.x - 20.0
	var step := (right - left - 245.0) / maxf(1.0, float(NAV_ITEMS.size() - 1))
	return Rect2(left + float(index) * step, 974, 245, 80)


func _shell_focus_rect(index: int) -> Rect2:
	if index >= 0 and index < NAV_ITEMS.size():
		return _nav_rect(index)
	match index:
		SHELL_FOCUS_MORE:
			return MORE_MENU_BUTTON
		SHELL_FOCUS_AUDIO:
			return AUDIO_SETTINGS_BUTTON
		SHELL_FOCUS_WORLD:
			return WORLD_EXPEDITION_BUTTON if modal == "" and _world_expedition_visible() else Rect2()
	return Rect2()


func _shell_focus_count_for_context() -> int:
	return SHELL_FOCUS_COUNT + 1 if modal == "" and _world_expedition_visible() else SHELL_FOCUS_COUNT


func _shell_navigation_index_for(destination: String) -> int:
	# Secondary destinations inherit the parent tab so the dock keeps a truthful
	# location cue instead of appearing unselected inside an active workflow.
	var parent_destination := destination
	match destination:
		"store": parent_destination = "shop"
		"campaign", "town", "arena", "sparring", "dungeon", "codex", "quests", \
		"treasure", "guild", "forge", "alchemist", "battle", "":
			parent_destination = ""
	for index in range(NAV_ITEMS.size()):
		if str(NAV_ITEMS[index].get("id", "")) == parent_destination:
			return index
	return 0

func _shell_current_navigation_index() -> int:
	return _shell_navigation_index_for(modal)


func _shell_keyboard_available() -> bool:
	return not opening_intro_active and not transition_active \
			and not audio_settings_open and not more_menu_open and not confirm_retreat \
			and not results_open and not history_open and not battle_guide_open and not card_info_open \
			and not (modal == "summon" and (summon_pool_open or summon_phase != "idle" \
				or summon_idle_keyboard_focus)) \
			and not (modal == "inventory" and inventory_keyboard_focus) \
			and not (modal == "deck" and deck_keyboard_focus) \
			and not (modal == "sparring" and (sparring_info >= 0 or sparring_pick >= 0))


func _shell_move_focus(direction: int) -> void:
	var focus_count := _shell_focus_count_for_context()
	if not shell_keyboard_focus:
		if direction < 0:
			shell_focus_index = focus_count - 1
		else:
			shell_focus_index = _shell_current_navigation_index()
		shell_keyboard_focus = true
	else:
		shell_focus_index = posmod(shell_focus_index + direction, focus_count)
	shell_focus_return_valid = false
	queue_redraw()


func _shell_restore_return_focus() -> void:
	if shell_focus_return_valid:
		shell_keyboard_focus = true
		shell_focus_index = clampi(shell_focus_return_index, 0, _shell_focus_count_for_context() - 1)
	shell_focus_return_valid = false
	queue_redraw()


func _shell_focus_and_navigate(index: int) -> void:
	if index < 0 or index >= NAV_ITEMS.size():
		return
	shell_keyboard_focus = true
	shell_focus_index = index
	shell_focus_return_valid = false
	_navigate(str(NAV_ITEMS[index].get("id", "")))
	queue_redraw()


func _shell_activate_focus() -> void:
	if not shell_keyboard_focus or shell_focus_index < 0 \
			or shell_focus_index >= _shell_focus_count_for_context():
		return
	if shell_focus_index < NAV_ITEMS.size():
		shell_focus_return_valid = false
		_navigate(str(NAV_ITEMS[shell_focus_index].get("id", "")))
		return
	if shell_focus_index == SHELL_FOCUS_MORE:
		shell_focus_return_index = SHELL_FOCUS_MORE
		shell_focus_return_valid = true
		shell_keyboard_focus = false
		more_menu_open = true
		more_menu_keyboard_focus = false
		more_menu_focus_index = 0
		summon_pool_keyboard_focus = false
		summon_results_keyboard_focus = false
		AudioManager.play_sfx("ui_click")
		queue_redraw()
		return
	if shell_focus_index == SHELL_FOCUS_WORLD and modal == "" and _world_expedition_visible():
		shell_focus_return_valid = false
		_activate_world_expedition()
		return
	if shell_focus_index == SHELL_FOCUS_AUDIO:
		shell_focus_return_index = SHELL_FOCUS_AUDIO
		shell_focus_return_valid = true
		shell_keyboard_focus = false
		more_menu_open = false
		more_menu_keyboard_focus = false
		summon_pool_keyboard_focus = false
		summon_results_keyboard_focus = false
		audio_settings_open = true
		audio_keyboard_focus = false
		audio_focus_index = AUDIO_FOCUS_MUTE
		audio_drag_index = -1
		AudioManager.play_sfx("ui_click")
		queue_redraw()


func _nav_utility_group_rect() -> Rect2:
	# Menu and Audio retain independent hit targets inside one reference-style
	# utility dock; this changes the visual grouping without moving either action.
	return Rect2(MORE_MENU_BUTTON.position,
			Vector2(AUDIO_SETTINGS_BUTTON.end.x - MORE_MENU_BUTTON.position.x,
					maxf(MORE_MENU_BUTTON.size.y, AUDIO_SETTINGS_BUTTON.size.y)))


func _draw_world_navigation() -> void:
	# The World dock carries the riveted atlas treatment, while all hit boxes,
	# focus stops, hotkeys, Menu, and Audio actions remain shared with the shell.
	var dock := Rect2(0.0, 958.0, 1920.0, 122.0)
	draw_rect(dock, Color("060b10", 0.98))
	_nine_slice_flexible(WORLD_NAV_FRAME, Rect2(-8.0, 952.0, 1936.0, 136.0),
			160.0, 78.0, Color(1.0, 1.0, 1.0, 0.94), 54.0, 27.0)
	draw_line(Vector2(0.0, 960.0), Vector2(1920.0, 960.0), Color("9caeb3", 0.46), 1.0)
	draw_line(Vector2(0.0, 1078.0), Vector2(1920.0, 1078.0), Color("03070a", 0.9), 2.0)

	var active_index := _shell_current_navigation_index()
	for index in range(NAV_ITEMS.size()):
		var item: Dictionary = NAV_ITEMS[index]
		var rect := _nav_rect(index)
		var active := index == active_index
		var hovered := _hovered(rect)
		draw_rect(rect, Color("08121a", 0.82))
		if active:
			draw_rect(rect.grow(-9.0), Color("08616a", 0.24))
		elif hovered:
			draw_rect(rect.grow(-9.0), Color("71858d", 0.10))
		var frame_tint := Color(0.72, 1.0, 0.98, 0.98) if active else Color(1.0, 1.0, 1.0, 0.88)
		draw_texture_rect(WORLD_NAV_FRAME, rect, false, frame_tint)
		if active:
			draw_line(Vector2(rect.position.x + 34.0, rect.end.y - 8.0),
					Vector2(rect.end.x - 35.0, rect.end.y - 8.0), Color("4de0d5", 0.92), 2.0)
		var icon_tint := Color("93e9e3") if active else Color("d4dbd8", 0.92)
		draw_texture_rect(NAV_ICONS[item["icon"]],
				Rect2(rect.position.x + 19.0, rect.position.y + 17.0, 46.0, 46.0), false, icon_tint)
		var nav_name := str(item["name"])
		var subtitle := "THE ASHEN ROAD"
		match str(item.get("id", "")):
			"deck": subtitle = "FORMATION"
			"summon": subtitle = "RECRUIT"
			"shop": subtitle = "SUPPLIES"
			"inventory": subtitle = "COLLECTION"
		_text_fit(SERIF_BOLD, nav_name, Rect2(rect.position.x + 73.0,
				rect.position.y + 17.0, 132.0, 25.0), 17, 13,
				Color("f3ebd9") if active else Color("c4cece"))
		_text(SANS, subtitle, Rect2(rect.position.x + 74.0,
				rect.position.y + 45.0, 132.0, 15.0), 9,
				Color("82d8d4") if active else Color("93a1a6"))
		var key_rect := Rect2(rect.end.x - 34.0, rect.position.y + 48.0, 22.0, 19.0)
		draw_circle(key_rect.get_center(), 12.0, Color("071018", 0.92))
		draw_arc(key_rect.get_center(), 11.0, 0.0, TAU, 24,
				Color("6cd7d2", 0.68) if active else Color("9aa8ab", 0.44), 1.0, true)
		_text(SANS, str(item["key"]), key_rect, 9,
				Color("a6f5eb") if active else Color("aab5b7"), HORIZONTAL_ALIGNMENT_CENTER)
		if hovered and not active:
			draw_rect(rect.grow(-5.0), Color("b4c8ca", 0.32), false, 1.0)
		if shell_keyboard_focus and shell_focus_index == index:
			draw_rect(rect.grow(3.0), Color("8ce6e0", 0.96), false, 2.0)

	var utility_group := _nav_utility_group_rect()
	draw_rect(utility_group, Color("08121a", 0.9))
	_nine_slice_flexible(WORLD_NAV_FRAME, utility_group, 160.0, 78.0,
			Color(1.0, 1.0, 1.0, 0.9), 40.0, 22.0)
	var menu_hover := _hovered(MORE_MENU_BUTTON)
	var audio_hover := _hovered(AUDIO_SETTINGS_BUTTON)
	if menu_hover or more_menu_open:
		draw_rect(MORE_MENU_BUTTON.grow(-7.0), Color("b88c48", 0.16))
	if audio_hover or audio_settings_open:
		draw_rect(AUDIO_SETTINGS_BUTTON.grow(-7.0), Color("55c9c8", 0.15))
	var divider_x := (MORE_MENU_BUTTON.end.x + AUDIO_SETTINGS_BUTTON.position.x) * 0.5
	draw_line(Vector2(divider_x, utility_group.position.y + 10.0),
			Vector2(divider_x, utility_group.end.y - 10.0), Color("a9b8bc", 0.32), 1.0)

	var menu_center := MORE_MENU_BUTTON.get_center()
	var menu_tint := Color("efd18c") if menu_hover or more_menu_open else Color("c7d0d0")
	for line_index in range(3):
		var line_y := 993.0 + float(line_index) * 8.0
		draw_line(Vector2(menu_center.x - 14.0, line_y), Vector2(menu_center.x + 14.0, line_y),
				menu_tint, 2.2)
	_text(SANS, "MENU", Rect2(MORE_MENU_BUTTON.position.x + 4.0, 1022.0,
			MORE_MENU_BUTTON.size.x - 8.0, 17.0), 9, Color("e1e5df"), HORIZONTAL_ALIGNMENT_CENTER)
	if game.can_claim_daily():
		draw_circle(Vector2(MORE_MENU_BUTTON.end.x - 11.0, MORE_MENU_BUTTON.position.y + 10.0),
				4.0, Color("e8bd67"))

	var audio_center := AUDIO_SETTINGS_BUTTON.get_center()
	var audio_icon_center := Vector2(audio_center.x, AUDIO_SETTINGS_BUTTON.position.y + 22.0)
	var audio_color := Color("8cdee1") if audio_hover or audio_settings_open else Color("c1ced1")
	var speaker := PackedVector2Array([
		Vector2(audio_icon_center.x - 20.0, audio_icon_center.y - 5.0),
		Vector2(audio_icon_center.x - 12.0, audio_icon_center.y - 5.0),
		Vector2(audio_icon_center.x - 3.0, audio_icon_center.y - 13.0),
		Vector2(audio_icon_center.x - 3.0, audio_icon_center.y + 13.0),
		Vector2(audio_icon_center.x - 12.0, audio_icon_center.y + 5.0),
		Vector2(audio_icon_center.x - 20.0, audio_icon_center.y + 5.0),
	])
	draw_colored_polygon(speaker, audio_color)
	if AudioManager.muted:
		draw_line(audio_icon_center + Vector2(4.0, -11.0), audio_icon_center + Vector2(22.0, 11.0),
				Color("e6ad94"), 2.0)
	else:
		draw_arc(audio_icon_center + Vector2(-2.0, 0.0), 14.0, -0.82, 0.82, 16, audio_color, 2.0, true)
		draw_arc(audio_icon_center + Vector2(-2.0, 0.0), 21.0, -0.56, 0.56, 16, audio_color, 2.0, true)
	var audio_label := "MUTED" if AudioManager.muted else "AUDIO"
	_text(SANS, audio_label, Rect2(AUDIO_SETTINGS_BUTTON.position.x + 4.0,
			AUDIO_SETTINGS_BUTTON.end.y - 22.0, AUDIO_SETTINGS_BUTTON.size.x - 8.0, 16.0),
			9, Color("e6ad94") if AudioManager.muted else Color("d9e0df"), HORIZONTAL_ALIGNMENT_CENTER)
	if shell_keyboard_focus and shell_focus_index == SHELL_FOCUS_MORE:
		draw_rect(MORE_MENU_BUTTON.grow(3.0), Color("8ce6e0", 0.96), false, 2.0)
	if shell_keyboard_focus and shell_focus_index == SHELL_FOCUS_AUDIO:
		draw_rect(AUDIO_SETTINGS_BUTTON.grow(3.0), Color("8ce6e0", 0.96), false, 2.0)
	if _shell_keyboard_available():
		_text(SANS, "TAB / D-PAD NAVIGATE  ·  ENTER / A OPEN", SHELL_KEYBOARD_HINT_RECT,
				9, Color("98aab0"), HORIZONTAL_ALIGNMENT_CENTER)
	if desktop_message != "":
		_text_fit(SANS, desktop_message, Rect2(1600.0, 959.0, 270.0, 18.0),
				10, 8, Color("eee5d5"), HORIZONTAL_ALIGNMENT_CENTER)
	if more_menu_open:
		_draw_more_menu()


func _draw_desktop_navigation() -> void:
	if modal == "":
		_draw_world_navigation()
		return
	# The dock is a quiet, reusable surface. Hit targets and keyboard focus remain
	# on the same rectangles as before; only the visual language is replaced.
	var dock := Rect2(0, 958, 1920, 122)
	draw_rect(dock, Color("09141c", 0.97))
	draw_rect(Rect2(0, 958, 1920, 2), Color(TEAL, 0.18))
	draw_line(Vector2(0, 960), Vector2(1920, 960), Color("7d929c", 0.28), 1.0)
	draw_line(Vector2(0, 1079), Vector2(1920, 1079), Color("04090d", 0.68), 1.0)

	var active_index := _shell_current_navigation_index()
	var active_rect := _nav_rect(active_index)
	var slab_x := nav_slab_x if nav_slab_x >= 0.0 else active_rect.position.x
	var slab := Rect2(slab_x, active_rect.position.y, active_rect.size.x, active_rect.size.y)
	_draw_modern_surface(slab, Color("17313a", 0.96), Color(TEAL, 0.78), 18, 1)
	_draw_modern_surface(slab.grow(-4.0), Color("142831", 0.56), Color(GOLD, 0.26), 14, 1)

	for index in range(NAV_ITEMS.size()):
		var item: Dictionary = NAV_ITEMS[index]
		var rect := _nav_rect(index)
		var active := index == active_index
		var hovered := _hovered(rect)
		if not active and hovered:
			_draw_modern_surface(rect.grow(-4.0), Color("14222b", 0.84),
					Color("82949c", 0.34), 15, 1)
		var icon_tint := Color("91dce0") if active else Color("bbc8cb", 0.88)
		draw_texture_rect(NAV_ICONS[item["icon"]],
				Rect2(rect.position.x + 18.0, rect.position.y + 18.0, 44.0, 44.0), false, icon_tint)
		_text(SANS, item["name"], Rect2(rect.position.x + 72.0, rect.position.y + 26.0, 136.0, 22.0),
				14, Color("f1eadb") if active else Color("a7b4ba"))
		var key_rect := Rect2(rect.end.x - 34.0, rect.position.y + 30.0, 20.0, 18.0)
		_draw_modern_surface(key_rect, Color("0b151d", 0.70), Color("71848d", 0.26), 5, 1)
		_text(SANS, str(item["key"]), key_rect, 9, Color("8d9da2"), HORIZONTAL_ALIGNMENT_CENTER)
		if shell_keyboard_focus and shell_focus_index == index:
			_draw_modern_surface(rect.grow(4.0), Color(0, 0, 0, 0), Color(TEAL, 0.96), 20, 2)

	# Menu and Audio share a restrained utility capsule, but retain independent
	# hit rectangles, focus stops and modal ownership.
	var utility_group := _nav_utility_group_rect()
	_draw_modern_surface(utility_group, Color("111d26", 0.88), Color("71828b", 0.42), 18, 1)
	var menu_hover := _hovered(MORE_MENU_BUTTON)
	var audio_hover := _hovered(AUDIO_SETTINGS_BUTTON)
	var menu_active := more_menu_open
	var audio_active := audio_settings_open
	if menu_hover or menu_active:
		_draw_modern_surface(MORE_MENU_BUTTON.grow(-4.0), Color("1c3038", 0.92), Color(GOLD, 0.54), 13, 1)
	if audio_hover or audio_active:
		_draw_modern_surface(AUDIO_SETTINGS_BUTTON.grow(-4.0), Color("1c3038", 0.92), Color(TEAL, 0.58), 13, 1)
	var divider_x := (MORE_MENU_BUTTON.end.x + AUDIO_SETTINGS_BUTTON.position.x) * 0.5
	draw_line(Vector2(divider_x, utility_group.position.y + 10.0),
			Vector2(divider_x, utility_group.end.y - 10.0), Color("94a5ab", 0.30), 1.0)

	var menu_center_x := MORE_MENU_BUTTON.get_center().x
	for line_index in range(3):
		var line_y := 995.0 + float(line_index) * 9.0
		draw_line(Vector2(menu_center_x - 16.0, line_y), Vector2(menu_center_x + 16.0, line_y),
				Color(GOLD if menu_active or menu_hover else Color("c1ced1"), 0.94), 2.5)
	_text(SANS, "MENU", Rect2(MORE_MENU_BUTTON.position.x + 4.0, 1024,
			MORE_MENU_BUTTON.size.x - 8.0, 18.0), 10, Color("d9e0df"), HORIZONTAL_ALIGNMENT_CENTER)
	if game.can_claim_daily():
		draw_circle(Vector2(MORE_MENU_BUTTON.end.x - 10, MORE_MENU_BUTTON.position.y + 10), 4, Color("e8bd67"))

	var audio_center := AUDIO_SETTINGS_BUTTON.get_center()
	var audio_icon_center := Vector2(audio_center.x, AUDIO_SETTINGS_BUTTON.position.y + 22.0)
	var audio_color := Color("8cdee1") if audio_hover or audio_active else Color("c1ced1")
	var speaker := PackedVector2Array([
		Vector2(audio_icon_center.x - 20.0, audio_icon_center.y - 5.0),
		Vector2(audio_icon_center.x - 12.0, audio_icon_center.y - 5.0),
		Vector2(audio_icon_center.x - 3.0, audio_icon_center.y - 13.0),
		Vector2(audio_icon_center.x - 3.0, audio_icon_center.y + 13.0),
		Vector2(audio_icon_center.x - 12.0, audio_icon_center.y + 5.0),
		Vector2(audio_icon_center.x - 20.0, audio_icon_center.y + 5.0),
	])
	draw_colored_polygon(speaker, audio_color)
	if AudioManager.muted:
		draw_line(audio_icon_center + Vector2(4.0, -11.0), audio_icon_center + Vector2(22.0, 11.0),
				Color("e6ad94"), 2.0)
	else:
		draw_arc(audio_icon_center + Vector2(-2.0, 0.0), 14.0, -0.82, 0.82, 16, audio_color, 2.0, true)
		draw_arc(audio_icon_center + Vector2(-2.0, 0.0), 21.0, -0.56, 0.56, 16, audio_color, 2.0, true)
	var audio_label := "MUTED" if AudioManager.muted else "AUDIO"
	_text(SANS, audio_label,
			Rect2(AUDIO_SETTINGS_BUTTON.position.x + 4.0, AUDIO_SETTINGS_BUTTON.end.y - 22.0,
					AUDIO_SETTINGS_BUTTON.size.x - 8.0, 16.0),
			9, Color("e6ad94") if AudioManager.muted else Color("d9e0df"), HORIZONTAL_ALIGNMENT_CENTER)
	if shell_keyboard_focus and shell_focus_index == SHELL_FOCUS_MORE:
		_draw_modern_surface(MORE_MENU_BUTTON.grow(4.0), Color(0, 0, 0, 0), Color(TEAL, 0.96), 20, 2)
	if shell_keyboard_focus and shell_focus_index == SHELL_FOCUS_AUDIO:
		_draw_modern_surface(AUDIO_SETTINGS_BUTTON.grow(4.0), Color(0, 0, 0, 0), Color(TEAL, 0.96), 20, 2)
	if _shell_keyboard_available():
		_text(SANS, "TAB / D-PAD NAVIGATE  ·  ENTER / A OPEN", SHELL_KEYBOARD_HINT_RECT,
				9, Color("98aab0"), HORIZONTAL_ALIGNMENT_CENTER)
	if desktop_message != "":
		_text_fit(SANS, desktop_message, Rect2(1600, 959, 270, 18), 10, 8, INK, HORIZONTAL_ALIGNMENT_CENTER)
	if more_menu_open:
		_draw_more_menu()

func _more_menu_item_rect(index: int) -> Rect2:
	return Rect2(1355, 610.0 + float(index) * 73.0, 495, 62)

func _draw_more_menu() -> void:
	_draw_window_chrome(MORE_MENU_PANEL, "JOURNEYS & SETTINGS", MORE_MENU_CLOSE_RECT)
	_draw_escape_hint(MORE_MENU_PANEL, MORE_MENU_CLOSE_RECT)
	var daily := game.daily_variant()
	var relic_total := GAME_STATE.ARTIFACTS.size()
	var recovered: int = game.artifacts_owned.size()
	var labels := ["DAILY REWARDS", "FIELD CODEX", "ARTIFACTS", "MOTION"]
	var details := [
		("READY  ·  %d TOKENS  +  %d COINS" % [int(daily["tokens"]), int(daily["coins"])]) if game.can_claim_daily() else "CLAIMED TODAY  ·  FREE OFFER",
		"HEROES, CREATURES & BIOME RECORDS",
		"%d  /  %d RELICS RECOVERED" % [recovered, relic_total],
		"REDUCED MOTION  ·  " + ("ON" if game.reduced_motion else "OFF"),
	]
	var icons := [ICONS["shop"], NAV_ICONS["deck"], NAV_ICONS["inventory"], null]
	for index in range(labels.size()):
		var rect := _more_menu_item_rect(index)
		var hover := _hovered(rect)
		var focused := more_menu_keyboard_focus and more_menu_focus_index == index
		var row_fill := Color("15242d", 0.94) if not hover and not focused else Color("1d333b", 0.98)
		var row_border := Color("647984", 0.48) if not hover and not focused else Color(GOLD, 0.70)
		_draw_modern_surface(rect, row_fill, row_border, 13, 1)
		if focused:
			_draw_modern_surface(rect.grow(-4.0), Color(0, 0, 0, 0), Color(TEAL, 0.76), 10, 1)
		if icons[index] != null:
			draw_texture_rect(icons[index], Rect2(rect.position + Vector2(12, 12), Vector2(38, 38)), false)
		else:
			for stroke in range(3):
				var y := rect.position.y + 18.0 + float(stroke) * 12.0
				draw_line(Vector2(rect.position.x + 15.0, y), Vector2(rect.position.x + 49.0, y),
						Color(TEAL, 0.72), 1.6)
		_text(SERIF_BOLD, labels[index], Rect2(rect.position.x + 62, rect.position.y + 9, 330, 22),
				14, GOLD if hover or focused else INK)
		_text(SANS, details[index], Rect2(rect.position.x + 62, rect.position.y + 34, 390, 17),
				9, TEAL if index == 3 and game.reduced_motion else MUTED)
		if index == 3:
			var toggle := Rect2(rect.end.x - 64, rect.position.y + 16, 48, 28)
			_draw_box(toggle, Color("416052") if game.reduced_motion else Color("27383b"), Color(GOLD, 0.66))
			draw_circle(Vector2(toggle.position.x + (34.0 if game.reduced_motion else 14.0), toggle.get_center().y),
					8, GOLD if game.reduced_motion else MUTED)
		else:
			_text(SANS, "›", Rect2(rect.end.x - 38, rect.position.y + 14, 24, 25), 18, TEAL,
					HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "D-PAD / UP-DOWN SELECT  ·  ENTER / A OPEN  ·  ESC / B CLOSE",
			Rect2(MORE_MENU_PANEL.position.x + 20.0, MORE_MENU_PANEL.end.y - 32.0,
					MORE_MENU_PANEL.size.x - 40.0, 18.0), 9, MUTED, HORIZONTAL_ALIGNMENT_CENTER)

func _more_menu_click(index: int, keyboard_activation: bool = false) -> void:
	var restore_shell_focus := keyboard_activation and shell_focus_return_valid
	more_menu_keyboard_focus = false
	more_menu_focus_index = 0
	match index:
		0:
			_navigate("store")
		1:
			_navigate("codex")
		2:
			_navigate("inventory")
		3:
			more_menu_open = false
			var saved: bool = game.set_reduced_motion(not game.reduced_motion)
			desktop_message = "Settings saved." if saved else "Could not save settings."
			AudioManager.play_sfx("ui_click")
			queue_redraw()
	if restore_shell_focus:
		_shell_restore_return_focus()

func _audio_focus_rect(index: int) -> Rect2:
	match index:
		AUDIO_FOCUS_MUTE:
			return AUDIO_MUTE_BUTTON
		AUDIO_FOCUS_MUSIC:
			return AUDIO_MUSIC_FOCUS_RECT
		AUDIO_FOCUS_SFX:
			return AUDIO_SFX_FOCUS_RECT
		AUDIO_FOCUS_PREVIEW:
			return AUDIO_TEST_BUTTON
		AUDIO_FOCUS_DONE:
			return AUDIO_DONE_BUTTON
		_:
			return AUDIO_CLOSE_BUTTON


func _audio_focus_hit_rect(index: int) -> Rect2:
	match index:
		AUDIO_FOCUS_MUTE:
			return AUDIO_MUTE_BUTTON
		AUDIO_FOCUS_MUSIC:
			return AUDIO_MUSIC_HIT
		AUDIO_FOCUS_SFX:
			return AUDIO_SFX_HIT
		AUDIO_FOCUS_PREVIEW:
			return AUDIO_TEST_BUTTON
		AUDIO_FOCUS_DONE:
			return AUDIO_DONE_BUTTON
		_:
			return AUDIO_CLOSE_BUTTON


func _audio_volume_step(value: float, direction: int) -> float:
	return clampf(value + float(direction) * AUDIO_VOLUME_STEP, 0.0, 1.0)


func _audio_adjust_focused_volume(direction: int, persist: bool = true) -> void:
	if audio_focus_index == AUDIO_FOCUS_MUSIC:
		AudioManager.set_music_volume(
			_audio_volume_step(AudioManager.music_volume, direction), persist
		)
	elif audio_focus_index == AUDIO_FOCUS_SFX:
		AudioManager.set_sfx_volume(
			_audio_volume_step(AudioManager.sfx_volume, direction), persist
		)


func _draw_audio_keyboard_focus() -> void:
	if not audio_keyboard_focus:
		return
	var focus_rect := _audio_focus_rect(audio_focus_index)
	draw_rect(focus_rect.grow(4.0), Color(TEAL, 0.92), false, 1.5)


func _draw_audio_settings() -> void:
	draw_rect(Rect2(0, 0, 1920, 1080), Color(0.005, 0.01, 0.015, 0.48))
	_draw_window_chrome(AUDIO_SETTINGS_PANEL, "AUDIO SETTINGS", AUDIO_CLOSE_BUTTON, false)
	_draw_escape_hint(AUDIO_SETTINGS_PANEL, AUDIO_CLOSE_BUTTON)
	draw_line(Vector2(1340, 575), Vector2(1830, 575), Color(GOLD, 0.35), 1.0)
	var mute_label := "SOUND OFF  ·  CLICK TO UNMUTE" if AudioManager.muted else "SOUND ON  ·  CLICK TO MUTE"
	_draw_button(AUDIO_MUTE_BUTTON, mute_label, not AudioManager.muted)
	_draw_audio_slider("MUSIC", AUDIO_MUSIC_TRACK, AudioManager.music_volume, AUDIO_MUSIC_HIT)
	_draw_audio_slider("SOUND EFFECTS", AUDIO_SFX_TRACK, AudioManager.sfx_volume, AUDIO_SFX_HIT)
	_draw_button(AUDIO_TEST_BUTTON, "PREVIEW A SOUND", false)
	_draw_button(AUDIO_DONE_BUTTON, "DONE", true)
	_draw_audio_keyboard_focus()
	_text(SANS, "TAB / D-PAD FOCUS  ·  LEFT/RIGHT ADJUST  ·  ENTER / A SELECT  ·  ESC / B CLOSE",
			Rect2(AUDIO_SETTINGS_PANEL.position.x + 20.0, AUDIO_SETTINGS_PANEL.end.y - 26.0,
					AUDIO_SETTINGS_PANEL.size.x - 40.0, 14.0), 8, MUTED, HORIZONTAL_ALIGNMENT_CENTER)

func _draw_audio_slider(label: String, track: Rect2, value: float, hit_rect: Rect2) -> void:
	if _hovered(hit_rect):
		draw_rect(hit_rect.grow(-3.0), Color(TEAL, 0.08))
		draw_rect(hit_rect.grow(-3.0), Color(TEAL, 0.55), false, 1.0)
	_text(SANS, label, Rect2(1345, track.position.y - 15, 102, 24), 11, MUTED)
	_text(SANS, "%d%%" % roundi(value * 100.0),
			Rect2(1792, track.position.y - 15, 52, 24), 11, GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	draw_rect(track, Color("26383c"))
	var filled_width := track.size.x * clampf(value, 0.0, 1.0)
	if filled_width > 0.0:
		draw_rect(Rect2(track.position, Vector2(filled_width, track.size.y)), TEAL)
	var knob_x := track.position.x + filled_width
	draw_circle(Vector2(knob_x, track.get_center().y), 9.0, INK)
	draw_circle(Vector2(knob_x, track.get_center().y), 9.0, GOLD, false, 1.5)

func _audio_set_volume_at_pointer(index: int, pos: Vector2, persist: bool = true) -> void:
	if index == AUDIO_FOCUS_MUSIC:
		var music_amount := (pos.x - AUDIO_MUSIC_TRACK.position.x) / AUDIO_MUSIC_TRACK.size.x
		AudioManager.set_music_volume(music_amount, persist)
	elif index == AUDIO_FOCUS_SFX:
		var sfx_amount := (pos.x - AUDIO_SFX_TRACK.position.x) / AUDIO_SFX_TRACK.size.x
		AudioManager.set_sfx_volume(sfx_amount, persist)


func _audio_settings_click(pos: Vector2) -> void:
	audio_keyboard_focus = false
	audio_drag_index = -1
	if AUDIO_CLOSE_BUTTON.has_point(pos) or AUDIO_DONE_BUTTON.has_point(pos):
		audio_settings_open = false
		AudioManager.play_sfx("ui_click")
	elif AUDIO_MUTE_BUTTON.has_point(pos):
		AudioManager.set_muted(not AudioManager.muted)
		AudioManager.play_sfx("ui_click")
	elif AUDIO_MUSIC_HIT.has_point(pos):
		_audio_set_volume_at_pointer(AUDIO_FOCUS_MUSIC, pos)
		AudioManager.play_sfx("ui_click")
	elif AUDIO_SFX_HIT.has_point(pos):
		_audio_set_volume_at_pointer(AUDIO_FOCUS_SFX, pos)
		AudioManager.play_sfx("ui_click")
	elif AUDIO_TEST_BUTTON.has_point(pos):
		AudioManager.play_sfx("card_select")
	elif AUDIO_SETTINGS_PANEL.has_point(pos):
		return
	else:
		audio_settings_open = false

func _world_panel_rect(page: int) -> Rect2:
	var scroll := world_offset / 720.0 * WORLD_VIEW.size.x
	if page == 0:
		return Rect2(WORLD_VIEW.position - Vector2(scroll, 0), WORLD_VIEW.size)
	return Rect2(WORLD_VIEW.position + Vector2(WORLD_VIEW.size.x - WORLD_OVERLAP - scroll, 0), Vector2(WORLD_VIEW.size.x + WORLD_OVERLAP, WORLD_VIEW.size.y))

func _world_marker_position(place: Dictionary) -> Vector2:
	var local: Vector2 = place["pos"]
	var panel := _world_panel_rect(int(place["page"]))
	return panel.position + Vector2(local.x / 1138.0 * panel.size.x, local.y)


func _world_marker_contains_point(center: Vector2, point: Vector2) -> bool:
	return point.distance_to(center) < 80.0 \
			or Rect2(center.x - 114.0, center.y + 55.0, 228.0, 60.0).has_point(point)


func _world_marker_pointer_hovered(center: Vector2) -> bool:
	var pointer := get_local_mouse_position()
	return _world_marker_contains_point(center, pointer) and _is_interactive(pointer)


func _world_page_index() -> int:
	return 0 if world_offset < 360.0 else 1

func _world_visible_places() -> Array:
	# Destination medallions are the visible page's destination list.
	var page_idx := _world_page_index()
	var out: Array = []
	for place in WORLD_PLACES:
		if int(place["page"]) == page_idx:
			out.append(place)
	return out

func _world_atmosphere_state(time_value: float = -1.0, page_offset_value: float = -1.0) -> Vector3:
	var t := _ambience_time() if time_value < 0.0 else maxf(0.0, time_value)
	if game.reduced_motion:
		t = 0.0
	var page_offset := world_offset if page_offset_value < 0.0 else page_offset_value
	var pan := clampf(page_offset / 720.0, 0.0, 1.0)
	# This authored GDScript motion is the primary atmosphere, not a fallback
	# placeholder. It remains available on machines without the optional native
	# extension and is deliberately wide enough to read over the painted sky.
	var cloud := 52.0 * sin(t * 0.20) + 23.0 * sin(t * 0.071 + 0.8) + 18.0 * (pan - 0.5)
	var rays := 31.0 * sin(t * 0.12 + 1.4) + 12.0 * (pan - 0.5)
	var light := 0.58 + 0.17 * sin(t * 0.52) + 0.07 * sin(t * 1.31 + 0.6)
	if native_atmosphere != null:
		var native_sample: Vector3 = native_atmosphere.sample(t, page_offset, game.reduced_motion)
		cloud += native_sample.x * 0.35
		rays += native_sample.y * 0.45
		light = lerpf(light, native_sample.z, 0.28)
	return Vector3(cloud, rays, clampf(light, 0.35, 0.95))

func _world_lantern_intensity(index: int, time_value: float = -1.0) -> float:
	var t := _ambience_time() if time_value < 0.0 else maxf(0.0, time_value)
	if game.reduced_motion:
		return 0.74
	var pulse := 0.66 + 0.20 * sin(t * (0.93 + float(index % 3) * 0.12) + float(index) * 1.37)
	pulse += 0.12 * sin(t * (5.8 + float(index % 4) * 0.7) + float(index) * 2.19)
	var blackout := fposmod(t * (0.13 + float(index % 3) * 0.018) + float(index) * 0.31, 8.6)
	if blackout < 0.16 and index % 3 == 0:
		pulse = 0.025
	elif blackout > 7.98 and index % 4 == 1:
		pulse = 0.08
	if native_atmosphere != null:
		pulse = lerpf(pulse, float(native_atmosphere.sample_lantern(index, t, false)), 0.18)
	return clampf(pulse, 0.025, 1.0)

func _world_water_glint_state(page: int, index: int) -> Vector3:
	if game.reduced_motion:
		return Vector3(0.0, 0.0, 0.12)
	var t := _ambience_time()
	var phase := t * 0.54 + float(page * 10 + index) * 0.83
	var dx := 10.0 * sin(phase * 0.48) + 2.5 * sin(phase * 0.9)
	var dy := 2.2 * sin(phase * 0.34 + 0.8)
	var opacity := 0.13 + 0.10 * (0.5 + 0.5 * sin(phase * 1.25))
	if native_atmosphere != null:
		var native_glint: Vector3 = native_atmosphere.sample_water_glint(page * 10 + index, t, false)
		dx += native_glint.x * 0.6
		dy += native_glint.y * 0.6
		opacity = lerpf(opacity, native_glint.z, 0.22)
	return Vector3(dx, dy, opacity)

func _world_ember_state(index: int) -> Vector3:
	if game.reduced_motion:
		return Vector3.ZERO
	var t := _ambience_time()
	var phase := fposmod(t * 0.042 + float(index) * 0.173, 1.0)
	var x := 0.08 + fposmod(float(index) * 0.153 + sin(t * 0.27 + float(index)) * 0.015, 0.84)
	var y := 0.91 - phase * 0.24
	var alpha := 0.38 * sin(phase * PI)
	if native_atmosphere != null:
		var native_ember: Vector3 = native_atmosphere.sample_ember(index, t, false)
		alpha = maxf(alpha, native_ember.z * 0.5)
	return Vector3(x + sin(t * 0.4 + index) * 0.006, y, alpha)

func _draw_world_wind() -> void:
	if game.reduced_motion:
		return
	var texture_width := float(OPENING_WIND.get_width())
	var t := _ambience_time()
	for layer in range(2):
		var phase := fposmod(t * (34.0 + float(layer) * 19.0), texture_width)
		var y := WORLD_VIEW.position.y + 74.0 + float(layer) * 326.0
		var tint := Color(0.86, 0.94, 0.97, 0.17 if layer == 0 else 0.11)
		for tile in range(2):
			var x := WORLD_VIEW.position.x - phase + float(tile) * texture_width
			_draw_texture_clipped(OPENING_WIND, Rect2(x, y, texture_width, 340.0), WORLD_VIEW, tint)

func _world_route_curve(start: Vector2, finish: Vector2, bend: float) -> PackedVector2Array:
	var direction := finish - start
	var normal := Vector2(-direction.y, direction.x).normalized()
	var control := (start + finish) * 0.5 + normal * bend
	var points := PackedVector2Array()
	for segment in range(33):
		var t := float(segment) / 32.0
		var inverse_t := 1.0 - t
		points.append(start * inverse_t * inverse_t + control * 2.0 * inverse_t * t + finish * t * t)
	return points

func _draw_world_routes() -> void:
	var pulse := 1.0
	if not game.reduced_motion:
		pulse = 0.90 + 0.10 * sin(_atmos_t * 1.15)
	for page in range(WORLD_ROUTE_LINKS.size()):
		var marker_positions: Dictionary = {}
		for place in WORLD_PLACES:
			if int(place["page"]) == page:
				marker_positions[str(place["id"])] = _world_marker_position(place)
		for link_value in WORLD_ROUTE_LINKS[page]:
			var link: Dictionary = link_value
			var from_id := str(link["from"])
			var to_id := str(link["to"])
			if not marker_positions.has(from_id) or not marker_positions.has(to_id):
				continue
			var points := _world_route_curve(
					marker_positions[from_id], marker_positions[to_id], float(link["bend"]))
			# Keep the route readable over the painting without making the map
			# look like a glowing wireframe.
			draw_polyline(points, Color(0.94, 0.53, 0.22, 0.10 * pulse), 7.0, true)
			draw_polyline(points, Color(1.0, 0.70, 0.39, 0.44 * pulse), 2.4, true)
			draw_polyline(points, Color(1.0, 0.88, 0.68, 0.68 * pulse), 1.0, true)

func _draw_world_page_controls() -> void:
	# Ornate map tabs remain exactly inside the established click rectangles.
	var page := _world_page_index()
	var group := Rect2(WORLD_PAGE_BACK.position,
			Vector2(WORLD_PAGE_NEXT.end.x - WORLD_PAGE_BACK.position.x, WORLD_PAGE_BACK.size.y))
	draw_rect(group.grow(3.0), Color("060c11", 0.9))
	draw_rect(group.grow(3.0), Color("8b9ba0", 0.38), false, 1.0)
	var segment_rects: Array[Rect2] = [WORLD_PAGE_BACK, WORLD_PAGE_NEXT]
	var labels := ["WILDS", "SETTLEMENT"]
	for index in range(segment_rects.size()):
		var hit_rect: Rect2 = segment_rects[index]
		var selected := index == page
		var hovered := _hovered(hit_rect)
		var visual_rect := hit_rect.grow(-3.0)
		var button_texture: Texture2D = BUTTON_PRIMARY_ORNATE if selected else BUTTON_SECONDARY_ORNATE
		var button_tint := Color(1.0, 1.0, 1.0, 0.98 if selected else 0.80)
		if hovered and not selected:
			button_tint = Color(0.90, 1.0, 1.0, 0.98)
		_nine_slice_flexible(button_texture, visual_rect, 34.0, 14.0, button_tint)
		if selected:
			draw_rect(visual_rect.grow(-14.0), Color("14676b", 0.22))
			# A restrained teal rule balances the gold pressed-frame art.
			draw_line(Vector2(visual_rect.position.x + 42.0, visual_rect.end.y - 8.0),
					Vector2(visual_rect.end.x - 42.0, visual_rect.end.y - 8.0), Color("59d4cf", 0.84), 1.5)
		_text(SERIF_BOLD, labels[index], Rect2(hit_rect.position.x + 8.0,
				hit_rect.position.y + 18.0, hit_rect.size.x - 16.0, 24.0),
				14, Color("f2e9d7") if selected else Color("c8d0ce"), HORIZONTAL_ALIGNMENT_CENTER)
	var divider_x := (WORLD_PAGE_BACK.end.x + WORLD_PAGE_NEXT.position.x) * 0.5
	draw_line(Vector2(divider_x, group.position.y + 13.0),
			Vector2(divider_x, group.end.y - 13.0), Color("9caeb1", 0.32), 1.0)


func _draw_world_page_indicator() -> void:
	# Keep page context attached to its selector instead of duplicating it in a
	# second floating card near the center of the map.
	var group_width := WORLD_PAGE_NEXT.end.x - WORLD_PAGE_BACK.position.x
	var rect := Rect2(WORLD_PAGE_BACK.position.x, WORLD_PAGE_BACK.end.y + 5.0, group_width, 25.0)
	var destination_count := _world_visible_places().size()
	_text(SANS, "%d DESTINATIONS  ·  %d / 2  ·  DRAG TO PAN" % [destination_count, _world_page_index() + 1],
			rect, 10, Color("d4dddc"), HORIZONTAL_ALIGNMENT_CENTER)

func _draw_desktop_world() -> void:
	var atlas_texture: Texture2D = null
	if world_atlas_viewport != null:
		atlas_texture = world_atlas_viewport.get_texture()
	if atlas_texture != null:
		draw_texture_rect(atlas_texture, WORLD_VIEW, false)
	else:
		# Loading fallback only; the normal desktop World presentation uses the
		# generated 3D relief scene, not these 2D source plates.
		_draw_world_segment(WORLD_WILDS, 0)
		_draw_world_segment(WORLD_SETTLEMENT, 1)
		_draw_world_lanterns()
		_draw_water_glints()
	_draw_world_routes()
	for place in WORLD_PLACES:
		var p: Vector2 = _world_marker_position(place)
		if p.x < WORLD_VIEW.position.x + 110 or p.x > WORLD_VIEW.end.x - 110:
			continue
		_draw_world_marker(place, p)
	_draw_world_page_controls()
	_draw_world_page_indicator()
	_draw_world_expedition_card()

func _world_source_rect(texture: Texture2D, panel: Rect2) -> Rect2:
	var texture_size := texture.get_size()
	var aspect := panel.size.x / panel.size.y
	var source_size := Vector2(minf(texture_size.x, texture_size.y * aspect), minf(texture_size.y, texture_size.x / aspect))
	return Rect2((texture_size - source_size) / 2.0, source_size)

func _world_art_position(texture: Texture2D, page: int, pixel: Vector2) -> Vector2:
	var panel := _world_panel_rect(page)
	var source := _world_source_rect(texture, panel)
	return panel.position + (pixel - source.position) / source.size * panel.size

func _draw_world_segment(texture: Texture2D, page: int) -> void:
	var panel := _world_panel_rect(page)
	var visible := panel.intersection(WORLD_VIEW)
	if visible.size.x <= 0.0 or visible.size.y <= 0.0:
		return
	var source := _world_source_rect(texture, panel)
	var relative := (visible.position - panel.position) / panel.size
	var visible_source := Rect2(source.position + relative * source.size, visible.size / panel.size * source.size)
	# bg_pan (wipe-only) keeps the world art travelling with the transition.
	if absf(bg_pan) > 0.01:
		draw_set_transform(Vector2(bg_pan, 0))
	draw_texture_rect_region(texture, visible, visible_source)
	if absf(bg_pan) > 0.01:
		draw_set_transform(Vector2(_transition_content_offset(), 0))

func _draw_water_glints() -> void:
	for page in range(2):
		var texture: Texture2D = WORLD_WILDS if page == 0 else WORLD_SETTLEMENT
		var panel := _world_panel_rect(page)
		for i in range(WATER_GLINTS[page].size()):
			var wave := _world_water_glint_state(page, i)
			var center := _world_art_position(texture, page, WATER_GLINTS[page][i]) + Vector2(wave.x, wave.y)
			var glint := Rect2(center - Vector2(24, 2), Vector2(48, 4))
			var visible := glint.intersection(WORLD_VIEW).intersection(panel)
			if visible.size.x <= 0.0 or visible.size.y <= 0.0:
				continue
			var mask_pos := (visible.position - glint.position) / glint.size * WORLD_LIGHT.get_size()
			var mask_size := visible.size / glint.size * WORLD_LIGHT.get_size()
			draw_texture_rect_region(WORLD_LIGHT, visible, Rect2(mask_pos, mask_size), Color(0.70, 0.85, 1.0, wave.z))

func _draw_world_lanterns() -> void:
	for i in range(WORLD_LANTERNS.size()):
		var lamp: Dictionary = WORLD_LANTERNS[i]
		var page: int = int(lamp["page"])
		var texture: Texture2D = WORLD_WILDS if page == 0 else WORLD_SETTLEMENT
		var intensity := _world_lantern_intensity(i)
		var center := _world_art_position(texture, page, lamp["point"])
		var radius: float = float(lamp["radius"])
		var panel := _world_panel_rect(page)
		var outer := Rect2(center - Vector2.ONE * radius * 1.65, Vector2.ONE * radius * 3.3)
		var inner := Rect2(center - Vector2.ONE * radius, Vector2.ONE * radius * 2.0)
		var pass_rects: Array[Rect2] = [outer, inner]
		for pass_index in range(pass_rects.size()):
			var pass_rect: Rect2 = pass_rects[pass_index]
			var visible: Rect2 = pass_rect.intersection(WORLD_VIEW).intersection(panel)
			if visible.size.x <= 0.0 or visible.size.y <= 0.0:
				continue
			var source_scale: Vector2 = Vector2(WORLD_LIGHT.get_size()) / pass_rect.size
			var source_pos: Vector2 = (visible.position - pass_rect.position) * source_scale
			var source_size: Vector2 = visible.size * source_scale
			var warm := Color(1.0, 0.61, 0.28, 0.18 * intensity) if pass_rect == outer \
					else Color(1.0, 0.72, 0.38, 0.39 * intensity)
			draw_texture_rect_region(WORLD_LIGHT, visible, Rect2(source_pos, source_size), warm)
		if intensity < 0.10:
			var dim_rect := Rect2(center - Vector2.ONE * radius * 0.48, Vector2.ONE * radius * 0.96)
			var visible_dim := dim_rect.intersection(WORLD_VIEW).intersection(panel)
			if visible_dim.size.x > 0.0 and visible_dim.size.y > 0.0:
				var dim_pos := (visible_dim.position - dim_rect.position) / dim_rect.size * WORLD_LIGHT.get_size()
				var dim_size := visible_dim.size / dim_rect.size * WORLD_LIGHT.get_size()
				draw_texture_rect_region(WORLD_LIGHT, visible_dim, Rect2(dim_pos, dim_size), Color(0.025, 0.036, 0.04, 0.6))

func _draw_world_embers() -> void:
	if game.reduced_motion:
		return
	for i in range(16):
		var ember := _world_ember_state(i)
		if ember.z <= 0.0:
			continue
		var center := WORLD_VIEW.position + Vector2(ember.x * WORLD_VIEW.size.x - world_offset / 720.0 * WORLD_VIEW.size.x, ember.y * WORLD_VIEW.size.y)
		var radius := 3.0 + float(i % 3)
		var sprite := Rect2(center - Vector2.ONE * radius * 2.0, Vector2.ONE * radius * 4.0)
		var visible := sprite.intersection(WORLD_VIEW)
		if visible.size.x <= 0.0 or visible.size.y <= 0.0:
			continue
		var source_pos := (visible.position - sprite.position) / sprite.size * WORLD_LIGHT.get_size()
		var source_size := visible.size / sprite.size * WORLD_LIGHT.get_size()
		draw_texture_rect_region(WORLD_LIGHT, visible, Rect2(source_pos, source_size), Color(1.0, 0.59, 0.29, ember.z))

func _world_destination_is_live(destination: String) -> bool:
	return not WORLD_UNAVAILABLE_DESTINATIONS.has(destination)


func _world_expedition_visible() -> bool:
	return _world_page_index() == 0


func _world_next_expedition() -> Dictionary:
	var index := game.campaign_next_stage()
	if index < 0 or index >= GAME_STATE.STAGES.size():
		return {}
	var stage: Dictionary = GAME_STATE.STAGES[index]
	var biome_index := int(index / GAME_STATE.CAMPAIGN_NODES_PER_BIOME)
	if biome_index < 0 or biome_index >= GAME_STATE.CAMPAIGN_BIOMES.size():
		return {}
	var route_slot := index % GAME_STATE.CAMPAIGN_NODES_PER_BIOME
	return {
		"index": index,
		"stage": stage,
		"biome": GAME_STATE.CAMPAIGN_BIOMES[biome_index],
		"route": GAME_STATE.CAMPAIGN_ROUTE_LABELS[route_slot],
	}


func _world_expedition_destination() -> String:
	return "deck" if not game.deck_ready() else "campaign"


func _activate_world_expedition() -> void:
	if modal != "" or not _world_expedition_visible():
		return
	var destination := _world_expedition_destination()
	if shell_keyboard_focus:
		shell_focus_index = _shell_navigation_index_for(destination)
	_navigate(destination)


func _draw_world_framed_panel(rect: Rect2, accent: Color = GOLD) -> void:
	draw_rect(Rect2(rect.position + Vector2(4.0, 7.0), rect.size), Color("020509", 0.82))
	draw_rect(rect, Color("071018", 0.96))
	_nine_slice_flexible(TEX_ORNATE_PANEL, rect, 112.0, 78.0,
			Color(1.0, 1.0, 1.0, 0.96), 34.0, 32.0)
	draw_rect(rect.grow(-8.0), Color("050b10", 0.22), false, 1.0)
	draw_line(Vector2(rect.position.x + 14.0, rect.position.y + 7.0),
			Vector2(rect.end.x - 14.0, rect.position.y + 7.0), Color(accent, 0.62), 1.0)
	for corner in [
		Vector2(rect.position.x + 17.0, rect.position.y + 17.0),
		Vector2(rect.end.x - 17.0, rect.position.y + 17.0),
		Vector2(rect.position.x + 17.0, rect.end.y - 17.0),
		Vector2(rect.end.x - 17.0, rect.end.y - 17.0),
	]:
		draw_circle(corner, 3.0, Color("101820", 0.96))
		draw_circle(corner, 1.35, Color(accent, 0.75))


func _draw_world_expedition_button(rect: Rect2, label: String) -> void:
	var hovered := _hovered(rect)
	var pressed: bool = hovered and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	var visual_rect := rect
	if pressed:
		visual_rect.position.y += 1.5
	_nine_slice_flexible(BUTTON_PRIMARY_ORNATE, visual_rect, 38.0, 14.0,
			Color(1.0, 1.0, 1.0, 1.0 if hovered else 0.94))
	if hovered:
		draw_rect(visual_rect.grow(-13.0), Color("4ed3c9", 0.11))
	var label_rect := Rect2(rect.position.x + 15.0, rect.position.y + 13.0,
			rect.size.x - 100.0, rect.size.y - 22.0)
	_text_fit(SERIF_BOLD, label, label_rect, 15, 10,
			Color("fff1cf") if hovered else Color("f2e4c4"), HORIZONTAL_ALIGNMENT_CENTER)
	_text(SERIF_BOLD, "›", Rect2(rect.end.x - 49.0, rect.position.y + 11.0, 25.0, 28.0),
			23, Color("f3d58f"), HORIZONTAL_ALIGNMENT_CENTER)


func _draw_world_expedition_card() -> void:
	if not _world_expedition_visible():
		return
	var panel := WORLD_EXPEDITION_PANEL
	var info := _world_next_expedition()
	var has_frontier := not info.is_empty()
	var accent := GOLD
	if has_frontier:
		var stage_biome: Dictionary = info["biome"]
		accent = Color(str(stage_biome.get("tint", "d9b978")))
	_draw_world_framed_panel(panel, accent)
	draw_rect(Rect2(panel.position + Vector2(4.0, 23.0), Vector2(3.0, panel.size.y - 46.0)),
			Color(accent, 0.82))
	var briefing_plate := Rect2(panel.position.x + 13.0, panel.position.y + 12.0, 261.0, 37.0)
	_nine_slice_flexible(BUTTON_SECONDARY_ORNATE, briefing_plate, 32.0, 12.0,
			Color(0.94, 1.0, 1.0, 0.88), 24.0, 11.0)
	draw_texture_rect(ICONS["campaign"], Rect2(panel.position + Vector2(22.0, 18.0),
			Vector2(30.0, 30.0)), false, Color(accent, 0.96))
	_text(SANS, "FIELD BRIEFING", Rect2(panel.position.x + 62.0, panel.position.y + 20.0,
			210.0, 18.0), 11, Color("d2d9d4"))
	var badge := Rect2(panel.end.x - 111.0, panel.position.y + 17.0, 88.0, 25.0)
	_nine_slice_flexible(BUTTON_SECONDARY_ORNATE, badge, 26.0, 10.0,
			Color(1.0, 0.94, 0.78, 0.88), 18.0, 8.0)
	var next_index := int(info.get("index", -1))
	var progress_label := "%02d / %02d" % [mini(next_index + 1, GAME_STATE.STAGES.size()), GAME_STATE.STAGES.size()]
	if not has_frontier:
		progress_label = "%02d / %02d" % [clampi(game.completed, 0, GAME_STATE.STAGES.size()), GAME_STATE.STAGES.size()]
	_text(SANS, progress_label, Rect2(badge.position.x + 3.0, badge.position.y + 5.0,
			badge.size.x - 6.0, 15.0), 10, Color("e4d7b4"), HORIZONTAL_ALIGNMENT_CENTER)

	var stage: Dictionary = info.get("stage", {})
	var biome: Dictionary = info.get("biome", {})
	var stage_name := str(stage.get("name", "The road ahead")) if has_frontier else "ALL ROADS EXPLORED"
	_text_fit(SERIF_BOLD, stage_name, Rect2(panel.position.x + 24.0, panel.position.y + 61.0,
			panel.size.x - 48.0, 34.0), 24, 17, Color("f0e8d9"))
	var biome_name := str(biome.get("name", "The Ashen Road"))
	var route_name := str(info.get("route", "FRONTIER")) if has_frontier else "FRONTIER COMPLETE"
	_text_fit(SANS, "%s  ·  %s" % [biome_name.to_upper(), route_name],
			Rect2(panel.position.x + 25.0, panel.position.y + 99.0, panel.size.x - 50.0, 18.0),
			10, 8, accent)
	var subtitle := str(stage.get("subtitle", "Every road beyond this point has been cleared."))
	_text_wrap(SANS, subtitle, Rect2(panel.position.x + 25.0, panel.position.y + 127.0,
			panel.size.x - 50.0, 42.0), 12, Color("c1cbca"), 2)
	draw_line(Vector2(panel.position.x + 24.0, panel.position.y + 181.0),
			Vector2(panel.end.x - 24.0, panel.position.y + 181.0), Color("91a4a9", 0.22), 1.0)

	var kind := str(stage.get("kind", "route")) if has_frontier else "complete"
	var kind_label := "BATTLE"
	match kind:
		"elite": kind_label = "ELITE"
		"boss": kind_label = "GUARDIAN"
		"event": kind_label = "CHOICE"
		"rest": kind_label = "REST STOP"
		"treasure": kind_label = "CACHE"
		"complete": kind_label = "CLEARED"
	var kind_chip := Rect2(panel.position.x + 24.0, panel.position.y + 194.0, 128.0, 25.0)
	_draw_modern_surface(kind_chip, Color(accent, 0.12), Color(accent, 0.44), 8, 1)
	_text(SANS, kind_label, Rect2(kind_chip.position.x + 3.0, kind_chip.position.y + 5.0,
			kind_chip.size.x - 6.0, 15.0), 9, Color("eadfca"), HORIZONTAL_ALIGNMENT_CENTER)
	if has_frontier and game.campaign_stage_is_battle(next_index):
		var bounty := game.campaign_battle_first_clear_reward(next_index, 1)
		_text(SANS, "FIRST CLEAR  ·  %d+ COINS" % bounty,
				Rect2(panel.position.x + 166.0, panel.position.y + 197.0, panel.size.x - 190.0, 20.0),
				10, Color("efd18c"))
	else:
		_text(SANS, "ROUTE REWARD SHOWN BEFORE ENTRY" if has_frontier else "RETURN TO REVIEW THE MAP",
				Rect2(panel.position.x + 166.0, panel.position.y + 197.0, panel.size.x - 190.0, 20.0),
				9, Color("b2c0c0"))

	var ready := game.deck_ready()
	var formation_text := "%d / 8 UNITS  ·  FORMATION READY" % mini(game.selected.size(), 8)
	if not ready:
		formation_text = "%d / 8 UNITS  ·  COMPLETE YOUR DECK" % mini(game.selected.size(), 8)
	var status_color := Color("9ad8b3") if ready else Color("edc27d")
	draw_circle(Vector2(panel.position.x + 32.0, panel.position.y + 239.0), 5.0, status_color)
	_text_fit(SANS, formation_text, Rect2(panel.position.x + 45.0, panel.position.y + 230.0,
			panel.size.x - 69.0, 20.0), 11, 9, status_color)

	var completed_nodes := clampi(game.completed, 0, GAME_STATE.STAGES.size())
	var progress_text := "ROAD PROGRESS  ·  %d / %d NODES" % [completed_nodes, GAME_STATE.STAGES.size()]
	_text(SANS, progress_text, Rect2(panel.position.x + 25.0, panel.position.y + 267.0,
			panel.size.x - 50.0, 15.0), 9, Color("a7b7ba"))
	var track := Rect2(panel.position.x + 25.0, panel.position.y + 286.0, panel.size.x - 50.0, 4.0)
	draw_rect(track, Color("04090e", 0.92))
	if completed_nodes > 0:
		draw_rect(Rect2(track.position, Vector2(track.size.x * float(completed_nodes) /
				float(maxi(1, GAME_STATE.STAGES.size())), track.size.y)), Color(accent, 0.88))
	draw_rect(track, Color("83969b", 0.32), false, 1.0)

	var action_label := "PLAN EXPEDITION" if ready else "BUILD YOUR FORMATION"
	if not has_frontier:
		action_label = "REVIEW CAMPAIGN MAP"
	_draw_world_expedition_button(WORLD_EXPEDITION_BUTTON, action_label)
	if shell_keyboard_focus and shell_focus_index == SHELL_FOCUS_WORLD:
		draw_rect(WORLD_EXPEDITION_BUTTON.grow(4.0), Color("6de5d8", 0.96), false, 2.0)
	var enter_hint := Rect2(WORLD_EXPEDITION_BUTTON.end.x - 81.0,
			WORLD_EXPEDITION_BUTTON.position.y + 17.0, 25.0, 18.0)
	draw_rect(enter_hint, Color("071017", 0.74))
	draw_rect(enter_hint, Color("dfc17d", 0.62), false, 1.0)
	_text(SANS, "↵", enter_hint, 11, Color("f0dfb7"), HORIZONTAL_ALIGNMENT_CENTER)


func _world_medallion_points(center: Vector2, radius: float, rotation: float = -PI * 0.5) -> PackedVector2Array:
	var points := PackedVector2Array()
	for side in range(8):
		var angle := rotation + TAU * float(side) / 8.0
		points.append(center + Vector2(cos(angle), sin(angle)) * radius)
	return points


func _draw_world_marker(place: Dictionary, p: Vector2) -> void:
	var destination := str(place.get("id", ""))
	var featured: bool = destination == "campaign"
	var available := _world_destination_is_live(destination)
	var radius := 68.0 if featured else 58.0
	var hovered := _world_marker_pointer_hovered(p)
	var accent := Color("79d8d2") if featured else Color("d7bd80")
	if not available:
		accent = Color("95a0a1")
	if hovered:
		var pulse := 0.62 if game.reduced_motion else 0.50 + 0.20 * sin(_atmos_t * 2.0)
		var halo := radius + 42.0
		draw_texture_rect(WORLD_LIGHT,
				Rect2(p - Vector2.ONE * halo, Vector2.ONE * halo * 2.0), false,
				Color(accent, 0.12 + 0.07 * pulse))
		draw_circle(p, radius + 12.0, Color(accent, 0.08 + 0.07 * pulse))
		var orbit_start := 0.0 if game.reduced_motion else fposmod(_atmos_t * 0.56, TAU)
		draw_arc(p, radius + 17.0, orbit_start, orbit_start + PI * 0.78, 48,
				Color(accent, 0.70), 1.7, true)

	# A beveled octagonal brooch reads as a physical wayfinding marker on the
	# atlas; only the Campaign sigil carries the brighter active teal edge.
	var outer_points := _world_medallion_points(p + Vector2(0.0, 7.0), radius + 13.0)
	var outer_closed := outer_points.duplicate()
	outer_closed.append(outer_points[0])
	draw_colored_polygon(outer_points, Color("03070a", 0.82))
	var metal_points := _world_medallion_points(p, radius + 8.0)
	var metal_closed := metal_points.duplicate()
	metal_closed.append(metal_points[0])
	draw_colored_polygon(metal_points, Color("38464a", 0.98))
	draw_polyline(metal_closed, Color("c5b78d", 0.68) if featured else Color("a9b3b0", 0.62), 2.2, true)
	var face_points := _world_medallion_points(p, radius + 1.0)
	var face_closed := face_points.duplicate()
	face_closed.append(face_points[0])
	draw_colored_polygon(face_points, Color("09131a", 0.98))
	draw_polyline(face_closed, Color(accent, 0.78 if featured else 0.42), 1.6, true)
	draw_circle(p, radius - 9.0, Color("15242a", 0.98))
	draw_arc(p, radius - 11.0, 0.0, TAU, 64, Color("9ca9a5", 0.34), 1.0, true)
	if featured:
		draw_arc(p, radius - 2.0, 0.0, TAU, 72, Color(GOLD, 0.76), 1.8, true)
		if not game.reduced_motion:
			draw_arc(p, radius + 3.0, _atmos_t * 0.16, _atmos_t * 0.16 + PI * 0.66,
					48, Color(TEAL, 0.66), 1.2, true)
	for screw_index in range(4):
		var screw_angle := -PI * 0.25 + float(screw_index) * PI * 0.5
		var screw := p + Vector2(cos(screw_angle), sin(screw_angle)) * (radius + 3.0)
		draw_circle(screw, 2.6, Color("0a1115", 0.96))
		draw_circle(screw, 1.2, Color("d2c49b", 0.78) if featured else Color("aeb9b7", 0.64))

	var icon_size := 62.0 if featured else 54.0
	var icon_tint := Color("a8eee8") if featured else Color("e1e1d8")
	if not available:
		icon_tint = Color("89999b")
	draw_texture_rect(ICONS[destination],
			Rect2(p - Vector2.ONE * icon_size * 0.5, Vector2.ONE * icon_size), false, icon_tint)

	var label_height := 46.0 if not available else 38.0
	var label_rect := Rect2(p.x - 114.0, p.y + radius - 1.0, 228.0, label_height)
	var label_tint := Color(1.0, 1.0, 1.0, 0.95 if featured else 0.78)
	if not available:
		label_tint = Color(0.76, 0.82, 0.82, 0.74)
	if hovered:
		label_tint = Color(1.0, 0.96, 0.83, 1.0)
	_nine_slice_flexible(BUTTON_SECONDARY_ORNATE, label_rect, 31.0, 12.0, label_tint)
	if featured:
		draw_rect(label_rect.grow(-13.0), Color("0b5960", 0.18))
	var label_color := Color("f0e3c5") if featured else Color("e0e2dc")
	if not available:
		label_color = Color("adb9b7")
	if hovered:
		label_color = Color("fff3d3")
	_text_fit(SERIF_BOLD, str(place["label"]),
			Rect2(label_rect.position.x + 6.0, label_rect.position.y + 4.0,
					label_rect.size.x - 12.0, 20.0), 13 if featured else 12, 9,
			label_color, HORIZONTAL_ALIGNMENT_CENTER)
	if not available:
		_text(SANS, "COMING SOON", Rect2(label_rect.position.x + 5.0,
				label_rect.position.y + 25.0, label_rect.size.x - 10.0, 14.0),
			8, Color("d8bd83"), HORIZONTAL_ALIGNMENT_CENTER)

func _section_header(kicker: String, title: String, subtitle: String) -> void:
	# Shared page heading: one quiet surface and a restrained teal rule replace
	# the old gilt plaque while leaving every page's content geometry untouched.
	var heading := Rect2(280, 116, 1590, 144)
	_draw_modern_surface(heading, Color("0b1720", 0.84), Color("7b9099", 0.38), 16, 1)
	draw_rect(Rect2(295, 132, 3, 102), Color(TEAL, 0.64))
	_text_fit(SANS, kicker, Rect2(315, 135, 1200, 22), 12, 9, Color("8bd7d9"))
	_text_fit(SERIF_BOLD, title, Rect2(315, 168, 1300, 48), 32, 19, Color("eee4d1"))
	_text_fit(SANS, subtitle, Rect2(315, 220, 1400, 23), 14, 10, Color("aab8bd"))
	draw_line(Vector2(315, 252), Vector2(775, 252), Color(TEAL, 0.28), 1.0)

func _dungeon_wing_rect(index: int) -> Rect2:
	return Rect2(305, 302 + index * 143, 505, 126)

func _dungeon_room_rect(index: int) -> Rect2:
	return Rect2(850, 418 + index * 146, 1020, 134)

func _dungeon_enter_rect(index: int) -> Rect2:
	var room := _dungeon_room_rect(index)
	return Rect2(1595, room.position.y + 42, 244, 50)

func _dungeon_data(id: String) -> Dictionary:
	for wing in GAME_STATE.DUNGEON_WINGS:
		if str(wing.get("id", "")) == id:
			return wing
	return {}

func _draw_desktop_dungeon() -> void:
	_draw_page_backdrop(_lazy_texture(VAULT_BG_PATH, WORLD_WILDS))
	_section_header(
		"THE DEEP ROADS  /  FOUR ELEMENTAL WINGS",
		"Dungeons of the Four Elements",
		"Clear three chambers in a wing. First clears open the way; " +
		"the final guardian holds a unique set relic.")
	dungeon_selected = clampi(dungeon_selected, 0, GAME_STATE.DUNGEON_WINGS.size() - 1)
	var wing: Dictionary = GAME_STATE.DUNGEON_WINGS[dungeon_selected]
	var wing_id := str(wing["id"])
	var element := str(wing["element"])
	var accent: Color = ATTACK_TINT.get(element, GOLD)
	var best_cleared := int(game.dungeon_progress.get(wing_id, -1))
	var wing_count := GAME_STATE.DUNGEON_WINGS.size()
	var room_count := GAME_STATE.DUNGEON_ROOMS.size()

	for i in range(wing_count):
		var item: Dictionary = GAME_STATE.DUNGEON_WINGS[i]
		var item_id := str(item["id"])
		var item_element := str(item["element"])
		var item_accent: Color = ATTACK_TINT.get(item_element, GOLD)
		var rect := _dungeon_wing_rect(i)
		var active := i == dungeon_selected
		var hovered := _hovered(rect)
		var border := Color(item_accent, 0.9 if active else (0.65 if hovered else 0.35))
		_draw_ornate_panel(rect, 0.98 if active else 0.84)
		draw_rect(rect, border, false, 1.0)
		var icon_rect := Rect2(rect.position + Vector2(18, 22), Vector2(78, 78))
		draw_texture_rect(ICONS[item_element], icon_rect, false,
				Color(1, 1, 1, 0.98 if active else 0.78))
		_text(SANS, "ELEMENTAL WING",
				Rect2(rect.position.x + 112, rect.position.y + 14, 300, 17), 10, item_accent)
		_text(SERIF_BOLD, str(item["name"]),
				Rect2(rect.position.x + 112, rect.position.y + 37, 365, 28), 17, INK)
		var cleared_count := int(game.dungeon_progress.get(item_id, -1)) + 1
		var count_label := "%d / %d ROOMS CLEARED" % [cleared_count, room_count]
		_text(SANS, count_label, Rect2(rect.position.x + 112, rect.position.y + 73, 350, 18), 11, MUTED)
		var progress_track := Rect2(rect.position.x + 112, rect.position.y + 101, 350, 6)
		draw_rect(progress_track, Color(0, 0, 0, 0.6))
		if cleared_count > 0:
			var progress_ratio := float(cleared_count) / float(room_count)
			var progress_size := Vector2(progress_track.size.x * progress_ratio, progress_track.size.y)
			draw_rect(Rect2(progress_track.position, progress_size), item_accent)

	_draw_ornate_panel(Rect2(850, 302, 1020, 105), 0.96)
	draw_rect(Rect2(850, 302, 1020, 105), Color(accent, 0.48), false, 1.0)
	draw_texture_rect(ICONS[element], Rect2(872, 321, 66, 66), false)
	_text(SANS, "SELECTED WING", Rect2(958, 314, 470, 16), 10, accent)
	_text(SERIF_BOLD, str(wing["name"]), Rect2(958, 335, 510, 29), 21, INK)
	_text(SANS, str(wing["subtitle"]), Rect2(958, 369, 510, 19), 11, MUTED)
	var preview_id := game.next_dungeon_relic(wing_id)
	var preview: Dictionary = game.artifact_by_id(preview_id) if preview_id != "" else {}
	var cache_label := "FIRST BOSS CACHE  ·  +%d GEMS" % GAME_STATE.DUNGEON_BOSS_GEM_REWARD
	if preview_id != "":
		var preview_icon: Texture2D = _relic_icon(preview_id, TEX_CARD_FACE)
		draw_texture_rect(preview_icon, Rect2(1512, 318, 64, 64), false)
		_text(SANS, cache_label, Rect2(1588, 315, 255, 16), 10, GOLD)
		_text(SERIF_BOLD, str(preview.get("name", "THEMED RELIC")),
				Rect2(1588, 338, 255, 35), 14, INK)
	elif not bool(game.dungeon_boss_claimed.get(wing_id, false)):
		draw_texture_rect(ICONS["dungeon"], Rect2(1518, 324, 54, 54), false, Color(1, 0.9, 0.65, 0.8))
		_text(SANS, cache_label, Rect2(1588, 315, 255, 16), 10, GOLD)
		_text(SERIF_BOLD, "+%d COINS" % GAME_STATE.DUNGEON_BOSS_FALLBACK_COINS,
				Rect2(1588, 338, 255, 35), 14, INK)
	else:
		_text(SANS, "BOSS CACHE CLAIMED", Rect2(1510, 339, 330, 20),
				12, MUTED, HORIZONTAL_ALIGNMENT_RIGHT)

	for room_index in range(room_count):
		var room: Dictionary = GAME_STATE.DUNGEON_ROOMS[room_index]
		var rect := _dungeon_room_rect(room_index)
		var cleared := room_index <= best_cleared
		var unlocked := room_index <= best_cleared + 1
		var wins_key := "%s:%d" % [wing_id, room_index]
		var run_count := int(game.dungeon_wins.get(wins_key, 0))
		var border := Color(accent, 0.72 if unlocked else 0.25)
		_draw_ornate_panel(rect, 0.96 if unlocked else 0.76)
		draw_rect(rect, border, false, 1.0)
		draw_rect(Rect2(rect.position.x, rect.position.y, 5, rect.size.y),
				Color(accent, 0.78 if unlocked else 0.22))
		var room_status := "CLEARED ×%d" % run_count if cleared else ("OPEN" if unlocked else "SEALED")
		_text(SANS, "ROOM %02d  ·  %s" % [room_index + 1, room_status],
				Rect2(rect.position.x + 24, rect.position.y + 13, 540, 17), 10,
				accent if unlocked else MUTED)
		_text(SERIF_BOLD, str(room["name"]),
				Rect2(rect.position.x + 24, rect.position.y + 36, 580, 28), 19,
				INK if unlocked else MUTED)
		var reward_line := "%s  ·  %d COINS FIRST CLEAR  ·  %d COINS REPLAY" % [
			str(room["subtitle"]), int(room["first_clear_coins"]), GAME_STATE.DUNGEON_REPLAY_REWARD]
		var cache_unclaimed := not bool(game.dungeon_boss_claimed.get(wing_id, false))
		if room_index == room_count - 1 and cache_unclaimed:
			if preview_id != "":
				reward_line += "  ·  +%d GEMS  ·  UNIQUE SET RELIC" % GAME_STATE.DUNGEON_BOSS_GEM_REWARD
			else:
				reward_line += "  ·  +%d GEMS  ·  +%d COINS IF SET IS EXHAUSTED" % [
					GAME_STATE.DUNGEON_BOSS_GEM_REWARD, GAME_STATE.DUNGEON_BOSS_FALLBACK_COINS]
		_text(SANS, reward_line, Rect2(rect.position.x + 24, rect.position.y + 73, 650, 20), 11, MUTED)
		var button_label := "REPLAY ROOM" if cleared else ("ENTER ROOM" if unlocked else "SEALED")
		_draw_button(_dungeon_enter_rect(room_index), button_label, unlocked)

	var deck_line := "NO ENERGY COST  ·  CLEARED ROOMS REPLAY FOR COINS  ·  "
	deck_line += "DECK %d / 8" % game.selected.size()
	_text(SANS, deck_line, Rect2(305, 874, 1120, 23), 12, GOLD if game.deck_ready() else MUTED)
	_draw_button(Rect2(1585, 868, 285, 50), "EDIT YOUR DECK", false)
	if notice != "":
		_text(SANS, notice, Rect2(850, 879, 710, 23), 12, Color("e6ad94"))

func _campaign_map_zoom() -> float:
	if not campaign_zoom_active:
		return CAMPAIGN_DETAIL_ZOOM if campaign_biome_open else 1.0
	var progress := clampf(campaign_zoom_elapsed / CAMPAIGN_ZOOM_DURATION, 0.0, 1.0)
	progress = progress * progress * (3.0 - 2.0 * progress)
	if campaign_zooming_in:
		return lerpf(1.0, CAMPAIGN_DETAIL_ZOOM, progress)
	return lerpf(CAMPAIGN_DETAIL_ZOOM, 1.0, progress)

func _campaign_map_focus_screen() -> Vector2:
	if campaign_selected_biome < 0 or campaign_selected_biome >= CAMPAIGN_BIOME_MAP_CENTERS.size():
		return CAMPAIGN_MAP_VIEW.get_center() + PAGE_CENTER_OFFSET
	var source_point: Vector2 = CAMPAIGN_BIOME_MAP_CENTERS[campaign_selected_biome]
	var scale := CAMPAIGN_MAP_SCREEN_RECT.size.x / CAMPAIGN_MAP_SOURCE_SIZE.x
	return CAMPAIGN_MAP_SCREEN_RECT.position + source_point * scale

func _campaign_map_to_page(source_point: Vector2) -> Vector2:
	var scale := CAMPAIGN_MAP_SCREEN_RECT.size.x / CAMPAIGN_MAP_SOURCE_SIZE.x
	var screen_point := CAMPAIGN_MAP_SCREEN_RECT.position + source_point * scale
	var zoom := _campaign_map_zoom()
	if zoom != 1.0:
		var view_center := CAMPAIGN_MAP_VIEW.get_center() + PAGE_CENTER_OFFSET
		screen_point = view_center + (screen_point - _campaign_map_focus_screen()) * zoom
	return screen_point - PAGE_CENTER_OFFSET

func _campaign_map_texture_rect_page() -> Rect2:
	var screen_rect := CAMPAIGN_MAP_SCREEN_RECT
	var zoom := _campaign_map_zoom()
	if zoom != 1.0:
		var view_center := CAMPAIGN_MAP_VIEW.get_center() + PAGE_CENTER_OFFSET
		screen_rect.position = view_center + (screen_rect.position - _campaign_map_focus_screen()) * zoom
		screen_rect.size *= zoom
	return Rect2(screen_rect.position - PAGE_CENTER_OFFSET, screen_rect.size)

func _campaign_biome_screen_point(index: int) -> Vector2:
	if index < 0 or index >= CAMPAIGN_BIOME_MAP_CENTERS.size():
		return Vector2(-1000, -1000)
	return _campaign_map_to_page(CAMPAIGN_BIOME_MAP_CENTERS[index]) + PAGE_CENTER_OFFSET

func _campaign_biome_at(page_pos: Vector2) -> int:
	if campaign_biome_open or campaign_zoom_active or CAMPAIGN_OVERVIEW_HUD_RECT.has_point(page_pos) \
			or not CAMPAIGN_MAP_VIEW.has_point(page_pos):
		return -1
	var screen_pos := page_pos + PAGE_CENTER_OFFSET
	var scale := CAMPAIGN_MAP_SCREEN_RECT.size.x / CAMPAIGN_MAP_SOURCE_SIZE.x
	var source_pos := (screen_pos - CAMPAIGN_MAP_SCREEN_RECT.position) / scale
	for biome_index in range(CAMPAIGN_BIOME_POLYGONS.size()):
		if Geometry2D.is_point_in_polygon(source_pos, CAMPAIGN_BIOME_POLYGONS[biome_index]):
			return biome_index
	return -1

func _campaign_update_hover(page_pos: Vector2) -> void:
	var hovered := _campaign_biome_at(page_pos) if modal == "campaign" and not campaign_biome_open else -1
	if hovered != campaign_hover_biome:
		campaign_hover_biome = hovered
		queue_redraw()

func _campaign_biome_shape_page(biome_index: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	if biome_index < 0 or biome_index >= CAMPAIGN_BIOME_POLYGONS.size():
		return points
	for source_point in CAMPAIGN_BIOME_POLYGONS[biome_index]:
		points.append(_campaign_map_to_page(source_point))
	return points

func _campaign_route_curve(start: Vector2, finish: Vector2, bend: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	var direction := finish - start
	var normal := Vector2(-direction.y, direction.x).normalized()
	var control := (start + finish) * 0.5 + normal * bend
	for segment in range(25):
		var t := float(segment) / 24.0
		var inverse_t := 1.0 - t
		points.append(start * inverse_t * inverse_t + control * 2.0 * inverse_t * t + finish * t * t)
	return points

func _campaign_draw_biome_shape(biome_index: int, hovered: bool = false, focused: bool = false) -> void:
	var points := _campaign_biome_shape_page(biome_index)
	if points.size() < 3:
		return
	var biome: Dictionary = GAME_STATE.CAMPAIGN_BIOMES[biome_index]
	var accent := Color(str(biome["tint"]))
	var frontier := game.campaign_next_stage()
	var is_frontier := frontier >= 0 and int(frontier / GAME_STATE.CAMPAIGN_NODES_PER_BIOME) == biome_index
	var fill_alpha := 0.10 if focused else (0.045 if hovered else (0.012 if not is_frontier else 0.024))
	draw_colored_polygon(points, Color(accent, fill_alpha))
	var outline := points.duplicate()
	outline.append(points[0])
	if hovered:
		draw_polyline(outline, Color(accent, 0.13), 22.0, true)
		draw_polyline(outline, Color(accent, 0.24), 11.0, true)
		draw_polyline(outline, Color(accent, 0.42), 6.0, true)
		draw_polyline(outline, Color(accent, 0.98), 2.8, true)
	else:
		var border_alpha := 0.34 if is_frontier or focused else 0.12
		draw_polyline(outline, Color(accent, border_alpha), 1.6 if not focused else 2.2, true)
		if is_frontier and not focused and not game.reduced_motion:
			var pulse := 0.40 + 0.16 * (0.5 + 0.5 * sin(_atmos_t * 2.0))
			draw_polyline(outline, Color(accent, pulse), 3.0, true)

func _campaign_biome_cleared_count(biome_index: int) -> int:
	var first := biome_index * GAME_STATE.CAMPAIGN_NODES_PER_BIOME
	var cleared := 0
	for offset in range(GAME_STATE.CAMPAIGN_NODES_PER_BIOME):
		if game.campaign_stage_cleared(first + offset):
			cleared += 1
	return cleared

func _draw_campaign_biome_label(biome_index: int) -> void:
	var biome: Dictionary = GAME_STATE.CAMPAIGN_BIOMES[biome_index]
	var accent := Color(str(biome["tint"]))
	var center := _campaign_map_to_page(CAMPAIGN_BIOME_MAP_CENTERS[biome_index])
	var hovered := biome_index == campaign_hover_biome
	var first := biome_index * GAME_STATE.CAMPAIGN_NODES_PER_BIOME
	var frontier := game.campaign_next_stage()
	var cleared := _campaign_biome_cleared_count(biome_index)
	var status := "SEALED"
	var status_tint := MUTED
	if cleared == GAME_STATE.CAMPAIGN_NODES_PER_BIOME:
		status = "CLEARED"
		status_tint = TEAL
	elif frontier >= 0 and int(frontier / GAME_STATE.CAMPAIGN_NODES_PER_BIOME) == biome_index:
		status = "CURRENT ROUTE"
		status_tint = accent
	elif game.campaign_stage_unlocked(first):
		status = "OPEN"
		status_tint = accent
	var marker_center := center + Vector2(0.0, -31.0)
	var marker_alpha := 1.0 if hovered or game.campaign_stage_unlocked(first) else 0.76
	if hovered:
		draw_circle(marker_center, 36.0, Color(accent, 0.12))
	draw_circle(marker_center + Vector2(0, 3), 30.0, Color("03080c", 0.68))
	draw_circle(marker_center, 27.0, Color("111b20", 0.96))
	draw_arc(marker_center, 26.0, 0.0, TAU, 48, Color(accent, 0.72 * marker_alpha), 2.0, true)
	draw_arc(marker_center, 20.0, 0.0, TAU, 40, Color(GOLD, 0.34 * marker_alpha), 1.0, true)
	var crest := PackedVector2Array([
		marker_center + Vector2(0, -10), marker_center + Vector2(7, -2),
		marker_center + Vector2(0, 6), marker_center + Vector2(-7, -2),
	])
	draw_colored_polygon(crest, Color(accent, 0.92 * marker_alpha))
	draw_circle(marker_center, 2.4, Color("fff0c2", 0.92 * marker_alpha))
	_text(SANS, "%02d" % (biome_index + 1),
			Rect2(marker_center.x - 18.0, marker_center.y + 10.0, 36.0, 12.0),
			CAMPAIGN_MAP_META_FONT_SIZE, INK,
			HORIZONTAL_ALIGNMENT_CENTER)
	var plaque := Rect2(center.x - 125.0, center.y + 2.0, 250.0, 55.0)
	_nine_slice_flexible(BUTTON_SECONDARY_ORNATE, plaque, 32.0, 11.0,
			Color(1, 1, 1, 0.98 if hovered else 0.84))
	if hovered:
		draw_rect(plaque.grow(-8.0), Color(accent, 0.07))
	draw_rect(Rect2(plaque.position.x + 24.0, plaque.position.y + 3.0,
			plaque.size.x - 48.0, 1.5), Color(accent, 0.62 if hovered else 0.28))
	_text(SANS, "BIOME %02d  ·  %s" % [biome_index + 1, status],
			Rect2(plaque.position.x + 10.0, plaque.position.y + 7.0, plaque.size.x - 20.0, 12.0),
			CAMPAIGN_MAP_META_FONT_SIZE, status_tint, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SERIF_BOLD, str(biome["name"]),
			Rect2(plaque.position.x + 10.0, plaque.position.y + 20.0, plaque.size.x - 20.0, 17.0),
			CAMPAIGN_MAP_BIOME_NAME_FONT_SIZE, INK, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "%d / %d LEVELS CLEARED" % [cleared, GAME_STATE.CAMPAIGN_NODES_PER_BIOME],
			Rect2(plaque.position.x + 10.0, plaque.position.y + 39.0, plaque.size.x - 20.0, 11.0),
			CAMPAIGN_MAP_META_FONT_SIZE, MUTED, HORIZONTAL_ALIGNMENT_CENTER)

func _campaign_draw_world_routes() -> void:
	for link_index in range(CAMPAIGN_BIOME_MAP_CENTERS.size() - 1):
		var start := _campaign_map_to_page(CAMPAIGN_BIOME_MAP_CENTERS[link_index]) + Vector2(0, -31)
		var finish := _campaign_map_to_page(CAMPAIGN_BIOME_MAP_CENTERS[link_index + 1]) + Vector2(0, -31)
		var to_stage := (link_index + 1) * GAME_STATE.CAMPAIGN_NODES_PER_BIOME
		var from_stage := to_stage - 1
		var road_alpha := 0.24
		if game.campaign_stage_unlocked(to_stage):
			road_alpha = 0.58
		if game.campaign_stage_cleared(from_stage):
			road_alpha = 0.86
		var points := _campaign_route_curve(start, finish, float(CAMPAIGN_WORLD_ROUTE_BENDS[link_index]))
		draw_polyline(points, Color("061016", 0.68), 9.0, true)
		draw_polyline(points, Color(GOLD, road_alpha * 0.28), 5.0, true)
		for segment in range(0, points.size() - 1, 3):
			draw_line(points[segment], points[segment + 1], Color("f5dda7", road_alpha), 2.0, true)
		if game.campaign_next_stage() == to_stage:
			draw_circle(finish, 7.0, Color(GOLD, 0.18))

func _draw_campaign_compass_rose(center: Vector2) -> void:
	draw_circle(center + Vector2(0, 2), 31.0, Color("050b10", 0.68))
	draw_circle(center, 27.0, Color("111b20", 0.88))
	draw_arc(center, 25.0, 0.0, TAU, 48, Color(GOLD, 0.62), 1.4, true)
	draw_arc(center, 20.0, 0.0, TAU, 40, Color(INK, 0.24), 1.0, true)
	draw_line(center + Vector2(-18, 0), center + Vector2(18, 0), Color(INK, 0.24), 1.0, true)
	draw_line(center + Vector2(0, -18), center + Vector2(0, 18), Color(INK, 0.24), 1.0, true)
	var north := PackedVector2Array([
		center + Vector2(0, -19), center + Vector2(6, 1), center, center + Vector2(-6, 1),
	])
	var south := PackedVector2Array([
		center, center + Vector2(6, 1), center + Vector2(0, 19), center + Vector2(-6, 1),
	])
	draw_colored_polygon(north, Color(GOLD, 0.96))
	draw_colored_polygon(south, Color(TEAL, 0.72))
	_text(SANS, "N", Rect2(center.x - 6.0, center.y - 39.0, 12.0, 11.0),
			CAMPAIGN_MAP_META_FONT_SIZE, GOLD,
			HORIZONTAL_ALIGNMENT_CENTER)

func _draw_campaign_overview_hud() -> void:
	var panel := CAMPAIGN_OVERVIEW_HUD_RECT
	_draw_ornate_panel(panel, 0.92)
	draw_rect(Rect2(panel.position.x + 12.0, panel.position.y + 10.0, panel.size.x - 24.0, 2.0), Color(GOLD, 0.62))
	_draw_campaign_compass_rose(panel.position + Vector2(66.0, 78.0))
	var text_x := panel.position.x + 112.0
	var text_width := panel.size.x - 130.0
	_text(SANS, "THE ASHEN ROAD  /  BIOME ATLAS",
			Rect2(text_x, panel.position.y + 16.0, text_width, 16.0),
			CAMPAIGN_MAP_META_FONT_SIZE, GOLD)
	if campaign_hover_biome >= 0 and campaign_hover_biome < GAME_STATE.CAMPAIGN_BIOMES.size():
		var biome: Dictionary = GAME_STATE.CAMPAIGN_BIOMES[campaign_hover_biome]
		var accent := Color(str(biome["tint"]))
		_text(SERIF_BOLD, str(biome["name"]),
				Rect2(text_x, panel.position.y + 39.0, text_width, 28.0), 19, INK)
		_text_wrap(SANS, str(biome["subtitle"]),
				Rect2(text_x, panel.position.y + 70.0, text_width, 36.0),
			CAMPAIGN_DETAIL_BODY_FONT_SIZE, MUTED, 2)
		_text(SANS, "CLICK TO EXPLORE  ·  %d / %d LEVELS CLEARED" % [
				_campaign_biome_cleared_count(campaign_hover_biome), GAME_STATE.CAMPAIGN_NODES_PER_BIOME],
				Rect2(text_x, panel.position.y + 119.0, text_width, 14.0),
			CAMPAIGN_MAP_META_FONT_SIZE, accent)
	else:
		_text(SERIF_BOLD, "Choose a region", Rect2(text_x, panel.position.y + 40.0, text_width, 25.0), 18, INK)
		_text_fit(SANS, "Ten biomes. One hundred levels. Your next frontier awaits.",
				Rect2(text_x, panel.position.y + 72.0, text_width, 30.0),
			CAMPAIGN_DETAIL_BODY_FONT_SIZE, CAMPAIGN_DETAIL_SUPPORT_FONT_SIZE, MUTED)
		_text(SANS, "HOVER TO PREVIEW  ·  CLICK TO ENTER",
				Rect2(text_x, panel.position.y + 119.0, text_width, 14.0),
			CAMPAIGN_MAP_META_FONT_SIZE, GOLD)

func _campaign_stage_center(index: int) -> Vector2:
	if index < 0 or index >= GAME_STATE.STAGES.size():
		return Vector2(-1000, -1000)
	var route_slot := index % GAME_STATE.CAMPAIGN_NODES_PER_BIOME
	return CAMPAIGN_LEVEL_POSITIONS[route_slot]

func _campaign_node_rect(index: int) -> Rect2:
	var center := _campaign_stage_center(index)
	var route_slot := index % GAME_STATE.CAMPAIGN_NODES_PER_BIOME
	var radius := CAMPAIGN_NODE_RADIUS + (7.0 if route_slot == GAME_STATE.CAMPAIGN_GUARDIAN_SLOT else 0.0)
	return Rect2(center.x - 116.0, center.y - radius - 4.0, 232.0, radius + 96.0)

func _campaign_kind_label(index: int) -> String:
	return str(CAMPAIGN_KIND_LABELS.get(game.campaign_stage_kind(index), "CAMPAIGN NODE"))

func _campaign_node_visible(index: int) -> bool:
	if index < 0 or index >= GAME_STATE.STAGES.size() or not campaign_biome_open or campaign_zoom_active:
		return false
	if int(index / GAME_STATE.CAMPAIGN_NODES_PER_BIOME) != campaign_selected_biome:
		return false
	var center := _campaign_stage_center(index)
	var route_slot := index % GAME_STATE.CAMPAIGN_NODES_PER_BIOME
	var radius := CAMPAIGN_NODE_RADIUS + (7.0 if route_slot == GAME_STATE.CAMPAIGN_GUARDIAN_SLOT else 0.0)
	return CAMPAIGN_MAP_VIEW.encloses(Rect2(center - Vector2.ONE * (radius + 4.0),
			Vector2.ONE * (radius + 4.0) * 2.0))

func _campaign_biome_for_stage(index: int) -> Dictionary:
	if index < 0 or index >= GAME_STATE.STAGES.size():
		return {}
	var biome_index := int(index / GAME_STATE.CAMPAIGN_NODES_PER_BIOME)
	if biome_index < 0 or biome_index >= GAME_STATE.CAMPAIGN_BIOMES.size():
		return {}
	return GAME_STATE.CAMPAIGN_BIOMES[biome_index]

func _campaign_focus_stage(index: int) -> void:
	if index < 0 or index >= GAME_STATE.STAGES.size():
		return
	campaign_selected_stage = index
	campaign_selected_biome = int(index / GAME_STATE.CAMPAIGN_NODES_PER_BIOME)
	campaign_biome_open = true
	campaign_zoom_active = false
	campaign_zoom_elapsed = 0.0
	campaign_hover_biome = -1
	queue_redraw()

func _focus_campaign_frontier() -> void:
	var frontier := game.campaign_next_stage()
	var target := frontier if frontier >= 0 else GAME_STATE.STAGES.size() - 1
	if target >= 0:
		campaign_selected_stage = target
		campaign_selected_biome = int(target / GAME_STATE.CAMPAIGN_NODES_PER_BIOME)
	campaign_biome_open = false
	campaign_zoom_active = false
	campaign_zoom_elapsed = 0.0
	campaign_hover_biome = -1

func _campaign_open_biome(biome_index: int) -> void:
	if biome_index < 0 or biome_index >= GAME_STATE.CAMPAIGN_BIOMES.size():
		return
	campaign_selected_biome = biome_index
	var first := biome_index * GAME_STATE.CAMPAIGN_NODES_PER_BIOME
	var frontier := game.campaign_next_stage()
	campaign_selected_stage = first
	if frontier >= first and frontier < first + GAME_STATE.CAMPAIGN_NODES_PER_BIOME:
		campaign_selected_stage = frontier
	else:
		for index in range(first, first + GAME_STATE.CAMPAIGN_NODES_PER_BIOME):
			if game.campaign_stage_unlocked(index) and not game.campaign_stage_cleared(index):
				campaign_selected_stage = index
				break
	campaign_biome_open = true
	campaign_hover_biome = -1
	campaign_zooming_in = true
	campaign_zoom_elapsed = 0.0
	campaign_zoom_active = not game.reduced_motion and transitions_enabled
	notice = ""
	AudioManager.play_sfx("ui_click")
	queue_redraw()

func _campaign_close_biome() -> void:
	if not campaign_biome_open or campaign_zoom_active:
		return
	campaign_zooming_in = false
	campaign_zoom_elapsed = 0.0
	if game.reduced_motion or not transitions_enabled:
		campaign_zoom_active = false
		campaign_biome_open = false
		campaign_selected_biome = -1
		campaign_hover_biome = -1
	else:
		campaign_zoom_active = true
	queue_redraw()

func _campaign_edges() -> Array:
	# The graph is static presentation data; cache it once instead of rebuilding
	# 109 edge arrays every frame while drawing the selected-biome route.
	if not _campaign_visual_edges_cache.is_empty():
		return _campaign_visual_edges_cache
	for biome_index in range(GAME_STATE.CAMPAIGN_BIOMES.size()):
		var first := biome_index * GAME_STATE.CAMPAIGN_NODES_PER_BIOME
		var guardian := first + GAME_STATE.CAMPAIGN_GUARDIAN_SLOT
		_campaign_visual_edges_cache.append([first, first + 1])
		_campaign_visual_edges_cache.append([first, first + 2])
		_campaign_visual_edges_cache.append([first + 1, first + 3])
		_campaign_visual_edges_cache.append([first + 2, first + 3])
		for stage_index in range(first + 3, guardian):
			_campaign_visual_edges_cache.append([stage_index, stage_index + 1])
		if biome_index + 1 < GAME_STATE.CAMPAIGN_BIOMES.size():
			_campaign_visual_edges_cache.append([guardian, guardian + 1])
	return _campaign_visual_edges_cache

func _draw_campaign_link(from_index: int, to_index: int, tint: Color) -> void:
	var start := _campaign_stage_center(from_index)
	var finish := _campaign_stage_center(to_index)
	var bend := 13.0 if (from_index + to_index) % 2 == 0 else -13.0
	var points := _campaign_route_curve(start, finish, bend)
	var alpha := tint.a
	var road_tint := GOLD.lerp(tint, 0.22)
	draw_polyline(points, Color(0.01, 0.025, 0.03, 0.84), 9.0, true)
	draw_polyline(points, Color(road_tint, alpha * 0.18), 6.0, true)
	draw_polyline(points, Color(road_tint, alpha * 0.72), 2.6, true)
	for segment in range(0, points.size() - 1, 4):
		draw_line(points[segment], points[segment + 1], Color("fff0c2", alpha * 0.72), 1.25, true)

func _draw_campaign_node_glyph(index: int, center: Vector2, tint: Color) -> void:
	var kind := game.campaign_stage_kind(index)
	var glyph_center := center + Vector2(0, -4)
	if kind == "boss":
		var crown := PackedVector2Array([
			glyph_center + Vector2(-11, 7), glyph_center + Vector2(-9, -4),
			glyph_center + Vector2(-3, 2), glyph_center + Vector2(0, -10),
			glyph_center + Vector2(4, 2), glyph_center + Vector2(10, -4),
			glyph_center + Vector2(11, 7), glyph_center + Vector2(-11, 7),
		])
		draw_polyline(crown, tint, 1.9, true)
		draw_line(glyph_center + Vector2(-10, 10), glyph_center + Vector2(10, 10), tint, 1.8, true)
	elif kind == "treasure":
		var chest := Rect2(glyph_center.x - 9, glyph_center.y - 4, 18, 13)
		draw_rect(chest, Color(tint, 0.16))
		draw_rect(chest, tint, false, 1.8)
		draw_line(Vector2(chest.position.x, chest.position.y + 3),
				Vector2(chest.end.x, chest.position.y + 3), tint, 1.5, true)
		draw_line(glyph_center, glyph_center + Vector2(0, 4), tint, 1.5, true)
	elif kind == "rest":
		draw_line(glyph_center + Vector2(-11, 8), glyph_center + Vector2(0, -9), tint, 1.8, true)
		draw_line(glyph_center + Vector2(0, -9), glyph_center + Vector2(11, 8), tint, 1.8, true)
		draw_line(glyph_center + Vector2(-11, 8), glyph_center + Vector2(11, 8), tint, 1.8, true)
		draw_line(glyph_center + Vector2(0, -4), glyph_center + Vector2(0, 8), tint, 1.5, true)
	elif kind == "event":
		var star := PackedVector2Array([
			glyph_center + Vector2(0, -11), glyph_center + Vector2(3, -3),
			glyph_center + Vector2(11, 0), glyph_center + Vector2(3, 3),
			glyph_center + Vector2(0, 11), glyph_center + Vector2(-3, 3),
			glyph_center + Vector2(-11, 0), glyph_center + Vector2(-3, -3),
		])
		draw_colored_polygon(star, Color(tint, 0.72))
		draw_circle(glyph_center, 2.0, Color("fff0c2", 0.94))
	else:
		draw_line(glyph_center + Vector2(-8, 8), glyph_center + Vector2(8, -8), tint, 2.0, true)
		draw_line(glyph_center + Vector2(8, 8), glyph_center + Vector2(-8, -8), tint, 2.0, true)
		draw_line(glyph_center + Vector2(-10, 6), glyph_center + Vector2(-5, 11), tint, 1.7, true)
		draw_line(glyph_center + Vector2(10, 6), glyph_center + Vector2(5, 11), tint, 1.7, true)

func _draw_campaign_node(index: int) -> void:
	if not _campaign_node_visible(index):
		return
	var stage: Dictionary = GAME_STATE.STAGES[index]
	var center := _campaign_stage_center(index)
	var route_slot := index % GAME_STATE.CAMPAIGN_NODES_PER_BIOME
	var boss := route_slot == GAME_STATE.CAMPAIGN_NODES_PER_BIOME - 1
	var radius := CAMPAIGN_NODE_RADIUS + (7.0 if boss else 0.0)
	var biome := _campaign_biome_for_stage(index)
	var accent := Color(str(biome.get("tint", "d9b978")))
	var cleared := game.campaign_stage_cleared(index)
	var unlocked := game.campaign_stage_unlocked(index)
	var selected := index == campaign_selected_stage
	var frontier := index == game.campaign_next_stage()
	var core := Color("121b20")
	var ring := Color("59656a")
	if cleared:
		core = Color("25473f")
		ring = Color("9ad7ad")
	elif unlocked:
		core = Color("342c20")
		ring = accent
	if frontier and not game.reduced_motion:
		draw_circle(center, radius + 14.0, Color(accent, 0.10 + 0.05 * sin(_atmos_t * 2.0)))
	if selected:
		draw_circle(center, radius + 12.0, Color(GOLD, 0.10))
		draw_arc(center, radius + 11.0, 0.0, TAU, 56, Color(GOLD, 0.86), 2.2, true)
	draw_circle(center + Vector2(0, 5), radius + 6.0, Color(0, 0, 0, 0.64))
	draw_circle(center, radius + 4.0, Color("080f13"))
	draw_circle(center, radius, core)
	draw_arc(center, radius, 0.0, TAU, 56, ring, 3.0 if unlocked else 2.0, true)
	draw_arc(center, radius - 5.0, 0.0, TAU, 48, Color(accent, 0.44 if unlocked else 0.22), 1.0, true)
	for tick in range(8):
		var angle := TAU * float(tick) / 8.0
		var direction := Vector2(cos(angle), sin(angle))
		draw_line(center + direction * (radius + 1.0), center + direction * (radius + 5.0),
				Color(ring, 0.66), 1.0, true)
	if boss:
		draw_arc(center, radius - 9.0, 0.0, TAU, 48, Color(accent, 0.78), 1.6, true)
	var glyph_tint := ring if unlocked else Color("9aa4a5")
	_draw_campaign_node_glyph(index, center, glyph_tint)
	var number_color := INK if unlocked else Color("9aa1a0")
	_text(SERIF_BOLD, "%02d" % (index + 1),
			Rect2(center.x - radius, center.y + 11.0, radius * 2.0, 13.0),
			CAMPAIGN_MAP_META_FONT_SIZE if not boss else CAMPAIGN_MAP_NODE_NAME_FONT_SIZE - 1,
			number_color, HORIZONTAL_ALIGNMENT_CENTER)
	var label_rect := Rect2(center.x - 100.0, center.y + radius + 7.0, 200.0, 50.0)
	if CAMPAIGN_MAP_VIEW.encloses(label_rect):
		var label_color := INK if unlocked else Color("9aa2a1")
		var label_accent := Color(accent, 0.58 if unlocked else 0.28)
		if selected:
			label_accent = Color(GOLD, 0.84)
		draw_rect(label_rect, Color("081116", 0.78))
		draw_rect(label_rect, label_accent, false, 1.0)
		draw_line(Vector2(label_rect.position.x + 18.0, label_rect.position.y + 2.0),
				Vector2(label_rect.end.x - 18.0, label_rect.position.y + 2.0), label_accent, 1.0, true)
		_text(SERIF_BOLD, str(stage["name"]),
				Rect2(label_rect.position.x + 5.0, label_rect.position.y + 4.0,
						label_rect.size.x - 10.0, 13.0),
				CAMPAIGN_MAP_NODE_NAME_FONT_SIZE, label_color, HORIZONTAL_ALIGNMENT_CENTER)
		_text(SANS, "%s  ·  %s" % [GAME_STATE.CAMPAIGN_ROUTE_LABELS[route_slot], _campaign_kind_label(index)],
				Rect2(label_rect.position.x + 5.0, label_rect.position.y + 20.0,
						label_rect.size.x - 10.0, 12.0),
				CAMPAIGN_MAP_META_FONT_SIZE,
				accent if unlocked else Color("788283"), HORIZONTAL_ALIGNMENT_CENTER)
		var node_state := "CLEARED" if cleared else ("READY" if unlocked else "SEALED")
		var state_tint := TEAL if cleared else (accent if unlocked else MUTED)
		_text(SANS, node_state, Rect2(label_rect.position.x + 5.0, label_rect.position.y + 35.0,
				label_rect.size.x - 10.0, 11.0), 9, state_tint, HORIZONTAL_ALIGNMENT_CENTER)

func _draw_campaign_map() -> void:
	draw_rect(CAMPAIGN_MAP_VIEW, Color("091419"))
	var map_rect := _campaign_map_texture_rect_page()
	var campaign_base_texture: Texture2D = _lazy_texture(CAMPAIGN_WORLDMAP_PATH, WORLD_WILDS)
	var route_texture: Texture2D = campaign_base_texture
	var route_scene_active := campaign_biome_open and not campaign_zoom_active \
			and campaign_selected_biome >= 0 and campaign_selected_biome < GAME_STATE.CAMPAIGN_BIOMES.size()
	if route_scene_active:
		var route_biome: Dictionary = GAME_STATE.CAMPAIGN_BIOMES[campaign_selected_biome]
		var route_path := str(CAMPAIGN_ROUTE_BACKDROP_PATHS.get(str(route_biome.get("id", "")), ""))
		if route_path != "":
			route_texture = _lazy_texture(route_path, campaign_base_texture)
	if route_texture != campaign_base_texture:
		# Once the overview zoom settles, switch to a purpose-painted region plate.
		# Route node positions and all input/hit geometry remain unchanged.
		map_rect = Rect2(CAMPAIGN_MAP_SCREEN_RECT.position - PAGE_CENTER_OFFSET,
				CAMPAIGN_MAP_SCREEN_RECT.size)
	draw_texture_rect(route_texture, map_rect, false)
	var art_veil := 0.08 if route_texture == campaign_base_texture else 0.055
	draw_rect(map_rect, Color(0.012, 0.022, 0.028, art_veil))
	draw_rect(CAMPAIGN_MAP_VIEW, Color(0.008, 0.015, 0.02, 0.035))
	draw_rect(CAMPAIGN_MAP_VIEW, Color(GOLD, 0.16), false, 1.0)
	if not campaign_biome_open:
		for biome_index in range(GAME_STATE.CAMPAIGN_BIOMES.size()):
			_campaign_draw_biome_shape(biome_index, biome_index == campaign_hover_biome)
		_campaign_draw_world_routes()
		for biome_index in range(GAME_STATE.CAMPAIGN_BIOMES.size()):
			_draw_campaign_biome_label(biome_index)
		_draw_campaign_overview_hud()
		return
	if campaign_selected_biome < 0 or campaign_selected_biome >= GAME_STATE.CAMPAIGN_BIOMES.size():
		return
	if route_texture == campaign_base_texture:
		_campaign_draw_biome_shape(campaign_selected_biome, false, true)
	if campaign_zoom_active:
		return
	draw_rect(CAMPAIGN_MAP_VIEW, Color(0.008, 0.014, 0.02, 0.035))
	for edge in _campaign_edges():
		var from_index := int(edge[0])
		var to_index := int(edge[1])
		if int(from_index / GAME_STATE.CAMPAIGN_NODES_PER_BIOME) != campaign_selected_biome or \
				int(to_index / GAME_STATE.CAMPAIGN_NODES_PER_BIOME) != campaign_selected_biome:
			continue
		var tint := Color(str(GAME_STATE.CAMPAIGN_BIOMES[campaign_selected_biome]["tint"]))
		var edge_alpha := 0.22
		if game.campaign_stage_cleared(from_index):
			edge_alpha = 0.86
		_draw_campaign_link(from_index, to_index, Color(tint, edge_alpha))
	for index in range(GAME_STATE.STAGES.size()):
		_draw_campaign_node(index)

func _campaign_enemy_preview_portrait_id(stage_index: int, enemy_index: int, enemies: Array) -> String:
	if stage_index < 0 or stage_index >= GAME_STATE.STAGES.size() \
			or enemy_index < 0 or enemy_index >= enemies.size():
		return "hollow"
	var enemy: Dictionary = enemies[enemy_index]
	var explicit_preview_id := str(enemy.get("preview_portrait", ""))
	if explicit_preview_id != "":
		return explicit_preview_id
	var source_portrait := str(enemy.get("portrait", ""))
	if source_portrait != "" and source_portrait != "hollow":
		return source_portrait
	if enemy_index == 0:
		return "hollow"
	var stage: Dictionary = GAME_STATE.STAGES[stage_index]
	var biome_id := str(stage.get("biome", ""))
	var profile: Dictionary = CAMPAIGN_ENEMY_PREVIEW_PROFILES.get(biome_id, {})
	var role := "ranged" if str(enemy.get("type", "melee")) == "ranged" else "melee"
	var portrait_ids: Array = profile.get(role, [])
	if portrait_ids.is_empty():
		return "hollow"
	var role_ordinal := 0
	for previous_index in range(1, enemy_index):
		var previous_enemy: Dictionary = enemies[previous_index]
		var previous_role := "ranged" if str(previous_enemy.get("type", "melee")) == "ranged" else "melee"
		if previous_role == role:
			role_ordinal += 1
	var route_slot := stage_index % GAME_STATE.CAMPAIGN_NODES_PER_BIOME
	return str(portrait_ids[(route_slot + role_ordinal) % portrait_ids.size()])


func _campaign_enemy_preview_roster(stage_index: int) -> Array:
	if stage_index < 0 or stage_index >= GAME_STATE.STAGES.size() \
			or not game.campaign_stage_is_battle(stage_index):
		return []
	if _campaign_enemy_preview_cache_stage != stage_index:
		_campaign_enemy_preview_cache_stage = stage_index
		_campaign_enemy_preview_cache = battle.campaign_enemy_sources(stage_index)
		_campaign_enemy_preview_portrait_ids.clear()
		for enemy_index in range(_campaign_enemy_preview_cache.size()):
			_campaign_enemy_preview_portrait_ids.append(
					_campaign_enemy_preview_portrait_id(
						stage_index, enemy_index, _campaign_enemy_preview_cache)
			)
	return _campaign_enemy_preview_cache


func _campaign_enemy_preview_texture(portrait_id: String) -> Texture2D:
	if portrait_id.is_empty() or portrait_id == "hollow":
		return HOLLOW_PORTRAIT
	return _lazy_texture(UNIT_PORTRAIT_DIR + portrait_id + ".png", HOLLOW_PORTRAIT)


func _campaign_enemy_preview_role_icon(enemy: Dictionary) -> Texture2D:
	var role := "ranged" if str(enemy.get("type", "melee")) == "ranged" else "melee"
	return ICONS[role]


func _campaign_enemy_preview_display_name(value: String) -> String:
	# Preview tiles are deliberately compact. Keep proper compound-name breaks
	# readable, and only omit a leading article or location prefix if needed to
	# preserve the full identifying part within the two-line name well.
	var max_width := CAMPAIGN_ENEMY_PREVIEW_TILE_SIZE.x - 45.0
	var candidate := value
	if candidate.contains("-") and SANS.get_string_size(
			candidate, HORIZONTAL_ALIGNMENT_LEFT, -1,
			CAMPAIGN_ENEMY_PREVIEW_NAME_FONT_SIZE).x > max_width:
		candidate = candidate.replace("-", "- ")
	if not bool(_wrap_text_layout(
			SANS, candidate, max_width, CAMPAIGN_ENEMY_PREVIEW_NAME_FONT_SIZE, 2).get("truncated", true)):
		return candidate
	if candidate.begins_with("The "):
		candidate = candidate.trim_prefix("The ")
	if not bool(_wrap_text_layout(
			SANS, candidate, max_width, CAMPAIGN_ENEMY_PREVIEW_NAME_FONT_SIZE, 2).get("truncated", true)):
		return candidate
	var words := candidate.split(" ", false)
	while words.size() > 2:
		words.remove_at(0)
		var shortened := "… " + " ".join(words)
		if not bool(_wrap_text_layout(
				SANS, shortened, max_width, CAMPAIGN_ENEMY_PREVIEW_NAME_FONT_SIZE, 2).get("truncated", true)):
			return shortened
	return candidate


func _campaign_enemy_preview_tile_rect(enemy_index: int, top_y: float) -> Rect2:
	var column := enemy_index % CAMPAIGN_ENEMY_PREVIEW_COLUMNS
	var row := int(enemy_index / CAMPAIGN_ENEMY_PREVIEW_COLUMNS)
	var content_x := CAMPAIGN_DETAIL_PANEL.position.x + 34.0
	var column_step := CAMPAIGN_ENEMY_PREVIEW_TILE_SIZE.x + CAMPAIGN_ENEMY_PREVIEW_COLUMN_GAP
	var row_step := CAMPAIGN_ENEMY_PREVIEW_TILE_SIZE.y + CAMPAIGN_ENEMY_PREVIEW_ROW_GAP
	return Rect2(
			content_x + float(column) * column_step,
			top_y + float(row) * row_step,
			CAMPAIGN_ENEMY_PREVIEW_TILE_SIZE.x,
			CAMPAIGN_ENEMY_PREVIEW_TILE_SIZE.y
	)


func _draw_campaign_enemy_roster(
		enemies: Array, portrait_ids: Array[String], top_y: float = 448.0
) -> void:
	if enemies.size() != 9:
		return
	for enemy_index in range(enemies.size()):
		var enemy: Dictionary = enemies[enemy_index]
		var tile := _campaign_enemy_preview_tile_rect(enemy_index, top_y)
		var rarity := str(enemy.get("rarity", "common"))
		var rarity_tint: Color = RARITY_COLORS.get(rarity, RARITY_COLORS["common"])
		draw_rect(tile, Color("08131a", 0.94))
		draw_rect(Rect2(tile.position.x, tile.position.y, 3.0, tile.size.y), Color(rarity_tint, 0.88))
		draw_rect(tile, Color(rarity_tint, 0.55), false, 1.0)
		var portrait_rect := Rect2(tile.position + Vector2(4.0, 4.0), Vector2(34.0, 44.0))
		var portrait_id := str(portrait_ids[enemy_index]) if enemy_index < portrait_ids.size() else "hollow"
		_draw_art_cover(_campaign_enemy_preview_texture(portrait_id), portrait_rect)
		draw_rect(portrait_rect, Color(rarity_tint, 0.76), false, 1.0)
		if enemy_index == 0:
			var leader_badge := Rect2(portrait_rect.position + Vector2(2.0, 2.0), Vector2(14.0, 14.0))
			draw_rect(leader_badge, Color("071115", 0.92))
			draw_rect(leader_badge, Color(GOLD, 0.72), false, 1.0)
			_text(SANS, "L", Rect2(leader_badge.position.x, leader_badge.position.y + 1.0,
					leader_badge.size.x, 11.0), 8, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		var preview_text_rect := Rect2(
				tile.position.x + 41.0, tile.position.y + 3.0, tile.size.x - 45.0, 30.0)
		var display_name := _campaign_enemy_preview_display_name(
				str(enemy.get("name", "Enemy")))
		_text_wrap(SANS, display_name, preview_text_rect,
				CAMPAIGN_ENEMY_PREVIEW_NAME_FONT_SIZE, INK, 2)
		draw_line(Vector2(preview_text_rect.position.x, tile.position.y + 33.0),
				Vector2(preview_text_rect.end.x, tile.position.y + 33.0), Color(rarity_tint, 0.28), 1.0, true)
		var stat_y := tile.position.y + 36.0
		draw_texture_rect(_campaign_enemy_preview_role_icon(enemy),
				Rect2(preview_text_rect.position.x, stat_y, 13.0, 13.0), false, Color(0.92, 0.90, 0.78))
		_text_fit(SANS, "%d STR" % int(enemy.get("strength", 0)),
				Rect2(preview_text_rect.position.x + 17.0, stat_y,
						preview_text_rect.size.x - 17.0, 13.0),
				CAMPAIGN_ENEMY_PREVIEW_STAT_FONT_SIZE,
				CAMPAIGN_ENEMY_PREVIEW_STAT_FONT_SIZE, MUTED)

func _campaign_formation_status_text() -> String:
	var selected_count := mini(game.selected.size(), 8)
	if game.deck_ready():
		return "%d / 8 UNITS  ·  FORMATION READY" % selected_count
	return "%d / 8 UNITS  ·  FORMATION INCOMPLETE" % selected_count


func _campaign_battle_action_label(index: int) -> String:
	if not game.deck_ready():
		return "BUILD YOUR FORMATION"
	return "REPLAY BATTLE" if game.campaign_stage_cleared(index) else "ENTER BATTLE"


func _draw_campaign_details(index: int) -> void:
	var panel := CAMPAIGN_DETAIL_PANEL
	var content_x := panel.position.x + 34.0
	var content_width := panel.size.x - 68.0
	_draw_ornate_panel(panel)
	if index < 0 or index >= GAME_STATE.STAGES.size():
		_text(SERIF_BOLD, "THE LONG ROAD",
				Rect2(content_x, panel.position.y + 300.0, content_width, 32), 22, INK,
				HORIZONTAL_ALIGNMENT_CENTER)
		return
	var stage: Dictionary = GAME_STATE.STAGES[index]
	var biome := _campaign_biome_for_stage(index)
	var route_slot := index % GAME_STATE.CAMPAIGN_NODES_PER_BIOME
	var kind := game.campaign_stage_kind(index)
	var is_battle := game.campaign_stage_is_battle(index)
	var accent := Color(str(biome["tint"]))
	var cleared := game.campaign_stage_cleared(index)
	var unlocked := game.campaign_stage_unlocked(index)
	var frontier := game.campaign_next_stage()
	var biome_index := int(index / GAME_STATE.CAMPAIGN_NODES_PER_BIOME)
	var banner := Rect2(panel.position.x + 18.0, panel.position.y + 18.0, panel.size.x - 36.0, 28.0)
	draw_rect(banner, Color(accent, 0.17))
	draw_rect(Rect2(banner.position.x, banner.position.y, banner.size.x, 1.0), Color(GOLD, 0.42))
	_text(SANS, "BIOME %02d  ·  %s" % [biome_index + 1, str(biome["name"]).to_upper()],
			Rect2(content_x, panel.position.y + 24.0, content_width, 16.0),
			CAMPAIGN_DETAIL_META_FONT_SIZE, accent)
	_text(SANS, "LEVEL %02d / %02d  ·  %s" % [index + 1, GAME_STATE.STAGES.size(),
			GAME_STATE.CAMPAIGN_ROUTE_LABELS[route_slot]],
			Rect2(content_x, panel.position.y + 64.0, content_width, 16.0),
			CAMPAIGN_DETAIL_META_FONT_SIZE, MUTED)
	_text(SERIF_BOLD, str(stage["name"]),
			Rect2(content_x, panel.position.y + 88.0, content_width, 48.0), 22, INK)
	_text_wrap(SANS, str(stage["subtitle"]),
			Rect2(content_x, panel.position.y + 137.0, content_width, 48.0),
			CAMPAIGN_DETAIL_BODY_FONT_SIZE, MUTED, 2)
	var divider_y := panel.position.y + 224.0
	draw_line(Vector2(content_x, divider_y), Vector2(content_x + content_width, divider_y), Color(GOLD, 0.30), 1.0)
	var status := "CLEARED  ·  REPLAY FOR %d COINS" % GAME_STATE.REPLAY_REWARD if cleared and is_battle else ("ROUTE RESOLVED" if cleared else ("ROUTE OPEN  ·  YOUR CHOICE" if unlocked else "SEALED  ·  FOLLOW A CONNECTED PATH"))
	var status_color := TEAL if cleared else (GOLD if unlocked else MUTED)
	var status_rect := Rect2(content_x, panel.position.y + 240.0, content_width, 28.0)
	draw_rect(status_rect, Color(status_color, 0.10))
	draw_rect(status_rect, Color(status_color, 0.34), false, 1.0)
	_text(SERIF_BOLD, status, Rect2(status_rect.position.x + 8.0, status_rect.position.y + 5.0,
			status_rect.size.x - 16.0, 18.0),
		CAMPAIGN_DETAIL_BODY_FONT_SIZE, status_color)
	var info_y := panel.position.y + 272.0
	var enemies: Array = []
	var team_line := ""
	if is_battle:
		enemies = _campaign_enemy_preview_roster(index)
		var total_strength := 0
		for enemy in enemies:
			total_strength += int(enemy.get("strength", 0))
		team_line = "ENEMY SQUAD  ·  %d CARDS  ·  %d TOTAL STR" % [enemies.size(), total_strength]
		if kind == "elite":
			team_line += "  ·  ELITE +%d" % int(stage.get("elite_bonus", 0))
	if not unlocked:
		var requirements: Array = game.campaign_stage_requirements(index)
		var route_names := PackedStringArray()
		for parent in requirements:
			route_names.append(str(GAME_STATE.STAGES[int(parent)]["name"]))
		var requirement_text := "CLEAR: " + " OR ".join(route_names)
		_text_wrap(SANS, requirement_text, Rect2(content_x, info_y, content_width, 28.0),
			CAMPAIGN_DETAIL_SUPPORT_FONT_SIZE, MUTED, 2)
		if is_battle:
			_text(SANS, team_line, Rect2(content_x, info_y + 22.0, content_width, 15.0),
				CAMPAIGN_DETAIL_SUPPORT_FONT_SIZE, MUTED)
	else:
		if is_battle:
			_text(SANS, team_line, Rect2(content_x, info_y, content_width, 16.0),
				CAMPAIGN_DETAIL_SUPPORT_FONT_SIZE, MUTED)
		else:
			var node_copy := "Choose aid or collect at this travel event." if kind == "event" else ("A sealed cache waits off the road." if kind == "treasure" else "A quiet camp offers time to rest and gather supplies.")
			_text_wrap(SANS, node_copy, Rect2(content_x, info_y, content_width, 36.0),
				CAMPAIGN_DETAIL_BODY_FONT_SIZE, MUTED, 2)
	if is_battle:
		_draw_campaign_enemy_roster(
				enemies, _campaign_enemy_preview_portrait_ids, 466.0 if not unlocked else 448.0)
		var formation_ready := game.deck_ready()
		var formation_color := Color("8fd0ac") if formation_ready else Color("e2bd7a")
		var formation_rect := CAMPAIGN_FORMATION_STATUS_RECT
		_draw_modern_surface(formation_rect, Color("0f272a", 0.88) if formation_ready else Color("2c251b", 0.88),
				Color(formation_color, 0.48), 8, 1)
		draw_circle(Vector2(formation_rect.position.x + 13.0, formation_rect.get_center().y),
				4.0, formation_color)
		_text_fit(SANS, _campaign_formation_status_text(),
				Rect2(formation_rect.position.x + 25.0, formation_rect.position.y + 1.0,
					formation_rect.size.x - 32.0, 16.0), 11, 9, formation_color)
	var first_clear_base := game.campaign_battle_first_clear_reward(index, 1)
	var first_clear_max := game.campaign_battle_first_clear_reward(index, 3)
	var reward_line := "FIRST CLEAR  ·  %d–%d COINS" % [first_clear_base, first_clear_max]
	if cleared and is_battle:
		reward_line = "REPLAY PURSE  ·  %d COINS" % GAME_STATE.REPLAY_REWARD
	elif kind == "treasure":
		reward_line = "CACHE  ·  CLAIMED" if cleared else "CACHE  ·  %d COINS" % (GAME_STATE.CAMPAIGN_TREASURE_BASE + biome_index * 10)
	elif kind == "rest":
		reward_line = "SUPPLIES  ·  CLAIMED" if cleared else "REST SUPPLIES  ·  %d COINS" % (GAME_STATE.CAMPAIGN_REST_BASE + biome_index * 5)
	elif kind == "event":
		reward_line = "EVENT REWARD  ·  CLAIMED" if cleared else "AID  ·  %d COINS  /  TOLL  ·  %d COINS" % [
			GAME_STATE.CAMPAIGN_EVENT_AID_BASE + biome_index * 5,
			GAME_STATE.CAMPAIGN_EVENT_TOLL_BASE + biome_index * 10]
	elif cleared:
		reward_line = "FIRST VISIT REWARD  ·  CLAIMED"
	var reward_y := 658.0 if is_battle else 574.0
	_text(SANS, reward_line, Rect2(content_x, reward_y, content_width, 18.0),
		CAMPAIGN_DETAIL_META_FONT_SIZE, accent)
	if not is_battle:
		var claim_note := "Choose one offer; a resolved event cannot be claimed again." if kind == "event" else "One-time coin claim; no battle is required."
		_text_wrap(SANS, claim_note, Rect2(content_x, 607.0, content_width, 42.0),
			CAMPAIGN_DETAIL_SUPPORT_FONT_SIZE, MUTED, 2)
	if is_battle:
		var earned_stars := int(game.stars.get(str(stage["id"]), 0))
		_text(SANS, "BEST SURVIVOR RATING", Rect2(content_x, 686.0, 190.0, 18.0),
			CAMPAIGN_DETAIL_META_FONT_SIZE, MUTED)
		for star in range(3):
			draw_texture_rect(STAR_ICON, Rect2(content_x + 210.0 + star * 34.0, 682.0, 27.0, 27.0), false,
					Color(1, 1, 1, 1.0 if star < earned_stars else 0.18))
	var frontier_label := "JUMP TO FRONTIER" if frontier >= 0 else "MAIN ROAD COMPLETE"
	if frontier >= 0 and game.campaign_stage_is_optional_route(frontier):
		frontier_label = "JUMP TO OPTIONAL PATH"
	if kind == "event":
		if cleared:
			_draw_button(CAMPAIGN_ENTER_RECT, "EVENT RESOLVED", false)
		else:
			var aid_reward := GAME_STATE.CAMPAIGN_EVENT_AID_BASE + biome_index * 5
			var toll_reward := GAME_STATE.CAMPAIGN_EVENT_TOLL_BASE + biome_index * 10
			_draw_button(CAMPAIGN_EVENT_AID_RECT, "AID  +%d" % aid_reward, unlocked)
			_draw_button(CAMPAIGN_EVENT_TOLL_RECT, "COLLECT  +%d" % toll_reward, unlocked)
	else:
		var action_label := _campaign_battle_action_label(index)
		if not is_battle:
			action_label = "CLAIM CACHE" if kind == "treasure" else "REST AT CAMP"
			if cleared:
				action_label = "ROUTE RESOLVED"
		_draw_button(CAMPAIGN_ENTER_RECT, action_label, unlocked and (is_battle or not cleared))
	_draw_button(CAMPAIGN_FRONTIER_RECT, frontier_label, frontier >= 0)
	_draw_button(CAMPAIGN_EDIT_DECK_RECT, "EDIT YOUR DECK", false)
	if notice != "":
		_text_wrap(SANS, notice, Rect2(content_x, 900.0, content_width, 34.0), 9, Color("e6ad94"), 2)

func _draw_desktop_campaign() -> void:
	if campaign_selected_stage < 0 or campaign_selected_stage >= GAME_STATE.STAGES.size():
		var frontier := game.campaign_next_stage()
		campaign_selected_stage = frontier if frontier >= 0 else maxi(0, GAME_STATE.STAGES.size() - 1)
	_draw_campaign_map()
	if not campaign_biome_open or campaign_zoom_active:
		return
	if campaign_selected_biome < 0 or campaign_selected_biome >= GAME_STATE.CAMPAIGN_BIOMES.size():
		return
	var biome: Dictionary = GAME_STATE.CAMPAIGN_BIOMES[campaign_selected_biome]
	var accent := Color(str(biome["tint"]))
	_draw_button(CAMPAIGN_BACK_RECT, "‹  BACK TO WORLD MAP", false)
	_text(SANS, "WORLD MAP  >  BIOME %02d: %s" % [campaign_selected_biome + 1,
			str(biome["name"]).to_upper()], Rect2(206, 204, 940, 18), 11, accent)
	var biome_cleared := _campaign_biome_cleared_count(campaign_selected_biome)
	_text(SANS, "%d / %d NODES CLEARED" % [biome_cleared, GAME_STATE.CAMPAIGN_NODES_PER_BIOME],
			Rect2(206, 250, 300, 16), 9, GOLD)
	var progress_track := Rect2(206, 274, 332, 6)
	draw_rect(progress_track, Color("091116", 0.84))
	if biome_cleared > 0:
		draw_rect(Rect2(progress_track.position,
				Vector2(progress_track.size.x * float(biome_cleared) / float(GAME_STATE.CAMPAIGN_NODES_PER_BIOME),
						progress_track.size.y)), Color(accent, 0.92))
	draw_rect(progress_track, Color(GOLD, 0.48), false, 1.0)
	_draw_campaign_details(campaign_selected_stage)

func _campaign_enter_stage(index: int) -> void:
	if not game.campaign_stage_unlocked(index):
		notice = "That node is sealed. Clear a connected route first."
		return
	if not game.campaign_stage_is_battle(index):
		if game.campaign_stage_kind(index) == "event":
			notice = "Choose how to resolve this event."
			return
		_campaign_resolve_action(index)
		return
	if not game.deck_ready():
		notice = "Select exactly eight units in your deck first."
		return
	if battle.start(game, index):
		stage_index = index
		battle_arena_tier = -1
		battle_dungeon_id = ""
		battle_dungeon_floor = -1
		_reset_battle_reward()
		_transition_to("battle")
		_fx_battle_entry(GOLD)
		notice = ""
	else:
		notice = "This campaign node cannot be entered yet."

func _campaign_resolve_action(index: int, choice: String = "") -> void:
	var result: Dictionary = game.resolve_campaign_node(index, choice)
	if not bool(result.get("ok", false)):
		notice = str(result.get("error", "The campaign action could not be resolved."))
		return
	var reward := int(result.get("reward", 0))
	if bool(result.get("first_clear", false)):
		notice = "Route resolved. +%d coins." % reward
		var source := CAMPAIGN_ENTER_RECT.get_center()
		if choice == "aid":
			source = CAMPAIGN_EVENT_AID_RECT.get_center()
		elif choice == "toll":
			source = CAMPAIGN_EVENT_TOLL_RECT.get_center()
		_fx_page_reward(source, GOLD, "gold")
		if fx != null:
			fx.coins(_page_fx_pos(source), Vector2(1560, 46), 4)
		AudioManager.play_sfx("coin_reward")
	else:
		notice = "This route has already been resolved."
	queue_redraw()

func _deck_filtered_units() -> Array:
	# Collection entries honour Black Deck RE's dual filters: CardType kind
	# (all/hero/units) plus AttackType mode (all/melee/ranged). The hero is
	# kept whenever the kind allows it and is never attack-filtered out.
	var entries: Array = []
	if deck_kind in ["all", "hero"]:
		entries.append(GAME_STATE.HERO)
	if deck_kind in ["all", "units"]:
		for unit in game.all_units():
			if deck_filter == "melee" and unit["type"] != "melee":
				continue
			if deck_filter == "ranged" and unit["type"] != "ranged":
				continue
			entries.append(unit)
	return entries


func _deck_lineup() -> Array:
	# Battle order: the selected eight units in selection order.
	var out: Array = []
	for id in game.selected:
		var unit := game.unit_by_id(id)
		if not unit.is_empty():
			out.append(unit)
	return out


func _deck_grid_rect(slot: int) -> Rect2:
	# One compact eight-card formation rail at the foot of the Deck page.
	var col := slot % 8
	var row := int(slot / 8)
	return Rect2(DECK_GRID_ORIGIN + Vector2(
			float(col) * (DECK_GRID_CARD.x + DECK_GRID_GAP.x),
			float(row) * (DECK_GRID_CARD.y + DECK_GRID_GAP.y)), DECK_GRID_CARD)


func _deck_coll_rect(slot: int) -> Rect2:
	# Two-row, six-column collection page (page coordinates).
	var col := slot % COLL_COLUMNS
	var row := int(slot / COLL_COLUMNS)
	return Rect2(COLL_ORIGIN + Vector2(
			float(col) * (COLL_CARD.x + COLL_GAP),
			float(row) * (COLL_CARD.y + COLL_ROW_GAP)), COLL_CARD)


func _deck_page_count(units: Array) -> int:
	return maxi(1, ceili(float(units.size()) / float(COLL_PAGE)))


func _deck_kind_filter_rect(index: int) -> Rect2:
	return Rect2(DECK_KIND_ROW.position + Vector2(float(index) * DECK_FILTER_CHIP_STEP, 0.0),
			DECK_FILTER_CHIP_SIZE)


func _deck_attack_filter_rect(index: int) -> Rect2:
	return Rect2(DECK_ATTACK_ROW.position + Vector2(float(index) * DECK_FILTER_CHIP_STEP, 0.0),
			DECK_FILTER_CHIP_SIZE)


func _deck_keyboard_focus_targets() -> Array[Dictionary]:
	var targets: Array[Dictionary] = []
	if modal != "deck" or card_info_open:
		return targets
	for slot in range(mini(8, _deck_lineup().size())):
		var unit: Dictionary = _deck_lineup()[slot]
		targets.append({
			"key": "lineup:%s" % str(unit.get("id", "")),
			"kind": "lineup_card",
			"rect": _deck_grid_rect(slot),
			"slot": slot,
			"id": str(unit.get("id", "")),
		})
	var collection := _deck_filtered_units()
	var page_count := _deck_page_count(collection)
	deck_page = clampi(deck_page, 0, page_count - 1)
	var page_start := deck_page * COLL_PAGE
	var visible_count := mini(COLL_PAGE, maxi(0, collection.size() - page_start))
	for slot in range(visible_count):
		var unit: Dictionary = collection[page_start + slot]
		targets.append({
			"key": "collection:%s" % str(unit.get("id", "")),
			"kind": "collection_card",
			"rect": _deck_coll_rect(slot),
			"slot": slot,
			"id": str(unit.get("id", "")),
		})
	for index in range(3):
		targets.append({
			"key": "kind:%d" % index,
			"kind": "kind_filter",
			"rect": _deck_kind_filter_rect(index),
			"index": index,
		})
		targets.append({
			"key": "attack:%d" % index,
			"kind": "attack_filter",
			"rect": _deck_attack_filter_rect(index),
			"index": index,
		})
	if deck_page > 0:
		targets.append({
			"key": "page:previous",
			"kind": "page_previous",
			"rect": DECK_COLL_PAGE_BACK_RECT,
		})
	if deck_page < page_count - 1:
		targets.append({
			"key": "page:next",
			"kind": "page_next",
			"rect": DECK_COLL_PAGE_NEXT_RECT,
		})
	targets.append({
		"key": "view:artifacts",
		"kind": "view_artifacts",
		"rect": DECK_VIEW_ARTIFACTS_RECT,
	})
	targets.append({
		"key": "view:campaign",
		"kind": "view_campaign",
		"rect": DECK_VIEW_CAMPAIGN_RECT,
	})
	return targets


func _deck_keyboard_focus_begin() -> void:
	var targets := _deck_keyboard_focus_targets()
	if targets.is_empty():
		deck_keyboard_focus = false
		deck_focus_index = 0
		return
	shell_keyboard_focus = false
	shell_focus_return_valid = false
	deck_keyboard_focus = true
	deck_focus_index = 0
	deck_focus_return_valid = false


func _deck_keyboard_focus_move(direction: int) -> void:
	var targets := _deck_keyboard_focus_targets()
	if targets.is_empty():
		deck_keyboard_focus = false
		deck_focus_index = 0
		return
	deck_focus_index = posmod(deck_focus_index + direction, targets.size())


func _deck_keyboard_focus_restore(target_key: String, fallback_index: int) -> void:
	if modal != "deck" or card_info_open:
		deck_keyboard_focus = false
		deck_focus_index = 0
		return
	var targets := _deck_keyboard_focus_targets()
	if targets.is_empty():
		deck_keyboard_focus = false
		deck_focus_index = 0
		return
	deck_focus_index = clampi(fallback_index, 0, targets.size() - 1)
	for index in range(targets.size()):
		if str(targets[index].get("key", "")) == target_key:
			deck_focus_index = index
			break
	deck_keyboard_focus = true


func _deck_restore_keyboard_focus_after_detail() -> void:
	if not deck_focus_return_valid:
		return
	var return_key := deck_focus_return_key
	var return_index := deck_focus_return_index
	deck_focus_return_valid = false
	deck_focus_return_key = ""
	_deck_keyboard_focus_restore(return_key, return_index)


func _deck_keyboard_focus_activate() -> void:
	var targets := _deck_keyboard_focus_targets()
	if targets.is_empty():
		deck_keyboard_focus = false
		deck_focus_index = 0
		return
	deck_focus_index = clampi(deck_focus_index, 0, targets.size() - 1)
	var target: Dictionary = targets[deck_focus_index]
	var target_key := str(target.get("key", ""))
	var target_rect: Rect2 = target.get("rect", Rect2())
	var target_kind := str(target.get("kind", ""))
	var previous_index := deck_focus_index
	if target_kind in ["lineup_card", "collection_card"]:
		deck_focus_return_valid = true
		deck_focus_return_index = previous_index
		deck_focus_return_key = target_key
		_desktop_deck_click(target_rect.get_center())
		if card_info_open:
			deck_keyboard_focus = false
			card_info_keyboard_focus = false
			card_info_focus_index = 0
		else:
			deck_focus_return_valid = false
			deck_focus_return_key = ""
			_deck_keyboard_focus_restore(target_key, previous_index)
		return
	_desktop_deck_click(target_rect.get_center())
	if modal == "deck":
		_deck_keyboard_focus_restore(target_key, previous_index)


func _deck_keyboard_focus_rect() -> Rect2:
	var targets := _deck_keyboard_focus_targets()
	if targets.is_empty():
		return Rect2()
	deck_focus_index = clampi(deck_focus_index, 0, targets.size() - 1)
	return targets[deck_focus_index].get("rect", Rect2())


func _deck_keyboard_hint_copy() -> String:
	if deck_keyboard_focus:
		return "D-PAD / ARROWS / TAB MOVE  ·  A / ENTER SELECT  ·  X / F EXIT"
	return "F / CONTROLLER X: FOCUS FORMATION, COLLECTION AND FILTERS"


func _draw_deck_keyboard_focus() -> void:
	if not deck_keyboard_focus:
		return
	var focus_rect := _deck_keyboard_focus_rect()
	if focus_rect.size.x <= 0.0 or focus_rect.size.y <= 0.0:
		return
	draw_rect(focus_rect.grow(5.0), Color("071119", 0.96), false, 4.0)
	draw_rect(focus_rect.grow(3.0), Color(TEAL, 0.98), false, 2.0)


# --- Card info window (pass-11 A): details, skill, equipment, upgrade ------
# Black Deck CardInfoPopUp / SkillInfoPopUp / ArtifactUpgradeWindow concepts,
# re-skinned: click a card -> window, click skill/relic -> info sub-popup.

func _ci_window() -> Rect2:
	return Rect2(330, 140, 1260, 800)


func _ci_close() -> Rect2:
	# Inside the ornate window's title bar (between the frame corners).
	return Rect2(_ci_window().end.x - 184, _ci_window().position.y + 16, 44, 40)


func _hg_close() -> Rect2:
	# Shared close button for the history and guide overlays.
	return Rect2(1127, 236, 44, 40)


func _draw_window_chrome(box: Rect2, title: String, close_rect: Rect2, ornate: bool = true, bar_tint: Color = Color.WHITE) -> void:
	# Reusable modern modal sheet: compact title row, quiet border and a clear
	# text close button. The supplied close hit rectangle remains authoritative.
	var panel_radius := 18 if ornate else 14
	_draw_modern_surface(box, Color("0d1922", 0.985), Color("718791", 0.50), panel_radius, 1)
	var header := Rect2(box.position + Vector2(1.0, 1.0), Vector2(box.size.x - 2.0, 62.0))
	var accent := TEAL if bar_tint == Color.WHITE else bar_tint
	_draw_modern_surface(header, Color("14232c", 0.98), Color(accent, 0.34), 14, 1)
	draw_line(Vector2(header.position.x + 18.0, header.end.y - 1.0),
			Vector2(header.end.x - 18.0, header.end.y - 1.0), Color(accent, 0.34), 1.0)
	if title != "":
		var title_rect := Rect2(box.position.x + 26.0, box.position.y + 17.0,
				box.size.x - 150.0, 30.0)
		_text_fit(SERIF_BOLD, title, title_rect, 21, 13, INK)
	if close_rect.size.x >= 8.0:
		var hovered := _hovered(close_rect)
		_draw_modern_surface(close_rect,
				Color("263740") if hovered else Color("19262f"),
				Color(TEAL, 0.70) if hovered else Color("72858e", 0.52), 10, 1)
		var center := close_rect.get_center()
		var mark_color := Color("f0e8d9") if not hovered else Color("a5e4e5")
		draw_line(center + Vector2(-6.0, -6.0), center + Vector2(6.0, 6.0), mark_color, 2.0, true)
		draw_line(center + Vector2(6.0, -6.0), center + Vector2(-6.0, 6.0), mark_color, 2.0, true)

func _escape_hint_rect(panel: Rect2, close_rect: Rect2) -> Rect2:
	# Reserve a stable keycap slot left of the close affordance in modal bars.
	return Rect2(close_rect.position.x - 108.0, panel.position.y + 18.0, 100.0, 28.0)


func _draw_escape_hint(panel: Rect2, close_rect: Rect2) -> void:
	var hint := _escape_hint_rect(panel, close_rect)
	_draw_modern_surface(hint, Color("0c1720", 0.94), Color("60737e", 0.42), 9, 1)
	var keycap := Rect2(hint.position + Vector2(5.0, 4.0), Vector2(34.0, 20.0))
	_draw_modern_surface(keycap, Color("20303a"), Color(TEAL, 0.36), 5, 1)
	_text(SANS, "ESC", Rect2(keycap.position.x, keycap.position.y + 3.0,
			keycap.size.x, 13.0), 8, Color("b9e5e6"), HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "TO CLOSE", Rect2(hint.position.x + 43.0, hint.position.y + 6.0,
			hint.size.x - 47.0, 15.0), 8, Color("aab8bd"), HORIZONTAL_ALIGNMENT_CENTER)

func _ci_equipment_panel() -> Rect2:
	return Rect2(760, 322, 370, 374)


func _ci_progression_panel() -> Rect2:
	return Rect2(1145, 322, 405, 374)


func _ci_skill_box() -> Rect2:
	return Rect2(1161, 362, 373, 116)


func _ci_rank_upgrade() -> Rect2:
	return Rect2(1161, 490, 373, 42)


func _ci_skill_upgrade() -> Rect2:
	return Rect2(1161, 540, 373, 42)


func _ci_slot(i: int) -> Rect2:
	var column := i % 2
	var row := int(i / 2)
	return Rect2(776.0 + float(column) * 174.0, 388.0 + float(row) * 64.0, 166.0, 58.0)


func _ci_relic_page_back() -> Rect2:
	return Rect2(1050, 338, 24, 24)


func _ci_relic_page_next() -> Rect2:
	return Rect2(1080, 338, 24, 24)


func _ci_skill_popup() -> Rect2:
	return Rect2(540, 250, 840, 540)


func _ci_art_popup() -> Rect2:
	return Rect2(540, 180, 840, 680)


func _ci_pop_close(box: Rect2) -> Rect2:
	return Rect2(box.end.x - 184, box.position.y + 14, 40, 36)


func _ci_lineup_earlier() -> Rect2:
	return Rect2(776, 770, 180, 44)


func _ci_lineup_later() -> Rect2:
	return Rect2(976, 770, 180, 44)


func _ci_lineup_remove() -> Rect2:
	return Rect2(776, 826, 380, 40)


func _ci_lineup_add() -> Rect2:
	return Rect2(776, 776, 380, 52)


func _ci_lineup_summon() -> Rect2:
	return Rect2(776, 770, 380, 52)


func _ci_art_upgrade() -> Rect2:
	return Rect2(580, 630, 380, 56)


func _ci_art_equip() -> Rect2:
	return Rect2(980, 630, 360, 56)


func _open_card_info(id: String) -> void:
	card_info_open = true
	card_info_id = id
	card_info_skill = false
	card_info_artifact = ""
	card_info_artifact_page = 0
	card_info_keyboard_focus = false
	card_info_focus_index = 0
	card_info_focus_return_valid = false
	card_info_focus_return_index = 0
	notice = ""


func _ci_owned_relics() -> Array:
	var out: Array = []
	for artifact in GAME_STATE.ARTIFACTS:
		var aid := str(artifact["id"])
		if game.artifacts_owned.has(aid):
			out.append(aid)
	return out


func _ci_set_pieces(card_id: String, set_name: String) -> int:
	var n := 0
	for artifact in GAME_STATE.ARTIFACTS:
		if str(artifact.get("set", "")) == set_name and str(game.equipment.get(str(artifact["id"]), "")) == card_id:
			n += 1
	return n


func _fit_font_size(
	font: Font,
	value: String,
	max_width: float,
	preferred_size: int,
	minimum_size: int = 9
) -> int:
	# Measure shared action/value labels before draw_string's width clipping can crop live text.
	var size := maxi(1, preferred_size)
	var floor_size := mini(size, maxi(1, minimum_size))
	while size > floor_size:
		var measured_width := font.get_string_size(
			value, HORIZONTAL_ALIGNMENT_LEFT, -1, size
		).x
		if measured_width <= max_width:
			break
		size -= 1
	return size


func _text_fit(
	font: Font,
	value: String,
	rect: Rect2,
	preferred_size: int,
	minimum_size: int,
	color: Color,
	alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT
) -> void:
	var fitted_size := _fit_font_size(
		font, value, maxf(1.0, rect.size.x), preferred_size, minimum_size
	)
	_text(font, value, rect, fitted_size, color, alignment)


func _split_text_token(
	font: Font,
	token: String,
	max_width: float,
	font_size: int
) -> Array[String]:
	# Keep long IDs/names readable when a single unspaced token exceeds its box.
	var chunks: Array[String] = []
	var current := ""
	for character_index in range(token.length()):
		var character := token.substr(character_index, 1)
		var candidate := current + character
		var measured_width := font.get_string_size(
			candidate, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size
		).x
		if current != "" and measured_width > max_width:
			chunks.append(current)
			current = character
		else:
			current = candidate
	if current != "":
		chunks.append(current)
	return chunks


func _wrap_text_layout(
	font: Font,
	value: String,
	max_width: float,
	font_size: int,
	max_lines: int
) -> Dictionary:
	var lines: Array[String] = []
	if max_width <= 0.0 or font_size <= 0 or max_lines <= 0:
		return {"lines": lines, "truncated": false}
	var current := ""
	var normalized_value := value.replace("\n", " ").replace("\t", " ")
	var words: PackedStringArray = normalized_value.split(" ", false)
	for word_index in range(words.size()):
		var chunks := _split_text_token(font, words[word_index], max_width, font_size)
		for chunk_index in range(chunks.size()):
			var chunk: String = chunks[chunk_index]
			if chunk_index == 0 and current != "":
				var candidate := current + " " + chunk
				var candidate_width := font.get_string_size(
					candidate, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size
				).x
				if candidate_width <= max_width:
					current = candidate
				else:
					lines.append(current)
					current = ""
					if lines.size() >= max_lines:
						return {"lines": lines, "truncated": true}
					current = chunk
			else:
				current = chunk
			if chunk_index < chunks.size() - 1:
				lines.append(current)
				current = ""
				if lines.size() >= max_lines:
					return {"lines": lines, "truncated": true}
	if current != "" and lines.size() < max_lines:
		lines.append(current)
	return {"lines": lines, "truncated": false}


func _text_wrap(
	font: Font,
	value: String,
	rect: Rect2,
	font_size: int,
	color: Color,
	max_lines: int = 4
) -> void:
	# draw_string clips instead of wrapping; fit whole words and split only when
	# one unbroken token cannot fit. Cap line count by both height and the caller.
	if rect.size.x <= 0.0 or rect.size.y <= 0.0 or font_size <= 0 or max_lines <= 0:
		return
	var line_step := float(font_size + 6)
	var height_lines := maxi(1, floori((rect.size.y + 6.0) / line_step))
	var visible_lines: int = mini(max_lines, height_lines)
	var layout := _wrap_text_layout(font, value, rect.size.x, font_size, visible_lines)
	var lines: Array = layout["lines"]
	if bool(layout["truncated"]) and not lines.is_empty():
		var last_line := str(lines[lines.size() - 1])
		var ellipsis_candidate := last_line + "…"
		var ellipsis_width := font.get_string_size(
			ellipsis_candidate, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size
		).x
		while last_line != "" and ellipsis_width > rect.size.x:
			last_line = last_line.substr(0, last_line.length() - 1)
			ellipsis_candidate = last_line + "…"
			ellipsis_width = font.get_string_size(
				ellipsis_candidate, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size
			).x
		if ellipsis_width <= rect.size.x:
			lines[lines.size() - 1] = ellipsis_candidate
	for line_index in range(lines.size()):
		var y := rect.position.y + float(line_index) * line_step
		var line_rect := Rect2(rect.position.x, y, rect.size.x, line_step)
		_text(font, str(lines[line_index]), line_rect, font_size, color)


func _draw_card_info_window() -> void:
	var unit := game.unit_by_id(card_info_id)
	if unit.is_empty() or card_info_id == str(GAME_STATE.HERO["id"]):
		card_info_open = false
		return
	var id := card_info_id
	var owned: bool = game.owned.has(id)
	var selected: bool = game.selected.has(id)
	var rarity := str(unit.get("rarity", "common"))
	var glow: Color = RARITY_COLORS.get(rarity, RARITY_COLORS["common"])
	draw_rect(Rect2(0, 0, 1920, 1080), Color(0.02, 0.04, 0.05, 0.74))
	var win := _ci_window()
	_draw_window_chrome(win, "CARD DETAILS - " + str(unit["name"]).to_upper(), _ci_close())
	_draw_escape_hint(win, _ci_close())
	# Left: the card itself. Artwork is fitted to the real transparent well,
	# not the outer card bounds, so the metal frame always remains on top.
	var frame_rect := Rect2(400, 230, 320, 440)
	var frame_key := "unit-" + rarity
	var frame: Texture2D = CARD_FRAMES.get(frame_key, UNIT_FRAME)
	var portrait := _card_frame_aperture(frame_rect, frame_key)
	draw_rect(portrait, Color("17282d"))
	_draw_art_cover(_unit_portrait(id), portrait)
	draw_texture_rect(frame, frame_rect, false)
	_draw_frame_beam(frame_rect, glow, _rarity_tier(rarity))
	var card_stats_panel := Rect2(370, 682, 380, 178)
	_draw_modern_surface(card_stats_panel, Color("0c1820", 0.97), Color(glow, 0.42), 14, 1)
	draw_line(Vector2(card_stats_panel.position.x + 18.0, card_stats_panel.position.y + 1.0),
			Vector2(card_stats_panel.end.x - 18.0, card_stats_panel.position.y + 1.0), Color(glow, 0.44), 1.0)
	_text(SANS, "STRENGTH", Rect2(400, 694, 320, 16), 10, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SERIF_BOLD, "%d trained  \u2192  %d effective" % [int(unit["strength"]), int(game.modified_card(unit)["strength"])], Rect2(370, 714, 380, 24), 15, TEAL, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "CARD RANK %d / %d  \u00b7  DRILL LEVEL %d" % [game.card_rank(id), game.CARD_RANK_MAX, game.unit_level(id) + 1], Rect2(400, 750, 320, 20), 11, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	var meta := str(unit["type"]).to_upper()
	if unit.has("element"):
		meta += "  \u00b7  " + str(unit["element"]).to_upper()
	_text(SANS, meta, Rect2(400, 780, 320, 18), 11, glow, HORIZONTAL_ALIGNMENT_CENTER)
	if unit.has("family"):
		_text(SANS, str(unit["family"]).to_upper() + " FAMILY", Rect2(400, 804, 320, 18), 11, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "RARITY", Rect2(410, 826, 78, 18), 10, MUTED)
	_draw_rarity_stars(Vector2(604, 835), rarity, 14.0, 3.0)
	# Right: name, skill, equipment collection and lineup controls.
	var detail_header := Rect2(760, 222, 790, 88)
	_draw_modern_surface(detail_header, Color("101f28", 0.96), Color("728791", 0.40), 12, 1)
	draw_rect(Rect2(detail_header.position.x + 1.0, detail_header.position.y + 16.0,
			3.0, detail_header.size.y - 32.0), Color(glow, 0.82))
	_text_fit(SERIF_BOLD, str(unit["name"]), Rect2(790, 234, 604, 38), 30, 18, INK if owned else MUTED)
	var ownership_label := "SEALED"
	if owned:
		ownership_label = "IN LINEUP #%d" % (game.selected.find(id) + 1) if selected else "OWNED"
	var ownership_fill := Color("30291c", 0.94) if not owned else (Color("15373d", 0.96) if selected else Color("17262e", 0.96))
	var ownership_border := Color(GOLD, 0.58) if not owned else (Color(TEAL, 0.72) if selected else Color("82949b", 0.52))
	_draw_modern_surface(Rect2(1410, 236, 126, 28), ownership_fill, ownership_border, 9, 1)
	_text_fit(SANS, ownership_label, Rect2(1414, 243, 118, 15), 10, 8,
			Color("ecd6a6") if not owned else (Color("9fe3dc") if selected else Color("c1cccd")),
			HORIZONTAL_ALIGNMENT_CENTER)
	var line2 := rarity.to_upper() + "  \u00b7  " + str(unit["type"]).to_upper()
	if unit.has("element"):
		line2 += "  \u00b7  " + str(unit["element"]).to_upper()
	if unit.has("family"):
		line2 += "  \u00b7  %s FAMILY" % str(unit["family"]).to_upper()
	_text(SANS, line2, Rect2(760, 282, 790, 18), 12, glow)
	var equipment_panel := _ci_equipment_panel()
	_draw_box(equipment_panel, Color("0b161b"), Color(GOLD, 0.4))
	_text(SERIF_BOLD, "EQUIPMENT COLLECTION", Rect2(776, 338, 210, 20), 13, Color("e4d5b2"))
	var relics := _ci_owned_relics()
	var relic_page_count := maxi(1, ceili(float(relics.size()) / float(game.MAX_ARTIFACTS_PER_CARD)))
	card_info_artifact_page = clampi(card_info_artifact_page, 0, relic_page_count - 1)
	var relic_page_start: int = card_info_artifact_page * int(game.MAX_ARTIFACTS_PER_CARD)
	_text_fit(SANS, "EQUIPPED %d / %d  ·  OWNED %d" % [
			game.equipped_count(id), game.MAX_ARTIFACTS_PER_CARD, relics.size()],
			Rect2(776, 361, 250, 16), 10, 8, MUTED)
	var can_relic_page_back := card_info_artifact_page > 0
	var can_relic_page_next := card_info_artifact_page < relic_page_count - 1
	_draw_box(_ci_relic_page_back(), Color("294044") if can_relic_page_back else Color("111b20"),
			Color(GOLD, 0.7 if can_relic_page_back else 0.2))
	_draw_box(_ci_relic_page_next(), Color("294044") if can_relic_page_next else Color("111b20"),
			Color(GOLD, 0.7 if can_relic_page_next else 0.2))
	_text(SANS, "%d / %d" % [card_info_artifact_page + 1, relic_page_count],
			Rect2(991, 342, 52, 16), 9, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "‹", _ci_relic_page_back(), 15, GOLD if can_relic_page_back else MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "›", _ci_relic_page_next(), 15, GOLD if can_relic_page_next else MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	draw_line(Vector2(equipment_panel.position.x + 16.0, 382.0),
			Vector2(equipment_panel.end.x - 16.0, 382.0), Color("91a5ab", 0.22), 1.0)
	for i in range(game.MAX_ARTIFACTS_PER_CARD):
		var slot := _ci_slot(i)
		var relic_index: int = relic_page_start + i
		if relic_index < relics.size():
			var aid := str(relics[relic_index])
			var art: Dictionary = game.artifact_by_id(aid)
			var art_rarity := str(art.get("rarity", "common"))
			var owner_id := str(game.equipment.get(aid, ""))
			var on_card := owner_id == id
			var ownership_line := "EQUIPPED HERE" if on_card else ("EQUIPPED ELSEWHERE" if owner_id != "" else "OWNED  ·  READY")
			var border := Color(RARITY_COLORS.get(art_rarity, GOLD), 0.85 if _hovered(slot) else 0.52)
			if card_info_artifact == aid:
				border = Color(GOLD, 0.95)
			_draw_box(slot, Color("101a20"), border)
			draw_texture_rect(_relic_icon(aid, ICONS["forge"]),
					Rect2(slot.position + Vector2(5, 8), Vector2(42, 42)), false)
			var level := int(game.upgrades.get(aid, 0))
			var name_width := 106.0 if level == 0 else 78.0
			_text_fit(SANS, str(art.get("name", "Unknown Relic")),
					Rect2(slot.position.x + 52, slot.position.y + 8, name_width, 18), 11, 8, INK)
			_text_fit(SANS, ownership_line, Rect2(slot.position.x + 52, slot.position.y + 34, 106, 14),
					9, 7, TEAL if on_card else (GOLD if owner_id == "" else MUTED))
			if level > 0:
				draw_rect(Rect2(slot.end.x - 27, slot.position.y + 5, 22, 16), Color("071115", 0.92))
				_text(SANS, "+%d" % level, Rect2(slot.end.x - 27, slot.position.y + 6, 22, 14), 8, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		else:
			_draw_box(slot, Color("0a1216"), Color(GOLD, 0.42 if _hovered(slot) else 0.2))
			_text(SANS, "+", Rect2(slot.position.x + 5, slot.position.y + 8, 36, 38), 22, Color(GOLD, 0.5), HORIZONTAL_ALIGNMENT_CENTER)
			_text(SANS, "EMPTY", Rect2(slot.position.x + 48, slot.position.y + 8, 108, 16), 10, MUTED)
			_text_fit(SANS, "BUY OR FIND A RELIC", Rect2(slot.position.x + 48, slot.position.y + 30, 108, 14),
					9, 7, Color(MUTED, 0.8))
	_text_fit(SANS, "Inspect a relic for its effect, set bonus, and actions.",
			Rect2(776, 590, 338, 24), 10, 8, MUTED)

	var progression_panel := _ci_progression_panel()
	_draw_box(progression_panel, Color("0b161b"), Color(GOLD, 0.4))
	_text(SERIF_BOLD, "SKILL & PROGRESSION", Rect2(1161, 338, 373, 20), 13, Color("e4d5b2"))
	var sbox := _ci_skill_box()
	_draw_box(sbox, Color("101a20"), Color(GOLD, 0.75 if _hovered(sbox) else 0.4))
	var skill: Dictionary = game.skill_for(unit)
	var sname := str(skill["name"])
	if SKILL_ICON_PATHS.has(sname):
		var skill_icon_path: String = str(SKILL_ICON_PATHS[sname])
		draw_texture_rect(_lazy_texture(skill_icon_path, ICONS["forge"]),
				Rect2(sbox.position + Vector2(12, 14), Vector2(46, 46)), false)
	elif str(skill.get("element", "")) != "" and ICONS.has(str(skill["element"])):
		draw_texture_rect(ICONS[str(skill["element"])],
				Rect2(sbox.position + Vector2(12, 14), Vector2(46, 46)), false)
	_text_fit(SANS, "SKILL  ·  %s  ·  LEVEL %d / %d" % [
			sname, game.card_skill_level(id), game.CARD_SKILL_MAX_LEVEL],
			Rect2(sbox.position.x + 68, sbox.position.y + 12, 292, 20), 12, 9, GOLD)
	_text_fit(SANS, game.card_skill_effect_summary(id),
			Rect2(sbox.position.x + 68, sbox.position.y + 38, 292, 32), 12, 9, TEAL)
	var pips := ""
	for p in range(game.passive_slots(rarity)):
		pips += "●"
	for p in range(3 - game.passive_slots(rarity)):
		pips += "○"
	_text_fit(SANS, "PASSIVE SLOTS  " + pips, Rect2(sbox.position.x + 12, sbox.position.y + 86, 185, 16),
			10, 8, MUTED)
	_text(SANS, "DETAILS ›", Rect2(sbox.position.x + 222, sbox.position.y + 86, 138, 16),
			10, GOLD if _hovered(sbox) else MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	var rank_cost := game.card_rank_upgrade_cost(id)
	var rank_label := "RANK MAX" if rank_cost < 0 else "RANK %d  →  %d  ·  %d COINS" % [game.card_rank(id), game.card_rank(id) + 1, rank_cost]
	if not owned:
		rank_label = "OWN TO UPGRADE RANK"
	_draw_button(_ci_rank_upgrade(), rank_label, owned and rank_cost >= 0 and game.coins >= rank_cost)
	var skill_cost := game.card_skill_upgrade_cost(id)
	var skill_label := "NO INNATE SKILL"
	if game.card_has_innate_skill(id):
		skill_label = "SKILL MAX" if skill_cost < 0 else "SKILL %d  →  %d  ·  %d COINS" % [game.card_skill_level(id), game.card_skill_level(id) + 1, skill_cost]
	if not owned:
		skill_label = "OWN TO TRAIN SKILL"
	_draw_button(_ci_skill_upgrade(), skill_label, owned and skill_cost >= 0 and game.coins >= skill_cost)
	_text_fit(SANS, "Rank raises strength; skill training improves its innate effect.",
			Rect2(1161, 596, 373, 24), 11, 9, MUTED)
	_draw_box(Rect2(760, 716, 790, 164), Color("0b161b"), Color(GOLD, 0.4))
	if not owned:
		_text(SANS, "SEALED \u2014 AVAILABLE THROUGH THE SUMMON RITE", Rect2(776, 738, 758, 18), 12, MUTED)
		_draw_button(_ci_lineup_summon(), "OPEN SUMMON RITE", true)
	elif selected:
		_text(SANS, "IN LINEUP AS #%d OF 8" % (game.selected.find(id) + 1), Rect2(776, 738, 758, 18), 13, GOLD)
		_draw_button(_ci_lineup_earlier(), "\u2039 EARLIER", false)
		_draw_button(_ci_lineup_later(), "LATER \u203a", false)
		_draw_button(_ci_lineup_remove(), "REMOVE FROM LINEUP", false)
	else:
		_text(SANS, "NOT IN LINEUP  \u00b7  %d / 8 SELECTED" % game.selected.size(), Rect2(776, 742, 758, 18), 13, MUTED)
		_draw_button(_ci_lineup_add(), "ADD TO LINEUP", true)
	_text_fit(SANS, "TAB / D-PAD FOCUS  ·  ENTER / A SELECT  ·  ESC / B BACK",
			Rect2(372, 894, 360, 18), 9, 8, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	if notice != "":
		_text_fit(SANS, notice, Rect2(760, 894, 790, 20), 12, 9, Color("e6ad94"))
	if card_info_skill:
		_draw_card_info_skill()
	if card_info_artifact != "":
		_draw_card_info_artifact()
	_draw_card_info_keyboard_focus()


func _draw_card_info_skill() -> void:
	var unit := game.unit_by_id(card_info_id)
	if unit.is_empty():
		card_info_skill = false
		return
	var rarity := str(unit.get("rarity", "common"))
	var glow: Color = RARITY_COLORS.get(rarity, RARITY_COLORS["common"])
	var skill: Dictionary = game.skill_for(unit)
	var sname := str(skill["name"])
	var box := _ci_skill_popup()
	draw_rect(Rect2(0, 0, 1920, 1080), Color(0.01, 0.02, 0.03, 0.5))
	_draw_window_chrome(box, "SKILL DETAIL", _ci_pop_close(box))
	_draw_escape_hint(box, _ci_pop_close(box))
	var icon_plate := Rect2(box.position.x + 40, box.position.y + 70, 128, 128)
	_draw_box(icon_plate, Color("0a1419"), Color(glow, 0.7))
	if SKILL_ICON_PATHS.has(sname):
		var skill_icon_path: String = str(SKILL_ICON_PATHS[sname])
		draw_texture_rect(_lazy_texture(skill_icon_path, ICONS["forge"]),
				Rect2(icon_plate.position + Vector2(14, 14), Vector2(100, 100)), false)
	elif str(skill.get("element", "")) != "" and ICONS.has(str(skill["element"])):
		draw_texture_rect(ICONS[str(skill["element"])], Rect2(icon_plate.position + Vector2(14, 14), Vector2(100, 100)), false)
	else:
		_text(SANS, "?", Rect2(icon_plate.position.x, icon_plate.position.y + 26, 128, 70), 48, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SERIF_BOLD, sname, Rect2(box.position.x + 196, box.position.y + 78, 580, 36), 28, INK)
	var chip := str(skill.get("element", "")).to_upper()
	if chip == "":
		chip = "PASSIVE"
	else:
		chip += " SKILL"
	_text(SANS, chip, Rect2(box.position.x + 196, box.position.y + 126, 580, 20), 13, glow)
	_text(SANS, "INNATE  \u00b7  %s CARD" % rarity.to_upper(), Rect2(box.position.x + 196, box.position.y + 156, 580, 18), 11, MUTED)
	_text_wrap(SANS, game.card_skill_effect_summary(card_info_id), Rect2(box.position.x + 40, box.position.y + 240, 760, 120), 17, INK, 4)
	draw_rect(Rect2(box.position.x + 40, box.position.y + 350, 760, 1), Color(GOLD, 0.3))
	var level_line := "CARD SKILL LEVEL  %d / %d  ·  UPGRADE FROM CARD DETAIL" % [
			game.card_skill_level(card_info_id), game.CARD_SKILL_MAX_LEVEL]
	if sname == "NONE":
		level_line = "NO INNATE SKILL  ·  SKILL UPGRADES UNAVAILABLE"
	_text(SANS, level_line, Rect2(box.position.x + 40, box.position.y + 372, 760, 18), 12, MUTED)
	var pips := ""
	for p in range(game.passive_slots(rarity)):
		pips += "\u25cf"
	for p in range(3 - game.passive_slots(rarity)):
		pips += "\u25cb"
	_text(SANS, "PASSIVE SLOTS  " + pips + "   ·   EQUIPMENT FILLS THEM", Rect2(box.position.x + 40, box.position.y + 404, 760, 18), 12, TEAL)
	if sname == "NONE":
		_text(SANS, "This card relies on relics for extra power.", Rect2(box.position.x + 40, box.position.y + 448, 760, 18), 12, MUTED)
	_text_fit(SANS, "TAB / D-PAD FOCUS  ·  ENTER / A SELECT  ·  ESC / B BACK",
			Rect2(box.position.x + 40, box.end.y - 26.0, 760, 16), 9, 8, MUTED,
			HORIZONTAL_ALIGNMENT_CENTER)


func _draw_card_info_artifact() -> void:
	var aid := card_info_artifact
	var art: Dictionary = game.artifact_by_id(aid)
	var unit := game.unit_by_id(card_info_id)
	if art.is_empty() or unit.is_empty():
		card_info_artifact = ""
		return
	var box := _ci_art_popup()
	draw_rect(Rect2(0, 0, 1920, 1080), Color(0.01, 0.02, 0.03, 0.5))
	_draw_window_chrome(box, "RELIC DETAIL", _ci_pop_close(box))
	_draw_escape_hint(box, _ci_pop_close(box))
	var art_rarity := str(art.get("rarity", "common"))
	var glow: Color = RARITY_COLORS.get(art_rarity, RARITY_COLORS["common"])
	var on_card: bool = str(game.equipment.get(aid, "")) == card_info_id
	var level := int(game.upgrades.get(aid, 0))
	var cost := game.upgrade_cost(aid)
	var icon_plate := Rect2(box.position.x + 40, box.position.y + 64, 140, 140)
	_draw_box(icon_plate, Color("0a1419"), Color(glow, 0.7))
	draw_texture_rect(_relic_icon(aid, ICONS["forge"]), Rect2(icon_plate.position + Vector2(15, 15), Vector2(110, 110)), false)
	_text(SERIF_BOLD, str(art["name"]), Rect2(box.position.x + 210, box.position.y + 70, 580, 34), 26, INK)
	_text(SANS, art_rarity.to_upper() + " RELIC  \u00b7  SET " + str(art.get("set", "")).to_upper(), Rect2(box.position.x + 210, box.position.y + 112, 580, 18), 12, glow)
	_text_wrap(SANS, game.artifact_effect_label(art, level), Rect2(box.position.x + 210, box.position.y + 144, 580, 60), 15, TEAL, 3)
	_text(SANS, "UPGRADE LEVEL", Rect2(box.position.x + 40, box.position.y + 236, 300, 16), 11, MUTED)
	_text(SERIF_BOLD, "+%d" % level, Rect2(box.position.x + 40, box.position.y + 258, 90, 40), 32, GOLD)
	for p in range(game.MAX_UPGRADE):
		var pip := Rect2(box.position.x + 140.0 + float(p) * 34.0, box.position.y + 268, 26, 26)
		var pip_active := p < level
		_draw_modern_surface(pip, Color("594624") if pip_active else Color("101d25"),
				Color(GOLD, 0.78 if pip_active else 0.34), 8, 1)
		if pip_active:
			draw_circle(pip.get_center(), 3.0, Color("fff0c6", 0.88))
	_text(SANS, "MAX +%d" % game.MAX_UPGRADE, Rect2(box.position.x + 260, box.position.y + 268, 300, 20), 12, MUTED)
	draw_rect(Rect2(box.position.x + 40, box.position.y + 320, 760, 1), Color(GOLD, 0.3))
	var set_name := str(art.get("set", ""))
	var pieces := _ci_set_pieces(card_info_id, set_name)
	_text(SANS, "SET  \u00b7  %s  \u00b7  %d WORN ON THIS CARD" % [set_name.to_upper(), pieces], Rect2(box.position.x + 40, box.position.y + 340, 760, 18), 13, glow)
	var set_label := game.set_ability_label(set_name, pieces)
	if set_label != "":
		_text(SANS, set_label, Rect2(box.position.x + 40, box.position.y + 368, 760, 18), 13, TEAL)
	else:
		_text(SANS, "Wear two pieces of this set on one card to activate its bonus.", Rect2(box.position.x + 40, box.position.y + 368, 760, 18), 12, MUTED)
	if on_card:
		_text(SANS, "EQUIPPED ON THIS CARD", Rect2(box.position.x + 40, box.position.y + 410, 760, 18), 13, GOLD)
	elif str(game.equipment.get(aid, "")) != "":
		var owner: Dictionary = game.unit_by_id(str(game.equipment.get(aid, "")))
		_text(SANS, "EQUIPPED ON  %s" % str(owner.get("name", "another card")).to_upper(), Rect2(box.position.x + 40, box.position.y + 410, 760, 18), 13, MUTED)
	else:
		_text(SANS, "IN COLLECTION  \u00b7  NOT EQUIPPED", Rect2(box.position.x + 40, box.position.y + 410, 760, 18), 13, MUTED)
	var afford: bool = cost >= 0 and game.coins >= cost
	_draw_button(_ci_art_upgrade(), ("UPGRADE  \u00b7  %d COINS" % cost) if cost >= 0 else "MAX LEVEL", cost >= 0 and afford)
	var can_equip: bool = bool(game.owned.has(card_info_id)) or on_card
	var equip_label := "UNEQUIP" if on_card else ("EQUIP" if can_equip else "OWN CARD FIRST")
	_draw_button(_ci_art_equip(), equip_label, can_equip)
	if cost >= 0:
		_text(SANS, "COST %d COINS  \u00b7  YOU HOLD %d" % [cost, game.coins], Rect2(box.position.x + 40, box.position.y + 528, 760, 18), 12, GOLD if afford else Color("e6ad94"))
	else:
		_text(SANS, "THIS RELIC IS AT MAXIMUM LEVEL", Rect2(box.position.x + 40, box.position.y + 528, 760, 18), 12, MUTED)
	_text_fit(SANS, "TAB / D-PAD FOCUS  ·  ENTER / A SELECT  ·  ESC / B BACK",
			Rect2(box.position.x + 40, box.end.y - 26.0, 760, 16), 9, 8, MUTED,
			HORIZONTAL_ALIGNMENT_CENTER)


func _desktop_card_info_click(pos: Vector2) -> void:
	# Sub-popup: relic detail (topmost layer).
	if card_info_artifact != "":
		var box := _ci_art_popup()
		if _ci_pop_close(box).has_point(pos) or not box.has_point(pos):
			card_info_artifact = ""
			return
		var aid := card_info_artifact
		if _ci_art_upgrade().has_point(pos):
			var cost := game.upgrade_cost(aid)
			if cost < 0:
				notice = "This relic is at maximum level."
			elif game.upgrade_artifact(aid):
				notice = "Relic upgraded to +%d." % int(game.upgrades.get(aid, 0))
				_fx_page_spend(_ci_art_upgrade().get_center(), cost, 4)
				_fx_page_reward(_ci_art_upgrade().get_center(), GOLD, "gold")
			elif not game.last_save_ok:
				notice = "Could not save; upgrade unchanged."
			else:
				notice = "Not enough coins. Win battles to earn more."
			return
		if _ci_art_equip().has_point(pos):
			var was_equipped := str(game.equipment.get(aid, "")) == card_info_id
			if not game.owned.has(card_info_id) and not was_equipped:
				notice = "Add this unit to your collection before equipping relics."
				return
			if game.toggle_artifact(aid, card_info_id):
				notice = "Equipment saved." if game.last_save_ok else "Could not save on this device."
				if was_equipped:
					_fx_page_ping(_ci_art_equip().get_center(), Color("b9c7c1"), 96.0)
				else:
					_fx_page_reward(_ci_art_equip().get_center(), Color("8fd0c4"), "teal")
			elif not game.last_save_ok:
				notice = "Could not save; equipment unchanged."
			else:
				notice = "This card has no free relic slots."
			return
		return
	# Sub-popup: skill detail.
	if card_info_skill:
		var sbox := _ci_skill_popup()
		if _ci_pop_close(sbox).has_point(pos) or not sbox.has_point(pos):
			card_info_skill = false
		return
	# Base window: close on X or outside; everything else stays inside.
	if _ci_close().has_point(pos) or not _ci_window().has_point(pos):
		card_info_open = false
		return
	if _ci_rank_upgrade().has_point(pos):
		var rank_cost := game.card_rank_upgrade_cost(card_info_id)
		var rank_result: Dictionary = game.upgrade_card_rank(card_info_id)
		if bool(rank_result.get("ok", false)):
			notice = "Card rank increased to %d." % int(rank_result.get("rank", 1))
			_fx_page_spend(_ci_rank_upgrade().get_center(), rank_cost, 4)
			_fx_page_reward(_ci_rank_upgrade().get_center(), GOLD, "gold")
		else:
			notice = str(rank_result.get("error", "Card rank could not be upgraded."))
		queue_redraw()
		return
	if _ci_skill_upgrade().has_point(pos):
		var skill_cost := game.card_skill_upgrade_cost(card_info_id)
		var skill_result: Dictionary = game.upgrade_card_skill(card_info_id)
		if bool(skill_result.get("ok", false)):
			notice = "Card skill increased to level %d." % int(skill_result.get("level", 0))
			_fx_page_spend(_ci_skill_upgrade().get_center(), skill_cost, 4)
			_fx_page_reward(_ci_skill_upgrade().get_center(), TEAL, "teal")
		else:
			notice = str(skill_result.get("error", "Card skill could not be upgraded."))
		queue_redraw()
		return
	if _ci_skill_box().has_point(pos):
		var skill_parent_targets := _card_info_focus_targets()
		card_info_focus_return_index = skill_parent_targets.find(_ci_skill_box())
		card_info_focus_return_valid = card_info_focus_return_index >= 0
		card_info_skill = true
		notice = ""
		_fx_page_ping(_ci_skill_box().get_center(), TEAL, 112.0)
		return
	var relics := _ci_owned_relics()
	var relic_page_count := maxi(1, ceili(float(relics.size()) / float(game.MAX_ARTIFACTS_PER_CARD)))
	if _ci_relic_page_back().has_point(pos):
		card_info_artifact_page = maxi(0, card_info_artifact_page - 1)
		return
	if _ci_relic_page_next().has_point(pos):
		card_info_artifact_page = mini(relic_page_count - 1, card_info_artifact_page + 1)
		return
	var relic_page_start: int = card_info_artifact_page * int(game.MAX_ARTIFACTS_PER_CARD)
	for i in range(game.MAX_ARTIFACTS_PER_CARD):
		if _ci_slot(i).has_point(pos):
			var relic_index: int = relic_page_start + i
			if relic_index < relics.size():
				var relic_parent_targets := _card_info_focus_targets()
				card_info_focus_return_index = relic_parent_targets.find(_ci_slot(i))
				card_info_focus_return_valid = card_info_focus_return_index >= 0
				card_info_artifact = str(relics[relic_index])
				notice = ""
				_fx_page_ping(_ci_slot(i).get_center(), GOLD, 96.0)
			else:
				notice = "This inventory tile is empty. Find a relic in the Market or on a dungeon road."
			return
	if not game.owned.has(card_info_id):
		if _ci_lineup_summon().has_point(pos):
			card_info_open = false
			_navigate("summon")
			notice = "Seek sealed units at the Summon rite."
		return
	var id := card_info_id
	if game.selected.has(id):
		if _ci_lineup_earlier().has_point(pos):
			if game.move_unit(id, -1):
				notice = "Lineup order saved."
				var moved_to: int = game.selected.find(id)
				if moved_to >= 0:
					_fx_page_ping(_deck_grid_rect(moved_to).get_center(), TEAL, 118.0)
			else:
				notice = "Already at the front of the lineup." if game.last_save_ok else "Could not save; lineup unchanged."
			return
		if _ci_lineup_later().has_point(pos):
			if game.move_unit(id, 1):
				notice = "Lineup order saved."
				var moved_to: int = game.selected.find(id)
				if moved_to >= 0:
					_fx_page_ping(_deck_grid_rect(moved_to).get_center(), TEAL, 118.0)
			else:
				notice = "Already at the end of the lineup." if game.last_save_ok else "Could not save; lineup unchanged."
			return
		if _ci_lineup_remove().has_point(pos):
			if game.toggle_unit(id):
				notice = "Lineup saved." if game.last_save_ok else "Could not save on this device."
				_fx_page_ping(_ci_lineup_remove().get_center(), Color("b9c7c1"), 104.0)
			else:
				notice = "Could not save; lineup unchanged."
			return
	elif _ci_lineup_add().has_point(pos):
		if game.toggle_unit(id):
			notice = "Lineup saved." if game.last_save_ok else "Could not save on this device."
			var unit_slot: int = game.selected.find(id)
			var feedback_point := _ci_lineup_add().get_center()
			if unit_slot >= 0:
				feedback_point = _deck_grid_rect(unit_slot).get_center()
			_fx_page_reward(feedback_point, TEAL, "teal")
		else:
			notice = "Remove a unit before adding another." if game.last_save_ok else "Could not save; lineup unchanged."
		return


func _deck_k(delay: float) -> float:
	# First-entry stagger (oil-ui): hero leads, cards follow at 60ms steps.
	# Reduced motion or a non-deck visit lands everything instantly.
	if game.reduced_motion or deck_entrance < 0.0:
		return 1.0
	return ease(clampf((elapsed - deck_entrance - delay) / 0.3, 0.0, 1.0), -1.6)


func _deck_push(rect: Rect2, k: float, key: String, allow_hover: bool = true) -> bool:
	# Pass-10 A1: actionable cards grow slightly on hover. Static profile art
	# can opt out so it never advertises a click target it does not have.
	# Entrance easing remains separate from that interaction cue.
	var target := 1.0
	if allow_hover and k >= 0.999 and _hovered(rect):
		target = 1.045
	var cur := float(deck_hover_scales.get(key, 1.0))
	cur = lerpf(cur, target, 1.0 - exp(-deck_draw_dt * 16.0))
	deck_hover_scales[key] = cur
	var s := (0.94 + 0.06 * k) * cur
	var dy := (1.0 - k) * 26.0
	if absf(s - 1.0) < 0.002 and absf(dy) < 0.01:
		return false
	var c := rect.get_center()
	# Pure scale about the centre + entrance rise, COMPOSED with the page
	# transform the rest of the screen draws under — otherwise the card
	# jumps ~130px right the moment hover engages (bug reported in review).
	var page_origin := PAGE_CENTER_OFFSET + Vector2(_transition_content_offset(), 0.0)
	draw_set_transform(page_origin + c * (1.0 - s) + Vector2(0, dy), 0.0, Vector2(s, s))
	return true


func _deck_pop(pushed: bool) -> void:
	if pushed:
		# Restore the page transform (content offset included).
		draw_set_transform(PAGE_CENTER_OFFSET + Vector2(_transition_content_offset(), 0))


func _rarity_tier(rarity: String) -> int:
	# common..legendary -> beam tier 1..5 (0 = no beam).
	var order := ["common", "uncommon", "rare", "epic", "legendary"]
	return order.find(rarity.to_lower()) + 1


func _draw_frame_beam(rect: Rect2, color: Color, tier: int) -> void:
	# The rarity light is rendered by fx_director as pooled ADDITIVE GLOW
	# SPRITES driven by the C++ FrameBeam core - no canvas vector drawing.
	# This only registers the frame rect, colour, tier and the current
	# draw transform (handles page offset, reveal tilt and scale).
	if tier < 1 or fx == null:
		return
	fx.frame_beam(rect, color, tier, get_canvas_transform())


func _deck_gloss(rect: Rect2) -> void:
	# Pointer-following sheen: a soft light band + the lit edge nearest the
	# pointer (oil-ui radial sheen, flattened for CanvasItem drawing).
	if game.reduced_motion or not _hovered(rect):
		return
	var m := get_local_mouse_position()
	if page_draw_active:
		m -= PAGE_CENTER_OFFSET
	var n := clampf((m.x - rect.get_center().x) / (rect.size.x * 0.5), -1.0, 1.0)
	var band_x := rect.get_center().x + n * rect.size.x * 0.3 - 24.0
	draw_rect(Rect2(band_x, rect.position.y, 48.0, rect.size.y), Color(1, 1, 1, 0.045))
	var edge_x := rect.end.x if n > 0.0 else rect.position.x
	draw_line(Vector2(edge_x, rect.position.y), Vector2(edge_x, rect.end.y),
			Color(GOLD, 0.45), 2.0)

func _draw_desktop_deck() -> void:
	# Reference-led composition: the filtered collection occupies the main
	# left field, the fixed leader profile anchors the right rail, and the eight
	# battle positions form a compact footer row. Input rectangles are colocated
	# with their visible controls below.
	var deck_backdrop := _lazy_texture(DECK_ARCHIVE_BACKDROP_PATH, WORLD_WILDS)
	_draw_page_backdrop(deck_backdrop, false)
	deck_draw_dt = maxf(0.001, elapsed - deck_last_draw_t) if deck_last_draw_t >= 0.0 else 0.016
	deck_last_draw_t = elapsed
	if fx != null:
		fx.set_shimmer(Rect2(), null, false)

	var coll := _deck_filtered_units()
	var page_count := _deck_page_count(coll)
	deck_page = clampi(deck_page, 0, page_count - 1)
	var start := deck_page * COLL_PAGE
	var sealed := 0
	if deck_kind != "hero":
		for unit in game.all_units():
			if deck_filter != "all" and str(unit["type"]) != deck_filter:
				continue
			if not game.owned.has(str(unit["id"])):
				sealed += 1

	_draw_modern_surface(DECK_COLLECTION_PANEL, Color("09151d", 0.88), Color("748992", 0.42), 18, 1)
	_draw_modern_surface(DECK_COLLECTION_HEADER,
			Color("14242d", 0.98), Color("718790", 0.48), 11, 1)
	_text(SERIF_BOLD, "COLLECTION", Rect2(218, 160, 148, 24), 15, Color("e6d6b2"))
	_text_fit(SANS, "%d CARDS  ·  %d SEALED" % [coll.size(), sealed],
			Rect2(374, 163, 500, 18), 11, 9, Color("aab9bd"))
	_text(SANS, "PAGE %d / %d" % [deck_page + 1, page_count],
			Rect2(1242, 165, 144, 16), 10, MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	_draw_button(DECK_COLL_PAGE_BACK_RECT, "\u2039", deck_page > 0)
	_draw_button(DECK_COLL_PAGE_NEXT_RECT, "\u203a", deck_page < page_count - 1)
	_draw_deck_filters()

	var visible_count := mini(COLL_PAGE, maxi(0, coll.size() - start))
	for slot in range(visible_count):
		var card_rect := _deck_coll_rect(slot)
		var s_k := _deck_k(0.55 + 0.025 * float(slot))
		var s_pushed := _deck_push(card_rect, s_k, "coll:" + str(coll[start + slot]["id"]))
		_draw_coll_card(coll[start + slot], card_rect)
		_deck_gloss(card_rect)
		_deck_pop(s_pushed)

	var hero_pushed := _deck_push(HERO_PANEL, _deck_k(0.0), "hero", false)
	_draw_deck_hero()
	_deck_pop(hero_pushed)

	_draw_modern_surface(DECK_LINEUP_PANEL, Color("09151d", 0.88), Color("748992", 0.42), 16, 1)
	_draw_modern_surface(DECK_LINEUP_HEADER, Color("14242d", 0.98), Color("718790", 0.44), 10, 1)
	_text(SANS, "FORMATION", Rect2(218, 811, 220, 18), 11, Color("8bd7d9"))
	var ready := game.deck_ready()
	var lineup_status := ("READY FOR BATTLE  ·  %d / 8 UNITS" % game.selected.size()) if ready \
			else ("SELECT EXACTLY EIGHT  ·  %d / 8" % game.selected.size())
	_text_fit(SANS, lineup_status, Rect2(460, 811, 620, 18), 11, 9,
			Color("8fd9d3") if ready else Color("e59c84"))
	_draw_button(DECK_VIEW_ARTIFACTS_RECT, "EQUIP RELICS  ·  E", false)
	_draw_button(DECK_VIEW_CAMPAIGN_RECT, "VIEW CAMPAIGN", true)

	var lineup := _deck_lineup()
	for slot in range(8):
		var rect := _deck_grid_rect(slot)
		var k := _deck_k(0.12 + 0.06 * float(slot))
		var pushed := false
		if slot < lineup.size():
			pushed = _deck_push(rect, k, "grid:" + str(lineup[slot]["id"]))
			_draw_deck_card(lineup[slot], rect)
			_deck_gloss(rect)
		else:
			pushed = _deck_push(rect, k, "empty:%d" % slot)
			_draw_modern_surface(rect, Color("0c171e", 0.88), Color("73858d", 0.35), 10, 1)
			draw_line(Vector2(rect.position.x + 12.0, rect.position.y + 2.0),
					Vector2(rect.end.x - 12.0, rect.position.y + 2.0), Color("8da0a5", 0.42), 1.0)
			_text(SANS, "+", Rect2(rect.position.x, rect.position.y + 18.0, rect.size.x, 30.0),
					22, Color("a8b7bb", 0.62), HORIZONTAL_ALIGNMENT_CENTER)
			_text_fit(SANS, "OPEN SLOT", Rect2(rect.position.x + 6.0, rect.position.y + 51.0,
					rect.size.x - 12.0, 16.0), 9, 8, Color("91a2a8"), HORIZONTAL_ALIGNMENT_CENTER)
		_deck_pop(pushed)

	if notice != "" and not deck_keyboard_focus:
		_text_fit(SANS, notice, DECK_KEYBOARD_HINT_RECT, 12, 9, Color("e6ad94"),
				HORIZONTAL_ALIGNMENT_CENTER)
	else:
		_text_fit(SANS, _deck_keyboard_hint_copy(), DECK_KEYBOARD_HINT_RECT,
				10, 8, Color("aebfc5"), HORIZONTAL_ALIGNMENT_CENTER)
	_draw_deck_keyboard_focus()

func _deck_grid_earlier_rect(rect: Rect2) -> Rect2:
	return Rect2(rect.position + Vector2(102.0, 4.0), Vector2(18.0, 18.0))


func _deck_grid_later_rect(rect: Rect2) -> Rect2:
	return Rect2(rect.position + Vector2(126.0, 4.0), Vector2(18.0, 18.0))


func _draw_deck_card(unit: Dictionary, rect: Rect2) -> void:
	# Small formation rail cards keep identity and strength visible while the
	# reorder arrows remain explicit, separate controls inside the same card.
	var id: String = str(unit["id"])
	var rarity := str(unit.get("rarity", "common"))
	var glow: Color = RARITY_COLORS.get(rarity, RARITY_COLORS["common"])
	var hover := _hovered(rect)
	_draw_modern_surface(rect, Color("172b34") if hover else Color("101c24"),
			Color(glow, 0.72 if hover else 0.42), 9, 1)
	draw_rect(Rect2(rect.position.x + 10.0, rect.position.y + 1.0,
			rect.size.x - 20.0, 2.0), Color(glow, 0.66 if hover else 0.40))

	var art_rect := Rect2(rect.position + Vector2(6.0, 23.0), Vector2(44.0, 50.0))
	_draw_modern_surface(art_rect, Color("0a151b"), Color(glow, 0.40), 5, 1)
	_draw_portrait(unit, art_rect)
	var frame_key := "unit-" + rarity
	var frame: Texture2D = CARD_FRAMES.get(frame_key, UNIT_FRAME)
	draw_texture_rect(frame, art_rect, false)
	_draw_frame_beam(rect, glow, _rarity_tier(rarity))

	var badge := Rect2(rect.position + Vector2(5.0, 4.0), Vector2(31.0, 16.0))
	_draw_modern_surface(badge, Color("08141a", 0.94), Color(glow, 0.55), 6, 1)
	_text(SANS, "#%d" % (game.selected.find(id) + 1),
			Rect2(badge.position.x, badge.position.y + 1.0, badge.size.x, 14.0), 9, glow,
			HORIZONTAL_ALIGNMENT_CENTER)
	var earlier := _deck_grid_earlier_rect(rect)
	var later := _deck_grid_later_rect(rect)
	_draw_modern_surface(earlier, Color("172832") if _hovered(earlier) else Color("0d1920"),
			Color("81979d", 0.52), 6, 1)
	_draw_modern_surface(later, Color("172832") if _hovered(later) else Color("0d1920"),
			Color("81979d", 0.52), 6, 1)
	_text(SANS, "\u2039", earlier, 12, Color("d2d9d5"), HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "\u203a", later, 12, Color("d2d9d5"), HORIZONTAL_ALIGNMENT_CENTER)

	var info_x := rect.position.x + 56.0
	var info_width := rect.size.x - 62.0
	_text_wrap(SERIF_BOLD, str(unit.get("name", "Unknown")),
			Rect2(info_x, rect.position.y + 22.0, info_width, 27.0), 10, INK, 2)
	var type_line := str(unit.get("type", "unit")).to_upper()
	if unit.has("element"):
		type_line += "  \u00b7  " + str(unit["element"]).to_upper()
	elif unit.get("passive", "") == "regenerate":
		type_line += "  \u00b7  REGEN +1"
	_text_fit(SANS, type_line, Rect2(info_x, rect.position.y + 49.0, info_width, 12.0),
			8, 7, MUTED)
	_text_fit(SANS, "STR %d" % int(game.modified_card(unit)["strength"]),
			Rect2(info_x, rect.position.y + 62.0, info_width, 14.0), 11, 9, glow)

func _draw_coll_card(unit: Dictionary, rect: Rect2) -> void:
	# Tall collection tiles make the portrait the primary scan target, with
	# compact live identity and ownership details grouped on the lower rail.
	var id: String = str(unit["id"])
	var is_leader: bool = id == str(GAME_STATE.HERO["id"])
	var owned: bool = game.owned.has(id) or is_leader
	var selected: bool = game.selected.has(id) or is_leader
	var rarity := str(unit.get("rarity", "common"))
	var glow: Color = RARITY_COLORS.get(rarity, RARITY_COLORS["common"])
	var hover := _hovered(rect)
	var edge := Color(TEAL, 0.90) if selected else Color(glow, 0.62 if hover else 0.38)
	var fill := Color("152a33") if hover else Color("0e1b23")
	_draw_modern_surface(rect, fill, edge, 11, 1)
	var art_rect := Rect2(rect.position + Vector2(6.0, 6.0), Vector2(rect.size.x - 12.0, 154.0))
	_draw_modern_surface(art_rect, Color("071119"), Color(glow, 0.42), 8, 1)
	if id == str(GAME_STATE.HERO["id"]):
		_draw_art_cover(HERO_PORTRAIT, art_rect)
	else:
		_draw_art_cover(_unit_portrait(id), art_rect)
	var frame_key := ("hero-" if id == str(GAME_STATE.HERO["id"]) else "unit-") + rarity
	var frame: Texture2D = CARD_FRAMES.get(frame_key, UNIT_FRAME)
	draw_texture_rect(frame, art_rect, false)
	if not owned:
		draw_rect(art_rect.grow(-2.0), Color(0.02, 0.04, 0.05, 0.40))
		draw_texture_rect(LOCK_ICON,
				Rect2(art_rect.get_center() - Vector2(17.0, 17.0), Vector2(34.0, 34.0)), false)
	if selected:
		var selected_badge := Rect2(art_rect.position + Vector2(7.0, 7.0), Vector2(76.0, 20.0))
		_draw_modern_surface(selected_badge, Color("0b3033", 0.97), Color(TEAL, 0.86), 7, 1)
		var selected_label := "LEADER" if is_leader else "SELECTED  #%d" % (game.selected.find(id) + 1)
		_text_fit(SANS, selected_label,
				Rect2(selected_badge.position.x + 2.0, selected_badge.position.y + 2.0,
						selected_badge.size.x - 4.0, 16.0), 8, 7, Color("b9eeea"),
					HORIZONTAL_ALIGNMENT_CENTER)

	draw_line(Vector2(rect.position.x + 10.0, rect.position.y + 166.0),
			Vector2(rect.end.x - 10.0, rect.position.y + 166.0), Color("8da2a8", 0.24), 1.0)
	var name_color := INK if owned else Color("a5b0b3")
	_text_wrap(SERIF_BOLD, str(unit.get("name", "Unknown")),
			Rect2(rect.position.x + 10.0, rect.position.y + 171.0, rect.size.x - 20.0, 28.0),
			13, name_color, 2)
	var type_line := str(unit.get("type", "unit")).to_upper()
	if unit.has("element"):
		type_line += "  \u00b7  " + str(unit["element"]).to_upper()
	elif unit.get("passive", "") == "regenerate":
		type_line += "  \u00b7  REGEN +1"
	_text_fit(SANS, type_line, Rect2(rect.position.x + 10.0, rect.position.y + 199.0,
			rect.size.x - 20.0, 14.0), 9, 7, MUTED)
	_text_fit(SERIF_BOLD, "STR  %d" % int(game.modified_card(unit)["strength"]),
			Rect2(rect.position.x + 10.0, rect.position.y + 214.0, 94.0, 18.0),
			13, 10, glow if owned else MUTED)
	_text_fit(SANS, rarity.to_upper(), Rect2(rect.position.x + 108.0, rect.position.y + 216.0,
			rect.size.x - 118.0, 14.0), 8, 7, glow, HORIZONTAL_ALIGNMENT_RIGHT)
	if not owned:
		var sealed_badge := Rect2(rect.position.x + rect.size.x - 74.0, rect.position.y + 230.0, 64.0, 13.0)
		_draw_modern_surface(sealed_badge, Color("25241f", 0.94), Color("b19767", 0.52), 6, 1)
		_text(SANS, "SEALED", sealed_badge, 7, Color("d0bd98"), HORIZONTAL_ALIGNMENT_CENTER)
	_draw_frame_beam(rect, glow, _rarity_tier(rarity))

func _draw_deck_hero() -> void:
	# The fixed leader profile occupies the right rail, matching the reference's
	# portrait-first hierarchy while keeping every value live from game state.
	var rect := HERO_PANEL
	_draw_modern_surface(rect, Color("0b171f", 0.96), Color("899da4", 0.52), 18, 1)
	_draw_frame_beam(rect, GOLD, _rarity_tier(str(GAME_STATE.HERO["rarity"])))
	_text(SANS, "FIXED LEADER", Rect2(rect.position.x + 20.0, rect.position.y + 12.0,
			rect.size.x - 40.0, 18.0), 10, Color("8bd7d9"), HORIZONTAL_ALIGNMENT_CENTER)

	var art := Rect2(rect.position.x + 18.0, rect.position.y + 36.0, rect.size.x - 36.0, 318.0)
	_draw_modern_surface(art, Color("0a141a"), Color(GOLD, 0.58), 11, 1)
	_draw_art_cover(HERO_PORTRAIT, art.grow(-2.0))
	var name_rect := Rect2(rect.position.x + 18.0, rect.position.y + 361.0, rect.size.x - 36.0, 32.0)
	_text_fit(SERIF_BOLD, str(GAME_STATE.HERO["name"]).to_upper(), name_rect,
			22, 15, Color("eee2cb"), HORIZONTAL_ALIGNMENT_CENTER)
	var rarity := str(GAME_STATE.HERO.get("rarity", "rare"))
	_text_fit(SANS, "LEADER  ·  MELEE  ·  " + rarity.to_upper(),
			Rect2(rect.position.x + 20.0, rect.position.y + 394.0, rect.size.x - 40.0, 18.0),
			10, 8, Color("a9c2c6"), HORIZONTAL_ALIGNMENT_CENTER)

	var strength_well := Rect2(rect.position.x + 20.0, rect.position.y + 418.0, rect.size.x - 40.0, 42.0)
	_draw_modern_surface(strength_well, Color("13242d", 0.96), Color(GOLD, 0.48), 10, 1)
	_text(SANS, "STRENGTH", Rect2(strength_well.position.x + 14.0, strength_well.position.y + 12.0,
			112.0, 18.0), 10, MUTED)
	_text_fit(SERIF_BOLD, str(game.modified_card(GAME_STATE.HERO)["strength"]),
			Rect2(strength_well.position.x + 126.0, strength_well.position.y + 4.0,
					strength_well.size.x - 140.0, 34.0), 27, 18, GOLD, HORIZONTAL_ALIGNMENT_RIGHT)

	var ability := Rect2(rect.position.x + 18.0, rect.position.y + 472.0, rect.size.x - 36.0, 138.0)
	_draw_modern_surface(ability, Color("0d1a22", 0.97), Color("71868e", 0.42), 12, 1)
	draw_texture_rect(RALLY_ICON, Rect2(ability.position.x + 12.0, ability.position.y + 38.0, 48.0, 48.0), false)
	_text(SANS, "HERO ABILITY", Rect2(ability.position.x + 70.0, ability.position.y + 12.0,
			ability.size.x - 84.0, 16.0), 9, MUTED)
	_text(SERIF_BOLD, "RALLY", Rect2(ability.position.x + 70.0, ability.position.y + 32.0,
			ability.size.x - 84.0, 24.0), 17, Color("e6d6b2"))
	_text_fit(SANS, "+3 STRENGTH FOR FOUR TURNS", Rect2(ability.position.x + 70.0,
			ability.position.y + 59.0, ability.size.x - 84.0, 18.0), 11, 8, INK)
	_text_fit(SANS, "COOLDOWN 4  ·  START OF YOUR TURN",
			Rect2(ability.position.x + 70.0, ability.position.y + 84.0,
					ability.size.x - 84.0, 18.0), 9, 7, MUTED)

	_text_wrap(SANS, "Always leads the battle lineup and inspires nearby units down the Ashen Road.",
			Rect2(rect.position.x + 22.0, rect.position.y + 624.0, rect.size.x - 44.0, 54.0),
			11, MUTED, 3)
	draw_line(Vector2(rect.position.x + 22.0, rect.position.y + 730.0),
			Vector2(rect.end.x - 22.0, rect.position.y + 730.0), Color("92a7ae", 0.24), 1.0)
	var assigned := Rect2(rect.position.x + 20.0, rect.position.y + 750.0, rect.size.x - 40.0, 38.0)
	_draw_modern_surface(assigned, Color("15262e", 0.96), Color("80949b", 0.46), 10, 1)
	_text_fit(SANS, "ASSIGNED LEADER  ·  ALWAYS IN FORMATION", assigned,
			10, 8, Color("d8dfd5"), HORIZONTAL_ALIGNMENT_CENTER)

func _draw_deck_filter_chip(rect: Rect2, label: String, active: bool) -> void:
	var hovered := _hovered(rect)
	var fill := Color("183b40", 0.97) if active else Color("101c24", 0.88)
	var border := Color(TEAL, 0.76) if active else Color("6e838c", 0.42)
	var text_color := Color("dff4ef") if active else Color("aab9bd")
	if hovered and not active:
		fill = Color("1a3038", 0.96)
		border = Color("8ca2a9", 0.68)
		text_color = Color("e4ece8")
	_draw_modern_surface(rect, fill, border, 10, 1)
	if active:
		draw_line(Vector2(rect.position.x + 13.0, rect.end.y - 3.0),
				Vector2(rect.end.x - 13.0, rect.end.y - 3.0), Color(TEAL, 0.90), 2.0)
	_text(SANS, label, rect, 11, text_color, HORIZONTAL_ALIGNMENT_CENTER)


func _draw_deck_filters() -> void:
	# Kind and attack filters use the same compact segmented language as the
	# shared World page switch; the authored click rectangles stay unchanged.
	var kind_ids := ["all", "hero", "units"]
	var kind_labels := ["ALL", "HEROES", "UNITS"]
	var mode_ids := ["all", "melee", "ranged"]
	var mode_labels := ["ALL", "MELEE", "RANGED"]
	for index in range(3):
		var chip := _deck_kind_filter_rect(index)
		_draw_deck_filter_chip(chip, kind_labels[index], deck_kind == kind_ids[index])
	for index in range(3):
		var mode_chip := _deck_attack_filter_rect(index)
		_draw_deck_filter_chip(mode_chip, mode_labels[index], deck_filter == mode_ids[index])
	var divider_x := (DECK_KIND_ROW.end.x + DECK_ATTACK_ROW.position.x) * 0.5
	draw_line(Vector2(divider_x, DECK_KIND_ROW.position.y + 7.0),
			Vector2(divider_x, DECK_KIND_ROW.end.y - 7.0), Color("9bb0b6", 0.30), 1.0)

func _inventory_relics() -> Array:
	var relics: Array = []
	for artifact in GAME_STATE.ARTIFACTS:
		if game.artifacts_owned.has(str(artifact.get("id", ""))):
			relics.append(artifact)
	return relics


func _inventory_page_count(relic_count: int) -> int:
	return maxi(1, ceili(float(relic_count) / float(INVENTORY_PAGE_SIZE)))


func _inventory_card_rect(index: int) -> Rect2:
	var column := posmod(index, INVENTORY_GRID_COLUMNS)
	var row := int(floor(float(index) / float(INVENTORY_GRID_COLUMNS)))
	var origin := INVENTORY_CARD_ORIGIN + Vector2(
			float(column) * INVENTORY_CARD_STEP,
			float(row) * INVENTORY_CARD_ROW_STEP
	)
	return Rect2(origin, INVENTORY_CARD_SIZE)


func _inventory_card_content_rect(index: int, offset: Vector2, size: Vector2) -> Rect2:
	return Rect2(_inventory_card_rect(index).position + offset, size)


func _inventory_equip_rect(index: int) -> Rect2:
	return _inventory_card_content_rect(index, INVENTORY_CARD_EQUIP_OFFSET, INVENTORY_CARD_ACTION_SIZE)


func _inventory_upgrade_rect(index: int) -> Rect2:
	return _inventory_card_content_rect(index, INVENTORY_CARD_UPGRADE_OFFSET, INVENTORY_CARD_ACTION_SIZE)


func _inventory_equip_available(relic_id: String, card_id: String) -> bool:
	return str(game.equipment.get(relic_id, "")) == card_id \
			or game.equipped_count(card_id) < game.MAX_ARTIFACTS_PER_CARD


func _inventory_upgrade_available(relic_id: String) -> bool:
	var cost: int = game.upgrade_cost(relic_id)
	return cost >= 0 and game.coins >= cost


func _inventory_card_set(card_id: String, relics: Array) -> String:
	var equipped_progress: Dictionary = game.set_progress(card_id)
	var active_sets: Array = equipped_progress.keys()
	active_sets.sort()
	var selected_set := ""
	var selected_pieces := -1
	for set_value in active_sets:
		var set_name := str(set_value)
		var pieces: int = int(equipped_progress[set_name].get("pieces", 0))
		if pieces > selected_pieces:
			selected_set = set_name
			selected_pieces = pieces
	if selected_set != "":
		return selected_set
	for relic_value in relics:
		var relic: Dictionary = relic_value
		var set_name := str(relic.get("set", ""))
		if set_name != "":
			return set_name
	return "standard"


func _inventory_next_set_milestone(pieces: int, set_size: int) -> int:
	for milestone in [2, 3, 4]:
		if milestone > pieces and milestone <= set_size:
			return milestone
	return 0


func _inventory_rarity_counts(relics: Array) -> Dictionary:
	var counts := {}
	for rarity in GAME_STATE.RARITY_ORDER:
		counts[str(rarity)] = 0
	for item_value in relics:
		var item: Dictionary = item_value
		var rarity := str(item.get("rarity", "common"))
		counts[rarity] = int(counts.get(rarity, 0)) + 1
	return counts


func _inventory_rarity_star_count(rarity: String) -> int:
	return clampi(GAME_STATE.RARITY_ORDER.find(rarity) + 1, 1, GAME_STATE.RARITY_ORDER.size())


func _rarity_star_points(center: Vector2, radius: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for point_index in range(10):
		var angle := -PI * 0.5 + PI * float(point_index) / 5.0
		var point_radius := radius if point_index % 2 == 0 else radius * 0.46
		points.append(center + Vector2(cos(angle), sin(angle)) * point_radius)
	return points


func _draw_rarity_stars(center: Vector2, rarity: String, star_size: float, star_gap: float) -> void:
	var star_slots := GAME_STATE.RARITY_ORDER.size()
	var star_row_width := star_size * float(star_slots) + star_gap * float(star_slots - 1)
	var star_row_x := center.x - star_row_width * 0.5
	var filled_star_count := _inventory_rarity_star_count(rarity)
	for star_index in range(star_slots):
		var star_tint: Color = Color(0.38, 0.45, 0.50, 0.68)
		if star_index < filled_star_count:
			star_tint = RARITY_COLORS.get(rarity, GOLD)
		var star_center := Vector2(
				star_row_x + float(star_index) * (star_size + star_gap) + star_size * 0.5,
				center.y
		)
		var star_points := _rarity_star_points(star_center, star_size * 0.44)
		var star_outline := star_points.duplicate()
		star_outline.append(star_points[0])
		draw_colored_polygon(star_points, star_tint)
		draw_polyline(star_outline, Color("08131a", 0.94), 1.1, true)


func _inventory_set_size(set_name: String) -> int:
	var count := 0
	for artifact in GAME_STATE.ARTIFACTS:
		if str(artifact.get("set", "")) == set_name:
			count += 1
	return count


func _inventory_card_set_label(set_name: String, pieces: int, bonus_pct: int) -> String:
	var set_size := maxi(1, _inventory_set_size(set_name))
	var next_milestone := _inventory_next_set_milestone(pieces, set_size)
	if next_milestone > 0:
		if bonus_pct > 0:
			return "%s · %d/%d · +%d%% ACTIVE" % [
				str(GAME_STATE.SET_NAMES.get(set_name, set_name)), pieces, next_milestone, bonus_pct]
		var next_bonus := int(GAME_STATE.SET_BONUS_BY_PIECES.get(next_milestone, 0))
		return "%s · %d/%d · +%d%% NEXT" % [
			str(GAME_STATE.SET_NAMES.get(set_name, set_name)), pieces, next_milestone, next_bonus]
	return "%s · MAX BONUS +%d%% · %d PIECES" % [
			str(GAME_STATE.SET_NAMES.get(set_name, set_name)), bonus_pct, pieces]


func _inventory_ledger_row_layout(row_index: int) -> Dictionary:
	var ledger := INVENTORY_LEDGER_RECT
	var left := ledger.position.x + 30.0
	var width := ledger.size.x - 60.0
	var row_y := ledger.position.y + 57.0 + float(row_index) * 30.0
	var value_x := left + width * 0.66
	return {
		"icon": Rect2(left, row_y - 1.0, 22.0, 22.0),
		"label": Rect2(left + 30.0, row_y, width * 0.60 - 30.0, 22.0),
		"value": Rect2(value_x, row_y - 2.0, ledger.end.x - 24.0 - value_x, 24.0),
		"divider_y": row_y + 25.0,
	}


func _draw_inventory_ledger(relics: Array, card_id: String) -> void:
	var ledger := INVENTORY_LEDGER_RECT
	_draw_modern_surface(ledger, Color("0b1720", 0.96), Color("82969e", 0.54), 18, 1)
	var left := ledger.position.x + 30.0
	var width := ledger.size.x - 60.0
	var ledger_title_well := Rect2(left - 8.0, ledger.position.y + 10.0, 238.0, 34.0)
	_draw_modern_surface(ledger_title_well, Color("14242d", 0.98), Color("7c929a", 0.42), 10, 1)
	_text(SERIF_BOLD, "RELIC LEDGER", Rect2(left, ledger.position.y + 16.0, width, 26.0), 16, Color("e6d6b2"))
	draw_line(Vector2(left, ledger.position.y + 50.0),
			Vector2(ledger.end.x - 24.0, ledger.position.y + 50.0), Color("8fa4aa", 0.34), 1.0)

	var upgrades_bought := 0
	for upgrade_value in game.upgrades.values():
		upgrades_bought += int(upgrade_value)
	var stat_rows: Array[Dictionary] = [
		{"label": "RELICS RECOVERED", "value": "%d / %d" % [relics.size(), GAME_STATE.ARTIFACTS.size()]},
		{"label": "EQUIPPED", "value": str(game.equipment.size())},
		{"label": "UPGRADES BOUGHT", "value": str(upgrades_bought)},
		{"label": "COIN PURSE", "value": str(game.coins)},
	]
	for row_index in range(stat_rows.size()):
		var row: Dictionary = stat_rows[row_index]
		var row_layout: Dictionary = _inventory_ledger_row_layout(row_index)
		var icon_key := str(INVENTORY_LEDGER_ICONS[row_index])
		draw_texture_rect(ICONS[icon_key], row_layout["icon"], false, Color(1, 1, 1, 0.92))
		_text(SANS, str(row["label"]), row_layout["label"], 12, MUTED)
		_text_fit(SERIF_BOLD, str(row["value"]), row_layout["value"], 20, 14,
				GOLD if row_index == 3 else INK, HORIZONTAL_ALIGNMENT_RIGHT)
		if row_index < stat_rows.size() - 1:
			draw_line(Vector2(left, float(row_layout["divider_y"])),
					Vector2(ledger.end.x - 24.0, float(row_layout["divider_y"])),
					Color(INK, 0.22), 1.0)

	var completion := float(relics.size()) / float(maxi(1, GAME_STATE.ARTIFACTS.size()))
	var completion_track := Rect2(left, ledger.position.y + 178.0, width, 6.0)
	draw_rect(completion_track, Color("081318"))
	if completion > 0.0:
		draw_rect(Rect2(completion_track.position,
				Vector2(completion_track.size.x * completion, completion_track.size.y)), GOLD)
	draw_rect(completion_track, Color(GOLD, 0.42), false, 1.0)

	_text(SANS, "RARITY DISTRIBUTION", Rect2(left, ledger.position.y + 197.0, width, 20.0), 13, MUTED)
	var rarity_counts := _inventory_rarity_counts(relics)
	var largest_bucket := 1
	for rarity in GAME_STATE.RARITY_ORDER:
		largest_bucket = maxi(largest_bucket, int(rarity_counts.get(str(rarity), 0)))
	var rarity_gap := 9.0
	var rarity_cell_width := (width - rarity_gap * float(GAME_STATE.RARITY_ORDER.size() - 1)) \
			/ float(maxi(1, GAME_STATE.RARITY_ORDER.size()))
	for rarity_index in range(GAME_STATE.RARITY_ORDER.size()):
		var rarity := str(GAME_STATE.RARITY_ORDER[rarity_index])
		var tint: Color = RARITY_COLORS.get(rarity, GOLD)
		var cell_x := left + float(rarity_index) * (rarity_cell_width + rarity_gap)
		draw_texture_rect(STAR_ICON, Rect2(cell_x + 5.0, ledger.position.y + 220.0, 18.0, 18.0),
				false, Color(tint, 0.92))
		_text_fit(SANS, rarity.to_upper(), Rect2(cell_x + 26.0, ledger.position.y + 220.0,
				rarity_cell_width - 28.0, 18.0), 12, 9, tint)
		var count_track := Rect2(cell_x + 3.0, ledger.position.y + 242.0, rarity_cell_width - 6.0, 6.0)
		draw_rect(count_track, Color(tint, 0.18))
		var count_ratio := float(rarity_counts.get(rarity, 0)) / float(largest_bucket)
		if count_ratio > 0.0:
			draw_rect(Rect2(count_track.position,
					Vector2(count_track.size.x * count_ratio, count_track.size.y)), tint)
		_text(SERIF_BOLD, str(rarity_counts.get(rarity, 0)),
				Rect2(cell_x, ledger.position.y + 251.0, rarity_cell_width, 22.0),
				14, INK, HORIZONTAL_ALIGNMENT_CENTER)

	draw_line(Vector2(left, ledger.position.y + 277.0),
			Vector2(ledger.end.x - 24.0, ledger.position.y + 277.0), Color(GOLD, 0.34), 1.0)
	draw_texture_rect(ICONS["forge"], Rect2(left, ledger.position.y + 285.0, 22.0, 22.0), false)
	_text(SANS, "SET BONUS PROGRESS  ·  SELECTED CARD",
			Rect2(left + 30.0, ledger.position.y + 286.0, width - 30.0, 20.0), 12, MUTED)
	var set_progress: Dictionary = game.set_progress(card_id)
	var set_name := _inventory_card_set(card_id, relics)
	var progress: Dictionary = set_progress.get(set_name, {})
	var pieces := int(progress.get("pieces", 0))
	var bonus_pct := int(progress.get("bonus", 0))
	var set_size := maxi(1, _inventory_set_size(set_name))
	var next_milestone := _inventory_next_set_milestone(pieces, set_size)
	var set_display_name := str(GAME_STATE.SET_NAMES.get(set_name, set_name)).capitalize()
	var set_value_label := ""
	var progress_target := maxi(1, set_size)
	if next_milestone > 0:
		progress_target = next_milestone
		var next_bonus := int(GAME_STATE.SET_BONUS_BY_PIECES.get(next_milestone, 0))
		if bonus_pct > 0:
			set_value_label = "%s  ·  +%d%% ACTIVE  ·  %d / %d TO +%d%%" % [
				set_display_name, bonus_pct, pieces, next_milestone, next_bonus]
		else:
			set_value_label = "%s  ·  %d / %d PIECES  ·  +%d%% NEXT" % [
				set_display_name, pieces, next_milestone, next_bonus]
	else:
		set_value_label = "%s  ·  MAX BONUS +%d%%  ·  %d PIECES" % [
			set_display_name, bonus_pct, pieces]
	_text_fit(SERIF_BOLD, set_value_label,
			Rect2(left, ledger.position.y + 312.0, width, 24.0), 17, 12, INK)
	var set_track := Rect2(left, ledger.position.y + 344.0, width, 12.0)
	draw_rect(set_track, Color("081318"))
	var set_ratio := clampf(float(pieces) / float(progress_target), 0.0, 1.0)
	if set_ratio > 0.0:
		draw_rect(Rect2(set_track.position,
				Vector2(set_track.size.x * set_ratio, set_track.size.y)), TEAL)
	draw_rect(set_track, Color(TEAL, 0.38), false, 1.0)
	var set_effect := str(game.set_ability_label(set_name, pieces))
	if set_effect == "":
		set_effect = "Equip matching relics to unlock the set effect."
	_text_fit(SANS, set_effect,
			Rect2(left, ledger.position.y + 366.0, width, 24.0), 12, 10, TEAL)
	_text_fit(SANS, "%d EQUIPPED RELICS  ·  %d UPGRADES BOUGHT" % [
			game.equipped_count(card_id), upgrades_bought],
			Rect2(left, ledger.position.y + 424.0, width, 20.0),
			11, 9, GOLD)


func _inventory_card_context_label(card_id: String) -> String:
	var formation_slot: int = game.selected.find(card_id)
	if formation_slot >= 0:
		return "FORMATION MEMBER %d / 8" % (formation_slot + 1)
	if card_id == str(GAME_STATE.HERO.get("id", "")):
		return "FIXED LEADER"
	return "OWNED · NOT IN FORMATION"


func _inventory_keyboard_focus_targets() -> Array[Dictionary]:
	var targets: Array[Dictionary] = []
	var cards := _inventory_cards()
	if cards.is_empty():
		return targets
	var selected_index := clampi(inventory_card_index, 0, cards.size() - 1)
	var selected_card_id := str(cards[selected_index].get("id", ""))
	targets.append({"id": "select_previous", "kind": "select_previous",
			"rect": INVENTORY_CARD_SELECT_PREVIOUS})
	targets.append({"id": "select_next", "kind": "select_next",
			"rect": INVENTORY_CARD_SELECT_NEXT})
	var relics := _inventory_relics()
	var page_count := _inventory_page_count(relics.size())
	var page := clampi(inventory_relic_page, 0, page_count - 1)
	var page_start := page * INVENTORY_PAGE_SIZE
	var page_end := mini(page_start + INVENTORY_PAGE_SIZE, relics.size())
	for slot in range(page_end - page_start):
		var relic_id := str(relics[page_start + slot].get("id", ""))
		if str(game.equipment.get(relic_id, "")) == selected_card_id \
				or _inventory_equip_available(relic_id, selected_card_id):
			targets.append({"id": "equip:" + relic_id, "kind": "equip",
					"slot": slot, "rect": _inventory_equip_rect(slot)})
		if _inventory_upgrade_available(relic_id):
			targets.append({"id": "upgrade:" + relic_id, "kind": "upgrade",
					"slot": slot, "rect": _inventory_upgrade_rect(slot)})
	if page > 0:
		targets.append({"id": "page_previous", "kind": "page_previous",
				"rect": INVENTORY_PAGE_BACK})
	if page < page_count - 1:
		targets.append({"id": "page_next", "kind": "page_next",
				"rect": INVENTORY_PAGE_NEXT})
	return targets


func _inventory_keyboard_focus_rect() -> Rect2:
	var targets := _inventory_keyboard_focus_targets()
	if targets.is_empty():
		return Rect2()
	var index := clampi(inventory_focus_index, 0, targets.size() - 1)
	return targets[index].get("rect", Rect2())


func _inventory_keyboard_focus_begin() -> void:
	var targets := _inventory_keyboard_focus_targets()
	if targets.is_empty():
		inventory_keyboard_focus = false
		return
	shell_keyboard_focus = false
	shell_focus_return_valid = false
	inventory_keyboard_focus = true
	inventory_focus_index = 0


func _inventory_keyboard_focus_move(direction: int) -> void:
	var targets := _inventory_keyboard_focus_targets()
	if targets.is_empty():
		inventory_keyboard_focus = false
		inventory_focus_index = 0
		return
	inventory_focus_index = posmod(inventory_focus_index + direction, targets.size())


func _inventory_keyboard_focus_activate() -> void:
	var targets := _inventory_keyboard_focus_targets()
	if targets.is_empty():
		inventory_keyboard_focus = false
		inventory_focus_index = 0
		return
	inventory_focus_index = clampi(inventory_focus_index, 0, targets.size() - 1)
	var target: Dictionary = targets[inventory_focus_index]
	var target_id := str(target.get("id", ""))
	var target_rect: Rect2 = target.get("rect", Rect2())
	match str(target.get("kind", "")):
		"select_previous", "select_next", "equip", "upgrade", "page_previous", "page_next":
			_desktop_inventory_click(target_rect.get_center())
	var updated_targets := _inventory_keyboard_focus_targets()
	if updated_targets.is_empty():
		inventory_keyboard_focus = false
		inventory_focus_index = 0
		return
	for index in range(updated_targets.size()):
		if str(updated_targets[index].get("id", "")) == target_id:
			inventory_focus_index = index
			return
	inventory_focus_index = clampi(inventory_focus_index, 0, updated_targets.size() - 1)


func _inventory_keyboard_hint_copy() -> String:
	if inventory_keyboard_focus:
		return "D-PAD / ARROWS MOVE  ·  A / ENTER SELECT  ·  X / F EXIT"
	return "F / X: FOCUS LOADOUT  ·  TAB / D-PAD TO NAVIGATE"


func _draw_desktop_inventory() -> void:
	_draw_page_backdrop(_lazy_texture(ARTIFACT_ARCHIVE_BG_PATH, WORLD_WILDS), false)
	var header_left := INVENTORY_HEADER_LEFT
	_text(SANS, "ARTIFACT COLLECTION", Rect2(header_left, 99.0, 650.0, 20.0), 12, Color("8bd7d9"))
	_text(SERIF_BOLD, "EQUIP YOUR CARDS", Rect2(header_left, 130.0, 1050.0, 48.0), 32, Color("eee4d1"))
	_text_fit(SANS, "Stars mark each relic’s rarity. Equip matching pieces to unlock set bonuses.",
			Rect2(header_left + 3.0, 189.0, 1690.0, 24.0), 14, 11, Color("aab8bd"))
	draw_line(Vector2(header_left, 221.0), Vector2(INVENTORY_FOOTER.end.x, 221.0),
			Color("8fa3aa", 0.34), 1.0)

	var cards := _inventory_cards()
	if cards.is_empty():
		return
	inventory_card_index = clampi(inventory_card_index, 0, cards.size() - 1)
	var card: Dictionary = cards[inventory_card_index]
	var card_id := str(card["id"])
	var selector := Rect2(205.0, 245.0, 1775.0, 100.0)
	_draw_modern_surface(selector, Color("101f28", 0.96), Color("7c9299", 0.52), 16, 1)
	draw_rect(Rect2(selector.position.x + 16.0, selector.position.y + 1.0,
			selector.size.x - 32.0, 2.0), Color(TEAL, 0.34))
	_draw_button(INVENTORY_CARD_SELECT_PREVIOUS, "‹", false)
	_draw_portrait(card, INVENTORY_SELECTED_PORTRAIT_RECT)
	_text_fit(SERIF_BOLD, str(card.get("name", "Unknown")),
			Rect2(430.0, 257.0, 930.0, 32.0), 23, 16, INK)
	var modified_card: Dictionary = game.modified_card(card)
	_text(SANS, "%d STRENGTH  ·  %d / %d ARTIFACTS" % [
			int(modified_card.get("strength", 0)), game.equipped_count(card_id),
			game.MAX_ARTIFACTS_PER_CARD], Rect2(430.0, 303.0, 700.0, 20.0), 12, GOLD)
	var inventory_context := _inventory_card_context_label(card_id)
	var inventory_context_color := TEAL if inventory_context.begins_with("FORMATION MEMBER") else (
			GOLD if inventory_context == "FIXED LEADER" else MUTED)
	_text_fit(SANS, inventory_context, Rect2(1636.0, 285.0, 230.0, 22.0),
			12, 9, inventory_context_color, HORIZONTAL_ALIGNMENT_RIGHT)
	_draw_button(INVENTORY_CARD_SELECT_NEXT, "›", false)

	var relics := _inventory_relics()
	var relic_page_total := _inventory_page_count(relics.size())
	inventory_relic_page = clampi(inventory_relic_page, 0, relic_page_total - 1)
	var page_start := inventory_relic_page * INVENTORY_PAGE_SIZE
	var page_end := mini(page_start + INVENTORY_PAGE_SIZE, relics.size())
	var page_relics: Array = relics.slice(page_start, page_end)
	if page_relics.is_empty():
		var inventory_grid_size := Vector2(
				float(INVENTORY_GRID_COLUMNS - 1) * INVENTORY_CARD_STEP + INVENTORY_CARD_SIZE.x,
				INVENTORY_LEDGER_RECT.size.y
		)
		var empty_collection := Rect2(INVENTORY_CARD_ORIGIN, inventory_grid_size)
		_draw_modern_surface(empty_collection, Color("0b171f", 0.86), Color("758992", 0.38), 16, 1)
		_text(SERIF_BOLD, "NO RELICS RECOVERED",
				Rect2(empty_collection.position.x + 40.0, empty_collection.position.y + 190.0,
						empty_collection.size.x - 80.0, 36.0), 21, INK, HORIZONTAL_ALIGNMENT_CENTER)
		_text_fit(SANS, "Relics you recover or purchase will appear here.",
				Rect2(empty_collection.position.x + 40.0, empty_collection.position.y + 238.0,
						empty_collection.size.x - 80.0, 22.0), 12, 10, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(page_relics.size()):
		var item: Dictionary = page_relics[i]
		var id := str(item["id"])
		var rect := _inventory_card_rect(i)
		var level := int(game.upgrades.get(id, 0))
		var owner := str(game.equipment.get(id, ""))
		var equipped := owner == card_id
		var rarity := str(item.get("rarity", "common"))
		var rarity_tint: Color = RARITY_COLORS.get(rarity, GOLD)
		var card_border := Color(TEAL, 0.82) if equipped else (Color(GOLD, 0.58) if owner != "" else Color(rarity_tint, 0.48))
		_draw_modern_surface(rect, Color("0d1a22", 0.98), card_border, 12, 1)
		draw_rect(Rect2(rect.position.x + 10.0, rect.position.y + 1.0,
				rect.size.x - 20.0, 2.0), Color(rarity_tint, 0.82))
		_draw_rarity_stars(rect.position + INVENTORY_CARD_STAR_CENTER_OFFSET, rarity,
				INVENTORY_CARD_STAR_SIZE, INVENTORY_CARD_STAR_GAP)
		_text_fit(SERIF_BOLD, "%s  +%d" % [str(item.get("name", "Relic")), level],
				_inventory_card_content_rect(i, INVENTORY_CARD_TITLE_OFFSET, INVENTORY_CARD_TITLE_SIZE),
				16, 10, INK)

		var icon_rect := _inventory_card_content_rect(
				i, INVENTORY_CARD_ICON_OFFSET, INVENTORY_CARD_ICON_SIZE)
		_draw_modern_surface(icon_rect.grow(3.0), Color("09151c", 0.88), Color(rarity_tint, 0.46), 8, 1)
		draw_texture_rect(_relic_icon(id, ICONS["forge"]), icon_rect, false)

		var bonus := ""
		if int(item.get("flat", 0)) > 0:
			bonus = "+%d STRENGTH" % (int(item["flat"]) + level)
		elif int(item.get("percent", 0)) > 0:
			bonus = "+%d%% BASE STRENGTH" % (int(item["percent"]) + 5 * level)
		else:
			bonus = game.artifact_effect_label(item, level)
		_text_fit(SANS, str(item.get("ability", "")),
				_inventory_card_content_rect(i, INVENTORY_CARD_ABILITY_OFFSET, INVENTORY_CARD_INFO_SIZE),
				11, 9, TEAL)
		_text_fit(SANS, bonus,
				_inventory_card_content_rect(i, INVENTORY_CARD_BONUS_OFFSET, INVENTORY_CARD_INFO_SIZE),
				11, 9, INK)

		var owner_label := "UNEQUIPPED"
		if owner != "":
			var owner_name := str(game.card_by_id(owner).get("name", "Unknown")).to_upper()
			owner_label = "EQUIPPED: " + owner_name
		var owner_badge := _inventory_card_content_rect(
				i, INVENTORY_CARD_OWNER_OFFSET, INVENTORY_CARD_OWNER_SIZE)
		var owner_badge_fill := Color("14343a", 0.92) if equipped else Color("101d25", 0.92)
		var owner_badge_border := Color(TEAL, 0.60) if equipped else (Color(GOLD, 0.44) if owner != "" else Color("70838c", 0.30))
		_draw_modern_surface(owner_badge, owner_badge_fill, owner_badge_border, 7, 1)
		var owner_badge_color := Color("a0ded8") if equipped else (Color("dfc68e") if owner != "" else MUTED)
		_text_fit(SANS, owner_label,
				_inventory_card_content_rect(i, INVENTORY_CARD_OWNER_TEXT_OFFSET, INVENTORY_CARD_OWNER_TEXT_SIZE),
				10, 8, owner_badge_color, HORIZONTAL_ALIGNMENT_CENTER)

		var set_name := str(item.get("set", ""))
		var set_progress: Dictionary = game.set_progress(card_id).get(set_name, {})
		var pieces := int(set_progress.get("pieces", 0))
		var bonus_pct := int(set_progress.get("bonus", 0))
		var set_label := _inventory_card_set_label(set_name, pieces, bonus_pct)
		_text_fit(SANS, set_label,
				_inventory_card_content_rect(i, INVENTORY_CARD_SET_OFFSET, INVENTORY_CARD_SET_SIZE),
				INVENTORY_CARD_SET_FONT_SIZE, INVENTORY_CARD_SET_MIN_FONT_SIZE, GOLD)

		var equip_available := _inventory_equip_available(id, card_id)
		var equip_label := "UNEQUIP" if equipped else ("EQUIP" if equip_available else "SLOTS FULL")
		_draw_button(_inventory_equip_rect(i), equip_label, not equipped and equip_available)
		var cost: int = game.upgrade_cost(id)
		var upgrade_available := _inventory_upgrade_available(id)
		var upgrade_label := "MAX LEVEL" if cost < 0 else ("UPGRADE  ·  %d COINS" % cost
				if upgrade_available else "NEED %d COINS" % cost)
		_draw_button(_inventory_upgrade_rect(i), upgrade_label, upgrade_available)
	_draw_inventory_ledger(relics, card_id)
	_draw_modern_surface(INVENTORY_FOOTER, Color("101e27", 0.97), Color("7e939b", 0.48), 14, 1)
	draw_texture_rect(ICONS["gold"], Rect2(230.0, 902.0, 36.0, 36.0), false)
	_text_fit(SERIF_BOLD, "%d COINS" % game.coins,
			Rect2(276.0, 906.0, 280.0, 26.0), 17, 12, GOLD)
	var collection_summary := "COLLECTION  ·  %d / %d RELICS OWNED" % [
			relics.size(), GAME_STATE.ARTIFACTS.size()]
	if notice != "":
		collection_summary = notice
	_text_fit(SANS, collection_summary, Rect2(1210.0, 908.0, 480.0, 22.0),
			12, 9, INK, HORIZONTAL_ALIGNMENT_CENTER)
	_draw_button(INVENTORY_PAGE_BACK, "‹", inventory_relic_page > 0)
	_text(SANS, "PAGE %d / %d" % [inventory_relic_page + 1, relic_page_total],
			Rect2(1777.0, 910.0, 136.0, 20.0), 12, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_draw_button(INVENTORY_PAGE_NEXT, "›", inventory_relic_page < relic_page_total - 1)
	_text_fit(SANS, _inventory_keyboard_hint_copy(), INVENTORY_KEYBOARD_HINT_RECT,
			INVENTORY_KEYBOARD_HINT_FONT_SIZE, INVENTORY_KEYBOARD_HINT_FONT_SIZE,
			MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	if inventory_keyboard_focus:
		var inventory_focus_rect := _inventory_keyboard_focus_rect()
		if inventory_focus_rect.size.x > 0.0 and inventory_focus_rect.size.y > 0.0:
			draw_rect(inventory_focus_rect.grow(4.0), Color(TEAL, 0.96), false, 1.7)


func _open_results(victory: bool) -> void:
	results_open = true
	results_keyboard_focus = true
	results_victory = victory
	results_t = 1.0 if game.reduced_motion else 0.0
	results_reduced_settled = game.reduced_motion
	results_reward_audio_played = false
	if game.reduced_motion:
		if fx != null:
			fx.clear_all()
		if victory:
			_play_results_reward_audio()
		return
	if fx != null and victory:
		fx.glow("gold", Vector2(950, 360), 460.0, 1.3)
		fx.burst("star", Vector2(950, 350), 1.6)
		fx.shake(4.0, 0.25)
		if int(battle_reward) > 0:
			fx.coins(Vector2(950, 470), Vector2(1560, 46), int(battle_reward))


func _play_results_reward_audio() -> void:
	if results_reward_audio_played or not results_victory:
		return
	if battle_dungeon_artifact != "":
		results_reward_audio_played = true
		AudioManager.play_sfx("relic_reward")
	elif int(battle_reward) > 0:
		results_reward_audio_played = true
		AudioManager.play_sfx("coin_reward")


func _results_time_for_presentation() -> float:
	# One static, fully revealed pose replaces the sequence under reduced motion.
	return 1.0 if game != null and game.reduced_motion else results_t


func _update_results(delta: float) -> void:
	if not results_open:
		return
	if game.reduced_motion:
		if results_t < 1.0:
			results_t = 1.0
		if not results_reduced_settled:
			if fx != null:
				fx.clear_all()
			if results_victory:
				_play_results_reward_audio()
			results_reduced_settled = true
		return
	results_reduced_settled = false
	if results_t >= 2.5:
		return
	var before := results_t
	results_t += delta
	if results_victory and before < 1.0 and results_t >= 1.0:
		# The reward chest cracks open with a gold bloom and a coin shower.
		if fx != null:
			fx.glow("gold", Vector2(1445, 245), 320.0, 1.1)
			fx.burst("star", Vector2(1445, 245), 1.25)
			if int(battle_reward) > 0:
				fx.coins(Vector2(1445, 265), Vector2(1560, 46), int(battle_reward))
		_play_results_reward_audio()


func _battle_keyboard_hint_copy() -> Dictionary:
	if battle.result != "":
		if battle_reward_pending:
			return {
				"first": "REWARD SAVE PENDING  ·  ENTER / A RETRY",
				"second": "ESC / B OPENS THE STAY / LEAVE CHOICE",
			}
		return {"first": "BATTLE COMPLETE", "second": "ENTER / A RETURNS TO THE ROUTE"}
	if battle_keyboard_focus and battle.selected >= 0:
		return {
			"first": "LEGAL TARGET  ·  ENTER / A STRIKE",
			"second": "BACKSPACE CHANGE ATTACKER  ·  Y EXIT  ·  B RETREAT",
		}
	if battle_keyboard_focus:
		return {
			"first": "ENTER / A READY ATTACKER",
			"second": "D-PAD / ARROWS / TAB MOVE  ·  Y EXIT",
		}
	return {
		"first": "MOUSE: SELECT ATTACKER, THEN TARGET",
		"second": "B / Y FOCUS  ·  D-PAD MOVE  ·  B / ESC RETREAT",
	}


func _battle_campaign_result_status(stars: int) -> String:
	return "THIS RUN: %d / 3 STARS  ·  REWARD SAVED" % clampi(stars, 0, 3)


func _battle_defeat_copy() -> Dictionary:
	if battle_dungeon_id != "":
		return {
			"summary": "NO ROOM REWARD AWARDED  ·  THIS ROOM REMAINS OPEN",
			"next_step": "Return to the Dungeon and try this room again.",
		}
	if battle_arena_tier >= 0:
		return {
			"summary": "NO PURSE AWARDED  ·  THE BOUT REMAINS AVAILABLE",
			"next_step": "Return to Arena to retry or change your formation.",
		}
	return {
		"summary": "NO COINS OR STARS AWARDED  ·  THE NODE REMAINS OPEN",
		"next_step": "Adjust your formation, then return to Campaign to retry.",
	}


func _draw_results_overlay() -> void:
	var reveal_time := _results_time_for_presentation()
	draw_rect(Rect2(130, 0, 1920, 1080), Color(0.005, 0.01, 0.015, 0.94))
	_nine_slice(TEX_GILT, Rect2(540, 96, 1100, 800), 18.0)
	var survivors: int = battle.player_alive_total()
	var arena_mode := battle_arena_tier >= 0
	var dungeon_mode := battle_dungeon_id != ""
	if results_victory:
		var stars: int = game.stars_for(survivors)
		if dungeon_mode:
			var wing: Dictionary = _dungeon_data(battle_dungeon_id)
			var room: Dictionary = GAME_STATE.DUNGEON_ROOMS[battle_dungeon_floor]
			_text(SERIF_BOLD, "CHAMBER CLEARED",
					Rect2(590, 140, 1000, 48), 34, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
			var chamber_title := "%s  ·  ROOM %02d  ·  %s" % [
				str(wing.get("name", "THE DEEP ROADS")), battle_dungeon_floor + 1,
				str(room["name"])]
			_text(SANS, chamber_title, Rect2(590, 196, 1000, 24),
					15, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		elif arena_mode:
			var won_bout: Dictionary = GAME_STATE.ARENA_BOUTS[battle_arena_tier]
			_text(SERIF_BOLD, "BOUT WON", Rect2(590, 140, 1000, 48), 34, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
			_text(SANS, "%s  ·  THE ASHEN CIRCUIT" % str(won_bout["name"]), Rect2(590, 196, 1000, 24), 15, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		else:
			_text(SERIF_BOLD, "NODE %02d CLEARED" % (stage_index + 1), Rect2(590, 140, 1000, 48), 34, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
			_text(SANS, str(GAME_STATE.STAGES[stage_index]["name"]), Rect2(590, 196, 1000, 24), 15, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		# Three stars slam in sequence with a rays burst behind each earned star.
		if not arena_mode and not dungeon_mode:
			for i in range(3):
				var start := 0.15 + float(i) * 0.3
				var slam := clampf((reveal_time - start) / 0.28, 0.0, 1.0)
				if slam <= 0.0:
					continue
				var c1 := 1.70158
				var c3 := c1 + 1.0
				var eased := 1.0 + c3 * pow(slam - 1.0, 3.0) + c1 * pow(slam - 1.0, 2.0)
				var star_scale := 0.4 + 0.6 * eased
				var center := Vector2(950 + i * 140, 350)
				var earned := i < stars
				if earned and slam < 1.0:
					var ray_size := 130.0 + slam * 250.0
					draw_texture_rect(FX_STAR_RAYS, Rect2(center - Vector2.ONE * ray_size * 0.5, Vector2.ONE * ray_size), false, Color(1, 0.95, 0.8, 0.75 * (1.0 - slam)))
				var star_rect := Rect2(center - Vector2.ONE * 46.0 * star_scale, Vector2.ONE * 92.0 * star_scale)
				draw_texture_rect(STAR_ICON, star_rect, false, Color(1, 1, 1, 1.0 if earned else 0.16))
		var coins_shown := int(float(battle_reward) * clampf(reveal_time / 0.8, 0.0, 1.0))
		if arena_mode or dungeon_mode:
			# Arena purses and dungeon caches share the original coin shower.
			var burst := clampf(reveal_time / 0.6, 0.0, 1.0)
			var burst_size := 260.0 + burst * 180.0
			draw_texture_rect(FX_COINS, Rect2(Vector2(950, 380) - Vector2.ONE * burst_size * 0.5, Vector2.ONE * burst_size), false, Color(1, 0.95, 0.8, 0.85 * (1.0 - burst)))
		var purse_line := "+%d COINS" % coins_shown
		if dungeon_mode and battle_reward_gems > 0:
			purse_line += "  ·  +%d GEMS" % battle_reward_gems
		var purse_font_size := 36 if battle_reward_gems > 0 else 40
		_text(SERIF_BOLD, purse_line, Rect2(590, 452, 1000, 56),
				purse_font_size, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		if dungeon_mode:
			if battle_dungeon_artifact != "":
				var found: Dictionary = game.artifact_by_id(battle_dungeon_artifact)
				var cache_note := "BOSS CACHE  ·  %s" % str(found.get("name", "RELIC SECURED"))
				_text(SANS, cache_note, Rect2(590, 516, 1000, 24),
						14, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
			elif battle_dungeon_floor == GAME_STATE.DUNGEON_ROOMS.size() - 1 and battle_reward_gems > 0:
				_text(SANS, "BOSS CACHE  ·  THEMED RELICS EXHAUSTED  ·  COIN SUBSTITUTE",
						Rect2(590, 516, 1000, 24), 14, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
			elif battle_dungeon_floor == GAME_STATE.DUNGEON_ROOMS.size() - 1:
				_text(SANS, "BOSS CACHE  ·  ALREADY CLAIMED",
						Rect2(590, 516, 1000, 24), 14, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
			else:
				var next_room_note := "ROOM %d OF %d CLEARED  ·  THE NEXT SEAL IS OPEN" % [
					battle_dungeon_floor + 1, GAME_STATE.DUNGEON_ROOMS.size()]
				_text(SANS, next_room_note, Rect2(590, 516, 1000, 24),
						14, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		elif arena_mode:
			_text(SANS, "The circuit pays in full. No stars are kept here.", Rect2(590, 516, 1000, 24), 14, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		else:
			_text(SANS, _battle_campaign_result_status(stars),
					Rect2(590, 516, 1000, 24), 14, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	else:
		if dungeon_mode:
			var wing: Dictionary = _dungeon_data(battle_dungeon_id)
			var room: Dictionary = GAME_STATE.DUNGEON_ROOMS[battle_dungeon_floor]
			_text(SERIF_BOLD, "THE DEPTHS HOLD", Rect2(590, 170, 1000, 48),
					34, Color("df9d8b"), HORIZONTAL_ALIGNMENT_CENTER)
			var defeat_note := "%s  ·  %s remains sealed." % [
				str(wing.get("name", "THE DEEP ROADS")), str(room["name"])]
			_text(SANS, defeat_note, Rect2(590, 230, 1000, 24),
					15, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		elif arena_mode:
			var lost_bout: Dictionary = GAME_STATE.ARENA_BOUTS[battle_arena_tier]
			_text(SERIF_BOLD, "BOUT LOST", Rect2(590, 170, 1000, 48), 34, Color("df9d8b"), HORIZONTAL_ALIGNMENT_CENTER)
			_text(SANS, "%s  ·  The circuit keeps its coins." % str(lost_bout["name"]), Rect2(590, 230, 1000, 24), 15, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		else:
			_text(SERIF_BOLD, "THE ROAD CONTINUES", Rect2(590, 170, 1000, 48), 34, Color("df9d8b"), HORIZONTAL_ALIGNMENT_CENTER)
			_text(SANS, "Defeat at Node %02d  ·  %s" % [stage_index + 1, str(GAME_STATE.STAGES[stage_index]["name"])], Rect2(590, 230, 1000, 24), 15, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		var defeat_copy := _battle_defeat_copy()
		_text_fit(SANS, str(defeat_copy.get("summary", "")), Rect2(590, 368, 1000, 24),
				15, 12, Color("df9d8b"), HORIZONTAL_ALIGNMENT_CENTER)
		_text_fit(SANS, str(defeat_copy.get("next_step", "")), Rect2(590, 402, 1000, 24),
				14, 11, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	# Survivor pips: nine cards (six field + three reserve), survivors lit.
	var pip_start := 1090.0 - 9.0 * 44.0 * 0.5 + 22.0
	for i in range(9):
		var alive: bool = i < survivors
		var pip_center := Vector2(pip_start + i * 44.0, 590)
		draw_circle(pip_center, 11.0, Color(GOLD, 0.85) if alive else Color(0.12, 0.15, 0.16, 0.9))
		draw_circle(pip_center, 11.0, Color(GOLD, 0.35), false, 1.5)
	_text(SANS, "SURVIVORS  %d / 9" % survivors, Rect2(590, 618, 1000, 22), 13, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	if results_victory:
		# Reward chest trophy: closed until the purse finishes counting up.
		var chest_rect := Rect2(1350, 150, 190, 190)
		draw_texture_rect(CHEST_OPEN if reveal_time >= 1.0 else CHEST_CLOSED, chest_rect, false)
		if arena_mode:
			# Circuit medal stamps in beside the purse.
			var medal_key: String = ["bronze", "silver", "gold"][mini(battle_arena_tier, 2)]
			var stamp := clampf((reveal_time - 0.55) / 0.3, 0.0, 1.0)
			if stamp > 0.0:
				var eased := 1.0 - pow(1.0 - stamp, 3.0)
				var ms := 96.0 * (1.6 - 0.6 * eased)
				var mcenter := Vector2(690, 342)
				if stamp < 1.0 and not game.reduced_motion:
					var ring := 130.0 + 240.0 * stamp
					draw_texture_rect(FX_RING, Rect2(mcenter - Vector2.ONE * ring * 0.5, Vector2.ONE * ring), false, Color(1, 0.9, 0.7, 0.65 * (1.0 - stamp)))
				draw_texture_rect(MEDALS[medal_key], Rect2(mcenter - Vector2.ONE * ms * 0.5, Vector2.ONE * ms), false, Color(1, 1, 1, eased))
		elif dungeon_mode and battle_dungeon_artifact != "":
			var artifact_icon: Texture2D = _relic_icon(battle_dungeon_artifact, TEX_CARD_FACE)
			var stamp := clampf((reveal_time - 0.55) / 0.3, 0.0, 1.0)
			var eased := 1.0 - pow(1.0 - stamp, 3.0)
			var relic_size := 112.0 * (1.4 - 0.4 * eased)
			var relic_center := Vector2(690, 342)
			if stamp < 1.0 and not game.reduced_motion:
				var ring := 130.0 + 240.0 * stamp
				var ring_rect := Rect2(relic_center - Vector2.ONE * ring * 0.5, Vector2.ONE * ring)
				draw_texture_rect(FX_RING, ring_rect, false,
						Color(1, 0.9, 0.7, 0.65 * (1.0 - stamp)))
			var relic_rect := Rect2(relic_center - Vector2.ONE * relic_size * 0.5,
					Vector2.ONE * relic_size)
			draw_texture_rect(artifact_icon, relic_rect, false, Color(1, 1, 1, eased))
	var return_label := "RETURN TO CAMPAIGN"
	if arena_mode:
		return_label = "RETURN TO ARENA"
	elif dungeon_mode:
		return_label = "RETURN TO DUNGEON"
	_draw_button(RESULTS_CONTINUE_RECT, return_label, true)
	if results_keyboard_focus:
		draw_rect(RESULTS_CONTINUE_RECT.grow(4.0), Color(TEAL, 0.92), false, 1.5)
	_text(SANS, "ENTER / SPACE TO RETURN  ·  ESC KEEPS THIS SUMMARY OPEN",
			RESULTS_KEYBOARD_HINT_RECT, 9, MUTED, HORIZONTAL_ALIGNMENT_CENTER)

func _build_town_viewport() -> void:
	if town_viewport != null:
		return
	# Town trophy is created only when the Records tab is first opened.
	town_viewport = SubViewport.new()
	_viewport_sync_key = ""
	town_viewport.size = Vector2i(430, 250)
	town_viewport.transparent_bg = true
	town_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(town_viewport)
	var scene_root := Node3D.new()
	town_viewport.add_child(scene_root)
	town_medallion_spin = Node3D.new()
	scene_root.add_child(town_medallion_spin)
	var medallion := RECORDS_MEDALLION
	if medallion is PackedScene:
		var instance: Node = medallion.instantiate()
		if instance is Node3D:
			var medal := instance as Node3D
			town_medallion_spin.add_child(medal)
			var bounds := _node_bounds(medal)
			var longest: float = maxf(bounds.size.x, maxf(bounds.size.y, bounds.size.z))
			if longest > 0.001:
				var factor := 2.5 / longest
				medal.scale = Vector3.ONE * factor
				bounds = _node_bounds(medal)
				medal.position.x -= bounds.position.x + bounds.size.x * 0.5
				medal.position.y -= bounds.position.y
				medal.position.z -= bounds.position.z + bounds.size.z * 0.5
	var camera := Camera3D.new()
	camera.position = Vector3(0, 1.5, 4.6)
	camera.rotation_degrees = Vector3(-3, 0, 0)
	camera.fov = 42.0
	town_viewport.add_child(camera)
	camera.current = true
	_begin_light_group(0)
	var key_light := _make_directional_light(Color("ffe2b0"), 1.4, Vector3(-40, -30, 0))
	town_viewport.add_child(key_light)
	var rim := _make_omni_light(Color("6fd0de"), 14.0, 8.0, Vector3(-2.5, 2.5, -1.5))
	town_viewport.add_child(rim)

func _update_town(delta: float) -> void:
	if town_medallion_spin != null and modal == "town" and town_tab == 1 and not game.reduced_motion:
		town_medallion_spin.rotation.y += delta * 0.5

func _town_services() -> Array:
	return [
		[Rect2(305, 360, 760, 270), "campaign"],
		[Rect2(1110, 360, 760, 270), "inventory"],
		[Rect2(305, 650, 760, 270), "shop"],
		[Rect2(1110, 650, 760, 270), "summon"],
	]

func _town_stats() -> Dictionary:
	var stars_total := 0
	for key in game.stars:
		stars_total += int(game.stars[key])
	var owned := 0
	for unit in game.all_units():
		if game.owned.has(unit["id"]):
			owned += 1
	return {"stars": stars_total, "cleared": game.completed, "owned": owned, "rites": game.summon_count, "relics": game.artifacts_owned.size()}

func _draw_desktop_town() -> void:
	_draw_page_backdrop(_lazy_texture(TOWN_HALL_PATH, WORLD_SETTLEMENT))
	_section_header("THE TOWN HALL", "Shelter on the Ashen Road", "Records of your expedition and the services that keep it moving.")
	_text(SANS, "%d TOKENS  ·  %d COINS" % [game.tokens, game.coins], Rect2(1405, 274, 460, 26), 16, GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	# BDe TownHallWindow: SwapStateButton tab strip with one panel per tab.
	var tabs := ["SERVICES", "RECORDS", "FACTIONS"]
	for t in range(3):
		_draw_tab(_town_tab_rect(t), tabs[t], town_tab == t)
	if town_keyboard_focus:
		draw_rect(_town_tab_focus_rect().grow(3.0), Color(TEAL, 0.96), false, 1.5)
	_text(SANS, "TAB / D-PAD FOCUS  ·  ENTER / A SELECT", Rect2(890, 309, 500, 18), 9, MUTED)
	if town_tab == 0:
		_draw_town_services()
	elif town_tab == 1:
		_draw_town_records()
	else:
		_draw_town_factions()
	if notice != "":
		_text(SANS, notice, TOWN_NOTICE_RECT, 13, Color("e6ad94"))


func _draw_town_services() -> void:
	var services := [
		["WAR TABLE", "Plan the next stage push.", "campaign"],
		["FORGE", "Equip and upgrade relics.", "forge"],
		["QUARTERMASTER", "Trade coins for relics.", "shop"],
		["THE SIGIL SUMMONS", "Four banners, four pities.", "summon"],
	]
	for i in range(services.size()):
		var entry: Array = services[i]
		var rect: Rect2 = (_town_services()[i][0] as Rect2)
		draw_rect(rect.grow(7), Color(0, 0, 0, 0.45))
		if TEX_GLOW_GOLD != null:
			draw_texture_rect(TEX_GLOW_GOLD, Rect2(rect.position + Vector2(-24, -18), rect.size + Vector2(48, 40)), false, Color(1, 0.86, 0.55, 0.16))
		var hovered := _hovered(rect)
		_draw_ornate_panel(rect, 0.94 if hovered else 0.86)
		draw_rect(rect, Color(GOLD, 0.82 if hovered else 0.42), false, 1.0)
		draw_texture_rect(ICONS.get(str(entry[2]), ICONS["town"]), Rect2(rect.position + Vector2(44, 60), Vector2(150, 150)), false, Color(1, 1, 1, 0.95))
		_text(SERIF_BOLD, str(entry[0]), Rect2(rect.position.x + 234, rect.position.y + 64, 490, 34), 24, INK)
		_text(SANS, str(entry[1]), Rect2(rect.position.x + 234, rect.position.y + 110, 490, 24), 14, MUTED)
		draw_line(Vector2(rect.position.x + 234, rect.position.y + 156),
				Vector2(rect.position.x + 716, rect.position.y + 156), Color(GOLD, 0.3), 1)
		_text(SANS, "OPEN  \u203a", Rect2(rect.position.x + 234, rect.position.y + 186, 490, 22), 13, TEAL)


func _draw_town_records() -> void:
	var records_panel := Rect2(505, 360, 920, 460)
	_draw_ornate_panel(records_panel, 0.96)
	_draw_panel_heading(records_panel, "RECORDS OF THE ROAD", 22, HORIZONTAL_ALIGNMENT_CENTER)
	if town_viewport != null:
		draw_texture_rect(town_viewport.get_texture(), Rect2(545, 444, 380, 300), false)
	_text(SANS, "The road remembers.", Rect2(545, 756, 380, 20), 12, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	var stats := _town_stats()
	var battle_nodes := 0
	for index in range(GAME_STATE.STAGES.size()):
		if game.campaign_stage_is_battle(index):
			battle_nodes += 1
	var rows := [
		["STARS EARNED", "%d / %d" % [int(stats["stars"]), battle_nodes * 3]],
		["NODES CLEARED", "%d / %d" % [int(stats["cleared"]), GAME_STATE.STAGES.size()]],
		["COLLECTION", "%d / %d UNITS" % [int(stats["owned"]), game.all_units().size()]],
		["RITES PERFORMED", str(int(stats["rites"]))],
		["RELICS RECOVERED", "%d / %d" % [int(stats["relics"]), GAME_STATE.ARTIFACTS.size()]],
	]
	for i in range(rows.size()):
		var y := 456 + i * 52
		_text(SANS, str(rows[i][0]), Rect2(975, y, 280, 22), 13, MUTED)
		_text(SERIF_BOLD, str(rows[i][1]), Rect2(1235, y - 4, 150, 28), 17, GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
		draw_line(Vector2(975, y + 34), Vector2(1385, y + 34), Color(GOLD, 0.22), 1)


func _draw_town_factions() -> void:
	# Faction bindings: a % Strength boost for every element, two per row.
	_text(SANS, "FACTION BINDINGS  ·  each level grants +2% Strength to that element", Rect2(305, 352, 1400, 20), 13, TEAL)
	for i in range(GAME_STATE.FACTIONS.size()):
		var element: String = GAME_STATE.FACTIONS[i]
		var rect := _faction_rect(i)
		var level := game.faction_level(element)
		var maxed: bool = game.faction_cost(element) == -1
		var afford: bool = not maxed and game.coins >= game.faction_cost(element)
		var tint: Color = ELEMENT_TINTS.get(element, GOLD)
		_draw_ornate_panel(rect, 0.94)
		draw_rect(rect, Color(tint, 0.62), false, 1.0)
		_text(SERIF_BOLD, str(GAME_STATE.FACTION_NAMES.get(element, element.to_upper())), Rect2(rect.position.x + 28, rect.position.y + 26, 420, 32), 24, tint)
		_text(SANS, "LVL %d  /  %d" % [level, GAME_STATE.FACTION_MAX_LEVEL], Rect2(rect.position.x + 28, rect.position.y + 70, 300, 24), 14, MUTED)
		_text(SANS, "+%d%% STRENGTH TO EVERY %s UNIT" % [game.faction_boost(element), str(element).to_upper()], Rect2(rect.position.x + 28, rect.position.y + 108, 560, 24), 14, TEAL)
		_text(SANS, "Bindings persist with your save and stack with relic bonuses.", Rect2(rect.position.x + 28, rect.position.y + 144, 560, 22), 12, MUTED)
		# Level and progress stay visible independently of the next purchase.
		_text(SERIF_BOLD, str(level), Rect2(rect.position.x + 560, rect.position.y + 34, 170, 74), 52, tint, HORIZONTAL_ALIGNMENT_CENTER)
		_text(
			SANS, "LEVEL  ·  %d / %d" % [level, GAME_STATE.FACTION_MAX_LEVEL],
			Rect2(rect.position.x + 560, rect.position.y + 110, 170, 18), 10, MUTED,
			HORIZONTAL_ALIGNMENT_CENTER
		)
		var faction_track := Rect2(rect.position.x + 560, rect.position.y + 150, 170, 8)
		draw_rect(faction_track, Color("081318"))
		if level > 0:
			var faction_ratio := float(level) / float(GAME_STATE.FACTION_MAX_LEVEL)
			var faction_fill := Rect2(
				faction_track.position,
				Vector2(faction_track.size.x * faction_ratio, faction_track.size.y)
			)
			draw_rect(faction_fill, tint)
		draw_rect(faction_track, Color(tint, 0.4), false, 1.0)
		if maxed:
			_text(SERIF_BOLD, "MAXIMUM BINDING", Rect2(rect.position.x + 28, rect.position.y + 188, 400, 30), 17, GOLD)
		else:
			_text(SANS, "NEXT LEVEL  ·  +%d%% STRENGTH" % GAME_STATE.FACTION_GAIN,
					Rect2(rect.position.x + 28, rect.position.y + 164, 360, 16), 10, TEAL)
			_draw_button(_faction_upgrade_rect(i), "%d COINS" % int(game.faction_cost(element)), afford)


func _faction_rect(index: int) -> Rect2:
	var col := index % 2
	var row := int(index / 2)
	return Rect2(305.0 + float(col) * 805.0, 390.0 + float(row) * 270.0, 760.0, 250.0)


func _faction_upgrade_rect(index: int) -> Rect2:
	var rect := _faction_rect(index)
	return Rect2(rect.position + Vector2(28, 184), Vector2(240, 50))


func _draw_tab(tab: Rect2, label: String, active: bool) -> void:
	# Tabs are real button faces, not flat labels; the underline preserves a
	# second non-color-only cue for the selected page.
	_draw_button(tab, label, active)
	if active:
		draw_rect(Rect2(tab.position.x + 8, tab.end.y - 4, tab.size.x - 16, 3), Color(GOLD, 0.95))


func _town_tab_rect(i: int) -> Rect2:
	return Rect2(305.0 + float(i) * 186.0, 296.0, 170.0, 44.0)


func _town_tab_focus_rect() -> Rect2:
	return _town_tab_rect(clampi(town_focus_index, 0, 2))


func _town_move_keyboard_focus(direction: int) -> void:
	if not town_keyboard_focus:
		town_focus_index = town_tab
		if direction < 0:
			town_focus_index = posmod(town_focus_index + direction, 3)
	else:
		town_focus_index = posmod(town_focus_index + direction, 3)
	town_keyboard_focus = true


func _town_activate_keyboard_focus() -> void:
	if not town_keyboard_focus:
		town_focus_index = town_tab
		town_keyboard_focus = true
	_select_town_tab(town_focus_index, true)


func _select_town_tab(index: int, keyboard_activation: bool = false) -> void:
	town_tab = clampi(index, 0, 2)
	town_keyboard_focus = keyboard_activation
	town_focus_index = town_tab
	if town_tab == 1 and town_viewport == null:
		_build_town_viewport()
	_viewport_sync_key = ""
	_sync_viewport_updates()
	notice = ""
	_fx_page_ping(_town_tab_rect(town_tab).get_center(), GOLD, 88.0)


func _desktop_town_click(pos: Vector2) -> void:
	for t in range(3):
		if _town_tab_rect(t).has_point(pos):
			_select_town_tab(t)
			return
	if town_tab == 0:
		for entry in _town_services():
			if (entry[0] as Rect2).has_point(pos):
				_navigate(str(entry[1]))
				return
	elif town_tab == 2:
		for i in range(GAME_STATE.FACTIONS.size()):
			var element: String = GAME_STATE.FACTIONS[i]
			if game.faction_cost(element) >= 0 and _faction_upgrade_rect(i).has_point(pos):
				var cost_before := game.faction_cost(element)
				var outcome: Dictionary = game.level_faction(element)
				notice = ("%s binding at +%d%% Strength." % [str(GAME_STATE.FACTION_NAMES.get(element, element)), game.faction_boost(element)]) if outcome["ok"] else str(outcome["error"])
				if bool(outcome.get("ok", false)):
					var faction_point := _faction_rect(i).position + Vector2(148, 209)
					_fx_page_spend(faction_point, cost_before, 5)
					var faction_tint: Color = ELEMENT_TINTS.get(element, GOLD)
					_fx_page_reward(faction_point, faction_tint, "teal")
				return


func _arena_bout_rects() -> Array:
	return [
		Rect2(830, 364, 1035, 156),
		Rect2(830, 536, 1035, 156),
		Rect2(830, 708, 1035, 156),
	]

func _build_arena_viewport() -> void:
	if arena_viewport != null:
		return
	# Circuit totem is deferred until the Arena destination is visited.
	arena_viewport = SubViewport.new()
	_viewport_sync_key = ""
	arena_viewport.size = Vector2i(470, 400)
	arena_viewport.transparent_bg = true
	arena_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(arena_viewport)
	var scene_root := Node3D.new()
	arena_viewport.add_child(scene_root)
	arena_totem_spin = Node3D.new()
	scene_root.add_child(arena_totem_spin)
	var totem := ARENA_TOTEM
	if totem is PackedScene:
		var instance: Node = totem.instantiate()
		if instance is Node3D:
			var idol := instance as Node3D
			arena_totem_spin.add_child(idol)
			var bounds := _node_bounds(idol)
			var longest: float = maxf(bounds.size.x, maxf(bounds.size.y, bounds.size.z))
			if longest > 0.001:
				var factor := 2.9 / longest
				idol.scale = Vector3.ONE * factor
				bounds = _node_bounds(idol)
				idol.position.x -= bounds.position.x + bounds.size.x * 0.5
				idol.position.y -= bounds.position.y
				idol.position.z -= bounds.position.z + bounds.size.z * 0.5
	var camera := Camera3D.new()
	camera.position = Vector3(0, 1.9, 5.4)
	camera.rotation_degrees = Vector3(-6, 0, 0)
	camera.fov = 42.0
	arena_viewport.add_child(camera)
	camera.current = true
	_begin_light_group(0)
	var key_light := _make_directional_light(Color("ffd9a6"), 1.5, Vector3(-38, -25, 0))
	arena_viewport.add_child(key_light)
	var rim := _make_omni_light(Color("7fb8d8"), 12.0, 8.0, Vector3(-2.4, 3.0, -1.4))
	arena_viewport.add_child(rim)
	var ember := _make_omni_light(Color("ffb066"), 10.0, 7.0, Vector3(1.8, 1.2, 2.0))
	arena_viewport.add_child(ember)
	# Prize chest (original GLB) resting beside the totem, lit from above.
	var chest := DOOM_CHEST
	if chest is PackedScene:
		var chest_instance: Node = chest.instantiate()
		if chest_instance is Node3D:
			var chest_3d := chest_instance as Node3D
			chest_3d.name = "DoomChest"
			scene_root.add_child(chest_3d)
			var chest_bounds := _node_bounds(chest_3d)
			var chest_longest := maxf(chest_bounds.size.x, maxf(chest_bounds.size.y, chest_bounds.size.z))
			if chest_longest > 0.001:
				chest_3d.scale = Vector3.ONE * (1.1 / chest_longest)
			chest_bounds = _node_bounds(chest_3d)
			chest_3d.position.x = 1.55 - (chest_bounds.position.x + chest_bounds.size.x * 0.5)
			chest_3d.position.y = -chest_bounds.position.y
			chest_3d.position.z = 0.6
			var chest_light := _make_omni_light(
				Color("ffd9a6"), 7.0, 3.5, Vector3(1.55, 1.1, 1.4)
			)
			arena_viewport.add_child(chest_light)

func _update_arena(delta: float) -> void:
	if arena_totem_spin != null and modal == "arena" and not game.reduced_motion:
		arena_totem_spin.rotation.y += delta * 0.35

func _draw_desktop_arena() -> void:
	_draw_page_backdrop(_lazy_texture(ARENA_BG_PATH, WORLD_SETTLEMENT))
	_section_header("THE ASHEN CIRCUIT", "Exhibition bouts", "Three fixed bouts, fixed purses. No stars, no stage progress — coin and crowns only.")
	_text(SANS, "%d COINS" % game.coins, Rect2(1465, 274, 400, 26), 16, GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	# Circuit totem trophy in its own viewport.
	var totem_panel := Rect2(305, 300, 470, 550)
	_draw_ornate_panel(totem_panel, 0.96)
	_draw_panel_heading(totem_panel, "CIRCUIT TOTEM", 20, HORIZONTAL_ALIGNMENT_CENTER)
	if arena_viewport != null:
		draw_texture_rect(arena_viewport.get_texture(), Rect2(325, 356, 430, 400), false)
	_text(SANS, "BOUTS PAY INTO YOUR PURSE", Rect2(325, 776, 430, 20), 11, TEAL, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "Exhibition rules: no stars, no stage progress.", Rect2(325, 802, 430, 20), 11, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	# Lantern warmth on the backdrop (image-space anchors on the lit brazier).
	var lamp_a := 0.7
	var lamp_b := 0.7
	if native_atmosphere != null:
		lamp_a = native_atmosphere.sample_lantern(6, elapsed, game.reduced_motion)
		lamp_b = native_atmosphere.sample_lantern(7, elapsed, game.reduced_motion)
	draw_texture_rect(WORLD_LIGHT, Rect2(1420, 140, 300, 160), true, Color(1.0, 0.6, 0.26, 0.20 * lamp_a))
	draw_texture_rect(WORLD_LIGHT, Rect2(260, 120, 260, 140), true, Color(1.0, 0.6, 0.26, 0.14 * lamp_b))
	# BDe ArenaPanelPlayerInfo: fighter strip above the panels.
	var strip := Rect2(830, 300, 1035, 48)
	_draw_box(strip, Color("132229"), Color(GOLD, 0.4))
	var hero_id := str(GAME_STATE.HERO["id"])
	_draw_art_cover(_unit_portrait(hero_id), Rect2(strip.position.x + 8, strip.position.y + 6, 48, 36))
	_text(SANS, "FIGHTER", Rect2(strip.position.x + 68, strip.position.y + 6, 140, 16), 10, GOLD)
	_text(SERIF_BOLD, str(GAME_STATE.HERO["name"]), Rect2(strip.position.x + 68, strip.position.y + 21, 260, 22), 15, INK)
	var deck_ok: bool = game.deck_ready()
	_text(SANS, "DECK READY  ·  8 / 8" if deck_ok else "DECK NOT READY  ·  OPEN THE DECK",
			Rect2(strip.position.x + 350, strip.position.y + 15, 360, 20), 13,
			TEAL if deck_ok else Color("df9d8b"), HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "EXHIBITION  ·  NO STARS  ·  NO STAGE PROGRESS", Rect2(strip.position.x + 700, strip.position.y + 16, 315, 18), 11, MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	# Three bout rows with rival portraits in deck-card language.
	var rects := _arena_bout_rects()
	var flavor := ["Clean scrap. No elements yet.", "Fire joins the circuit.", "Fire and frost both. Bring your best."]
	for tier in range(rects.size()):
		var rect: Rect2 = rects[tier]
		var bout: Dictionary = GAME_STATE.ARENA_BOUTS[tier]
		var hovered := _hovered(rect)
		_draw_ornate_panel(rect, 0.96 if hovered else 0.88)
		draw_rect(rect, Color(GOLD, 0.8 if hovered else 0.4), false, 1.0)
		var card_frame := Rect2(rect.position.x + 17, rect.position.y + 7, 106, 142)
		var frame_key := "unit-rare"
		var card_art := _card_frame_aperture(card_frame, frame_key)
		draw_rect(card_art, Color("17282d"))
		_draw_art_cover(HOLLOW_PORTRAIT, card_art)
		draw_texture_rect(CARD_FRAMES[frame_key], card_frame, false)
		var tx := rect.position.x + 144
		_draw_panel_heading(rect, str(bout["name"]), 23, HORIZONTAL_ALIGNMENT_LEFT, 132.0)
		_text(SANS, "RIVAL %s   ·   +%d STRENGTH" % [str(bout["hero"]).to_upper(), int(bout["modifier"])], Rect2(tx, rect.position.y + 56, 800, 22), 13, GOLD)
		_text(SANS, "PURSE %d COINS   ·   %s" % [int(bout["purse"]), str(flavor[tier])], Rect2(tx, rect.position.y + 86, 800, 22), 12, MUTED)
		_draw_button(Rect2(1600, rect.position.y + 53, 230, 50), "ENTER BOUT", true)
	if notice != "":
		_text(SANS, notice, Rect2(305, 872, 1565, 24), 13, Color("e6ad94"), HORIZONTAL_ALIGNMENT_CENTER)

func _desktop_arena_click(pos: Vector2) -> void:
	var rects := _arena_bout_rects()
	for tier in range(rects.size()):
		if Rect2(1600, rects[tier].position.y + 55, 230, 50).has_point(pos):
			if not game.deck_ready():
				notice = "Select exactly eight units in your deck first."
				return
			if battle.start_arena(game, tier):
				stage_index = -1
				battle_arena_tier = tier
				battle_dungeon_id = ""
				battle_dungeon_floor = -1
				_reset_battle_reward()
				_transition_to("battle")
				_fx_battle_entry(GOLD)
				notice = ""
			return

func _draw_desktop_battle() -> void:
	# Pass-10 B1: an arranged 6v6 board — our side is always LEFT, the enemy
	# RIGHT, three reserves under each side, one shared centre column for the
	# select/aim prompts. Zero action buttons: press a card, press a target.
	var dungeon_mode := battle_dungeon_id != ""
	if dungeon_mode:
		var wing: Dictionary = _dungeon_data(battle_dungeon_id)
		var room: Dictionary = GAME_STATE.DUNGEON_ROOMS[battle_dungeon_floor]
		_section_header("DUNGEON WING  /  %s" % str(wing.get("name", "THE DEEP ROADS")),
				"ROOM %02d  ·  %s" % [battle_dungeon_floor + 1, str(room["name"])],
				"%s  ·  %s element" % [str(room["subtitle"]), str(wing.get("element", "" )).to_upper()])
	elif battle_arena_tier >= 0:
		var arena_bout: Dictionary = GAME_STATE.ARENA_BOUTS[battle_arena_tier]
		_section_header("THE ASHEN CIRCUIT  /  %s" % str(arena_bout["name"]), "Exhibition bout · purse %d coins · no stars, no stage progress." % int(arena_bout["purse"]), "")
	else:
		var stage: Dictionary = GAME_STATE.STAGES[stage_index]
		_section_header("BATTLE  /  NODE %02d  ·  %s" % [stage_index + 1, stage["name"]], stage["subtitle"], "")
	_draw_battle_field()
	var result_label := "DEFEAT"
	if battle.result == "victory":
		if dungeon_mode:
			if battle_reward_pending:
				result_label = "VICTORY  ·  REWARD NOT SAVED"
			elif battle_dungeon_artifact != "":
				result_label = "VICTORY  ·  RELIC SECURED"
			else:
				result_label = "VICTORY  ·  +%d COINS" % battle_reward
		elif battle_arena_tier >= 0:
			if battle_reward_pending:
				result_label = "VICTORY  ·  PURSE NOT SAVED"
			else:
				result_label = "VICTORY  ·  +%d COINS" % battle_reward
		else:
			var earned_stars: int = game.stars_for(battle.player_alive_total())
			if battle_reward_pending:
				result_label = "VICTORY  ·  %d/3 STARS  ·  REWARD NOT SAVED" % earned_stars
			else:
				result_label = "VICTORY  ·  %d/3 STARS  ·  +%d COINS" % [earned_stars, battle_reward]
	_text(SANS, "YOUR SIDE", Rect2(170, 143, 760, 20), 13, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "ENEMY SIDE", Rect2(1250, 143, 760, 20), 13, Color("df9d8b"), HORIZONTAL_ALIGNMENT_CENTER)
	for slot in range(6):
		var p_card := battle.player_card(slot)
		if p_card.is_empty():
			_draw_battle_empty_slot(_battle_slot_rect("player", slot))
		else:
			var player_hero := str(p_card.get("id", "")) == str(GAME_STATE.HERO["id"])
			_draw_desktop_card(p_card, _battle_slot_rect("player", slot), player_hero, "player", slot)
	for slot in range(6):
		var e_card := battle.enemy_card(slot)
		if e_card.is_empty():
			_draw_battle_empty_slot(_battle_slot_rect("enemy", slot))
		else:
			var enemy_hero := str(e_card.get("name", "")) == str(battle.enemy_hero.get("name", ""))
			_draw_desktop_card(e_card, _battle_slot_rect("enemy", slot), enemy_hero, "enemy", slot)
	_draw_battle_reserves()
	# Centre column: emblem, select/aim prompt, result plate.
	_text(SERIF_BOLD, "VS", Rect2(1030, 296, 120, 44), 30, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	if battle.result == "":
		var prompt := "PRESS A CARD OF YOURS" if battle.selected < 0 else "NOW PRESS AN ENEMY CARD"
		_text(SERIF_BOLD, prompt, Rect2(950, 356, 280, 46), 15, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		if battle.selected >= 0:
			var ready: Dictionary = battle.player_card(battle.selected)
			_text(SANS, "%s  ·  %d HP" % [str(ready.get("name", "?")), int(ready.get("strength", 0))],
					Rect2(950, 402, 280, 20), 12, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	else:
		_text(SERIF_BOLD, result_label, Rect2(950, 352, 280, 70), 19, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	if notice != "":
		_text(SANS, notice, Rect2(950, 428, 280, 44), 12, Color("e6ad94"), HORIZONTAL_ALIGNMENT_CENTER)
	var battle_keyboard_hint := _battle_keyboard_hint_copy()
	_text_fit(SANS, str(battle_keyboard_hint.get("first", "")),
			Rect2(BATTLE_KEYBOARD_HINT_RECT.position, Vector2(BATTLE_KEYBOARD_HINT_RECT.size.x, 13)),
			10, 8, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_text_fit(SANS, str(battle_keyboard_hint.get("second", "")),
			Rect2(BATTLE_KEYBOARD_HINT_RECT.position + Vector2(0, 15),
				Vector2(BATTLE_KEYBOARD_HINT_RECT.size.x, 13)),
			10, 8, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	# Centre controls: guide + history only (battle has no action buttons).
	if battle.result == "":
		_draw_button(Rect2(975, 700, 110, 46), "GUIDE", false)
		_draw_button(Rect2(1095, 700, 110, 46), "HISTORY", false)
	else:
		_draw_button(Rect2(970, 700, 240, 64), result_label, true)
	# Battle log: the last exchanges, along the bottom edge.
	var logs: Array = battle.log_lines
	var log_start := maxi(0, logs.size() - 4)
	var log_y: int = 996
	for i in range(log_start, logs.size()):
		_text(SANS, str(logs[i]), Rect2(270, log_y, 1640, 20), 12, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		log_y += 20
	# Floating damage/buff numbers and slash arcs over the struck card.
	_draw_battle_floaters()
	# Low HP danger: the vignette closes in with a blood-warm tint.
	var danger_ratio := 1.0
	for slot in battle.alive_player_slots():
		var card: Dictionary = battle.player_card(slot)
		var dmax := maxf(1.0, float(card.get("max_strength", 1)))
		danger_ratio = minf(danger_ratio, clampf(float(card.get("strength", 1)) / dmax, 0.0, 1.0))
	if danger_ratio < 0.55:
		var dpower := (0.55 - danger_ratio) / 0.55
		draw_texture_rect(TEX_VIGNETTE, Rect2(-140, 0, 2060, 1080), false,
				Color(1.0, 0.42, 0.38, 0.12 + 0.26 * dpower))


func _battle_slot_rect(side: String, slot: int) -> Rect2:
	# Fixed 3x2 grid per side; our side always LEFT (pass-10 B1).
	# The shorter rows leave a clean, fully visible reserve lane above the footer.
	var cols: Array = [170.0, 430.0, 690.0] if side == "player" else [1250.0, 1510.0, 1770.0]
	var rows: Array = [175.0, BATTLE_SECOND_ROW_Y]
	var col := slot % 3
	var row := 0 if slot < 3 else 1
	return Rect2(float(cols[col]), float(rows[row]), 240.0, BATTLE_CARD_HEIGHT)


func _battle_reserve_count_rect(side: String) -> Rect2:
	var strip_x := 170.0 if side == "player" else 1806.0
	return Rect2(strip_x, BATTLE_RESERVE_COUNT_Y, 204.0, 30.0)


func _battle_reserve_icon_rect(side: String, index: int) -> Rect2:
	var strip_x := 170.0 if side == "player" else 1806.0
	return Rect2(strip_x + float(index) * BATTLE_RESERVE_ICON_STEP, BATTLE_RESERVE_ICON_Y,
			BATTLE_RESERVE_ICON_SIZE.x, BATTLE_RESERVE_ICON_SIZE.y)


func _battle_enemy_portrait_id(card: Dictionary) -> String:
	# Keep campaign identity and combat data authoritative; project biome-specific
	# roster portraits only into the battle draw layer so enemy art is not cloned.
	var authored_portrait := str(card.get("portrait", ""))
	if authored_portrait != "" and authored_portrait != "hollow":
		return authored_portrait
	if battle_arena_tier >= 0 or battle_dungeon_id != "":
		return authored_portrait
	var enemy_index := -1
	var enemy_name := str(card.get("name", ""))
	for i in range(battle.enemy_roster.size()):
		if str(battle.enemy_roster[i].get("name", "")) == enemy_name:
			enemy_index = i
			break
	if enemy_index < 0:
		return authored_portrait
	return _campaign_enemy_preview_portrait_id(stage_index, enemy_index, battle.enemy_roster)


func _draw_battle_empty_slot(rect: Rect2) -> void:
	# A hole left by a fallen card with no reserve to fill it.
	draw_rect(rect, Color(0.05, 0.09, 0.10, 0.45))
	draw_rect(rect, Color(GOLD, 0.16), false, 1)
	_text(SANS, "FALLEN", Rect2(rect.position.x, rect.position.y + rect.size.y * 0.47,
			rect.size.x, 20), 12, Color(GOLD, 0.4), HORIZONTAL_ALIGNMENT_CENTER)


func _draw_battle_reserves() -> void:
	# Three reserve cards per side as small icons with the count above them.
	# The lane is kept below the compact 3x2 field and fully above navigation.
	for side in ["player", "enemy"]:
		var reserve: Array = battle.player_reserve if side == "player" else battle.enemy_reserve
		var tint := GOLD if side == "player" else Color("df9d8b")
		# The count sits ABOVE the card icons (pass-10 Q1).
		_text(SERIF_BOLD, str(reserve.size()), _battle_reserve_count_rect(side), 22, tint,
				HORIZONTAL_ALIGNMENT_CENTER)
		for i in range(3):
			var rect := _battle_reserve_icon_rect(side, i)
			if i >= reserve.size():
				draw_rect(rect, Color(0.05, 0.09, 0.10, 0.4))
				draw_rect(rect, Color(GOLD, 0.14), false, 1)
				continue
			var unit: Dictionary = reserve[i]
			var glow: Color = RARITY_COLORS.get(str(unit.get("rarity", "common")), RARITY_COLORS["common"])
			draw_rect(rect, Color("14242a"))
			draw_rect(rect.grow(-2), Color(glow, 0.75), false, 1)
			var mini_art := Rect2(rect.position.x + 5, rect.position.y + 6, 50, 44)
			var portrait_override := _battle_enemy_portrait_id(unit) if side == "enemy" else ""
			_draw_portrait(unit, mini_art, portrait_override)
			_text(SANS, str(unit["name"]), Rect2(rect.position.x + 2, rect.position.y + 53,
					rect.size.x - 4, 14), 8, INK, HORIZONTAL_ALIGNMENT_CENTER)
			_text(SANS, str(unit["strength"]), Rect2(rect.position.x + 2, rect.position.y + 66,
					rect.size.x - 4, 15), 10, GOLD, HORIZONTAL_ALIGNMENT_CENTER)


func _draw_battle_field() -> void:
	# Full-width generated backdrop, live 3D arena, moonlight, lantern glow.
	var band := Rect2(0, 132, 2180, 848)
	draw_texture_rect(_lazy_texture(BATTLE_BACKDROP_PATH, WORLD_SETTLEMENT), band, true)
	draw_rect(band, Color(0.01, 0.02, 0.03, 0.34))
	if battle_arena != null:
		draw_texture_rect(battle_arena.get_texture(), band, false)
	draw_texture_rect(LIGHT_SHAFT, Rect2(1010, 132, 340, 420), true, Color(1, 1, 1, 0.18))
	var lamp_a := 0.65
	var lamp_b := 0.65
	if native_atmosphere != null:
		lamp_a = native_atmosphere.sample_lantern(7, elapsed, game.reduced_motion)
		lamp_b = native_atmosphere.sample_lantern(8, elapsed, game.reduced_motion)
	draw_texture_rect(WORLD_LIGHT, Rect2(190, 620, 300, 140), true, Color(1.0, 0.62, 0.27, 0.16 * lamp_a))
	draw_texture_rect(WORLD_LIGHT, Rect2(1690, 620, 300, 140), true, Color(1.0, 0.62, 0.27, 0.16 * lamp_b))
	_draw_mist_bands(470.0, 0.12)
	draw_rect(band, Color(GOLD, 0.35), false, 1)


func _coin_roll(delta: float) -> void:
	# The header purse eases toward the real balance after any gain or spend.
	if game == null:
		return
	if coin_shown < 0.0 or game.reduced_motion:
		coin_shown = float(game.coins)
		return
	if absf(coin_shown - float(game.coins)) > 0.5:
		var gap: float = absf(float(game.coins) - coin_shown)
		coin_shown = move_toward(coin_shown, float(game.coins), maxf(45.0, gap * 4.0) * delta)
	else:
		coin_shown = float(game.coins)

func _update_battle_fx() -> void:
	var max_seq := 0
	for event in battle.fx_events:
		max_seq = maxi(max_seq, int(event["seq"]))
	if max_seq < _fx_max_seq:
		# battle.fx_seq reset (fresh battle): drop stale presentation state so
		# reused sequence numbers spawn their visuals again.
		fx_spawn.clear()
		fx_impact_done.clear()
		lunge = {"side": "", "t": -1.0}
		target_mark = {"side": "", "t": -1.0}
		status_attach.clear()
		status_tick.clear()
		status_out.clear()
	_fx_max_seq = max_seq
	var live: Dictionary = {}
	var cue_stack_counts: Dictionary = {}
	for event in battle.fx_events:
		var seq := int(event["seq"])
		live[seq] = true
		var is_new := not fx_spawn.has(seq)
		var event_data: Dictionary = event.get("data", {})
		var cue_key := _battle_fx_key(str(event["side"]), int(event_data.get("slot", 0)))
		var has_cue := _battle_event_has_ability_cue(event)
		var stack_index := int(cue_stack_counts.get(cue_key, 0))
		if is_new:
			fx_spawn[seq] = elapsed
			_spawn_battle_event(event, stack_index) # may restamp fx_spawn[seq] to impact
			if has_cue:
				cue_stack_counts[cue_key] = stack_index + 1
			if str(event["kind"]) == "damage":
				_play_battle_damage_sound(event)
		elif has_cue:
			# Reserve vertical space for cues already on-screen or still traveling.
			var cue_age := elapsed - float(fx_spawn[seq])
			if cue_age >= -1.3 and cue_age <= 1.3:
				cue_stack_counts[cue_key] = stack_index + 1
		if str(event["kind"]) == "damage" and not event.get("data", {}).is_empty() \
				and not fx_impact_done.get(seq, false) \
				and elapsed >= float(fx_spawn.get(seq, 0.0)):
			# onCompleteHit: tint, struck-card shake and spark land together.
			fx_impact_done[seq] = true
			_battle_impact(event)
	for key in fx_spawn.keys():
		if not live.has(key):
			fx_spawn.erase(key)
			fx_impact_done.erase(key)

func _play_battle_damage_sound(event: Dictionary) -> void:
	var data: Dictionary = event.get("data", {})
	var element := str(data.get("element", ""))
	var sound_id := "attack_melee"
	if element in ["fire", "frost", "poison", "lightning"]:
		sound_id = "attack_%s" % element
	elif bool(data.get("ranged", false)):
		sound_id = "attack_ranged"
	AudioManager.play_sfx(sound_id, randf_range(0.96, 1.04))

func _update_nav_slab(delta: float) -> void:
	# The indicator follows the parent destination for secondary pages too.
	var target_x := _nav_rect(_shell_current_navigation_index()).position.x
	if nav_slab_x < 0.0:
		nav_slab_x = target_x
	if game.reduced_motion:
		nav_slab_x = target_x
		return
	if native_slab_spring == null and ClassDB.class_exists("DeckSpringMotion"):
		native_slab_spring = ClassDB.instantiate("DeckSpringMotion")
		native_slab_spring.configure(nav_slab_x, target_x, 350.0, 26.0, false)
	if native_slab_spring != null:
		native_slab_spring.set_target(target_x)
		native_slab_spring.step(delta)
		nav_slab_x = float(native_slab_spring.value())
	else:
		nav_slab_x = lerpf(nav_slab_x, target_x, 1.0 - exp(-delta * 14.0))

func _update_bg_pan(delta: float) -> void:
	# Backdrop parallax: the background travels with the wipe so screens feel
	# like one connected place (oil-ui echo rule). At rest the pan settles at
	# zero so the world's own scroll stays the only motion.
	var target := 0.0
	if transition_active:
		var p := transition_elapsed / maxf(0.001, transition_duration)
		target = 60.0 * transition_direction * sin(PI * p)
	if game.reduced_motion:
		bg_pan = target
		return
	if native_pan_spring == null and ClassDB.class_exists("DeckSpringMotion"):
		native_pan_spring = ClassDB.instantiate("DeckSpringMotion")
		native_pan_spring.configure(bg_pan, target, 160.0, 34.0, false)
	if native_pan_spring != null:
		native_pan_spring.set_target(target)
		native_pan_spring.step(delta)
		bg_pan = float(native_pan_spring.value())
	else:
		bg_pan = lerpf(bg_pan, target, 1.0 - exp(-delta * 9.0))


func _transition_content_offset() -> float:
	# Old screen exits in the travel direction; the new one enters from the
	# opposite edge (direction consistency; hidden under the veil at swap).
	if not transition_active:
		return 0.0
	var p := transition_elapsed / maxf(0.001, transition_duration)
	if p < 0.5:
		return -80.0 * transition_direction * (p / 0.5)
	return 80.0 * transition_direction * ((1.0 - p) / 0.5)


func _expire_battle_fx_state() -> void:
	# Age out one-shot presentation clocks so dictionaries stay bounded.
	if str(lunge.get("key", "")) != "" and elapsed - float(lunge.get("t", -1.0)) >= LUNGE_DURATION:
		lunge = {"key": "", "target": "", "t": -1.0}
	if str(target_mark.get("key", "")) != "" and elapsed - float(target_mark.get("t", -1.0)) >= 0.45:
		target_mark = {"key": "", "t": -1.0}
	for clock in [hit_shake, hit_tint]:
		for key in clock.keys():
			if float(clock[key]) >= 0.0 and elapsed - float(clock[key]) > 1.0:
				clock[key] = -1.0
	for bank in [status_attach, status_tick, status_out]:
		for key in bank.keys():
			if elapsed - float(bank[key]) > 1.2:
				bank.erase(key)


func _battle_fx_key(side: String, slot: int) -> String:
	# Short per-card key: "p2" (player slot 2) / "e0" (enemy slot 0).
	return "%s%d" % [side.substr(0, 1), slot]


func _battle_slot_center(side: String, slot: int) -> Vector2:
	return _battle_slot_rect(side, slot).get_center() + PAGE_CENTER_OFFSET


func _battle_slot_above_center(side: String, slot: int) -> Vector2:
	# Root-space anchor shared by every battle cue: centered horizontally and
	# kept a fixed distance above the card's top edge.
	var card_rect := _battle_slot_rect(side, slot)
	return Vector2(card_rect.get_center().x,
			card_rect.position.y - BATTLE_FX_ABOVE_GAP) + PAGE_CENTER_OFFSET


func _battle_ability_label(ability: String, amount: int) -> String:
	var amount_labels := {
		"thorns": "THORNS", "lifesteal": "LIFESTEAL", "chain": "CHAIN ARC",
		"trample": "TRAMPLE", "regen": "REGEN", "regenerate": "REGEN",
		"resurrect": "REVIVED", "summon": "SUMMONED",
	}
	if amount_labels.has(ability):
		var has_positive_amount := ability in ["lifesteal", "regen", "regenerate", "resurrect", "summon"]
		var sign := "+" if has_positive_amount else "-"
		return "%s  %s%d" % [amount_labels[ability], sign, amount]
	var fixed_labels := {
		"crit": "CRITICAL", "critical": "CRITICAL", "savage": "FRENZY",
		"reaper": "REAPER", "dispel": "DISPEL", "piercing": "PIERCING",
		"protect": "PROTECTED", "shield": "SHIELDED", "taunt": "TAUNT",
		"cleanse": "CLEANSE", "evade": "EVADED", "stealth": "STEALTH",
		"scorch": "SCORCH", "deep_chill": "DEEP CHILL", "venom": "VENOM",
		"surge": "SURGE",
	}
	return str(fixed_labels.get(ability, ability.to_upper()))


func _spawn_battle_ability_cue(ability: String, side: String, slot: int,
		amount: int, stack_index: int = 0) -> void:
	if fx == null or ability == "":
		return
	var label := _battle_ability_label(ability, amount)
	var tint := Color("f2c775")
	var glow_kind := "gold"
	var burst_kind := "spark"
	var glow_size := 148.0
	var burst_scale := 0.72
	var font_size := 15
	match ability:
		"crit", "critical":
			tint = Color("f2c775")
			burst_kind = "star"
		"savage":
			tint = Color("ef9b64")
			glow_kind = "ember"
			burst_kind = "fire"
		"reaper":
			tint = Color("c2a8f1")
			glow_kind = "violet"
			burst_kind = "star"
		"dispel":
			tint = Color("b6dce2")
			glow_kind = "steel"
			burst_kind = "cleave"
		"piercing":
			tint = Color("dfe7ee")
			glow_kind = "steel"
			burst_kind = "cleave"
		"protect", "shield":
			tint = Color("87dce5")
			glow_kind = "blue"
			burst_kind = "shield"
		"thorns":
			tint = Color("8fd376")
			glow_kind = "green"
			burst_kind = "spark"
		"lifesteal":
			tint = Color("ef9b89")
			glow_kind = "ember"
			burst_kind = "arrow_up"
		"chain":
			tint = Color("d5c7ff")
			glow_kind = "violet"
			burst_kind = "lightning"
			burst_scale = 0.9
		"trample":
			tint = Color("f2c775")
			glow_kind = "gold"
			burst_kind = "cleave"
			burst_scale = 0.88
		"taunt":
			tint = Color("df9d8b")
			glow_kind = "ember"
			burst_kind = "shield"
		"cleanse":
			tint = Color("8fe2aa")
			glow_kind = "green"
			burst_kind = "spark"
		"regen", "regenerate":
			tint = Color("8fe2aa")
			glow_kind = "green"
			burst_kind = "arrow_up"
		"resurrect":
			tint = Color("f2c775")
			glow_kind = "gold"
			burst_kind = "star"
			burst_scale = 0.9
		"summon":
			tint = Color("c2a8f1")
			glow_kind = "violet"
			burst_kind = "star"
			glow_size = 176.0
			burst_scale = 0.92
		"evade":
			tint = Color("b6dce2")
			glow_kind = "steel"
			burst_kind = ""
		"stealth":
			tint = Color("b6dce2")
			glow_kind = "violet"
			burst_kind = "star"
		"scorch":
			tint = Color("ef9b64")
			glow_kind = "ember"
			burst_kind = "fire"
		"deep_chill":
			tint = Color("87dce5")
			glow_kind = "blue"
			burst_kind = "frost"
		"venom":
			tint = Color("8fd376")
			glow_kind = "green"
			burst_kind = "poison"
		"surge":
			tint = Color("d5c7ff")
			glow_kind = "violet"
			burst_kind = "lightning"
			burst_scale = 0.9
	var cue_pos := _battle_slot_above_center(side, slot) + Vector2(0, -18.0 - 20.0 * stack_index)
	fx.float_text(cue_pos, label, tint, font_size)
	if game.reduced_motion:
		return
	fx.glow(glow_kind, cue_pos, glow_size, 0.48)
	if burst_kind != "":
		fx.burst(burst_kind, cue_pos, burst_scale)
	fx.ping(cue_pos, tint, glow_size * 0.82, 0.3)
	if ability in ["scorch", "deep_chill", "venom", "surge"]:
		fx.burst("arrow_down", cue_pos + Vector2(0, -28), 0.62)


func _battle_impact(event: Dictionary) -> void:
	# Impact-side FX for a committed strike; never touches rules.
	if game.reduced_motion or fx == null or modal != "battle":
		return
	var side := str(event["side"])
	var data: Dictionary = event.get("data", {})
	var slot := int(data.get("slot", 0))
	var key := _battle_fx_key(side, slot)
	var defender := _battle_slot_above_center(side, slot)
	var element := str(data.get("element", ""))
	hit_shake[key] = elapsed
	tint_element[key] = element if element != "" else "hit"
	hit_tint[key] = elapsed
	# Only real strikes throw attack effects; damage-over-time ticks keep
	# their status burst from the spawn path (they carry no ranged/attacker).
	if not (data.has("ranged") or data.has("attacker_slot")):
		return
	impact_tint = ATTACK_TINT.get(element, ATTACK_TINT[""])
	# C++ ImpactBurst: physical spark shower at the struck card, tinted by
	# the attack's element (steel for neutral). Same class the summon ring
	# uses; presentation-only.
	if native_impact != null:
		native_impact.start(defender.x, defender.y, false)
		fx.spark_start(native_impact, impact_tint, PAGE_CENTER_OFFSET)
	if bool(data.get("ranged", false)):
		# The Three.js atlas supplies a separate elemental arrival burst; keep
		# the legacy burst as a safe fallback if the element has no atlas row.
		if element != "" and not fx.battle_vfx(element, "ranged_impact", defender, 0.95):
			fx.burst(element, defender, 0.9)
		return
	# Melee uses an element-specific warrior slash from the atlas; neutral hits
	# keep the original steel cleave.
	if element != "" and fx.battle_vfx(element, "melee", defender, 1.15):
		return
	var burst_kind := element if FX_DIRECTOR.BURSTS.has(element) else "cleave"
	fx.burst(burst_kind, defender, 1.15)


func _battle_event_has_ability_cue(event: Dictionary) -> bool:
	var kind := str(event.get("kind", ""))
	if kind in ["ability", "heal", "evade", "summon"]:
		return true
	var data: Dictionary = event.get("data", {})
	if data.has("ability"):
		return true
	var abilities: Array = data.get("abilities", [])
	return not abilities.is_empty()


func _spawn_battle_event(event: Dictionary, ability_stack_index: int = 0) -> void:
	# Visual response to a committed battle event; never touches rules.
	if fx == null or modal != "battle":
		return
	var kind := str(event["kind"])
	var side := str(event["side"])
	var data: Dictionary = event.get("data", {})
	var slot := int(data.get("slot", 0))
	var key := _battle_fx_key(side, slot)
	var defender := _battle_slot_center(side, slot)
	var above := _battle_slot_above_center(side, slot)
	var other := "enemy" if side == "player" else "player"
	var attacker := defender
	if data.has("attacker_slot"):
		attacker = _battle_slot_center(other, int(data["attacker_slot"]))
	match kind:
		"damage":
			var element := str(event.get("element", ""))
			if data.has("attacker_slot"):
				var shot := str(data.get("element", element))
				if bool(data.get("ranged", false)):
					# Ranged and chain arrivals travel toward the target's upper edge.
					if not game.reduced_motion:
						fx.projectile(attacker, above, shot)
						fx_spawn[int(event["seq"])] = elapsed + FX_DIRECTOR.flight_duration(shot)
				else:
					# Melee/trample: the attacker jumps; impact cues land above the foe.
					if not game.reduced_motion:
						if str(lunge.get("key", "")) == "":
							lunge = {"key": _battle_fx_key(other, int(data.get("attacker_slot", 0))),
									"target": key, "t": elapsed}
						target_mark = {"key": key, "t": elapsed}
						fx_spawn[int(event["seq"])] = elapsed + 0.16
				fx.shake(4.0, 0.18)
			else:
				# Turn-start fire/poison ticks resolve on their status holder.
				if element != "" and not game.reduced_motion:
					fx.burst(element, above, 1.05)
					if not game.reduced_motion:
						tint_element[key] = element
						hit_tint[key] = elapsed
						hit_shake[key] = elapsed
			var damage_ability := str(data.get("ability", ""))
			if damage_ability != "":
				_spawn_battle_ability_cue(damage_ability, side, slot,
						int(event.get("amount", 0)), ability_stack_index)
		"status":
			var applied := str(event.get("element", ""))
			var status_ability := str(data.get("ability", ""))
			if status_ability != "":
				_spawn_battle_ability_cue(status_ability, side, slot,
						int(event.get("amount", 0)), ability_stack_index)
			elif not game.reduced_motion:
				fx.burst(applied, above, 1.15)
				fx.burst("arrow_down", above + Vector2(0, -28), 0.72)
			status_attach["%s/%s" % [key, applied]] = elapsed
		"decay":
			# Per-turn countdown: the status icon ticks down with a flash.
			status_tick["%s/%s" % [key, str(event.get("element", ""))]] = elapsed
		"break":
			var gone := str(event.get("element", ""))
			if gone != "":
				if not game.reduced_motion:
					status_out["%s/%s" % [key, gone]] = elapsed
				if (
					not game.reduced_motion
					and not data.has("ability")
					and not bool(data.get("suppress_generic", false))
				):
					fx.burst(gone, above, 0.85)
			var break_ability := str(data.get("ability", ""))
			if break_ability != "":
				_spawn_battle_ability_cue(break_ability, side, slot,
						int(event.get("amount", 0)), ability_stack_index)
		"heal":
			var restored := int(event.get("amount", 0))
			var heal_ability := str(data.get("ability", ""))
			if heal_ability != "":
				_spawn_battle_ability_cue(heal_ability, side, slot, restored, ability_stack_index)
			else:
				# The simulation already committed HP restoration. Keep its text
				# still in reduced motion; bloom, ring and arrow are motion-gated.
				var heal_pos := above + Vector2(0, -18.0 - 20.0 * ability_stack_index)
				fx.float_text(heal_pos, "+%d HP" % restored, Color("8fe2aa"), 18)
				if not game.reduced_motion:
					fx.glow("green", heal_pos, 154.0, 0.52)
					fx.burst("arrow_up", heal_pos + Vector2(0, -22), 0.62)
					fx.ping(heal_pos, Color("8fe2aa"), 112.0, 0.3)
		"evade":
			# No hit landed: this cue stays distinct from an impact burst.
			var evade_ability := str(data.get("ability", "evade"))
			_spawn_battle_ability_cue(evade_ability, side, slot, 0, ability_stack_index)
		"summon":
			# The summon rule is already resolved; cue the newly filled slot.
			_spawn_battle_ability_cue("summon", side, slot,
					int(event.get("amount", 0)), ability_stack_index)
		"ability":
			var ability := str(data.get("ability", ""))
			if ability != "":
				_spawn_battle_ability_cue(ability, side, slot,
						int(event.get("amount", 0)), ability_stack_index)
			var extra_abilities: Array = data.get("abilities", [])
			for index in range(extra_abilities.size()):
				_spawn_battle_ability_cue(str(extra_abilities[index]), side, slot,
						int(event.get("amount", 0)), ability_stack_index + index + 1)
		"fall":
			var rarity := str(data.get("rarity", "common"))
			var frame: Texture2D = CARD_FRAMES.get("unit-" + rarity, UNIT_FRAME)
			var card_rect := _battle_slot_rect(side, slot)
			if not game.reduced_motion:
				fx.dissolve(Rect2(card_rect.position + PAGE_CENTER_OFFSET, card_rect.size), frame)
				fx.burst("star", above, 0.8)


func _draw_battle_floaters() -> void:
	for event in battle.fx_events:
		var seq := int(event["seq"])
		if not fx_spawn.has(seq):
			continue
		var age := elapsed - float(fx_spawn[seq])
		if age < 0.0 or age > 1.3:
			continue
		var side: String = str(event["side"])
		var kind: String = str(event["kind"])
		var evt_data: Dictionary = event.get("data", {})
		var slot := int(evt_data.get("slot", 0))
		var base := _battle_slot_rect(side, slot).get_center()
		var above := _battle_slot_above_center(side, slot)
		var alpha := 1.0 - age / 1.3
		var is_projectile: bool = bool(evt_data.get("ranged", false)) or str(event.get("element", "")) != ""
		if kind == "damage" and age < 0.4 and not game.reduced_motion and not is_projectile:
			var slash_alpha := (0.4 - age) / 0.4 * 0.9
			var tilt := -0.4 if side == "player" else 0.4
			draw_set_transform(PAGE_CENTER_OFFSET + base, tilt, Vector2.ONE)
			draw_texture_rect(FX_SLASH, Rect2(-90, -90, 180, 180), false, Color(1, 0.95, 0.9, slash_alpha))
			draw_set_transform(PAGE_CENTER_OFFSET)
		var text := ""
		var color := Color("df9d8b")
		var width := 140.0
		var font_size := 22
		if kind == "damage":
			text = "-%d" % int(event["amount"])
		elif kind == "status":
			if not evt_data.has("ability"):
				text = str(event["element"]).to_upper()
			var element_colors := {"fire": Color("ef9b64"), "poison": Color("8fd376"), "frost": Color("87dce5"), "lightning": Color("d5c7ff")}
			color = element_colors.get(str(event["element"]), Color("78ce9b"))
		elif kind == "break":
			if not evt_data.has("ability") and not bool(evt_data.get("suppress_generic", false)):
				text = str(event["element"]).to_upper() + " FADES"
			var fade_colors := {"fire": Color("ef9b64"), "poison": Color("8fd376"), "frost": Color("87dce5"), "lightning": Color("d5c7ff")}
			color = fade_colors.get(str(event["element"]), MUTED)
			width = 220.0
			font_size = 15
		if text == "":
			continue
		var rise := 0.0 if game.reduced_motion else age * 54.0
		# Impact pop: 1.45 -> 1.0 scale over the first 0.15 s (motion-gated).
		var pop := 1.0
		if not game.reduced_motion:
			pop = 1.0 + 0.45 * (1.0 - ease(minf(age / 0.15, 1.0), -1.6))
		var pos := above + Vector2(0, -rise)
		draw_set_transform(pos, 0.0, Vector2(pop, pop))
		_text(SERIF_BOLD, text, Rect2(-width * 0.5, 0.0, width, 32), font_size,
				Color(color, alpha), HORIZONTAL_ALIGNMENT_CENTER)
		draw_set_transform(PAGE_CENTER_OFFSET)


func _update_battle_arena(delta: float) -> void:
	if battle_arena == null or battle_arena_spin == null:
		return
	if modal == "battle" and not game.reduced_motion:
		battle_arena_spin.rotation.y += delta * 0.25

func _build_battle_arena() -> void:
	if battle_arena != null:
		return
	# Live 3D band: constructed on first battle entry, not during boot.
	battle_arena = SubViewport.new()
	_viewport_sync_key = ""
	battle_arena.size = Vector2i(2180, 848)
	battle_arena.transparent_bg = true
	battle_arena.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(battle_arena)
	var scene_root := Node3D.new()
	battle_arena.add_child(scene_root)
	battle_arena_spin = Node3D.new()
	scene_root.add_child(battle_arena_spin)
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color("35474d")
	stone.metallic = 0.10
	stone.roughness = 0.88
	var pedestal = load("res://assets/production/models/octagonal-pedestal-blockout.glb")
	if pedestal is PackedScene:
		var instance: Node = (pedestal as PackedScene).instantiate()
		if instance is Node3D:
			var pedestal_3d := instance as Node3D
			scene_root.add_child(pedestal_3d)
			for part in pedestal_3d.find_children("*", "MeshInstance3D", true, false):
				var mesh_part := part as MeshInstance3D
				if mesh_part != null:
					mesh_part.material_override = stone
			var bounds := _node_bounds(pedestal_3d)
			var longest: float = maxf(bounds.size.x, maxf(bounds.size.y, bounds.size.z))
			if longest > 0.001:
				var factor := 3.8 / longest
				pedestal_3d.scale = Vector3.ONE * factor
				bounds = _node_bounds(pedestal_3d)
				pedestal_3d.position.x -= bounds.position.x + bounds.size.x * 0.5
				pedestal_3d.position.y -= bounds.position.y
				pedestal_3d.position.z -= bounds.position.z + bounds.size.z * 0.5
	else:
		var fallback := MeshInstance3D.new()
		var fallback_mesh := CylinderMesh.new()
		fallback_mesh.top_radius = 3.0
		fallback_mesh.bottom_radius = 3.6
		fallback_mesh.height = 1.2
		fallback.mesh = fallback_mesh
		fallback.material_override = stone
		scene_root.add_child(fallback)
	# Faction rings, floating above the duel and counter-rotating.
	var ring_material_a := StandardMaterial3D.new()
	ring_material_a.albedo_color = Color("2ee6d6", 0.85)
	ring_material_a.emission_enabled = true
	ring_material_a.emission = Color("2ee6d6")
	ring_material_a.emission_energy_multiplier = 2.4
	var ring_a := MeshInstance3D.new()
	ring_a.mesh = _ring_mesh(2.35, 0.09)
	ring_a.material_override = ring_material_a
	ring_a.position = Vector3(-5.5, 1.5, 0.0)
	ring_a.rotation_degrees = Vector3(90, 0, 0)
	battle_arena_spin.add_child(ring_a)
	var ring_material_b := StandardMaterial3D.new()
	ring_material_b.albedo_color = Color("e08a4a", 0.85)
	ring_material_b.emission_enabled = true
	ring_material_b.emission = Color("e08a4a")
	ring_material_b.emission_energy_multiplier = 2.4
	var ring_b := MeshInstance3D.new()
	ring_b.mesh = _ring_mesh(2.35, 0.09)
	ring_b.material_override = ring_material_b
	ring_b.position = Vector3(5.5, 1.5, 0.0)
	ring_b.rotation_degrees = Vector3(90, 0, 0)
	battle_arena_spin.add_child(ring_b)
	# Obelisks framing the duel.
	for side_x in [-9.0, 9.0]:
		var obelisk := MeshInstance3D.new()
		var obelisk_mesh := BoxMesh.new()
		obelisk_mesh.size = Vector3(1.1, 7.0, 1.1)
		obelisk.mesh = obelisk_mesh
		obelisk.material_override = stone
		obelisk.position = Vector3(side_x, 3.5, -1.5)
		scene_root.add_child(obelisk)
	# Ground disc.
	var ground := MeshInstance3D.new()
	var ground_mesh := CylinderMesh.new()
	ground_mesh.top_radius = 13.0
	ground_mesh.bottom_radius = 13.0
	ground_mesh.height = 0.5
	ground.mesh = ground_mesh
	var ground_material := StandardMaterial3D.new()
	ground_material.albedo_color = Color("0b141a")
	ground_material.roughness = 1.0
	ground.material_override = ground_material
	ground.position = Vector3(0, -0.26, 0)
	scene_root.add_child(ground)
	# Camera and lighting.
	var camera := Camera3D.new()
	camera.position = Vector3(0, 8.5, 15.5)
	camera.rotation_degrees = Vector3(-28, 0, 0)
	camera.fov = 46
	scene_root.add_child(camera)
	_begin_light_group(0)
	var key_light := _make_directional_light(Color("9fd7ea"), 1.15, Vector3(-55, -25, 0))
	scene_root.add_child(key_light)
	var warm_fill := _make_omni_light(Color("ff9f5a"), 8.0, 22.0, Vector3(0, 4.5, 6))
	scene_root.add_child(warm_fill)

func _ring_mesh(radius: float, thickness: float) -> TorusMesh:
	var torus := TorusMesh.new()
	torus.inner_radius = radius - thickness
	torus.outer_radius = radius + thickness
	return torus

func _apply_summon_portal_profile() -> void:
	var profile := _summon_portal_profile()
	var accent := Color(str(profile.get("accent", "78ce9b")))
	var secondary := Color(str(profile.get("secondary", "66c9e8")))
	var rarity := _summon_portal_rarity_for_banner(summon_banner)
	var world_profile := _summon_world_profile(summon_banner)
	if summon_portal_surface_material != null:
		var source_center: Vector2 = world_profile.get("aperture_center", Vector2(689.0, 410.0))
		var source_size: Vector2 = world_profile.get("aperture_size", Vector2(180.0, 312.0))
		var source_top_left := source_center - source_size * 0.5
		var source_uv_rect := Vector4(
			source_top_left.x / SUMMON_WORLD_SOURCE_SIZE.x,
			source_top_left.y / SUMMON_WORLD_SOURCE_SIZE.y,
			source_size.x / SUMMON_WORLD_SOURCE_SIZE.x,
			source_size.y / SUMMON_WORLD_SOURCE_SIZE.y
		)
		summon_portal_surface_material.set_shader_parameter("world_uv_rect", source_uv_rect)
		summon_portal_surface_material.set_shader_parameter("primary_color", accent)
		summon_portal_surface_material.set_shader_parameter("secondary_color", secondary)
		summon_portal_surface_material.set_shader_parameter("aperture_shape", float(world_profile.get("aperture_shape", 0.0)))
		summon_portal_surface_material.set_shader_parameter("flow_rate", float(profile.get("surface_speed", 0.56)))
	if summon_portal_glow != null:
		summon_portal_glow.texture = SUMMON_PORTAL_GLOWS.get(summon_banner, FX_SPARK) as Texture2D
		summon_portal_glow.modulate = Color(accent, 0.17)
	var particle_texture: Texture2D = FX_RUNE_MOTE if str(profile.get("motif", "")) in ["leaf", "sigil"] else FX_SPARK
	for particle in summon_portal_particles:
		particle.texture = particle_texture
		particle.modulate = Color(secondary, 0.44)
	for i in range(summon_portal_rings.size()):
		var tint := accent if i % 2 == 0 else secondary
		if summon_banner == "rainbow":
			var spectrum: Array[Color] = [Color("d89181"), Color("d8bd79"), Color("8fbea0"), Color("8daec8")]
			tint = spectrum[i % spectrum.size()]
		summon_portal_rings[i].modulate = Color(tint, 0.22)
	if native_summon_portal_effect != null:
		native_summon_portal_effect.configure(int(SUMMON_PORTAL_TIER_BY_RARITY.get(rarity, 0)))
	summon_portal_profile_id = summon_banner


func _node_bounds(node: Node3D) -> AABB:
	var bounds := AABB()
	var started := false
	var stack: Array = [node]
	while not stack.is_empty():
		var current: Node = stack.pop_back()
		if current is MeshInstance3D:
			var local: AABB = (current as MeshInstance3D).get_aabb()
			var world: AABB = (current as Node3D).global_transform * local
			if not started:
				bounds = world
				started = true
			else:
				bounds = bounds.merge(world)
		for child in current.get_children():
			if child is Node3D:
				stack.append(child)
	return bounds

func _battle_key_rect(key: String) -> Rect2:
	if key.length() < 2:
		return Rect2()
	var side := "player" if key.substr(0, 1) == "p" else "enemy"
	return _battle_slot_rect(side, int(key.substr(1)))


func _battle_card_rect(rect: Rect2, key: String) -> Rect2:
	# Melee jump: the card travels TOWARD its target with a small arc and a
	# scale swell; struck-card shake rides along. No particles (pass-10 B4).
	if game.reduced_motion:
		return rect
	var off := Vector2.ZERO
	var scale := 1.0
	if str(lunge.get("key", "")) == key and float(lunge.get("t", -1.0)) >= 0.0:
		var k := _lunge_curve((elapsed - float(lunge["t"])) / LUNGE_DURATION)
		var target := _battle_key_rect(str(lunge.get("target", "")))
		var dir := target.get_center() - rect.get_center()
		var dist := dir.length()
		if dist > 1.0:
			off = dir.normalized() * minf(dist * 0.4, 300.0) * k
		off.y -= 30.0 * sin(PI * k)  # jump arc
		scale = 1.0 + 0.08 * k
	var shake_t := float(hit_shake.get(key, -1.0))
	if shake_t >= 0.0:
		var st := (elapsed - shake_t) / 0.35
		if st < 1.0:
			off.x += sin((elapsed - shake_t) * 55.0) * 6.0 * (1.0 - st)
			off.y += cos((elapsed - shake_t) * 61.0) * 3.0 * (1.0 - st)
	if scale != 1.0:
		var new_size := rect.size * scale
		return Rect2(rect.position + off - (new_size - rect.size) * 0.5, new_size)
	return Rect2(rect.position + off, rect.size)


func _lunge_curve(t: float) -> float:
	# Ease-out out (0..0.4), brief hold, ease-in return (0.55..1.0).
	if t < 0.0:
		return 0.0
	if t < 0.4:
		return ease(t / 0.4, -1.6)
	if t < 0.55:
		return 1.0
	if t < 1.0:
		return 1.0 - ease((t - 0.55) / 0.45, -1.6)
	return 0.0


func _draw_desktop_card(card: Dictionary, rect: Rect2, hero: bool, side: String, slot: int) -> void:
	var rarity := str(card.get("rarity", "common"))
	var glow: Color = RARITY_COLORS.get(rarity, RARITY_COLORS["common"])
	var key := _battle_fx_key(side, slot)
	rect = _battle_card_rect(rect, key)
	var frame_key := ("hero-" if hero else "unit-") + rarity
	var frame: Texture2D = CARD_FRAMES.get(frame_key, HERO_FRAME if hero else UNIT_FRAME)
	# Keep the battle portrait in the upper part of the transparent well;
	# the lower portion is reserved for the name, type and Strength readout.
	var card_content_scale_y := BATTLE_CARD_HEIGHT / 330.0
	var art := _card_frame_aperture(rect, frame_key, 86.0 * card_content_scale_y)
	var pulse := 0.08 if game.reduced_motion else 0.075 + 0.025 * (sin(elapsed * 1.8) + 1.0)
	# Layered translucent silhouettes create a soft outer halo without shaders.
	for i in range(8, 0, -1):
		draw_rect(rect.grow(float(i) * 3.0), Color(glow, pulse * 0.12))
	draw_rect(rect, Color("1a2d32"))
	var portrait_override := _battle_enemy_portrait_id(card) if side == "enemy" else ""
	_draw_portrait(card, art, portrait_override)
	# Impact tint flash (motion-gated): element colour or a white melee hit.
	if not game.reduced_motion and float(hit_tint.get(key, -1.0)) >= 0.0:
		var tt := (elapsed - float(hit_tint[key])) / 0.3
		if tt < 1.0:
			var tint_col := Color(1, 1, 1)
			var tkey := str(tint_element.get(key, "hit"))
			var element_colors := {"fire": Color("ef9b64"), "poison": Color("8fd376"),
					"frost": Color("87dce5"), "lightning": Color("d5c7ff")}
			if element_colors.has(tkey):
				tint_col = element_colors[tkey]
			draw_rect(art, Color(tint_col, (1.0 - tt) * 0.4))
	# Status wash: element colour over the art while a debuff is applied.
	for effect in ["fire", "poison", "frost", "lightning"]:
		if int(card["effects"].get(effect, 0)) > 0:
			var wash_col: Color = {"fire": Color("ef9b64"), "poison": Color("8fd376"),
					"frost": Color("87dce5"), "lightning": Color("d5c7ff")}.get(effect, TEAL)
			var a := 0.13
			var wipe := 1.0
			var skey := "%s/%s" % [key, effect]
			if not game.reduced_motion and status_attach.has(skey):
				var sk := (elapsed - float(status_attach[skey])) / 0.5
				if sk < 1.0:
					wipe = ease(maxf(sk, 0.0), -1.6)
			draw_rect(Rect2(art.position, Vector2(art.size.x * wipe, art.size.y)),
					Color(wash_col, a * (0.4 + 0.6 * wipe)))
			draw_rect(art, Color(wash_col, 0.45), false, 2)
	# Dissolve-out wash while an expired status fades away.
	for out_key in status_out.keys():
		if game.reduced_motion:
			continue
		if str(out_key).begins_with(key + "/"):
			var ok := (elapsed - float(status_out[out_key])) / 0.5
			if ok < 1.0:
				var out_col: Color = {"fire": Color("ef9b64"), "poison": Color("8fd376"),
						"frost": Color("87dce5"), "lightning": Color("d5c7ff")}.get(
						str(out_key).split("/")[1], TEAL)
				draw_rect(art, Color(out_col, (1.0 - ok) * 0.28))
	draw_texture_rect(frame, rect, false)
	# Rarity beam travelling exactly along the frame (pass-10 A3).
	_draw_frame_beam(rect, glow, _rarity_tier(rarity))
	# Every living enemy is a legal target after an attacker is readied; the
	# warm outline makes that rule visible before the click or keyboard action.
	var target_hovered := side == "enemy" and _battle_target_is_legal(slot) and _hovered(rect)
	if side == "enemy" and _battle_target_is_legal(slot):
		draw_rect(rect.grow(5.0), Color(Color("df9d8b"), 0.88 if target_hovered else 0.42),
				false, 2.0 if target_hovered else 1.2)
	if battle_keyboard_focus and battle_keyboard_focus_side == side \
			and battle_keyboard_focus_slot == slot:
		draw_rect(rect.grow(8.0), Color(TEAL, 0.96), false, 3.0)
		draw_rect(rect.grow(4.5), Color(TEAL, 0.34), false, 1.0)
	# Selection ring (our ready card) / aim ring (hovered enemy under the cursor).
	if side == "player" and battle.selected == slot and battle.result == "":
		draw_rect(rect.grow(6.0), Color(GOLD, 0.95), false, 3)
		draw_rect(rect.grow(11.0), Color(GOLD, 0.3), false, 1)
		_text(SANS, "READY", Rect2(rect.position.x, rect.position.y - 26, rect.size.x, 18),
				11, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	elif side == "enemy" and battle.selected >= 0 and battle.result == "" and _hovered(rect):
		draw_rect(rect.grow(6.0), Color("df9d8b", 0.95), false, 3)
		_text(SANS, "STRIKE", Rect2(rect.position.x, rect.position.y - 26, rect.size.x, 18),
				11, Color("df9d8b"), HORIZONTAL_ALIGNMENT_CENTER)
	# Target frame pulse while this card is the struck side (motion-gated).
	if not game.reduced_motion and str(target_mark.get("key", "")) == key \
			and float(target_mark.get("t", -1.0)) >= 0.0:
		var mk := (elapsed - float(target_mark["t"])) / 0.45
		if mk < 1.0:
			draw_rect(rect.grow(6.0), Color(GOLD, 0.75 * (1.0 - mk) * (0.6 + 0.4 * sin(mk * 18.0))), false, 3)
	if not game.reduced_motion:
		for i in range(4):
			var phase := elapsed * 0.8 + float(i) * 1.8
			var x := rect.position.x + 12.0 if i % 2 == 0 else rect.end.x - 12.0
			var y := rect.position.y + 28.0 + (0.5 + 0.5 * sin(phase)) * (rect.size.y - 56.0)
			draw_circle(Vector2(x, y), 2.0, Color(glow, 0.28 + 0.14 * sin(phase)))
	# --- interior: header strip, art, name, type, HP ---
	var inner_x := rect.position.x + 24
	var inner_w := rect.size.x - 48
	draw_rect(Rect2(inner_x, rect.position.y + 8, inner_w, 20), Color(0.025, 0.04, 0.045, 0.86))
	_text(SANS, ("HERO" if hero else "UNIT") + "  ·  " + rarity.to_upper(),
			Rect2(inner_x, rect.position.y + 10, inner_w, 16), 10, glow, HORIZONTAL_ALIGNMENT_CENTER)
	# Own element icon sits in the art's top-right corner.
	var element := str(card.get("element", ""))
	if ICONS.has(element):
		draw_texture_rect(ICONS[element], Rect2(art.end.x - 46, art.position.y + 6, 40, 40), false)
	# Status icons row along the art's bottom edge with countdown ticks.
	var effect_row := 0
	for effect in ["fire", "poison", "frost", "lightning"]:
		if not card["effects"].has(effect):
			continue
		var p := Vector2(art.position.x + 6 + effect_row * 34.0, art.end.y - 34)
		var effect_color: Color = ELEMENT_COLORS.get(effect, TEAL)
		draw_circle(p + Vector2(14, 14), 16, Color(effect_color, 0.22))
		draw_texture_rect(ICONS.get(effect, ICONS.get("campaign", UNIT_FRAME)),
				Rect2(p + Vector2(3, 3), Vector2(22, 22)), false, Color(1, 1, 1, 0.95))
		var skey := "%s/%s" % [key, effect]
		var count := int(card["effects"][effect])
		if not game.reduced_motion and status_tick.has(skey):
			var tk := (elapsed - float(status_tick[skey])) / 0.35
			if tk < 1.0:
				var pop := 1.0 + 0.5 * (1.0 - ease(maxf(tk, 0.0), -1.6))
				draw_circle(p + Vector2(14, 14), 16.0 * pop, Color(1, 1, 1, 0.35 * (1.0 - tk)))
		_text(SANS, str(count), Rect2(p.x, p.y - 2, 28, 16), 10, Color("fff6e2"),
				HORIZONTAL_ALIGNMENT_CENTER)
		effect_row += 1
	_text(SERIF_BOLD, str(card["name"]), Rect2(inner_x + 2,
			rect.position.y + 170.0 * card_content_scale_y,
			inner_w - 4, 24.0 * card_content_scale_y),
			15, INK, HORIZONTAL_ALIGNMENT_CENTER)
	var type_line := str(card["type"]).to_upper()
	if element != "":
		type_line += "  ·  " + element.to_upper()
	_text(SANS, type_line,
			Rect2(inner_x, rect.position.y + 194.0 * card_content_scale_y,
					inner_w, 16.0 * card_content_scale_y), 10, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	# HP bar + big HP number (pass-10: the stat is just HP).
	var hpr := clampf(float(card.get("strength", 0)) / maxf(1.0, float(card.get("max_strength", 1))), 0.0, 1.0)
	var hp_color := Color("78ce9b") if hpr > 0.5 else (Color("e0b45c") if hpr > 0.25 else Color("df6b5f"))
	var hp_bar_rect := Rect2(inner_x, rect.position.y + 216.0 * card_content_scale_y,
			inner_w, 12.0 * card_content_scale_y)
	draw_rect(hp_bar_rect, Color(0.02, 0.03, 0.035, 0.9))
	draw_rect(Rect2(hp_bar_rect.position, Vector2(inner_w * hpr, hp_bar_rect.size.y)), hp_color)
	draw_rect(hp_bar_rect, Color(GOLD, 0.35), false, 1)
	_text(SERIF_BOLD, str(card["strength"]), Rect2(inner_x,
			rect.position.y + 232.0 * card_content_scale_y,
			inner_w, 40.0 * card_content_scale_y),
			30, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "HP", Rect2(inner_x, rect.position.y + 274.0 * card_content_scale_y,
			inner_w, 16.0 * card_content_scale_y), 10, MUTED,
			HORIZONTAL_ALIGNMENT_CENTER)
	if int(card.get("shield", 0)) > 0:
		_text(SANS, "SHIELD %d" % int(card["shield"]), Rect2(inner_x,
				rect.position.y + 290.0 * card_content_scale_y,
				inner_w, 14.0 * card_content_scale_y),
				11, Color("66c9e8"), HORIZONTAL_ALIGNMENT_CENTER)


func _draw_portrait(card: Dictionary, rect: Rect2, portrait_override: String = "") -> void:
	# Real character art (batch 1 wired per ART_DIRECTION.md): hero portrait,
	# starter portraits, then card face for unported roster members.
	var id := str(card.get("id", ""))
	var portrait_id := portrait_override if not portrait_override.is_empty() else str(card.get("portrait", ""))
	draw_rect(rect, Color("17282d"))
	if id == str(GAME_STATE.HERO["id"]):
		_draw_art_cover(_unit_portrait("wayfarer"), rect)
	elif portrait_id == "hollow":
		# Hollow remains the fallback for leaders and modes without a themed projection.
		_draw_art_cover(HOLLOW_PORTRAIT, rect)
	else:
		if portrait_id.is_empty():
			_draw_art_cover(_unit_portrait(id), rect, Color(1, 1, 1, 0.9))
		else:
			_draw_art_cover(_unit_portrait(portrait_id), rect)

func _draw_desktop_unavailable() -> void:
	var copy: Array = DESCRIPTIONS.get(modal, ["This destination awaits.", "This feature is not implemented yet."])
	_section_header("THE WORLD", _title_for(modal), copy[0])
	_draw_ornate_panel(Rect2(305, 295, 1565, 500), 0.94)
	if ICONS.has(modal):
		draw_texture_rect(ICONS[modal], Rect2(983, 355, 210, 210), false)
	_text(SERIF, copy[1], Rect2(420, 603, 1330, 32), 19, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_draw_button(Rect2(862, 685, 450, 65), "RETURN TO WORLD", false)

func _codex_is_discovered(card: Dictionary, kind: String) -> bool:
	var id := str(card.get("id", ""))
	if kind == "hero" and id == str(GAME_STATE.HERO["id"]):
		return true
	return game.owned.has(id)

func _codex_record(card: Dictionary, kind: String) -> Dictionary:
	return {
		"id": str(card.get("id", "")),
		"card": card,
		"kind": kind,
		"discovered": _codex_is_discovered(card, kind),
	}

func _codex_status_matches(discovered: bool) -> bool:
	match codex_status:
		"discovered": return discovered
		"undiscovered": return not discovered
		_: return true

func _codex_category_records(category_id: String) -> Array:
	var records: Array = []
	if codex_kind in ["all", "heroes"]:
		for card in GAME_STATE.HEROES:
			if str(card.get("category", "")) != category_id:
				continue
			var record := _codex_record(card, "hero")
			if _codex_status_matches(bool(record["discovered"])):
				records.append(record)
	if codex_kind in ["all", "units"]:
		for card in game.all_units():
			if str(card.get("category", "")) != category_id:
				continue
			var record := _codex_record(card, "unit")
			if _codex_status_matches(bool(record["discovered"])):
				records.append(record)
	return records

func _codex_visible_records() -> Array:
	var records: Array = []
	for biome in GAME_STATE.CAMPAIGN_BIOMES:
		var category_id := str(biome["id"])
		if codex_category != "ALL" and codex_category != category_id:
			continue
		records.append_array(_codex_category_records(category_id))
	return records

func _codex_category_counts(category_id: String) -> Array:
	var total := 0
	var discovered := 0
	if codex_kind in ["all", "heroes"]:
		for card in GAME_STATE.HEROES:
			if str(card.get("category", "")) == category_id:
				total += 1
				if _codex_is_discovered(card, "hero"):
					discovered += 1
	if codex_kind in ["all", "units"]:
		for card in game.all_units():
			if str(card.get("category", "")) == category_id:
				total += 1
				if _codex_is_discovered(card, "unit"):
					discovered += 1
	return [discovered, total]

func _codex_page_count(records: Array) -> int:
	return maxi(1, ceili(float(records.size()) / 4.0))

func _codex_card_rect(index: int) -> Rect2:
	var column := index % 2
	var row := int(index / 2)
	return Rect2(CODEX_GRID_ORIGIN + Vector2(
			float(column) * (CODEX_CARD_SIZE.x + CODEX_CARD_GAP.x),
			float(row) * (CODEX_CARD_SIZE.y + CODEX_CARD_GAP.y)), CODEX_CARD_SIZE)

func _codex_category_rect(index: int) -> Rect2:
	return Rect2(315, 412.0 + float(index) * 40.0, 230, 34)

func _codex_record_index(records: Array, id: String) -> int:
	for index in range(records.size()):
		if str(records[index]["id"]) == id:
			return index
	return -1

func _codex_biome_data(category_id: String) -> Dictionary:
	for biome in GAME_STATE.CAMPAIGN_BIOMES:
		if str(biome["id"]) == category_id:
			return biome
	return {}

func _draw_codex_filters() -> void:
	var kinds: Array[String] = ["all", "heroes", "units"]
	for index in range(CODEX_KIND_RECTS.size()):
		var rect: Rect2 = CODEX_KIND_RECTS[index]
		var active: bool = codex_kind == kinds[index]
		_draw_button(rect, CODEX_KIND_BUTTONS[index], active)
	var statuses: Array[String] = ["all", "discovered", "undiscovered"]
	for index in range(CODEX_STATUS_RECTS.size()):
		var rect: Rect2 = CODEX_STATUS_RECTS[index]
		var active: bool = codex_status == statuses[index]
		_draw_button(rect, CODEX_STATUS_BUTTONS[index], active)

func _draw_codex_sidebar() -> void:
	_draw_ornate_panel(CODEX_SIDEBAR, 0.97)
	_text(SANS, "BIOME INDEX", Rect2(323, 346, 160, 18), 10, GOLD)
	_text(SANS, "FOUND / ALL", Rect2(430, 346, 110, 18), 9, MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	var all_active := codex_category == "ALL"
	_draw_box(CODEX_CATEGORY_ALL_RECT, Color("294044") if all_active else Color("17272d"),
			Color(GOLD, 0.82 if all_active else 0.3))
	var all_counts := [0, 0]
	for biome in GAME_STATE.CAMPAIGN_BIOMES:
		var category_counts := _codex_category_counts(str(biome["id"]))
		all_counts[0] += int(category_counts[0])
		all_counts[1] += int(category_counts[1])
	_text(SANS, "ALL BIOMES", Rect2(326, 380, 130, 16), 11, GOLD if all_active else INK)
	_text(SANS, "%d / %d" % [int(all_counts[0]), int(all_counts[1])],
			Rect2(452, 380, 84, 16), 10, TEAL, HORIZONTAL_ALIGNMENT_RIGHT)
	for index in range(GAME_STATE.CAMPAIGN_BIOMES.size()):
		var biome: Dictionary = GAME_STATE.CAMPAIGN_BIOMES[index]
		var category_id := str(biome["id"])
		var rect := _codex_category_rect(index)
		var active := codex_category == category_id
		var hover := _hovered(rect)
		_draw_box(rect, Color("294044") if active or hover else Color("17272d"),
				Color(GOLD, 0.78 if active else 0.28))
		_text(SANS, category_id, Rect2(rect.position.x + 10, rect.position.y + 9, 116, 16),
				10, GOLD if active else INK)
		var counts := _codex_category_counts(category_id)
		_text(SANS, "%d / %d" % [int(counts[0]), int(counts[1])],
				Rect2(rect.end.x - 92, rect.position.y + 9, 80, 16), 10, TEAL,
				HORIZONTAL_ALIGNMENT_RIGHT)

func _draw_codex_card(record: Dictionary, rect: Rect2) -> void:
	var card: Dictionary = record["card"]
	var id := str(record["id"])
	var kind := str(record["kind"])
	var discovered := bool(record["discovered"])
	var rarity := str(card.get("rarity", "common"))
	var rarity_color: Color = RARITY_COLORS.get(rarity, RARITY_COLORS["common"])
	var selected := id == codex_selected_id
	var hover := _hovered(rect)
	_draw_box(rect, Color("18282e") if selected or hover else Color("111e24"),
			Color(GOLD, 0.92 if selected else (0.58 if hover else 0.28)))
	draw_rect(Rect2(rect.position, Vector2(rect.size.x, 5)), Color(rarity_color, 0.9))
	var frame_key := kind + "-" + rarity
	var frame: Texture2D = CARD_FRAMES.get(frame_key, UNIT_FRAME)
	var frame_rect := Rect2(rect.position + Vector2(12, 16), Vector2(100, 166))
	var aperture := _card_frame_aperture(frame_rect, frame_key)
	draw_rect(aperture, Color("101a20"))
	var portrait: Texture2D = HERO_PORTRAIT if id == str(GAME_STATE.HERO["id"]) else _unit_portrait(id)
	_draw_art_cover(portrait, aperture)
	draw_texture_rect(frame, frame_rect, false)
	if not discovered:
		draw_rect(aperture, Color(0.01, 0.025, 0.035, 0.48))
		draw_texture_rect(LOCK_ICON, Rect2(aperture.get_center() - Vector2.ONE * 16, Vector2.ONE * 32), false)
	var text_x := rect.position.x + 122
	var text_width := rect.size.x - 134
	_text(SANS, ("HERO" if kind == "hero" else "UNIT") + "  ·  " + rarity.to_upper(),
			Rect2(text_x, rect.position.y + 17, text_width, 16), 9, rarity_color)
	_text_wrap(SERIF_BOLD, str(card.get("name", "Unknown")),
			Rect2(text_x, rect.position.y + 39, text_width, 39), 13, INK if discovered else MUTED, 2)
	_text(SANS, str(card.get("category", "UNKNOWN")),
			Rect2(text_x, rect.position.y + 83, text_width, 16), 10, GOLD)
	var style := str(card.get("type", "melee")).to_upper()
	if card.has("element"):
		style += "  ·  " + str(card["element"]).to_upper()
	else:
		style += "  ·  NEUTRAL"
	_text(SANS, style, Rect2(text_x, rect.position.y + 106, text_width, 18), 9, TEAL)
	_text(SANS, game.rarity_stars(rarity), Rect2(text_x, rect.position.y + 128, text_width, 16), 10, GOLD)
	_text(SERIF_BOLD, "STR  %d" % int(card.get("strength", 0)),
			Rect2(text_x, rect.position.y + 150, text_width, 22), 14, GOLD if discovered else MUTED)
	draw_line(Vector2(rect.position.x + 12, rect.position.y + 192),
			Vector2(rect.end.x - 12, rect.position.y + 192), Color(GOLD, 0.25), 1)
	var status := "DISCOVERED" if discovered else ("SEALED · SUMMON POOL" if kind == "unit" else "FIELD LEGEND")
	_text(SANS, status, Rect2(rect.position.x + 14, rect.position.y + 207, rect.size.x - 28, 20),
			9, TEAL if discovered else MUTED)
	if card.has("element") and ICONS.has(str(card["element"])):
		draw_texture_rect(ICONS[str(card["element"])], Rect2(rect.end.x - 36, rect.end.y - 38, 24, 24), false)

func _draw_codex_detail(record: Dictionary) -> void:
	var panel := CODEX_DETAIL_PANEL
	_draw_ornate_panel(panel, 0.97)
	_text(SANS, "RECORD DETAIL", Rect2(panel.position.x + 18, panel.position.y + 14, 330, 18), 10, GOLD)
	if record.is_empty():
		_text(SERIF_BOLD, "No record selected", Rect2(panel.position.x + 18, panel.position.y + 92, 335, 34),
				19, INK, HORIZONTAL_ALIGNMENT_CENTER)
		_text_wrap(SANS, "Try another biome or clear a filter to widen the field ledger.",
				Rect2(panel.position.x + 28, panel.position.y + 142, 315, 80), 12, MUTED, 3)
		return
	var card: Dictionary = record["card"]
	var id := str(record["id"])
	var kind := str(record["kind"])
	var discovered := bool(record["discovered"])
	var rarity := str(card.get("rarity", "common"))
	var rarity_color: Color = RARITY_COLORS.get(rarity, RARITY_COLORS["common"])
	var frame_key := kind + "-" + rarity
	var frame: Texture2D = CARD_FRAMES.get(frame_key, UNIT_FRAME)
	var frame_rect := Rect2(panel.position.x + 18, panel.position.y + 54, 126, 186)
	var aperture := _card_frame_aperture(frame_rect, frame_key)
	draw_rect(aperture, Color("101a20"))
	var portrait: Texture2D = HERO_PORTRAIT if id == str(GAME_STATE.HERO["id"]) else _unit_portrait(id)
	_draw_art_cover(portrait, aperture)
	draw_texture_rect(frame, frame_rect, false)
	if not discovered:
		draw_rect(aperture, Color(0.01, 0.025, 0.035, 0.48))
		draw_texture_rect(LOCK_ICON, Rect2(aperture.get_center() - Vector2.ONE * 21, Vector2.ONE * 42), false)
	var info_x := panel.position.x + 158
	var info_width := panel.size.x - 178
	_text(SANS, "HERO  /  CHRONICLE" if kind == "hero" else "UNIT  /  COLLECTION",
			Rect2(info_x, panel.position.y + 62, info_width, 18), 9, rarity_color)
	_text_wrap(SERIF_BOLD, str(card.get("name", "Unknown")),
			Rect2(info_x, panel.position.y + 86, info_width, 48), 17, INK, 2)
	_text(SANS, str(card.get("category", "UNKNOWN")),
			Rect2(info_x, panel.position.y + 140, info_width, 18), 11, GOLD)
	_text(SANS, "%s  ·  %s" % [rarity.to_upper(), str(card.get("type", "melee")).to_upper()],
			Rect2(info_x, panel.position.y + 165, info_width, 18), 10, rarity_color)
	var record_strength := int(card.get("strength", 0))
	var owned_card: Dictionary = game.card_by_id(id) if discovered else {}
	if not owned_card.is_empty():
		record_strength = int(game.modified_card(owned_card).get("strength", record_strength))
	_text(SERIF_BOLD, "STRENGTH  %d" % record_strength,
			Rect2(info_x, panel.position.y + 193, info_width, 26), 16, TEAL)
	_text(SANS, "RARITY STARS  ·  " + game.rarity_stars(rarity),
			Rect2(info_x, panel.position.y + 220, info_width, 18), 10, GOLD)
	if card.has("element"):
		_text(SANS, "ELEMENT  ·  " + str(card["element"]).to_upper(),
				Rect2(info_x, panel.position.y + 241, info_width, 18), 10, TEAL)
	draw_line(Vector2(panel.position.x + 18, panel.position.y + 267),
			Vector2(panel.end.x - 18, panel.position.y + 267), Color(GOLD, 0.30), 1)
	var biome := _codex_biome_data(str(card.get("category", "")))
	var biome_name := str(biome.get("name", card.get("category", "the unknown")))
	var biome_copy := str(biome.get("subtitle", "A road not yet mapped."))
	var description := "A recorded hero of %s. %s" % [biome_name, biome_copy] if kind == "hero" \
			else "A %s unit from %s. %s" % [str(card.get("type", "melee")), biome_name, biome_copy]
	_text_wrap(SANS, description, Rect2(panel.position.x + 20, panel.position.y + 282, panel.size.x - 40, 78),
			11, MUTED, 4)
	var status := "IN YOUR COLLECTION" if discovered else ("SUMMON POOL · NOT YET OWNED" if kind == "unit" else "FIELD LEGEND · NOT IN YOUR FORMATION")
	_text(SANS, status, Rect2(panel.position.x + 18, panel.position.y + 374, panel.size.x - 36, 18),
			9, TEAL if discovered else GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	var progression_panel := Rect2(panel.position.x + 18, panel.position.y + 402, panel.size.x - 36, 102)
	if kind == "hero":
		_draw_box(progression_panel, Color("0b161b"), Color(GOLD, 0.34))
		if id == str(GAME_STATE.HERO["id"]):
			_text(SANS, "ACTIVE HERO ABILITY", Rect2(progression_panel.position.x + 12, progression_panel.position.y + 10, progression_panel.size.x - 24, 15), 9, GOLD)
			_text(SERIF_BOLD, "RALLY", Rect2(progression_panel.position.x + 12, progression_panel.position.y + 30, progression_panel.size.x - 24, 22), 15, INK)
			_text_wrap(SANS, "+3 Strength for four turns. Cooldown 4; cast at the start of your turn.",
					Rect2(progression_panel.position.x + 12, progression_panel.position.y + 55, progression_panel.size.x - 24, 38), 10, TEAL, 2)
		else:
			_text(SANS, "HERO CHRONICLE", Rect2(progression_panel.position.x + 12, progression_panel.position.y + 10, progression_panel.size.x - 24, 15), 9, GOLD)
			var hero_record_copy := "Elemental affinity · " + str(card.get("element", "neutral")).to_upper() if card.has("element") else "This field legend is not the active leader."
			_text_wrap(SANS, hero_record_copy, Rect2(progression_panel.position.x + 12, progression_panel.position.y + 32, progression_panel.size.x - 24, 52), 10, MUTED, 3)
	elif discovered:
		_draw_box(progression_panel, Color("0b161b"), Color(GOLD, 0.34))
		var record_unit: Dictionary = game.unit_by_id(id)
		if record_unit.is_empty():
			record_unit = card
		var record_skill: Dictionary = game.skill_for(record_unit)
		_text(SANS, "INNATE SKILL  ·  %s" % str(record_skill.get("name", "NONE")),
				Rect2(progression_panel.position.x + 12, progression_panel.position.y + 9, progression_panel.size.x - 24, 16), 10, GOLD)
		_text_wrap(SANS, str(record_skill.get("text", "No skill record.")),
				Rect2(progression_panel.position.x + 12, progression_panel.position.y + 31, progression_panel.size.x - 24, 38), 10, TEAL, 2)
		var passive_pips := ""
		for pip in range(3):
			passive_pips += "●" if pip < game.passive_slots(rarity) else "○"
		_text(SANS, "PASSIVE SLOTS  " + passive_pips,
				Rect2(progression_panel.position.x + 12, progression_panel.position.y + 76, progression_panel.size.x - 24, 15), 9, MUTED)
	elif kind == "unit":
		_text(SANS, "Sealed records reveal their skill when added to your collection.",
				Rect2(panel.position.x + 22, panel.position.y + 404, panel.size.x - 44, 38), 10, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		_draw_button(CODEX_SUMMON_BUTTON, "VISIT THE SUMMON RITE", true)

func _draw_desktop_codex() -> void:
	_draw_page_backdrop(_lazy_texture(VAULT_BG_PATH, WORLD_WILDS))
	_section_header("THE WAYFARER'S FIELD CODEX", "Records of the road",
			"Heroes and creatures are grouped by biome; sealed units can be pursued through the Summon rite.")
	_draw_codex_filters()
	_draw_codex_sidebar()
	var records := _codex_visible_records()
	var page_count := _codex_page_count(records)
	codex_page = clampi(codex_page, 0, page_count - 1)
	var page_start := codex_page * 4
	var selected_record: Dictionary = {}
	if records.is_empty():
		codex_selected_id = ""
	else:
		var selected_index := _codex_record_index(records, codex_selected_id)
		if selected_index < page_start or selected_index >= mini(records.size(), page_start + 4):
			codex_selected_id = str(records[page_start]["id"])
		for slot in range(mini(4, records.size() - page_start)):
			var index := page_start + slot
			_draw_codex_card(records[index], _codex_card_rect(slot))
		selected_index = _codex_record_index(records, codex_selected_id)
		if selected_index >= 0:
			selected_record = records[selected_index]
	_draw_codex_detail(selected_record)
	if records.is_empty():
		_draw_ornate_panel(Rect2(575, 344, 586, 518), 0.95)
		_text(SERIF_BOLD, "No records in this entry", Rect2(610, 520, 516, 34), 19, INK, HORIZONTAL_ALIGNMENT_CENTER)
		_text(SANS, "Change the filters or select another biome.", Rect2(610, 565, 516, 22), 12, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	var back_enabled := codex_page > 0
	var next_enabled := codex_page < page_count - 1
	_draw_button(CODEX_PAGE_BACK, "‹", back_enabled)
	_draw_button(CODEX_PAGE_NEXT, "›", next_enabled)
	_text(SANS, "%d / %d  ·  %d RECORDS" % [codex_page + 1, page_count, records.size()],
			Rect2(1226, 893, 140, 20), 9, MUTED, HORIZONTAL_ALIGNMENT_CENTER)

func _retreat_focus_rect() -> Rect2:
	return RETREAT_LEAVE_BUTTON if retreat_focus_index == RETREAT_FOCUS_LEAVE else RETREAT_STAY_BUTTON


func _retreat_confirmation_action(index: int) -> void:
	retreat_keyboard_focus = false
	retreat_focus_index = RETREAT_FOCUS_STAY
	if index == RETREAT_FOCUS_STAY:
		confirm_retreat = false
		return
	if index == RETREAT_FOCUS_LEAVE:
		confirm_retreat = false
		_transition_to(pending_route)
		notice = ""


func _draw_retreat_confirmation() -> void:
	draw_rect(Rect2(0, 0, 1920, 1080), Color(0.005, 0.01, 0.015, 0.8))
	# BDe color-coded tops: danger context gets Window_top_red.
	_draw_window_chrome(Rect2(605, 335, 710, 340), "", Rect2(), false, Color(1.0, 0.5, 0.45))
	_text(SERIF_BOLD, "LEAVE WITHOUT REWARD?" if battle_reward_pending else "RETREAT FROM BATTLE?", Rect2(635, 412, 650, 40), 25, INK, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "The reward could not be saved and will be lost." if battle_reward_pending else "Your current battle will be lost. No coins are awarded.", Rect2(640, 460, 640, 25), 14, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_draw_button(RETREAT_STAY_BUTTON, "STAY" if battle_reward_pending else "KEEP FIGHTING", false)
	_draw_button(RETREAT_LEAVE_BUTTON, "LEAVE" if battle_reward_pending else "RETREAT", true)
	if retreat_keyboard_focus:
		draw_rect(_retreat_focus_rect().grow(4.0), Color(TEAL, 0.92), false, 1.5)
	_text(SANS, "TAB / D-PAD SELECT  ·  ENTER / A CONFIRM  ·  ESC / B CANCEL",
			Rect2(650, 635, 620, 18), 9, MUTED, HORIZONTAL_ALIGNMENT_CENTER)

func _battle_return_route() -> String:
	if battle_dungeon_id != "":
		return "dungeon"
	return "arena" if battle_arena_tier >= 0 else "campaign"

func _navigate(destination: String) -> void:
	_controller_clear_navigation()
	battle_keyboard_focus = false
	battle_keyboard_focus_slot = -1
	history_open = false
	audio_settings_open = false
	audio_keyboard_focus = false
	audio_focus_index = AUDIO_FOCUS_MUTE
	audio_drag_index = -1
	confirm_retreat = false
	retreat_keyboard_focus = false
	retreat_focus_index = RETREAT_FOCUS_STAY
	battle_guide_open = false
	results_open = false
	results_keyboard_focus = false
	summon_pool_open = false
	summon_pool_keyboard_focus = false
	summon_results_keyboard_focus = false
	summon_idle_keyboard_focus = false
	summon_idle_focus_index = 0
	inventory_keyboard_focus = false
	inventory_focus_index = 0
	deck_keyboard_focus = false
	deck_focus_index = 0
	deck_focus_return_valid = false
	deck_focus_return_index = 0
	deck_focus_return_key = ""
	more_menu_open = false
	more_menu_keyboard_focus = false
	more_menu_focus_index = 0
	town_keyboard_focus = false
	sparring_info = -1
	sparring_info_keyboard_focus = false
	sparring_info_focus_index = SPARRING_INFO_FOCUS_CLOSE
	sparring_pick = -1
	sparring_picker_page = 0
	sparring_picker_keyboard_focus = false
	sparring_picker_focus_index = 0
	if modal == "battle" and (battle.result == "" or battle_reward_pending) and destination != "battle":
		pending_route = destination
		confirm_retreat = true
		retreat_keyboard_focus = true
		retreat_focus_index = RETREAT_FOCUS_STAY
		return
	_transition_to(destination)
	notice = ""
	desktop_message = ""

func _gui_input(event: InputEvent) -> void:
	if transition_active:
		accept_event()
		return
	if history_open and event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		_history_scroll(1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else -1)
		accept_event()
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_desktop_down(event.position)
		else:
			_desktop_up(event.position)
		accept_event()
	elif event is InputEventMouseMotion:
		if dragging:
			_desktop_move(event.position)
			accept_event()
		else:
			var redraw_hover: bool = bool(game.reduced_motion)
			if shell_keyboard_focus:
				shell_keyboard_focus = false
				redraw_hover = true
			if shell_focus_return_valid:
				shell_focus_return_valid = false
				redraw_hover = true
			if more_menu_keyboard_focus:
				more_menu_keyboard_focus = false
				redraw_hover = true
			if audio_keyboard_focus:
				audio_keyboard_focus = false
				redraw_hover = true
			if card_info_keyboard_focus:
				card_info_keyboard_focus = false
				card_info_focus_return_valid = false
				redraw_hover = true
			if retreat_keyboard_focus:
				retreat_keyboard_focus = false
				redraw_hover = true
			if results_keyboard_focus:
				results_keyboard_focus = false
				redraw_hover = true
			if sparring_info_keyboard_focus:
				sparring_info_keyboard_focus = false
				redraw_hover = true
			if sparring_picker_keyboard_focus:
				sparring_picker_keyboard_focus = false
				sparring_picker_focus_index = 0
				redraw_hover = true
			if summon_pool_keyboard_focus:
				summon_pool_keyboard_focus = false
				redraw_hover = true
			if summon_results_keyboard_focus:
				summon_results_keyboard_focus = false
				redraw_hover = true
			if redraw_hover:
				# Static mode still needs a redraw for pointer hover/focus hand-off.
				queue_redraw()
	elif event is InputEventScreenTouch:
		if event.pressed and active_touch == -1:
			active_touch = event.index
			_desktop_down(event.position)
		elif not event.pressed and event.index == active_touch:
			_desktop_up(event.position)
			active_touch = -1
		accept_event()
	elif event is InputEventScreenDrag and event.index == active_touch:
		_desktop_move(event.position)
		accept_event()

func _controller_uses_local_navigation() -> bool:
	return audio_settings_open or confirm_retreat or results_open or history_open \
			or battle_guide_open or card_info_open or more_menu_open \
			or (modal == "deck" and deck_keyboard_focus) \
			or (modal == "inventory" and inventory_keyboard_focus) \
			or (modal == "summon" and (summon_pool_open or summon_phase != "idle" \
				or summon_idle_keyboard_focus)) \
			or (modal == "battle" and battle_keyboard_focus) \
			or modal == "town" \
			or (modal == "sparring" and (sparring_info >= 0 or sparring_pick >= 0))


func _controller_button_keycode(button_index: int) -> int:
	match button_index:
		JOY_BUTTON_A:
			return KEY_ENTER
		JOY_BUTTON_B, JOY_BUTTON_BACK:
			return KEY_ESCAPE
		JOY_BUTTON_X:
			if modal in ["deck", "inventory", "summon"]:
				return KEY_F
			return KEY_SPACE
		JOY_BUTTON_Y:
			return KEY_B if modal == "battle" else KEY_TAB
		JOY_BUTTON_START, JOY_BUTTON_RIGHT_SHOULDER:
			return KEY_TAB
		JOY_BUTTON_LEFT_SHOULDER:
			return KEY_TAB
	return KEY_NONE


func _controller_button_shifted(button_index: int) -> bool:
	return button_index == JOY_BUTTON_LEFT_SHOULDER


func _controller_direction_for_button(button_index: int) -> int:
	match button_index:
		JOY_BUTTON_DPAD_UP:
			return KEY_UP
		JOY_BUTTON_DPAD_DOWN:
			return KEY_DOWN
		JOY_BUTTON_DPAD_LEFT:
			return KEY_LEFT
		JOY_BUTTON_DPAD_RIGHT:
			return KEY_RIGHT
	return KEY_NONE


func _controller_dispatch_key(keycode: int, shift_pressed: bool = false) -> void:
	var key_event := InputEventKey.new()
	key_event.keycode = keycode
	key_event.pressed = true
	key_event.shift_pressed = shift_pressed
	_unhandled_key_input(key_event)


func _controller_dispatch_direction(direction_key: int) -> void:
	if not _controller_uses_local_navigation() and _shell_keyboard_available():
		_controller_dispatch_key(KEY_TAB, direction_key in [KEY_LEFT, KEY_UP])
		return
	var mapped_key := direction_key
	if more_menu_open or (results_open and modal == "battle") or (history_open and modal == "battle"):
		if direction_key in [KEY_LEFT, KEY_UP]:
			mapped_key = KEY_UP
		else:
			mapped_key = KEY_DOWN
	_controller_dispatch_key(mapped_key)


func _controller_axis_direction_key() -> int:
	if maxf(absf(controller_axis_x), absf(controller_axis_y)) < 0.45:
		return KEY_NONE
	if absf(controller_axis_x) >= absf(controller_axis_y):
		return KEY_LEFT if controller_axis_x < 0.0 else KEY_RIGHT
	return KEY_UP if controller_axis_y < 0.0 else KEY_DOWN


func _controller_set_repeat_direction(direction_key: int, source: String) -> void:
	controller_repeat_direction = direction_key
	controller_repeat_source = source
	controller_repeat_timer = 0.34
	_controller_dispatch_direction(direction_key)


func _controller_clear_repeat_direction(source: String) -> void:
	if controller_repeat_source != source:
		return
	controller_repeat_direction = KEY_NONE
	controller_repeat_source = ""
	controller_repeat_timer = 0.0


func _controller_clear_navigation() -> void:
	controller_axis_x = 0.0
	controller_axis_y = 0.0
	controller_axis_direction = KEY_NONE
	controller_repeat_direction = KEY_NONE
	controller_repeat_source = ""
	controller_repeat_timer = 0.0


func _controller_update_repeat(delta: float) -> void:
	if controller_repeat_direction == KEY_NONE:
		return
	controller_repeat_timer -= delta
	if controller_repeat_timer > 0.0:
		return
	_controller_dispatch_direction(controller_repeat_direction)
	controller_repeat_timer = 0.13


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventJoypadButton:
		var direction_key := _controller_direction_for_button(event.button_index)
		if direction_key != KEY_NONE:
			var direction_source := "button:%d:%d" % [event.device, event.button_index]
			if event.pressed:
				_controller_set_repeat_direction(direction_key, direction_source)
			else:
				_controller_clear_repeat_direction(direction_source)
			get_viewport().set_input_as_handled()
			return
		if not event.pressed:
			return
		var keycode := _controller_button_keycode(event.button_index)
		if keycode == KEY_NONE:
			return
		_controller_dispatch_key(keycode, _controller_button_shifted(event.button_index))
		get_viewport().set_input_as_handled()
		return
	if not event is InputEventJoypadMotion:
		return
	if event.axis == JOY_AXIS_LEFT_X:
		controller_axis_x = event.axis_value
	elif event.axis == JOY_AXIS_LEFT_Y:
		controller_axis_y = event.axis_value
	else:
		return
	var axis_direction := _controller_axis_direction_key()
	if axis_direction != controller_axis_direction:
		controller_axis_direction = axis_direction
		var axis_source := "axis:%d" % event.device
		if axis_direction == KEY_NONE:
			_controller_clear_repeat_direction(axis_source)
		else:
			_controller_set_repeat_direction(axis_direction, axis_source)
	get_viewport().set_input_as_handled()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if transition_active:
		# A directional wipe owns the whole canvas; never route a page shortcut
		# through the veil while the destination is still changing.
		get_viewport().set_input_as_handled()
		return
	if opening_intro_active:
		if event.keycode in [KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			_finish_opening_intro()
		queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if audio_settings_open:
		match event.keycode:
			KEY_ESCAPE:
				audio_settings_open = false
				audio_keyboard_focus = false
				audio_focus_index = AUDIO_FOCUS_MUTE
				audio_drag_index = -1
				dragging = false
				dragged = false
				_shell_restore_return_focus()
			KEY_TAB, KEY_UP, KEY_DOWN:
				var focus_direction := -1 if event.shift_pressed or event.keycode == KEY_UP else 1
				if not audio_keyboard_focus:
					audio_focus_index = AUDIO_FOCUS_CLOSE if focus_direction < 0 else AUDIO_FOCUS_MUTE
				else:
					audio_focus_index = (audio_focus_index + focus_direction + AUDIO_FOCUS_COUNT) % AUDIO_FOCUS_COUNT
				audio_keyboard_focus = true
			KEY_LEFT, KEY_RIGHT:
				var volume_direction := -1 if event.keycode == KEY_LEFT else 1
				if not audio_keyboard_focus:
					audio_keyboard_focus = true
					audio_focus_index = AUDIO_FOCUS_MUSIC
				_audio_adjust_focused_volume(volume_direction)
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				if not audio_keyboard_focus:
					audio_keyboard_focus = true
					audio_focus_index = AUDIO_FOCUS_MUTE
				else:
					match audio_focus_index:
						AUDIO_FOCUS_MUTE:
							AudioManager.set_muted(not AudioManager.muted)
						AUDIO_FOCUS_PREVIEW:
							AudioManager.play_sfx("card_select")
						AUDIO_FOCUS_DONE, AUDIO_FOCUS_CLOSE:
							audio_settings_open = false
							audio_keyboard_focus = false
							audio_focus_index = AUDIO_FOCUS_MUTE
							audio_drag_index = -1
							dragging = false
							dragged = false
							_shell_restore_return_focus()
		queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if confirm_retreat:
		match event.keycode:
			KEY_ESCAPE:
				confirm_retreat = false
				retreat_keyboard_focus = false
				retreat_focus_index = RETREAT_FOCUS_STAY
			KEY_TAB, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN:
				var retreat_direction := -1 if event.shift_pressed or event.keycode in [KEY_LEFT, KEY_UP] else 1
				if not retreat_keyboard_focus:
					retreat_focus_index = RETREAT_FOCUS_LEAVE if retreat_direction < 0 else RETREAT_FOCUS_STAY
				else:
					retreat_focus_index = posmod(retreat_focus_index + retreat_direction, RETREAT_FOCUS_COUNT)
				retreat_keyboard_focus = true
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				if not retreat_keyboard_focus:
					retreat_keyboard_focus = true
					retreat_focus_index = RETREAT_FOCUS_STAY
				else:
					_retreat_confirmation_action(retreat_focus_index)
		queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if results_open and modal == "battle":
		# Escape deliberately keeps the result and reward context open. The
		# explicit return action is also available to keyboard users.
		if event.keycode in [KEY_TAB, KEY_UP, KEY_DOWN]:
			results_keyboard_focus = true
		elif event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			_navigate(_battle_return_route())
		queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if battle_guide_open and modal == "battle":
		if event.keycode in [KEY_ESCAPE, KEY_F1, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			battle_guide_open = false
		queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if history_open and modal == "battle":
		match event.keycode:
			KEY_ESCAPE, KEY_H:
				history_open = false
			KEY_UP:
				_history_scroll(1)
			KEY_DOWN:
				_history_scroll(-1)
		queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if card_info_open and modal == "deck":
		match event.keycode:
			KEY_ESCAPE:
				if card_info_artifact != "":
					card_info_artifact = ""
					_card_info_restore_parent_focus()
				elif card_info_skill:
					card_info_skill = false
					_card_info_restore_parent_focus()
				else:
					card_info_open = false
					card_info_keyboard_focus = false
					card_info_focus_return_valid = false
					_deck_restore_keyboard_focus_after_detail()
			KEY_TAB, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN:
				var card_direction := -1 if event.shift_pressed or event.keycode in [KEY_LEFT, KEY_UP] else 1
				_card_info_move_focus(card_direction)
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				_card_info_activate_focus()
		queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if more_menu_open:
		match event.keycode:
			KEY_ESCAPE:
				more_menu_open = false
				more_menu_keyboard_focus = false
				more_menu_focus_index = 0
				_shell_restore_return_focus()
			KEY_TAB:
				var menu_direction := -1 if event.shift_pressed else 1
				if not more_menu_keyboard_focus:
					more_menu_keyboard_focus = true
					more_menu_focus_index = 0 if menu_direction > 0 else 3
				else:
					more_menu_focus_index = posmod(more_menu_focus_index + menu_direction, 4)
			KEY_DOWN:
				if not more_menu_keyboard_focus:
					more_menu_keyboard_focus = true
					more_menu_focus_index = 0
				else:
					more_menu_focus_index = (more_menu_focus_index + 1) % 4
			KEY_UP:
				if not more_menu_keyboard_focus:
					more_menu_keyboard_focus = true
					more_menu_focus_index = 3
				else:
					more_menu_focus_index = (more_menu_focus_index + 3) % 4
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				if not more_menu_keyboard_focus:
					more_menu_keyboard_focus = true
					more_menu_focus_index = 0
				else:
					_more_menu_click(more_menu_focus_index, true)
		queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if modal == "summon" and summon_pool_open:
		match event.keycode:
			KEY_ESCAPE:
				summon_pool_open = false
				summon_pool_keyboard_focus = false
			KEY_TAB, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN:
				summon_pool_keyboard_focus = true
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				if summon_pool_keyboard_focus:
					summon_pool_open = false
					summon_pool_keyboard_focus = false
				else:
					summon_pool_keyboard_focus = true
		queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if modal == "summon" and summon_phase != "idle":
		if summon_phase == "reveal":
			match event.keycode:
				KEY_ESCAPE:
					_desktop_summon_click(_summon_reveal_action_rect().get_center(), true)
				KEY_TAB, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN:
					summon_results_keyboard_focus = true
				KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
					if summon_results_keyboard_focus:
						_desktop_summon_click(_summon_reveal_action_rect().get_center(), true)
					else:
						summon_results_keyboard_focus = true
		queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if modal == "summon" and summon_phase == "idle" and event.keycode == KEY_F:
		if summon_idle_keyboard_focus:
			summon_idle_keyboard_focus = false
		else:
			_summon_idle_focus_begin()
		queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if modal == "summon" and summon_phase == "idle" and summon_idle_keyboard_focus \
			and event.keycode in [KEY_TAB, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN,
				KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		match event.keycode:
			KEY_TAB:
				_summon_idle_focus_move(-1 if event.shift_pressed else 1)
			KEY_LEFT, KEY_UP:
				_summon_idle_focus_move(-1)
			KEY_RIGHT, KEY_DOWN:
				_summon_idle_focus_move(1)
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				_summon_idle_focus_activate()
		queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if sparring_info >= 0 and modal == "sparring":
		match event.keycode:
			KEY_ESCAPE:
				sparring_info = -1
				sparring_info_keyboard_focus = false
				sparring_info_focus_index = SPARRING_INFO_FOCUS_CLOSE
			KEY_TAB, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN:
				var sparring_direction := -1 if event.shift_pressed or event.keycode in [KEY_LEFT, KEY_UP] else 1
				if not sparring_info_keyboard_focus:
					sparring_info_focus_index = SPARRING_INFO_FOCUS_CLOSE if sparring_direction < 0 \
							else SPARRING_INFO_FOCUS_ACTION
				else:
					sparring_info_focus_index = posmod(
							sparring_info_focus_index + sparring_direction,
							SPARRING_INFO_FOCUS_COUNT
						)
				sparring_info_keyboard_focus = true
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				if not sparring_info_keyboard_focus:
					sparring_info_keyboard_focus = true
					sparring_info_focus_index = SPARRING_INFO_FOCUS_CLOSE
				elif sparring_info_focus_index == SPARRING_INFO_FOCUS_ACTION:
					_desktop_sparring_info_click(_sp_info_action().get_center())
				else:
					_desktop_sparring_info_click(_sp_info_closebtn().get_center())
		queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if sparring_pick >= 0 and modal == "sparring":
		match event.keycode:
			KEY_ESCAPE:
				sparring_pick = -1
				sparring_picker_page = 0
				sparring_picker_keyboard_focus = false
				sparring_picker_focus_index = 0
			KEY_TAB, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN:
				var picker_direction := -1 if event.shift_pressed or event.keycode in [KEY_LEFT, KEY_UP] else 1
				_sparring_picker_move_focus(picker_direction)
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				_sparring_picker_activate_focus()
		queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if modal == "town" and event.keycode in [KEY_TAB, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]:
		var town_direction := -1 if event.keycode in [KEY_LEFT, KEY_UP] \
				or (event.keycode == KEY_TAB and event.shift_pressed) else 1
		_town_move_keyboard_focus(town_direction)
		queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if modal == "town" and event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		_town_activate_keyboard_focus()
		queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if modal == "deck" and event.keycode == KEY_F:
		if deck_keyboard_focus:
			deck_keyboard_focus = false
			deck_focus_index = 0
			deck_focus_return_valid = false
			deck_focus_return_key = ""
		else:
			_deck_keyboard_focus_begin()
		queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if modal == "deck" and deck_keyboard_focus \
			and event.keycode in [KEY_TAB, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN,
				KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		match event.keycode:
			KEY_TAB:
				_deck_keyboard_focus_move(-1 if event.shift_pressed else 1)
			KEY_LEFT, KEY_UP:
				_deck_keyboard_focus_move(-1)
			KEY_RIGHT, KEY_DOWN:
				_deck_keyboard_focus_move(1)
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				_deck_keyboard_focus_activate()
		queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if modal == "inventory" and event.keycode == KEY_F:
		if inventory_keyboard_focus:
			inventory_keyboard_focus = false
		else:
			_inventory_keyboard_focus_begin()
		queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if modal == "inventory" and inventory_keyboard_focus \
			and event.keycode in [KEY_TAB, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN,
				KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		match event.keycode:
			KEY_TAB:
				_inventory_keyboard_focus_move(-1 if event.shift_pressed else 1)
			KEY_LEFT, KEY_UP:
				_inventory_keyboard_focus_move(-1)
			KEY_RIGHT, KEY_DOWN:
				_inventory_keyboard_focus_move(1)
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				_inventory_keyboard_focus_activate()
		queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if modal == "deck" and event.keycode == KEY_E:
		_open_formation_loadout()
		queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if event.keycode == KEY_F1 and modal == "battle":
		battle_guide_open = true
		queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if event.keycode == KEY_H and modal == "battle":
		history_open = true
		history_offset = 0
		queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if _handle_battle_keyboard_input(event):
		queue_redraw()
		get_viewport().set_input_as_handled()
		return
	match event.keycode:
		KEY_ESCAPE:
			if modal == "summon" and summon_pool_open:
				summon_pool_open = false
			elif modal == "campaign" and campaign_biome_open:
				_campaign_close_biome()
			else:
				var escape_destination := _battle_return_route() if modal == "battle" else ""
				_navigate(escape_destination)
				if shell_keyboard_focus and not confirm_retreat:
					shell_focus_index = _shell_navigation_index_for(escape_destination)
		KEY_1:
			_shell_focus_and_navigate(0)
		KEY_2:
			_shell_focus_and_navigate(1)
		KEY_3:
			_shell_focus_and_navigate(2)
		KEY_4:
			_shell_focus_and_navigate(3)
		KEY_5:
			_shell_focus_and_navigate(4)
		KEY_TAB:
			_shell_move_focus(-1 if event.shift_pressed else 1)
		KEY_ENTER, KEY_KP_ENTER:
			if shell_keyboard_focus:
				_shell_activate_focus()
			elif modal == "" and _world_expedition_visible():
				_activate_world_expedition()
			else:
				return
		KEY_LEFT:
			if modal == "":
				target_offset = 0
		KEY_RIGHT:
			if modal == "":
				target_offset = 720
		KEY_SPACE:
			if shell_keyboard_focus:
				_shell_activate_focus()
			elif modal == "battle" and battle.result == "" and battle.selected >= 0:
				# Space confirms the current select/aim step in battle.
				var aim_slot := -1
				for slot in range(6):
					if not battle.enemy_card(slot).is_empty():
						aim_slot = slot
						break
				if aim_slot >= 0:
					_desktop_battle_click(_battle_slot_rect("enemy", aim_slot).get_center())
		_:
			return
	queue_redraw()
	get_viewport().set_input_as_handled()

func _world_drag_allowed() -> bool:
	# Dragging the two-page World map is a page interaction, so do not let a
	# press that began behind a dialog pan the underlay when the veil is up.
	return modal == "" and not opening_intro_active and not transition_active \
			and not audio_settings_open and not more_menu_open and not confirm_retreat \
			and not results_open and not history_open and not battle_guide_open \
			and not card_info_open

func _clear_keyboard_focus_for_pointer() -> void:
	shell_keyboard_focus = false
	shell_focus_return_valid = false
	town_keyboard_focus = false
	more_menu_keyboard_focus = false
	audio_keyboard_focus = false
	card_info_keyboard_focus = false
	card_info_focus_return_valid = false
	retreat_keyboard_focus = false
	results_keyboard_focus = false
	battle_keyboard_focus = false
	battle_keyboard_focus_slot = -1
	sparring_info_keyboard_focus = false
	if sparring_picker_keyboard_focus:
		sparring_picker_focus_index = 0
	sparring_picker_keyboard_focus = false
	summon_pool_keyboard_focus = false
	summon_results_keyboard_focus = false
	summon_idle_keyboard_focus = false
	inventory_keyboard_focus = false
	deck_keyboard_focus = false
	deck_focus_index = 0
	deck_focus_return_valid = false
	deck_focus_return_key = ""


func _desktop_down(pos: Vector2) -> void:
	_controller_clear_navigation()
	_clear_keyboard_focus_for_pointer()
	press_pos = pos
	last_pos = pos
	dragging = true
	dragged = false
	audio_drag_index = -1
	if audio_settings_open:
		if AUDIO_MUSIC_HIT.has_point(pos):
			audio_drag_index = AUDIO_FOCUS_MUSIC
		elif AUDIO_SFX_HIT.has_point(pos):
			audio_drag_index = AUDIO_FOCUS_SFX
	queue_redraw()

func _desktop_move(pos: Vector2) -> void:
	if opening_intro_active or not dragging:
		return
	if pos.distance_to(press_pos) > 12:
		dragged = true
	if pos != last_pos:
		# Press/hover feedback must keep up with a held pointer even when the
		# reduced-motion path has parked its ordinary per-frame redraws.
		queue_redraw()
	if audio_settings_open and audio_drag_index in [AUDIO_FOCUS_MUSIC, AUDIO_FOCUS_SFX]:
		if dragged:
			_audio_set_volume_at_pointer(audio_drag_index, pos, false)
		last_pos = pos
		return
	if _world_drag_allowed() and WORLD_VIEW.has_point(press_pos) and dragged:
		world_offset = clampf(world_offset - (pos.x - last_pos.x) * 720.0 / WORLD_VIEW.size.x, 0.0, 720.0)
	last_pos = pos

func _desktop_up(pos: Vector2) -> void:
	if opening_intro_active:
		dragging = false
		dragged = false
		_desktop_click(pos)
		return
	if not dragging:
		return
	dragging = false
	queue_redraw()
	if audio_settings_open and audio_drag_index in [AUDIO_FOCUS_MUSIC, AUDIO_FOCUS_SFX]:
		var finished_audio_drag := dragged
		var audio_index := audio_drag_index
		audio_drag_index = -1
		if finished_audio_drag:
			_audio_set_volume_at_pointer(audio_index, pos)
			AudioManager.play_sfx("ui_click")
			dragged = false
			queue_redraw()
			return
	if dragged:
		if _world_drag_allowed() and WORLD_VIEW.has_point(press_pos):
			var movement := pos.x - press_pos.x
			target_offset = (720.0 if movement < 0 else 0.0) if absf(movement) > 75 else (720.0 if world_offset > 360 else 0.0)
			if game.reduced_motion:
				world_offset = target_offset
			queue_redraw()
		return
	_desktop_click(pos)

func _desktop_click(pos: Vector2) -> void:
	_clear_keyboard_focus_for_pointer()
	queue_redraw()
	if opening_intro_active:
		if opening_intro_time >= OPENING_BEGIN_START or OPENING_SKIP_RECT.has_point(pos):
			_finish_opening_intro()
		return
	if transition_active:
		return
	if audio_settings_open:
		_audio_settings_click(pos)
		return
	# Route pointer input to the visually topmost veil before checking the
	# persistent footer. This prevents a click under a modal from changing pages.
	if confirm_retreat:
		if RETREAT_STAY_BUTTON.has_point(pos):
			_retreat_confirmation_action(RETREAT_FOCUS_STAY)
		elif RETREAT_LEAVE_BUTTON.has_point(pos):
			_retreat_confirmation_action(RETREAT_FOCUS_LEAVE)
		return
	if results_open and modal == "battle":
		results_keyboard_focus = false
		_desktop_battle_click(pos)
		return
	if battle_guide_open and modal == "battle":
		if Rect2(790, 825, 340, 55).has_point(pos) or _hg_close().has_point(pos):
			battle_guide_open = false
		return
	if history_open and modal == "battle":
		if _hg_close().has_point(pos) or Rect2(1080, 815, 180, 55).has_point(pos):
			history_open = false
		elif Rect2(660, 815, 180, 55).has_point(pos):
			_history_scroll(12)
		elif Rect2(870, 815, 180, 55).has_point(pos):
			_history_scroll(-12)
		return
	if card_info_open and modal == "deck":
		_desktop_card_info_click(pos)
		return
	if modal == "sparring" and (sparring_info >= 0 or sparring_pick >= 0):
		_desktop_sparring_click(pos - PAGE_CENTER_OFFSET)
		return
	# Audio remains a one-click utility even while More is open; opening it
	# replaces, rather than stacks on top of, the lower-priority menu.
	if AUDIO_SETTINGS_BUTTON.has_point(pos):
		more_menu_open = false
		more_menu_keyboard_focus = false
		summon_pool_keyboard_focus = false
		summon_results_keyboard_focus = false
		audio_settings_open = true
		audio_keyboard_focus = false
		audio_focus_index = AUDIO_FOCUS_MUTE
		audio_drag_index = -1
		AudioManager.play_sfx("ui_click")
		return
	if more_menu_open:
		if MORE_MENU_BUTTON.has_point(pos) or MORE_MENU_CLOSE_RECT.has_point(pos):
			more_menu_open = false
			more_menu_keyboard_focus = false
			AudioManager.play_sfx("ui_click")
			return
		if MORE_MENU_PANEL.has_point(pos):
			for menu_index in range(4):
				if _more_menu_item_rect(menu_index).has_point(pos):
					_more_menu_click(menu_index)
					return
			return
		more_menu_open = false
		more_menu_keyboard_focus = false
		var over_primary_navigation := false
		for menu_nav_index in range(NAV_ITEMS.size()):
			if _nav_rect(menu_nav_index).has_point(pos):
				over_primary_navigation = true
				break
		if not over_primary_navigation:
			AudioManager.play_sfx("ui_click")
			return
	if MORE_MENU_BUTTON.has_point(pos):
		more_menu_open = true
		more_menu_keyboard_focus = false
		more_menu_focus_index = 0
		summon_pool_keyboard_focus = false
		summon_results_keyboard_focus = false
		AudioManager.play_sfx("ui_click")
		return
	for i in range(NAV_ITEMS.size()):
		if _nav_rect(i).has_point(pos):
			_navigate(NAV_ITEMS[i]["id"])
			return
	if modal == "summon" and summon_phase == "reveal":
		_desktop_summon_click(pos - PAGE_CENTER_OFFSET)
		return
	# Page drawing is centered; convert input back into its original local coordinates.
	if modal != "":
		pos -= PAGE_CENTER_OFFSET
	match modal:
		"": _desktop_world_click(pos)
		"campaign": _desktop_campaign_click(pos)
		"deck": _desktop_deck_click(pos)
		"summon": _desktop_summon_click(pos)
		"shop": _desktop_shop_click(pos)
		"store": _desktop_store_click(pos)
		"sparring": _desktop_sparring_click(pos)
		"inventory": _desktop_inventory_click(pos)
		"town": _desktop_town_click(pos)
		"arena": _desktop_arena_click(pos)
		"dungeon": _desktop_dungeon_click(pos)
		"battle": _desktop_battle_click(pos)
		"codex": _desktop_codex_click(pos)
		_:
			if Rect2(862, 685, 450, 65).has_point(pos):
				_navigate("")

func _desktop_codex_click(pos: Vector2) -> void:
	var kind_ids := ["all", "heroes", "units"]
	for index in range(CODEX_KIND_RECTS.size()):
		if CODEX_KIND_RECTS[index].has_point(pos):
			codex_kind = kind_ids[index]
			codex_page = 0
			codex_selected_id = ""
			_fx_page_ping(CODEX_KIND_RECTS[index].get_center(), TEAL, 88.0)
			return
	var status_ids := ["all", "discovered", "undiscovered"]
	for index in range(CODEX_STATUS_RECTS.size()):
		if CODEX_STATUS_RECTS[index].has_point(pos):
			codex_status = status_ids[index]
			codex_page = 0
			codex_selected_id = ""
			_fx_page_ping(CODEX_STATUS_RECTS[index].get_center(), TEAL, 88.0)
			return
	if CODEX_CATEGORY_ALL_RECT.has_point(pos):
		codex_category = "ALL"
		codex_page = 0
		codex_selected_id = ""
		_fx_page_ping(CODEX_CATEGORY_ALL_RECT.get_center(), GOLD, 88.0)
		return
	for index in range(GAME_STATE.CAMPAIGN_BIOMES.size()):
		if _codex_category_rect(index).has_point(pos):
			codex_category = str(GAME_STATE.CAMPAIGN_BIOMES[index]["id"])
			codex_page = 0
			codex_selected_id = ""
			var category_tint := Color(str(GAME_STATE.CAMPAIGN_BIOMES[index]["tint"]))
			_fx_page_ping(_codex_category_rect(index).get_center(), category_tint, 92.0)
			return
	var records := _codex_visible_records()
	var page_count := _codex_page_count(records)
	codex_page = clampi(codex_page, 0, page_count - 1)
	if CODEX_PAGE_BACK.has_point(pos) and codex_page > 0:
		codex_page -= 1
		codex_selected_id = str(records[codex_page * 4]["id"])
		_fx_page_ping(CODEX_PAGE_BACK.get_center(), GOLD, 74.0)
		return
	if CODEX_PAGE_NEXT.has_point(pos) and codex_page < page_count - 1:
		codex_page += 1
		codex_selected_id = str(records[codex_page * 4]["id"])
		_fx_page_ping(CODEX_PAGE_NEXT.get_center(), GOLD, 74.0)
		return
	var selected_index := _codex_record_index(records, codex_selected_id)
	if selected_index >= 0 and CODEX_SUMMON_BUTTON.has_point(pos):
		var selected_record: Dictionary = records[selected_index]
		if str(selected_record["kind"]) == "unit" and not bool(selected_record["discovered"]):
			_navigate("summon")
		return
	var page_start := codex_page * 4
	for slot in range(mini(4, records.size() - page_start)):
		if _codex_card_rect(slot).has_point(pos):
			var clicked_record: Dictionary = records[page_start + slot]
			codex_selected_id = str(clicked_record["id"])
			var clicked_card: Dictionary = clicked_record["card"]
			var rarity_tint: Color = RARITY_COLORS.get(str(clicked_card.get("rarity", "common")), GOLD)
			_fx_page_ping(_codex_card_rect(slot).get_center(), rarity_tint, 126.0)
			AudioManager.play_sfx("card_select")
			return

func _desktop_world_click(pos: Vector2) -> void:
	if WORLD_PAGE_BACK.has_point(pos):
		target_offset = 0.0
		AudioManager.play_sfx("ui_click")
		return
	if WORLD_PAGE_NEXT.has_point(pos):
		target_offset = 720.0
		AudioManager.play_sfx("ui_click")
		return
	if WORLD_EXPEDITION_BUTTON.has_point(pos) and _world_expedition_visible():
		_activate_world_expedition()
		return
	if not WORLD_VIEW.has_point(pos):
		return
	for place in WORLD_PLACES:
		var p: Vector2 = _world_marker_position(place)
		if p.x < WORLD_VIEW.position.x + 110 or p.x > WORLD_VIEW.end.x - 110:
			continue
		if _world_marker_contains_point(p, pos):
			var destination := str(place["id"])
			if destination == "forge":
				# The Forge world landmark is the entry point to the existing
				# Artifacts inventory, not a separate page or data system.
				destination = "inventory"
			_navigate(destination)
			return

func _desktop_dungeon_click(pos: Vector2) -> void:
	if Rect2(1585, 868, 285, 50).has_point(pos):
		_navigate("deck")
		return
	for i in range(GAME_STATE.DUNGEON_WINGS.size()):
		if _dungeon_wing_rect(i).has_point(pos):
			dungeon_selected = i
			notice = ""
			var selected_wing: Dictionary = GAME_STATE.DUNGEON_WINGS[i]
			var wing_tint: Color = ATTACK_TINT.get(str(selected_wing.get("element", "")), GOLD)
			_fx_page_ping(_dungeon_wing_rect(i).get_center(), wing_tint, 116.0)
			AudioManager.play_sfx("ui_click")
			return
	for room_index in range(GAME_STATE.DUNGEON_ROOMS.size()):
		if not _dungeon_enter_rect(room_index).has_point(pos):
			continue
		var wing: Dictionary = GAME_STATE.DUNGEON_WINGS[dungeon_selected]
		var wing_id := str(wing["id"])
		if not game.deck_ready():
			notice = "Select exactly eight units in your deck first."
			return
		if not game.can_enter_dungeon(wing_id, room_index):
			notice = "Clear the previous room before descending."
			return
		if battle.start_dungeon(game, wing_id, room_index):
			stage_index = -1
			battle_arena_tier = -1
			battle_dungeon_id = wing_id
			battle_dungeon_floor = room_index
			_reset_battle_reward()
			_transition_to("battle")
			var room_tint: Color = ATTACK_TINT.get(str(wing.get("element", "")), GOLD)
			_fx_battle_entry(room_tint)
			notice = ""
		else:
			notice = "That room cannot be entered yet."
		return

func _desktop_campaign_click(pos: Vector2) -> void:
	if campaign_zoom_active:
		return
	if not campaign_biome_open:
		if CAMPAIGN_MAP_VIEW.has_point(pos):
			var biome_index := _campaign_biome_at(pos)
			if biome_index >= 0:
				_campaign_open_biome(biome_index)
		return
	if CAMPAIGN_BACK_RECT.has_point(pos):
		_campaign_close_biome()
		return
	if CAMPAIGN_EDIT_DECK_RECT.has_point(pos):
		_navigate("deck")
		return
	if CAMPAIGN_FRONTIER_RECT.has_point(pos):
		var frontier := game.campaign_next_stage()
		if frontier >= 0:
			var frontier_biome := int(frontier / GAME_STATE.CAMPAIGN_NODES_PER_BIOME)
			if frontier_biome != campaign_selected_biome:
				campaign_selected_stage = frontier
				_campaign_close_biome()
				return
			campaign_selected_stage = frontier
			notice = ""
			var frontier_data := _campaign_biome_for_stage(frontier)
			_fx_page_ping(_campaign_stage_center(frontier),
					Color(str(frontier_data.get("tint", "d9b978"))), 124.0)
			queue_redraw()
		return
	if game.campaign_stage_kind(campaign_selected_stage) == "event":
		if CAMPAIGN_EVENT_AID_RECT.has_point(pos):
			_campaign_resolve_action(campaign_selected_stage, "aid")
			return
		if CAMPAIGN_EVENT_TOLL_RECT.has_point(pos):
			_campaign_resolve_action(campaign_selected_stage, "toll")
			return
	if CAMPAIGN_ENTER_RECT.has_point(pos):
		if game.campaign_stage_is_battle(campaign_selected_stage) and not game.deck_ready():
			_navigate("deck")
			return
		_campaign_enter_stage(campaign_selected_stage)
		return
	if not CAMPAIGN_MAP_VIEW.has_point(pos):
		return
	for index in range(GAME_STATE.STAGES.size()):
		if not _campaign_node_visible(index):
			continue
		if _campaign_node_rect(index).has_point(pos):
			campaign_selected_stage = index
			notice = ""
			var biome := _campaign_biome_for_stage(index)
			_fx_page_ping(_campaign_stage_center(index),
					Color(str(biome.get("tint", "d9b978"))), 124.0)
			AudioManager.play_sfx("card_select")
			queue_redraw()
			break

func _open_formation_loadout() -> void:
	var cards := _inventory_cards()
	if cards.is_empty():
		return
	notice = ""
	var lineup := _deck_lineup()
	inventory_card_index = 0
	if not lineup.is_empty():
		var lead_unit_id := str(lineup[0].get("id", ""))
		for card_index in range(cards.size()):
			if str(cards[card_index].get("id", "")) == lead_unit_id:
				inventory_card_index = card_index
				break
	inventory_relic_page = 0
	_navigate("inventory")


func _desktop_deck_click(pos: Vector2) -> void:
	notice = ""
	if DECK_VIEW_ARTIFACTS_RECT.has_point(pos):
		_open_formation_loadout()
		return
	if DECK_VIEW_CAMPAIGN_RECT.has_point(pos):
		_navigate("campaign")
		return

	# Kind filter row (CardType): all / hero / units.
	var kind_ids := ["all", "hero", "units"]
	for i in range(3):
		var kind_rect := _deck_kind_filter_rect(i)
		if kind_rect.has_point(pos):
			deck_kind = kind_ids[i]
			deck_page = 0
			_fx_page_ping(kind_rect.get_center(), TEAL, 82.0)
			return

	# Attack filter row (AttackType): all / melee / ranged.
	var mode_ids := ["all", "melee", "ranged"]
	for i in range(3):
		var mode_rect := _deck_attack_filter_rect(i)
		if mode_rect.has_point(pos):
			deck_filter = mode_ids[i]
			deck_page = 0
			_fx_page_ping(mode_rect.get_center(), TEAL, 82.0)
			return

	var coll := _deck_filtered_units()
	var page_count := _deck_page_count(coll)
	deck_page = clampi(deck_page, 0, page_count - 1)
	if DECK_COLL_PAGE_BACK_RECT.has_point(pos) and deck_page > 0:
		deck_page -= 1
		_fx_page_ping(DECK_COLL_PAGE_BACK_RECT.get_center(), GOLD, 72.0)
		return
	if DECK_COLL_PAGE_NEXT_RECT.has_point(pos) and deck_page < page_count - 1:
		deck_page += 1
		_fx_page_ping(DECK_COLL_PAGE_NEXT_RECT.get_center(), GOLD, 72.0)
		return
	# Collection cards open the full Card Info window; its lineup controls
	# provide Add/Remove/Reorder and sealed cards expose the Summon route.
	var start := deck_page * COLL_PAGE
	for slot in range(mini(COLL_PAGE, maxi(0, coll.size() - start))):
		var card_rect := _deck_coll_rect(slot)
		if not card_rect.has_point(pos):
			continue
		var unit: Dictionary = coll[start + slot]
		var id := str(unit["id"])
		var rarity_tint: Color = RARITY_COLORS.get(str(unit.get("rarity", "common")), GOLD)
		_fx_page_ping(card_rect.get_center(), rarity_tint, 108.0)
		if id == str(GAME_STATE.HERO["id"]):
			notice = "The Wayfarer leads every formation and cannot be removed."
			return
		_open_card_info(id)
		return

	# Ordered lineup: arrows reorder in place; the card body opens Card Info.
	var lineup := _deck_lineup()
	for slot in range(mini(8, lineup.size())):
		var grid_rect := _deck_grid_rect(slot)
		if not grid_rect.has_point(pos):
			continue
		var grid_id := str(lineup[slot]["id"])
		if _deck_grid_earlier_rect(grid_rect).has_point(pos):
			if game.move_unit(grid_id, -1):
				notice = "Lineup order saved."
				var moved_to: int = game.selected.find(grid_id)
				if moved_to >= 0:
					_fx_page_ping(_deck_grid_rect(moved_to).get_center(), TEAL, 118.0)
			else:
				notice = "Already at the front of the lineup." if game.last_save_ok else "Could not save; lineup unchanged."
			return
		if _deck_grid_later_rect(grid_rect).has_point(pos):
			if game.move_unit(grid_id, 1):
				notice = "Lineup order saved."
				var moved_to: int = game.selected.find(grid_id)
				if moved_to >= 0:
					_fx_page_ping(_deck_grid_rect(moved_to).get_center(), TEAL, 118.0)
			else:
				notice = "Already at the end of the lineup." if game.last_save_ok else "Could not save; lineup unchanged."
			return
		var focused_card: Dictionary = game.card_by_id(grid_id)
		var focused_tint: Color = RARITY_COLORS.get(str(focused_card.get("rarity", "common")), GOLD)
		_fx_page_ping(grid_rect.get_center(), focused_tint, 118.0)
		_open_card_info(grid_id)
		return


func _desktop_inventory_click(pos: Vector2) -> void:
	var cards := _inventory_cards()
	inventory_card_index = clampi(inventory_card_index, 0, cards.size() - 1)
	if INVENTORY_CARD_SELECT_PREVIOUS.has_point(pos):
		inventory_card_index = posmod(inventory_card_index - 1, cards.size())
		notice = ""
		_fx_page_ping(Rect2(373.0, 295.0, 1.0, 1.0).get_center(), TEAL, 88.0)
		return
	if INVENTORY_CARD_SELECT_NEXT.has_point(pos):
		inventory_card_index = posmod(inventory_card_index + 1, cards.size())
		notice = ""
		_fx_page_ping(Rect2(373.0, 295.0, 1.0, 1.0).get_center(), TEAL, 88.0)
		return
	var relics := _inventory_relics()
	var relic_page_total := _inventory_page_count(relics.size())
	inventory_relic_page = clampi(inventory_relic_page, 0, relic_page_total - 1)
	if relic_page_total > 1:
		if INVENTORY_PAGE_BACK.has_point(pos):
			var previous_page := inventory_relic_page
			inventory_relic_page = maxi(0, inventory_relic_page - 1)
			notice = ""
			if inventory_relic_page != previous_page:
				_fx_page_ping(INVENTORY_PAGE_BACK.get_center(), GOLD, 70.0)
			return
		if INVENTORY_PAGE_NEXT.has_point(pos):
			var previous_page := inventory_relic_page
			inventory_relic_page = mini(relic_page_total - 1, inventory_relic_page + 1)
			notice = ""
			if inventory_relic_page != previous_page:
				_fx_page_ping(INVENTORY_PAGE_NEXT.get_center(), GOLD, 70.0)
			return
	var page_start := inventory_relic_page * INVENTORY_PAGE_SIZE
	var page_end := mini(page_start + INVENTORY_PAGE_SIZE, relics.size())
	var page_relics: Array = relics.slice(page_start, page_end)
	var selected_card_id := str(cards[inventory_card_index]["id"])
	for i in range(page_relics.size()):
		var id := str(page_relics[i]["id"])
		if _inventory_equip_rect(i).has_point(pos):
			var was_equipped := str(game.equipment.get(id, "")) == selected_card_id
			if game.toggle_artifact(id, selected_card_id):
				notice = "Equipment saved." if game.last_save_ok else "Could not save on this device."
				var equip_center := _inventory_card_rect(i).position + Vector2(125.0, 70.0)
				if was_equipped:
					_fx_page_ping(equip_center, Color("b9c7c1"), 96.0)
				else:
					_fx_page_reward(equip_center, Color("8fd0c4"), "teal")
			else:
				notice = "This card has no free artifact slots." if game.last_save_ok else "Could not save; equipment unchanged."
			return
		if _inventory_upgrade_rect(i).has_point(pos):
			var cost_before := game.upgrade_cost(id)
			if game.upgrade_artifact(id):
				notice = "Artifact upgraded." if game.last_save_ok else "Could not save on this device."
				var upgrade_center := _inventory_card_rect(i).position + Vector2(125.0, 70.0)
				_fx_page_spend(upgrade_center, cost_before, 4)
				_fx_page_reward(upgrade_center, GOLD, "gold")
			elif not game.last_save_ok:
				notice = "Could not save; upgrade unchanged."
			elif game.upgrade_cost(id) < 0:
				notice = "This artifact is at maximum level."
			else:
				notice = "Not enough coins. Win campaign stages to earn more."
			return

func _desktop_battle_click(pos: Vector2) -> void:
	if results_open:
		if RESULTS_CONTINUE_RECT.has_point(pos):
			_navigate(_battle_return_route())
		return
	if battle.result != "":
		# Result plate: claim a pending reward, then open the summary. The
		# plate replaces the centre controls, so it is tested first.
		if battle_reward_pending and Rect2(970, 700, 240, 64).has_point(pos):
			_claim_battle_reward()
			if not battle_reward_pending:
				_open_results(true)
		return
	if Rect2(975, 700, 110, 46).has_point(pos):
		battle_guide_open = true
		return
	if Rect2(1095, 700, 110, 46).has_point(pos):
		history_open = true
		history_offset = 0
		return
	# Zero action buttons: press one of your cards, then an enemy card.
	for slot in range(6):
		if _battle_slot_rect("player", slot).has_point(pos):
			if battle.selected == slot:
				battle.clear_selection()
				_fx_page_ping(_battle_slot_rect("player", slot).get_center(), Color("a9b9c5"), 104.0)
				AudioManager.play_sfx("card_deselect")
			elif battle.select_player(slot):
				notice = ""
				var ready_card: Dictionary = battle.player_card(slot)
				var ready_tint: Color = RARITY_COLORS.get(str(ready_card.get("rarity", "common")), GOLD)
				_fx_page_ping(_battle_slot_rect("player", slot).get_center(), ready_tint, 124.0)
				AudioManager.play_sfx("card_select")
			return
	for slot in range(6):
		if _battle_slot_rect("enemy", slot).has_point(pos):
			if battle.selected < 0:
				notice = "Press one of your cards first."
				return
			if battle.enemy_card(slot).is_empty():
				notice = "There is no card there."
				return
			if not battle.attack_target(slot):
				return
			notice = ""
			attack_flash = 0.0 if game.reduced_motion else 0.6
			if battle.result == "victory":
				AudioManager.play_sfx("battle_victory")
				_claim_battle_reward()
				if not battle_reward_pending:
					_open_results(true)
			elif battle.result == "defeat":
				AudioManager.play_sfx("battle_defeat")
				_open_results(false)
			return


func _battle_target_is_legal(slot: int) -> bool:
	if battle.result != "" or battle.selected < 0:
		return false
	var target: Dictionary = battle.enemy_card(slot)
	return not target.is_empty() and int(target.get("strength", 0)) > 0


func _battle_keyboard_focus_candidates(side: String) -> Array:
	var candidates: Array = []
	for slot in range(6):
		if side == "enemy":
			if _battle_target_is_legal(slot):
				candidates.append(slot)
			continue
		var card: Dictionary = battle.player_card(slot)
		if not card.is_empty() and int(card.get("strength", 0)) > 0:
			candidates.append(slot)
	return candidates


func _battle_keyboard_focus_first(
	side: String, preferred_slot: int = -1, reverse: bool = false
) -> void:
	var candidates := _battle_keyboard_focus_candidates(side)
	if candidates.is_empty():
		battle_keyboard_focus = false
		battle_keyboard_focus_slot = -1
		return
	battle_keyboard_focus = true
	battle_keyboard_focus_side = side
	if candidates.has(preferred_slot):
		battle_keyboard_focus_slot = preferred_slot
	else:
		battle_keyboard_focus_slot = int(candidates[-1] if reverse else candidates[0])


func _battle_keyboard_focus_begin(reverse: bool = false) -> void:
	shell_keyboard_focus = false
	shell_focus_return_valid = false
	var focus_side := "enemy" if battle.selected >= 0 else "player"
	_battle_keyboard_focus_first(focus_side, -1, reverse)


func _battle_keyboard_focus_move(keycode: int, direction: int = 0) -> void:
	var candidates := _battle_keyboard_focus_candidates(battle_keyboard_focus_side)
	if candidates.is_empty():
		battle_keyboard_focus = false
		battle_keyboard_focus_slot = -1
		return
	if keycode == KEY_TAB:
		var current_index := candidates.find(battle_keyboard_focus_slot)
		if current_index < 0:
			current_index = -1 if direction > 0 else 0
		battle_keyboard_focus_slot = int(candidates[posmod(current_index + direction, candidates.size())])
		return
	var row := int(battle_keyboard_focus_slot / 3)
	var column := battle_keyboard_focus_slot % 3
	var candidate_slot := battle_keyboard_focus_slot
	match keycode:
		KEY_LEFT:
			candidate_slot = row * 3 + posmod(column - 1, 3)
		KEY_RIGHT:
			candidate_slot = row * 3 + posmod(column + 1, 3)
		KEY_UP:
			candidate_slot = (1 - row) * 3 + column
		KEY_DOWN:
			candidate_slot = (1 - row) * 3 + column
	if candidates.has(candidate_slot):
		battle_keyboard_focus_slot = candidate_slot


func _battle_keyboard_focus_activate() -> void:
	var slot := battle_keyboard_focus_slot
	if battle_keyboard_focus_side == "player":
		var attacker: Dictionary = battle.player_card(slot)
		if attacker.is_empty() or int(attacker.get("strength", 0)) <= 0:
			return
		if battle.is_frozen(attacker):
			notice = "%s is frozen solid and cannot act." % str(attacker.get("name", "This card"))
			return
		_desktop_battle_click(_battle_slot_rect("player", slot).get_center())
		if battle.selected == slot:
			battle_keyboard_last_player_slot = slot
			_battle_keyboard_focus_first("enemy")
		return
	if not _battle_target_is_legal(slot):
		return
	_desktop_battle_click(_battle_slot_rect("enemy", slot).get_center())
	if battle.result != "" or results_open:
		battle_keyboard_focus = false
		battle_keyboard_focus_slot = -1
		return
	_battle_keyboard_focus_first("player", battle_keyboard_last_player_slot)


func _handle_battle_keyboard_input(event: InputEventKey) -> bool:
	if modal != "battle":
		return false
	if event.keycode == KEY_ESCAPE:
		battle_keyboard_focus = false
		battle_keyboard_focus_slot = -1
		return false
	if battle.result != "":
		if not results_open and battle_reward_pending \
				and event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			_desktop_battle_click(Rect2(970, 700, 240, 64).get_center())
			return true
		return false
	var handled := true
	if event.keycode == KEY_B:
		if battle_keyboard_focus:
			battle_keyboard_focus = false
			battle_keyboard_focus_slot = -1
		else:
			_battle_keyboard_focus_begin(event.shift_pressed)
	elif event.keycode == KEY_BACKSPACE and battle.selected >= 0:
		battle_keyboard_last_player_slot = battle.selected
		battle.clear_selection()
		notice = ""
		_battle_keyboard_focus_first("player", battle_keyboard_last_player_slot)
	elif battle_keyboard_focus:
		match event.keycode:
			KEY_TAB:
				_battle_keyboard_focus_move(KEY_TAB, -1 if event.shift_pressed else 1)
			KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN:
				_battle_keyboard_focus_move(event.keycode)
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				_battle_keyboard_focus_activate()
			_:
				handled = false
	else:
		handled = false
	return handled


func _hovered(rect: Rect2) -> bool:
	if transition_active:
		return false
	var mouse := get_local_mouse_position()
	var local_mouse := mouse - PAGE_CENTER_OFFSET if page_draw_active else mouse
	if opening_intro_active:
		if rect == OPENING_SKIP_RECT:
			return opening_intro_time < OPENING_BEGIN_START and rect.has_point(local_mouse)
		if rect == OPENING_BEGIN_RECT:
			return opening_intro_time >= OPENING_BEGIN_START and rect.has_point(local_mouse)
		return false
	if audio_settings_open:
		return AUDIO_SETTINGS_PANEL.encloses(rect) and rect.has_point(mouse)
	if confirm_retreat:
		return rect in [RETREAT_STAY_BUTTON, RETREAT_LEAVE_BUTTON] and rect.has_point(mouse)
	if results_open and modal == "battle":
		return RESULTS_CONTINUE_RECT.encloses(rect) and rect.has_point(mouse)
	if battle_guide_open and modal == "battle":
		return rect in [Rect2(790, 825, 340, 55), _hg_close()] and rect.has_point(mouse)
	if history_open and modal == "battle":
		return rect in [Rect2(660, 815, 180, 55), Rect2(870, 815, 180, 55),
				Rect2(1080, 815, 180, 55), _hg_close()] and rect.has_point(mouse)
	if card_info_open and modal == "deck":
		# Only the topmost open layer reacts while the veil is up.
		if card_info_artifact != "":
			return _ci_art_popup().encloses(rect) and rect.has_point(mouse)
		if card_info_skill:
			return _ci_skill_popup().encloses(rect) and rect.has_point(mouse)
		return _ci_window().encloses(rect) and rect.has_point(mouse)
	if more_menu_open:
		if rect == MORE_MENU_BUTTON or rect == AUDIO_SETTINGS_BUTTON:
			return rect.has_point(mouse)
		for index in range(NAV_ITEMS.size()):
			if rect == _nav_rect(index):
				return rect.has_point(mouse)
		return MORE_MENU_PANEL.encloses(rect) and rect.has_point(mouse)
	if modal == "summon" and summon_pool_open:
		if not page_draw_active:
			if rect == MORE_MENU_BUTTON or rect == AUDIO_SETTINGS_BUTTON:
				return rect.has_point(mouse)
			for index in range(NAV_ITEMS.size()):
				if rect == _nav_rect(index):
					return rect.has_point(mouse)
		return SUMMON_POOL_WINDOW.encloses(rect) and rect.has_point(local_mouse)
	if modal == "summon" and summon_phase == "reveal":
		if rect == MORE_MENU_BUTTON or rect == AUDIO_SETTINGS_BUTTON:
			return rect.has_point(mouse)
		for index in range(NAV_ITEMS.size()):
			if rect == _nav_rect(index):
				return rect.has_point(mouse)
		var reveal_action := _summon_reveal_action_rect()
		return rect == reveal_action and reveal_action.has_point(local_mouse)
	if sparring_info >= 0 and modal == "sparring" and not _sp_info_box().encloses(rect):
		return false
	if sparring_pick >= 0 and modal == "sparring" and not SPARRING_PICKER_RECT.encloses(rect):
		return false
	return rect.has_point(local_mouse)

func _nine_slice_flexible(
	tex: Texture2D,
	rect: Rect2,
	border_x: float,
	border_y: float,
	modulate: Color = Color.WHITE,
	target_border_x: float = -1.0,
	target_border_y: float = -1.0
) -> void:
	# Separate source and destination insets retain detailed metal corners while
	# allowing thin World-shell rails to frame a much wider content field.
	if rect.size.x < 2.0 or rect.size.y < 2.0:
		return
	var sw := float(tex.get_width())
	var sh := float(tex.get_height())
	var destination_x := border_x if target_border_x < 0.0 else target_border_x
	var destination_y := border_y if target_border_y < 0.0 else target_border_y
	var bx := minf(destination_x, rect.size.x * 0.5)
	var by := minf(destination_y, rect.size.y * 0.5)
	var sx := minf(border_x, sw * 0.5)
	var sy := minf(border_y, sh * 0.5)
	draw_texture_rect_region(tex, Rect2(rect.position, Vector2(bx, by)), Rect2(0.0, 0.0, sx, sy), modulate)
	draw_texture_rect_region(tex, Rect2(rect.position + Vector2(rect.size.x - bx, 0.0), Vector2(bx, by)), Rect2(sw - sx, 0.0, sx, sy), modulate)
	draw_texture_rect_region(tex, Rect2(rect.position + Vector2(0.0, rect.size.y - by), Vector2(bx, by)), Rect2(0.0, sh - sy, sx, sy), modulate)
	draw_texture_rect_region(tex, Rect2(rect.position + Vector2(rect.size.x - bx, rect.size.y - by), Vector2(bx, by)), Rect2(sw - sx, sh - sy, sx, sy), modulate)
	draw_texture_rect_region(tex, Rect2(rect.position + Vector2(bx, 0.0), Vector2(rect.size.x - 2.0 * bx, by)), Rect2(sx, 0.0, sw - 2.0 * sx, sy), modulate)
	draw_texture_rect_region(tex, Rect2(rect.position + Vector2(bx, rect.size.y - by), Vector2(rect.size.x - 2.0 * bx, by)), Rect2(sx, sh - sy, sw - 2.0 * sx, sy), modulate)
	draw_texture_rect_region(tex, Rect2(rect.position + Vector2(0.0, by), Vector2(bx, rect.size.y - 2.0 * by)), Rect2(0.0, sy, sx, sh - 2.0 * sy), modulate)
	draw_texture_rect_region(tex, Rect2(rect.position + Vector2(rect.size.x - bx, by), Vector2(bx, rect.size.y - 2.0 * by)), Rect2(sw - sx, sy, sx, sh - 2.0 * sy), modulate)
	draw_texture_rect_region(tex, Rect2(rect.position + Vector2(bx, by), Vector2(rect.size.x - 2.0 * bx, rect.size.y - 2.0 * by)), Rect2(sx, sy, sw - 2.0 * sx, sh - 2.0 * sy), modulate)


func _draw_modern_surface(
		rect: Rect2,
		fill: Color,
		border: Color,
		corner_radius: int = 14,
		border_width: int = 1
) -> void:
	if ui_design_system != null:
		ui_design_system.draw_surface(self, rect, fill, border, corner_radius, border_width)


func _draw_box(rect: Rect2, fill: Color, border: Color) -> void:
	# Desktop pages use one rounded surface primitive for panels, slots and
	# detail sub-cards. The inherited nine-slice remains available to the
	# portrait/mobile hub; desktop screens share this cached modern treatment.
	var radius := int(clampf(minf(rect.size.x, rect.size.y) * 0.12, 5.0, 16.0))
	_draw_modern_surface(rect, fill, border, radius, 1)


func _draw_ornate_panel(rect: Rect2, alpha: float = 1.0) -> void:
	# Compatibility name retained for the existing page geometry. The rendered
	# primitive is now a lightweight modern surface, not a carved nine-slice.
	var min_edge := minf(rect.size.x, rect.size.y)
	var radius := int(clampf(min_edge * 0.045, 5.0, 18.0))
	var fill := Color(0.035, 0.057, 0.073, clampf(alpha, 0.0, 1.0))
	var border := Color(0.43, 0.56, 0.63, 0.42 * clampf(alpha, 0.0, 1.0))
	_draw_modern_surface(rect, fill, border, radius, 1)
	if rect.size.x > 2.0 * float(radius) + 4.0:
		draw_line(Vector2(rect.position.x + float(radius), rect.position.y + 1.0),
				Vector2(rect.end.x - float(radius), rect.position.y + 1.0), Color(TEAL, 0.12 * alpha), 1.0)


func _draw_button_label(
	rect: Rect2,
	label: String,
	color: Color,
	preferred_size: int,
	minimum_size: int
) -> void:
	var inset := 16.0 if rect.size.x < 150.0 else 26.0
	var label_width := maxf(8.0, rect.size.x - inset)
	var fitted_size := _fit_font_size(SANS, label, label_width, preferred_size, minimum_size)
	var vertical_shift := float(preferred_size - fitted_size) * 0.5
	var label_y := rect.position.y + (rect.size.y - 22.0) * 0.5 + vertical_shift
	_text(SANS, label, Rect2(rect.position.x, label_y, rect.size.x, 26.0),
			fitted_size, color, HORIZONTAL_ALIGNMENT_CENTER)


func _draw_button(rect: Rect2, label: String, primary: bool) -> void:
	var hovered := _hovered(rect)
	var pressed: bool = hovered and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	var fill := Color("17343b") if primary else Color("15232c")
	var border := Color(GOLD, 0.84) if primary else Color("687d87", 0.60)
	var label_color := Color("f1eadb") if primary else Color("c4d0d2")
	if hovered:
		fill = Color("21454b") if primary else Color("1c3039")
		border = Color(TEAL, 0.86) if primary else Color("91a5ad", 0.76)
		label_color = Color("ffffff")
	if pressed:
		fill = Color("10272d") if primary else Color("101b23")
		label_color = Color("e6eff0")
	var radius := int(clampf(minf(rect.size.y * 0.32, rect.size.x * 0.12), 4.0, 16.0))
	var button_rect := rect
	if pressed:
		button_rect.position += Vector2(0.0, 1.0)
	_draw_modern_surface(button_rect, fill, border, radius, 1)
	if primary and rect.size.x > 80.0 and rect.size.y > 30.0:
		draw_line(Vector2(button_rect.position.x + float(radius), button_rect.position.y + 1.0),
				Vector2(button_rect.end.x - float(radius), button_rect.position.y + 1.0),
				Color(TEAL, 0.20 if not hovered else 0.42), 1.0)
	var font_size := 14 if rect.size.y >= 44.0 else 12
	var min_font_size := 9 if rect.size.y < 44.0 else 10
	_draw_button_label(rect, label, label_color, font_size, min_font_size)

func _contains_any_rect(rects: Array[Rect2], point: Vector2) -> bool:
	for rect in rects:
		if rect.has_point(point):
			return true
	return false


func _card_info_interactive(pos: Vector2) -> bool:
	if not card_info_open:
		return false
	if card_info_artifact != "":
		var artifact_box := _ci_art_popup()
		var artifact_targets: Array[Rect2] = [
			_ci_pop_close(artifact_box), _ci_art_upgrade(), _ci_art_equip(),
		]
		return _contains_any_rect(artifact_targets, pos)
	if card_info_skill:
		var skill_box := _ci_skill_popup()
		return _ci_pop_close(skill_box).has_point(pos)
	var targets: Array[Rect2] = [
		_ci_close(), _ci_rank_upgrade(), _ci_skill_upgrade(), _ci_skill_box(),
	]
	var relics := _ci_owned_relics()
	var page_count := maxi(1, ceili(float(relics.size()) / float(game.MAX_ARTIFACTS_PER_CARD)))
	card_info_artifact_page = clampi(card_info_artifact_page, 0, page_count - 1)
	if card_info_artifact_page > 0:
		targets.append(_ci_relic_page_back())
	if card_info_artifact_page < page_count - 1:
		targets.append(_ci_relic_page_next())
	for slot in range(game.MAX_ARTIFACTS_PER_CARD):
		targets.append(_ci_slot(slot))
	if not game.owned.has(card_info_id):
		targets.append(_ci_lineup_summon())
	elif game.selected.has(card_info_id):
		targets.append(_ci_lineup_earlier())
		targets.append(_ci_lineup_later())
		targets.append(_ci_lineup_remove())
	else:
		targets.append(_ci_lineup_add())
	return _contains_any_rect(targets, pos)


func _card_info_focus_targets() -> Array[Rect2]:
	var targets: Array[Rect2] = []
	if not card_info_open:
		return targets
	if card_info_artifact != "":
		var artifact := game.artifact_by_id(card_info_artifact)
		if artifact.is_empty():
			return targets
		targets.append(_ci_pop_close(_ci_art_popup()))
		var artifact_cost := game.upgrade_cost(card_info_artifact)
		if artifact_cost >= 0 and game.coins >= artifact_cost:
			targets.append(_ci_art_upgrade())
		var equipped_here := str(game.equipment.get(card_info_artifact, "")) == card_info_id
		if game.owned.has(card_info_id) or equipped_here:
			targets.append(_ci_art_equip())
		return targets
	if card_info_skill:
		targets.append(_ci_pop_close(_ci_skill_popup()))
		return targets
	var unit := game.unit_by_id(card_info_id)
	if unit.is_empty() or card_info_id == str(GAME_STATE.HERO["id"]):
		return targets
	targets.append(_ci_close())
	if game.owned.has(card_info_id):
		var rank_cost := game.card_rank_upgrade_cost(card_info_id)
		if rank_cost >= 0 and game.coins >= rank_cost:
			targets.append(_ci_rank_upgrade())
		var skill_cost := game.card_skill_upgrade_cost(card_info_id)
		if game.card_has_innate_skill(card_info_id) and skill_cost >= 0 and game.coins >= skill_cost:
			targets.append(_ci_skill_upgrade())
	targets.append(_ci_skill_box())
	for slot in range(game.MAX_ARTIFACTS_PER_CARD):
		targets.append(_ci_slot(slot))
	var relics := _ci_owned_relics()
	var page_count := maxi(1, ceili(float(relics.size()) / float(game.MAX_ARTIFACTS_PER_CARD)))
	card_info_artifact_page = clampi(card_info_artifact_page, 0, page_count - 1)
	if card_info_artifact_page > 0:
		targets.append(_ci_relic_page_back())
	if card_info_artifact_page < page_count - 1:
		targets.append(_ci_relic_page_next())
	if not game.owned.has(card_info_id):
		targets.append(_ci_lineup_summon())
	elif game.selected.has(card_info_id):
		targets.append(_ci_lineup_earlier())
		targets.append(_ci_lineup_later())
		targets.append(_ci_lineup_remove())
	else:
		targets.append(_ci_lineup_add())
	return targets


func _card_info_focus_rect() -> Rect2:
	var targets := _card_info_focus_targets()
	if targets.is_empty():
		return Rect2()
	card_info_focus_index = clampi(card_info_focus_index, 0, targets.size() - 1)
	return targets[card_info_focus_index]


func _card_info_move_focus(direction: int) -> void:
	var targets := _card_info_focus_targets()
	if targets.is_empty():
		return
	if not card_info_keyboard_focus:
		card_info_focus_index = targets.size() - 1 if direction < 0 else 0
	else:
		card_info_focus_index = posmod(card_info_focus_index + direction, targets.size())
	card_info_keyboard_focus = true
	queue_redraw()


func _card_info_restore_parent_focus() -> void:
	var targets := _card_info_focus_targets()
	if card_info_focus_return_valid and not targets.is_empty():
		card_info_focus_index = clampi(card_info_focus_return_index, 0, targets.size() - 1)
		card_info_keyboard_focus = true
	else:
		card_info_keyboard_focus = false
	card_info_focus_return_valid = false
	queue_redraw()


func _card_info_activate_focus() -> void:
	var targets := _card_info_focus_targets()
	if targets.is_empty():
		return
	if not card_info_keyboard_focus:
		card_info_focus_index = 0
		card_info_keyboard_focus = true
		card_info_focus_return_valid = false
		queue_redraw()
		return
	card_info_focus_index = clampi(card_info_focus_index, 0, targets.size() - 1)
	var previous_focus_index := card_info_focus_index
	var was_nested := card_info_skill or card_info_artifact != ""
	_desktop_card_info_click(targets[card_info_focus_index].get_center())
	var is_nested := card_info_skill or card_info_artifact != ""
	if not was_nested and is_nested:
		card_info_focus_return_index = previous_focus_index
		card_info_focus_return_valid = true
		card_info_focus_index = 0
		card_info_keyboard_focus = true
	elif was_nested and not is_nested:
		_card_info_restore_parent_focus()
	elif not card_info_open:
		card_info_keyboard_focus = false
		card_info_focus_return_valid = false
		_deck_restore_keyboard_focus_after_detail()
	queue_redraw()


func _draw_card_info_keyboard_focus() -> void:
	if not card_info_keyboard_focus:
		return
	var focus_rect := _card_info_focus_rect()
	if focus_rect.size.x > 0.0 and focus_rect.size.y > 0.0:
		draw_rect(focus_rect.grow(4.0), Color(TEAL, 0.96), false, 2.0)


func _is_interactive(pos: Vector2) -> bool:
	if opening_intro_active:
		return opening_intro_time >= OPENING_BEGIN_START or OPENING_SKIP_RECT.has_point(pos)
	if transition_active:
		return false
	if audio_settings_open:
		return AUDIO_CLOSE_BUTTON.has_point(pos) or AUDIO_MUTE_BUTTON.has_point(pos) \
				or AUDIO_MUSIC_HIT.has_point(pos) or AUDIO_SFX_HIT.has_point(pos) \
				or AUDIO_TEST_BUTTON.has_point(pos) or AUDIO_DONE_BUTTON.has_point(pos)
	if confirm_retreat:
		return RETREAT_STAY_BUTTON.has_point(pos) or RETREAT_LEAVE_BUTTON.has_point(pos)
	if results_open and modal == "battle":
		return RESULTS_CONTINUE_RECT.has_point(pos)
	if battle_guide_open and modal == "battle":
		return Rect2(790, 825, 340, 55).has_point(pos) or _hg_close().has_point(pos)
	if history_open and modal == "battle":
		return _hg_close().has_point(pos) \
				or Rect2(660, 815, 180, 55).has_point(pos) \
				or Rect2(870, 815, 180, 55).has_point(pos) \
				or Rect2(1080, 815, 180, 55).has_point(pos)
	if card_info_open and modal == "deck":
		return _card_info_interactive(pos)
	if modal == "sparring" and (sparring_info >= 0 or sparring_pick >= 0):
		var sparring_page_pos := pos - PAGE_CENTER_OFFSET
		if sparring_info >= 0:
			return (
					_sp_info_close().has_point(sparring_page_pos)
					or _sp_info_closebtn().has_point(sparring_page_pos)
					or _sp_info_action().has_point(sparring_page_pos)
			)
		for target in _sparring_picker_focus_targets():
			var target_rect: Rect2 = target["rect"]
			if target_rect.has_point(sparring_page_pos):
				return true
		return false
	if more_menu_open:
		if MORE_MENU_BUTTON.has_point(pos) or MORE_MENU_CLOSE_RECT.has_point(pos) or AUDIO_SETTINGS_BUTTON.has_point(pos):
			return true
		for index in range(4):
			if _more_menu_item_rect(index).has_point(pos):
				return true
		for index in range(NAV_ITEMS.size()):
			if _nav_rect(index).has_point(pos):
				return true
		return false
	if AUDIO_SETTINGS_BUTTON.has_point(pos) or MORE_MENU_BUTTON.has_point(pos):
		return true
	for i in range(NAV_ITEMS.size()):
		if _nav_rect(i).has_point(pos):
			return true
	if modal == "summon" and summon_phase == "reveal":
		return _summon_reveal_action_rect().has_point(pos - PAGE_CENTER_OFFSET)
	if modal != "":
		pos -= PAGE_CENTER_OFFSET
	match modal:
		"":
			if WORLD_PAGE_BACK.has_point(pos) or WORLD_PAGE_NEXT.has_point(pos) \
						or (WORLD_EXPEDITION_BUTTON.has_point(pos) and _world_expedition_visible()):
				return true
			for place in WORLD_PLACES:
				var p: Vector2 = _world_marker_position(place)
				if p.x < WORLD_VIEW.position.x + 110 or p.x > WORLD_VIEW.end.x - 110:
					continue
				if _world_marker_contains_point(p, pos):
					return true
		"campaign":
			if campaign_zoom_active:
				return false
			if not campaign_biome_open:
				return CAMPAIGN_MAP_VIEW.has_point(pos) and _campaign_biome_at(pos) >= 0
			if CAMPAIGN_BACK_RECT.has_point(pos):
				return true
			if CAMPAIGN_EDIT_DECK_RECT.has_point(pos):
				return true
			if CAMPAIGN_FRONTIER_RECT.has_point(pos) and game.campaign_next_stage() >= 0:
				return true
			var selected_kind := game.campaign_stage_kind(campaign_selected_stage)
			var selected_open := game.campaign_stage_unlocked(campaign_selected_stage)
			var selected_cleared := game.campaign_stage_cleared(campaign_selected_stage)
			if selected_kind == "event" and selected_open and not selected_cleared:
				if CAMPAIGN_EVENT_AID_RECT.has_point(pos) or CAMPAIGN_EVENT_TOLL_RECT.has_point(pos):
					return true
			if CAMPAIGN_ENTER_RECT.has_point(pos) and selected_open:
				if game.campaign_stage_is_battle(campaign_selected_stage) or not selected_cleared:
					return true
			if CAMPAIGN_MAP_VIEW.has_point(pos):
				for index in range(GAME_STATE.STAGES.size()):
					if _campaign_node_visible(index) and _campaign_node_rect(index).has_point(pos):
						return true
		"deck":
			if DECK_VIEW_ARTIFACTS_RECT.has_point(pos) or DECK_VIEW_CAMPAIGN_RECT.has_point(pos):
				return true
			for i in range(3):
				if _deck_kind_filter_rect(i).has_point(pos):
					return true
				if _deck_attack_filter_rect(i).has_point(pos):
					return true
			var deck_units := _deck_filtered_units()
			var page_count := _deck_page_count(deck_units)
			if deck_page > 0 and DECK_COLL_PAGE_BACK_RECT.has_point(pos):
				return true
			if deck_page < page_count - 1 and DECK_COLL_PAGE_NEXT_RECT.has_point(pos):
				return true
			var deck_start := deck_page * COLL_PAGE
			for slot in range(mini(COLL_PAGE, maxi(0, deck_units.size() - deck_start))):
				if _deck_coll_rect(slot).has_point(pos):
					return true
			var deck_line := _deck_lineup()
			for slot in range(mini(8, deck_line.size())):
				if _deck_grid_rect(slot).has_point(pos):
					return true
		"codex":
			for rect in CODEX_KIND_RECTS:
				if rect.has_point(pos):
					return true
			for rect in CODEX_STATUS_RECTS:
				if rect.has_point(pos):
					return true
			if CODEX_CATEGORY_ALL_RECT.has_point(pos):
				return true
			for index in range(GAME_STATE.CAMPAIGN_BIOMES.size()):
				if _codex_category_rect(index).has_point(pos):
					return true
			var records := _codex_visible_records()
			var page_count := _codex_page_count(records)
			if (codex_page > 0 and CODEX_PAGE_BACK.has_point(pos)) \
					or (codex_page < page_count - 1 and CODEX_PAGE_NEXT.has_point(pos)):
				return true
			var selected_index := _codex_record_index(records, codex_selected_id)
			if selected_index >= 0:
				var selected_record: Dictionary = records[selected_index]
				if str(selected_record["kind"]) == "unit" and not bool(selected_record["discovered"]) \
						and CODEX_SUMMON_BUTTON.has_point(pos):
					return true
			var page_start := codex_page * 4
			for slot in range(mini(4, records.size() - page_start)):
				if _codex_card_rect(slot).has_point(pos):
					return true
		"summon":
			if summon_pool_open:
				return SUMMON_POOL_CLOSE_RECT.has_point(pos)
			if summon_phase == "reveal":
				var reveal_results: Array = summon_receipt.get("results", [])
				if summon_reveal_i < reveal_results.size() and Rect2(1440, 866, 190, 50).has_point(pos):
					return true
				if summon_reveal_i >= reveal_results.size() and Rect2(940, 866, 300, 56).has_point(pos):
					return true
				return false
			if summon_phase != "idle":
				return false
			for i in range(GAME_STATE.SUMMON_BANNERS.size()):
				if _summon_banner_rect(i).has_point(pos):
					return true
			return _summon_pull_rect(1).has_point(pos) or _summon_pull_rect(10).has_point(pos)
		"shop":
			for t in range(2):
				if _shop_tab_rect(t).has_point(pos):
					return true
			if shop_tab == "tokens":
				for i in range(GAME_STATE.TOKEN_PACKS.size()):
					if _market_pack_buy(i).has_point(pos):
						return true
				return _market_store_rect().has_point(pos)
			var sale := _shop_page_items()
			if _market_detail_buy_rect().has_point(pos):
				return true
			for i in range(sale.size()):
				if _market_slot_rect(i).has_point(pos):
					return true
			var market_page_count := ceili(float(_shop_sale_items().size()) / float(MARKET_PAGE_SIZE))
			if market_page_count > 1 and (
					(shop_page > 0 and MARKET_PAGE_BACK_RECT.has_point(pos))
					or (shop_page < market_page_count - 1 and MARKET_PAGE_NEXT_RECT.has_point(pos))
			):
				return true
			return false
		"sparring":
			if sparring_info >= 0:
				return _sp_info_close().has_point(pos) \
					or _sp_info_closebtn().has_point(pos) \
					or _sp_info_action().has_point(pos)
			if sparring_pick >= 0:
				for target in _sparring_picker_focus_targets():
					var target_rect: Rect2 = target["rect"]
					if target_rect.has_point(pos):
						return true
				return false
			for i in range(GAME_STATE.SPARRING_SLOT_COSTS.size()):
				if _sparring_slot_rect(i).has_point(pos):
					return true
			return false
		"store":
			if STORE_DAILY_CLAIM_RECT.has_point(pos) \
					or STORE_WEEKLY_CLAIM_RECT.has_point(pos) \
					or STORE_BACK_RECT.has_point(pos):
				return true
			for i in range(GAME_STATE.SUPPLY_PACKS.size()):
				if _store_supply_buy_rect(i).has_point(pos):
					return true
			return false
		"inventory":
			if INVENTORY_CARD_SELECT_PREVIOUS.has_point(pos) \
					or INVENTORY_CARD_SELECT_NEXT.has_point(pos):
				return true
			var relics := _inventory_relics()
			var relic_page_total := _inventory_page_count(relics.size())
			inventory_relic_page = clampi(inventory_relic_page, 0, relic_page_total - 1)
			if inventory_relic_page > 0 and INVENTORY_PAGE_BACK.has_point(pos):
				return true
			if inventory_relic_page < relic_page_total - 1 and INVENTORY_PAGE_NEXT.has_point(pos):
				return true
			var page_start := inventory_relic_page * INVENTORY_PAGE_SIZE
			var page_end := mini(page_start + INVENTORY_PAGE_SIZE, relics.size())
			var selected_card_id := str(_inventory_cards()[inventory_card_index].get("id", ""))
			for i in range(page_end - page_start):
				var relic_id := str(relics[page_start + i].get("id", ""))
				if _inventory_equip_rect(i).has_point(pos) \
						and _inventory_equip_available(relic_id, selected_card_id):
					return true
				if _inventory_upgrade_rect(i).has_point(pos) \
						and _inventory_upgrade_available(relic_id):
					return true
		"town":
			for t in range(3):
				if _town_tab_rect(t).has_point(pos):
					return true
			if town_tab == 0:
				for entry in _town_services():
					if (entry[0] as Rect2).has_point(pos):
						return true
			elif town_tab == 2:
				for i in range(GAME_STATE.FACTIONS.size()):
					var element := str(GAME_STATE.FACTIONS[i])
					var can_upgrade := game.faction_cost(element) >= 0
					if can_upgrade and _faction_upgrade_rect(i).has_point(pos):
						return true
			return false
		"arena":
			for rect in _arena_bout_rects():
				if rect.has_point(pos):
					return true
		"dungeon":
			if Rect2(1585, 868, 285, 50).has_point(pos):
				return true
			for i in range(GAME_STATE.DUNGEON_WINGS.size()):
				if _dungeon_wing_rect(i).has_point(pos):
					return true
			for i in range(GAME_STATE.DUNGEON_ROOMS.size()):
				if _dungeon_enter_rect(i).has_point(pos):
					return true
			return false
		"battle":
			if results_open:
				return RESULTS_CONTINUE_RECT.has_point(pos)
			# Centre controls, the result plate, and every live field card.
			if Rect2(975, 700, 110, 46).has_point(pos) or Rect2(1095, 700, 110, 46).has_point(pos):
				return true
			if battle.result != "" and Rect2(970, 700, 240, 64).has_point(pos):
				return true
			if battle.result == "":
				for slot in range(6):
					if _battle_slot_rect("player", slot).has_point(pos) \
							and not battle.player_card(slot).is_empty():
						return true
					if _battle_slot_rect("enemy", slot).has_point(pos) \
							and not battle.enemy_card(slot).is_empty():
						return true
			return false
		_:
			return Rect2(862, 685, 450, 65).has_point(pos)
	return false

func _history_scroll(steps: int) -> void:
	# Offset counts entries older than the newest. Keep the last page reachable.
	history_offset = clampi(history_offset + steps, 0, maxi(0, battle.history.size() - 14))
	queue_redraw()

func _draw_history() -> void:
	draw_rect(Rect2(0, 0, 1920, 1080), Color(0.005, 0.01, 0.015, 0.86))
	var panel := Rect2(605, 220, 710, 680)
	_draw_window_chrome(panel, "BATTLE  /  EVENTS", _hg_close())
	_draw_escape_hint(panel, _hg_close())
	_text(SERIF_BOLD, "Battle history", Rect2(650, 295, 540, 35), 24, INK)
	draw_line(Vector2(650, 348), Vector2(1270, 348), Color(GOLD, 0.35), 1)
	var last := maxi(0, battle.history.size() - history_offset)
	var first := maxi(0, last - 14)
	for i in range(first, last):
		var y := 365.0 + (i - first) * 29.0
		_text(SANS, str(battle.history[i]), Rect2(650, y, 620, 22), 13, INK)
	_text(SANS, "%d–%d / %d  ·  WHEEL OR ARROWS TO SCROLL" % [first + 1 if last > 0 else 0, last, battle.history.size()], Rect2(650, 776, 620, 20), 10, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	# BDe Scroll_line: slim gold thumb on a dark track along the list.
	if battle.history.size() > 14:
		var track := Rect2(1286, 365, 6, 400)
		draw_rect(track, Color(0, 0, 0, 0.55))
		var thumb_h := maxf(36.0, track.size.y * 14.0 / float(battle.history.size()))
		var denom := float(maxi(1, battle.history.size() - 14))
		var thumb_y := track.position.y + (track.size.y - thumb_h) * clampf(float(history_offset) / denom, 0.0, 1.0)
		draw_rect(Rect2(track.position.x - 2, thumb_y, 10, thumb_h), Color(GOLD, 0.85))
	_draw_button(Rect2(660, 815, 180, 55), "OLDER", false)
	_draw_button(Rect2(870, 815, 180, 55), "NEWER", false)
	_draw_button(Rect2(1080, 815, 180, 55), "CLOSE", false)

func _draw_battle_guide() -> void:
	draw_rect(Rect2(0, 0, 1920, 1080), Color(0.005, 0.01, 0.015, 0.86))
	var panel := Rect2(605, 220, 710, 680)
	_draw_window_chrome(panel, "BATTLE  /  FIELD GUIDE", _hg_close())
	_draw_escape_hint(panel, _hg_close())
	_text(SERIF_BOLD, "How battle works", Rect2(650, 292, 560, 35), 24, INK)
	draw_line(Vector2(650, 345), Vector2(1270, 345), Color(GOLD, 0.35), 1)
	for i in range(BATTLE_GUIDE_RULES.size()):
		var rule_rect := Rect2(
				BATTLE_GUIDE_BODY_RECT.position + Vector2(0.0, float(i) * BATTLE_GUIDE_BODY_LINE_STEP),
				BATTLE_GUIDE_BODY_RECT.size
		)
		_text(SANS, str(BATTLE_GUIDE_RULES[i]), rule_rect, 13, INK)
	_text_fit(SANS, "MOUSE: CLICK SELECT / STRIKE  ·  KEYBOARD B / PAD Y FOCUS  ·  H HISTORY",
			BATTLE_GUIDE_FIRST_HINT_RECT, 10, 8, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_text_fit(SANS, "D-PAD / ARROWS MOVE  ·  ENTER / PAD A SELECT OR CLOSE  ·  ESC / PAD B BACK",
			BATTLE_GUIDE_SECOND_HINT_RECT, 10, 8, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_draw_button(Rect2(790, 825, 340, 55), "CLOSE  [ENTER / F1]", false)

# --- Summon presentation ------------------------------------------------------
# The transaction commits inside game_state before any of this runs; these
# functions can only present the saved receipt.

func _update_summon(delta: float) -> void:
	_update_summon_portal(delta)
	if summon_flash > 0.0:
		summon_flash = maxf(0.0, summon_flash - delta)
	if summon_shock_t < SUMMON_SHOCK_TIME:
		summon_shock_t = minf(SUMMON_SHOCK_TIME, summon_shock_t + delta)
	for key in summon_arrivals.keys():
		summon_arrivals[key] = minf(99.0, float(summon_arrivals[key]) + delta)
	match summon_phase:
		"channel":
			summon_phase_t += delta
			if summon_phase_t >= SUMMON_CHANNEL_TIME:
				_begin_summon_reveal()
		"reveal":
			var total: int = summon_receipt.get("results", []).size()
			if summon_reveal_i < total:
				summon_phase_t += delta
				var seq: Array = _reveal_sequence()
				while summon_phase_t >= SUMMON_REVEAL_STEP and summon_reveal_i < total:
					summon_phase_t -= SUMMON_REVEAL_STEP
					summon_reveal_i += 1
					var shown := summon_reveal_i - 1
					if shown < seq.size() and not summon_arrivals.has(int(seq[shown])):
						summon_arrivals[int(seq[shown])] = 0.0

func _summon_tint() -> Color:
	var banner: Dictionary = game.banner_by_id(summon_banner)
	return Color(str(banner.get("tint", "78ce9b")))


func _summon_portal_profile(banner_id: String = "") -> Dictionary:
	var key := summon_banner if banner_id.is_empty() else banner_id
	var profile: Dictionary = SUMMON_PORTAL_PROFILES.get(key, SUMMON_PORTAL_PROFILES["verdant"])
	return profile


func _summon_portal_rarity_for_banner(banner_id: String) -> String:
	# Read the authored featured rarity so visuals never duplicate or alter
	# rates, labels, guarantees, prices, or pull pools.
	for banner_value in GAME_STATE.SUMMON_BANNERS:
		var banner: Dictionary = banner_value
		if str(banner.get("id", "")) == banner_id:
			var rarity := str(banner.get("featured", ""))
			if SUMMON_PORTAL_TIER_BY_RARITY.has(rarity):
				return rarity
	return "uncommon"


func _summon_world_profile(banner_id: String = "") -> Dictionary:
	var key := summon_banner if banner_id.is_empty() else banner_id
	var rarity := _summon_portal_rarity_for_banner(key)
	return SUMMON_WORLD_PROFILES_BY_RARITY.get(rarity, SUMMON_WORLD_PROFILES_BY_RARITY["uncommon"])


func _update_summon_portal(delta: float) -> void:
	# C++ samples portal-only 2D sprite motion; the receipt and game state remain
	# in game_state. Reduced motion freezes the same sprite layers in place.
	if summon_portal_profile_id != summon_banner:
		_apply_summon_portal_profile()
	var profile := _summon_portal_profile()
	var accent := Color(str(profile.get("accent", "78ce9b")))
	var secondary := Color(str(profile.get("secondary", "66c9e8")))
	if summon_phase == "channel":
		summon_portal_progress = clampf(summon_phase_t / SUMMON_CHANNEL_TIME, 0.0, 1.0)
	elif summon_phase == "reveal":
		summon_portal_progress = 1.6
	else:
		summon_portal_progress = 0.0
	var effect_active := summon_viewport != null and modal == "summon"
	var step := delta if effect_active and not game.reduced_motion else 0.0
	if effect_active and step > 0.0:
		summon_vortex_time += step
	if summon_portal_surface_material != null:
		summon_portal_surface_material.set_shader_parameter("motion_time", summon_vortex_time)
	if native_summon_portal_effect != null:
		native_summon_portal_effect.advance(step, summon_portal_progress, game.reduced_motion)
	var glow_state := Vector3(0.48, 0.16, 0.5)
	if native_summon_portal_effect != null:
		glow_state = native_summon_portal_effect.sample_glow()
	if summon_portal_glow != null:
		summon_portal_glow.position = SUMMON_PORTAL_VIEW_CENTER
		summon_portal_glow.scale = Vector2.ONE * glow_state.x
		summon_portal_glow.modulate = Color(accent, glow_state.y * 0.72)
	if summon_portal_bloom != null:
		# CanvasItemMaterial additive blending gives the aperture a portable 2D
		# emissive bloom without relying on a global HDR/glow environment.
		summon_portal_bloom.position = SUMMON_PORTAL_VIEW_CENTER
		summon_portal_bloom.scale = Vector2.ONE * clampf(glow_state.x * 5.25, 2.0, 2.9)
		summon_portal_bloom.modulate = Color(accent, clampf(glow_state.y * 0.34, 0.025, 0.08))
	for i in range(summon_portal_rings.size()):
		var ring := summon_portal_rings[i]
		var ring_state := Vector3(0.0, 0.32, 0.18)
		if native_summon_portal_effect != null:
			ring_state = native_summon_portal_effect.sample_ring(i)
		else:
			var sign := -1.0 if i == 1 else 1.0
			ring_state.x = 0.0 if game.reduced_motion else summon_vortex_time * float(profile.get("orbit_speed", 0.1)) * sign
			ring_state.y = 0.30 + float(i) * 0.035
			ring_state.z = 0.17
		var orbit_angle := ring_state.x + TAU * float(i) / float(maxi(1, summon_portal_rings.size()))
		var orbit_radius := 58.0 + float(i) * 12.0
		ring.position = SUMMON_PORTAL_VIEW_CENTER + Vector2(cos(orbit_angle), sin(orbit_angle)) * orbit_radius
		ring.rotation = ring_state.x
		ring.scale = Vector2.ONE * ring_state.y * 0.29
		var ring_tint := accent if i % 2 == 0 else secondary
		if summon_banner == "rainbow":
			var spectrum: Array[Color] = [Color("d89181"), Color("d8bd79"), Color("8fbea0"), Color("8daec8")]
			ring_tint = spectrum[i % spectrum.size()]
		ring.modulate = Color(ring_tint, ring_state.z * 0.90)
	var particle_count := 6 if game.reduced_motion else int(profile.get("ambient_count", 14))
	if native_summon_portal_effect != null:
		particle_count = int(native_summon_portal_effect.get_particle_count())
	for i in range(summon_portal_particles.size()):
		var sprite := summon_portal_particles[i]
		var sample := Vector3(SUMMON_PORTAL_VIEW_CENTER.x, SUMMON_PORTAL_VIEW_CENTER.y, 0.0)
		var particle_scale := 0.055
		var particle_rotation := 0.0
		if i < particle_count:
			if native_summon_portal_effect != null:
				sample = native_summon_portal_effect.sample_particle(i)
				particle_scale = float(native_summon_portal_effect.sample_particle_scale(i))
				particle_rotation = float(native_summon_portal_effect.sample_particle_rotation(i))
			else:
				var angle := TAU * float(i) / float(maxi(1, particle_count)) + summon_vortex_time * float(profile.get("orbit_speed", 0.1))
				sample = Vector3(
					SUMMON_PORTAL_VIEW_CENTER.x + cos(angle) * 106.0,
					SUMMON_PORTAL_VIEW_CENTER.y + sin(angle) * 78.0,
					0.20 if game.reduced_motion else 0.28
				)
				particle_rotation = angle
			sprite.position = Vector2(sample.x, sample.y)
			sprite.scale = Vector2.ONE * particle_scale
			sprite.rotation = particle_rotation
			sprite.modulate = Color(secondary if i % 3 == 0 else accent, sample.z)
			sprite.visible = effect_active
		else:
			sprite.visible = false


func _summon_spend_copy() -> String:
	return "-%d TOKENS" % int(summon_receipt.get("price", 0))


func _summon_refund_copy() -> String:
	var refunds := int(summon_receipt.get("refunds", 0))
	return "+%d COINS" % refunds if refunds > 0 else ""


func _summon_reveal_caption() -> String:
	var transaction_copy := "%d TOKENS SPENT" % int(summon_receipt.get("price", 0))
	var refunds := int(summon_receipt.get("refunds", 0))
	if refunds > 0:
		transaction_copy += "  ·  %d COINS REFUNDED" % refunds
	return "%s  ·  These results are the saved receipt; skipping only fast-forwards the reveal." % transaction_copy


func _summon_reveal_status() -> String:
	var banner: Dictionary = game.banner_by_id(summon_banner)
	var pity_cap := maxi(1, int(banner.get("pity", 1)))
	var pity_now := clampi(int(game.banner_pity.get(summon_banner, 0)), 0, pity_cap)
	var pulls_remaining := maxi(0, pity_cap - pity_now)
	var guarantee := str(banner.get("guarantee", "rare")).to_upper()
	var guarantee_copy := "GUARANTEE READY"
	if pulls_remaining > 0:
		var pull_word := "PULL" if pulls_remaining == 1 else "PULLS"
		guarantee_copy = "%d %s TO GUARANTEED %s" % [pulls_remaining, pull_word, guarantee]
	var new_units := 0
	var duplicates := 0
	for entry in summon_receipt.get("results", []):
		if bool(entry.get("dupe", false)):
			duplicates += 1
		else:
			new_units += 1
	return "AFTER RITE  ·  PITY %d / %d  ·  %s  ·  %d NEW  ·  %d DUPLICATES" % [
			pity_now, pity_cap, guarantee_copy, new_units, duplicates]


func _start_summon(count: int) -> void:
	# Pass-10 C: pulls pay in tokens on the selected sigil banner.
	var outcome: Dictionary = game.summon_on_banner(summon_banner, count)
	if not outcome["ok"]:
		notice = str(outcome["error"])
		return
	summon_receipt = outcome["receipt"]
	notice = ""
	var banner: Dictionary = game.banner_by_id(summon_banner)
	var banner_tint := Color(str(banner.get("tint", "d9b978")))
	var summon_button := _summon_pull_rect(count)
	_fx_page_ping(summon_button.get_center(), banner_tint, 118.0)
	if fx != null:
		var receipt: Dictionary = summon_receipt
		fx.float_text(_page_fx_pos(summon_button.get_center()),
				_summon_spend_copy(), Color("df9d8b"), 17)
		var refund_copy := _summon_refund_copy()
		if not refund_copy.is_empty():
			fx.float_text(_page_fx_pos(summon_button.get_center() + Vector2(0, -30)),
					refund_copy, GOLD, 15)
	AudioManager.play_sfx("ui_click")
	summon_results_keyboard_focus = false
	summon_reveal_i = 0
	summon_phase_t = 0.0
	summon_flash = 0.0
	summon_shock_t = SUMMON_SHOCK_TIME
	summon_arrivals = {}
	if game.reduced_motion:
		_begin_summon_reveal()
	else:
		summon_phase = "channel"

func _begin_summon_reveal() -> void:
	# The channel-only debit rises from the pull control. Once the modal takes
	# focus, the exact committed cost is carried by the receipt caption instead.
	if fx != null:
		fx.clear_float_text(_summon_spend_copy())
		var refund_copy := _summon_refund_copy()
		if not refund_copy.is_empty():
			fx.clear_float_text(refund_copy)
	summon_phase = "reveal"
	summon_results_keyboard_focus = false
	summon_phase_t = 0.0
	AudioManager.play_sfx("summon_reveal")
	var total: int = summon_receipt.get("results", []).size()
	summon_reveal_i = total if game.reduced_motion else 0
	summon_arrivals = {}
	if game.reduced_motion:
		summon_shock_t = SUMMON_SHOCK_TIME
		for i in range(total):
			summon_arrivals[i] = 99.0
	else:
		summon_flash = SUMMON_FLASH_TIME
		summon_shock_t = 0.0
		var portal_center := _summon_portal_page_center()
		if native_impact != null:
			native_impact.start(portal_center.x, portal_center.y, false)
		fx.spark_start(native_impact, TEAL, PAGE_CENTER_OFFSET)
		if fx != null:
			fx.burst("star", portal_center + PAGE_CENTER_OFFSET, 1.7)
			fx.glow("teal", portal_center + PAGE_CENTER_OFFSET, 480.0, 1.1)
			fx.shake(5.0, 0.3)

func _ambience_time() -> float:
	return 0.0 if (game != null and game.reduced_motion) else _atmos_t

func _draw_mist_bands(base_y: float, alpha: float) -> void:
	# Two fog bands slide across the plate in opposite rhythms.
	if TEX_MIST == null:
		return
	var t := _ambience_time()
	for layer in range(2):
		var speed := 16.0 + float(layer) * 11.0
		var off := fmod(t * speed + float(layer) * 613.0, 1024.0)
		for k in range(3):
			var tile_x := -894.0 + off + float(k) * 1024.0
			draw_texture_rect(TEX_MIST, Rect2(tile_x, base_y + float(layer) * 150.0, 1024, 220), false, Color(0.78, 0.88, 0.94, alpha * (1.0 if layer == 0 else 0.7)))

func _draw_page_backdrop(texture: Texture2D, repeat_texture: bool = false) -> void:
	# Full-scene paintings fill the view once; tile only an explicitly seamless texture.
	# The plate breathes: a slow pan keeps the painting alive (still when reduced).
	# bg_pan rides the directional wipe so page backgrounds stay connected.
	var t := _ambience_time()
	var drift := Vector2(sin(t * 0.11) * 10.0, cos(t * 0.07) * 6.0)
	var pan := bg_pan * 0.7
	draw_texture_rect(texture, Rect2(114 + drift.x + pan, -16 + drift.y, 1952, 1112), repeat_texture)
	draw_rect(Rect2(34 + pan, -16, 2112, 1112), Color(0.015, 0.025, 0.035, 0.42))
	_draw_mist_bands(540.0, 0.13)
	# Moonlight shaft sways gently overhead.
	var sway := sin(t * 0.35) * 24.0
	var pulse := 0.09 + 0.05 * (0.5 + 0.5 * sin(t * 0.6))
	draw_texture_rect(LIGHT_SHAFT, Rect2(830 + sway, -60, 520, 640), true, Color(0.85, 0.95, 1.0, pulse))
	# Torch pools breathe at the flanks.
	var f1 := 0.5 + 0.5 * sin(t * 7.3) * sin(t * 3.1 + 1.7)
	var f2 := 0.5 + 0.5 * sin(t * 6.1 + 2.2) * sin(t * 2.7 + 0.6)
	draw_texture_rect(WORLD_LIGHT, Rect2(150, 80, 340, 210), true, Color(1.0, 0.62, 0.28, 0.10 + 0.14 * f1))
	draw_texture_rect(WORLD_LIGHT, Rect2(1630, 120, 320, 190), true, Color(1.0, 0.60, 0.26, 0.08 + 0.12 * f2))

func _summon_reference_rect(screen_rect: Rect2) -> Rect2:
	return Rect2(
		screen_rect.position * SUMMON_REFERENCE_SCALE + SUMMON_REFERENCE_OFFSET,
		screen_rect.size * SUMMON_REFERENCE_SCALE
	)


func _summon_preview_card_rect(index: int) -> Rect2:
	var reference_rect := Rect2(1174, 168, 132, 166)
	if index == 1:
		reference_rect = Rect2(1174, 399, 136, 181)
	return _summon_reference_rect(reference_rect)


func _summon_preview_name_rect(card_rect: Rect2) -> Rect2:
	# Keep titles inside the ornate frame corners drawn over the caption.
	return Rect2(card_rect.position.x + 28.0, card_rect.end.y - 47.0,
			card_rect.size.x - 56.0, 20.0)


func _summon_pull_rect(count: int) -> Rect2:
	var reference_rect: Rect2 = SUMMON_PULL_TEN_REFERENCE_RECT if count >= 10 else SUMMON_PULL_ONE_REFERENCE_RECT
	return _summon_reference_rect(reference_rect)


func _draw_summon_header(selected: Dictionary) -> void:
	# Restore the reference's compact brand / current-banner title / resource
	# capsule above the painted room, instead of letting the page backdrop hide
	# the shared shell header.
	var band := _summon_reference_rect(Rect2(0, 0, 1600, 104))
	draw_rect(band, Color("071219", 0.24))
	draw_line(Vector2(band.position.x, band.end.y), Vector2(band.end.x, band.end.y),
			Color("c3b17d", 0.18), 1.0)
	_text(SERIF_BOLD, "DECK OF DOOM",
			_summon_reference_rect(Rect2(46, 28, 294, 30)), 31, Color("f1e8d4"))
	_text(SANS, "THE ASHEN ROAD",
			_summon_reference_rect(Rect2(49, 60, 230, 14)), 11, Color("a9b9b4"))
	var selected_name := str(selected.get("name", "Verdant Sigil")).to_upper()
	_text(SERIF_BOLD, "SUMMON  /  %s" % selected_name,
			_summon_reference_rect(Rect2(560, 31, 480, 28)), 19,
			Color("eee6d7"), HORIZONTAL_ALIGNMENT_CENTER)
	var shown_coins: int = game.coins if coin_shown < 0.0 else int(round(coin_shown))
	_draw_resource_capsule_group(
			shown_coins, _summon_reference_rect(Rect2(1142, 24, 394, 55)), 19, 34.0)

func _draw_desktop_summon() -> void:
	var selected: Dictionary = game.banner_by_id(summon_banner)
	var world_profile := _summon_world_profile(summon_banner)
	var background_path := str(world_profile.get("path", ""))
	var background: Texture2D = WORLD_WILDS
	if not background_path.is_empty():
		# The fallback deliberately contains no gateway: the approved rarity
		# plate arrives lazily and its integrated gate is the only portal art.
		background = _lazy_texture(background_path, WORLD_WILDS)
	_draw_summon_backdrop(background)
	_draw_chamber_motes()
	_draw_summon_light_spill()

	# Reference-led composition: four ornate rarity banners form a left rail,
	# the painted gate owns the center, and featured units stack to its right.
	_draw_summon_header(selected)
	for i in range(GAME_STATE.SUMMON_BANNERS.size()):
		var banner: Dictionary = GAME_STATE.SUMMON_BANNERS[i]
		_draw_summon_banner_tab(banner, _summon_banner_rect(i))

	_draw_summon_ritual()
	var previews := _summon_featured_preview_units(selected)
	if not previews.is_empty():
		_draw_summon_preview_card(previews[0], _summon_preview_card_rect(0))
	if previews.size() > 1:
		_draw_summon_preview_card(previews[1], _summon_preview_card_rect(1))
	_draw_summon_pity_dial(selected)

	var rate_labels := PackedStringArray()
	for section in _summon_pool_sections():
		var weight := int(section.get("weight", 0))
		if weight > 0:
			rate_labels.append("%s %d%%" % [str(section.get("rarity", "")).substr(0, 3).to_upper(), weight])
	_draw_button(SUMMON_POOL_OPEN_RECT, "VIEW DROP RATES & POOL", false)
	_text(SANS, "  ·  ".join(rate_labels), Rect2(290, 889, 460, 18), SUMMON_POOL_SUMMARY_FONT_SIZE, MUTED)

	var ledger := "LAST RITES  ·  no pulls recorded yet"
	if not game.summon_history.is_empty():
		ledger = "LAST RITES"
		for i in range(mini(3, game.summon_history.size())):
			var hist: Dictionary = game.summon_history[i]
			var new_count := 0
			for result in hist.get("results", []):
				if not bool(result.get("dupe", false)):
					new_count += 1
			ledger += "  ·  %s x%d  ·  %d NEW" % [
					str(hist.get("banner", "rite")).to_upper(), int(hist.get("count", 0)), new_count]
		_text(SANS, ledger, Rect2(1440, 889, 560, 28), 9, MUTED, HORIZONTAL_ALIGNMENT_RIGHT)

	var idle: bool = summon_phase == "idle" and not summon_pool_open
	var pull_cost := int(selected.get("cost", 10))
	_draw_button(_summon_pull_rect(1), "PULL x1  ·  %d TOK" % pull_cost, game.tokens >= pull_cost and idle)
	_draw_button(_summon_pull_rect(10), "PULL x10  ·  %d TOK" % (pull_cost * 10), game.tokens >= pull_cost * 10 and idle)
	if summon_idle_keyboard_focus:
		draw_rect(_summon_idle_focus_rect(summon_idle_focus_index).grow(4.0),
				Color(TEAL, 0.96), false, 1.7)
	if summon_phase == "channel":
		_text(SANS, "THE CIRCLE ANSWERS...", Rect2(750, 805, 600, 18), 12, TEAL, HORIZONTAL_ALIGNMENT_CENTER)
	if notice != "":
		_text(SANS, notice, Rect2(740, 911, 620, 18), 12, Color("e6ad94"), HORIZONTAL_ALIGNMENT_CENTER)
	if summon_phase == "idle" and not summon_pool_open:
		_text_fit(SANS, _summon_idle_keyboard_hint_copy(), SUMMON_IDLE_KEYBOARD_HINT_RECT,
				SUMMON_IDLE_KEYBOARD_HINT_FONT_SIZE, SUMMON_IDLE_KEYBOARD_HINT_FONT_SIZE,
				MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	if summon_pool_open:
		draw_rect(Rect2(130, 96, 1920, 862), Color(0.005, 0.012, 0.02, 0.76))
		_draw_window_chrome(SUMMON_POOL_WINDOW, "LIVE DROP RATES & CARD POOL", SUMMON_POOL_CLOSE_RECT)
		_draw_escape_hint(SUMMON_POOL_WINDOW, SUMMON_POOL_CLOSE_RECT)
		_draw_summon_vault(selected)
		if summon_pool_keyboard_focus:
			draw_rect(SUMMON_POOL_CLOSE_RECT.grow(4.0), Color(TEAL, 0.96), false, 1.5)
		_text(SANS, "TAB / D-PAD FOCUS  ·  ENTER / A CLOSE  ·  ESC / B BACK",
				SUMMON_POOL_KEYBOARD_HINT_RECT, SUMMON_POOL_HINT_FONT_SIZE, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	if summon_phase == "reveal":
		_draw_summon_overlay()
	if summon_flash > 0.0:
		var alpha := clampf(summon_flash / SUMMON_FLASH_TIME, 0.0, 1.0) * 0.55
		draw_rect(Rect2(130, 0, 1920, 1080), Color(1.0, 0.93, 0.75, alpha))

func _summon_pool_sections() -> Array:
	# Rarity sections for the selected sigil: the banner's live weight,
	# every unit in that tier, and the individual chance (the roll picks
	# uniformly inside the tier, so chance = weight / pool).
	var rates: Dictionary = GAME_STATE.BANNER_RATES[summon_banner]
	var sections: Array = []
	for rarity in GAME_STATE.RARITY_ORDER:
		var pool: Array = []
		for unit in game.all_units():
			if str(unit.get("rarity", "common")) == rarity:
				pool.append(unit)
		var weight := int(rates.get(rarity, 0))
		var each := 0.0
		if not pool.is_empty():
			each = float(weight) / float(pool.size())
		sections.append({"rarity": rarity, "weight": weight, "pool": pool, "each": each})
	return sections


func _summon_card_chance_text(each: float) -> String:
	if each <= 0.0:
		return "--"
	if each < 1.0:
		return "%.2f%%" % each
	return "%.1f%%" % each


func _summon_vault_rect(i: int) -> Rect2:
	return Rect2(200 + i * 358, 598, 348, 200)


func _draw_summon_vault(selected: Dictionary) -> void:
	# Scroll-free rarity shelves in a dedicated live-data modal.
	var tint := Color(str(selected.get("tint", "a9b9c5")))
	_draw_ornate_panel(Rect2(200, 566, 1780, 242))
	_draw_box(Rect2(218, 596, 1744, 196), Color("10171e", 0.70), Color(tint, 0.20))
	# Give the fine-print legend its own quiet title wells instead of laying it
	# over the ornate rail; odds and card-by-card meaning stay easy to scan.
	for header_rect in [SUMMON_POOL_ODDS_HEADER_RECT, SUMMON_POOL_HINT_HEADER_RECT]:
		draw_rect(header_rect, Color("0d1a20", 0.99))
		draw_rect(Rect2(header_rect.position.x, header_rect.end.y - 1.0,
				header_rect.size.x, 1.0), Color(tint, 0.58))
	_text(SANS, "PULL ODDS BY RARITY  ·  %s" % str(selected.get("name", "")).to_upper(),
			Rect2(SUMMON_POOL_ODDS_HEADER_RECT.position + Vector2(10, 3),
				SUMMON_POOL_ODDS_HEADER_RECT.size - Vector2(20, 6)), SUMMON_POOL_CHANCE_FONT_SIZE, tint)
	_text(SANS, "each card's chance sits under its portrait  ·  before pity",
			Rect2(SUMMON_POOL_HINT_HEADER_RECT.position + Vector2(10, 3),
				SUMMON_POOL_HINT_HEADER_RECT.size - Vector2(20, 6)), SUMMON_POOL_HINT_FONT_SIZE,
				MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	var sections: Array = _summon_pool_sections()
	for i in range(sections.size()):
		var sec: Dictionary = sections[i]
		var rarity: String = str(sec["rarity"])
		var glow: Color = RARITY_COLORS.get(rarity, MUTED)
		var box := _summon_vault_rect(i)
		draw_rect(box, Color("0d1a20", 0.95))
		draw_rect(box, Color(glow, 0.5), false, 1)
		_text(SERIF_BOLD, rarity.to_upper(), Rect2(box.position.x + 10, box.position.y + 8, 200, 20), 14, glow)
		_text(SERIF_BOLD, "%d%%" % int(sec["weight"]),
				Rect2(box.position.x + 210, box.position.y + 6, 128, 24), 18, glow, HORIZONTAL_ALIGNMENT_RIGHT)
		var pool: Array = sec["pool"]
		_text(SANS, "%d IN POOL" % pool.size(),
				Rect2(box.position.x + 10, box.position.y + 30, 328, 14), SUMMON_POOL_COUNT_FONT_SIZE, MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
		var shown := mini(4, pool.size())
		for j in range(shown):
			var cell := Rect2(box.position.x + 12 + j * 66, box.position.y + 50, 60, 86)
			var unit: Dictionary = pool[j]
			var frame_key := "unit-" + rarity
			var face := _card_frame_aperture(cell, frame_key)
			draw_rect(cell, Color("122128"))
			draw_rect(face, Color("17282d"))
			_draw_art_cover(_unit_portrait(str(unit["id"])), face)
			draw_texture_rect(CARD_FRAMES.get(frame_key, UNIT_FRAME), cell, false)
			_draw_frame_beam(cell, glow, _rarity_tier(rarity))
			_text(SANS, _summon_card_chance_text(float(sec["each"])),
					Rect2(cell.position.x - 4, cell.position.y + 90, 68, 14), SUMMON_POOL_CHANCE_FONT_SIZE, glow, HORIZONTAL_ALIGNMENT_CENTER)
		if pool.size() > shown:
			var more := Rect2(box.position.x + 12 + shown * 66, box.position.y + 50, 60, 86)
			draw_rect(more, Color("16272d"))
			draw_rect(more, Color(glow, 0.35), false, 1)
			_text(SANS, "+%d" % (pool.size() - shown),
					Rect2(more.position.x, more.position.y + 34, more.size.x, 18), 13, glow, HORIZONTAL_ALIGNMENT_CENTER)


func _reveal_sequence() -> Array:
	# Receipt indices ordered common -> legendary: the rite reveals the
	# humble pulls first and saves the legend for last (stable per tier).
	var results: Array = summon_receipt.get("results", [])
	var order: Array = []
	for i in range(results.size()):
		order.append(i)
	order.sort_custom(func(a: int, b: int) -> bool:
		var ra: String = str(game.unit_by_id(str(results[a].get("id", ""))).get("rarity", "common"))
		var rb: String = str(game.unit_by_id(str(results[b].get("id", ""))).get("rarity", "common"))
		var rank_a := GAME_STATE.RARITY_ORDER.find(ra)
		var rank_b := GAME_STATE.RARITY_ORDER.find(rb)
		if rank_a == rank_b:
			return a < b
		return rank_a < rank_b)
	return order


func _summon_reveal_rows(seq: Array) -> Array:
	# Group the sequence into rarity rows, common first, legend last.
	var results: Array = summon_receipt.get("results", [])
	var rows: Array = []
	for rarity in GAME_STATE.RARITY_ORDER:
		var members: Array = []
		for idx in seq:
			var unit: Dictionary = game.unit_by_id(str(results[int(idx)].get("id", "")))
			if str(unit.get("rarity", "common")) == rarity:
				members.append(int(idx))
		if not members.is_empty():
			rows.append({"rarity": rarity, "members": members})
	return rows


func _draw_summon_rarity_vfx(rarity: String, center: Vector2, age: float, seed: float) -> void:
	# Rarity-specific reveal theatrics, drawn while the card settles.
	# Reduced motion and settled cards skip them entirely.
	if game.reduced_motion or age >= 1.2:
		return
	var flare: Texture2D = FX_FLARE.get(rarity, null)
	match rarity:
		"common":
			if age < 0.3:
				for k in range(3):
					var a := TAU * (float(k) / 3.0 + seed * 0.37)
					var p := center + Vector2(cos(a), sin(a)) * (30.0 + age * 140.0)
					draw_circle(p, 4.0, Color(1, 1, 1, 0.8 * (1.0 - age / 0.3)))
		"uncommon":
			if flare != null:
				var s := 170.0 + age * 160.0
				draw_texture_rect(flare, Rect2(center.x - s * 0.5, center.y - s * 0.5, s, s), false,
						Color(1, 1, 1, 0.85 * (1.0 - age / 0.9)))
		"rare":
			if age < 0.9:
				draw_texture_rect(FX_BEAM, Rect2(center.x - 46.0, center.y - 208.0, 92.0, 260.0), true,
						Color(RARITY_COLORS["rare"], 0.8 * (1.0 - age / 0.9)))
			if flare != null:
				var s := 200.0 + age * 180.0
				draw_texture_rect(flare, Rect2(center.x - s * 0.5, center.y - s * 0.5, s, s), false,
						Color(1, 1, 1, 0.9 * (1.0 - age / 0.9)))
		"epic":
			if age < 0.7:
				var burst := 150.0 + age * 460.0
				draw_texture_rect(FX_SHOCKWAVE, Rect2(center.x - burst * 0.5, center.y - burst * 0.5, burst, burst), false,
						Color(RARITY_COLORS["epic"], 0.8 * (1.0 - age / 0.7)))
			if flare != null:
				var s := 240.0 + age * 220.0
				draw_texture_rect(flare, Rect2(center.x - s * 0.5, center.y - s * 0.5, s, s), false,
						Color(1, 1, 1, 0.95 * (1.0 - age / 1.0)))
		"legendary":
			# The cinematic: full-room gold, a towering beam, twin rings.
			var veil := 0.30 * (1.0 - clampf(age / 1.2, 0.0, 1.0))
			draw_rect(Rect2(130, 0, 1920, 1080), Color(1.0, 0.85, 0.5, veil))
			if age < 1.1:
				draw_texture_rect(WORLD_LIGHT, Rect2(center.x - 420.0, center.y - 320.0, 840.0, 640.0), true,
						Color(1.0, 0.88, 0.6, 0.75 * (1.0 - age / 1.1)))
				draw_texture_rect(FX_BEAM, Rect2(center.x - 70.0, center.y - 300.0, 140.0, 380.0), true,
						Color(RARITY_COLORS["legendary"], 0.9 * (1.0 - age / 1.1)))
				var burst := 220.0 + age * 640.0
				draw_texture_rect(FX_SHOCKWAVE, Rect2(center.x - burst * 0.5, center.y - burst * 0.5, burst, burst), false,
						Color(1.0, 0.9, 0.6, 0.85 * (1.0 - age / 1.1)))
			if flare != null:
				var s := 320.0 + age * 300.0
				draw_texture_rect(flare, Rect2(center.x - s * 0.5, center.y - s * 0.5, s, s), false,
						Color(1, 1, 1, clampf(1.1 - age * 0.7, 0.0, 1.0)))


func _draw_summon_banner_tab(banner: Dictionary, rect: Rect2) -> void:
	# Compact, reference-style tier tab with live featured tier, pity and price.
	var bid := str(banner.get("id", "verdant"))
	var tint := Color(str(banner.get("tint", "a9b9c5")))
	var chosen := summon_banner == bid
	var hovered := _hovered(rect)
	var pity_now := int(game.banner_pity.get(bid, 0))
	var pity_cap := int(banner.get("pity", 20))
	draw_rect(rect, Color("0d1a20", 0.96))
	_nine_slice(TEX_GILT if chosen else TEX_PANEL, rect, 18.0,
			Color(1, 1, 1, 0.9 if chosen else 0.72))
	if chosen or hovered:
		draw_rect(rect.grow(-7.0), Color(tint, 0.06 if chosen else 0.035))
	if (chosen or hovered) and TEX_GLOW_TEAL != null:
		draw_texture_rect(TEX_GLOW_TEAL, rect.grow(12), false, Color(tint, 0.16 if chosen else 0.10))
	draw_rect(rect, Color(tint, 0.92 if chosen else (0.7 if hovered else 0.32)), false, 2.0 if chosen else 1.0)
	var emblem := Vector2(rect.position.x + 48.0, rect.get_center().y)
	draw_circle(emblem, 34.0, Color(tint, 0.16 if chosen else 0.09))
	draw_arc(emblem, 32.0, 0.0, TAU, 48, Color(tint, 0.8), 2.0, true)
	draw_arc(emblem, 25.0, PI * 0.15, PI * 1.85, 48, Color(GOLD, 0.55), 1.2, true)
	var sigil: Texture2D = SUMMON_SIGILS.get(bid, SUMMON_SIGILS["verdant"])
	draw_texture_rect(sigil, Rect2(emblem - Vector2.ONE * 25.0, Vector2.ONE * 50.0), false,
			Color(1, 1, 1, 1.0 if chosen or hovered else 0.8))
	var text_x := rect.position.x + 94.0
	_text(SERIF_BOLD, str(banner.get("name", "")), Rect2(text_x, rect.position.y + 9.0, 294.0, 20.0),
			15, tint if chosen else INK)
	_text(SANS, "FEATURED %s  ·  GUARANTEED %s" % [
			str(banner.get("featured", "")).to_upper(), str(banner.get("guarantee", "")).to_upper()],
			Rect2(text_x, rect.position.y + 32.0, 294.0, 14.0), 9, MUTED)
	_text(SANS, "PITY %d / %d" % [pity_now, pity_cap], Rect2(text_x, rect.position.y + 52.0, 140.0, 14.0),
			9, tint if chosen else MUTED)
	_text(SANS, "%d TOK / PULL" % int(banner.get("cost", 10)),
			Rect2(text_x + 142.0, rect.position.y + 52.0, 152.0, 14.0), 9, GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	var pity_bar := Rect2(text_x, rect.position.y + 73.0, 294.0, 5.0)
	draw_rect(pity_bar, Color(0.015, 0.025, 0.035, 0.9))
	var ratio := clampf(float(pity_now) / float(maxi(1, pity_cap)), 0.0, 1.0)
	if ratio > 0.0:
		draw_rect(Rect2(pity_bar.position, Vector2(pity_bar.size.x * ratio, pity_bar.size.y)), tint)
	draw_rect(pity_bar, Color(tint, 0.45), false, 1.0)


func _summon_featured_preview_units(selected: Dictionary) -> Array:
	var featured_rank := GAME_STATE.RARITY_ORDER.find(str(selected.get("featured", "common")))
	featured_rank = maxi(0, featured_rank)
	var roster: Array = game.all_units()
	var previews: Array = []
	for rank in range(featured_rank, GAME_STATE.RARITY_ORDER.size()):
		var rarity := str(GAME_STATE.RARITY_ORDER[rank])
		for unit in roster:
			if str(unit.get("rarity", "common")) == rarity:
				previews.append(unit)
				if previews.size() >= 2:
					return previews
	return previews


func _draw_summon_preview_card(unit: Dictionary, rect: Rect2) -> void:
	var rarity := str(unit.get("rarity", "common"))
	var glow: Color = RARITY_COLORS.get(rarity, RARITY_COLORS["common"])
	var frame_key := "unit-" + rarity
	var frame: Texture2D = CARD_FRAMES.get(frame_key, UNIT_FRAME)
	if TEX_GLOW_TEAL != null:
		draw_texture_rect(TEX_GLOW_TEAL, rect.grow(14.0), false, Color(glow, 0.14))
	draw_rect(rect, Color("0b161c", 0.97))
	var aperture := _card_frame_aperture(rect, frame_key, rect.size.y * 0.70)
	draw_rect(aperture, Color("17282d"))
	_draw_art_cover(_unit_portrait(str(unit.get("id", ""))), aperture)
	var caption := Rect2(rect.position.x + 5.0,
			rect.position.y + rect.size.y * 0.69, rect.size.x - 10.0,
			rect.size.y * 0.27)
	draw_rect(caption, Color("07141b", 0.90))
	_text_fit(SERIF_BOLD, str(unit.get("name", "")),
			_summon_preview_name_rect(rect), 13, 9, INK, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "%s  ·  %d STR" % [rarity.to_upper(), int(game.modified_card(unit).get("strength", 0))],
			Rect2(rect.position.x + 7.0, rect.end.y - 27.0, rect.size.x - 14.0, 14.0),
			9, glow, HORIZONTAL_ALIGNMENT_CENTER)
	draw_texture_rect(frame, rect, false)
	_draw_frame_beam(rect, glow, _rarity_tier(rarity))


func _draw_summon_pity_dial(selected: Dictionary) -> void:
	var center := Vector2(1050.0, 754.0)
	var radius := 78.0
	var tint := Color(str(selected.get("tint", "78ce9b")))
	var pity_now := int(game.banner_pity.get(summon_banner, 0))
	var pity_cap := int(selected.get("pity", 20))
	var ratio := clampf(float(pity_now) / float(maxi(1, pity_cap)), 0.0, 1.0)
	draw_circle(center, radius, Color("09141b", 0.94))
	draw_circle(center, radius - 8.0, Color("15242b", 0.98))
	draw_arc(center, radius - 4.0, 0.0, TAU, 80, Color(GOLD, 0.48), 2.0, true)
	if ratio > 0.0:
		draw_arc(center, radius - 4.0, -PI * 0.5, -PI * 0.5 + TAU * ratio, 80, tint, 5.0, true)
	for tick in range(16):
		var angle := TAU * float(tick) / 16.0 - PI * 0.5
		var inner := center + Vector2(cos(angle), sin(angle)) * (radius - 15.0)
		var outer := center + Vector2(cos(angle), sin(angle)) * (radius - 10.0)
		draw_line(inner, outer, Color(tint, 0.58 if float(tick) / 16.0 <= ratio else 0.18), 1.0)
	_text(SANS, "PITY GUARANTEE", Rect2(center.x - 88.0, center.y - 38.0, 176.0, 14.0),
			9, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SERIF_BOLD, "%d / %d" % [pity_now, pity_cap], Rect2(center.x - 84.0, center.y - 20.0, 168.0, 28.0),
			21, tint, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "GUARANTEED %s" % str(selected.get("guarantee", "rare")).to_upper(),
			Rect2(center.x - 92.0, center.y + 9.0, 184.0, 12.0), 8, INK, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "%d PULLS REMAIN" % maxi(0, pity_cap - pity_now),
			Rect2(center.x - 92.0, center.y + 23.0, 184.0, 12.0), 8, MUTED, HORIZONTAL_ALIGNMENT_CENTER)


func _summon_banner_rect(i: int) -> Rect2:
	# Four stacked tabs match the reference's left-side rarity rail. The visible
	# hit geometry is still derived from the same selected banner index.
	return _summon_reference_rect(Rect2(156.0, 147.0 + float(i) * 104.0, 344.0, 83.0))


func _summon_idle_focus_count() -> int:
	return GAME_STATE.SUMMON_BANNERS.size() + 3


func _summon_idle_focus_rect(focus_index: int) -> Rect2:
	var banner_count := GAME_STATE.SUMMON_BANNERS.size()
	if focus_index >= 0 and focus_index < banner_count:
		return _summon_banner_rect(focus_index)
	match focus_index - banner_count:
		0:
			return _summon_pull_rect(1)
		1:
			return _summon_pull_rect(10)
		2:
			return SUMMON_POOL_OPEN_RECT
	return Rect2()


func _summon_selected_banner_index() -> int:
	for index in range(GAME_STATE.SUMMON_BANNERS.size()):
		if str(GAME_STATE.SUMMON_BANNERS[index].get("id", "")) == summon_banner:
			return index
	return 0


func _summon_idle_focus_begin() -> void:
	shell_keyboard_focus = false
	shell_focus_return_valid = false
	summon_idle_keyboard_focus = true
	summon_idle_focus_index = _summon_selected_banner_index()


func _summon_idle_focus_move(direction: int) -> void:
	summon_idle_focus_index = posmod(
			summon_idle_focus_index + direction, _summon_idle_focus_count())


func _summon_idle_focus_activate() -> void:
	var banner_count := GAME_STATE.SUMMON_BANNERS.size()
	if summon_idle_focus_index < banner_count:
		_desktop_summon_click(_summon_banner_rect(summon_idle_focus_index).get_center(), true)
	elif summon_idle_focus_index == banner_count:
		_desktop_summon_click(_summon_pull_rect(1).get_center(), true)
	elif summon_idle_focus_index == banner_count + 1:
		_desktop_summon_click(_summon_pull_rect(10).get_center(), true)
	else:
		_desktop_summon_click(SUMMON_POOL_OPEN_RECT.get_center(), true)
	if summon_pool_open or summon_phase != "idle":
		summon_idle_keyboard_focus = false


func _summon_idle_keyboard_hint_copy() -> String:
	if summon_idle_keyboard_focus:
		return "D-PAD / ARROWS / TAB MOVE  ·  A / ENTER SELECT  ·  X / F EXIT"
	return "F / X: FOCUS RITE  ·  TAB / D-PAD TO NAVIGATE"


func _draw_summon_ritual() -> void:
	# Do not composite a stale tier's surface while the selected world plate is
	# still loading. Once ready, the shader re-samples only that plate's own crop.
	if summon_viewport == null or summon_world_background == null:
		return
	draw_texture_rect(summon_viewport.get_texture(), _summon_aperture_rect(), false)


func _draw_summon_backdrop(texture: Texture2D) -> void:
	# Keep the art's 16:9 composition centered on the existing Summon content
	# origin (the page itself uses PAGE_CENTER_OFFSET). Slow parallax is parked
	# when reduced motion is enabled; the original layout and hit geometry stay put.
	var t := _ambience_time()
	var drift := Vector2(sin(t * 0.11) * 8.0, cos(t * 0.07) * 5.0)
	var pan := bg_pan * 0.7
	if game.reduced_motion:
		drift = Vector2.ZERO
	summon_world_backdrop_rect = Rect2(
			SUMMON_WORLD_BACKDROP_BASE.position + drift + Vector2(pan, 0.0),
			SUMMON_WORLD_BACKDROP_BASE.size
	)
	_sync_summon_world_texture()
	draw_texture_rect(texture, summon_world_backdrop_rect, false)
	# A restrained veil keeps the existing header, pity dial, and actions legible
	# without flattening the stronger color/value steps of the approved plates.
	draw_rect(Rect2(pan, -16.0, 2050.0, 1112.0), Color(0.015, 0.025, 0.035, 0.49))
	_draw_mist_bands(548.0, 0.055)


func _sync_summon_world_texture() -> void:
	# Only hand the shader a source texture after the selected rarity plate is
	# ready. The drawing path then suppresses the aperture while this is null.
	var background_path := str(_summon_world_profile(summon_banner).get("path", ""))
	var loaded_background := _async_texture_cache.get(background_path) as Texture2D
	if loaded_background == summon_world_background:
		return
	summon_world_background = loaded_background
	if summon_portal_surface_material != null and loaded_background != null:
		summon_portal_surface_material.set_shader_parameter("world_texture", loaded_background)
	if summon_viewport != null and modal == "summon" and game.reduced_motion:
		_set_viewport_update(summon_viewport, true, false, true)


func _summon_world_source_to_page(source_point: Vector2) -> Vector2:
	var normalized := Vector2(
		source_point.x / SUMMON_WORLD_SOURCE_SIZE.x,
		source_point.y / SUMMON_WORLD_SOURCE_SIZE.y
	)
	return summon_world_backdrop_rect.position + normalized * summon_world_backdrop_rect.size


func _summon_world_size_to_page(source_size: Vector2) -> Vector2:
	return Vector2(
		source_size.x * summon_world_backdrop_rect.size.x / SUMMON_WORLD_SOURCE_SIZE.x,
		source_size.y * summon_world_backdrop_rect.size.y / SUMMON_WORLD_SOURCE_SIZE.y
	)


func _summon_aperture_rect() -> Rect2:
	var world_profile := _summon_world_profile(summon_banner)
	var source_center: Vector2 = world_profile.get("aperture_center", Vector2(689.0, 410.0))
	var source_size: Vector2 = world_profile.get("aperture_size", Vector2(180.0, 312.0))
	var page_size := _summon_world_size_to_page(source_size)
	var page_center := _summon_world_source_to_page(source_center)
	return Rect2(page_center - page_size * 0.5, page_size)


func _summon_portal_page_center() -> Vector2:
	return _summon_aperture_rect().get_center()


func _draw_summon_light_spill() -> void:
	# Three low-cost layers make the portal's light travel into the chamber:
	# a breathing spill, a soft shaft, then slow highlights on the painted floor.
	var world_profile := _summon_world_profile(summon_banner)
	var portal_profile := _summon_portal_profile()
	var accent := Color(str(portal_profile.get("accent", "78ce9b")))
	var secondary := Color(str(portal_profile.get("secondary", "66c9e8")))
	var t := _ambience_time()
	var pulse := 0.5 + 0.5 * sin(t * 1.14 + 0.7)
	var aperture := _summon_aperture_rect()
	var portal_center := aperture.get_center()
	var reflection_center: Vector2 = _summon_world_source_to_page(
		world_profile.get("reflection_center", Vector2(689.0, 613.0))
	)
	var reflection_size := _summon_world_size_to_page(
		world_profile.get("reflection_size", Vector2(390.0, 82.0))
	)
	var halo_size := aperture.size * 1.55
	draw_texture_rect(
		WORLD_LIGHT,
		Rect2(portal_center - halo_size * 0.5, halo_size),
		false,
		Color(accent, 0.035 + pulse * 0.022)
	)
	var beam_top := portal_center.y + aperture.size.y * 0.28
	var beam_height := maxf(32.0, reflection_center.y - beam_top)
	var beam_size := Vector2(maxf(62.0, aperture.size.x * 0.34), beam_height)
	var beam_center := Vector2(portal_center.x + sin(t * 0.27) * 9.0, beam_top + beam_height * 0.5)
	draw_texture_rect(
		LIGHT_SHAFT,
		Rect2(beam_center - beam_size * 0.5, beam_size),
		false,
		Color(accent, 0.045 + pulse * 0.035)
	)
	var floor_center := reflection_center + Vector2(sin(t * 0.32) * 12.0, 0.0)
	draw_texture_rect(
		WORLD_LIGHT,
		Rect2(floor_center - reflection_size * 0.5, reflection_size),
		false,
		Color(accent, 0.14 + pulse * 0.07)
	)
	for i in range(4):
		var phase := t * (0.42 + float(i) * 0.035) + float(i) * 1.71
		var travel := reflection_size.x * 0.31
		var streak_center := floor_center + Vector2(
				sin(phase) * travel,
				sin(phase * 0.73 + 0.6) * reflection_size.y * 0.19
		)
		var streak_width := 42.0 + 34.0 * (0.5 + 0.5 * sin(phase * 1.2))
		var streak_size := Vector2(streak_width, maxf(7.0, reflection_size.y * 0.09))
		draw_texture_rect(
			WORLD_LIGHT,
			Rect2(streak_center - streak_size * 0.5, streak_size),
			false,
			Color(secondary, 0.10 + pulse * 0.09)
		)


func _draw_chamber_motes() -> void:
	# Slow, sparse foreground motes give each painted world depth without
	# becoming UI noise. Their paths stop entirely under reduced motion.
	var profile := _summon_portal_profile()
	var count := int(profile.get("ambient_count", 14))
	var motif := str(profile.get("motif", "leaf"))
	var tint := Color(str(profile.get("accent", "78ce9b")))
	var secondary := Color(str(profile.get("secondary", "66c9e8")))
	var texture: Texture2D = FX_SPARK if motif == "crystal" or motif == "prism" else FX_RUNE_MOTE
	var t := _ambience_time()
	var drift_speed := 16.0 + float(profile.get("mote_speed", 0.45)) * 12.0
	for i in range(count):
		var seed := float(i)
		var spread := 1700.0 / float(maxi(1, count))
		var x := 245.0 + seed * spread + sin(t * 0.34 + seed * 1.7) * (22.0 + float(i % 3) * 5.0)
		var y := 940.0 - fposmod(t * drift_speed + seed * 97.0, 880.0)
		var alpha := 0.08 + 0.14 * (0.5 + 0.5 * sin(t * 1.25 + seed * 2.1))
		if game.reduced_motion:
			x = 245.0 + seed * spread
			y = 360.0 + float(i % 8) * 74.0
			alpha = 0.12
		var mote_tint := tint if i % 3 != 0 else secondary
		if summon_banner == "rainbow":
			var spectrum: Array = [Color("ff8178"), Color("ffcc68"), Color("8be6b1"), Color("80cfff"), Color("c79aff")]
			mote_tint = spectrum[i % spectrum.size()]
		var mote_size := 10.0 + float(i % 3) * 3.0
		var mote_height := mote_size * (1.25 if texture == FX_SPARK else 1.55)
		draw_texture_rect(texture, Rect2(x, y, mote_size, mote_height), false, Color(mote_tint, alpha))

func _summon_reveal_action_rect() -> Rect2:
	var results: Array = summon_receipt.get("results", [])
	return SUMMON_REVEAL_SKIP_RECT if summon_reveal_i < results.size() else SUMMON_REVEAL_CLOSE_RECT


func _draw_summon_overlay() -> void:
	# Leave the compact reference header readable; dim only the ritual room and
	# its controls beneath it so the committed card owns the reveal.
	draw_rect(Rect2(130, 124, 1920, 818), Color(0.005, 0.01, 0.015, 0.73))
	# Portal burst: shockwave ring and gold bloom from the integrated aperture.
	if summon_shock_t < SUMMON_SHOCK_TIME:
		var sp := summon_shock_t / SUMMON_SHOCK_TIME
		var portal_center := _summon_portal_page_center()
		var ring := 260.0 + sp * 1500.0
		draw_texture_rect(FX_SHOCKWAVE, Rect2(portal_center - Vector2.ONE * ring * 0.5, Vector2.ONE * ring), false, Color(1.0, 0.94, 0.78, 0.85 * (1.0 - sp)))
		draw_texture_rect(WORLD_LIGHT, Rect2(portal_center - Vector2(420.0, 320.0), Vector2(840.0, 640.0)), true, Color(1.0, 0.88, 0.6, 0.5 * (1.0 - sp)))
	_text(SERIF_BOLD, "THE RITE IS COMMITTED", Rect2(590, 150, 1000, 40), 26, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_text_fit(SANS, _summon_reveal_caption(), Rect2(590, 196, 1000, 22),
			12, 10, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_text_fit(SANS, _summon_reveal_status(), SUMMON_REVEAL_STATUS_RECT,
			12, 10, Color("a8d5c7"), HORIZONTAL_ALIGNMENT_CENTER)
	var results: Array = summon_receipt.get("results", [])
	# Arranged per rarity: common rows first, the legend waits at the
	# bottom; face-down backs hold their slots until their moment.
	var seq: Array = _reveal_sequence()
	var reveal_pos: Dictionary = {}
	for k in range(seq.size()):
		reveal_pos[int(seq[k])] = k
	var rows: Array = _summon_reveal_rows(seq)
	var avail_top := 278.0
	var avail_h := 548.0
	var row_h := avail_h / float(maxi(1, rows.size()))
	var card_h := minf(390.0, row_h - 34.0)
	var card_w := card_h * 0.724
	for r in range(rows.size()):
		var rarity: String = str(rows[r]["rarity"])
		var members: Array = rows[r]["members"]
		var glow: Color = RARITY_COLORS.get(rarity, TEAL)
		var row_y := avail_top + float(r) * row_h
		var total_w := float(members.size()) * card_w + float(maxi(0, members.size() - 1)) * 10.0
		var start_x := 1070.0 - total_w * 0.5
		_text(SANS, "%s  x%d" % [rarity.to_upper(), members.size()],
				Rect2(start_x, row_y, total_w, 16), 11, glow, HORIZONTAL_ALIGNMENT_CENTER)
		for m in range(members.size()):
			var idx: int = int(members[m])
			var slot := Rect2(start_x + float(m) * (card_w + 10.0), row_y + 20.0, card_w, card_h)
			var pos := int(reveal_pos.get(idx, 0))
			if pos >= summon_reveal_i:
				draw_texture_rect(CARD_BACK, slot, false)
				continue
			var age := 99.0
			if summon_arrivals.has(idx):
				age = float(summon_arrivals[idx])
			var fly := clampf(age / SUMMON_FLY_TIME, 0.0, 1.0)
			var eased := 1.0 - pow(1.0 - fly, 3.0)
			var center := _summon_portal_page_center().lerp(slot.get_center(), eased)
			var card_scale := 0.35 + 0.65 * eased
			var tilt := (1.0 - eased) * 0.7
			_draw_summon_rarity_vfx(rarity, center, age, float(idx))
			# Content is laid out for 168x232; shrink the whole card into
			# squeezed slots (row_h - 34) so text never spills past the frame.
			var fit := minf(slot.size.x / 168.0, slot.size.y / 232.0)
			draw_set_transform(PAGE_CENTER_OFFSET + center, tilt, Vector2.ONE * card_scale * fit)
			_draw_summon_result(Rect2(-84.0, -116.0, 168.0, 232.0), results[idx])
			draw_set_transform(PAGE_CENTER_OFFSET)
	var results_complete := summon_reveal_i >= results.size()
	if results_complete:
		_draw_button(SUMMON_REVEAL_CLOSE_RECT, "CLOSE", true)
	else:
		_draw_button(SUMMON_REVEAL_SKIP_RECT, "SKIP REVEAL", false)
	if summon_results_keyboard_focus:
		draw_rect(_summon_reveal_action_rect().grow(4.0), Color(TEAL, 0.96), false, 1.5)
	var results_keyboard_hint := "TAB / ENTER  ·  ESC CLOSES" if results_complete else "TAB / ENTER  ·  ESC FAST-FORWARDS"
	_text(SANS, results_keyboard_hint, SUMMON_RESULTS_KEYBOARD_HINT_RECT,
			9, MUTED, HORIZONTAL_ALIGNMENT_CENTER)

func _draw_summon_result(rect: Rect2, entry: Dictionary) -> void:
	var unit := game.unit_by_id(str(entry.get("id", "")))
	if unit.is_empty():
		return
	var rarity := str(unit.get("rarity", "common"))
	var glow: Color = RARITY_COLORS.get(rarity, RARITY_COLORS["common"])
	# Keep the rarity halo tight: reveal cards can scale above their 168x232
	# layout, so a large fixed grow would become a thick neon rectangle.
	for i in range(3, 0, -1):
		draw_rect(rect.grow(float(i) * 2.0), Color(glow, 0.06 * float(i)))
	draw_rect(rect, Color("15262c"))
	var frame_key := "unit-" + rarity
	var frame: Texture2D = CARD_FRAMES.get(frame_key, UNIT_FRAME)
	var portrait := _card_frame_aperture(rect, frame_key, 100.0)
	draw_rect(portrait, Color("17282d"))
	_draw_art_cover(_unit_portrait(str(entry.get("id", ""))), portrait)
	draw_texture_rect(frame, rect, false)
	_draw_frame_beam(rect, glow, _rarity_tier(rarity))
	_text(SERIF_BOLD, unit["name"], Rect2(rect.position.x + 6, rect.position.y + 148, 156, 20), 13, INK, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, rarity.to_upper(), Rect2(rect.position.x + 6, rect.position.y + 172, 156, 16), 10, glow, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SERIF_BOLD, str(unit["strength"]), Rect2(rect.position.x + 6, rect.position.y + 190, 156, 24), 17, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	var dupe := bool(entry.get("dupe", false))
	var tag := ("DUPLICATE  +%d" % GAME_STATE.SUMMON_DUPE_REFUND) if dupe else "NEW UNIT"
	_text(SANS, tag, Rect2(rect.position.x + 6, rect.position.y + 214, 156, 14), 9, MUTED if dupe else TEAL, HORIZONTAL_ALIGNMENT_CENTER)

func _desktop_summon_click(pos: Vector2, keyboard_activation: bool = false) -> void:
	if summon_phase == "reveal":
		if not keyboard_activation:
			summon_results_keyboard_focus = false
		var results: Array = summon_receipt.get("results", [])
		if summon_reveal_i < results.size():
			if SUMMON_REVEAL_SKIP_RECT.has_point(pos):
				summon_reveal_i = results.size()
				for i in range(results.size()):
					summon_arrivals[i] = 99.0
				if keyboard_activation:
					summon_results_keyboard_focus = true
			return
		if SUMMON_REVEAL_CLOSE_RECT.has_point(pos):
			summon_phase = "idle"
			summon_results_keyboard_focus = false
			summon_phase_t = 0.0
			summon_receipt = {}
			summon_reveal_i = 0
			summon_arrivals = {}
			summon_shock_t = SUMMON_SHOCK_TIME
			notice = ""
		return
	if summon_pool_open:
		if not keyboard_activation:
			summon_pool_keyboard_focus = false
		if SUMMON_POOL_CLOSE_RECT.has_point(pos) or not SUMMON_POOL_WINDOW.has_point(pos):
			summon_pool_open = false
			summon_pool_keyboard_focus = false
		return
	if summon_phase != "idle":
		return
	for i in range(GAME_STATE.SUMMON_BANNERS.size()):
		if _summon_banner_rect(i).has_point(pos):
			var chosen_banner: Dictionary = GAME_STATE.SUMMON_BANNERS[i]
			summon_banner = str(chosen_banner["id"])
			notice = ""
			_fx_page_ping(_summon_banner_rect(i).get_center(), Color(str(chosen_banner["tint"])), 124.0)
			return
	if SUMMON_POOL_OPEN_RECT.has_point(pos):
		summon_pool_open = true
		summon_pool_keyboard_focus = false
		return
	if _summon_pull_rect(1).has_point(pos):
		_start_summon(1)
		return
	if _summon_pull_rect(10).has_point(pos):
		_start_summon(10)
		return

# --- Market -------------------------------------------------------------------

func _shop_tab_rect(i: int) -> Rect2:
	return Rect2(338.0, 354.0 + float(i) * 72.0, 154.0, 54.0)


func _draw_market_tab(rect: Rect2, label: String, active: bool) -> void:
	var hovered := _hovered(rect)
	var fill := Color("14222b")
	var border := Color("71838a", 0.52)
	var text_color := Color("b9c6c9")
	if active:
		fill = Color("36bfc1")
		border = Color("8ce4df", 0.92)
		text_color = Color("071a20")
	if hovered:
		fill = fill.lightened(0.10)
		border = Color(TEAL, 0.95)
		if not active:
			text_color = Color("ecf4ef")
	_draw_modern_surface(rect, fill, border, 10, 1)
	if active:
		draw_line(Vector2(rect.position.x + 12, rect.position.y + 2),
				Vector2(rect.end.x - 12, rect.position.y + 2), Color(1.0, 1.0, 1.0, 0.32), 1.0)
	_text_fit(SANS, label, Rect2(rect.position.x + 8, rect.position.y + 6,
			rect.size.x - 16, rect.size.y - 12), 15, 10, text_color, HORIZONTAL_ALIGNMENT_CENTER)


func _market_slot_rect(i: int) -> Rect2:
	return Rect2(536.0, 378.0 + float(i) * 156.0, 568.0, 144.0)


func _market_detail_buy_rect() -> Rect2:
	return Rect2(
		MARKET_DETAIL_PANEL.position + Vector2(28.0, 492.0),
		Vector2(MARKET_DETAIL_PANEL.size.x - 56.0, 50.0)
	)


func _market_selected_slot(sale: Array) -> int:
	if sale.is_empty():
		return -1
	for index in range(sale.size()):
		if str(sale[index].get("id", "")) == shop_selected_relic_id:
			return index
	return 0


func _market_select_page_first() -> void:
	var sale := _shop_page_items()
	shop_selected_relic_id = str(sale[0].get("id", "")) if not sale.is_empty() else ""


func _market_pack_rect(i: int) -> Rect2:
	return Rect2(536.0 + float(i) * 425.0, 368.0, 400.0, 320.0)


func _market_store_rect() -> Rect2:
	return Rect2(1386.0, 368.0, 484.0, 320.0)


func _market_offer_state(item: Dictionary) -> String:
	if game.artifacts_owned.has(str(item.get("id", ""))):
		return "owned"
	if game.save_blocked:
		return "saving_disabled"
	if game.coins < int(item.get("price", 0)):
		return "need_coins"
	return "buy"


func _draw_market_balance() -> void:
	var rect := MARKET_BALANCE_RECT
	_draw_modern_surface(rect, Color("0c1923", 0.94), Color("81949d", 0.48), 18, 1)
	draw_texture_rect(ICONS["summon"], Rect2(rect.position + Vector2(14, 10), Vector2(20, 20)), false, Color("8bdcdb"))
	_text_fit(SANS, "%d TOKENS" % game.tokens,
			Rect2(rect.position.x + 42, rect.position.y + 8, 170, 24), 14, 10,
			Color("bcebea"))
	draw_line(Vector2(rect.position.x + 236, rect.position.y + 9),
			Vector2(rect.position.x + 236, rect.end.y - 9), Color("86959a", 0.46), 1.0)
	draw_texture_rect(ICONS["gold"], Rect2(rect.position + Vector2(254, 10), Vector2(20, 20)), false)
	_text_fit(SANS, "%d COINS" % game.coins,
			Rect2(rect.position.x + 282, rect.position.y + 8, 180, 24), 14, 10,
			Color("ead6aa"))


func _draw_market_offer_action(rect: Rect2, label: String, state: String) -> void:
	var fill := Color("16232b")
	var border := Color("667881", 0.62)
	var label_color := Color("c3ced0")
	match state:
		"buy":
			fill = Color("123a3e")
			border = Color(TEAL, 0.84)
			label_color = Color("ddf5ed")
		"need_coins":
			fill = Color("30271e")
			border = Color("bf935b", 0.76)
			label_color = Color("e6c898")
		"owned":
			fill = Color("14291f")
			border = Color("69b986", 0.62)
			label_color = Color("b2dfbb")
		"saving_disabled":
			fill = Color("171d22")
			border = Color("667078", 0.48)
			label_color = Color("9aa5a8")
	var hovered := _hovered(rect)
	var pressed: bool = hovered and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	if hovered:
		fill = fill.lightened(0.12)
		border = Color(TEAL, 0.92) if state == "buy" else border.lightened(0.18)
		label_color = Color("f5f5ed")
	if pressed:
		fill = fill.darkened(0.12)
		label_color = Color("d7e1df")
	var button_rect := rect
	if pressed:
		button_rect.position.y += 1.0
	var radius := int(clampf(minf(rect.size.y * 0.30, rect.size.x * 0.12), 4.0, 12.0))
	_draw_modern_surface(button_rect, fill, border, radius, 1)
	if state == "buy" and rect.size.x > 80.0 and rect.size.y > 30.0:
		draw_line(Vector2(button_rect.position.x + float(radius), button_rect.position.y + 1.0),
				Vector2(button_rect.end.x - float(radius), button_rect.position.y + 1.0),
				Color(TEAL, 0.28 if not hovered else 0.5), 1.0)
	_draw_button_label(rect, label, label_color, 14, 9)


func _coin_shortfall_label(amount: int) -> String:
	var shortfall := maxi(0, amount)
	var coin_noun := "COIN" if shortfall == 1 else "COINS"
	return "NEED %d MORE %s" % [shortfall, coin_noun]


func _market_offer_label(state: String) -> String:
	match state:
		"saving_disabled":
			return "SAVING DISABLED"
		"owned":
			return "OWNED"
		"buy":
			return "BUY"
		_:
			return "NEED COINS"


func _market_detail_offer_label(item: Dictionary, state: String) -> String:
	match state:
		"saving_disabled":
			return "SAVING DISABLED"
		"owned":
			return "IN COLLECTION"
		"buy":
			return "BUY FOR %d COINS" % int(item.get("price", 0))
		_:
			return _coin_shortfall_label(int(item.get("price", 0)) - game.coins)


func _market_pack_state(pack: Dictionary) -> String:
	if game.save_blocked:
		return "saving_disabled"
	return "buy" if game.coins >= int(pack.get("price", 0)) else "need_coins"


func _market_pack_label(pack: Dictionary, state: String) -> String:
	match state:
		"buy":
			return "BUY TOKENS"
		"saving_disabled":
			return "SAVING DISABLED"
		_:
			return _coin_shortfall_label(int(pack.get("price", 0)) - game.coins)


func _store_daily_state() -> String:
	if game.save_blocked:
		return "saving_disabled"
	return "claim" if game.can_claim_daily() else "claimed"


func _store_weekly_state() -> String:
	if game.save_blocked:
		return "saving_disabled"
	if not game.can_claim_weekly():
		return "claimed"
	if game.coins < int(GAME_STATE.WEEKLY_GRANT["price"]):
		return "need_coins"
	if not game.has_unowned_market_relic():
		return "all_relics_owned"
	return "buy"


func _store_weekly_label(state: String) -> String:
	match state:
		"saving_disabled":
			return "SAVING DISABLED"
		"claimed":
			return "CLAIMED THIS WEEK"
		"need_coins":
			return _coin_shortfall_label(int(GAME_STATE.WEEKLY_GRANT["price"]) - game.coins)
		"all_relics_owned":
			return "ALL RELICS OWNED"
		_:
			return "BUY  ·  %d COINS" % int(GAME_STATE.WEEKLY_GRANT["price"])


func _store_supply_state(pack: Dictionary) -> String:
	if game.save_blocked:
		return "saving_disabled"
	return "buy" if game.coins >= int(pack.get("price", 0)) else "need_coins"


func _store_supply_label(pack: Dictionary, state: String) -> String:
	match state:
		"saving_disabled":
			return "SAVING DISABLED"
		"need_coins":
			return _coin_shortfall_label(int(pack.get("price", 0)) - game.coins)
		_:
			return "BUY"


func _store_supply_row_rect(i: int) -> Rect2:
	return Rect2(
		STORE_SUPPLIES_RECT.position + Vector2(20, 54 + i * 76),
		Vector2(STORE_SUPPLIES_RECT.size.x - 40, 66)
	)


func _store_supply_buy_rect(i: int) -> Rect2:
	var row := _store_supply_row_rect(i)
	return Rect2(row.position + Vector2(row.size.x - 134, 12), Vector2(118, 42))


func _market_pack_buy(i: int) -> Rect2:
	var rect := _market_pack_rect(i)
	return Rect2(rect.position + Vector2(24.0, 256.0), Vector2(rect.size.x - 48.0, 48.0))


func _draw_desktop_shop() -> void:
	_draw_page_backdrop(_lazy_texture(MARKET_HALL_BG_PATH, WORLD_SETTLEMENT), false)
	_section_header("THE MARKET", "Relics and supplies", "Permanent relics, summon tokens, and the road Shop.")
	_draw_market_balance()
	_draw_modern_surface(MARKET_CONTENT_PANEL, Color("07121a", 0.82), Color("82949b", 0.38), 18, 1)
	_draw_modern_surface(MARKET_CATEGORY_PANEL, Color("0b1720", 0.96), Color("758991", 0.44), 14, 1)

	var tabs := ["RELICS", "TOKEN PACKS"]
	for tab_index in range(tabs.size()):
		var tab_active := (tab_index == 0 and shop_tab == "relics") \
				or (tab_index == 1 and shop_tab == "tokens")
		_draw_market_tab(_shop_tab_rect(tab_index), str(tabs[tab_index]), tab_active)

	if shop_tab == "tokens":
		_text(SANS, "TOKEN EXCHANGE", Rect2(338, 520, 154, 18), 10, Color("8bd7d9"),
				HORIZONTAL_ALIGNMENT_CENTER)
		_text_wrap(SANS, "Choose a coin pack or visit the daily and weekly Shop.",
				Rect2(338, 548, 154, 72), 10, MUTED, 4)
		_text(SANS, "%d TOKENS" % game.tokens,
				Rect2(338, 660, 154, 22), 12, Color("bcebea"), HORIZONTAL_ALIGNMENT_CENTER)
		_draw_market_crates()
		if notice != "":
			_text(SANS, notice, MARKET_TOKEN_NOTICE_RECT, 13, Color("e6ad94"), HORIZONTAL_ALIGNMENT_CENTER)
		return

	var sale := _shop_page_items()
	var all_sale := _shop_sale_items()
	var owned_count := 0
	for owned_check in all_sale:
		if game.artifacts_owned.has(str(owned_check.get("id", ""))):
			owned_count += 1
	var selected_slot := _market_selected_slot(sale)
	if selected_slot >= 0:
		shop_selected_relic_id = str(sale[selected_slot].get("id", ""))
	var page_total := maxi(1, ceili(float(all_sale.size()) / float(MARKET_PAGE_SIZE)))
	var rarity_counts := _shop_rarity_counts(all_sale)

	_draw_modern_surface(MARKET_CATALOG_PANEL, Color("0a151e", 0.91), Color("6e828a", 0.34), 14, 1)
	_draw_panel_heading(MARKET_CATALOG_PANEL, MARKET_CATALOG_TITLE, 17, HORIZONTAL_ALIGNMENT_LEFT, 16.0, 8.0, 36.0)
	_text_fit(SANS, "%d FOR SALE  ·  %d OWNED" % [all_sale.size(), owned_count],
			Rect2(MARKET_CATALOG_PANEL.position.x + 250.0, MARKET_CATALOG_PANEL.position.y + 13.0,
					MARKET_CATALOG_PANEL.size.x - 270.0, 20.0), 11, 9, MUTED,
				HORIZONTAL_ALIGNMENT_RIGHT)

	_text(SANS, MARKET_STOCK_TITLE, Rect2(338, 520, 154, 18), 10, Color("8bd7d9"),
			HORIZONTAL_ALIGNMENT_CENTER)
	_text_fit(SERIF_BOLD, "%d / %d OWNED" % [owned_count, all_sale.size()],
			Rect2(334, 546, 162, 24), 13, 10, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	draw_line(Vector2(338, 578), Vector2(492, 578), Color("92a5ab", 0.28), 1.0)
	for rarity_index in range(GAME_STATE.RARITY_ORDER.size()):
		var rarity := str(GAME_STATE.RARITY_ORDER[rarity_index])
		var rarity_color: Color = RARITY_COLORS.get(rarity, GOLD)
		var rarity_row := Rect2(338, 592 + float(rarity_index) * 34.0, 154, 24)
		_draw_modern_surface(rarity_row, Color("101d25", 0.74), Color(rarity_color, 0.18), 7, 1)
		_text_fit(SANS, rarity.to_upper(),
				Rect2(rarity_row.position.x + 8.0, rarity_row.position.y + 3.0, 104.0, 18.0), 9, 8, rarity_color)
		_text(SERIF_BOLD, str(rarity_counts.get(rarity, 0)),
				Rect2(rarity_row.end.x - 34.0, rarity_row.position.y + 3.0, 26.0, 18.0), 11, INK,
				HORIZONTAL_ALIGNMENT_RIGHT)
	_text_wrap(SANS, "Starter relics begin in your inventory; only priced offers appear here.",
			Rect2(338, 786, 154, 62), 10, MUTED, 3)

	for slot in range(sale.size()):
		var item: Dictionary = sale[slot]
		var item_id := str(item.get("id", ""))
		var rarity := str(item.get("rarity", "common"))
		var rarity_color: Color = RARITY_COLORS.get(rarity, GOLD)
		var owned: bool = game.artifacts_owned.has(item_id)
		var offer_state := _market_offer_state(item)
		var rect := _market_slot_rect(slot)
		var selected := slot == selected_slot
		var hovered := _hovered(rect)
		var card_border := Color(TEAL, 0.88) if selected else Color(rarity_color, 0.56 if hovered else 0.34)
		var card_fill := Color("11242c", 0.98) if selected else (Color("0b171d", 0.96) if not owned else Color("0c1918", 0.94))
		_draw_modern_surface(rect, card_fill, card_border, 12, 1)
		if selected:
			draw_rect(Rect2(rect.position.x + 1.0, rect.position.y + 14.0, 3.0, rect.size.y - 28.0), Color(TEAL, 0.92))
		var icon_rect := Rect2(rect.position + Vector2(12.0, 22.0), Vector2(100.0, 100.0))
		_draw_modern_surface(icon_rect, Color("071119", 0.86), Color(rarity_color, 0.40), 9, 1)
		if TEX_GLOW_GOLD != null:
			draw_texture_rect(TEX_GLOW_GOLD, icon_rect.grow(6.0), false, Color(rarity_color, 0.10))
		if slot < shop_showcases.size() and shop_showcases[slot] != null:
			draw_texture_rect((shop_showcases[slot]["view"] as SubViewport).get_texture(), icon_rect, false)
		else:
			draw_texture_rect(_relic_icon(item_id, ICONS["shop"]), icon_rect, false)
		var info_x := rect.position.x + 126.0
		var info_width := rect.size.x - 258.0
		_text_fit(SANS, rarity.to_upper(),
				Rect2(info_x, rect.position.y + 13.0, 150.0, 17.0), 10, 8, rarity_color)
		_text_fit(SANS, str(item.get("set", "")).replace("_", " ").to_upper(),
				Rect2(info_x + 152.0, rect.position.y + 13.0, info_width - 152.0, 17.0),
				9, 8, MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
		_text_fit(SERIF_BOLD, str(item.get("name", "Unknown")),
				Rect2(info_x, rect.position.y + 37.0, info_width, 27.0), 18, 13, INK)
		var bonus := ""
		if int(item.get("flat", 0)) > 0:
			bonus = "+%d STRENGTH" % int(item["flat"])
		elif int(item.get("percent", 0)) > 0:
			bonus = "+%d%% BASE STRENGTH" % int(item["percent"])
		else:
			bonus = game.artifact_effect_label(item)
		_text_fit(SANS, bonus, Rect2(info_x, rect.position.y + 68.0, info_width, 19.0), 12, 9, TEAL)
		_text_fit(SANS, "ABILITY  ·  " + str(item.get("ability", "")),
				Rect2(info_x, rect.position.y + 91.0, info_width, 18.0), 10, 8, MUTED)
		if owned:
			_text_fit(SANS, "IN COLLECTION", Rect2(info_x, rect.position.y + 119.0, 178.0, 16.0),
					10, 8, Color("9ed7aa"))
		else:
			var state_label := "READY TO BUY" if offer_state == "buy" else (
					_coin_shortfall_label(int(item.get("price", 0)) - game.coins)
					if offer_state == "need_coins" else "SAVING DISABLED")
			_text_fit(SANS, state_label, Rect2(info_x, rect.position.y + 119.0, 206.0, 16.0),
					9, 8, Color("9dd7b2") if offer_state == "buy" else Color("d3b37d"))
		var price_x := rect.end.x - 119.0
		draw_texture_rect(ICONS["gold"], Rect2(price_x, rect.position.y + 38.0, 22.0, 22.0), false)
		_text_fit(SERIF_BOLD, str(int(item.get("price", 0))),
				Rect2(price_x + 27.0, rect.position.y + 36.0, 84.0, 25.0), 16, 11, GOLD)
		_text(SANS, "COINS", Rect2(price_x + 27.0, rect.position.y + 60.0, 84.0, 15.0), 8, MUTED)
		_text(SANS, "VIEW DETAILS  ›", Rect2(price_x - 25.0, rect.position.y + 99.0, 136.0, 18.0),
				9, Color("8bd7d9") if selected else MUTED, HORIZONTAL_ALIGNMENT_RIGHT)

		if shop_fx_index == slot:
			var fx := clampf(shop_fx_t / 0.9, 0.0, 1.0)
			var center := rect.get_center()
			var shock := 120.0 + fx * 420.0
			draw_texture_rect(FX_SHOCKWAVE, Rect2(center - Vector2.ONE * shock * 0.5, Vector2.ONE * shock), false, Color(1, 0.92, 0.7, 0.85 * (1.0 - fx)))
			for coin_i in range(3):
				var rise := clampf((fx - float(coin_i) * 0.12) / 0.6, 0.0, 1.0)
				if rise <= 0.0 or rise >= 1.0:
					continue
				var coin_x := rect.position.x + 96.0 + float(coin_i) * 80.0
				var coin_y := rect.position.y + 116.0 - rise * 150.0
				draw_texture_rect(FX_COINS, Rect2(coin_x, coin_y, 56, 56), false, Color(1, 1, 1, 1.0 - rise * 0.85))
			draw_rect(rect, Color(1, 0.95, 0.8, 0.3 * (1.0 - fx)))

	if selected_slot >= 0:
		var selected_item: Dictionary = sale[selected_slot]
		var selected_id := str(selected_item.get("id", ""))
		var selected_rarity := str(selected_item.get("rarity", "common"))
		var selected_color: Color = RARITY_COLORS.get(selected_rarity, GOLD)
		var offer_state := _market_offer_state(selected_item)
		_draw_modern_surface(MARKET_DETAIL_PANEL, Color("0b1720", 0.98), Color(selected_color, 0.54), 16, 1)
		_draw_frame_beam(MARKET_DETAIL_PANEL, selected_color, _rarity_tier(selected_rarity))
		_draw_panel_heading(MARKET_DETAIL_PANEL, "SELECTED RELIC", 18, HORIZONTAL_ALIGNMENT_LEFT, 20.0, 10.0, 38.0)
		var art_rect := Rect2(MARKET_DETAIL_PANEL.position + Vector2(26.0, 68.0), Vector2(214.0, 226.0))
		_draw_modern_surface(art_rect, Color("071119", 0.94), Color(selected_color, 0.40), 11, 1)
		if selected_slot < shop_showcases.size() and shop_showcases[selected_slot] != null:
			draw_texture_rect((shop_showcases[selected_slot]["view"] as SubViewport).get_texture(), art_rect, false)
		else:
			draw_texture_rect(_relic_icon(selected_id, ICONS["shop"]), art_rect, false)
		var details_x := MARKET_DETAIL_PANEL.position.x + 264.0
		var details_width := MARKET_DETAIL_PANEL.size.x - 292.0
		_text_fit(SANS, selected_rarity.to_upper() + "  ·  " + str(selected_item.get("set", "")).replace("_", " ").to_upper(),
				Rect2(details_x, MARKET_DETAIL_PANEL.position.y + 70.0, details_width, 18.0), 10, 8, selected_color)
		_text_wrap(SERIF_BOLD, str(selected_item.get("name", "Unknown")),
				Rect2(details_x, MARKET_DETAIL_PANEL.position.y + 94.0, details_width, 58.0), 23, INK, 2)
		_text(SANS, "ABILITY", Rect2(details_x, MARKET_DETAIL_PANEL.position.y + 160.0, details_width, 16.0), 9, MUTED)
		_text_fit(SERIF_BOLD, str(selected_item.get("ability", "")),
				Rect2(details_x, MARKET_DETAIL_PANEL.position.y + 180.0, details_width, 24.0), 15, 11, Color("e6d6b2"))
		var detail_effect := ""
		if int(selected_item.get("flat", 0)) > 0:
			detail_effect = "+%d STRENGTH" % int(selected_item["flat"])
		elif int(selected_item.get("percent", 0)) > 0:
			detail_effect = "+%d%% BASE STRENGTH" % int(selected_item["percent"])
		else:
			detail_effect = game.artifact_effect_label(selected_item)
		_text_fit(SANS, detail_effect, Rect2(details_x, MARKET_DETAIL_PANEL.position.y + 214.0,
				details_width, 20.0), 13, 10, TEAL)
		_text_wrap(SANS, "Permanent account-wide equipment from the %s set." % str(selected_item.get("set", "road")).replace("_", " "),
				Rect2(details_x, MARKET_DETAIL_PANEL.position.y + 242.0, details_width, 48.0), 11, MUTED, 3)
		var price_well := Rect2(details_x, MARKET_DETAIL_PANEL.position.y + 306.0, details_width, 62.0)
		_draw_modern_surface(price_well, Color("13232a", 0.94), Color(GOLD, 0.34), 10, 1)
		draw_texture_rect(ICONS["gold"], Rect2(price_well.position + Vector2(14.0, 17.0), Vector2(28.0, 28.0)), false)
		_text_fit(SERIF_BOLD, "%d COINS" % int(selected_item.get("price", 0)),
				Rect2(price_well.position.x + 54.0, price_well.position.y + 13.0,
						price_well.size.x - 68.0, 34.0), 21, 15, GOLD)
		var detail_status := "IN COLLECTION · OWNED" if offer_state == "owned" else (
				"READY TO PURCHASE" if offer_state == "buy" else (
					_coin_shortfall_label(int(selected_item.get("price", 0)) - game.coins)
					if offer_state == "need_coins" else "PURCHASES TEMPORARILY DISABLED"))
		var status_color: Color = Color("9ed7aa") if offer_state == "owned" else (TEAL if offer_state == "buy" else Color("d3b37d"))
		_text_fit(SANS, detail_status, Rect2(details_x, MARKET_DETAIL_PANEL.position.y + 384.0,
				details_width, 22.0), 11, 9, status_color)
		_draw_market_offer_action(_market_detail_buy_rect(),
				_market_detail_offer_label(selected_item, offer_state), offer_state)

	_text(SANS, "PAGE %d / %d" % [shop_page + 1, page_total], MARKET_PAGE_LABEL_RECT,
			13, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_draw_button(MARKET_PAGE_BACK_RECT, "‹", shop_page > 0)
	_draw_button(MARKET_PAGE_NEXT_RECT, "›", shop_page < page_total - 1)
	if all_sale.size() == owned_count:
		_text(SANS, "Every relic is already in your collection.", MARKET_RELIC_NOTICE_RECT,
				13, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	elif notice != "":
		_text(SANS, notice, MARKET_RELIC_NOTICE_RECT, 13, Color("e6ad94"), HORIZONTAL_ALIGNMENT_CENTER)

# --- Sparring Pit (pass-10 F) ----------------------------------------------

func _sparring_slot_rect(index: int) -> Rect2:
	var col := index % 3
	var row := int(index / 3)
	return Rect2(305 + col * 526, 330 + row * 280, 496, 250)


func _draw_desktop_sparring() -> void:
	_draw_page_backdrop(_lazy_texture(SPARRING_YARD_PATH, WORLD_SETTLEMENT), false)
	var sparring_subtitle := "Six stands; one is open at first, the rest unlock with coins. " \
			+ "Drills run on a clock and finish with a manual level-up."
	_section_header("THE SPARRING PIT", "Drill, wait, level up", sparring_subtitle)
	_text(SANS, "%d COINS" % game.coins, Rect2(1465, 274, 400, 26), 16, GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	game._ensure_sparring()
	for i in range(GAME_STATE.SPARRING_SLOT_COSTS.size()):
		var rect := _sparring_slot_rect(i)
		var open_slot: bool = i < game.sparring_unlocked
		var unit_id := str(game.sparring_slots[i].get("unit", ""))
		var state := _sp_state(i)
		var border: Color = GOLD
		if state == "drilling" or state == "ready":
			border = RARITY_COLORS.get(str(game.unit_by_id(unit_id).get("rarity", "common")), GOLD)
		_nine_slice_flexible(TEX_ORNATE_PANEL, rect, 96.0, 64.0, Color(1.0, 1.0, 1.0, 0.96))
		draw_rect(rect, Color(border, 0.65 if open_slot else 0.3), false, 1.0)
		_text(SERIF_BOLD, "SLOT %d" % (i + 1), Rect2(rect.position.x + 20, rect.position.y + 14, 200, 24), 15, GOLD if open_slot else MUTED)
		var state_label := "LOCKED"
		var state_tint := MUTED
		match state:
			"empty":
				state_label = "READY FOR UNIT"
				state_tint = TEAL
			"drilling":
				state_label = "DRILLING"
				state_tint = GOLD
			"ready":
				state_label = "LEVEL UP READY"
				state_tint = Color("f2c775")
		var state_badge := Rect2(rect.end.x - 158, rect.position.y + 12, 138, 26)
		draw_rect(state_badge, Color(state_tint, 0.12))
		draw_rect(state_badge, Color(state_tint, 0.4), false, 1.0)
		_text(SANS, state_label, state_badge, 9, state_tint, HORIZONTAL_ALIGNMENT_CENTER)
		if state == "locked":
			_draw_texture_contain(
				SPARRING_TRAINING_STAND,
				Rect2(rect.position.x + 14, rect.position.y + 45, 112, 184),
				Color(0.58, 0.62, 0.68, 0.72)
			)
			var lock_rect := Rect2(rect.position.x + 282, rect.position.y + 58, 48, 48)
			draw_texture_rect(LOCK_ICON, lock_rect, false, Color(1, 1, 1, 0.74))
			_text(SANS, "LOCKED",
					Rect2(rect.position.x + 132, rect.position.y + 108, 344, 32), 24, MUTED,
					HORIZONTAL_ALIGNMENT_CENTER)
			if i == game.sparring_unlocked:
				var slot_cost: int = GAME_STATE.SPARRING_SLOT_COSTS[i]
				_text(
					SANS, "UNLOCK  ·  %d COINS" % slot_cost,
					Rect2(rect.position.x + 132, rect.position.y + 150, 344, 24), 14,
					GOLD if game.coins >= slot_cost else MUTED, HORIZONTAL_ALIGNMENT_CENTER
				)
				if game.coins < slot_cost:
					_text(
						SANS, _coin_shortfall_label(slot_cost - game.coins),
						Rect2(rect.position.x + 132, rect.position.y + 178, 344, 18), 10,
						MUTED, HORIZONTAL_ALIGNMENT_CENTER
					)
			else:
				_text(
					SANS, "REQUIRES SLOT %d" % i,
					Rect2(rect.position.x + 132, rect.position.y + 150, 344, 24), 14, GOLD,
					HORIZONTAL_ALIGNMENT_CENTER
				)
				_text(
					SANS, "Unlock the previous stand first.",
					Rect2(rect.position.x + 132, rect.position.y + 178, 344, 18), 10,
					MUTED, HORIZONTAL_ALIGNMENT_CENTER
				)
			_text(
				SANS, "TAP FOR DETAILS \u203a",
				Rect2(rect.position.x + 132, rect.position.y + 214, 344, 16), 10, MUTED,
				HORIZONTAL_ALIGNMENT_CENTER
			)
			continue
		if state == "empty":
			_draw_texture_contain(
				SPARRING_TRAINING_STAND,
				Rect2(rect.position.x + 14, rect.position.y + 42, 112, 190),
				Color(1.0, 1.0, 1.0, 0.92)
			)
			_text(SANS, "EMPTY STAND",
					Rect2(rect.position.x + 140, rect.position.y + 76, 336, 32), 22, MUTED,
					HORIZONTAL_ALIGNMENT_CENTER)
			_text(SANS, "TAP TO ASSIGN A UNIT \u203a",
					Rect2(rect.position.x + 140, rect.position.y + 116, 336, 22), 13, TEAL,
					HORIZONTAL_ALIGNMENT_CENTER)
			_text(SANS, "Clocked drill · claim the level when ready",
					Rect2(rect.position.x + 140, rect.position.y + 148, 336, 18), 10, MUTED,
					HORIZONTAL_ALIGNMENT_CENTER)
			_text(SANS, "TAP FOR DETAILS \u203a",
					Rect2(rect.position.x + 140, rect.position.y + 210, 336, 16), 10, MUTED,
					HORIZONTAL_ALIGNMENT_CENTER)
			continue
		var unit: Dictionary = game.unit_by_id(unit_id)
		var rarity := str(unit.get("rarity", "common"))
		_draw_texture_contain(
			SPARRING_TRAINING_STAND,
			Rect2(rect.position.x + 12, rect.position.y + 43, 94, 188),
			Color(1.0, 1.0, 1.0, 0.86)
		)
		# A compact rarity-framed portrait keeps the assigned unit identifiable.
		var art_frame := Rect2(rect.position.x + 108, rect.position.y + 83, 56, 78)
		var frame_key := "unit-" + rarity
		var card_art := _card_frame_aperture(art_frame, frame_key)
		draw_rect(card_art, Color("17282d"))
		_draw_art_cover(_unit_portrait(unit_id), card_art)
		draw_texture_rect(CARD_FRAMES.get(frame_key, UNIT_FRAME), art_frame, false)
		var tx := rect.position.x + 174
		_text(SERIF_BOLD, str(unit.get("name", unit_id)),
				Rect2(tx, rect.position.y + 50, 294, 28), 17, INK)
		var active_stats := "LEVEL %d  ·  %d STRENGTH" % [
			game.unit_level(unit_id) + 1, int(unit.get("strength", 0))
		]
		_text(SANS, active_stats, Rect2(tx, rect.position.y + 82, 294, 20), 12, TEAL)
		if state == "ready":
			var ready_bar := Rect2(tx, rect.position.y + 122, 292, 16)
			draw_rect(ready_bar, Color(0.02, 0.03, 0.035, 0.9))
			draw_rect(ready_bar, Color(GOLD, 0.92))
			draw_rect(ready_bar, Color(GOLD, 0.7), false, 1.0)
			_text(SERIF_BOLD, "DRILL COMPLETE", Rect2(tx, rect.position.y + 146, 294, 20), 13, GOLD)
			_text(SANS, "TAP TO CLAIM  ·  +%d STRENGTH" % GAME_STATE.LEVEL_UP_GAIN,
					Rect2(tx, rect.position.y + 170, 294, 18), 10, INK)
		else:
			var left := game.sparring_time_left(i)
			var ratio := 1.0 - left / GAME_STATE.SPARRING_DURATION
			var bar := Rect2(tx, rect.position.y + 122, 292, 16)
			draw_rect(bar, Color(0.02, 0.03, 0.035, 0.9))
			draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(ratio, 0.0, 1.0), bar.size.y)), GOLD)
			draw_rect(bar, Color(GOLD, 0.5), false, 1)
			_text(SANS, "DRILLING  ·  %d S LEFT" % int(ceil(left)), Rect2(tx, rect.position.y + 146, 294, 20), 13, GOLD)
		_text(SANS, "TAP FOR DETAILS \u203a", Rect2(tx, rect.position.y + 216, 294, 16), 10, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	if sparring_pick >= 0:
		_draw_sparring_picker()
	if sparring_info >= 0:
		_draw_sparring_info()
	if notice != "":
		_text(SANS, notice, Rect2(500, 900, 1100, 24), 14, Color("e6ad94"), HORIZONTAL_ALIGNMENT_CENTER)


func _sp_state(i: int) -> String:
	game._ensure_sparring()
	if i < 0 or i >= GAME_STATE.SPARRING_SLOT_COSTS.size():
		return "locked"
	if i >= game.sparring_unlocked:
		return "locked"
	if str(game.sparring_slots[i].get("unit", "")) == "":
		return "empty"
	if game.sparring_ready(i):
		return "ready"
	return "drilling"


func _sp_info_box() -> Rect2:
	return Rect2(560, 250, 800, 550)


func _sp_info_close() -> Rect2:
	return Rect2(_sp_info_box().end.x - 184, _sp_info_box().position.y + 14, 40, 36)


func _sp_info_action() -> Rect2:
	return Rect2(600, 640, 720, 56)


func _sp_info_closebtn() -> Rect2:
	return Rect2(600, 712, 720, 44)


func _sparring_info_focus_rect() -> Rect2:
	return _sp_info_closebtn() if sparring_info_focus_index == SPARRING_INFO_FOCUS_CLOSE \
			else _sp_info_action()


func _draw_sparring_info() -> void:
	# BDe UpgradeSlotPopUp: slot state, unit portrait, drill stats, action.
	var i := sparring_info
	if i < 0 or i >= GAME_STATE.SPARRING_SLOT_COSTS.size():
		sparring_info = -1
		return
	game._ensure_sparring()
	var box := _sp_info_box()
	draw_rect(Rect2(130, 0, 1920, 1080), Color(0.005, 0.01, 0.015, 0.86))
	_draw_window_chrome(box, "SLOT %d" % (i + 1), _sp_info_close())
	_draw_escape_hint(box, _sp_info_close())
	var state := _sp_state(i)
	if state == "locked":
		_text(SANS, "LOCKED", Rect2(box.position.x + 40, box.position.y + 110, 720, 44), 34, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		_text(SANS, "A drill stand waits behind the lock. Unlock it to train one more unit at a time.", Rect2(box.position.x + 80, box.position.y + 174, 640, 46), 14, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		var gate: int = game.sparring_unlock_cost(i) # -1 = chain not ready or cannot afford
		var reachable: bool = gate >= 0 and i == game.sparring_unlocked
		if i == game.sparring_unlocked:
			var price := int(GAME_STATE.SPARRING_SLOT_COSTS[i])
			draw_texture_rect(ICONS["gold"], Rect2(box.position.x + 300, box.position.y + 254, 34, 34), false)
			_text(SERIF_BOLD, "%d COINS" % price, Rect2(box.position.x + 346, box.position.y + 252, 300, 38), 24, GOLD)
			_draw_button(_sp_info_action(), "UNLOCK SLOT", reachable)
		else:
			_text(SANS, "Open the previous slot first.", Rect2(box.position.x + 40, box.position.y + 262, 720, 24), 14, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
			_draw_button(_sp_info_action(), "UNLOCK SLOT", false)
	elif state == "empty":
		_text(SANS, "NO UNIT ASSIGNED", Rect2(box.position.x + 40, box.position.y + 110, 720, 40), 28, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		_text_wrap(SANS, "Pick a unit to drill. It trains on a clock and levels up the moment the clock runs out \u2014 come back to collect.", Rect2(box.position.x + 80, box.position.y + 180, 640, 90), 15, INK, 4)
		_draw_button(_sp_info_action(), "CHOOSE A UNIT", true)
	else:
		var unit_id := str(game.sparring_slots[i].get("unit", ""))
		var unit: Dictionary = game.unit_by_id(unit_id)
		var rarity := str(unit.get("rarity", "common"))
		var glow: Color = RARITY_COLORS.get(rarity, RARITY_COLORS["common"])
		var art_frame := Rect2(box.position.x + 36, box.position.y + 88, 186, 250)
		var frame_key := "unit-" + rarity
		var art := _card_frame_aperture(art_frame, frame_key)
		draw_rect(art, Color("17282d"))
		_draw_art_cover(_unit_portrait(unit_id), art)
		draw_texture_rect(CARD_FRAMES.get(frame_key, UNIT_FRAME), art_frame, false)
		_draw_frame_beam(art_frame, glow, _rarity_tier(rarity))
		var tx := box.position.x + 250
		_text(SERIF_BOLD, str(unit.get("name", unit_id)), Rect2(tx, box.position.y + 104, 500, 38), 26, INK)
		_text(SANS, "%s  \u00b7  LEVEL %d  \u00b7  %d STRENGTH" % [rarity.to_upper(), game.unit_level(unit_id) + 1, int(unit.get("strength", 0))], Rect2(tx, box.position.y + 152, 500, 22), 13, glow)
		if state == "ready":
			_text(SERIF_BOLD, "DRILL COMPLETE", Rect2(tx, box.position.y + 210, 500, 32), 22, GOLD)
			_text(SANS, "Claim the level-up now.", Rect2(tx, box.position.y + 248, 500, 20), 13, MUTED)
			_draw_button(_sp_info_action(), "LEVEL UP", true)
		else:
			var left := game.sparring_time_left(i)
			var ratio := 1.0 - left / GAME_STATE.SPARRING_DURATION
			_text(SANS, "DRILLING", Rect2(tx, box.position.y + 206, 500, 24), 15, GOLD)
			var bar := Rect2(tx, box.position.y + 238, 470, 18)
			draw_rect(bar, Color(0.02, 0.03, 0.035, 0.9))
			draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(ratio, 0.0, 1.0), bar.size.y)), GOLD)
			draw_rect(bar, Color(GOLD, 0.5), false, 1)
			_text(SANS, "%d S LEFT  \u00b7  DRILLS TAKE %d S" % [int(ceil(left)), int(GAME_STATE.SPARRING_DURATION)], Rect2(tx, box.position.y + 266, 470, 22), 13, GOLD)
			_draw_button(_sp_info_action(), "STILL DRILLING", false)
	_draw_button(_sp_info_closebtn(), "CLOSE", true)
	if sparring_info_keyboard_focus:
		draw_rect(_sparring_info_focus_rect().grow(4.0), Color(TEAL, 0.92), false, 1.5)
	_text(SANS, "TAB / D-PAD FOCUS  ·  ENTER / A SELECT  ·  ESC / B BACK",
			Rect2(box.position.x + 40.0, box.end.y - 28.0, box.size.x - 80.0, 18.0),
			9, MUTED, HORIZONTAL_ALIGNMENT_CENTER)


func _sparring_picker_units() -> Array:
	var units: Array = []
	for unit in game.all_units():
		if game.owned.has(str(unit.get("id", ""))):
			units.append(unit)
	return units


func _sparring_unit_busy(unit_id: String) -> bool:
	for slot in game.sparring_slots:
		if str(slot.get("unit", "")) == unit_id:
			return true
	return false


func _sparring_picker_page_count(unit_count: int) -> int:
	return maxi(1, ceili(float(unit_count) / float(SPARRING_PICKER_PAGE_SIZE)))


func _sparring_picker_rect(row: int) -> Rect2:
	return Rect2(660, 388 + row * 36, 800, 32)


func _sparring_picker_focus_targets() -> Array:
	var targets: Array = []
	var units := _sparring_picker_units()
	var page_count := _sparring_picker_page_count(units.size())
	sparring_picker_page = clampi(sparring_picker_page, 0, page_count - 1)
	if sparring_picker_page > 0:
		targets.append({"kind": "page_back", "rect": SPARRING_PICKER_PAGE_BACK})
	var page_start := sparring_picker_page * SPARRING_PICKER_PAGE_SIZE
	var page_end := mini(page_start + SPARRING_PICKER_PAGE_SIZE, units.size())
	for row in range(page_end - page_start):
		var unit: Dictionary = units[page_start + row]
		if not _sparring_unit_busy(str(unit.get("id", ""))):
			targets.append({"kind": "unit", "row": row, "rect": _sparring_picker_rect(row)})
	if sparring_picker_page < page_count - 1:
		targets.append({"kind": "page_next", "rect": SPARRING_PICKER_PAGE_NEXT})
	targets.append({"kind": "close", "rect": SPARRING_PICKER_CLOSE})
	return targets


func _sparring_picker_focus_rect() -> Rect2:
	var targets := _sparring_picker_focus_targets()
	if targets.is_empty():
		return SPARRING_PICKER_CLOSE
	var target_index := clampi(sparring_picker_focus_index, 0, targets.size() - 1)
	var target_rect: Rect2 = targets[target_index]["rect"]
	return target_rect


func _sparring_picker_set_default_focus(direction: int = 1) -> void:
	var targets := _sparring_picker_focus_targets()
	sparring_picker_focus_index = maxi(0, targets.size() - 1) if direction < 0 else 0
	if direction >= 0:
		for target_index in range(targets.size()):
			if str(targets[target_index].get("kind", "")) == "unit":
				sparring_picker_focus_index = target_index
				break
	sparring_picker_keyboard_focus = true


func _sparring_picker_move_focus(direction: int) -> void:
	var targets := _sparring_picker_focus_targets()
	if targets.is_empty():
		_sparring_picker_set_default_focus(direction)
		return
	if not sparring_picker_keyboard_focus:
		_sparring_picker_set_default_focus(direction)
		return
	sparring_picker_focus_index = posmod(sparring_picker_focus_index + direction, targets.size())


func _sparring_picker_activate_focus() -> void:
	var targets := _sparring_picker_focus_targets()
	if targets.is_empty():
		return
	if not sparring_picker_keyboard_focus:
		_sparring_picker_set_default_focus()
		return
	var target_index := clampi(sparring_picker_focus_index, 0, targets.size() - 1)
	var target: Dictionary = targets[target_index]
	match str(target.get("kind", "")):
		"unit":
			_desktop_sparring_picker_click(
					_sparring_picker_rect(int(target.get("row", 0))).get_center(),
					true
			)
		"page_back":
			sparring_picker_page -= 1
			_sparring_picker_set_default_focus()
		"page_next":
			sparring_picker_page += 1
			_sparring_picker_set_default_focus()
		"close":
			_desktop_sparring_picker_click(SPARRING_PICKER_CLOSE.get_center(), true)


func _draw_sparring_picker() -> void:
	draw_rect(Rect2(130, 0, 1920, 1080), Color(0.005, 0.01, 0.015, 0.86))
	_nine_slice_flexible(TEX_ORNATE_PANEL, SPARRING_PICKER_RECT, 100.0, 78.0)
	_text(SERIF_BOLD, "CHOOSE A UNIT", Rect2(660, 318, 800, 32), 22, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	var units := _sparring_picker_units()
	var busy_count := 0
	for unit in units:
		if _sparring_unit_busy(str(unit.get("id", ""))):
			busy_count += 1
	var picker_summary := "%d RECRUITED  ·  %d AVAILABLE  ·  %d ALREADY DRILLING" % [
		units.size(), units.size() - busy_count, busy_count
	]
	_text(SANS, picker_summary, Rect2(660, 350, 800, 18), 10, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "TAB / D-PAD FOCUS  ·  ENTER / A SELECT  ·  ESC / B BACK",
			SPARRING_PICKER_KEYBOARD_HINT_RECT, 9, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	var page_count := _sparring_picker_page_count(units.size())
	sparring_picker_page = clampi(sparring_picker_page, 0, page_count - 1)
	var page_start := sparring_picker_page * SPARRING_PICKER_PAGE_SIZE
	var page_end := mini(page_start + SPARRING_PICKER_PAGE_SIZE, units.size())
	var picker_focus_rect: Rect2 = _sparring_picker_focus_rect() if sparring_picker_keyboard_focus else Rect2()
	for row in range(page_end - page_start):
		var unit: Dictionary = units[page_start + row]
		var uid := str(unit["id"])
		var busy := _sparring_unit_busy(uid)
		var rarity := str(unit.get("rarity", "common"))
		var rarity_tint: Color = RARITY_COLORS.get(rarity, RARITY_COLORS["common"])
		var rect := _sparring_picker_rect(row)
		var focused := sparring_picker_keyboard_focus and picker_focus_rect == rect
		var hover := not busy and (_hovered(rect) or focused)
		draw_rect(rect, Color("1d3238") if hover else (Color("111f25") if busy else Color("16272d")))
		draw_rect(rect, Color(rarity_tint, 0.65 if hover else (0.18 if busy else 0.34)), false, 1.0)
		draw_rect(Rect2(rect.position, Vector2(3, rect.size.y)), Color(rarity_tint, 0.8))
		if focused:
			draw_rect(rect.grow(3.0), Color(TEAL, 0.96), false, 1.5)
		var portrait_rect := Rect2(rect.position + Vector2(9, 2), Vector2(36, 28))
		_draw_art_cover(_unit_portrait(uid), portrait_rect)
		var picker_unit_name := str(unit.get("name", uid))
		_text(SERIF_BOLD, picker_unit_name,
				Rect2(rect.position.x + 56, rect.position.y + 5, 220, 22), 13,
				MUTED if busy else INK)
		var detail := rarity.to_upper() + "  ·  " + str(unit.get("type", "melee")).to_upper()
		if unit.has("element"):
			detail += "  ·  " + str(unit["element"]).to_upper()
		_text(SANS, detail, Rect2(rect.position.x + 286, rect.position.y + 7, 232, 18), 9, rarity_tint)
		var picker_level_text := "LEVEL %d" % (game.unit_level(uid) + 1)
		_text(SANS, picker_level_text,
				Rect2(rect.position.x + 526, rect.position.y + 7, 90, 18), 10, MUTED)
		var strength_text := "%d STR" % int(game.modified_card(unit)["strength"])
		_text(SERIF_BOLD, strength_text,
				Rect2(rect.position.x + 614, rect.position.y + 5, 70, 22), 11, TEAL)
		var availability := "IN TRAINING" if busy else "AVAILABLE"
		_text(SANS, availability,
				Rect2(rect.position.x + 684, rect.position.y + 7, 104, 18), 9,
				MUTED if busy else GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	if units.is_empty():
		_text(SANS, "No recruited units are available to train yet.",
				Rect2(660, 508, 800, 28), 14, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	if page_count > 1:
		_draw_button(SPARRING_PICKER_PAGE_BACK, "\u2039", sparring_picker_page > 0)
		if sparring_picker_keyboard_focus and picker_focus_rect == SPARRING_PICKER_PAGE_BACK:
			draw_rect(SPARRING_PICKER_PAGE_BACK.grow(3.0), Color(TEAL, 0.96), false, 1.5)
		_text(SANS, "PAGE %d / %d" % [sparring_picker_page + 1, page_count],
				Rect2(846, 760, 228, 20), 12, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		_draw_button(SPARRING_PICKER_PAGE_NEXT, "\u203a", sparring_picker_page < page_count - 1)
		if sparring_picker_keyboard_focus and picker_focus_rect == SPARRING_PICKER_PAGE_NEXT:
			draw_rect(SPARRING_PICKER_PAGE_NEXT.grow(3.0), Color(TEAL, 0.96), false, 1.5)
	else:
		_text(SANS, "PAGE 1 / 1", Rect2(846, 760, 228, 20), 10, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_draw_button(SPARRING_PICKER_CLOSE, "CLOSE  ·  ESC", true)
	if sparring_picker_keyboard_focus and picker_focus_rect == SPARRING_PICKER_CLOSE:
		draw_rect(SPARRING_PICKER_CLOSE.grow(3.0), Color(TEAL, 0.96), false, 1.5)


func _desktop_sparring_click(pos: Vector2) -> void:
	if sparring_pick >= 0:
		_desktop_sparring_picker_click(pos)
		return
	if sparring_info >= 0:
		_desktop_sparring_info_click(pos)
		return
	game._ensure_sparring()
	for i in range(GAME_STATE.SPARRING_SLOT_COSTS.size()):
		var rect := _sparring_slot_rect(i)
		if not rect.has_point(pos):
			continue
		sparring_info = i
		sparring_info_keyboard_focus = false
		sparring_info_focus_index = SPARRING_INFO_FOCUS_CLOSE
		notice = ""
		_fx_page_ping(rect.get_center(), GOLD, 104.0)
		return


func _desktop_sparring_picker_click(pos: Vector2, keyboard_activation: bool = false) -> void:
	if not keyboard_activation:
		sparring_picker_keyboard_focus = false
		sparring_picker_focus_index = 0
	var picker_units := _sparring_picker_units()
	var picker_page_count := _sparring_picker_page_count(picker_units.size())
	sparring_picker_page = clampi(sparring_picker_page, 0, picker_page_count - 1)
	if SPARRING_PICKER_CLOSE.has_point(pos):
		sparring_pick = -1
		sparring_picker_page = 0
		sparring_picker_keyboard_focus = false
		sparring_picker_focus_index = 0
		notice = ""
		return
	if sparring_picker_page > 0 and SPARRING_PICKER_PAGE_BACK.has_point(pos):
		sparring_picker_page -= 1
		return
	if sparring_picker_page < picker_page_count - 1 and SPARRING_PICKER_PAGE_NEXT.has_point(pos):
		sparring_picker_page += 1
		return
	var page_start := sparring_picker_page * SPARRING_PICKER_PAGE_SIZE
	var page_end := mini(page_start + SPARRING_PICKER_PAGE_SIZE, picker_units.size())
	for row in range(page_end - page_start):
		if not _sparring_picker_rect(row).has_point(pos):
			continue
		var unit: Dictionary = picker_units[page_start + row]
		var uid := str(unit["id"])
		if _sparring_unit_busy(uid):
			return
		var training_slot := sparring_pick
		var outcome: Dictionary = game.start_training(training_slot, uid)
		var start_message := "%s starts drilling." % str(unit.get("name", uid))
		notice = start_message if outcome["ok"] else str(outcome["error"])
		if bool(outcome.get("ok", false)):
			var training_center := _sparring_slot_rect(training_slot).get_center()
			_fx_page_ping(training_center, TEAL, 124.0)
			if fx != null and not game.reduced_motion:
				fx.float_text(_page_fx_pos(training_center), "DRILL STARTED", TEAL, 16)
			sparring_pick = -1
			sparring_picker_page = 0
			sparring_picker_keyboard_focus = false
			sparring_picker_focus_index = 0
		return


func _desktop_sparring_info_click(pos: Vector2) -> void:
	sparring_info_keyboard_focus = false
	sparring_info_focus_index = SPARRING_INFO_FOCUS_CLOSE
	if _sp_info_close().has_point(pos) or _sp_info_closebtn().has_point(pos) \
			or not _sp_info_box().has_point(pos):
		sparring_info = -1
		notice = ""
		return
	if not _sp_info_action().has_point(pos):
		return
	var i := sparring_info
	var state := _sp_state(i)
	if state == "locked":
		var outcome: Dictionary = game.unlock_sparring(i)
		notice = ("Slot %d unlocked." % (i + 1)) if outcome["ok"] else str(outcome["error"])
		if bool(outcome.get("ok", false)):
			var unlock_center := _sparring_slot_rect(i).get_center()
			_fx_page_spend(unlock_center, int(outcome.get("cost", 0)), 4)
			_fx_page_reward(unlock_center, GOLD, "gold")
			sparring_info = -1
	elif state == "empty":
		sparring_pick = i
		sparring_picker_page = 0
		sparring_picker_keyboard_focus = false
		sparring_picker_focus_index = 0
		sparring_info = -1
		notice = ""
		_fx_page_ping(_sparring_slot_rect(i).get_center(), TEAL, 108.0)
	elif state == "ready":
		var claim: Dictionary = game.claim_training(i)
		if claim["ok"]:
			var claimed_unit := game.unit_by_id(str(claim["unit"]))
			notice = "%s LEVELD UP." % str(claimed_unit.get("name", "?"))
			var level_center := _sparring_slot_rect(i).get_center()
			_fx_page_reward(level_center, GOLD, "gold")
			if fx != null and not game.reduced_motion:
				var level_text := "LEVEL %d" % int(claim.get("level", 1))
				fx.float_text(_page_fx_pos(level_center), level_text, GOLD, 22)
			sparring_info = -1
		else:
			notice = str(claim["error"])
	else:
		notice = "The drill is still running."


# --- Market: token crates (pass-10 D) ---------------------------------------

func _draw_market_crates() -> void:
	# Two token packs and the Shop route share the content area beside the category rail.
	for i in range(GAME_STATE.TOKEN_PACKS.size()):
		var pack: Dictionary = GAME_STATE.TOKEN_PACKS[i]
		var rect := _market_pack_rect(i)
		var pack_state := _market_pack_state(pack)
		var buy_label := _market_pack_label(pack, pack_state)
		var accent := Color(TEAL)
		if pack_state == "need_coins":
			accent = Color("c39a62")
		elif pack_state == "saving_disabled":
			accent = Color("829098")
		_draw_modern_surface(rect, Color("0a151e", 0.96), Color(accent, 0.54), 16, 1)
		draw_rect(Rect2(rect.position.x + 22, rect.position.y + 14, 48, 3), Color(accent, 0.88))
		_text_fit(SANS, "TOKEN PACK", Rect2(rect.position.x + 80, rect.position.y + 6, 260, 20),
				10, 9, Color("9eafb4"))
		var token_icon_well := Rect2(rect.position.x + 24, rect.position.y + 48, 48, 48)
		_draw_modern_surface(token_icon_well, Color("071119", 0.82), Color(TEAL, 0.34), 10, 1)
		draw_texture_rect(ICONS["summon"], Rect2(token_icon_well.position + Vector2(9, 9), Vector2(30, 30)), false,
				Color("9ae1dc"))
		_text_fit(SERIF_BOLD, str(pack["name"]),
				Rect2(rect.position.x + 86, rect.position.y + 53, rect.size.x - 106, 34), 22, 16, INK)
		_text_fit(SERIF_BOLD, "%d" % int(pack["tokens"]),
				Rect2(rect.position.x + 24, rect.position.y + 104, 240, 52), 40, 28, TEAL)
		_text(SANS, "SUMMON TOKENS", Rect2(rect.position.x + 24, rect.position.y + 151, rect.size.x - 48, 20), 13, MUTED)
		draw_texture_rect(ICONS["gold"], Rect2(rect.position.x + 24, rect.position.y + 179, 28, 28), false)
		_text_fit(SERIF_BOLD, str(int(pack["price"])),
				Rect2(rect.position.x + 62, rect.position.y + 176, 150, 30), 21, 15, GOLD)
		_text(SANS, "COINS", Rect2(rect.position.x + 64, rect.position.y + 204, 150, 16), 10, MUTED)
		_draw_market_offer_action(_market_pack_buy(i), buy_label, pack_state)
	var store := _market_store_rect()
	var store_hovered := _hovered(store)
	_draw_modern_surface(store, Color("0b1721", 0.94),
			Color(TEAL, 0.78 if store_hovered else 0.46), 16, 1)
	draw_rect(Rect2(store.position.x + 24, store.position.y + 16, store.size.x - 48, 2),
			Color(TEAL, 0.34 if not store_hovered else 0.62))
	_text_fit(SERIF_BOLD, "VISIT THE SHOP",
			Rect2(store.position.x + 24, store.position.y + 54, store.size.x - 48, 38), 23, 17,
			Color("9fe0dc") if store_hovered else TEAL, HORIZONTAL_ALIGNMENT_CENTER)
	_text_fit(SANS, "Daily gift · weekly bundle · road supplies",
			Rect2(store.position.x + 28, store.position.y + 100, store.size.x - 56, 38), 13, 10,
			MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "\u203a", Rect2(store.end.x - 54, store.position.y + 136, 32, 38), 30,
			TEAL, HORIZONTAL_ALIGNMENT_CENTER)


func _panel_heading_plate_rect(
	panel: Rect2,
	title: String,
	font_size: int,
	alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT,
	left_inset: float = 16.0,
	top_inset: float = 8.0,
	plate_height: float = 40.0
) -> Rect2:
	# The shared ornate top rail can cross text placed on a panel's upper edge.
	# Mask only a text-sized section so corners and the rest of the trim survive.
	var measured_width := SERIF_BOLD.get_string_size(
		title, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size
	).x
	var available_width := panel.size.x - left_inset * 2.0 if alignment == HORIZONTAL_ALIGNMENT_CENTER else panel.size.x - left_inset - 16.0
	available_width = maxf(0.0, available_width)
	var plate_width := minf(available_width, maxf(112.0, measured_width + 28.0))
	var plate_x := panel.position.x + left_inset
	if alignment == HORIZONTAL_ALIGNMENT_CENTER:
		plate_x = panel.position.x + (panel.size.x - plate_width) * 0.5
	return Rect2(Vector2(plate_x, panel.position.y + top_inset), Vector2(plate_width, plate_height))


func _draw_panel_heading(
	panel: Rect2,
	title: String,
	font_size: int,
	alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT,
	left_inset: float = 16.0,
	top_inset: float = 8.0,
	plate_height: float = 40.0
) -> void:
	var plate := _panel_heading_plate_rect(
		panel, title, font_size, alignment, left_inset, top_inset, plate_height
	)
	# Opaque navy blocks the ornament from the glyphs at either capture size;
	# the restrained gold lower rule keeps the title within the shared visual kit.
	draw_rect(plate, Color("0d1723", 0.99))
	draw_rect(Rect2(plate.position.x, plate.end.y - 1.0, plate.size.x, 1.0), Color(GOLD, 0.62))
	_text(SERIF_BOLD, title, Rect2(plate.position.x + 12.0, plate.position.y + 4.0,
			plate.size.x - 24.0, plate.size.y - 8.0), font_size, GOLD, alignment)


func _store_heading_plate_rect(panel: Rect2, title: String, font_size: int) -> Rect2:
	return _panel_heading_plate_rect(panel, title, font_size)


func _draw_store_heading(panel: Rect2, title: String, font_size: int = 22) -> void:
	_draw_panel_heading(panel, title, font_size)


func _draw_desktop_store() -> void:
	# The Shop (pass-10 D): a free daily, a weekly bundle and supply crates.
	_draw_page_backdrop(_lazy_texture(STORE_FRONT_PATH, WORLD_SETTLEMENT))
	_section_header("THE SHOP", "Daily and weekly offers", "A free gift every day, a bundled deal every week, road supplies on demand. No cards are ever sold here.")
	_draw_market_balance()
	# Daily gift.
	var daily := STORE_DAILY_RECT
	_draw_ornate_panel(daily, 0.96)
	_draw_store_heading(daily, "DAILY OFFER")
	_text(SANS, "A free hand of tokens and coin.", Rect2(daily.position.x + 24, daily.position.y + 54, 472, 20), 13, MUTED)
	var grant: Dictionary = game.daily_variant()
	_text(SERIF_BOLD, "%d TOKENS  +  %d COINS" % [int(grant["tokens"]), int(grant["coins"])], Rect2(daily.position.x + 24, daily.position.y + 96, 472, 34), 20, TEAL)
	var daily_state := _store_daily_state()
	var daily_label := "CLAIM FREE"
	if daily_state == "claimed":
		daily_label = "CLAIMED TODAY"
	elif daily_state == "saving_disabled":
		daily_label = "SAVING DISABLED"
	_draw_button(STORE_DAILY_CLAIM_RECT, daily_label, daily_state == "claim")
	_text(SANS, "Resets at the day change.", Rect2(daily.position.x + 24, daily.position.y + 264, 472, 18), 11, MUTED)
	# Weekly bundle.
	var weekly := STORE_WEEKLY_RECT
	_draw_ornate_panel(weekly, 0.96)
	_draw_store_heading(weekly, "WEEKLY BUNDLE")
	_text(SANS, "Tokens plus one unreached relic.", Rect2(weekly.position.x + 24, weekly.position.y + 54, 472, 20), 13, MUTED)
	_text(SERIF_BOLD, "100 TOKENS  +  RANDOM RELIC", Rect2(weekly.position.x + 24, weekly.position.y + 96, 472, 34), 20, TEAL)
	var weekly_state := _store_weekly_state()
	var weekly_label := _store_weekly_label(weekly_state)
	_draw_button(STORE_WEEKLY_CLAIM_RECT, weekly_label, weekly_state == "buy")
	_text(SANS, "Resets each week.", Rect2(weekly.position.x + 24, weekly.position.y + 264, 472, 18), 11, MUTED)
	# Supplies: repeatable token crates. The panel and all rows fit the 1920px canvas.
	var supplies := STORE_SUPPLIES_RECT
	_draw_ornate_panel(supplies, 0.96)
	_draw_store_heading(supplies, "SUPPLIES", 20)
	for i in range(GAME_STATE.SUPPLY_PACKS.size()):
		var pack: Dictionary = GAME_STATE.SUPPLY_PACKS[i]
		var row := _store_supply_row_rect(i)
		_draw_box(row, Color("16272d"), Color(GOLD, 0.26))
		_text(SERIF_BOLD, str(pack["name"]), Rect2(row.position.x + 14, row.position.y + 8, 200, 22), 15, INK)
		_text(SANS, "%d TOKENS" % int(pack["tokens"]), Rect2(row.position.x + 14, row.position.y + 34, 200, 18), 12, TEAL)
		_text(SERIF_BOLD, "%d" % int(pack["price"]), Rect2(row.position.x + 228, row.position.y + 10, 72, 28), 18, GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
		_text(SANS, "COINS", Rect2(row.position.x + 228, row.position.y + 40, 72, 14), 10, MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
		var supply_state := _store_supply_state(pack)
		var supply_label := _store_supply_label(pack, supply_state)
		_draw_button(_store_supply_buy_rect(i), supply_label, supply_state == "buy")
	# Back to the market square.
	_draw_button(STORE_BACK_RECT, "BACK TO THE MARKET", true)
	if notice != "":
		_text(SANS, notice, STORE_NOTICE_RECT, 14, Color("e6ad94"), HORIZONTAL_ALIGNMENT_CENTER)


func _desktop_store_click(pos: Vector2) -> void:
	var daily := STORE_DAILY_RECT
	if STORE_DAILY_CLAIM_RECT.has_point(pos):
		var outcome: Dictionary = game.claim_daily()
		if outcome["ok"]:
			var grant: Dictionary = outcome.get("grant", {})
			notice = "Daily offer claimed: %d tokens and %d coins." % [int(grant.get("tokens", 0)), int(grant.get("coins", 0))]
			var daily_center := daily.get_center()
			_fx_page_reward(daily_center, GOLD, "gold")
			if fx != null:
				fx.coins(_page_fx_pos(daily_center), Vector2(1560, 46), 4)
				if not game.reduced_motion:
					fx.float_text(_page_fx_pos(daily_center + Vector2(0, -42)),
							"+%d TOKENS" % int(grant.get("tokens", 0)), TEAL, 18)
		else:
			notice = str(outcome["error"])
		return
	var weekly := STORE_WEEKLY_RECT
	if STORE_WEEKLY_CLAIM_RECT.has_point(pos):
		var outcome: Dictionary = game.claim_weekly()
		if outcome["ok"]:
			var weekly_tokens := int(outcome.get("tokens", 0))
			var weekly_relic := game.artifact_by_id(str(outcome.get("relic", "")))
			var weekly_relic_name := str(weekly_relic.get("name", "one relic"))
			notice = "Weekly bundle: +%d tokens, %s, -%d coins." % [
				weekly_tokens, weekly_relic_name, int(GAME_STATE.WEEKLY_GRANT["price"])
			]
			var weekly_center := weekly.get_center()
			_fx_page_reward(weekly_center, Color("c28fea"), "violet")
			_fx_page_spend(weekly_center, int(GAME_STATE.WEEKLY_GRANT["price"]), 5)
			if fx != null and not game.reduced_motion:
				fx.float_text(_page_fx_pos(weekly_center + Vector2(0, -42)),
						"+%d TOKENS  ·  RELIC" % weekly_tokens, TEAL, 17)
		else:
			notice = str(outcome["error"])
		return
	for i in range(GAME_STATE.SUPPLY_PACKS.size()):
		var row := _store_supply_row_rect(i)
		if _store_supply_buy_rect(i).has_point(pos):
			var pack: Dictionary = GAME_STATE.SUPPLY_PACKS[i]
			var outcome: Dictionary = game.buy_supply(str(pack["id"]))
			notice = ("%s acquired: +%d tokens, -%d coins." % [
				str(pack["name"]), int(pack["tokens"]), int(pack["price"])
			]) if outcome["ok"] else str(outcome["error"])
			if bool(outcome.get("ok", false)):
				var supply_center := row.get_center()
				_fx_page_spend(supply_center, int(pack["price"]), 3)
				_fx_page_reward(supply_center, TEAL, "teal")
				if fx != null and not game.reduced_motion:
					fx.float_text(_page_fx_pos(supply_center + Vector2(105, -12)),
							"+%d TOKENS" % int(pack["tokens"]), TEAL, 16)
			return
	if STORE_BACK_RECT.has_point(pos):
		notice = ""
		_navigate("shop")
		return


func _desktop_shop_click(pos: Vector2) -> void:
	# Category tabs remain separate, visible controls in the left market rail.
	for tab_index in range(2):
		var tab_rect := _shop_tab_rect(tab_index)
		if not tab_rect.has_point(pos):
			continue
		shop_tab = "relics" if tab_index == 0 else "tokens"
		if shop_tab == "relics":
			_ensure_page_viewport("shop")
			var current_sale := _shop_page_items()
			if shop_selected_relic_id == "" or _market_selected_slot(current_sale) < 0:
				_market_select_page_first()
		_viewport_sync_key = ""
		_sync_viewport_updates()
		shop_fx_index = -1
		notice = ""
		_fx_page_ping(tab_rect.get_center(), GOLD, 88.0)
		return

	if shop_tab == "tokens":
		for pack_index in range(GAME_STATE.TOKEN_PACKS.size()):
			if not _market_pack_buy(pack_index).has_point(pos):
				continue
			var pack: Dictionary = GAME_STATE.TOKEN_PACKS[pack_index]
			var outcome: Dictionary = game.buy_token_pack(str(pack["id"]))
			notice = ("%s: +%d tokens, -%d coins." % [
				str(pack["name"]), int(pack["tokens"]), int(pack["price"])
			]) if outcome["ok"] else str(outcome["error"])
			if bool(outcome.get("ok", false)):
				var pack_center := _market_pack_rect(pack_index).get_center()
				_fx_page_spend(pack_center, int(pack["price"]), 4)
				_fx_page_reward(pack_center, TEAL, "teal")
				if fx != null and not game.reduced_motion:
					fx.float_text(_page_fx_pos(pack_center + Vector2(0, -30)),
							"+%d TOKENS" % int(pack["tokens"]), TEAL, 18)
			return
		if _market_store_rect().has_point(pos):
			_navigate("store")
		return

	var all_sale := _shop_sale_items()
	var page_total := maxi(1, ceili(float(all_sale.size()) / float(MARKET_PAGE_SIZE)))
	shop_page = clampi(shop_page, 0, page_total - 1)
	if MARKET_PAGE_BACK_RECT.has_point(pos) and shop_page > 0:
		shop_page -= 1
		shop_fx_index = -1
		_market_select_page_first()
		if not shop_showcases.is_empty():
			_build_shop_showcases()
		notice = ""
		_fx_page_ping(MARKET_PAGE_BACK_RECT.get_center(), GOLD, 72.0)
		return
	if MARKET_PAGE_NEXT_RECT.has_point(pos) and shop_page < page_total - 1:
		shop_page += 1
		shop_fx_index = -1
		_market_select_page_first()
		if not shop_showcases.is_empty():
			_build_shop_showcases()
		notice = ""
		_fx_page_ping(MARKET_PAGE_NEXT_RECT.get_center(), GOLD, 72.0)
		return

	var sale := _shop_page_items()
	for slot in range(sale.size()):
		var slot_rect := _market_slot_rect(slot)
		if not slot_rect.has_point(pos):
			continue
		var item: Dictionary = sale[slot]
		shop_selected_relic_id = str(item.get("id", ""))
		notice = ""
		return

	if not _market_detail_buy_rect().has_point(pos):
		return
	var selected_slot := _market_selected_slot(sale)
	if selected_slot < 0:
		return
	var selected_item: Dictionary = sale[selected_slot]
	var selected_id := str(selected_item.get("id", ""))
	var offer_state := _market_offer_state(selected_item)
	if offer_state == "owned":
		notice = "You already own this relic."
		return
	if offer_state == "need_coins":
		notice = "Not enough coins."
		return
	if offer_state == "saving_disabled":
		notice = "Saving is blocked; purchases are temporarily unavailable."
		return
	var outcome: Dictionary = game.purchase_artifact(selected_id)
	if outcome["ok"]:
		notice = "%s acquired and saved for %d coins." % [
			str(outcome["item"]["name"]), int(outcome["item"].get("price", 0))
		]
		shop_fx_index = selected_slot if not game.reduced_motion else -1
		shop_fx_t = 0.0
		var purchase_center := _market_slot_rect(selected_slot).get_center()
		var relic_tint: Color = RARITY_COLORS.get(str(outcome["item"].get("rarity", "common")), GOLD)
		_fx_page_ping(purchase_center, relic_tint, 126.0)
		_fx_page_spend(purchase_center, int(outcome["item"].get("price", 0)), 6)
	else:
		notice = str(outcome["error"])


# --- Market showcase --------------------------------------------------------

func _shop_sale_ids() -> Array:
	var ids := []
	for artifact in GAME_STATE.ARTIFACTS:
		if int(artifact.get("price", 0)) > 0:
			ids.append(str(artifact["id"]))
	return ids

func _shop_sale_items() -> Array:
	var sale: Array = []
	for artifact in GAME_STATE.ARTIFACTS:
		if int(artifact.get("price", 0)) > 0:
			sale.append(artifact)
	sale.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var rank_a := GAME_STATE.RARITY_ORDER.find(str(a.get("rarity", "common")))
		var rank_b := GAME_STATE.RARITY_ORDER.find(str(b.get("rarity", "common")))
		if rank_a == rank_b:
			return str(a.get("name", "")) < str(b.get("name", ""))
		return rank_a < rank_b)
	return sale


func _shop_rarity_counts(sale: Array) -> Dictionary:
	var counts := {}
	for rarity in GAME_STATE.RARITY_ORDER:
		counts[str(rarity)] = 0
	for item_value in sale:
		var item: Dictionary = item_value
		var rarity := str(item.get("rarity", "common"))
		counts[rarity] = int(counts.get(rarity, 0)) + 1
	return counts


func _shop_page_items() -> Array:
	# Three offers per page, ordered by the live rarity ladder for detail review.
	var sale := _shop_sale_items()
	var start := shop_page * MARKET_PAGE_SIZE
	return sale.slice(start, mini(start + MARKET_PAGE_SIZE, sale.size()))


func _build_shop_showcases() -> void:
	# Three pedestal vignettes per market page: shared GLB plinth, billboarded relic icon.
	for old_view in shop_showcases:
		(old_view["view"] as Node).queue_free()
	shop_showcases.clear()
	var page_items := _shop_page_items()
	for tier in range(mini(3, page_items.size())):
		var view := SubViewport.new()
		view.size = Vector2i(240, 240)
		# Every relic showcase owns its 3D world. Sharing the parent World3D
		# makes the three billboards overlap and all render the first relic.
		view.own_world_3d = true
		view.transparent_bg = true
		view.render_target_update_mode = SubViewport.UPDATE_DISABLED
		add_child(view)
		var scene_root := Node3D.new()
		view.add_child(scene_root)
		var spin := Node3D.new()
		scene_root.add_child(spin)
		var pedestal_root: Node3D = null
		var pedestal_material := StandardMaterial3D.new()
		pedestal_material.albedo_color = Color("1b2a31")
		pedestal_material.roughness = 0.84
		pedestal_material.metallic = 0.08
		pedestal_material.vertex_color_use_as_albedo = false
		var pedestal_scene := PEDESTAL
		if pedestal_scene is PackedScene:
			var instance: Node = pedestal_scene.instantiate()
			if instance is Node3D:
				var plinth := instance as Node3D
				pedestal_root = plinth
				if plinth is MeshInstance3D:
					(plinth as MeshInstance3D).material_override = pedestal_material
				for mesh_value in plinth.find_children("*", "MeshInstance3D", true, false):
					var plinth_mesh := mesh_value as MeshInstance3D
					if plinth_mesh != null:
						plinth_mesh.material_override = pedestal_material
				spin.add_child(plinth)
				var bounds := _node_bounds(plinth)
				var longest: float = maxf(bounds.size.x, maxf(bounds.size.y, bounds.size.z))
				if longest > 0.001:
					var factor := 1.7 / longest
					plinth.scale = Vector3.ONE * factor
					bounds = _node_bounds(plinth)
					plinth.position.x -= bounds.position.x + bounds.size.x * 0.5
					plinth.position.y -= bounds.position.y
					plinth.position.z -= bounds.position.z + bounds.size.z * 0.5
		var icon_quad := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2(1.15, 1.15)
		icon_quad.mesh = quad
		var icon_id := str(page_items[tier]["id"])
		var icon_mat := StandardMaterial3D.new()
		icon_mat.albedo_texture = _relic_icon(icon_id, ICONS["shop"])
		icon_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		icon_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		icon_quad.material_override = icon_mat
		icon_quad.position = Vector3(0, 1.3, 0)
		spin.add_child(icon_quad)
		var camera := Camera3D.new()
		camera.position = Vector3(0, 1.45, 3.1)
		camera.rotation_degrees = Vector3(-7, 0, 0)
		camera.fov = 45.0
		view.add_child(camera)
		camera.current = true
		_begin_light_group(0)
		var warm := _make_omni_light(Color("ffd9a0"), 1.3, 4.6, Vector3(1.6, 2.2, 1.6))
		warm.name = "MarketWarmKey"
		view.add_child(warm)
		var cool := _make_omni_light(Color("7ec8de"), 0.9, 4.4, Vector3(-1.7, 2.4, -1.2))
		cool.name = "MarketCoolFill"
		view.add_child(cool)
		shop_showcases.append({
			"view": view,
			"spin": spin,
			"icon_id": icon_id,
			"icon_material": icon_mat,
			"pedestal_root": pedestal_root,
			"pedestal_material": pedestal_material,
			"warm_light": warm,
			"cool_light": cool,
		})
	_viewport_sync_key = ""

func _update_shop(delta: float) -> void:
	if modal != "shop" or shop_tab != "relics":
		return
	for i in range(shop_showcases.size()):
		var showcase: Dictionary = shop_showcases[i]
		var spin: Node3D = showcase["spin"]
		if spin != null and not game.reduced_motion:
			spin.rotation.y += delta * (0.5 + 0.15 * float(i))
			spin.position.y = sin(elapsed * 1.6 + float(i) * 2.1) * 0.06

func _update_shop_fx(delta: float) -> void:
	if game.reduced_motion:
		shop_fx_index = -1
		shop_fx_t = 0.0
		return
	if shop_fx_index >= 0:
		shop_fx_t += delta
		if shop_fx_t >= 0.9:
			shop_fx_index = -1
			shop_fx_t = 0.0

func _update_sparring_ready_fx() -> void:
	if game == null:
		return
	game._ensure_sparring()
	for i in range(GAME_STATE.SPARRING_SLOT_COSTS.size()):
		var ready := game.sparring_ready(i)
		var was_ready := bool(sparring_ready_seen.get(i, ready))
		if ready and not was_ready and modal == "sparring":
			var center := _sparring_slot_rect(i).get_center()
			if not game.reduced_motion:
				_fx_page_reward(center, GOLD, "gold")
			if fx != null:
				# FloatText parks itself without rise/pop under reduced motion, so
				# the completion state still gets a brief, readable confirmation.
				fx.float_text(_page_fx_pos(center), "DRILL READY", GOLD, 15)
		sparring_ready_seen[i] = ready

# --- Summon 2D portal sprites: rarity art plus native choreography -----------

func _build_summon_portal_viewport() -> void:
	if summon_viewport != null:
		return
	# One small transparent 2D viewport renders only the animated aperture and
	# its bounded effects. The approved background supplies the actual gate frame.
	summon_viewport = SubViewport.new()
	_viewport_sync_key = ""
	summon_viewport.size = SUMMON_PORTAL_VIEWPORT_SIZE
	summon_viewport.transparent_bg = true
	summon_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(summon_viewport)
	summon_portal_viewport_root = Node2D.new()
	summon_portal_viewport_root.name = "SummonApertureEffects"
	summon_viewport.add_child(summon_portal_viewport_root)

	var shaft := Sprite2D.new()
	shaft.name = "ApertureLightShaft2D"
	shaft.texture = LIGHT_SHAFT
	shaft.position = Vector2(260.0, 260.0)
	shaft.scale = Vector2(0.36, 0.56)
	shaft.modulate = Color("a7d5d0", 0.07)
	summon_portal_viewport_root.add_child(shaft)

	summon_portal_glow = Sprite2D.new()
	summon_portal_glow.name = "ApertureAura2D"
	summon_portal_glow.position = SUMMON_PORTAL_VIEW_CENTER
	summon_portal_glow.scale = Vector2.ONE * 0.52
	summon_portal_viewport_root.add_child(summon_portal_glow)

	summon_portal_surface = ColorRect.new()
	summon_portal_surface.name = "IntegratedApertureFlow"
	summon_portal_surface.position = Vector2.ZERO
	summon_portal_surface.size = Vector2(SUMMON_PORTAL_VIEWPORT_SIZE)
	summon_portal_surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
	summon_portal_surface_material = ShaderMaterial.new()
	summon_portal_surface_material.shader = SUMMON_APERTURE_SHADER
	summon_portal_surface.material = summon_portal_surface_material
	summon_portal_viewport_root.add_child(summon_portal_surface)

	# A broad additive radial texture acts as local emissive bloom over the
	# aperture; it stays inside this small viewport and follows tier glow bounds.
	summon_portal_bloom = Sprite2D.new()
	summon_portal_bloom.name = "ApertureEmissiveBloom2D"
	summon_portal_bloom.centered = true
	summon_portal_bloom.texture = WORLD_LIGHT
	var bloom_material := CanvasItemMaterial.new()
	bloom_material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	summon_portal_bloom.material = bloom_material
	summon_portal_bloom.position = SUMMON_PORTAL_VIEW_CENTER
	summon_portal_bloom.scale = Vector2.ONE * 2.3
	summon_portal_bloom.modulate = Color("8bd5ef", 0.08)
	summon_portal_viewport_root.add_child(summon_portal_bloom)

	# C++ advances rarity-tinted ring motion and a bounded sprite-mote pool.
	for i in range(3):
		var ring := Sprite2D.new()
		ring.name = "PortalOrbitSprite_%d" % i
		ring.centered = true
		ring.texture = FX_RING
		ring.position = SUMMON_PORTAL_VIEW_CENTER
		ring.scale = Vector2.ONE * (0.30 + float(i) * 0.035)
		ring.modulate = Color("78ce9b", 0.18)
		summon_portal_rings.append(ring)
		summon_portal_viewport_root.add_child(ring)
	for i in range(24):
		var mote := Sprite2D.new()
		mote.name = "PortalMoteSprite_%02d" % i
		mote.centered = true
		mote.texture = FX_SPARK
		mote.scale = Vector2.ONE * 0.055
		mote.modulate = Color("78ce9b", 0.2)
		mote.visible = false
		summon_portal_particles.append(mote)
		summon_portal_viewport_root.add_child(mote)

	_apply_summon_portal_profile()
	_update_summon_portal(0.0)
