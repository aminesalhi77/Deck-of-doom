// UNVERIFIED PORT of scripts/desktop.gd
// Source: lines 1-746 of 12431
// Chunk: D1a
// Gaps in this chunk: preload resources mapped to GD.Load; script preloads mapped to C# type aliases; untyped state and nested collections mapped to Godot.Collections.Dictionary/Array with inferred Variant conversions; Godot API mappings are unverified.
using Godot;
using System;
using System.Collections.Generic;
using System.Linq;
using GdArray = Godot.Collections.Array;
using GdDictionary = Godot.Collections.Dictionary;
using FX_DIRECTOR = FxDirector;
using GAME_STATE = GameState;
using UI_DESIGN_SYSTEM = UiDesignSystem;
using WORLD_ATLAS_STAGE = WorldAtlasStage;

public partial class Desktop : Hub
{
	// Landscape interface. Combat and persistence are shared with the hub models.
	// All coordinates use the 1920 x 1080 design canvas.

	protected static readonly Dictionary<string, Texture2D> CARD_FRAMES = new()
	{
		["hero-common"] = GD.Load<Texture2D>("res://assets/cards/frames/hero-common.png"),
		["hero-uncommon"] = GD.Load<Texture2D>("res://assets/cards/frames/hero-uncommon.png"),
		["hero-rare"] = GD.Load<Texture2D>("res://assets/cards/frames/hero-rare.png"),
		["hero-epic"] = GD.Load<Texture2D>("res://assets/cards/frames/hero-epic.png"),
		["hero-legendary"] = GD.Load<Texture2D>("res://assets/cards/frames/hero-legendary.png"),
		["unit-common"] = GD.Load<Texture2D>("res://assets/cards/frames/unit-common.png"),
		["unit-uncommon"] = GD.Load<Texture2D>("res://assets/cards/frames/unit-uncommon.png"),
		["unit-rare"] = GD.Load<Texture2D>("res://assets/cards/frames/unit-rare.png"),
		["unit-epic"] = GD.Load<Texture2D>("res://assets/cards/frames/unit-epic.png"),
		["unit-legendary"] = GD.Load<Texture2D>("res://assets/cards/frames/unit-legendary.png"),
	};
	protected const string BATTLE_BACKDROP_PATH = "res://assets/production/battle/battle-backdrop-source.png";
	protected static readonly Texture2D RALLY_ICON = GD.Load<Texture2D>("res://assets/production/battle/icon-rally.png");
	protected static readonly Texture2D FX_SLASH = GD.Load<Texture2D>("res://assets/production/battle/fx-slash.png");
	protected static readonly Texture2D STAR_ICON = GD.Load<Texture2D>("res://assets/ui/icons/rank-star.png");
	protected static readonly Texture2D FX_SHOCKWAVE = GD.Load<Texture2D>("res://assets/production/fx/fx-shockwave.png");
	protected static readonly Texture2D FX_RUNE_MOTE = GD.Load<Texture2D>("res://assets/production/fx/fx-rune-mote.png");
	protected static readonly Texture2D FX_BEAM = GD.Load<Texture2D>("res://assets/production/fx/fx-beam.png");
	protected static readonly Dictionary<string, Texture2D> FX_FLARE = new()
	{
		["uncommon"] = GD.Load<Texture2D>("res://assets/production/fx/fx-flare-uncommon.png"),
		["rare"] = GD.Load<Texture2D>("res://assets/production/fx/fx-flare-rare.png"),
		["epic"] = GD.Load<Texture2D>("res://assets/production/fx/fx-flare-epic.png"),
		["legendary"] = GD.Load<Texture2D>("res://assets/production/fx/fx-flare-legendary.png"),
	};
	protected static readonly Texture2D CARD_BACK = GD.Load<Texture2D>("res://assets/production/fx/fx-card-back.png");
	// The approved world plates already contain their own monumental gateways.
	// Keep each aperture's mask and floor-reflection anchors in source-image space;
	// a small 2D shader viewport animates only the opening, never a second gate.
	protected static readonly Vector2 SUMMON_WORLD_SOURCE_SIZE = new(1376.0f, 768.0f);
	protected static readonly GdDictionary SUMMON_WORLD_PROFILES_BY_RARITY = new()
	{
		["uncommon"] = new GdDictionary
		{
			["path"] = "res://assets/production/summon/backgrounds/verdant-uncommon.png",
			["aperture_center"] = new Vector2(689.0f, 410.0f), ["aperture_size"] = new Vector2(180.0f, 312.0f),
			["aperture_shape"] = 0.0f, ["reflection_center"] = new Vector2(689.0f, 613.0f),
			["reflection_size"] = new Vector2(390.0f, 82.0f),
		},
		["rare"] = new GdDictionary
		{
			["path"] = "res://assets/production/summon/backgrounds/azure-rare.png",
			["aperture_center"] = new Vector2(688.0f, 372.0f), ["aperture_size"] = new Vector2(236.0f, 266.0f),
			["aperture_shape"] = 0.0f, ["reflection_center"] = new Vector2(688.0f, 562.0f),
			["reflection_size"] = new Vector2(430.0f, 92.0f),
		},
		["epic"] = new GdDictionary
		{
			["path"] = "res://assets/production/summon/backgrounds/violet-epic.png",
			["aperture_center"] = new Vector2(688.0f, 354.0f), ["aperture_size"] = new Vector2(238.0f, 252.0f),
			["aperture_shape"] = 0.76f, ["reflection_center"] = new Vector2(688.0f, 548.0f),
			["reflection_size"] = new Vector2(410.0f, 86.0f),
		},
		["legendary"] = new GdDictionary
		{
			["path"] = "res://assets/production/summon/backgrounds/prismatic-legendary.png",
			["aperture_center"] = new Vector2(690.0f, 369.0f), ["aperture_size"] = new Vector2(138.0f, 142.0f),
			["aperture_shape"] = 1.0f, ["reflection_center"] = new Vector2(690.0f, 494.0f),
			["reflection_size"] = new Vector2(370.0f, 76.0f),
		},
	};
	protected static readonly Shader SUMMON_APERTURE_SHADER = GD.Load<Shader>("res://shaders/summon_aperture.gdshader");
	protected static readonly Dictionary<string, int> SUMMON_PORTAL_TIER_BY_RARITY = new()
	{
		["uncommon"] = 0,
		["rare"] = 1,
		["epic"] = 2,
		["legendary"] = 3,
	};
	protected static readonly PackedScene DOOM_CHEST = GD.Load<PackedScene>("res://assets/production/models/doom-chest.glb");
	protected static readonly Texture2D BUTTON_PRIMARY_PRESSED = GD.Load<Texture2D>("res://assets/ui/buttons/primary-pressed.png");
	protected static readonly Texture2D BUTTON_SECONDARY_PRESSED = GD.Load<Texture2D>("res://assets/ui/buttons/secondary-pressed.png");
	protected static readonly Texture2D BUTTON_PRIMARY_ORNATE = GD.Load<Texture2D>("res://assets/ui/buttons/primary-ornate.png");
	protected static readonly Texture2D BUTTON_SECONDARY_ORNATE = GD.Load<Texture2D>("res://assets/ui/buttons/secondary-ornate.png");
	protected static readonly Texture2D WORLD_NAV_FRAME = GD.Load<Texture2D>("res://assets/production/navigation/button-idle.png");
	protected static readonly Texture2D CHEST_CLOSED = GD.Load<Texture2D>("res://assets/production/fx/chest-closed.png");
	protected static readonly Texture2D CHEST_OPEN = GD.Load<Texture2D>("res://assets/production/fx/chest-open.png");
	protected static readonly Dictionary<string, Texture2D> MEDALS = new()
	{
		["bronze"] = GD.Load<Texture2D>("res://assets/ui/medals/medal-bronze.png"),
		["silver"] = GD.Load<Texture2D>("res://assets/ui/medals/medal-silver.png"),
		["gold"] = GD.Load<Texture2D>("res://assets/ui/medals/medal-gold.png"),
	};
	// Page-only illustration paths stay out of the boot preload graph; drawing requests each texture asynchronously with a shared fallback.
	protected const string TOWN_HALL_PATH = "res://assets/production/town/town-hall-source.png";
	protected const string VAULT_BG_PATH = "res://assets/production/vault/vault-backdrop-source.png";
	protected const string ARTIFACT_ARCHIVE_BG_PATH = "res://assets/production/vault/artifact-archive-backdrop.png";
	protected const string CAMPAIGN_WORLDMAP_PATH = "res://assets/production/campaign/ashen-road-worldmap.png";
	protected static readonly Dictionary<string, string> CAMPAIGN_ROUTE_BACKDROP_PATHS = new()
	{
		["CITY"] = "res://assets/production/campaign/routes/city-route-backdrop.png",
		["WASTELAND"] = "res://assets/production/campaign/routes/wasteland-route-backdrop.png",
		["FOREST"] = "res://assets/production/campaign/routes/forest-route-backdrop.png",
		["DESERT"] = "res://assets/production/campaign/routes/desert-route-backdrop.png",
		["MOUNTAIN"] = "res://assets/production/campaign/routes/mountain-route-backdrop.png",
		["SWAMP"] = "res://assets/production/campaign/routes/swamp-route-backdrop.png",
		["TEMPLE"] = "res://assets/production/campaign/routes/temple-route-backdrop.png",
		["CRYPT"] = "res://assets/production/campaign/routes/crypt-route-backdrop.png",
		["ISLAND"] = "res://assets/production/campaign/routes/island-route-backdrop.png",
		["ABYSS"] = "res://assets/production/campaign/routes/abyss-route-backdrop.png",
	};
	// Presentation-only campaign preview art. Combat roster identity/stats stay in
	// game_state/battle; existing biome-themed portraits replace the repeated
	// generic silhouette only in the route-detail preview.
	protected static readonly GdDictionary CAMPAIGN_ENEMY_PREVIEW_PROFILES = new()
	{
		["CITY"] = new GdDictionary
		{
			["melee"] = new GdArray { "guard", "veteran", "gargoyle", "clockwork_sentry", "iron_scarecrow" },
			["ranged"] = new GdArray { "crossbow_captain", "archer", "storm_archer" },
		},
		["WASTELAND"] = new GdDictionary
		{
			["melee"] = new GdArray { "dune_bandit", "ash_hyena", "cactus_brute", "dune_wight", "sulfur_fiend" },
			["ranged"] = new GdArray { "cinder_slinger", "sand_vulture", "night_arrow" },
		},
		["FOREST"] = new GdDictionary
		{
			["melee"] = new GdArray { "thorn_beast", "mossback", "antler_wraith", "iron_pangolin", "bunyip" },
			["ranged"] = new GdArray { "venom_archer", "bowyer", "glimmerfae" },
		},
		["DESERT"] = new GdDictionary
		{
			["melee"] = new GdArray { "dune_bandit", "mirage_blade", "sandwyrm", "lamassu", "cactus_brute" },
			["ranged"] = new GdArray { "sand_vulture", "night_arrow", "slinger" },
		},
		["MOUNTAIN"] = new GdDictionary
		{
			["melee"] = new GdArray { "peak_raider", "glacier_rhino", "frost_mammoth", "storm_lancer", "griffin" },
			["ranged"] = new GdArray { "storm_archer", "frost_archer", "storm_slinger" },
		},
		["SWAMP"] = new GdDictionary
		{
			["melee"] = new GdArray { "fen_knight", "mire_hog", "mire_toad", "kelpie", "bog_body" },
			["ranged"] = new GdArray { "spore_hag", "jorogumo", "leech_mother" },
		},
		["TEMPLE"] = new GdDictionary
		{
			["melee"] = new GdArray { "noh_mask", "veiled_fist", "taotie", "anubis", "veiled_lance" },
			["ranged"] = new GdArray { "sightless_sage", "celestial_loong", "sunwing_gryphon" },
		},
		["CRYPT"] = new GdDictionary
		{
			["melee"] = new GdArray { "grave_duelist", "grave_lancer", "crypt_djinn", "grave_jackal", "fossil_knight" },
			["ranged"] = new GdArray { "yurei", "shade_stalker", "howl_spectre" },
		},
		["ISLAND"] = new GdDictionary
		{
			["melee"] = new GdArray { "dock_brawler", "coral_revenant", "salt_reaver", "trench_stalker", "drowned_colossus" },
			["ranged"] = new GdArray { "hadal_eel", "tide_wraith", "moray_titan" },
		},
		["ABYSS"] = new GdDictionary
		{
			["melee"] = new GdArray { "leviathan", "scylla", "umbral_devourer", "dagon", "hull_horror" },
			["ranged"] = new GdArray { "abyss_phantom", "abzu", "pazuzu" },
		},
	};
	protected static readonly Texture2D FX_STAR_RAYS = GD.Load<Texture2D>("res://assets/production/fx/fx-star-rays.png");
	protected static readonly PackedScene RECORDS_MEDALLION = GD.Load<PackedScene>("res://assets/production/models/records-medallion.glb");
	protected const string ARENA_BG_PATH = "res://assets/production/arena/arena-source.png";
	protected static readonly PackedScene ARENA_TOTEM = GD.Load<PackedScene>("res://assets/production/models/arena-totem.glb");
	protected const string MARKET_HALL_BG_PATH = "res://assets/production/shop/market-hall-backdrop.png";
	protected const string SPARRING_YARD_PATH = "res://assets/production/sparring/sparring-yard-backdrop.png";
	protected static readonly Texture2D SPARRING_TRAINING_STAND = GD.Load<Texture2D>("res://assets/production/sparring/training-stand.png");
	protected const string STORE_FRONT_PATH = "res://assets/production/store/store-front-source.png";
	protected static readonly Texture2D FX_COINS = GD.Load<Texture2D>("res://assets/production/fx/fx-coins.png");
	protected static readonly PackedScene PEDESTAL = GD.Load<PackedScene>("res://assets/production/models/octagonal-pedestal-blockout.glb");
	protected static readonly Dictionary<string, Color> RARITY_COLORS = new()
	{
		["common"] = new Color("a9b9c5"),
		["uncommon"] = new Color("78ce9b"),
		["rare"] = new Color("66c9e8"),
		["epic"] = new Color("c28fea"),
		["legendary"] = new Color("f2c775"),
	};
	// Attack-effect palette: the element colour thrown by a strike's C++
	// ImpactBurst shower ("" = neutral/physical steel).
	protected static readonly Dictionary<string, Color> ATTACK_TINT = new()
	{
		[""] = new Color("dfe7ee"),
		["fire"] = new Color("ff9a4d"),
		["frost"] = new Color("87dce5"),
		["poison"] = new Color("8fd376"),
		["lightning"] = new Color("ffe08a"),
	};
	protected static readonly Dictionary<string, Texture2D> NAV_ICONS = new()
	{
		["town"] = GD.Load<Texture2D>("res://assets/production/navigation/ready/icon-world.png"),
		["deck"] = GD.Load<Texture2D>("res://assets/production/navigation/ready/icon-deck.png"),
		["summon"] = GD.Load<Texture2D>("res://assets/ui/icons/summon.png"),
		["sparring"] = GD.Load<Texture2D>("res://assets/ui/icons/forge.png"),
		["shop"] = GD.Load<Texture2D>("res://assets/ui/icons/shop.png"),
		["inventory"] = GD.Load<Texture2D>("res://assets/production/navigation/ready/icon-inventory.png"),
	};
	protected const string DECK_ARCHIVE_BACKDROP_PATH = "res://assets/production/deck/collection-hall-backdrop.png";
	protected static readonly Rect2 SUMMON_WORLD_BACKDROP_BASE = new(50.0f, -16.0f, 2000.0f, 1112.0f);
	// Tier-authored 2D palette and ambience. C++ computes bounded particle/ring
	// timing; this table remains presentation-only and has no game-state inputs.
	protected static readonly GdDictionary SUMMON_PORTAL_PROFILES = new()
	{
		["verdant"] = new GdDictionary
		{
			["motif"] = "leaf", ["accent"] = "a4d98a", ["secondary"] = "68b98a", ["warm"] = "d2c995", ["inner"] = "7ec69d",
			["orbit_speed"] = 0.32f, ["ambient_count"] = 14, ["mote_speed"] = 0.46f, ["surface_speed"] = 0.78f,
		},
		["azure"] = new GdDictionary
		{
			["motif"] = "crystal", ["accent"] = "8bd5ef", ["secondary"] = "5ca8df", ["warm"] = "a9d9ff", ["inner"] = "6ec8e8",
			["orbit_speed"] = 0.44f, ["ambient_count"] = 18, ["mote_speed"] = 0.34f, ["surface_speed"] = 0.96f,
		},
		["violet"] = new GdDictionary
		{
			["motif"] = "sigil", ["accent"] = "c19add", ["secondary"] = "9d69c4", ["warm"] = "d5acd2", ["inner"] = "a576d0",
			["orbit_speed"] = 0.56f, ["ambient_count"] = 12, ["mote_speed"] = 0.58f, ["surface_speed"] = 1.12f,
		},
		["rainbow"] = new GdDictionary
		{
			["motif"] = "prism", ["accent"] = "e6c781", ["secondary"] = "92d7db", ["warm"] = "f1dfb1", ["inner"] = "b3a7d7",
			["orbit_speed"] = 0.68f, ["ambient_count"] = 20, ["mote_speed"] = 0.68f, ["surface_speed"] = 1.30f,
		},
	};
	protected static readonly Dictionary<string, Texture2D> SUMMON_PORTAL_GLOWS = new()
	{
		["verdant"] = GD.Load<Texture2D>("res://assets/production/fx/fx-glow-green.png"),
		["azure"] = GD.Load<Texture2D>("res://assets/production/fx/fx-glow-blue.png"),
		["violet"] = GD.Load<Texture2D>("res://assets/production/fx/fx-glow-violet.png"),
		["rainbow"] = GD.Load<Texture2D>("res://assets/production/fx/fx-glow-gold.png"),
	};
	protected static readonly Rect2 SUMMON_POOL_WINDOW = new(195, 484, 1790, 350);
	protected static readonly Rect2 SUMMON_POOL_ODDS_HEADER_RECT = new(262, 568, 760, 22);
	protected static readonly Rect2 SUMMON_POOL_HINT_HEADER_RECT = new(1138, 568, 820, 22);
	protected const int SUMMON_POOL_CHANCE_FONT_SIZE = 14;
	protected const int SUMMON_POOL_COUNT_FONT_SIZE = 12;
	protected const int SUMMON_POOL_HINT_FONT_SIZE = 12;
	protected const int SUMMON_POOL_SUMMARY_FONT_SIZE = 12;
	protected const int SUMMON_IDLE_KEYBOARD_HINT_FONT_SIZE = 12;
	protected static readonly Rect2 SUMMON_IDLE_KEYBOARD_HINT_RECT = new(610, 930, 1000, 18);
	// The Summon concept is authored at 1600 x 900. Map that reference space back
	// into this page's 1920 x 1080 design coordinates after PAGE_CENTER_OFFSET.
	protected const float SUMMON_REFERENCE_SCALE = 1.2f;
	protected static readonly Vector2 SUMMON_REFERENCE_OFFSET = new(130.0f, 0.0f);
	protected static readonly Rect2 SUMMON_PULL_ONE_REFERENCE_RECT = new(576.0f, 690.0f, 188.0f, 48.0f);
	protected static readonly Rect2 SUMMON_PULL_TEN_REFERENCE_RECT = new(790.0f, 690.0f, 198.0f, 48.0f);
	protected static readonly Rect2 SUMMON_POOL_OPEN_RECT = new(290, 832, 300, 52);
	protected static readonly Rect2 SUMMON_POOL_CLOSE_RECT = new(1941, 494, 42, 40);
	protected static readonly Rect2 SUMMON_POOL_KEYBOARD_HINT_RECT = new(235, 810, 1710, 16);
	protected static readonly Rect2 SUMMON_REVEAL_SKIP_RECT = new(1440, 866, 190, 50);
	protected static readonly Rect2 SUMMON_REVEAL_CLOSE_RECT = new(940, 866, 300, 56);
	protected static readonly Rect2 SUMMON_REVEAL_STATUS_RECT = new(590, 224, 1000, 20);
	protected static readonly Rect2 SUMMON_RESULTS_KEYBOARD_HINT_RECT = new(660, 930, 800, 16);
	protected static readonly Vector2i SUMMON_PORTAL_VIEWPORT_SIZE = new(520, 520);
	protected static readonly Vector2 SUMMON_PORTAL_VIEW_CENTER = new(260.0f, 260.0f);
	protected const float PREVIEW_SHADOW_BIAS = 0.04f;
	protected const float PREVIEW_SHADOW_NORMAL_BIAS = 0.20f;
	protected const float PREVIEW_SHADOW_OPACITY = 0.52f;
	protected const float PREVIEW_SHADOW_BLUR = 0.70f;
	protected const float PREVIEW_DIRECTIONAL_SHADOW_MAX_DISTANCE = 12.0f;
	protected static readonly Dictionary<string, Texture2D> SUMMON_SIGILS = new()
	{
		["verdant"] = GD.Load<Texture2D>("res://assets/ui/kit/sigil-verdant.svg"),
		["azure"] = GD.Load<Texture2D>("res://assets/ui/kit/sigil-azure.svg"),
		["violet"] = GD.Load<Texture2D>("res://assets/ui/kit/sigil-violet.svg"),
		["rainbow"] = GD.Load<Texture2D>("res://assets/ui/kit/sigil-rainbow.svg"),
	};
	protected static readonly Texture2D FX_RING = GD.Load<Texture2D>("res://assets/production/fx/fx-ring.png");
	protected static readonly Texture2D FX_SPARK = GD.Load<Texture2D>("res://assets/production/fx/fx-spark.png");
	protected static readonly Texture2D LIGHT_SHAFT = GD.Load<Texture2D>("res://assets/production/fx/light-shaft.png");
	protected static readonly Texture2D LOCK_ICON = GD.Load<Texture2D>("res://assets/ui/icons/locked.png");
	protected static readonly Texture2D BUTTON_PRIMARY = GD.Load<Texture2D>("res://assets/ui/buttons/primary.png");
	protected static readonly Texture2D BUTTON_PRIMARY_HOVER = GD.Load<Texture2D>("res://assets/ui/buttons/primary-hover.png");
	protected static readonly Texture2D BUTTON_SECONDARY = GD.Load<Texture2D>("res://assets/ui/buttons/secondary.png");
	protected static readonly Texture2D BUTTON_SECONDARY_HOVER = GD.Load<Texture2D>("res://assets/ui/buttons/secondary-hover.png");
	protected static readonly Texture2D TEX_RESOURCE_CHIP = GD.Load<Texture2D>("res://assets/ui/kit/resource-chip.svg");
	protected static readonly Texture2D TEX_ORNATE_PANEL = GD.Load<Texture2D>("res://assets/ui/kit/ornate-panel-9.png");
	protected const string RELIC_ICON_DIR = "res://assets/production/equipment/";
	protected static readonly Texture2D WORLD_WILDS = GD.Load<Texture2D>("res://assets/production/world/wilds-panel.png");
	protected static readonly Texture2D WORLD_SETTLEMENT = GD.Load<Texture2D>("res://assets/production/world/settlement-leading-fade.png");
	protected static readonly Texture2D OPENING_SETTLEMENT = GD.Load<Texture2D>("res://assets/production/world/settlement-panel.png");
	protected static readonly Texture2D OPENING_WIND = GD.Load<Texture2D>("res://assets/production/intro/ash-wind.png");
	protected static readonly Texture2D OPENING_SIGIL = GD.Load<Texture2D>("res://assets/production/intro/road-sigil.png");
	// WORLD_CLOUDS, WORLD_RAYS, WORLD_LIGHT and native_atmosphere are inherited from hub.gd.
	protected const float WORLD_OVERLAP = 120.0f;
	// Image coordinates selected from existing illuminated window clusters.
	protected static readonly GdArray WORLD_LANTERNS = new()
	{
		new GdDictionary { { "page", 0 }, { "point", new Vector2(1036, 538) }, { "radius", 42.0f } },
		new GdDictionary { { "page", 1 }, { "point", new Vector2(689, 442) }, { "radius", 46.0f } },
		new GdDictionary { { "page", 1 }, { "point", new Vector2(829, 461) }, { "radius", 40.0f } },
		new GdDictionary { { "page", 1 }, { "point", new Vector2(971, 469) }, { "radius", 42.0f } },
		new GdDictionary { { "page", 1 }, { "point", new Vector2(1084, 485) }, { "radius", 48.0f } },
		new GdDictionary { { "page", 1 }, { "point", new Vector2(982, 338) }, { "radius", 38.0f } },
		new GdDictionary { { "page", 1 }, { "point", new Vector2(1226, 341) }, { "radius", 38.0f } },
		new GdDictionary { { "page", 1 }, { "point", new Vector2(1256, 407) }, { "radius", 42.0f } },
		new GdDictionary { { "page", 1 }, { "point", new Vector2(1129, 209) }, { "radius", 32.0f } },
	};
	// Image-space anchors follow visible water; visual alignment needs renderer review.
	protected static readonly GdArray WATER_GLINTS = new()
	{
		new GdArray { new Vector2(963, 465), new Vector2(894, 517), new Vector2(853, 531), new Vector2(885, 557), new Vector2(949, 570), new Vector2(960, 597), new Vector2(922, 627), new Vector2(826, 649), new Vector2(688, 684), new Vector2(523, 709) },
		new GdArray { new Vector2(305, 464), new Vector2(275, 482), new Vector2(326, 501), new Vector2(371, 523), new Vector2(282, 544), new Vector2(234, 570), new Vector2(260, 596), new Vector2(333, 619), new Vector2(447, 644), new Vector2(564, 660) },
	};
	protected static readonly Rect2 MORE_MENU_BUTTON = new(1600, 985, 130, 64);
	protected static readonly Rect2 MORE_MENU_PANEL = new(1335, 544, 535, 398);
	protected static readonly Rect2 MORE_MENU_CLOSE_RECT = new(1810, 552, 42, 40);
	protected static readonly Rect2 AUDIO_SETTINGS_BUTTON = new(1738, 985, 132, 64);
	protected const int SHELL_FOCUS_MORE = 5;
	protected const int SHELL_FOCUS_AUDIO = 6;
	protected const int SHELL_FOCUS_WORLD = 7;
	protected const int SHELL_FOCUS_COUNT = 7;
	protected static readonly Rect2 SHELL_KEYBOARD_HINT_RECT = new(1265, 1058, 330, 16);
	protected static readonly Rect2 OPENING_SKIP_RECT = new(1722, 72, 158, 48);
	protected static readonly Rect2 OPENING_BEGIN_RECT = new(770, 790, 380, 66);
	protected const double OPENING_TITLE_START = 3.7;
	protected const double OPENING_BEGIN_START = 4.85;
	protected const double OPENING_TOTAL_TIME = 6.3;
	protected const double OPENING_EXIT_TIME = 0.42;
	protected static readonly string[] CODEX_KIND_BUTTONS = { "ALL", "HEROES", "UNITS" };
	protected static readonly string[] CODEX_STATUS_BUTTONS = { "ALL RECORDS", "DISCOVERED", "UNDISCOVERED" };
	protected static readonly Rect2[] CODEX_KIND_RECTS = { new(320, 274, 120, 40), new(448, 274, 120, 40), new(576, 274, 120, 40) };
	protected static readonly Rect2[] CODEX_STATUS_RECTS = { new(945, 274, 170, 40), new(1123, 274, 170, 40), new(1301, 274, 170, 40) };
	protected static readonly Rect2 CODEX_SIDEBAR = new(305, 333, 250, 530);
	protected static readonly Rect2 CODEX_CATEGORY_ALL_RECT = new(315, 370, 230, 34);
	protected static readonly Vector2 CODEX_GRID_ORIGIN = new(575, 344);
	protected static readonly Vector2 CODEX_CARD_SIZE = new(286, 252);
	protected static readonly Vector2 CODEX_CARD_GAP = new(12, 14);
	protected static readonly Rect2 CODEX_DETAIL_PANEL = new(1495, 344, 375, 520);
	protected static readonly Rect2 CODEX_PAGE_BACK = new(1170, 883, 54, 42);
	protected static readonly Rect2 CODEX_PAGE_NEXT = new(1372, 883, 54, 42);
	protected static readonly Rect2 CODEX_SUMMON_BUTTON = new(1530, 799, 305, 44);
	protected const int MARKET_PAGE_SIZE = 3;
	protected static readonly Rect2 MARKET_PAGE_BACK_RECT = new(666, 844, 48, 36);
	protected static readonly Rect2 MARKET_PAGE_NEXT_RECT = new(1008, 844, 48, 36);
	protected static readonly Rect2 MARKET_PAGE_LABEL_RECT = new(728, 844, 260, 36);
	protected static readonly Rect2 MARKET_RELIC_NOTICE_RECT = new(305, 934, 1565, 20);
	protected static readonly Rect2 MARKET_TOKEN_NOTICE_RECT = new(305, 700, 1565, 24);
	protected static readonly Rect2 MARKET_BALANCE_RECT = new(1390, 268, 480, 40);
	protected static readonly Rect2 MARKET_CONTENT_PANEL = new(305, 302, 1565, 608);
	protected static readonly Rect2 MARKET_CATEGORY_PANEL = new(320, 322, 190, 568);
	protected static readonly Rect2 MARKET_CATALOG_PANEL = new(522, 322, 596, 568);
	protected static readonly Rect2 MARKET_DETAIL_PANEL = new(1130, 322, 740, 568);
	protected const string MARKET_CATALOG_TITLE = "RELICS FOR SALE";
	protected const string MARKET_STOCK_TITLE = "MARKET STOCK";
	protected static readonly Rect2 STORE_DAILY_RECT = new(305, 330, 520, 300);
	protected static readonly Rect2 STORE_DAILY_CLAIM_RECT = new(329, 530, 472, 56);
	protected static readonly Rect2 STORE_WEEKLY_RECT = new(860, 330, 520, 300);
	protected static readonly Rect2 STORE_WEEKLY_CLAIM_RECT = new(884, 530, 472, 56);
	protected static readonly Rect2 STORE_SUPPLIES_RECT = new(1415, 330, 475, 300);
	protected static readonly Rect2 STORE_BACK_RECT = new(860, 700, 400, 56);
	protected static readonly Rect2 STORE_NOTICE_RECT = new(500, 790, 1100, 24);
	protected static readonly Rect2 TOWN_NOTICE_RECT = new(305, 926, 1545, 20);
	protected const int INVENTORY_PAGE_SIZE = 12;
	protected const int INVENTORY_GRID_COLUMNS = 3;
	protected static readonly Vector2 INVENTORY_CARD_ORIGIN = new(210, 372);
	protected static readonly Vector2 INVENTORY_CARD_SIZE = new(316, 112);
	protected const float INVENTORY_CARD_STEP = 344.0f;
	protected const float INVENTORY_CARD_ROW_STEP = 121.0f;
	protected static readonly Vector2 INVENTORY_CARD_TITLE_OFFSET = new(62, 4);
	protected static readonly Vector2 INVENTORY_CARD_TITLE_SIZE = new(246, 24);
	protected static readonly Vector2 INVENTORY_CARD_STAR_CENTER_OFFSET = new(31, 15);
	protected const float INVENTORY_CARD_STAR_SIZE = 10.0f;
	protected const float INVENTORY_CARD_STAR_GAP = 2.0f;
	protected static readonly Vector2 INVENTORY_CARD_ICON_OFFSET = new(9, 30);
	protected static readonly Vector2 INVENTORY_CARD_ICON_SIZE = new(48, 48);
	protected static readonly Vector2 INVENTORY_CARD_ABILITY_OFFSET = new(64, 29);
	protected static readonly Vector2 INVENTORY_CARD_BONUS_OFFSET = new(64, 44);
	protected static readonly Vector2 INVENTORY_CARD_INFO_SIZE = new(244, 14);
	protected static readonly Vector2 INVENTORY_CARD_OWNER_OFFSET = new(62, 59);
	protected static readonly Vector2 INVENTORY_CARD_OWNER_SIZE = new(246, 14);
	protected static readonly Vector2 INVENTORY_CARD_OWNER_TEXT_OFFSET = new(66, 60);
	protected static readonly Vector2 INVENTORY_CARD_OWNER_TEXT_SIZE = new(238, 12);
	protected static readonly Vector2 INVENTORY_CARD_SET_OFFSET = new(62, 74);
	protected static readonly Vector2 INVENTORY_CARD_SET_SIZE = new(246, 12);
	protected const int INVENTORY_CARD_SET_FONT_SIZE = 10;
	protected const int INVENTORY_CARD_SET_MIN_FONT_SIZE = 9;
	protected static readonly Vector2 INVENTORY_CARD_EQUIP_OFFSET = new(8, 86);
	protected static readonly Vector2 INVENTORY_CARD_UPGRADE_OFFSET = new(162, 86);
	protected static readonly Vector2 INVENTORY_CARD_ACTION_SIZE = new(146, 22);
	protected static readonly Rect2 INVENTORY_LEDGER_RECT = new(1245, 372, 735, 488);
	protected static readonly string[] INVENTORY_LEDGER_ICONS = { "inventory", "forge", "upgrade", "gold" };
	protected const float INVENTORY_HEADER_LEFT = 210.0f;
	protected static readonly Rect2 INVENTORY_SELECTED_PORTRAIT_RECT = new(338, 254, 70, 82);
	protected static readonly Rect2 INVENTORY_CARD_SELECT_PREVIOUS = new(210, 252, 112, 84);
	protected static readonly Rect2 INVENTORY_CARD_SELECT_NEXT = new(1872, 252, 108, 84);
	protected static readonly Rect2 INVENTORY_FOOTER = new(210, 894, 1770, 54);
	protected static readonly Rect2 INVENTORY_KEYBOARD_HINT_RECT = new(575, 906, 600, 22);
	protected const int INVENTORY_KEYBOARD_HINT_FONT_SIZE = 12;
	protected static readonly Rect2 INVENTORY_PAGE_BACK = new(1718, 898, 50, 44);
	protected static readonly Rect2 INVENTORY_PAGE_NEXT = new(1920, 898, 50, 44);
	protected static readonly Rect2 SPARRING_PICKER_RECT = new(620, 300, 880, 560);
	protected const int SPARRING_PICKER_PAGE_SIZE = 10;
	protected static readonly Rect2 SPARRING_PICKER_PAGE_BACK = new(780, 754, 54, 36);
	protected static readonly Rect2 SPARRING_PICKER_PAGE_NEXT = new(1086, 754, 54, 36);
	protected static readonly Rect2 SPARRING_PICKER_KEYBOARD_HINT_RECT = new(660, 370, 800, 14);
	protected static readonly Rect2 SPARRING_PICKER_CLOSE = new(860, 806, 400, 44);
	protected static readonly Rect2 AUDIO_SETTINGS_PANEL = new(1300, 500, 570, 430);
	protected static readonly Rect2 AUDIO_CLOSE_BUTTON = new(1818, 516, 34, 34);
	protected static readonly Rect2 AUDIO_MUTE_BUTTON = new(1340, 585, 490, 52);
	protected static readonly Rect2 AUDIO_MUSIC_TRACK = new(1455, 698, 330, 8);
	protected static readonly Rect2 AUDIO_MUSIC_HIT = new(1440, 680, 360, 44);
	protected static readonly Rect2 AUDIO_SFX_TRACK = new(1455, 788, 330, 8);
	protected static readonly Rect2 AUDIO_SFX_HIT = new(1440, 770, 360, 44);
	protected static readonly Rect2 AUDIO_MUSIC_FOCUS_RECT = new(1334, 675, 518, 54);
	protected static readonly Rect2 AUDIO_SFX_FOCUS_RECT = new(1334, 765, 518, 54);
	protected static readonly Rect2 AUDIO_TEST_BUTTON = new(1340, 850, 220, 48);
	protected static readonly Rect2 AUDIO_DONE_BUTTON = new(1600, 850, 230, 48);
	protected const int AUDIO_FOCUS_MUTE = 0;
	protected const int AUDIO_FOCUS_MUSIC = 1;
	protected const int AUDIO_FOCUS_SFX = 2;
	protected const int AUDIO_FOCUS_PREVIEW = 3;
	protected const int AUDIO_FOCUS_DONE = 4;
	protected const int AUDIO_FOCUS_CLOSE = 5;
	protected const int AUDIO_FOCUS_COUNT = 6;
	protected const double AUDIO_VOLUME_STEP = 0.05;
	protected static readonly Rect2 RETREAT_STAY_BUTTON = new(655, 553, 285, 68);
	protected static readonly Rect2 RETREAT_LEAVE_BUTTON = new(980, 553, 285, 68);
	protected const int RETREAT_FOCUS_STAY = 0;
	protected const int RETREAT_FOCUS_LEAVE = 1;
	protected const int RETREAT_FOCUS_COUNT = 2;
	protected const int SPARRING_INFO_FOCUS_ACTION = 0;
	protected const int SPARRING_INFO_FOCUS_CLOSE = 1;
	protected const int SPARRING_INFO_FOCUS_COUNT = 2;
	protected static readonly Rect2 RESULTS_CONTINUE_RECT = new(940, 800, 300, 56);
	protected static readonly Rect2 RESULTS_KEYBOARD_HINT_RECT = new(880, 864, 420, 18);
	protected static readonly Rect2 BATTLE_KEYBOARD_HINT_RECT = new(950, 474, 280, 30);
	protected static readonly Rect2 BATTLE_GUIDE_BODY_RECT = new(650, 373, 620, 28);
	protected const float BATTLE_GUIDE_BODY_LINE_STEP = 36.0f;
	protected static readonly Rect2 BATTLE_GUIDE_FIRST_HINT_RECT = new(650, 754, 620, 18);
	protected static readonly Rect2 BATTLE_GUIDE_SECOND_HINT_RECT = new(650, 776, 620, 18);
	protected static readonly string[] BATTLE_GUIDE_RULES =
	{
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
	};

	// The procedural World atlas fills the map field between the World-only shell
	// rails; desktop input pans continuously across its two destination regions.
	protected static readonly Rect2 WORLD_VIEW = new(0, 126, 1920, 832);
	protected static readonly Rect2 WORLD_PAGE_BACK = new(1505, 510, 160, 60);
	protected static readonly Rect2 WORLD_PAGE_NEXT = new(1680, 510, 172, 60);
	protected static readonly Rect2 WORLD_EXPEDITION_PANEL = new(30, 414, 390, 378);
	protected static readonly Rect2 WORLD_EXPEDITION_BUTTON = new(54, 718, 342, 52);
	protected static readonly Dictionary<string, bool> WORLD_UNAVAILABLE_DESTINATIONS = new()
	{
		["treasure"] = true, ["quests"] = true, ["guild"] = true, ["alchemist"] = true,
	};
	// Campaign uses one illustrated world map. PAGE_CENTER_OFFSET shifts this page-
	// space viewport onto the visible World field, so its overview hit bounds stop
	// above the persistent navigation rail rather than extending beneath it.
	protected static readonly Rect2 CAMPAIGN_MAP_VIEW = new(130, 126, 1920, 832);
	protected static readonly Rect2 CAMPAIGN_MAP_SCREEN_RECT = new(188, 126, 1544, 862);
	protected static readonly Vector2 CAMPAIGN_MAP_SOURCE_SIZE = new(1376, 768);
	// Curvature of the world-atlas road between each consecutive biome. These are
	// presentation links only; campaign unlocks still come from GAME_STATE.
	protected static readonly float[] CAMPAIGN_WORLD_ROUTE_BENDS = { 28.0f, -34.0f, 24.0f, -30.0f, 36.0f, -26.0f, 28.0f, -32.0f, 24.0f };
	protected static readonly Rect2 CAMPAIGN_OVERVIEW_HUD_RECT = new(170, 146, 490, 146);
	protected static readonly Rect2 CAMPAIGN_DETAIL_PANEL = new(1534, 150, 436, 786);
	protected static readonly Rect2 CAMPAIGN_FORMATION_STATUS_RECT = new(1568, 636, 364, 18);
	// Keep all nine live enemy identities, strength and attack types visible in
	// the narrow route panel; portrait tiles follow the reference's three-column grid.
	protected const int CAMPAIGN_ENEMY_PREVIEW_COLUMNS = 3;
	protected static readonly Vector2 CAMPAIGN_ENEMY_PREVIEW_TILE_SIZE = new(116.0f, 52.0f);
	protected const float CAMPAIGN_ENEMY_PREVIEW_COLUMN_GAP = 8.0f;
	protected const float CAMPAIGN_ENEMY_PREVIEW_ROW_GAP = 5.0f;
	protected const int CAMPAIGN_ENEMY_PREVIEW_NAME_FONT_SIZE = 11;
	protected const int CAMPAIGN_ENEMY_PREVIEW_STAT_FONT_SIZE = 11;
	protected const int CAMPAIGN_DETAIL_META_FONT_SIZE = 11;
	protected const int CAMPAIGN_DETAIL_BODY_FONT_SIZE = 12;
	protected const int CAMPAIGN_DETAIL_SUPPORT_FONT_SIZE = 11;
	protected const int CAMPAIGN_MAP_META_FONT_SIZE = 11;
	protected const int CAMPAIGN_MAP_NODE_NAME_FONT_SIZE = 12;
	protected const int CAMPAIGN_MAP_BIOME_NAME_FONT_SIZE = 13;
	protected static readonly Rect2 CAMPAIGN_BACK_RECT = new(206, 154, 180, 42);
	protected static readonly Rect2 CAMPAIGN_ENTER_RECT = new(1568, 730, 364, 52);
	protected static readonly Rect2 CAMPAIGN_EVENT_AID_RECT = new(1568, 730, 177, 52);
	protected static readonly Rect2 CAMPAIGN_EVENT_TOLL_RECT = new(1755, 730, 177, 52);
	protected static readonly Rect2 CAMPAIGN_FRONTIER_RECT = new(1568, 798, 364, 44);
	protected static readonly Rect2 CAMPAIGN_EDIT_DECK_RECT = new(1568, 850, 364, 44);
	protected const float CAMPAIGN_NODE_RADIUS = 34.0f;
	protected const float CAMPAIGN_DETAIL_ZOOM = 2.35f;
	protected const float CAMPAIGN_ZOOM_DURATION = 0.62f;
	protected static readonly Dictionary<string, string> CAMPAIGN_KIND_LABELS = new()
	{
		["battle"] = "BATTLE", ["elite"] = "ELITE BATTLE", ["event"] = "TRAVEL EVENT",
		["treasure"] = "TREASURE CACHE", ["rest"] = "REST STOP", ["boss"] = "BIOME GUARDIAN",
	};
	// Hand-drawn screen regions follow the distinct terrain in ashen-road-worldmap.
	// They are authored in source-image pixels so hit areas and glowing borders move
	// together during the biome camera zoom.
	protected static readonly PackedVector2Array[] CAMPAIGN_BIOME_POLYGONS =
	{
		new PackedVector2Array(new[] { new Vector2(0, 238), new Vector2(148, 185), new Vector2(282, 197), new Vector2(365, 245), new Vector2(414, 327), new Vector2(379, 430), new Vector2(300, 500), new Vector2(151, 503), new Vector2(0, 473) }),
		new PackedVector2Array(new[] { new Vector2(0, 0), new Vector2(410, 0), new Vector2(420, 93), new Vector2(378, 150), new Vector2(365, 245), new Vector2(282, 197), new Vector2(148, 185), new Vector2(0, 238) }),
		new PackedVector2Array(new[] { new Vector2(410, 0), new Vector2(685, 0), new Vector2(760, 78), new Vector2(800, 210), new Vector2(748, 324), new Vector2(684, 371), new Vector2(548, 370), new Vector2(457, 326), new Vector2(414, 327), new Vector2(414, 245), new Vector2(378, 150), new Vector2(420, 93) }),
		new PackedVector2Array(new[] { new Vector2(685, 0), new Vector2(1000, 0), new Vector2(1028, 80), new Vector2(1002, 127), new Vector2(934, 168), new Vector2(869, 222), new Vector2(800, 210), new Vector2(760, 78) }),
		new PackedVector2Array(new[] { new Vector2(1000, 0), new Vector2(1376, 0), new Vector2(1376, 372), new Vector2(1240, 424), new Vector2(1118, 394), new Vector2(1043, 307), new Vector2(1002, 127), new Vector2(1028, 80) }),
		new PackedVector2Array(new[] { new Vector2(0, 473), new Vector2(151, 503), new Vector2(300, 500), new Vector2(379, 430), new Vector2(450, 456), new Vector2(492, 531), new Vector2(522, 635), new Vector2(480, 768), new Vector2(0, 768) }),
		new PackedVector2Array(new[] { new Vector2(379, 430), new Vector2(450, 456), new Vector2(492, 531), new Vector2(522, 635), new Vector2(480, 768), new Vector2(655, 768), new Vector2(730, 728), new Vector2(785, 659), new Vector2(852, 573), new Vector2(852, 488), new Vector2(800, 421), new Vector2(748, 371), new Vector2(684, 371), new Vector2(548, 370), new Vector2(457, 326), new Vector2(414, 327) }),
		new PackedVector2Array(new[] { new Vector2(852, 488), new Vector2(952, 425), new Vector2(1060, 456), new Vector2(1128, 518), new Vector2(1120, 628), new Vector2(1060, 768), new Vector2(655, 768), new Vector2(730, 728), new Vector2(785, 659), new Vector2(852, 573) }),
		new PackedVector2Array(new[] { new Vector2(1128, 518), new Vector2(1060, 456), new Vector2(1118, 394), new Vector2(1240, 424), new Vector2(1376, 372), new Vector2(1376, 610), new Vector2(1245, 634), new Vector2(1120, 628) }),
		new PackedVector2Array(new[] { new Vector2(1120, 628), new Vector2(1245, 634), new Vector2(1376, 610), new Vector2(1376, 768), new Vector2(1060, 768) }),
	};
	protected static readonly Vector2[] CAMPAIGN_BIOME_MAP_CENTERS =
	{
		new(180, 360), new(105, 185), new(570, 175), new(860, 105), new(1190, 170),
		new(210, 610), new(635, 555), new(930, 595), new(1215, 495), new(1200, 640),
	};
	// Ten level markers reuse one compact, winding route for each zoomed biome view.
	protected static readonly Vector2[] CAMPAIGN_LEVEL_POSITIONS =
	{
		new(350, 700), new(485, 555), new(485, 815), new(660, 685), new(780, 625),
		new(890, 575), new(1000, 530), new(1110, 480), new(1215, 430), new(1320, 345),
	};
	protected static readonly GdArray NAV_ITEMS = new()
	{
		new GdDictionary { { "id", "" }, { "name", "WORLD" }, { "icon", "town" }, { "key", "1" } },
		new GdDictionary { { "id", "deck" }, { "name", "DECK" }, { "icon", "deck" }, { "key", "2" } },
		new GdDictionary { { "id", "summon" }, { "name", "SUMMON" }, { "icon", "summon" }, { "key", "3" } },
		new GdDictionary { { "id", "shop" }, { "name", "MARKET" }, { "icon", "shop" }, { "key", "4" } },
		new GdDictionary { { "id", "inventory" }, { "name", "ARTIFACTS" }, { "icon", "inventory" }, { "key", "5" } },
	};
	protected static readonly GdArray WORLD_PLACES = new()
	{
		// These first-page anchors follow the supplied full-width World reference:
		// tower and dungeon flank the central Campaign medallion, with Arena/Quests below.
		new GdDictionary { { "id", "treasure" }, { "label", "TREASURE TOWER" }, { "pos", new Vector2(267, 175) }, { "page", 0 } },
		new GdDictionary { { "id", "dungeon" }, { "label", "DUNGEONS" }, { "pos", new Vector2(850, 175) }, { "page", 0 } },
		new GdDictionary { { "id", "campaign" }, { "label", "CAMPAIGN" }, { "pos", new Vector2(569, 375) }, { "page", 0 } },
		new GdDictionary { { "id", "arena" }, { "label", "ARENA" }, { "pos", new Vector2(298, 628) }, { "page", 0 } },
		new GdDictionary { { "id", "quests" }, { "label", "QUESTS" }, { "pos", new Vector2(850, 628) }, { "page", 0 } },
		new GdDictionary { { "id", "town" }, { "label", "TOWN HALL" }, { "pos", new Vector2(200, 165) }, { "page", 1 } },
		new GdDictionary { { "id", "guild" }, { "label", "GUILD" }, { "pos", new Vector2(915, 165) }, { "page", 1 } },
		new GdDictionary { { "id", "forge" }, { "label", "FORGE" }, { "pos", new Vector2(335, 380) }, { "page", 1 } },
		new GdDictionary { { "id", "alchemist" }, { "label", "ALCHEMIST" }, { "pos", new Vector2(800, 380) }, { "page", 1 } },
		new GdDictionary { { "id", "sparring" }, { "label", "SPARRING PIT" }, { "pos", new Vector2(235, 618) }, { "page", 1 } },
		new GdDictionary { { "id", "shop" }, { "label", "MARKET" }, { "pos", new Vector2(900, 618) }, { "page", 1 } },
	};
	protected static readonly GdArray WORLD_ROUTE_LINKS = new()
	{
		new GdArray
		{
			new GdDictionary { { "from", "treasure" }, { "to", "dungeon" }, { "bend", 170.0f } },
			new GdDictionary { { "from", "treasure" }, { "to", "campaign" }, { "bend", 80.0f } },
			new GdDictionary { { "from", "campaign" }, { "to", "dungeon" }, { "bend", -80.0f } },
			new GdDictionary { { "from", "campaign" }, { "to", "arena" }, { "bend", 65.0f } },
			new GdDictionary { { "from", "campaign" }, { "to", "quests" }, { "bend", -65.0f } },
		},
		new GdArray
		{
			new GdDictionary { { "from", "town" }, { "to", "guild" }, { "bend", 150.0f } },
			new GdDictionary { { "from", "town" }, { "to", "forge" }, { "bend", -38.0f } },
			new GdDictionary { { "from", "guild" }, { "to", "alchemist" }, { "bend", 42.0f } },
			new GdDictionary { { "from", "forge" }, { "to", "alchemist" }, { "bend", -90.0f } },
			new GdDictionary { { "from", "forge" }, { "to", "sparring" }, { "bend", -45.0f } },
			new GdDictionary { { "from", "alchemist" }, { "to", "shop" }, { "bend", 45.0f } },
		},
	};
	protected static readonly Vector2 PAGE_CENTER_OFFSET = new(-130, 0);
	protected const int LAZY_TEXTURE_CACHE_LIMIT = 64;
	protected static readonly Texture2D HOLLOW_PORTRAIT = GD.Load<Texture2D>("res://assets/cards/portraits/hollow.png");
	protected const string UNIT_PORTRAIT_DIR = "res://assets/production/units/";
	protected const float BATTLE_FX_ABOVE_GAP = 44.0f;
	protected const float BATTLE_CARD_HEIGHT = 300.0f;
	protected const float BATTLE_SECOND_ROW_Y = 508.0f;
	protected const float BATTLE_RESERVE_COUNT_Y = 816.0f;
	protected const float BATTLE_RESERVE_ICON_Y = 850.0f;
	protected static readonly Vector2 BATTLE_RESERVE_ICON_SIZE = new(60.0f, 84.0f);
	protected const float BATTLE_RESERVE_ICON_STEP = 72.0f;

	protected UI_DESIGN_SYSTEM ui_design_system = new();
	protected bool page_draw_active = false;
	protected int inventory_relic_page = 0; // three large relics per page beside the fixed collection ledger
	protected int sparring_picker_page = 0;
	protected GodotObject native_impact;
	protected GodotObject native_summon_portal_effect = null;
	protected GodotObject native_light_rig = null;
	protected int _fallback_shadow_budget = 0;
	protected int _fallback_shadow_lights_used = 0;
	protected string desktop_message = "";
	protected bool confirm_retreat = false;
	protected bool retreat_keyboard_focus = false;
	protected int retreat_focus_index = RETREAT_FOCUS_STAY;
	protected string pending_route = "";
	protected bool history_open = false;
	protected bool battle_guide_open = false;
	protected bool battle_keyboard_focus = false;
	protected string battle_keyboard_focus_side = "player";
	protected int battle_keyboard_focus_slot = -1;
	protected int battle_keyboard_last_player_slot = -1;
	// Deck screen state
	protected string deck_filter = "all";
	protected int deck_page = 0;
	protected bool deck_keyboard_focus = false;
	protected int deck_focus_index = 0;
	protected bool deck_focus_return_valid = false;
	protected int deck_focus_return_index = 0;
	protected string deck_focus_return_key = "";
	protected float controller_axis_x = 0.0f;
	protected float controller_axis_y = 0.0f;
	protected int controller_axis_direction = (int)Key.None;
	protected int controller_repeat_direction = (int)Key.None;
	protected string controller_repeat_source = "";
	protected float controller_repeat_timer = 0.0f;
	// Card info window (BDe CardInfoPopUp + SkillInfoPopUp + ArtifactInfoPopUp).
	protected bool card_info_open = false;
	protected string card_info_id = "";
	protected bool card_info_skill = false;
	protected string card_info_artifact = "";
	protected int card_info_artifact_page = 0;
	protected bool card_info_keyboard_focus = false;
	protected int card_info_focus_index = 0;
	protected bool card_info_focus_return_valid = false;
	protected int card_info_focus_return_index = 0;
	// Summon presentation state: commits live in game_state; this only plays receipts.
	protected const double SUMMON_CHANNEL_TIME = 0.9;
	protected const double SUMMON_FLASH_TIME = 0.25;
	protected const double SUMMON_REVEAL_STEP = 0.12;
	protected const double SUMMON_SHOCK_TIME = 0.55;
	protected const double SUMMON_FLY_TIME = 0.45;
	protected string summon_phase = "idle";
	protected double summon_phase_t = 0.0;
	protected bool summon_pool_open = false;
	protected bool summon_pool_keyboard_focus = false;
	protected bool summon_results_keyboard_focus = false;
	protected bool summon_idle_keyboard_focus = false;
	protected int summon_idle_focus_index = 0;
	protected bool inventory_keyboard_focus = false;
	protected int inventory_focus_index = 0;
	protected string summon_banner = "verdant"; // selected sigil banner (pass-10 C)
	protected int sparring_pick = -1; // slot awaiting a unit choice (-1 = closed)
	protected int sparring_info = -1; // slot info popup open (BDe UpgradeSlotPopUp)
	protected bool sparring_info_keyboard_focus = false;
	protected int sparring_info_focus_index = SPARRING_INFO_FOCUS_CLOSE;
	protected bool sparring_picker_keyboard_focus = false;
	protected int sparring_picker_focus_index = 0;
	protected GdDictionary sparring_ready_seen = new(); // transition-only ready notices; presentation, not game state
	protected GdDictionary _async_texture_cache = new();
	protected GdDictionary _async_texture_pending = new();
	protected GdDictionary _async_texture_failed = new();
	protected GdDictionary _async_texture_last_use = new();
	protected int _async_texture_clock = 0;
	protected int _async_texture_request_count = 0;
	protected int _async_texture_ready_count = 0;
	protected string _viewport_sync_key = "";

	protected static readonly Dictionary<string, string> ELEMENT_TINTS = new()
	{
		["fire"] = "f2766b", ["frost"] = "8fc6e8", ["lightning"] = "f2d479", ["poison"] = "9fd18a",
	};
	// Batch-1 starter portraits (ART_DIRECTION.md): BDe-style busts, wired with
	// an aspect-cover draw so vertical art never squashes in wide wells.
	protected Texture2D _unit_portrait(string id)
	{
		return _lazy_texture(UNIT_PORTRAIT_DIR + id + ".png", TEX_CARD_FACE);
	}

	protected Texture2D _relic_icon(string id, Texture2D fallback = null)
	{
		Texture2D default_icon = fallback == null ? ICONS["forge"] : fallback;
		return _lazy_texture(RELIC_ICON_DIR + id + ".png", default_icon);
	}

	protected Texture2D _lazy_texture(string path, Texture2D fallback)
	{
		if (_async_texture_cache.ContainsKey(path))
		{
			_touch_lazy_texture(path);
			return _async_texture_cache[path].AsGodotObject() as Texture2D;
		}
		if (_async_texture_failed.ContainsKey(path))
			return fallback;
		if (!_async_texture_pending.ContainsKey(path))
		{
			if (!ResourceLoader.Exists(path))
			{
				_async_texture_failed[path] = true;
				return fallback;
			}
			var request_error = ResourceLoader.LoadThreadedRequest(path, "Texture2D", true);
			if (request_error == Error.Ok || request_error == Error.Busy)
			{
				_async_texture_pending[path] = true;
				_async_texture_request_count += 1;
			}
			else
				_async_texture_failed[path] = true;
		}
		return fallback;
	}

	protected void _touch_lazy_texture(string path)
	{
		_async_texture_clock += 1;
		_async_texture_last_use[path] = _async_texture_clock;
	}

	protected void _trim_lazy_texture_cache()
	{
		while (_async_texture_cache.Count > LAZY_TEXTURE_CACHE_LIMIT)
		{
			var oldest_path = "";
			var oldest_stamp = -1;
			foreach (Variant candidate in _async_texture_cache.Keys)
			{
				var stamp = _async_texture_last_use.GetValueOrDefault(candidate, 0).AsInt32();
				if (oldest_stamp < 0 || stamp < oldest_stamp)
				{
					oldest_stamp = stamp;
					oldest_path = str(candidate);
				}
			}
			if (oldest_path == "")
				break;
			_async_texture_cache.Remove(oldest_path);
			_async_texture_last_use.Remove(oldest_path);
		}
	}

	protected void _poll_async_textures()
	{
		var changed = false;
		foreach (Variant raw_path in _async_texture_pending.Keys)
		{
			var path = str(raw_path);
			var status = ResourceLoader.LoadThreadedGetStatus(path);
			if (status == ResourceLoader.ThreadLoadStatus.Loaded)
			{
				var loaded = ResourceLoader.LoadThreadedGet(path) as Texture2D;
				if (loaded != null)
				{
					_async_texture_cache[path] = loaded;
					_touch_lazy_texture(path);
					_trim_lazy_texture_cache();
					_async_texture_ready_count += 1;
				}
				else
					_async_texture_failed[path] = true;
				_async_texture_pending.Remove(path);
				changed = true;
			}
			else if (status == ResourceLoader.ThreadLoadStatus.Failed || status == ResourceLoader.ThreadLoadStatus.InvalidResource)
			{
				_async_texture_pending.Remove(path);
				_async_texture_failed[path] = true;
			}
		}
		if (changed)
		{
			_refresh_shop_showcase_icons();
			QueueRedraw();
		}
	}

	protected void _refresh_shop_showcase_icons()
	{
		// A lazy request can finish after a Market SubViewport has captured its
		// initial fallback into a StandardMaterial3D. Update those materials too;
		// the 2D offer wells resolve the cache on every draw, but the 3D showcases
		// otherwise keep the placeholder indefinitely.
		foreach (Variant showcase_value in shop_showcases)
		{
			var showcase = showcase_value.AsGodotDictionary();
			var relic_id = str(showcase.GetValueOrDefault("icon_id", ""));
			var icon_material = showcase.GetValueOrDefault("icon_material", default).AsGodotObject() as StandardMaterial3D;
			if (string.IsNullOrEmpty(relic_id) || icon_material == null)
				continue;
			var icon_path = RELIC_ICON_DIR + relic_id + ".png";
			var icon_texture = _async_texture_cache.GetValueOrDefault(icon_path, default).AsGodotObject() as Texture2D;
			if (icon_texture == null || icon_material.AlbedoTexture == icon_texture)
				continue;
			icon_material.AlbedoTexture = icon_texture;
			var view = showcase.GetValueOrDefault("view", default).AsGodotObject() as SubViewport;
			if (view != null && modal == "shop" && shop_tab == "relics")
			{
				// Reduced-motion viewports render once when activated. Re-arm that
				// one frame after changing their material so the cached texture is
				// actually reflected in the displayed viewport texture.
				view.RenderTargetUpdateMode = !game.reduced_motion
					? SubViewport.UpdateMode.Always
					: SubViewport.UpdateMode.Once;
			}
		}
	}

	protected void _draw_art_cover(Texture2D tex, Rect2 rect, Color modulate = default)
	{
		// Aspect-fill crop, biased toward the top so heads stay in frame.
		if (modulate == default)
			modulate = Colors.White;
		var tw = (float)tex.GetWidth();
		var th = (float)tex.GetHeight();
		if (tw <= 0.0f || th <= 0.0f || rect.Size.X <= 0.0f || rect.Size.Y <= 0.0f)
			return;
		var ra = rect.Size.X / rect.Size.Y;
		var sa = tw / th;
		var src = new Rect2(0, 0, tw, th);
		if (sa > ra)
		{
			var w = th * ra;
			src = new Rect2((tw - w) * 0.5f, 0, w, th);
		}
		else
		{
			var h = tw / ra;
			src = new Rect2(0, (th - h) * 0.3f, tw, h);
		}
		DrawTextureRectRegion(tex, rect, src, modulate);
	}

	protected void _draw_texture_contain(Texture2D tex, Rect2 rect, Color modulate = default)
	{
		// Aspect-fit isolated props so narrow training art is not stretched wide.
		if (modulate == default)
			modulate = Colors.White;
		var tw = (float)tex.GetWidth();
		var th = (float)tex.GetHeight();
		if (tw <= 0.0f || th <= 0.0f || rect.Size.X <= 0.0f || rect.Size.Y <= 0.0f)
			return;
		var scale_factor = Mathf.Min(rect.Size.X / tw, rect.Size.Y / th);
		var draw_size = new Vector2(tw, th) * scale_factor;
		var draw_rect = new Rect2(rect.Position + (rect.Size - draw_size) * 0.5f, draw_size);
		DrawTextureRect(tex, draw_rect, false, modulate);
	}

	protected static readonly Dictionary<string, string> SKILL_ICON_PATHS = new()
	{
		["SCORCH"] = "res://assets/production/skills/icon-scorch.png",
		["DEEP CHILL"] = "res://assets/production/skills/icon-deep-chill.png",
		["VENOM"] = "res://assets/production/skills/icon-venom.png",
		["SURGE"] = "res://assets/production/skills/icon-surge.png",
		["REGENERATE"] = "res://assets/production/skills/icon-regenerate.png",
	};
}

// UNVERIFIED PORT of scripts/desktop.gd
// Source: lines 747-918 of 12431
// Chunk: D1b
// Gaps in this chunk: resource mappings, Godot node/property APIs, native extension calls, AudioManager methods, and lifecycle override mappings are inferred and unverified.
public partial class Desktop : Hub
{
	// Portal art is 2D Sprite2D content in a lazy SubViewport. C++ owns the
	// presentation-only orbit/spark choreography; the saved summon flow is separate.
	protected double summon_shock_t = SUMMON_SHOCK_TIME;
	protected GdDictionary summon_arrivals = new();
	protected float summon_portal_progress = 0.0f;
	protected double summon_vortex_time = 0.0;
	protected string summon_portal_profile_id = "";
	protected Rect2 summon_world_backdrop_rect = SUMMON_WORLD_BACKDROP_BASE;
	protected Texture2D summon_world_background = null;
	protected Node2D summon_portal_viewport_root = null;
	protected ColorRect summon_portal_surface = null;
	protected ShaderMaterial summon_portal_surface_material = null;
	protected Sprite2D summon_portal_glow = null;
	protected Sprite2D summon_portal_bloom = null;
	protected List<Sprite2D> summon_portal_rings = new();
	protected List<Sprite2D> summon_portal_particles = new();
	// Results procession (battle payoff) and the Town Hall trophy viewport.
	protected bool results_open = false;
	protected bool results_keyboard_focus = false;
	protected double results_t = 0.0;
	protected bool results_victory = true;
	protected bool results_reduced_settled = false;
	protected bool results_reward_audio_played = false;
	protected SubViewport town_viewport = null;
	protected Node3D town_medallion_spin = null;
	// Desktop World uses a lazy-rendered procedural 3D atlas below its 2D controls.
	protected SubViewport world_atlas_viewport = null;
	protected Node world_atlas_stage = null;
	protected double _world_atlas_last_scroll = -1.0;
	// Arena screen: circuit totem viewport.
	protected SubViewport arena_viewport = null;
	protected Node3D arena_totem_spin = null;
	// Market showcase pedestals and the purchase celebration.
	protected GdArray shop_showcases = new();
	protected int shop_page = 0;
	protected int town_tab = 0; // TownHallWindow-style tabs: 0 services, 1 records, 2 factions
	protected bool town_keyboard_focus = false;
	protected int town_focus_index = 0;
	protected string shop_tab = "relics"; // Market categories: relics | token packs
	protected string shop_selected_relic_id = "";
	protected int dungeon_selected = 0;
	protected int campaign_selected_stage = 0;
	protected int campaign_selected_biome = -1;
	protected int campaign_hover_biome = -1;
	protected bool campaign_biome_open = false;
	protected bool campaign_zoom_active = false;
	protected bool campaign_zooming_in = false;
	protected double campaign_zoom_elapsed = 0.0;
	// A one-stage cache keeps the static preview roster out of the per-frame draw
	// path. Enemy preview portraits are a separate, presentation-only projection.
	protected int _campaign_enemy_preview_cache_stage = -1;
	protected GdArray _campaign_enemy_preview_cache = new();
	protected List<string> _campaign_enemy_preview_portrait_ids = new();
	protected GdArray _campaign_visual_edges_cache = new();
	protected int shop_fx_index = -1;
	protected double shop_fx_t = 0.0;
	// Battle presentation: 3D arena viewport, float-stamp bookkeeping, reserve picker.
	protected SubViewport battle_arena = null;
	protected Node3D battle_arena_spin = null;
	protected GdDictionary fx_spawn = new();
	// Pass-8 battle choreography state (presentation-only; rules stay in battle.gd).
	protected GdDictionary lunge = new() { ["key"] = "", ["target"] = "", ["t"] = -1.0 };
	protected GdDictionary hit_shake = new(); // "p2"/"e0" -> shake start
	protected GdDictionary hit_tint = new(); // "p2"/"e0" -> tint start
	protected GdDictionary tint_element = new(); // "fire"/... or "hit"
	protected GdDictionary target_mark = new() { ["key"] = "", ["t"] = -1.0 }; // defender frame pulse
	protected Color impact_tint = new("dfe7ee"); // C++ spark shower colour
	protected GdDictionary status_attach = new(); // "side/element" -> elapsed (sweep-in)
	protected GdDictionary status_tick = new(); // "side/element" -> elapsed (per-turn countdown pop)
	protected GdDictionary status_out = new(); // "side/element" -> elapsed (dissolve-out)
	protected GdDictionary fx_impact_done = new(); // seq -> true once impact-side FX fired
	protected int _fx_max_seq = 0; // highest seen seq; a drop means a fresh battle
	protected const float LUNGE_DURATION = 0.45f;
	protected static readonly Dictionary<string, Color> ELEMENT_COLORS = new()
	{
		["fire"] = new Color("ef9b64"), ["poison"] = new Color("8fd376"),
		["frost"] = new Color("87dce5"), ["lightning"] = new Color("d5c7ff"),
	};
	// --- Pass 9: deck-builder interface, directional transitions, nav slab ---
	protected static readonly Texture2D HERO_PORTRAIT = GD.Load<Texture2D>("res://assets/production/deck/hero-portrait.png");
	protected static readonly Rect2 DECK_COLLECTION_PANEL = new(190, 145, 1340, 645);
	protected static readonly Rect2 DECK_COLLECTION_HEADER = new(202, 153, 1316, 40);
	protected static readonly Rect2 HERO_PANEL = new(1550, 145, 390, 790);
	protected static readonly Rect2 DECK_LINEUP_PANEL = new(190, 796, 1340, 138);
	protected static readonly Rect2 DECK_LINEUP_HEADER = new(202, 804, 1316, 34);
	protected static readonly Vector2 DECK_GRID_ORIGIN = new(202, 844);
	protected static readonly Vector2 DECK_GRID_CARD = new(150, 80);
	protected static readonly Vector2 DECK_GRID_GAP = new(10, 0);
	protected static readonly Vector2 DECK_FILTER_CHIP_SIZE = new(106, 38);
	protected const float DECK_FILTER_CHIP_STEP = 114.0f;
	protected static readonly Rect2 DECK_KIND_ROW = new(214, 204, 334, 38);
	protected static readonly Rect2 DECK_ATTACK_ROW = new(562, 204, 334, 38);
	protected static readonly Rect2 DECK_COLL_PAGE_BACK_RECT = new(1400, 160, 36, 28);
	protected static readonly Rect2 DECK_COLL_PAGE_NEXT_RECT = new(1442, 160, 36, 28);
	protected static readonly Rect2 DECK_VIEW_ARTIFACTS_RECT = new(1090, 804, 150, 34);
	protected static readonly Rect2 DECK_VIEW_CAMPAIGN_RECT = new(1256, 804, 262, 34);
	protected static readonly Rect2 DECK_KEYBOARD_HINT_RECT = new(202, 936, 1320, 18);
	protected static readonly Vector2 COLL_ORIGIN = new(202, 266);
	protected static readonly Vector2 COLL_CARD = new(200, 246);
	protected const float COLL_GAP = 14.0f;
	protected const float COLL_ROW_GAP = 24.0f;
	protected const int COLL_COLUMNS = 6;
	protected const int COLL_PAGE = 12;
	protected string deck_kind = "all"; // "all" | "hero" | "units" (CardType filter)
	protected GdDictionary deck_hover_scales = new(); // per-card eased hover scale (pass-10 A1)
	protected double deck_draw_dt = 0.016; // frame delta measured across _draw calls
	protected double deck_last_draw_t = -1.0;
	protected double deck_entrance = -1.0; // elapsed stamp of the deck screen entrance
	protected double nav_slab_x = -1.0; // eased x of the bottom-nav indicator slab
	protected double bg_pan = 0.0; // eased backdrop parallax pan (px)
	protected double transition_direction = 1.0; // wipe sweep direction (+1 rightward travel)
	protected GodotObject native_slab_spring = null;
	protected GodotObject native_pan_spring = null;
	protected Node2D fx = null;
	protected double coin_shown = -1.0;
	protected double summon_flash = 0.0;
	protected int summon_reveal_i = 0;
	protected GdDictionary summon_receipt = new();
	protected SubViewport summon_viewport = null;
	protected int history_offset = 0;
	protected bool transition_active = false;
	protected double transition_elapsed = 0.0;
	protected double transition_duration = 0.32;
	protected bool transition_switched = false;
	protected string transition_destination = "";
	// Tests may disable transitions to check interaction state deterministically.
	protected bool transitions_enabled = true;
	protected bool audio_settings_open = false;
	protected bool audio_keyboard_focus = false;
	protected int audio_focus_index = AUDIO_FOCUS_MUTE;
	protected int audio_drag_index = -1;
	protected bool more_menu_open = false;
	protected bool more_menu_keyboard_focus = false;
	protected int more_menu_focus_index = 0;
	protected bool shell_keyboard_focus = false;
	protected int shell_focus_index = 0;
	protected bool shell_focus_return_valid = false;
	protected int shell_focus_return_index = 0;
	protected bool opening_intro_active = false;
	protected bool opening_intro_closing = false;
	protected double opening_intro_time = 0.0;
	protected double opening_exit_elapsed = 0.0;
	protected string codex_category = "ALL";
	protected string codex_kind = "all";
	protected string codex_status = "all";
	protected int codex_page = 0;
	protected string codex_selected_id = "";

	protected override bool _uses_mobile_feedback()
	{
		// Desktop uses its own full-canvas FxDirector and page-coordinate mapping.
		return false;
	}

	public override void _Ready()
	{
		base._Ready();
		AudioManager.set_music_track("world");
		// The native extension is optional for gameplay; rules do not depend on it.
		if (ClassDB.ClassExists("DeckImpactEffect"))
			native_impact = ClassDB.Instantiate("DeckImpactEffect");
		if (ClassDB.ClassExists("DeckSummonPortalEffect"))
			native_summon_portal_effect = ClassDB.Instantiate("DeckSummonPortalEffect");
		if (ClassDB.ClassExists("DeckLightRig"))
			native_light_rig = ClassDB.Instantiate("DeckLightRig");
		// Page-only render viewports are created on first visit, not on the boot path.
		// The shared atmosphere instance is created by hub.gd's _ready via super._ready().
		fx = new FX_DIRECTOR();
		fx.Name = "FxDirector";
		AddChild(fx);
		fx.setup(game);
		coin_shown = (float)game.coins;
		game._ensure_sparring();
		for (var i = 0; i < GAME_STATE.SPARRING_SLOT_COSTS.Count; i++)
			sparring_ready_seen[i] = game.sparring_ready(i);
		_start_opening_intro();
	}
}

// UNVERIFIED PORT of scripts/desktop.gd
// Source: lines 919-1060 of 12431
// Chunk: D2
// Gaps in this chunk: native light-rig calls, Godot light properties and enums, dynamic Variant conversions, and rendering behavior are inferred and unverified.
public partial class Desktop : Hub
{
	protected void _begin_light_group(int max_shadow_lights = 0)
	{
		// Small decorative SubViewports share a strict per-rig shadow budget. The
		// default remains zero; Summon alone opts into one key shadow after a
		// reference comparison showed its transparent gate lacked floor contact.
		_fallback_shadow_budget = Math.Clamp(max_shadow_lights, 0, 2);
		_fallback_shadow_lights_used = 0;
		if (native_light_rig != null)
			native_light_rig.Call("begin_group", _fallback_shadow_budget);
	}

	protected bool _fallback_shadow_grant(bool request_shadow)
	{
		if (!request_shadow || _fallback_shadow_lights_used >= _fallback_shadow_budget)
			return false;
		_fallback_shadow_lights_used += 1;
		return true;
	}

	protected void _configure_preview_shadow(Light3D light)
	{
		if (!light.ShadowEnabled)
			return;
		light.ShadowBias = PREVIEW_SHADOW_BIAS;
		light.ShadowNormalBias = PREVIEW_SHADOW_NORMAL_BIAS;
		light.ShadowOpacity = PREVIEW_SHADOW_OPACITY;
		light.ShadowBlur = PREVIEW_SHADOW_BLUR;
		if (light is DirectionalLight3D directional)
		{
			directional.DirectionalShadowMode = DirectionalLight3D.ShadowMode.Orthogonal;
			directional.DirectionalShadowMaxDistance = PREVIEW_DIRECTIONAL_SHADOW_MAX_DISTANCE;
		}
	}

	protected DirectionalLight3D _make_directional_light(
		Color color,
		float energy,
		Vector3 rotation_degrees,
		bool request_shadow = false
	)
	{
		if (native_light_rig != null)
		{
			var native_light = native_light_rig.Call("make_directional_light",
				color, energy, rotation_degrees, request_shadow).AsGodotObject();
			if (native_light is DirectionalLight3D native_directional)
			{
				_configure_preview_shadow(native_directional);
				return native_directional;
			}
		}
		var light = new DirectionalLight3D();
		light.LightColor = color;
		light.LightEnergy = Mathf.Clamp(energy, 0.0f, 64.0f);
		light.RotationDegrees = rotation_degrees;
		light.ShadowEnabled = _fallback_shadow_grant(request_shadow);
		_configure_preview_shadow(light);
		return light;
	}

	protected OmniLight3D _make_omni_light(
		Color color,
		float energy,
		float range,
		Vector3 position,
		bool request_shadow = false
	)
	{
		if (native_light_rig != null)
		{
			var native_light = native_light_rig.Call("make_omni_light",
				color, energy, range, position, request_shadow).AsGodotObject();
			if (native_light is OmniLight3D native_omni)
			{
				_configure_preview_shadow(native_omni);
				return native_omni;
			}
		}
		var light = new OmniLight3D();
		light.LightColor = color;
		light.LightEnergy = Mathf.Clamp(energy, 0.0f, 64.0f);
		light.OmniRange = Mathf.Clamp(range, 0.0f, 128.0f);
		light.Position = position;
		light.ShadowEnabled = _fallback_shadow_grant(request_shadow);
		_configure_preview_shadow(light);
		return light;
	}

	protected Vector2 _page_fx_pos(Vector2 point)
	{
		return point + PAGE_CENTER_OFFSET;
	}

	protected void _fx_page_ping(Vector2 point, Color tint = default, float size = 96.0f)
	{
		if (tint == default)
			tint = GOLD;
		if (fx != null)
			fx.ping(_page_fx_pos(point), tint, size);
	}

	protected void _fx_page_reward(Vector2 point, Color tint = default, string glow_kind = "gold")
	{
		if (tint == default)
			tint = GOLD;
		if (fx == null || game.reduced_motion)
			return;
		var root_point = _page_fx_pos(point);
		fx.ping(root_point, tint, 136.0f);
		fx.burst("star", root_point, 0.74f);
		fx.glow(glow_kind, root_point, 190.0f, 0.72f);
	}

	protected void _fx_page_spend(Vector2 point, int amount, int count = 3)
	{
		if (fx == null || game.reduced_motion)
			return;
		var root_point = _page_fx_pos(point);
		fx.coins(new Vector2(1560, 46), root_point, count);
		fx.float_text(root_point, $"-{amount}", new Color("df9d8b"), 17);
	}

	protected void _fx_battle_entry(Color tint = default)
	{
		if (tint == default)
			tint = GOLD;
		// _transition_to clears old page FX, so stamp the new field after it starts.
		_fx_page_ping(new Vector2(960, 540), tint, 176.0f);
	}

	protected void _start_opening_intro()
	{
		opening_intro_active = !game.opening_seen;
		opening_intro_closing = false;
		opening_exit_elapsed = 0.0;
		opening_intro_time = game.reduced_motion ? OPENING_BEGIN_START + 0.1 : 0.0;
		more_menu_open = false;
		more_menu_keyboard_focus = false;
		more_menu_focus_index = 0;
	}

	protected void _process_opening_intro(double delta)
	{
		if (opening_intro_closing)
		{
			if (game.reduced_motion)
			{
				opening_intro_active = false;
				opening_intro_closing = false;
				return;
			}
			opening_exit_elapsed += delta;
			if (opening_exit_elapsed >= OPENING_EXIT_TIME)
			{
				opening_intro_active = false;
				opening_intro_closing = false;
				return;
			}
		}
		if (game.reduced_motion)
			return;
		opening_intro_time = Math.Min(OPENING_TOTAL_TIME, opening_intro_time + delta);
		if (opening_intro_time >= OPENING_TOTAL_TIME)
			_finish_opening_intro();
	}

	protected void _finish_opening_intro()
	{
		if (!opening_intro_active || opening_intro_closing)
			return;
		var saved = game.mark_opening_seen();
		if (!saved)
			desktop_message = "The opening could not be saved; it may replay next launch.";
		opening_exit_elapsed = 0.0;
		if (game.reduced_motion)
		{
			opening_intro_active = false;
			opening_intro_closing = false;
		}
		else
			opening_intro_closing = true;
		more_menu_open = false;
		more_menu_keyboard_focus = false;
		more_menu_focus_index = 0;
	}
}

// UNVERIFIED PORT of scripts/desktop.gd
// Source: lines 1117-1872 of 12431
// Chunk: D3
// Gaps in this chunk: viewport, drawing and input-adjacent Godot API mappings, transition timing, UI layout, and dynamic Variant conversions are inferred and unverified.
public partial class Desktop : Hub
{
	protected void _transition_to(string destination)
	{
		if (fx != null)
			fx.Call("clear_all");
		if (modal == "battle" && destination != "battle" && native_impact != null)
			native_impact.Call("clear");
		// Direction-consistent travel: later nav items sweep rightward, earlier left.
		var cur_i = 0;
		var dst_i = -1;
		for (var i = 0; i < NAV_ITEMS.Count; i++)
		{
			var item = AsDictionary(NAV_ITEMS[i]);
			if (str(item["id"]) == modal)
				cur_i = i;
			if (str(item["id"]) == destination)
				dst_i = i;
		}
		if (dst_i >= 0)
			transition_direction = dst_i >= cur_i ? 1.0 : -1.0;
		else
			transition_direction = 1.0;
		if (destination == "deck")
			deck_entrance = elapsed; // first-entry stagger for the deck screen
		if (destination == "campaign")
			_focus_campaign_frontier();
		_ensure_page_viewport(destination);
		if (destination == modal)
			return;
		AudioManager.play_sfx("ui_click");
		if (destination == "battle")
		{
			AudioManager.set_music_track("battle");
			AudioManager.play_sfx("battle_start");
		}
		else
			AudioManager.set_music_track("world");
		if (!transitions_enabled || game.reduced_motion)
		{
			modal = destination;
			transition_active = false;
			_sync_viewport_updates();
			return;
		}
		transition_destination = destination;
		transition_elapsed = 0.0;
		transition_switched = false;
		transition_active = true;
		dragging = false;
	}

	protected void _ensure_page_viewport(string destination)
	{
		switch (destination)
		{
			case "":
				if (world_atlas_viewport == null)
					_build_world_atlas_viewport();
				break;
			case "summon":
				if (summon_viewport == null)
					_build_summon_portal_viewport();
				break;
			case "battle":
				if (battle_arena == null)
					_build_battle_arena();
				break;
			case "town":
				if (town_tab == 1 && town_viewport == null)
					_build_town_viewport();
				break;
			case "arena":
				if (arena_viewport == null)
					_build_arena_viewport();
				break;
			case "shop":
				if (shop_tab == "relics" && shop_showcases.Count == 0)
					_build_shop_showcases();
				break;
		}
	}

	protected void _build_world_atlas_viewport()
	{
		if (world_atlas_viewport != null)
			return;
		// Keep the diorama lazy like the other destination viewports: it is built
		// only after the opening sequence or when the player returns to World.
		world_atlas_viewport = new SubViewport();
		world_atlas_viewport.Name = "WorldAtlasViewport";
		world_atlas_viewport.Size = new Vector2I(1600, 694);
		world_atlas_viewport.OwnWorld3D = true;
		world_atlas_viewport.TransparentBg = false;
		world_atlas_viewport.RenderTargetUpdateMode = SubViewport.UpdateMode.Disabled;
		world_atlas_viewport.RenderTargetClearMode = SubViewport.ClearMode.Always;
		AddChild(world_atlas_viewport);
		world_atlas_stage = new WORLD_ATLAS_STAGE();
		world_atlas_stage.Name = "WorldAtlasStage";
		world_atlas_viewport.AddChild(world_atlas_stage);
		world_atlas_stage.Call("set_world_scroll", world_offset / 720.0f);
		world_atlas_stage.Call("set_reduced_motion", game.reduced_motion);
		world_atlas_stage.Call("set_active", false);
		_world_atlas_last_scroll = world_offset / 720.0f;
		_viewport_sync_key = "";
	}

	protected void _update_world_atlas_motion()
	{
		if (world_atlas_stage == null || world_atlas_viewport == null)
			return;
		var scroll = Mathf.Clamp(world_offset / 720.0f, 0.0f, 1.0f);
		if (Mathf.IsEqualApprox(scroll, (float)_world_atlas_last_scroll))
			return;
		world_atlas_stage.Call("set_world_scroll", scroll);
		if (game.reduced_motion && modal == "")
		{
			// UPDATE_ONCE stays set as a property after its one render; toggle through
			// Disabled to re-arm a still frame when the player pans the world map.
			world_atlas_viewport.RenderTargetUpdateMode = SubViewport.UpdateMode.Disabled;
			world_atlas_viewport.RenderTargetUpdateMode = SubViewport.UpdateMode.Once;
		}
		_world_atlas_last_scroll = scroll;
	}

	protected void _set_viewport_update(SubViewport viewport, bool active, bool animated, bool rearm_once = false)
	{
		if (viewport == null)
			return;
		var target_mode = SubViewport.UpdateMode.Disabled;
		if (active)
			target_mode = animated ? SubViewport.UpdateMode.Always : SubViewport.UpdateMode.Once;
		// RenderingServer disables UPDATE_ONCE internally after drawing but the
		// SubViewport property remains UPDATE_ONCE. Toggle through Disabled to arm
		// another static render when the active presentation state changes.
		if (active && !animated && rearm_once)
			viewport.RenderTargetUpdateMode = SubViewport.UpdateMode.Disabled;
		if (viewport.RenderTargetUpdateMode != target_mode)
			viewport.RenderTargetUpdateMode = target_mode;
	}

	protected void _sync_viewport_updates()
	{
		var summon_state_key = modal == "summon" ? $"{summon_banner}/{summon_phase}" : "";
		var state_key = $"{modal}|{shop_tab}|{town_tab}|{game.reduced_motion}|{summon_state_key}";
		if (_viewport_sync_key == state_key)
			return;
		_viewport_sync_key = state_key;
		var rearm_static = game.reduced_motion;
		_set_viewport_update(summon_viewport, modal == "summon", modal == "summon" && !game.reduced_motion, rearm_static);
		_set_viewport_update(battle_arena, modal == "battle", modal == "battle" && !game.reduced_motion, rearm_static);
		var world_active = modal == "";
		_set_viewport_update(world_atlas_viewport, world_active, world_active && !game.reduced_motion, rearm_static);
		if (world_atlas_stage != null)
		{
			world_atlas_stage.Call("set_active", world_active);
			world_atlas_stage.Call("set_reduced_motion", game.reduced_motion);
			world_atlas_stage.Call("set_world_scroll", Mathf.Clamp(world_offset / 720.0f, 0.0f, 1.0f));
			_world_atlas_last_scroll = Mathf.Clamp(world_offset / 720.0f, 0.0f, 1.0f);
		}
		var town_active = modal == "town" && town_tab == 1;
		_set_viewport_update(town_viewport, town_active, town_active && !game.reduced_motion, rearm_static);
		_set_viewport_update(arena_viewport, modal == "arena", modal == "arena" && !game.reduced_motion, rearm_static);
		var shop_active = modal == "shop" && shop_tab == "relics";
		foreach (Variant showcase_value in shop_showcases)
		{
			var showcase = AsDictionary(showcase_value);
			var showcase_view = showcase.GetValueOrDefault("view", default).AsGodotObject() as SubViewport;
			_set_viewport_update(showcase_view, shop_active, shop_active && !game.reduced_motion, rearm_static);
		}
	}

	public override void _Draw()
	{
		if (fx != null)
			fx.Call("frame_beam_reset");
		if (opening_intro_active)
		{
			_draw_opening_intro();
			return;
		}
		DrawRect(new Rect2(0, 0, 1920, 1080), new Color("0a141a"));
		if (fx != null)
			fx.Call("set_sheen", new Rect2(), null, false);
		// Preserve the painted backdrop on every destination page. The World hub
		// fills its map band with the separate live 3D atlas below, never a screenshot.
		if (modal != "")
			DrawTextureRectRegion(WORLD_WILDS, new Rect2(0, 96, 1920, 862), new Rect2(0, 130, 1376, 590), new Color(0.19f, 0.22f, 0.23f, 0.30f));
		_draw_desktop_header();
		// Directional wipe + content offset: screens travel as one connected
		// world (oil-ui echo rule), backdrop pan rides along via bg_pan.
		var content_dx = _transition_content_offset();
		if (modal == "")
		{
			if (Mathf.Abs(content_dx) > 0.01f)
				DrawSetTransform(new Vector2(content_dx, 0));
			_draw_desktop_world();
			if (Mathf.Abs(content_dx) > 0.01f)
				DrawSetTransform(Vector2.Zero);
		}
		else
		{
			// Center existing content in the full PC canvas without stretching artwork or text.
			page_draw_active = true;
			DrawSetTransform(PAGE_CENTER_OFFSET + new Vector2(content_dx, 0));
			switch (modal)
			{
				case "campaign": _draw_desktop_campaign(); break;
				case "deck": _draw_desktop_deck(); break;
				case "summon": _draw_desktop_summon(); break;
				case "shop": _draw_desktop_shop(); break;
				case "store": _draw_desktop_store(); break;
				case "sparring": _draw_desktop_sparring(); break;
				case "inventory": _draw_desktop_inventory(); break;
				case "town": _draw_desktop_town(); break;
				case "arena": _draw_desktop_arena(); break;
				case "dungeon": _draw_desktop_dungeon(); break;
				case "battle": _draw_desktop_battle(); break;
				case "codex": _draw_desktop_codex(); break;
				default: _draw_desktop_unavailable(); break;
			}
			DrawSetTransform(Vector2.Zero);
			page_draw_active = false;
		}
		_screen_veil();
		_draw_desktop_navigation();
		if (card_info_open && modal == "deck")
			_draw_card_info_window();
		if (history_open && modal == "battle")
			_draw_history();
		if (battle_guide_open && modal == "battle")
			_draw_battle_guide();
		if (results_open && modal == "battle")
			_draw_results_overlay();
		if (confirm_retreat)
			_draw_retreat_confirmation();
		if (audio_settings_open && !transition_active)
			_draw_audio_settings();
		if (transition_active)
		{
			// One directional edge sweep travels in the swipe direction; content
			// offset + bg_pan keep the background connected across screens.
			var p = (float)(transition_elapsed / Math.Max(0.001, transition_duration));
			var veil = new Color(0.01f, 0.018f, 0.022f, 0.97f);
			var edge_x = 0.0f;
			if (p < 0.5f)
			{
				var c = Mathf.Ease(p * 2.0f, 1.4f);
				if (transition_direction >= 0.0)
				{
					edge_x = 1920.0f * (1.0f - c);
					DrawRect(new Rect2(edge_x, 0, 1920.0f - edge_x, 1080), veil);
					if (c < 0.995f)
						DrawLine(new Vector2(edge_x, 0), new Vector2(edge_x, 1080), WithAlpha(GOLD, 0.55f + 0.35f * c), 2.5f);
				}
				else
				{
					edge_x = 1920.0f * c;
					DrawRect(new Rect2(0, 0, edge_x, 1080), veil);
					if (c < 0.995f)
						DrawLine(new Vector2(edge_x, 0), new Vector2(edge_x, 1080), WithAlpha(GOLD, 0.55f + 0.35f * c), 2.5f);
				}
			}
			else
			{
				var u = Mathf.Ease((p - 0.5f) * 2.0f, -1.5f);
				if (transition_direction >= 0.0)
				{
					edge_x = 1920.0f * (1.0f - u);
					DrawRect(new Rect2(0, 0, edge_x, 1080), veil);
					if (u > 0.005f)
						DrawLine(new Vector2(edge_x, 0), new Vector2(edge_x, 1080), WithAlpha(GOLD, 0.55f + 0.35f * u), 2.5f);
				}
				else
				{
					edge_x = 1920.0f * u;
					DrawRect(new Rect2(edge_x, 0, 1920.0f - edge_x, 1080), veil);
					if (u > 0.005f)
						DrawLine(new Vector2(edge_x, 0), new Vector2(edge_x, 1080), WithAlpha(GOLD, 0.55f + 0.35f * u), 2.5f);
				}
			}
			if (p > 0.455f && p < 0.545f)
			{
				var flash = 1.0f - Mathf.Abs(p - 0.5f) / 0.09f;
				DrawRect(new Rect2(0, 0, 1920, 1080), WithAlpha(new Color("b49b66"), 0.16f * flash));
			}
		}
	}

	protected float _opening_smoothstep(float value)
	{
		var p = Mathf.Clamp(value, 0.0f, 1.0f);
		return p * p * (3.0f - 2.0f * p);
	}

	protected float _opening_window_alpha(float time_value, float start, float hold_end, float fade = 0.45f)
	{
		var fade_in = _opening_smoothstep((time_value - start) / fade);
		var fade_out = 1.0f - _opening_smoothstep((time_value - hold_end) / fade);
		return Mathf.Min(fade_in, fade_out);
	}

	protected void _draw_opening_panel(Texture2D texture, float alpha, float zoom, Vector2 drift)
	{
		if (alpha <= 0.001f)
			return;
		var size = new Vector2(1920.0f, 1080.0f) * zoom;
		var position = (new Vector2(1920.0f, 1080.0f) - size) * 0.5f + drift;
		DrawTextureRect(texture, new Rect2(position, size), false, new Color(1, 1, 1, alpha));
	}

	protected void _draw_opening_intro()
	{
		var time_value = (float)opening_intro_time;
		var motion_time = game.reduced_motion ? 0.0f : time_value;
		var fade_in = game.reduced_motion ? 1.0f : _opening_smoothstep(time_value / 1.25f);
		var settle = _opening_smoothstep((time_value - 3.7f) / 2.0f);
		var zoom = 1.015f + 0.065f * _opening_smoothstep(time_value / (float)OPENING_TOTAL_TIME);
		var wild_drift = new Vector2(Mathf.Sin(motion_time * 0.16f) * 18.0f, Mathf.Cos(motion_time * 0.11f) * 8.0f);
		var town_drift = new Vector2(Mathf.Sin(motion_time * 0.13f + 1.2f) * -22.0f, Mathf.Cos(motion_time * 0.09f) * 7.0f);
		DrawRect(new Rect2(0, 0, 1920, 1080), new Color("050a0e"));
		_draw_opening_panel(WORLD_WILDS, 1.0f - settle, zoom, wild_drift);
		_draw_opening_panel(OPENING_SETTLEMENT, settle, zoom, town_drift);

		// The storm layer drifts independently of the painted plate. Motion is
		// intentionally broad enough to read at a glance, but low-contrast enough
		// to keep the original world art in command.
		var cloud_size = WORLD_CLOUDS.GetSize();
		var cloud_shift = 64.0f + Mathf.Sin(motion_time * 0.23f) * 44.0f;
		DrawTextureRectRegion(WORLD_CLOUDS, new Rect2(0, -38, 1920, 1156),
			new Rect2(cloud_shift, 0, 896, cloud_size.Y), new Color(1, 1, 1, 0.17f * fade_in));
		var ray_size = WORLD_RAYS.GetSize();
		var ray_shift = 64.0f + Mathf.Sin(motion_time * 0.12f + 1.1f) * 34.0f;
		var ray_brightness = 0.48f + 0.18f * Mathf.Sin(motion_time * 0.62f);
		DrawTextureRectRegion(WORLD_RAYS, new Rect2(0, -24, 1920, 1128),
			new Rect2(ray_shift, 0, 896, ray_size.Y), new Color(0.92f, 0.96f, 1.0f, 0.15f * ray_brightness * fade_in));
		_draw_opening_wind(motion_time, fade_in);
		_draw_opening_lights(time_value, motion_time, settle, zoom, wild_drift, town_drift);
		_draw_opening_embers(motion_time, fade_in);
		DrawTextureRect(TEX_VIGNETTE, new Rect2(0, 0, 1920, 1080), false, new Color(1, 1, 1, 0.78f));
		DrawRect(new Rect2(0, 655, 1920, 365), new Color(0.01f, 0.018f, 0.022f, 0.32f * fade_in));

		var story_one = _opening_window_alpha(time_value, 0.45f, 1.55f);
		var story_two = _opening_window_alpha(time_value, 2.0f, 3.05f);
		if (story_one > 0.01f)
		{
			_text(SANS, "THE ASHEN ROAD", new Rect2(260, 711, 1400, 22), 12,
				WithAlpha(GOLD, story_one), HorizontalAlignment.Center);
			_text(SERIF, "The old kingdom fell. The road endured.",
				new Rect2(260, 750, 1400, 50), 27, WithAlpha(INK, story_one), HorizontalAlignment.Center);
		}
		if (story_two > 0.01f)
		{
			_text(SANS, "BEYOND THE PASS", new Rect2(260, 711, 1400, 22), 12,
				WithAlpha(GOLD, story_two), HorizontalAlignment.Center);
			_text(SERIF, "One lantern refused the dark.",
				new Rect2(260, 750, 1400, 50), 27, WithAlpha(INK, story_two), HorizontalAlignment.Center);
		}

		var title_alpha = _opening_smoothstep((time_value - (float)OPENING_TITLE_START) / 1.1f);
		if (title_alpha > 0.001f)
		{
			var seal_rotation = game.reduced_motion ? 0.0f : motion_time * 0.045f;
			DrawSetTransform(new Vector2(960, 535), seal_rotation, Vector2.One * 0.86f);
			DrawTextureRect(OPENING_SIGIL, new Rect2(-256, -256, 512, 512), false,
				WithAlpha(new Color(1.0f, 0.91f, 0.69f), 0.28f * title_alpha));
			DrawSetTransform(Vector2.Zero);
			var title_panel = new Rect2(270, 333, 1380, 426);
			DrawRect(title_panel, new Color(0.015f, 0.027f, 0.032f, 0.68f * title_alpha));
			DrawRect(title_panel, WithAlpha(GOLD, 0.56f * title_alpha), false, 2.0f);
			DrawRect(title_panel.Grow(-10), WithAlpha(GOLD, 0.16f * title_alpha), false, 1.0f);
			DrawLine(new Vector2(500, 394), new Vector2(1420, 394), WithAlpha(GOLD, 0.64f * title_alpha), 1.0f);
			_text(SANS, "THE ASHEN ROAD", new Rect2(430, 362, 1060, 22), 12,
				WithAlpha(GOLD, title_alpha), HorizontalAlignment.Center);
			_text(SERIF_BOLD, "DECK OF DOOM", new Rect2(340, 429, 1240, 86), 69,
				WithAlpha(new Color(0.02f, 0.03f, 0.035f), 0.92f * title_alpha), HorizontalAlignment.Center);
			_text(SERIF_BOLD, "DECK OF DOOM", new Rect2(336, 424, 1240, 86), 69,
				WithAlpha(new Color(0.91f, 0.84f, 0.68f), title_alpha), HorizontalAlignment.Center);
			var subtitle_alpha = _opening_smoothstep((time_value - (float)OPENING_TITLE_START - 0.45f) / 0.75f);
			_text(SANS, "A WORLD OF ASH  ·  A ROAD STILL UNCLAIMED",
				new Rect2(400, 538, 1120, 24), 14, WithAlpha(TEAL, subtitle_alpha * 0.92f),
				HorizontalAlignment.Center);
			DrawLine(new Vector2(560, 594), new Vector2(1360, 594), WithAlpha(GOLD, 0.36f * title_alpha), 1.0f);
			_text(SERIF, "Every legend begins on a broken road.",
				new Rect2(400, 617, 1120, 40), 22, WithAlpha(INK, title_alpha * 0.96f),
				HorizontalAlignment.Center);
			if (time_value >= OPENING_BEGIN_START)
				_draw_button(OPENING_BEGIN_RECT, "BEGIN YOUR JOURNEY", true);
			else
				_text(SANS, "THE ROAD OPENS SOON", new Rect2(760, 797, 400, 24), 11,
					WithAlpha(MUTED, title_alpha * 0.9f), HorizontalAlignment.Center);
		}

		var letterbox = 62.0f * (game.reduced_motion ? 1.0f : _opening_smoothstep(time_value / 1.1f));
		DrawRect(new Rect2(0, 0, 1920, letterbox), new Color(0.005f, 0.008f, 0.01f, 0.96f));
		DrawRect(new Rect2(0, 1080 - letterbox, 1920, letterbox), new Color(0.005f, 0.008f, 0.01f, 0.96f));
		if (time_value < OPENING_BEGIN_START)
			_draw_button(OPENING_SKIP_RECT, "SKIP INTRO  ›", false);
		else
			_text(SANS, "ENTER OR CLICK TO CONTINUE", new Rect2(700, 889, 520, 20), 10,
				WithAlpha(MUTED, 0.84f), HorizontalAlignment.Center);

		if (opening_intro_closing)
		{
			var fade_out = _opening_smoothstep((float)(opening_exit_elapsed / OPENING_EXIT_TIME));
			DrawRect(new Rect2(0, 0, 1920, 1080), new Color(0.01f, 0.017f, 0.02f, fade_out));
		}
	}
}

public partial class Desktop : Hub
{
	protected void _draw_opening_wind(float time_value, float alpha)
	{
		if (alpha <= 0.001f)
			return;
		var texture_width = (float)OPENING_WIND.GetWidth();
		for (var layer = 0; layer < 2; layer++)
		{
			var speed = 42.0f + layer * 23.0f;
			var phase = Mathf.PosMod(time_value * speed + layer * 397.0f, texture_width);
			var y = -40.0f + layer * 405.0f;
			var tint = new Color(0.86f, 0.92f, 0.94f, (layer == 0 ? 0.16f : 0.10f) * alpha);
			for (var tile = 0; tile < 3; tile++)
			{
				var x = -phase + tile * texture_width;
				DrawTextureRect(OPENING_WIND, new Rect2(x, y, texture_width, 390), false, tint);
			}
		}
	}

	protected void _draw_opening_lights(float time_value, float motion_time, float settle, float zoom,
		Vector2 wild_drift, Vector2 town_drift)
	{
		for (var index = 0; index < WORLD_LANTERNS.Count; index++)
		{
			var lamp = AsDictionary(WORLD_LANTERNS[index]);
			var page = lamp.GetValueOrDefault("page", 0).AsInt32();
			var page_alpha = page == 0 ? 1.0f - settle : settle;
			if (page_alpha <= 0.01f)
				continue;
			var ignition = 1.0f;
			if (page == 1 && !game.reduced_motion)
				ignition = _opening_smoothstep((time_value - 1.95f - (index - 1) * 0.10f) / 0.48f);
			var center_drift = page == 0 ? wild_drift : town_drift;
			var panel_size = new Vector2(1920, 1080) * zoom;
			var panel_origin = (new Vector2(1920, 1080) - panel_size) * 0.5f + center_drift;
			var center = panel_origin + lamp.GetValueOrDefault("point", Vector2.Zero).AsVector2() / new Vector2(1376, 768) * panel_size;
			var flicker = ignition > 0.0f ? _world_lantern_intensity(index, motion_time) : 0.0f;
			var radius = lamp.GetValueOrDefault("radius", 0.0f).AsSingle() * zoom;
			var halo = new Rect2(center - Vector2.One * radius, Vector2.One * radius * 2.0f);
			DrawTextureRect(WORLD_LIGHT, halo.Grow(radius * 0.65f), false,
				new Color(1.0f, 0.64f, 0.31f, page_alpha * ignition * flicker * 0.34f));
			DrawTextureRect(WORLD_LIGHT, halo, false,
				new Color(1.0f, 0.72f, 0.38f, page_alpha * ignition * flicker * 0.48f));
		}
	}

	protected void _draw_opening_embers(float time_value, float alpha)
	{
		for (var index = 0; index < 32; index++)
		{
			var phase = Mathf.PosMod(time_value * (0.045f + index % 4 * 0.006f) + index * 0.173f, 1.0f);
			var x = Mathf.PosMod(index * 83.17f + Mathf.Sin(time_value * 0.18f + index) * 34.0f, 1920.0f);
			var y = 1080.0f * (0.36f + Mathf.PosMod(index * 0.37f, 0.58f)) - phase * 122.0f;
			var ember_alpha = alpha * (0.12f + 0.24f * Mathf.Sin(phase * Mathf.Pi));
			var radius = 1.0f + index % 3 * 0.55f;
			DrawCircle(new Vector2(x, y), radius * 3.4f, new Color(1.0f, 0.48f, 0.22f, ember_alpha * 0.32f));
			DrawCircle(new Vector2(x, y), radius, new Color(1.0f, 0.79f, 0.53f, ember_alpha));
		}
	}

	protected void _draw_resource_pill(Rect2 rect, string label, string value, Texture2D icon, Color tint)
	{
		var hovered = _hovered(rect);
		var fill = !hovered ? new Color("15232d") : new Color("1b303a");
		var border = !hovered ? new Color("50636e", 0.65f) : WithAlpha(TEAL, 0.72f);
		_draw_modern_surface(rect, fill, border, 16, 1);
		DrawTextureRect(icon, new Rect2(rect.Position + new Vector2(12, 14), new Vector2(28, 28)), false,
			new Color(1, 1, 1, hovered ? 1.0f : 0.92f));
		var value_size = _fit_font_size(SERIF_BOLD, value, rect.Size.X - 62.0f, 16, 10);
		_text(SERIF_BOLD, value, new Rect2(rect.Position.X + 48, rect.Position.Y + 7, rect.Size.X - 58, 25),
			value_size, !hovered ? tint : INK);
		_text(SANS, label, new Rect2(rect.Position.X + 49, rect.Position.Y + 34, rect.Size.X - 58, 13),
			9, MUTED);
	}

	protected void _draw_world_resource_pill(Rect2 rect, string value, Texture2D icon, Color tint)
	{
		var hovered = _hovered(rect);
		_draw_modern_surface(rect, WithAlpha(new Color("15232d"), 0.94f), WithAlpha(hovered ? TEAL : GOLD, 0.54f), 24, 1);
		DrawTextureRect(icon, new Rect2(rect.Position + new Vector2(12, 12), new Vector2(34, 34)), false);
		var value_size = _fit_font_size(SERIF_BOLD, value, rect.Size.X - 64.0f, 17, 11);
		_text(SERIF_BOLD, value, new Rect2(rect.Position.X + 54.0f, rect.Position.Y + 14.0f,
			rect.Size.X - 64.0f, 30.0f), value_size, tint);
	}

	protected string _format_resource_count(int value)
	{
		var raw = str(Math.Max(0, value));
		var formatted = "";
		for (var index = 0; index < raw.Length; index++)
		{
			if (index > 0 && (raw.Length - index) % 3 == 0)
				formatted += ",";
			formatted += raw.Substring(index, 1);
		}
		return formatted;
	}

	protected void _draw_resource_capsule_group(
		int shown_coins, Rect2 capsule = default,
		int font_max = 17, float icon_max = 30.0f
	)
	{
		if (capsule == default)
			capsule = new Rect2(1310, 19, 560, 58);
		var hovered = _hovered(capsule);
		_draw_modern_surface(capsule,
			WithAlpha(new Color("17242f"), !hovered ? 0.93f : 0.98f),
			WithAlpha(new Color("7b909b"), !hovered ? 0.34f : 0.70f),
			Mathf.RoundToInt(capsule.Size.Y * 0.5f), 1);
		var values = new[]
		{
			_format_resource_count(shown_coins),
			_format_resource_count(game.tokens),
			_format_resource_count(game.gems),
		};
		Texture2D[] icons = { ICONS["gold"], ICONS["summon"], ICONS["gems"] };
		Color[] tints = { new Color("efd18c"), new Color("89d7df"), new Color("cdb5e8") };
		var segment_width = capsule.Size.X / 3.0f;
		var icon_size = Mathf.Min(icon_max, capsule.Size.Y - 16.0f);
		for (var index = 0; index < 3; index++)
		{
			var segment_x = capsule.Position.X + index * segment_width;
			if (index > 0)
				DrawLine(new Vector2(segment_x, capsule.Position.Y + 13.0f),
					new Vector2(segment_x, capsule.End.Y - 13.0f), new Color("a6b8c0", 0.18f), 1.0f);
			DrawTextureRect(icons[index], new Rect2(segment_x + 13.0f,
				capsule.GetCenter().Y - icon_size * 0.5f, icon_size, icon_size), false,
				new Color(1, 1, 1, 0.96f));
			var value_rect = new Rect2(segment_x + 51.0f,
				capsule.GetCenter().Y - 16.0f, segment_width - 59.0f, 32.0f);
			var value_text = values[index];
			var value_size = _fit_font_size(SERIF_BOLD, value_text, value_rect.Size.X, font_max, Math.Max(10, font_max - 7));
			_text(SERIF_BOLD, value_text, value_rect, value_size, tints[index]);
		}
	}

	protected void _draw_shared_shell_header(float tail_height = 0.0f)
	{
		// One persistent header language across World and every destination. The
		// content stays in the same slots; only World/Campaign add a short backdrop
		// fade below the 96px bar so the map can begin at its existing y=126 edge.
		DrawRect(new Rect2(0, 0, 1920, 96), new Color("0b151e", 0.94f));
		DrawRect(new Rect2(0, 0, 1920, 2), WithAlpha(TEAL, 0.16f));
		DrawLine(new Vector2(0, 95), new Vector2(1920, 95), new Color("8ba1ab", 0.30f), 1.0f);
		if (tail_height > 0.0f)
		{
			var band_count = 4;
			var band_height = tail_height / band_count;
			for (var band = 0; band < band_count; band++)
			{
				var fade = 0.16f * (1.0f - (float)band / band_count);
				DrawRect(new Rect2(0, 96.0f + band * band_height, 1920, band_height),
					new Color("0b151e", fade));
			}
		}

		_text(SERIF_BOLD, "DECK OF DOOM", new Rect2(74, 18, 405, 37), 29, new Color("eee6d7"));
		_text(SANS, "THE ASHEN ROAD", new Rect2(78, 57, 320, 16), 10, new Color("8acbd0"));
		if (game.save_blocked)
			_text_fit(SANS, game.load_error, new Rect2(430, 39, 320, 24), 11, 8, new Color("ffb4a4"));

		var shell_context = _shell_header_context();
		_text(SANS, str(shell_context["label"]), new Rect2(760, 13, 400, 17), 10,
			new Color("aebfc5"), HorizontalAlignment.Center);
		_text_fit(SERIF_BOLD, str(shell_context["value"]), new Rect2(760, 31, 400, 24),
			15, 11, INK, HorizontalAlignment.Center);
		var track = new Rect2(785, 68, 350, 5);
		DrawRect(track, new Color("070d12", 0.88f));
		if (shell_context["show_progress"].AsBool())
		{
			var progress = Mathf.Clamp(shell_context["progress"].AsSingle(), 0.0f, 1.0f);
			if (progress > 0.0f)
				DrawRect(new Rect2(track.Position, new Vector2(track.Size.X * progress, track.Size.Y)),
					WithAlpha(shell_context["accent"].AsColor(), 0.92f));
			DrawRect(track, new Color("94a8b0", 0.36f), false, 1.0f);
		}
		else
			DrawLine(new Vector2(track.Position.X, track.GetCenter().Y),
				new Vector2(track.End.X, track.GetCenter().Y), new Color("94a8b0", 0.24f), 1.0f);
		_draw_resource_capsule_group(coin_shown < 0.0 ? game.coins : Mathf.RoundToInt((float)coin_shown));
	}

	protected GdDictionary _shell_header_context()
	{
		var total_stages = Math.Max(1, GAME_STATE.STAGES.Count);
		var completed = Mathf.Clamp(game.completed, 0, total_stages);
		var campaign_progress = (float)completed / total_stages;
		var context = new GdDictionary
		{
			["label"] = "CAMPAIGN PROGRESS",
			["value"] = $"{completed} / {total_stages} NODES",
			["progress"] = campaign_progress,
			["show_progress"] = true,
			["accent"] = GOLD,
		};
		switch (modal)
		{
			case "deck":
			{
				var selected_count = Math.Min(game.selected.Count, 8);
				context["label"] = "FORMATION READINESS";
				context["value"] = $"{selected_count} / 8 UNITS";
				context["progress"] = (float)selected_count / 8.0f;
				context["accent"] = selected_count == 8 ? TEAL : GOLD;
				break;
			}
			case "dungeon":
			{
				var cleared_rooms = 0;
				foreach (Variant wing_value in GAME_STATE.DUNGEON_WINGS)
				{
					var wing = AsDictionary(wing_value);
					var wing_id = str(wing.GetValueOrDefault("id", ""));
					cleared_rooms += Mathf.Clamp(game.dungeon_progress.GetValueOrDefault(wing_id, -1).AsInt32() + 1, 0, 3);
				}
				context["label"] = "DUNGEON DEPTHS";
				context["value"] = $"{cleared_rooms} / 12 ROOMS CLEARED";
				context["progress"] = (float)cleared_rooms / 12.0f;
				context["accent"] = TEAL;
				break;
			}
			case "inventory":
				context["label"] = "ARTIFACT LOADOUT";
				context["value"] = "CHOOSE A CARD  ·  REVIEW ITS RELICS";
				context["show_progress"] = false;
				context["accent"] = GOLD;
				break;
			case "shop":
				context["label"] = "THE FIELD MARKET";
				context["value"] = "RELICS  ·  TOKENS  ·  SUPPLIES";
				context["show_progress"] = false;
				break;
			case "store":
				context["label"] = "SUPPLY DEPOT";
				context["value"] = "DAILY GIFTS  ·  WEEKLY BUNDLES";
				context["show_progress"] = false;
				break;
			case "arena":
				context["label"] = "THE ASHEN CIRCUIT";
				context["value"] = "THREE EXHIBITION BOUTS";
				context["show_progress"] = false;
				break;
			case "town":
				context["label"] = "TOWN HALL";
				context["value"] = "SERVICES  ·  RECORDS  ·  FACTIONS";
				context["show_progress"] = false;
				break;
			case "sparring":
				context["label"] = "SPARRING PIT";
				context["value"] = $"{game.sparring_slots.Count} TRAINING SLOTS";
				context["show_progress"] = false;
				break;
			case "codex":
				context["label"] = "FIELD CODEX";
				context["value"] = "HEROES  ·  UNITS  ·  BIOMES";
				context["show_progress"] = false;
				break;
			case "battle":
				context["label"] = "ACTIVE ENCOUNTER";
				if (battle_dungeon_id != "")
				{
					var wing = _dungeon_data(battle_dungeon_id);
					context["value"] = str(wing.GetValueOrDefault("name", "DUNGEON"));
				}
				else if (stage_index >= 0 && stage_index < GAME_STATE.STAGES.Count)
					context["value"] = str(GAME_STATE.STAGES[stage_index].GetValueOrDefault("name", "CAMPAIGN"));
				else
					context["value"] = "THE ASHEN CIRCUIT";
				context["show_progress"] = false;
				break;
			case "campaign":
			case "":
				context["label"] = "CAMPAIGN PROGRESS";
				break;
		}
		return context;
	}
}

public partial class Desktop : Hub
{
	protected void _draw_world_resource_slot(Rect2 rect, Texture2D icon, string value, string label, Color accent)
	{
		DrawRect(rect, new Color("091017", 0.96f));
		_nine_slice_flexible(WORLD_NAV_FRAME, rect, 120.0f, 74.0f,
			new Color(1.0f, 1.0f, 1.0f, 0.92f), 34.0f, 22.0f);
		DrawTextureRect(icon, new Rect2(rect.Position + new Vector2(17.0f, 21.0f), new Vector2(40.0f, 40.0f)), false,
			new Color(1.0f, 1.0f, 1.0f, 0.96f));
		_text(SERIF_BOLD, value, new Rect2(rect.Position.X + 65.0f, rect.Position.Y + 13.0f,
			rect.Size.X - 78.0f, 35.0f), 23, accent);
		_text(SANS, label, new Rect2(rect.Position.X + 66.0f, rect.Position.Y + 49.0f,
			rect.Size.X - 80.0f, 17.0f), 9, new Color("a5b2b8"));
	}

	protected void _draw_world_header()
	{
		// World-only forged-metal shell, kept separate from the shared modern header
		// used by every other destination.
		var header = new Rect2(0.0f, 0.0f, 1920.0f, 126.0f);
		DrawRect(header, new Color("080e13"));
		DrawRect(new Rect2(0.0f, 0.0f, 1920.0f, 126.0f), new Color("101923", 0.42f));
		_nine_slice_flexible(WORLD_NAV_FRAME, new Rect2(-10.0f, -8.0f, 1940.0f, 142.0f),
			170.0f, 78.0f, new Color(1.0f, 1.0f, 1.0f, 0.96f), 54.0f, 24.0f);
		DrawRect(new Rect2(0.0f, 122.0f, 1920.0f, 4.0f), new Color("060a0e", 0.96f));
		DrawLine(new Vector2(0.0f, 123.0f), new Vector2(1920.0f, 123.0f), new Color("a9bbc0", 0.42f), 1.0f);

		_text(SERIF_BOLD, "DECK OF DOOM", new Rect2(74.0f, 20.0f, 430.0f, 39.0f), 29, new Color("eee6d7"));
		_text(SANS, "THE ASHEN ROAD", new Rect2(78.0f, 62.0f, 320.0f, 16.0f), 10, new Color("8acbd0"));
		if (game.save_blocked)
			_text_fit(SANS, game.load_error, new Rect2(425.0f, 48.0f, 270.0f, 22.0f), 10, 8, new Color("ffb4a4"));

		var context = _shell_header_context();
		var progress_plate = new Rect2(724.0f, 12.0f, 492.0f, 35.0f);
		_nine_slice_flexible(BUTTON_SECONDARY_ORNATE, progress_plate, 42.0f, 13.0f,
			new Color(0.94f, 0.98f, 1.0f, 0.92f));
		_text(SANS, "CAMPAIGN PROGRESS", new Rect2(progress_plate.Position.X + 8.0f,
			progress_plate.Position.Y + 8.0f, progress_plate.Size.X - 16.0f, 18.0f),
			11, new Color("e8dfd0"), HorizontalAlignment.Center);
		_text(SERIF_BOLD, str(context["value"]), new Rect2(754.0f, 51.0f, 432.0f, 26.0f),
			17, new Color("eee5d5"), HorizontalAlignment.Center);
		var progress_track = new Rect2(744.0f, 84.0f, 452.0f, 8.0f);
		DrawRect(progress_track.Grow(3.0f), new Color("05090d", 0.92f));
		DrawRect(progress_track, new Color("26343a", 0.96f));
		var progress = Mathf.Clamp(context["progress"].AsSingle(), 0.0f, 1.0f);
		if (progress > 0.0f)
			DrawRect(new Rect2(progress_track.Position,
				new Vector2(progress_track.Size.X * progress, progress_track.Size.Y)),
				WithAlpha(new Color("c3a768"), 0.98f));
		DrawRect(progress_track, new Color("a9b8b9", 0.54f), false, 1.0f);

		var shown_coins = coin_shown < 0.0 ? game.coins : Mathf.RoundToInt((float)coin_shown);
		var resource_values = new[]
		{
			_format_resource_count(shown_coins),
			_format_resource_count(game.tokens),
			_format_resource_count(game.gems),
		};
		Texture2D[] resource_icons = { ICONS["gold"], ICONS["summon"], ICONS["gems"] };
		string[] resource_labels = { "COINS", "TOKENS", "GEMS" };
		Color[] resource_colors = { new Color("efd18c"), new Color("8cdee1"), new Color("cdb5e8") };
		for (var index = 0; index < resource_values.Length; index++)
		{
			var slot = new Rect2(1252.0f + index * 204.0f, 17.0f, 194.0f, 82.0f);
			_draw_world_resource_slot(slot, resource_icons[index], resource_values[index],
				resource_labels[index], resource_colors[index]);
		}
	}

	protected void _draw_desktop_header()
	{
		if (modal == "")
		{
			_draw_world_header();
			return;
		}
		_draw_shared_shell_header(modal == "campaign" ? 30.0f : 0.0f);
	}

	protected Rect2 _nav_rect(int index)
	{
		// Five primary destinations are evenly spaced before the overflow menu.
		var left = 55.0f;
		var right = MORE_MENU_BUTTON.Position.X - 20.0f;
		var step = (right - left - 245.0f) / Mathf.Max(1.0f, NAV_ITEMS.Count - 1);
		return new Rect2(left + index * step, 974, 245, 80);
	}

	protected Rect2 _shell_focus_rect(int index)
	{
		if (index >= 0 && index < NAV_ITEMS.Count)
			return _nav_rect(index);
		switch (index)
		{
			case SHELL_FOCUS_MORE:
				return MORE_MENU_BUTTON;
			case SHELL_FOCUS_AUDIO:
				return AUDIO_SETTINGS_BUTTON;
			case SHELL_FOCUS_WORLD:
				return modal == "" && _world_expedition_visible() ? WORLD_EXPEDITION_BUTTON : new Rect2();
			default:
				return new Rect2();
		}
	}

	protected int _shell_focus_count_for_context()
	{
		return modal == "" && _world_expedition_visible() ? SHELL_FOCUS_COUNT + 1 : SHELL_FOCUS_COUNT;
	}

	protected int _shell_navigation_index_for(string destination)
	{
		// Secondary destinations inherit the parent tab so the dock keeps a truthful
		// location cue instead of appearing unselected inside an active workflow.
		var parent_destination = destination;
		switch (destination)
		{
			case "store":
				parent_destination = "shop";
				break;
			case "campaign": case "town": case "arena": case "sparring": case "dungeon":
			case "codex": case "quests": case "treasure": case "guild": case "forge":
			case "alchemist": case "battle": case "":
				parent_destination = "";
				break;
		}
		for (var index = 0; index < NAV_ITEMS.Count; index++)
		{
			var item = AsDictionary(NAV_ITEMS[index]);
			if (str(item.GetValueOrDefault("id", "")) == parent_destination)
				return index;
		}
		return 0;
	}

	protected int _shell_current_navigation_index()
	{
		return _shell_navigation_index_for(modal);
	}

	protected bool _shell_keyboard_available()
	{
		return !opening_intro_active && !transition_active
			&& !audio_settings_open && !more_menu_open && !confirm_retreat
			&& !results_open && !history_open && !battle_guide_open && !card_info_open
			&& !(modal == "summon" && (summon_pool_open || summon_phase != "idle"
				|| summon_idle_keyboard_focus))
			&& !(modal == "inventory" && inventory_keyboard_focus)
			&& !(modal == "deck" && deck_keyboard_focus)
			&& !(modal == "sparring" && (sparring_info >= 0 || sparring_pick >= 0));
	}

	protected void _shell_move_focus(int direction)
	{
		var focus_count = _shell_focus_count_for_context();
		if (!shell_keyboard_focus)
		{
			if (direction < 0)
				shell_focus_index = focus_count - 1;
			else
				shell_focus_index = _shell_current_navigation_index();
			shell_keyboard_focus = true;
		}
		else
			shell_focus_index = ((shell_focus_index + direction) % focus_count + focus_count) % focus_count;
		shell_focus_return_valid = false;
		QueueRedraw();
	}

	protected void _shell_restore_return_focus()
	{
		if (shell_focus_return_valid)
		{
			shell_keyboard_focus = true;
			shell_focus_index = Mathf.Clamp(shell_focus_return_index, 0, _shell_focus_count_for_context() - 1);
		}
		shell_focus_return_valid = false;
		QueueRedraw();
	}

	protected void _shell_focus_and_navigate(int index)
	{
		if (index < 0 || index >= NAV_ITEMS.Count)
			return;
		shell_keyboard_focus = true;
		shell_focus_index = index;
		shell_focus_return_valid = false;
		var item = AsDictionary(NAV_ITEMS[index]);
		_navigate(str(item.GetValueOrDefault("id", "")));
		QueueRedraw();
	}

	protected void _shell_activate_focus()
	{
		if (!shell_keyboard_focus || shell_focus_index < 0
			|| shell_focus_index >= _shell_focus_count_for_context())
			return;
		if (shell_focus_index < NAV_ITEMS.Count)
		{
			shell_focus_return_valid = false;
			var item = AsDictionary(NAV_ITEMS[shell_focus_index]);
			_navigate(str(item.GetValueOrDefault("id", "")));
			return;
		}
		if (shell_focus_index == SHELL_FOCUS_MORE)
		{
			shell_focus_return_index = SHELL_FOCUS_MORE;
			shell_focus_return_valid = true;
			shell_keyboard_focus = false;
			more_menu_open = true;
			more_menu_keyboard_focus = false;
			more_menu_focus_index = 0;
			summon_pool_keyboard_focus = false;
			summon_results_keyboard_focus = false;
			AudioManager.play_sfx("ui_click");
			QueueRedraw();
			return;
		}
		if (shell_focus_index == SHELL_FOCUS_WORLD && modal == "" && _world_expedition_visible())
		{
			shell_focus_return_valid = false;
			_activate_world_expedition();
			return;
		}
		if (shell_focus_index == SHELL_FOCUS_AUDIO)
		{
			shell_focus_return_index = SHELL_FOCUS_AUDIO;
			shell_focus_return_valid = true;
			shell_keyboard_focus = false;
			more_menu_open = false;
			more_menu_keyboard_focus = false;
			summon_pool_keyboard_focus = false;
			summon_results_keyboard_focus = false;
			audio_settings_open = true;
			audio_keyboard_focus = false;
			audio_focus_index = AUDIO_FOCUS_MUTE;
			audio_drag_index = -1;
			AudioManager.play_sfx("ui_click");
			QueueRedraw();
		}
	}
}

// UNVERIFIED PORT of scripts/desktop.gd
// Source: lines 1873-3367 of 12431
// Chunk: D4+D5 (merged)
// Gaps in this chunk: Godot API and drawing mappings, native atmosphere calls, dynamic Godot collections and Variant conversions, and page visual behavior are inferred and remain unverified.
public partial class Desktop : Hub
{
	protected Rect2 _nav_utility_group_rect()
	{
		// Menu and Audio retain independent hit targets inside one reference-style
		// utility dock; this changes the visual grouping without moving either action.
		return new Rect2(MORE_MENU_BUTTON.Position,
			new Vector2(AUDIO_SETTINGS_BUTTON.End.X - MORE_MENU_BUTTON.Position.X,
				Mathf.Max(MORE_MENU_BUTTON.Size.Y, AUDIO_SETTINGS_BUTTON.Size.Y)));
	}

	protected void _draw_world_navigation()
	{
		// The World dock carries the riveted atlas treatment, while all hit boxes,
		// focus stops, hotkeys, Menu, and Audio actions remain shared with the shell.
		var dock = new Rect2(0.0f, 958.0f, 1920.0f, 122.0f);
		DrawRect(dock, new Color("060b10", 0.98f));
		_nine_slice_flexible(WORLD_NAV_FRAME, new Rect2(-8.0f, 952.0f, 1936.0f, 136.0f),
			160.0f, 78.0f, new Color(1.0f, 1.0f, 1.0f, 0.94f), 54.0f, 27.0f);
		DrawLine(new Vector2(0.0f, 960.0f), new Vector2(1920.0f, 960.0f), new Color("9caeb3", 0.46f), 1.0f);
		DrawLine(new Vector2(0.0f, 1078.0f), new Vector2(1920.0f, 1078.0f), new Color("03070a", 0.9f), 2.0f);

		var active_index = _shell_current_navigation_index();
		for (var index = 0; index < NAV_ITEMS.Count; index++)
		{
			var item = AsDictionary(NAV_ITEMS[index]);
			var rect = _nav_rect(index);
			var active = index == active_index;
			var hovered = _hovered(rect);
			DrawRect(rect, new Color("08121a", 0.82f));
			if (active)
				DrawRect(rect.Grow(-9.0f), new Color("08616a", 0.24f));
			else if (hovered)
				DrawRect(rect.Grow(-9.0f), new Color("71858d", 0.10f));
			var frame_tint = active ? new Color(0.72f, 1.0f, 0.98f, 0.98f) : new Color(1.0f, 1.0f, 1.0f, 0.88f);
			DrawTextureRect(WORLD_NAV_FRAME, rect, false, frame_tint);
			if (active)
				DrawLine(new Vector2(rect.Position.X + 34.0f, rect.End.Y - 8.0f),
					new Vector2(rect.End.X - 35.0f, rect.End.Y - 8.0f), new Color("4de0d5", 0.92f), 2.0f);
			var icon_tint = active ? new Color("93e9e3") : new Color("d4dbd8", 0.92f);
			DrawTextureRect(NAV_ICONS[str(item["icon"])],
				new Rect2(rect.Position.X + 19.0f, rect.Position.Y + 17.0f, 46.0f, 46.0f), false, icon_tint);
			var nav_name = str(item["name"]);
			var subtitle = "THE ASHEN ROAD";
			switch (str(item.GetValueOrDefault("id", "")))
			{
				case "deck": subtitle = "FORMATION"; break;
				case "summon": subtitle = "RECRUIT"; break;
				case "shop": subtitle = "SUPPLIES"; break;
				case "inventory": subtitle = "COLLECTION"; break;
			}
			_text_fit(SERIF_BOLD, nav_name, new Rect2(rect.Position.X + 73.0f,
				rect.Position.Y + 17.0f, 132.0f, 25.0f), 17, 13,
				active ? new Color("f3ebd9") : new Color("c4cece"));
			_text(SANS, subtitle, new Rect2(rect.Position.X + 74.0f,
				rect.Position.Y + 45.0f, 132.0f, 15.0f), 9,
				active ? new Color("82d8d4") : new Color("93a1a6"));
			var key_rect = new Rect2(rect.End.X - 34.0f, rect.Position.Y + 48.0f, 22.0f, 19.0f);
			DrawCircle(key_rect.GetCenter(), 12.0f, new Color("071018", 0.92f));
			DrawArc(key_rect.GetCenter(), 11.0f, 0.0f, Mathf.Tau, 24,
				active ? new Color("6cd7d2", 0.68f) : new Color("9aa8ab", 0.44f), 1.0f, true);
			_text(SANS, str(item["key"]), key_rect, 9,
				active ? new Color("a6f5eb") : new Color("aab5b7"), HorizontalAlignment.Center);
			if (hovered && !active)
				DrawRect(rect.Grow(-5.0f), new Color("b4c8ca", 0.32f), false, 1.0f);
			if (shell_keyboard_focus && shell_focus_index == index)
				DrawRect(rect.Grow(3.0f), new Color("8ce6e0", 0.96f), false, 2.0f);
		}

		var utility_group = _nav_utility_group_rect();
		DrawRect(utility_group, new Color("08121a", 0.9f));
		_nine_slice_flexible(WORLD_NAV_FRAME, utility_group, 160.0f, 78.0f,
			new Color(1.0f, 1.0f, 1.0f, 0.9f), 40.0f, 22.0f);
		var menu_hover = _hovered(MORE_MENU_BUTTON);
		var audio_hover = _hovered(AUDIO_SETTINGS_BUTTON);
		if (menu_hover || more_menu_open)
			DrawRect(MORE_MENU_BUTTON.Grow(-7.0f), new Color("b88c48", 0.16f));
		if (audio_hover || audio_settings_open)
			DrawRect(AUDIO_SETTINGS_BUTTON.Grow(-7.0f), new Color("55c9c8", 0.15f));
		var divider_x = (MORE_MENU_BUTTON.End.X + AUDIO_SETTINGS_BUTTON.Position.X) * 0.5f;
		DrawLine(new Vector2(divider_x, utility_group.Position.Y + 10.0f),
			new Vector2(divider_x, utility_group.End.Y - 10.0f), new Color("a9b8bc", 0.32f), 1.0f);

		var menu_center = MORE_MENU_BUTTON.GetCenter();
		var menu_tint = menu_hover || more_menu_open ? new Color("efd18c") : new Color("c7d0d0");
		for (var line_index = 0; line_index < 3; line_index++)
		{
			var line_y = 993.0f + line_index * 8.0f;
			DrawLine(new Vector2(menu_center.X - 14.0f, line_y), new Vector2(menu_center.X + 14.0f, line_y),
				menu_tint, 2.2f);
		}
		_text(SANS, "MENU", new Rect2(MORE_MENU_BUTTON.Position.X + 4.0f, 1022.0f,
			MORE_MENU_BUTTON.Size.X - 8.0f, 17.0f), 9, new Color("e1e5df"), HorizontalAlignment.Center);
		if (game.can_claim_daily())
			DrawCircle(new Vector2(MORE_MENU_BUTTON.End.X - 11.0f, MORE_MENU_BUTTON.Position.Y + 10.0f),
				4.0f, new Color("e8bd67"));

		var audio_center = AUDIO_SETTINGS_BUTTON.GetCenter();
		var audio_icon_center = new Vector2(audio_center.X, AUDIO_SETTINGS_BUTTON.Position.Y + 22.0f);
		var audio_color = audio_hover || audio_settings_open ? new Color("8cdee1") : new Color("c1ced1");
		var speaker = new PackedVector2Array(new[]
		{
			new Vector2(audio_icon_center.X - 20.0f, audio_icon_center.Y - 5.0f),
			new Vector2(audio_icon_center.X - 12.0f, audio_icon_center.Y - 5.0f),
			new Vector2(audio_icon_center.X - 3.0f, audio_icon_center.Y - 13.0f),
			new Vector2(audio_icon_center.X - 3.0f, audio_icon_center.Y + 13.0f),
			new Vector2(audio_icon_center.X - 12.0f, audio_icon_center.Y + 5.0f),
			new Vector2(audio_icon_center.X - 20.0f, audio_icon_center.Y + 5.0f),
		});
		DrawColoredPolygon(speaker, audio_color);
		if (AudioManager.muted)
			DrawLine(audio_icon_center + new Vector2(4.0f, -11.0f), audio_icon_center + new Vector2(22.0f, 11.0f),
				new Color("e6ad94"), 2.0f);
		else
		{
			DrawArc(audio_icon_center + new Vector2(-2.0f, 0.0f), 14.0f, -0.82f, 0.82f, 16, audio_color, 2.0f, true);
			DrawArc(audio_icon_center + new Vector2(-2.0f, 0.0f), 21.0f, -0.56f, 0.56f, 16, audio_color, 2.0f, true);
		}
		var audio_label = AudioManager.muted ? "MUTED" : "AUDIO";
		_text(SANS, audio_label, new Rect2(AUDIO_SETTINGS_BUTTON.Position.X + 4.0f,
			AUDIO_SETTINGS_BUTTON.End.Y - 22.0f, AUDIO_SETTINGS_BUTTON.Size.X - 8.0f, 16.0f),
			9, AudioManager.muted ? new Color("e6ad94") : new Color("d9e0df"), HorizontalAlignment.Center);
		if (shell_keyboard_focus && shell_focus_index == SHELL_FOCUS_MORE)
			DrawRect(MORE_MENU_BUTTON.Grow(3.0f), new Color("8ce6e0", 0.96f), false, 2.0f);
		if (shell_keyboard_focus && shell_focus_index == SHELL_FOCUS_AUDIO)
			DrawRect(AUDIO_SETTINGS_BUTTON.Grow(3.0f), new Color("8ce6e0", 0.96f), false, 2.0f);
		if (_shell_keyboard_available())
			_text(SANS, "TAB / D-PAD NAVIGATE  ·  ENTER / A OPEN", SHELL_KEYBOARD_HINT_RECT,
				9, new Color("98aab0"), HorizontalAlignment.Center);
		if (desktop_message != "")
			_text_fit(SANS, desktop_message, new Rect2(1600.0f, 959.0f, 270.0f, 18.0f),
				10, 8, INK, HorizontalAlignment.Center);
		if (more_menu_open)
			_draw_more_menu();
	}

	protected void _draw_desktop_navigation()
	{
		if (modal == "")
		{
			_draw_world_navigation();
			return;
		}
		// The dock is a quiet, reusable surface. Hit targets and keyboard focus remain
		// on the same rectangles as before; only the visual language is replaced.
		var dock = new Rect2(0, 958, 1920, 122);
		DrawRect(dock, new Color("09141c", 0.97f));
		DrawRect(new Rect2(0, 958, 1920, 2), WithAlpha(TEAL, 0.18f));
		DrawLine(new Vector2(0, 960), new Vector2(1920, 960), new Color("7d929c", 0.28f), 1.0f);
		DrawLine(new Vector2(0, 1079), new Vector2(1920, 1079), new Color("04090d", 0.68f), 1.0f);

		var active_index = _shell_current_navigation_index();
		var active_rect = _nav_rect(active_index);
		var slab_x = nav_slab_x >= 0.0 ? (float)nav_slab_x : active_rect.Position.X;
		var slab = new Rect2(slab_x, active_rect.Position.Y, active_rect.Size.X, active_rect.Size.Y);
		_draw_modern_surface(slab, new Color("17313a", 0.96f), WithAlpha(TEAL, 0.78f), 18, 1);
		_draw_modern_surface(slab.Grow(-4.0f), new Color("142831", 0.56f), WithAlpha(GOLD, 0.26f), 14, 1);

		for (var index = 0; index < NAV_ITEMS.Count; index++)
		{
			var item = AsDictionary(NAV_ITEMS[index]);
			var rect = _nav_rect(index);
			var active = index == active_index;
			var hovered = _hovered(rect);
			if (!active && hovered)
				_draw_modern_surface(rect.Grow(-4.0f), new Color("14222b", 0.84f), new Color("82949c", 0.34f), 15, 1);
			var icon_tint = active ? new Color("91dce0") : new Color("bbc8cb", 0.88f);
			DrawTextureRect(NAV_ICONS[str(item["icon"])],
				new Rect2(rect.Position.X + 18.0f, rect.Position.Y + 18.0f, 44.0f, 44.0f), false, icon_tint);
			_text(SANS, str(item["name"]), new Rect2(rect.Position.X + 72.0f, rect.Position.Y + 26.0f, 136.0f, 22.0f),
				14, active ? new Color("f1eadb") : new Color("a7b4ba"));
			var key_rect = new Rect2(rect.End.X - 34.0f, rect.Position.Y + 30.0f, 20.0f, 18.0f);
			_draw_modern_surface(key_rect, new Color("0b151d", 0.70f), new Color("71848d", 0.26f), 5, 1);
			_text(SANS, str(item["key"]), key_rect, 9, new Color("8d9da2"), HorizontalAlignment.Center);
			if (shell_keyboard_focus && shell_focus_index == index)
				_draw_modern_surface(rect.Grow(4.0f), new Color(0, 0, 0, 0), WithAlpha(TEAL, 0.96f), 20, 2);
		}

		// Menu and Audio share a restrained utility capsule, but retain independent
		// hit rectangles, focus stops and modal ownership.
		var utility_group = _nav_utility_group_rect();
		_draw_modern_surface(utility_group, new Color("111d26", 0.88f), new Color("71828b", 0.42f), 18, 1);
		var menu_hover = _hovered(MORE_MENU_BUTTON);
		var audio_hover = _hovered(AUDIO_SETTINGS_BUTTON);
		var menu_active = more_menu_open;
		var audio_active = audio_settings_open;
		if (menu_hover || menu_active)
			_draw_modern_surface(MORE_MENU_BUTTON.Grow(-4.0f), new Color("1c3038", 0.92f), WithAlpha(GOLD, 0.54f), 13, 1);
		if (audio_hover || audio_active)
			_draw_modern_surface(AUDIO_SETTINGS_BUTTON.Grow(-4.0f), new Color("1c3038", 0.92f), WithAlpha(TEAL, 0.58f), 13, 1);
		var divider_x = (MORE_MENU_BUTTON.End.X + AUDIO_SETTINGS_BUTTON.Position.X) * 0.5f;
		DrawLine(new Vector2(divider_x, utility_group.Position.Y + 10.0f),
			new Vector2(divider_x, utility_group.End.Y - 10.0f), new Color("94a5ab", 0.30f), 1.0f);

		var menu_center_x = MORE_MENU_BUTTON.GetCenter().X;
		for (var line_index = 0; line_index < 3; line_index++)
		{
			var line_y = 995.0f + line_index * 9.0f;
			DrawLine(new Vector2(menu_center_x - 16.0f, line_y), new Vector2(menu_center_x + 16.0f, line_y),
				WithAlpha(menu_active || menu_hover ? GOLD : new Color("c1ced1"), 0.94f), 2.5f);
		}
		_text(SANS, "MENU", new Rect2(MORE_MENU_BUTTON.Position.X + 4.0f, 1024,
			MORE_MENU_BUTTON.Size.X - 8.0f, 18.0f), 10, new Color("d9e0df"), HorizontalAlignment.Center);
		if (game.can_claim_daily())
			DrawCircle(new Vector2(MORE_MENU_BUTTON.End.X - 10, MORE_MENU_BUTTON.Position.Y + 10), 4, new Color("e8bd67"));

		var audio_center = AUDIO_SETTINGS_BUTTON.GetCenter();
		var audio_icon_center = new Vector2(audio_center.X, AUDIO_SETTINGS_BUTTON.Position.Y + 22.0f);
		var audio_color = audio_hover || audio_active ? new Color("8cdee1") : new Color("c1ced1");
		var speaker = new PackedVector2Array(new[]
		{
			new Vector2(audio_icon_center.X - 20.0f, audio_icon_center.Y - 5.0f),
			new Vector2(audio_icon_center.X - 12.0f, audio_icon_center.Y - 5.0f),
			new Vector2(audio_icon_center.X - 3.0f, audio_icon_center.Y - 13.0f),
			new Vector2(audio_icon_center.X - 3.0f, audio_icon_center.Y + 13.0f),
			new Vector2(audio_icon_center.X - 12.0f, audio_icon_center.Y + 5.0f),
			new Vector2(audio_icon_center.X - 20.0f, audio_icon_center.Y + 5.0f),
		});
		DrawColoredPolygon(speaker, audio_color);
		if (AudioManager.muted)
			DrawLine(audio_icon_center + new Vector2(4.0f, -11.0f), audio_icon_center + new Vector2(22.0f, 11.0f), new Color("e6ad94"), 2.0f);
		else
		{
			DrawArc(audio_icon_center + new Vector2(-2.0f, 0.0f), 14.0f, -0.82f, 0.82f, 16, audio_color, 2.0f, true);
			DrawArc(audio_icon_center + new Vector2(-2.0f, 0.0f), 21.0f, -0.56f, 0.56f, 16, audio_color, 2.0f, true);
		}
		var audio_label = AudioManager.muted ? "MUTED" : "AUDIO";
		_text(SANS, audio_label,
			new Rect2(AUDIO_SETTINGS_BUTTON.Position.X + 4.0f, AUDIO_SETTINGS_BUTTON.End.Y - 22.0f,
				AUDIO_SETTINGS_BUTTON.Size.X - 8.0f, 16.0f),
			9, AudioManager.muted ? new Color("e6ad94") : new Color("d9e0df"), HorizontalAlignment.Center);
		if (shell_keyboard_focus && shell_focus_index == SHELL_FOCUS_MORE)
			_draw_modern_surface(MORE_MENU_BUTTON.Grow(4.0f), new Color(0, 0, 0, 0), WithAlpha(TEAL, 0.96f), 20, 2);
		if (shell_keyboard_focus && shell_focus_index == SHELL_FOCUS_AUDIO)
			_draw_modern_surface(AUDIO_SETTINGS_BUTTON.Grow(4.0f), new Color(0, 0, 0, 0), WithAlpha(TEAL, 0.96f), 20, 2);
		if (_shell_keyboard_available())
			_text(SANS, "TAB / D-PAD NAVIGATE  ·  ENTER / A OPEN", SHELL_KEYBOARD_HINT_RECT,
				9, new Color("98aab0"), HorizontalAlignment.Center);
		if (desktop_message != "")
			_text_fit(SANS, desktop_message, new Rect2(1600, 959, 270, 18), 10, 8, INK, HorizontalAlignment.Center);
		if (more_menu_open)
			_draw_more_menu();
	}
}

public partial class Desktop : Hub
{
	protected Rect2 _more_menu_item_rect(int index)
	{
		return new Rect2(1355, 610.0f + index * 73.0f, 495, 62);
	}

	protected void _draw_more_menu()
	{
		_draw_window_chrome(MORE_MENU_PANEL, "JOURNEYS & SETTINGS", MORE_MENU_CLOSE_RECT);
		_draw_escape_hint(MORE_MENU_PANEL, MORE_MENU_CLOSE_RECT);
		var daily = game.daily_variant();
		var relic_total = GAME_STATE.ARTIFACTS.Count;
		var recovered = game.artifacts_owned.Count;
		string[] labels = { "DAILY REWARDS", "FIELD CODEX", "ARTIFACTS", "MOTION" };
		string[] details =
		{
			game.can_claim_daily()
				? $"READY  ·  {daily["tokens"].AsInt32()} TOKENS  +  {daily["coins"].AsInt32()} COINS"
				: "CLAIMED TODAY  ·  FREE OFFER",
			"HEROES, CREATURES & BIOME RECORDS",
			$"{recovered}  /  {relic_total} RELICS RECOVERED",
			"REDUCED MOTION  ·  " + (game.reduced_motion ? "ON" : "OFF"),
		};
		Texture2D[] icons = { ICONS["shop"], NAV_ICONS["deck"], NAV_ICONS["inventory"], null };
		for (var index = 0; index < labels.Length; index++)
		{
			var rect = _more_menu_item_rect(index);
			var hover = _hovered(rect);
			var focused = more_menu_keyboard_focus && more_menu_focus_index == index;
			var row_fill = !hover && !focused ? new Color("15242d", 0.94f) : new Color("1d333b", 0.98f);
			var row_border = !hover && !focused ? new Color("647984", 0.48f) : WithAlpha(GOLD, 0.70f);
			_draw_modern_surface(rect, row_fill, row_border, 13, 1);
			if (focused)
				_draw_modern_surface(rect.Grow(-4.0f), new Color(0, 0, 0, 0), WithAlpha(TEAL, 0.76f), 10, 1);
			if (icons[index] != null)
				DrawTextureRect(icons[index], new Rect2(rect.Position + new Vector2(12, 12), new Vector2(38, 38)), false);
			else
			{
				for (var stroke = 0; stroke < 3; stroke++)
				{
					var y = rect.Position.Y + 18.0f + stroke * 12.0f;
					DrawLine(new Vector2(rect.Position.X + 15.0f, y), new Vector2(rect.Position.X + 49.0f, y),
						WithAlpha(TEAL, 0.72f), 1.6f);
				}
			}
			_text(SERIF_BOLD, labels[index], new Rect2(rect.Position.X + 62, rect.Position.Y + 9, 330, 22),
				14, hover || focused ? GOLD : INK);
			_text(SANS, details[index], new Rect2(rect.Position.X + 62, rect.Position.Y + 34, 390, 17),
				9, index == 3 && game.reduced_motion ? TEAL : MUTED);
			if (index == 3)
			{
				var toggle = new Rect2(rect.End.X - 64, rect.Position.Y + 16, 48, 28);
				_draw_box(toggle, game.reduced_motion ? new Color("416052") : new Color("27383b"), WithAlpha(GOLD, 0.66f));
				DrawCircle(new Vector2(toggle.Position.X + (game.reduced_motion ? 34.0f : 14.0f), toggle.GetCenter().Y),
					8, game.reduced_motion ? GOLD : MUTED);
			}
			else
				_text(SANS, "›", new Rect2(rect.End.X - 38, rect.Position.Y + 14, 24, 25), 18, TEAL, HorizontalAlignment.Center);
		}
		_text(SANS, "D-PAD / UP-DOWN SELECT  ·  ENTER / A OPEN  ·  ESC / B CLOSE",
			new Rect2(MORE_MENU_PANEL.Position.X + 20.0f, MORE_MENU_PANEL.End.Y - 32.0f,
				MORE_MENU_PANEL.Size.X - 40.0f, 18.0f), 9, MUTED, HorizontalAlignment.Center);
	}

	protected void _more_menu_click(int index, bool keyboard_activation = false)
	{
		var restore_shell_focus = keyboard_activation && shell_focus_return_valid;
		more_menu_keyboard_focus = false;
		more_menu_focus_index = 0;
		switch (index)
		{
			case 0:
				_navigate("store");
				break;
			case 1:
				_navigate("codex");
				break;
			case 2:
				_navigate("inventory");
				break;
			case 3:
				more_menu_open = false;
				var saved = game.set_reduced_motion(!game.reduced_motion);
				desktop_message = saved ? "Settings saved." : "Could not save settings.";
				AudioManager.play_sfx("ui_click");
				QueueRedraw();
				break;
		}
		if (restore_shell_focus)
			_shell_restore_return_focus();
	}

	protected Rect2 _audio_focus_rect(int index)
	{
		switch (index)
		{
			case AUDIO_FOCUS_MUTE: return AUDIO_MUTE_BUTTON;
			case AUDIO_FOCUS_MUSIC: return AUDIO_MUSIC_FOCUS_RECT;
			case AUDIO_FOCUS_SFX: return AUDIO_SFX_FOCUS_RECT;
			case AUDIO_FOCUS_PREVIEW: return AUDIO_TEST_BUTTON;
			case AUDIO_FOCUS_DONE: return AUDIO_DONE_BUTTON;
			default: return AUDIO_CLOSE_BUTTON;
		}
	}

	protected Rect2 _audio_focus_hit_rect(int index)
	{
		switch (index)
		{
			case AUDIO_FOCUS_MUTE: return AUDIO_MUTE_BUTTON;
			case AUDIO_FOCUS_MUSIC: return AUDIO_MUSIC_HIT;
			case AUDIO_FOCUS_SFX: return AUDIO_SFX_HIT;
			case AUDIO_FOCUS_PREVIEW: return AUDIO_TEST_BUTTON;
			case AUDIO_FOCUS_DONE: return AUDIO_DONE_BUTTON;
			default: return AUDIO_CLOSE_BUTTON;
		}
	}

	protected float _audio_volume_step(float value, int direction)
	{
		return Mathf.Clamp(value + direction * (float)AUDIO_VOLUME_STEP, 0.0f, 1.0f);
	}

	protected void _audio_adjust_focused_volume(int direction, bool persist = true)
	{
		if (audio_focus_index == AUDIO_FOCUS_MUSIC)
			AudioManager.set_music_volume(_audio_volume_step(AudioManager.music_volume, direction), persist);
		else if (audio_focus_index == AUDIO_FOCUS_SFX)
			AudioManager.set_sfx_volume(_audio_volume_step(AudioManager.sfx_volume, direction), persist);
	}

	protected void _draw_audio_keyboard_focus()
	{
		if (!audio_keyboard_focus)
			return;
		var focus_rect = _audio_focus_rect(audio_focus_index);
		DrawRect(focus_rect.Grow(4.0f), WithAlpha(TEAL, 0.92f), false, 1.5f);
	}

	protected void _draw_audio_settings()
	{
		DrawRect(new Rect2(0, 0, 1920, 1080), new Color(0.005f, 0.01f, 0.015f, 0.48f));
		_draw_window_chrome(AUDIO_SETTINGS_PANEL, "AUDIO SETTINGS", AUDIO_CLOSE_BUTTON, false);
		_draw_escape_hint(AUDIO_SETTINGS_PANEL, AUDIO_CLOSE_BUTTON);
		DrawLine(new Vector2(1340, 575), new Vector2(1830, 575), WithAlpha(GOLD, 0.35f), 1.0f);
		var mute_label = AudioManager.muted ? "SOUND OFF  ·  CLICK TO UNMUTE" : "SOUND ON  ·  CLICK TO MUTE";
		_draw_button(AUDIO_MUTE_BUTTON, mute_label, !AudioManager.muted);
		_draw_audio_slider("MUSIC", AUDIO_MUSIC_TRACK, AudioManager.music_volume, AUDIO_MUSIC_HIT);
		_draw_audio_slider("SOUND EFFECTS", AUDIO_SFX_TRACK, AudioManager.sfx_volume, AUDIO_SFX_HIT);
		_draw_button(AUDIO_TEST_BUTTON, "PREVIEW A SOUND", false);
		_draw_button(AUDIO_DONE_BUTTON, "DONE", true);
		_draw_audio_keyboard_focus();
		_text(SANS, "TAB / D-PAD FOCUS  ·  LEFT/RIGHT ADJUST  ·  ENTER / A SELECT  ·  ESC / B CLOSE",
			new Rect2(AUDIO_SETTINGS_PANEL.Position.X + 20.0f, AUDIO_SETTINGS_PANEL.End.Y - 26.0f,
				AUDIO_SETTINGS_PANEL.Size.X - 40.0f, 14.0f), 8, MUTED, HorizontalAlignment.Center);
	}

	protected void _draw_audio_slider(string label, Rect2 track, float value, Rect2 hit_rect)
	{
		if (_hovered(hit_rect))
		{
			DrawRect(hit_rect.Grow(-3.0f), WithAlpha(TEAL, 0.08f));
			DrawRect(hit_rect.Grow(-3.0f), WithAlpha(TEAL, 0.55f), false, 1.0f);
		}
		_text(SANS, label, new Rect2(1345, track.Position.Y - 15, 102, 24), 11, MUTED);
		_text(SANS, $"{Mathf.RoundToInt(value * 100.0f)}%",
			new Rect2(1792, track.Position.Y - 15, 52, 24), 11, GOLD, HorizontalAlignment.Right);
		DrawRect(track, new Color("26383c"));
		var filled_width = track.Size.X * Mathf.Clamp(value, 0.0f, 1.0f);
		if (filled_width > 0.0f)
			DrawRect(new Rect2(track.Position, new Vector2(filled_width, track.Size.Y)), TEAL);
		var knob_x = track.Position.X + filled_width;
		DrawCircle(new Vector2(knob_x, track.GetCenter().Y), 9.0f, INK);
		DrawCircle(new Vector2(knob_x, track.GetCenter().Y), 9.0f, GOLD, false, 1.5f);
	}

	protected void _audio_set_volume_at_pointer(int index, Vector2 pos, bool persist = true)
	{
		if (index == AUDIO_FOCUS_MUSIC)
		{
			var music_amount = (pos.X - AUDIO_MUSIC_TRACK.Position.X) / AUDIO_MUSIC_TRACK.Size.X;
			AudioManager.set_music_volume(music_amount, persist);
		}
		else if (index == AUDIO_FOCUS_SFX)
		{
			var sfx_amount = (pos.X - AUDIO_SFX_TRACK.Position.X) / AUDIO_SFX_TRACK.Size.X;
			AudioManager.set_sfx_volume(sfx_amount, persist);
		}
	}

	protected void _audio_settings_click(Vector2 pos)
	{
		audio_keyboard_focus = false;
		audio_drag_index = -1;
		if (AUDIO_CLOSE_BUTTON.HasPoint(pos) || AUDIO_DONE_BUTTON.HasPoint(pos))
		{
			audio_settings_open = false;
			AudioManager.play_sfx("ui_click");
		}
		else if (AUDIO_MUTE_BUTTON.HasPoint(pos))
		{
			AudioManager.set_muted(!AudioManager.muted);
			AudioManager.play_sfx("ui_click");
		}
		else if (AUDIO_MUSIC_HIT.HasPoint(pos))
		{
			_audio_set_volume_at_pointer(AUDIO_FOCUS_MUSIC, pos);
			AudioManager.play_sfx("ui_click");
		}
		else if (AUDIO_SFX_HIT.HasPoint(pos))
		{
			_audio_set_volume_at_pointer(AUDIO_FOCUS_SFX, pos);
			AudioManager.play_sfx("ui_click");
		}
		else if (AUDIO_TEST_BUTTON.HasPoint(pos))
			AudioManager.play_sfx("card_select");
		else if (AUDIO_SETTINGS_PANEL.HasPoint(pos))
			return;
		else
			audio_settings_open = false;
	}
}

public partial class Desktop : Hub
{
	protected Rect2 _world_panel_rect(int page)
	{
		var scroll = world_offset / 720.0f * WORLD_VIEW.Size.X;
		if (page == 0)
			return new Rect2(WORLD_VIEW.Position - new Vector2(scroll, 0), WORLD_VIEW.Size);
		return new Rect2(WORLD_VIEW.Position + new Vector2(WORLD_VIEW.Size.X - WORLD_OVERLAP - scroll, 0),
			new Vector2(WORLD_VIEW.Size.X + WORLD_OVERLAP, WORLD_VIEW.Size.Y));
	}

	protected Vector2 _world_marker_position(GdDictionary place)
	{
		var local = place["pos"].AsVector2();
		var panel = _world_panel_rect(place["page"].AsInt32());
		return panel.Position + new Vector2(local.X / 1138.0f * panel.Size.X, local.Y);
	}

	protected bool _world_marker_contains_point(Vector2 center, Vector2 point)
	{
		return point.DistanceTo(center) < 80.0f
			|| new Rect2(center.X - 114.0f, center.Y + 55.0f, 228.0f, 60.0f).HasPoint(point);
	}

	protected bool _world_marker_pointer_hovered(Vector2 center)
	{
		var pointer = GetLocalMousePosition();
		return _world_marker_contains_point(center, pointer) && _is_interactive(pointer);
	}

	protected int _world_page_index()
	{
		return world_offset < 360.0f ? 0 : 1;
	}

	protected GdArray _world_visible_places()
	{
		// Destination medallions are the visible page's destination list.
		var page_idx = _world_page_index();
		var output = new GdArray();
		foreach (Variant place_value in WORLD_PLACES)
		{
			var place = AsDictionary(place_value);
			if (place["page"].AsInt32() == page_idx)
				output.Add(place);
		}
		return output;
	}

	protected Vector3 _world_atmosphere_state(float time_value = -1.0f, float page_offset_value = -1.0f)
	{
		var t = time_value < 0.0f ? _ambience_time() : Mathf.Max(0.0f, time_value);
		if (game.reduced_motion)
			t = 0.0f;
		var page_offset = page_offset_value < 0.0f ? world_offset : page_offset_value;
		var pan = Mathf.Clamp(page_offset / 720.0f, 0.0f, 1.0f);
		// This authored GDScript motion is the primary atmosphere, not a fallback
		// placeholder. It remains available on machines without the optional native
		// extension and is deliberately wide enough to read over the painted sky.
		var cloud = 52.0f * Mathf.Sin(t * 0.20f) + 23.0f * Mathf.Sin(t * 0.071f + 0.8f) + 18.0f * (pan - 0.5f);
		var rays = 31.0f * Mathf.Sin(t * 0.12f + 1.4f) + 12.0f * (pan - 0.5f);
		var light = 0.58f + 0.17f * Mathf.Sin(t * 0.52f) + 0.07f * Mathf.Sin(t * 1.31f + 0.6f);
		if (native_atmosphere != null)
		{
			var native_sample = native_atmosphere.Call("sample", t, page_offset, game.reduced_motion).AsVector3();
			cloud += native_sample.X * 0.35f;
			rays += native_sample.Y * 0.45f;
			light = Mathf.Lerp(light, native_sample.Z, 0.28f);
		}
		return new Vector3(cloud, rays, Mathf.Clamp(light, 0.35f, 0.95f));
	}

	protected float _world_lantern_intensity(int index, float time_value = -1.0f)
	{
		var t = time_value < 0.0f ? _ambience_time() : Mathf.Max(0.0f, time_value);
		if (game.reduced_motion)
			return 0.74f;
		var pulse = 0.66f + 0.20f * Mathf.Sin(t * (0.93f + (index % 3) * 0.12f) + index * 1.37f);
		pulse += 0.12f * Mathf.Sin(t * (5.8f + (index % 4) * 0.7f) + index * 2.19f);
		var blackout = Mathf.PosMod(t * (0.13f + (index % 3) * 0.018f) + index * 0.31f, 8.6f);
		if (blackout < 0.16f && index % 3 == 0)
			pulse = 0.025f;
		else if (blackout > 7.98f && index % 4 == 1)
			pulse = 0.08f;
		if (native_atmosphere != null)
			pulse = Mathf.Lerp(pulse, (float)native_atmosphere.Call("sample_lantern", index, t, false).AsDouble(), 0.18f);
		return Mathf.Clamp(pulse, 0.025f, 1.0f);
	}

	protected Vector3 _world_water_glint_state(int page, int index)
	{
		if (game.reduced_motion)
			return new Vector3(0.0f, 0.0f, 0.12f);
		var t = _ambience_time();
		var phase = t * 0.54f + (page * 10 + index) * 0.83f;
		var dx = 10.0f * Mathf.Sin(phase * 0.48f) + 2.5f * Mathf.Sin(phase * 0.9f);
		var dy = 2.2f * Mathf.Sin(phase * 0.34f + 0.8f);
		var opacity = 0.13f + 0.10f * (0.5f + 0.5f * Mathf.Sin(phase * 1.25f));
		if (native_atmosphere != null)
		{
			var native_glint = native_atmosphere.Call("sample_water_glint", page * 10 + index, t, false).AsVector3();
			dx += native_glint.X * 0.6f;
			dy += native_glint.Y * 0.6f;
			opacity = Mathf.Lerp(opacity, native_glint.Z, 0.22f);
		}
		return new Vector3(dx, dy, opacity);
	}

	protected Vector3 _world_ember_state(int index)
	{
		if (game.reduced_motion)
			return Vector3.Zero;
		var t = _ambience_time();
		var phase = Mathf.PosMod(t * 0.042f + index * 0.173f, 1.0f);
		var x = 0.08f + Mathf.PosMod(index * 0.153f + Mathf.Sin(t * 0.27f + index) * 0.015f, 0.84f);
		var y = 0.91f - phase * 0.24f;
		var alpha = 0.38f * Mathf.Sin(phase * Mathf.Pi);
		if (native_atmosphere != null)
		{
			var native_ember = native_atmosphere.Call("sample_ember", index, t, false).AsVector3();
			alpha = Mathf.Max(alpha, native_ember.Z * 0.5f);
		}
		return new Vector3(x + Mathf.Sin(t * 0.4f + index) * 0.006f, y, alpha);
	}

	protected void _draw_world_wind()
	{
		if (game.reduced_motion)
			return;
		var texture_width = (float)OPENING_WIND.GetWidth();
		var t = _ambience_time();
		for (var layer = 0; layer < 2; layer++)
		{
			var phase = Mathf.PosMod(t * (34.0f + layer * 19.0f), texture_width);
			var y = WORLD_VIEW.Position.Y + 74.0f + layer * 326.0f;
			var tint = new Color(0.86f, 0.94f, 0.97f, layer == 0 ? 0.17f : 0.11f);
			for (var tile = 0; tile < 2; tile++)
			{
				var x = WORLD_VIEW.Position.X - phase + tile * texture_width;
				_draw_texture_clipped(OPENING_WIND, new Rect2(x, y, texture_width, 340.0f), WORLD_VIEW, tint);
			}
		}
	}

	protected PackedVector2Array _world_route_curve(Vector2 start, Vector2 finish, float bend)
	{
		var direction = finish - start;
		var normal = new Vector2(-direction.Y, direction.X).Normalized();
		var control = (start + finish) * 0.5f + normal * bend;
		var points = new PackedVector2Array();
		for (var segment = 0; segment < 33; segment++)
		{
			var t = segment / 32.0f;
			var inverse_t = 1.0f - t;
			points.Append(start * inverse_t * inverse_t + control * 2.0f * inverse_t * t + finish * t * t);
		}
		return points;
	}

	protected void _draw_world_routes()
	{
		var pulse = 1.0f;
		if (!game.reduced_motion)
			pulse = 0.90f + 0.10f * Mathf.Sin((float)_atmos_t * 1.15f);
		for (var page = 0; page < WORLD_ROUTE_LINKS.Count; page++)
		{
			var marker_positions = new GdDictionary();
			foreach (Variant place_value in WORLD_PLACES)
			{
				var place = AsDictionary(place_value);
				if (place["page"].AsInt32() == page)
					marker_positions[str(place["id"])] = _world_marker_position(place);
			}
			var links = WORLD_ROUTE_LINKS[page].AsGodotArray();
			foreach (Variant link_value in links)
			{
				var link = AsDictionary(link_value);
				var from_id = str(link["from"]);
				var to_id = str(link["to"]);
				if (!marker_positions.ContainsKey(from_id) || !marker_positions.ContainsKey(to_id))
					continue;
				var points = _world_route_curve(marker_positions[from_id].AsVector2(),
					marker_positions[to_id].AsVector2(), link["bend"].AsSingle());
				// Keep the route readable over the painting without making the map
				// look like a glowing wireframe.
				DrawPolyline(points, new Color(0.94f, 0.53f, 0.22f, 0.10f * pulse), 7.0f, true);
				DrawPolyline(points, new Color(1.0f, 0.70f, 0.39f, 0.44f * pulse), 2.4f, true);
				DrawPolyline(points, new Color(1.0f, 0.88f, 0.68f, 0.68f * pulse), 1.0f, true);
			}
		}
	}

	protected void _draw_world_page_controls()
	{
		// Ornate map tabs remain exactly inside the established click rectangles.
		var page = _world_page_index();
		var group = new Rect2(WORLD_PAGE_BACK.Position,
			new Vector2(WORLD_PAGE_NEXT.End.X - WORLD_PAGE_BACK.Position.X, WORLD_PAGE_BACK.Size.Y));
		DrawRect(group.Grow(3.0f), new Color("060c11", 0.9f));
		DrawRect(group.Grow(3.0f), new Color("8b9ba0", 0.38f), false, 1.0f);
		Rect2[] segment_rects = { WORLD_PAGE_BACK, WORLD_PAGE_NEXT };
		string[] labels = { "WILDS", "SETTLEMENT" };
		for (var index = 0; index < segment_rects.Length; index++)
		{
			var hit_rect = segment_rects[index];
			var selected = index == page;
			var hovered = _hovered(hit_rect);
			var visual_rect = hit_rect.Grow(-3.0f);
			var button_texture = selected ? BUTTON_PRIMARY_ORNATE : BUTTON_SECONDARY_ORNATE;
			var button_tint = new Color(1.0f, 1.0f, 1.0f, selected ? 0.98f : 0.80f);
			if (hovered && !selected)
				button_tint = new Color(0.90f, 1.0f, 1.0f, 0.98f);
			_nine_slice_flexible(button_texture, visual_rect, 34.0f, 14.0f, button_tint);
			if (selected)
			{
				DrawRect(visual_rect.Grow(-14.0f), new Color("14676b", 0.22f));
				// A restrained teal rule balances the gold pressed-frame art.
				DrawLine(new Vector2(visual_rect.Position.X + 42.0f, visual_rect.End.Y - 8.0f),
					new Vector2(visual_rect.End.X - 42.0f, visual_rect.End.Y - 8.0f), new Color("59d4cf", 0.84f), 1.5f);
			}
			_text(SERIF_BOLD, labels[index], new Rect2(hit_rect.Position.X + 8.0f,
				hit_rect.Position.Y + 18.0f, hit_rect.Size.X - 16.0f, 24.0f),
				14, selected ? new Color("f2e9d7") : new Color("c8d0ce"), HorizontalAlignment.Center);
		}
		var divider_x = (WORLD_PAGE_BACK.End.X + WORLD_PAGE_NEXT.Position.X) * 0.5f;
		DrawLine(new Vector2(divider_x, group.Position.Y + 13.0f),
			new Vector2(divider_x, group.End.Y - 13.0f), new Color("9caeb1", 0.32f), 1.0f);
	}

	protected void _draw_world_page_indicator()
	{
		// Keep page context attached to its selector instead of duplicating it in a
		// second floating card near the center of the map.
		var group_width = WORLD_PAGE_NEXT.End.X - WORLD_PAGE_BACK.Position.X;
		var rect = new Rect2(WORLD_PAGE_BACK.Position.X, WORLD_PAGE_BACK.End.Y + 5.0f, group_width, 25.0f);
		var destination_count = _world_visible_places().Count;
		_text(SANS, $"{destination_count} DESTINATIONS  ·  {_world_page_index() + 1} / 2  ·  DRAG TO PAN",
			rect, 10, new Color("d4dddc"), HorizontalAlignment.Center);
	}
}

public partial class Desktop : Hub
{
	protected void _draw_desktop_world()
	{
		Texture2D atlas_texture = null;
		if (world_atlas_viewport != null)
			atlas_texture = world_atlas_viewport.GetTexture();
		if (atlas_texture != null)
			DrawTextureRect(atlas_texture, WORLD_VIEW, false);
		else
		{
			// Loading fallback only; the normal desktop World presentation uses the
			// generated 3D relief scene, not these 2D source plates.
			_draw_world_segment(WORLD_WILDS, 0);
			_draw_world_segment(WORLD_SETTLEMENT, 1);
			_draw_world_lanterns();
			_draw_water_glints();
			_draw_world_routes();
		}
		foreach (Variant place_value in WORLD_PLACES)
		{
			var place = AsDictionary(place_value);
			var p = _world_marker_position(place);
			if (p.X < WORLD_VIEW.Position.X + 110 || p.X > WORLD_VIEW.End.X - 110)
				continue;
			_draw_world_marker(place, p);
		}
		_draw_world_page_controls();
		_draw_world_page_indicator();
		_draw_world_expedition_card();
	}

	protected Rect2 _world_source_rect(Texture2D texture, Rect2 panel)
	{
		var texture_size = new Vector2(texture.GetWidth(), texture.GetHeight());
		var aspect = panel.Size.X / panel.Size.Y;
		var source_size = new Vector2(Mathf.Min(texture_size.X, texture_size.Y * aspect), Mathf.Min(texture_size.Y, texture_size.X / aspect));
		return new Rect2((texture_size - source_size) / 2.0f, source_size);
	}

	protected Vector2 _world_art_position(Texture2D texture, int page, Vector2 pixel)
	{
		var panel = _world_panel_rect(page);
		var source = _world_source_rect(texture, panel);
		return panel.Position + (pixel - source.Position) / source.Size * panel.Size;
	}

	protected void _draw_world_segment(Texture2D texture, int page)
	{
		var panel = _world_panel_rect(page);
		var visible = panel.Intersection(WORLD_VIEW);
		if (visible.Size.X <= 0.0f || visible.Size.Y <= 0.0f)
			return;
		var source = _world_source_rect(texture, panel);
		var relative = (visible.Position - panel.Position) / panel.Size;
		var visible_source = new Rect2(source.Position + relative * source.Size, visible.Size / panel.Size * source.Size);
		// bg_pan (wipe-only) keeps the world art travelling with the transition.
		if (Mathf.Abs((float)bg_pan) > 0.01f)
			DrawSetTransform(new Vector2((float)bg_pan, 0));
		DrawTextureRectRegion(texture, visible, visible_source);
		if (Mathf.Abs((float)bg_pan) > 0.01f)
			DrawSetTransform(new Vector2(_transition_content_offset(), 0));
	}

	protected void _draw_water_glints()
	{
		for (var page = 0; page < 2; page++)
		{
			var texture = page == 0 ? WORLD_WILDS : WORLD_SETTLEMENT;
			var panel = _world_panel_rect(page);
			var glints = WATER_GLINTS[page].AsGodotArray();
			for (var i = 0; i < glints.Count; i++)
			{
				var wave = _world_water_glint_state(page, i);
				var center = _world_art_position(texture, page, glints[i].AsVector2()) + new Vector2(wave.X, wave.Y);
				var glint = new Rect2(center - new Vector2(24, 2), new Vector2(48, 4));
				var visible = glint.Intersection(WORLD_VIEW).Intersection(panel);
				if (visible.Size.X <= 0.0f || visible.Size.Y <= 0.0f)
					continue;
				var light_size = new Vector2(WORLD_LIGHT.GetWidth(), WORLD_LIGHT.GetHeight());
				var mask_pos = (visible.Position - glint.Position) / glint.Size * light_size;
				var mask_size = visible.Size / glint.Size * light_size;
				DrawTextureRectRegion(WORLD_LIGHT, visible, new Rect2(mask_pos, mask_size), new Color(0.70f, 0.85f, 1.0f, wave.Z));
			}
		}
	}

	protected void _draw_world_lanterns()
	{
		for (var i = 0; i < WORLD_LANTERNS.Count; i++)
		{
			var lamp = AsDictionary(WORLD_LANTERNS[i]);
			var page = lamp["page"].AsInt32();
			var texture = page == 0 ? WORLD_WILDS : WORLD_SETTLEMENT;
			var intensity = _world_lantern_intensity(i);
			var center = _world_art_position(texture, page, lamp["point"].AsVector2());
			var radius = lamp["radius"].AsSingle();
			var panel = _world_panel_rect(page);
			var outer = new Rect2(center - Vector2.One * radius * 1.65f, Vector2.One * radius * 3.3f);
			var inner = new Rect2(center - Vector2.One * radius, Vector2.One * radius * 2.0f);
			Rect2[] pass_rects = { outer, inner };
			for (var pass_index = 0; pass_index < pass_rects.Length; pass_index++)
			{
				var pass_rect = pass_rects[pass_index];
				var visible = pass_rect.Intersection(WORLD_VIEW).Intersection(panel);
				if (visible.Size.X <= 0.0f || visible.Size.Y <= 0.0f)
					continue;
				var source_scale = new Vector2(WORLD_LIGHT.GetWidth(), WORLD_LIGHT.GetHeight()) / pass_rect.Size;
				var source_pos = (visible.Position - pass_rect.Position) * source_scale;
				var source_size = visible.Size * source_scale;
				var warm = pass_index == 0
					? new Color(1.0f, 0.61f, 0.28f, 0.18f * intensity)
					: new Color(1.0f, 0.72f, 0.38f, 0.39f * intensity);
				DrawTextureRectRegion(WORLD_LIGHT, visible, new Rect2(source_pos, source_size), warm);
			}
			if (intensity < 0.10f)
			{
				var dim_rect = new Rect2(center - Vector2.One * radius * 0.48f, Vector2.One * radius * 0.96f);
				var visible_dim = dim_rect.Intersection(WORLD_VIEW).Intersection(panel);
				if (visible_dim.Size.X > 0.0f && visible_dim.Size.Y > 0.0f)
				{
					var dim_pos = (visible_dim.Position - dim_rect.Position) / dim_rect.Size * new Vector2(WORLD_LIGHT.GetWidth(), WORLD_LIGHT.GetHeight());
					var dim_size = visible_dim.Size / dim_rect.Size * new Vector2(WORLD_LIGHT.GetWidth(), WORLD_LIGHT.GetHeight());
					DrawTextureRectRegion(WORLD_LIGHT, visible_dim, new Rect2(dim_pos, dim_size), new Color(0.025f, 0.036f, 0.04f, 0.6f));
				}
			}
		}
	}

	protected void _draw_world_embers()
	{
		if (game.reduced_motion)
			return;
		for (var i = 0; i < 16; i++)
		{
			var ember = _world_ember_state(i);
			if (ember.Z <= 0.0f)
				continue;
			var center = WORLD_VIEW.Position + new Vector2(ember.X * WORLD_VIEW.Size.X - world_offset / 720.0f * WORLD_VIEW.Size.X, ember.Y * WORLD_VIEW.Size.Y);
			var radius = 3.0f + i % 3;
			var sprite = new Rect2(center - Vector2.One * radius * 2.0f, Vector2.One * radius * 4.0f);
			var visible = sprite.Intersection(WORLD_VIEW);
			if (visible.Size.X <= 0.0f || visible.Size.Y <= 0.0f)
				continue;
			var light_size = new Vector2(WORLD_LIGHT.GetWidth(), WORLD_LIGHT.GetHeight());
			var source_pos = (visible.Position - sprite.Position) / sprite.Size * light_size;
			var source_size = visible.Size / sprite.Size * light_size;
			DrawTextureRectRegion(WORLD_LIGHT, visible, new Rect2(source_pos, source_size), new Color(1.0f, 0.59f, 0.29f, ember.Z));
		}
	}

	protected bool _world_destination_is_live(string destination)
	{
		return !WORLD_UNAVAILABLE_DESTINATIONS.ContainsKey(destination);
	}

	protected bool _world_expedition_visible()
	{
		return _world_page_index() == 0;
	}

	protected GdDictionary _world_next_expedition()
	{
		var index = game.campaign_next_stage();
		if (index < 0 || index >= GAME_STATE.STAGES.Count)
			return new GdDictionary();
		var stage = GAME_STATE.STAGES[index];
		var biome_index = index / GAME_STATE.CAMPAIGN_NODES_PER_BIOME;
		if (biome_index < 0 || biome_index >= GAME_STATE.CAMPAIGN_BIOMES.Count)
			return new GdDictionary();
		var route_slot = index % GAME_STATE.CAMPAIGN_NODES_PER_BIOME;
		return new GdDictionary
		{
			["index"] = index,
			["stage"] = stage,
			["biome"] = GAME_STATE.CAMPAIGN_BIOMES[biome_index],
			["route"] = GAME_STATE.CAMPAIGN_ROUTE_LABELS[route_slot],
		};
	}

	protected string _world_expedition_destination()
	{
		return !game.deck_ready() ? "deck" : "campaign";
	}

	protected void _activate_world_expedition()
	{
		if (modal != "" || !_world_expedition_visible())
			return;
		var destination = _world_expedition_destination();
		if (shell_keyboard_focus)
			shell_focus_index = _shell_navigation_index_for(destination);
		_navigate(destination);
	}

	protected void _draw_world_framed_panel(Rect2 rect, Color accent = default)
	{
		if (accent == default)
			accent = GOLD;
		DrawRect(new Rect2(rect.Position + new Vector2(4.0f, 7.0f), rect.Size), new Color("020509", 0.82f));
		DrawRect(rect, new Color("071018", 0.96f));
		_nine_slice_flexible(TEX_ORNATE_PANEL, rect, 112.0f, 78.0f,
			new Color(1.0f, 1.0f, 1.0f, 0.96f), 34.0f, 32.0f);
		DrawRect(rect.Grow(-8.0f), new Color("050b10", 0.22f), false, 1.0f);
		DrawLine(new Vector2(rect.Position.X + 14.0f, rect.Position.Y + 7.0f),
			new Vector2(rect.End.X - 14.0f, rect.Position.Y + 7.0f), WithAlpha(accent, 0.62f), 1.0f);
		Vector2[] corners =
		{
			new Vector2(rect.Position.X + 17.0f, rect.Position.Y + 17.0f),
			new Vector2(rect.End.X - 17.0f, rect.Position.Y + 17.0f),
			new Vector2(rect.Position.X + 17.0f, rect.End.Y - 17.0f),
			new Vector2(rect.End.X - 17.0f, rect.End.Y - 17.0f),
		};
		foreach (var corner in corners)
		{
			DrawCircle(corner, 3.0f, new Color("101820", 0.96f));
			DrawCircle(corner, 1.35f, WithAlpha(accent, 0.75f));
		}
	}

	protected void _draw_world_expedition_button(Rect2 rect, string label)
	{
		var hovered = _hovered(rect);
		var pressed = hovered && Input.IsMouseButtonPressed(MouseButton.Left);
		var visual_rect = rect;
		if (pressed)
			visual_rect.Position += new Vector2(0, 1.5f);
		_nine_slice_flexible(BUTTON_PRIMARY_ORNATE, visual_rect, 38.0f, 14.0f,
			new Color(1.0f, 1.0f, 1.0f, hovered ? 1.0f : 0.94f));
		if (hovered)
			DrawRect(visual_rect.Grow(-13.0f), new Color("4ed3c9", 0.11f));
		var label_rect = new Rect2(rect.Position.X + 15.0f, rect.Position.Y + 13.0f,
			rect.Size.X - 100.0f, rect.Size.Y - 22.0f);
		_text_fit(SERIF_BOLD, label, label_rect, 15, 10,
			hovered ? new Color("fff1cf") : new Color("f2e4c4"), HorizontalAlignment.Center);
		_text(SERIF_BOLD, "›", new Rect2(rect.End.X - 49.0f, rect.Position.Y + 11.0f, 25.0f, 28.0f),
			23, new Color("f3d58f"), HorizontalAlignment.Center);
	}

	protected void _draw_world_expedition_card()
	{
		if (!_world_expedition_visible())
			return;
		var panel = WORLD_EXPEDITION_PANEL;
		var info = _world_next_expedition();
		var has_frontier = !info.IsEmpty();
		var accent = GOLD;
		if (has_frontier)
		{
			var stage_biome = AsDictionary(info["biome"]);
			accent = new Color(str(stage_biome.GetValueOrDefault("tint", "d9b978")));
		}
		_draw_world_framed_panel(panel, accent);
		DrawRect(new Rect2(panel.Position + new Vector2(4.0f, 23.0f), new Vector2(3.0f, panel.Size.Y - 46.0f)),
			WithAlpha(accent, 0.82f));
		var briefing_plate = new Rect2(panel.Position.X + 13.0f, panel.Position.Y + 12.0f, 261.0f, 37.0f);
		_nine_slice_flexible(BUTTON_SECONDARY_ORNATE, briefing_plate, 32.0f, 12.0f,
			new Color(0.94f, 1.0f, 1.0f, 0.88f), 24.0f, 11.0f);
		DrawTextureRect(ICONS["campaign"], new Rect2(panel.Position + new Vector2(22.0f, 18.0f),
			new Vector2(30.0f, 30.0f)), false, WithAlpha(accent, 0.96f));
		_text(SANS, "FIELD BRIEFING", new Rect2(panel.Position.X + 62.0f, panel.Position.Y + 20.0f,
			210.0f, 18.0f), 11, new Color("d2d9d4"));
		var badge = new Rect2(panel.End.X - 111.0f, panel.Position.Y + 17.0f, 88.0f, 25.0f);
		_nine_slice_flexible(BUTTON_SECONDARY_ORNATE, badge, 26.0f, 10.0f,
			new Color(1.0f, 0.94f, 0.78f, 0.88f), 18.0f, 8.0f);
		var next_index = info.GetValueOrDefault("index", -1).AsInt32();
		var progress_label = $"{Mathf.Min(next_index + 1, GAME_STATE.STAGES.Count):00} / {GAME_STATE.STAGES.Count:00}";
		if (!has_frontier)
			progress_label = $"{Mathf.Clamp(game.completed, 0, GAME_STATE.STAGES.Count):00} / {GAME_STATE.STAGES.Count:00}";
		_text(SANS, progress_label, new Rect2(badge.Position.X + 3.0f, badge.Position.Y + 5.0f,
			badge.Size.X - 6.0f, 15.0f), 10, new Color("e4d7b4"), HorizontalAlignment.Center);

		var stage = has_frontier ? AsDictionary(info["stage"]) : new GdDictionary();
		var biome = has_frontier ? AsDictionary(info["biome"]) : new GdDictionary();
		var stage_name = has_frontier ? str(stage.GetValueOrDefault("name", "The road ahead")) : "ALL ROADS EXPLORED";
		_text_fit(SERIF_BOLD, stage_name, new Rect2(panel.Position.X + 24.0f, panel.Position.Y + 61.0f,
			panel.Size.X - 48.0f, 34.0f), 24, 17, new Color("f0e8d9"));
		var biome_name = str(biome.GetValueOrDefault("name", "The Ashen Road"));
		var route_name = has_frontier ? str(info.GetValueOrDefault("route", "FRONTIER")) : "FRONTIER COMPLETE";
		_text_fit(SANS, $"{biome_name.ToUpperInvariant()}  ·  {route_name}",
			new Rect2(panel.Position.X + 25.0f, panel.Position.Y + 99.0f, panel.Size.X - 50.0f, 18.0f),
			10, 8, accent);
		var subtitle = str(stage.GetValueOrDefault("subtitle", "Every road beyond this point has been cleared."));
		_text_wrap(SANS, subtitle, new Rect2(panel.Position.X + 25.0f, panel.Position.Y + 127.0f,
			panel.Size.X - 50.0f, 42.0f), 12, new Color("c1cbca"), 2);
		DrawLine(new Vector2(panel.Position.X + 24.0f, panel.Position.Y + 181.0f),
			new Vector2(panel.End.X - 24.0f, panel.Position.Y + 181.0f), new Color("91a4a9", 0.22f), 1.0f);

		var kind = has_frontier ? str(stage.GetValueOrDefault("kind", "route")) : "complete";
		var kind_label = "BATTLE";
		switch (kind)
		{
			case "elite": kind_label = "ELITE"; break;
			case "boss": kind_label = "GUARDIAN"; break;
			case "event": kind_label = "CHOICE"; break;
			case "rest": kind_label = "REST STOP"; break;
			case "treasure": kind_label = "CACHE"; break;
			case "complete": kind_label = "CLEARED"; break;
		}
		var kind_chip = new Rect2(panel.Position.X + 24.0f, panel.Position.Y + 194.0f, 128.0f, 25.0f);
		_draw_modern_surface(kind_chip, WithAlpha(accent, 0.12f), WithAlpha(accent, 0.44f), 8, 1);
		_text(SANS, kind_label, new Rect2(kind_chip.Position.X + 3.0f, kind_chip.Position.Y + 5.0f,
			kind_chip.Size.X - 6.0f, 15.0f), 9, new Color("eadfca"), HorizontalAlignment.Center);
		if (has_frontier && game.campaign_stage_is_battle(next_index))
		{
			var bounty = game.campaign_battle_first_clear_reward(next_index, 1);
			_text(SANS, $"FIRST CLEAR  ·  {bounty}+ COINS",
				new Rect2(panel.Position.X + 166.0f, panel.Position.Y + 197.0f, panel.Size.X - 190.0f, 20.0f),
				10, new Color("efd18c"));
		}
		else
			_text(SANS, has_frontier ? "ROUTE REWARD SHOWN BEFORE ENTRY" : "RETURN TO REVIEW THE MAP",
				new Rect2(panel.Position.X + 166.0f, panel.Position.Y + 197.0f, panel.Size.X - 190.0f, 20.0f),
				9, new Color("b2c0c0"));

		var ready = game.deck_ready();
		var formation_text = $"{Mathf.Min(game.selected.Count, 8)} / 8 UNITS  ·  FORMATION READY";
		if (!ready)
			formation_text = $"{Mathf.Min(game.selected.Count, 8)} / 8 UNITS  ·  COMPLETE YOUR DECK";
		var status_color = ready ? new Color("9ad8b3") : new Color("edc27d");
		DrawCircle(new Vector2(panel.Position.X + 32.0f, panel.Position.Y + 239.0f), 5.0f, status_color);
		_text_fit(SANS, formation_text, new Rect2(panel.Position.X + 45.0f, panel.Position.Y + 230.0f,
			panel.Size.X - 69.0f, 20.0f), 11, 9, status_color);

		var completed_nodes = Mathf.Clamp(game.completed, 0, GAME_STATE.STAGES.Count);
		var progress_text = $"ROAD PROGRESS  ·  {completed_nodes} / {GAME_STATE.STAGES.Count} NODES";
		_text(SANS, progress_text, new Rect2(panel.Position.X + 25.0f, panel.Position.Y + 267.0f,
			panel.Size.X - 50.0f, 15.0f), 9, new Color("a7b7ba"));
		var track = new Rect2(panel.Position.X + 25.0f, panel.Position.Y + 286.0f, panel.Size.X - 50.0f, 4.0f);
		DrawRect(track, new Color(0.016f, 0.035f, 0.055f, 0.92f));
		if (completed_nodes > 0)
			DrawRect(new Rect2(track.Position, new Vector2(track.Size.X * (float)completed_nodes / Mathf.Max(1, GAME_STATE.STAGES.Count), track.Size.Y)), WithAlpha(accent, 0.88f));
		DrawRect(track, new Color("83969b", 0.32f), false, 1.0f);

		var action_label = ready ? "PLAN EXPEDITION" : "BUILD YOUR FORMATION";
		if (!has_frontier)
			action_label = "REVIEW CAMPAIGN MAP";
		_draw_world_expedition_button(WORLD_EXPEDITION_BUTTON, action_label);
		if (shell_keyboard_focus && shell_focus_index == SHELL_FOCUS_WORLD)
			DrawRect(WORLD_EXPEDITION_BUTTON.Grow(4.0f), new Color("6de5d8", 0.96f), false, 2.0f);
		var enter_hint = new Rect2(WORLD_EXPEDITION_BUTTON.End.X - 81.0f,
			WORLD_EXPEDITION_BUTTON.Position.Y + 17.0f, 25.0f, 18.0f);
		DrawRect(enter_hint, new Color("071017", 0.74f));
		DrawRect(enter_hint, new Color("dfc17d", 0.62f), false, 1.0f);
		_text(SANS, "↵", enter_hint, 11, new Color("f0dfb7"), HorizontalAlignment.Center);
	}
}

public partial class Desktop : Hub
{
	protected PackedVector2Array _world_medallion_points(Vector2 center, float radius, float rotation = -Mathf.Pi * 0.5f)
	{
		var points = new PackedVector2Array();
		for (var side = 0; side < 8; side++)
		{
			var angle = rotation + Mathf.Tau * side / 8.0f;
			points.Append(center + new Vector2(Mathf.Cos(angle), Mathf.Sin(angle)) * radius);
		}
		return points;
	}

	protected void _draw_world_marker(GdDictionary place, Vector2 p)
	{
		var destination = str(place.GetValueOrDefault("id", ""));
		var featured = destination == "campaign";
		var available = _world_destination_is_live(destination);
		var radius = featured ? 68.0f : 58.0f;
		var hovered = _world_marker_pointer_hovered(p);
		var accent = featured ? new Color("79d8d2") : new Color("d7bd80");
		if (!available)
			accent = new Color("95a0a1");
		if (hovered)
		{
			var pulse = game.reduced_motion ? 0.62f : 0.50f + 0.20f * Mathf.Sin((float)_atmos_t * 2.0f);
			var halo = radius + 42.0f;
			DrawTextureRect(WORLD_LIGHT,
				new Rect2(p - Vector2.One * halo, Vector2.One * halo * 2.0f), false,
				new Color(accent, 0.12f + 0.07f * pulse));
			DrawCircle(p, radius + 12.0f, new Color(accent, 0.08f + 0.07f * pulse));
			var orbit_start = game.reduced_motion ? 0.0f : Mathf.PosMod((float)_atmos_t * 0.56f, Mathf.Tau);
			DrawArc(p, radius + 17.0f, orbit_start, orbit_start + Mathf.Pi * 0.78f, 48,
				new Color(accent, 0.70f), 1.7f, true);
		}

		// A beveled octagonal brooch reads as a physical wayfinding marker on the
		// atlas; only the Campaign sigil carries the brighter active teal edge.
		var outer_points = _world_medallion_points(p + new Vector2(0.0f, 7.0f), radius + 13.0f);
		var outer_closed = outer_points.Duplicate();
		outer_closed.Append(outer_points[0]);
		DrawColoredPolygon(outer_points, new Color("03070a", 0.82f));
		var metal_points = _world_medallion_points(p, radius + 8.0f);
		var metal_closed = metal_points.Duplicate();
		metal_closed.Append(metal_points[0]);
		DrawColoredPolygon(metal_points, new Color("38464a", 0.98f));
		DrawPolyline(metal_closed, featured ? new Color("c5b78d", 0.68f) : new Color("a9b3b0", 0.62f), 2.2f, true);
		var face_points = _world_medallion_points(p, radius + 1.0f);
		var face_closed = face_points.Duplicate();
		face_closed.Append(face_points[0]);
		DrawColoredPolygon(face_points, new Color("09131a", 0.98f));
		DrawPolyline(face_closed, new Color(accent, featured ? 0.78f : 0.42f), 1.6f, true);
		DrawCircle(p, radius - 9.0f, new Color("15242a", 0.98f));
		DrawArc(p, radius - 11.0f, 0.0f, Mathf.Tau, 64, new Color("9ca9a5", 0.34f), 1.0f, true);
		if (featured)
		{
			DrawArc(p, radius - 2.0f, 0.0f, Mathf.Tau, 72, new Color(GOLD, 0.76f), 1.8f, true);
			if (!game.reduced_motion)
				DrawArc(p, radius + 3.0f, (float)_atmos_t * 0.16f, (float)_atmos_t * 0.16f + Mathf.Pi * 0.66f,
					48, new Color(TEAL, 0.66f), 1.2f, true);
		}
		for (var screw_index = 0; screw_index < 4; screw_index++)
		{
			var screw_angle = -Mathf.Pi * 0.25f + screw_index * Mathf.Pi * 0.5f;
			var screw = p + new Vector2(Mathf.Cos(screw_angle), Mathf.Sin(screw_angle)) * (radius + 3.0f);
			DrawCircle(screw, 2.6f, new Color("0a1115", 0.96f));
			DrawCircle(screw, 1.2f, featured ? new Color("d2c49b", 0.78f) : new Color("aeb9b7", 0.64f));
		}

		var icon_size = featured ? 62.0f : 54.0f;
		var icon_tint = featured ? new Color("a8eee8") : new Color("e1e1d8");
		if (!available)
			icon_tint = new Color("89999b");
		DrawTextureRect(ICONS[destination],
			new Rect2(p - Vector2.One * icon_size * 0.5f, Vector2.One * icon_size), false, icon_tint);

		var label_height = !available ? 46.0f : 38.0f;
		var label_rect = new Rect2(p.X - 114.0f, p.Y + radius - 1.0f, 228.0f, label_height);
		var label_tint = new Color(1.0f, 1.0f, 1.0f, featured ? 0.95f : 0.78f);
		if (!available)
			label_tint = new Color(0.76f, 0.82f, 0.82f, 0.74f);
		if (hovered)
			label_tint = new Color(1.0f, 0.96f, 0.83f, 1.0f);
		_nine_slice_flexible(BUTTON_SECONDARY_ORNATE, label_rect, 31.0f, 12.0f, label_tint);
		if (featured)
			DrawRect(label_rect.Grow(-13.0f), new Color("0b5960", 0.18f));
		var label_color = featured ? new Color("f0e3c5") : new Color("e0e2dc");
		if (!available)
			label_color = new Color("adb9b7");
		if (hovered)
			label_color = new Color("fff3d3");
		_text_fit(SERIF_BOLD, str(place["label"]),
			new Rect2(label_rect.Position.X + 6.0f, label_rect.Position.Y + 4.0f,
				label_rect.Size.X - 12.0f, 20.0f), featured ? 13 : 12, 9,
			label_color, HorizontalAlignment.Center);
		if (!available)
			_text(SANS, "COMING SOON", new Rect2(label_rect.Position.X + 5.0f,
				label_rect.Position.Y + 25.0f, label_rect.Size.X - 10.0f, 14.0f),
				8, new Color("d8bd83"), HorizontalAlignment.Center);
	}

	protected void _section_header(string kicker, string title, string subtitle)
	{
		// Shared page heading: one quiet surface and a restrained teal rule replace
		// the old gilt plaque while leaving every page's content geometry untouched.
		var heading = new Rect2(280, 116, 1590, 144);
		_draw_modern_surface(heading, new Color("0b1720", 0.84f), new Color("7b9099", 0.38f), 16, 1);
		DrawRect(new Rect2(295, 132, 3, 102), new Color(TEAL, 0.64f));
		_text_fit(SANS, kicker, new Rect2(315, 135, 1200, 22), 12, 9, new Color("8bd7d9"));
		_text_fit(SERIF_BOLD, title, new Rect2(315, 168, 1300, 48), 32, 19, new Color("eee4d1"));
		_text_fit(SANS, subtitle, new Rect2(315, 220, 1400, 23), 14, 10, new Color("aab8bd"));
		DrawLine(new Vector2(315, 252), new Vector2(775, 252), new Color(TEAL, 0.28f), 1.0f);
	}

	protected Rect2 _dungeon_wing_rect(int index)
	{
		return new Rect2(305, 302 + index * 143, 505, 126);
	}

	protected Rect2 _dungeon_room_rect(int index)
	{
		return new Rect2(850, 418 + index * 146, 1020, 134);
	}

	protected Rect2 _dungeon_enter_rect(int index)
	{
		var room = _dungeon_room_rect(index);
		return new Rect2(1595, room.Position.Y + 42, 244, 50);
	}

	protected GdDictionary _dungeon_data(string id)
	{
		foreach (Variant wing_value in GAME_STATE.DUNGEON_WINGS)
		{
			var wing = AsDictionary(wing_value);
			if (str(wing.GetValueOrDefault("id", "")) == id)
				return wing;
		}
		return new GdDictionary();
	}

	protected void _draw_desktop_dungeon()
	{
		_draw_page_backdrop(_lazy_texture(VAULT_BG_PATH, WORLD_WILDS));
		_section_header(
			"THE DEEP ROADS  /  FOUR ELEMENTAL WINGS",
			"Dungeons of the Four Elements",
			"Clear three chambers in a wing. First clears open the way; " +
			"the final guardian holds a unique set relic.");
		dungeon_selected = Mathf.Clamp(dungeon_selected, 0, GAME_STATE.DUNGEON_WINGS.Count - 1);
		var wing = AsDictionary(GAME_STATE.DUNGEON_WINGS[dungeon_selected]);
		var wing_id = str(wing["id"]);
		var element = str(wing["element"]);
		var accent = ATTACK_TINT.GetValueOrDefault(element, GOLD);
		var best_cleared = game.dungeon_progress.GetValueOrDefault(wing_id, -1).AsInt32();
		var wing_count = GAME_STATE.DUNGEON_WINGS.Count;
		var room_count = GAME_STATE.DUNGEON_ROOMS.Count;

		for (var i = 0; i < wing_count; i++)
		{
			var item = AsDictionary(GAME_STATE.DUNGEON_WINGS[i]);
			var item_id = str(item["id"]);
			var item_element = str(item["element"]);
			var item_accent = ATTACK_TINT.GetValueOrDefault(item_element, GOLD);
			var rect = _dungeon_wing_rect(i);
			var active = i == dungeon_selected;
			var hovered = _hovered(rect);
			var border = new Color(item_accent, active ? 0.9f : hovered ? 0.65f : 0.35f);
			_draw_ornate_panel(rect, active ? 0.98f : 0.84f);
			DrawRect(rect, border, false, 1.0f);
			var icon_rect = new Rect2(rect.Position + new Vector2(18, 22), new Vector2(78, 78));
			DrawTextureRect(ICONS[item_element], icon_rect, false,
				new Color(1, 1, 1, active ? 0.98f : 0.78f));
			_text(SANS, "ELEMENTAL WING",
				new Rect2(rect.Position.X + 112, rect.Position.Y + 14, 300, 17), 10, item_accent);
			_text(SERIF_BOLD, str(item["name"]),
				new Rect2(rect.Position.X + 112, rect.Position.Y + 37, 365, 28), 17, INK);
			var cleared_count = game.dungeon_progress.GetValueOrDefault(item_id, -1).AsInt32() + 1;
			var count_label = $"{cleared_count} / {room_count} ROOMS CLEARED";
			_text(SANS, count_label, new Rect2(rect.Position.X + 112, rect.Position.Y + 73, 350, 18), 11, MUTED);
			var progress_track = new Rect2(rect.Position.X + 112, rect.Position.Y + 101, 350, 6);
			DrawRect(progress_track, new Color(0, 0, 0, 0.6f));
			if (cleared_count > 0)
			{
				var progress_ratio = (float)cleared_count / room_count;
				var progress_size = new Vector2(progress_track.Size.X * progress_ratio, progress_track.Size.Y);
				DrawRect(new Rect2(progress_track.Position, progress_size), item_accent);
			}
		}

		_draw_ornate_panel(new Rect2(850, 302, 1020, 105), 0.96f);
		DrawRect(new Rect2(850, 302, 1020, 105), new Color(accent, 0.48f), false, 1.0f);
		DrawTextureRect(ICONS[element], new Rect2(872, 321, 66, 66), false);
		_text(SANS, "SELECTED WING", new Rect2(958, 314, 470, 16), 10, accent);
		_text(SERIF_BOLD, str(wing["name"]), new Rect2(958, 335, 510, 29), 21, INK);
		_text(SANS, str(wing["subtitle"]), new Rect2(958, 369, 510, 19), 11, MUTED);
		var preview_id = game.next_dungeon_relic(wing_id);
		var preview = preview_id != "" ? game.artifact_by_id(preview_id) : new GdDictionary();
		var cache_label = $"FIRST BOSS CACHE  ·  +{GAME_STATE.DUNGEON_BOSS_GEM_REWARD} GEMS";
		if (preview_id != "")
		{
			var preview_icon = _relic_icon(preview_id, TEX_CARD_FACE);
			DrawTextureRect(preview_icon, new Rect2(1512, 318, 64, 64), false);
			_text(SANS, cache_label, new Rect2(1588, 315, 255, 16), 10, GOLD);
			_text(SERIF_BOLD, str(preview.GetValueOrDefault("name", "THEMED RELIC")),
				new Rect2(1588, 338, 255, 35), 14, INK);
		}
		else if (!game.dungeon_boss_claimed.GetValueOrDefault(wing_id, false).AsBool())
		{
			DrawTextureRect(ICONS["dungeon"], new Rect2(1518, 324, 54, 54), false, new Color(1, 0.9f, 0.65f, 0.8f));
			_text(SANS, cache_label, new Rect2(1588, 315, 255, 16), 10, GOLD);
			_text(SERIF_BOLD, $"+{GAME_STATE.DUNGEON_BOSS_FALLBACK_COINS} COINS",
				new Rect2(1588, 338, 255, 35), 14, INK);
		}
		else
			_text(SANS, "BOSS CACHE CLAIMED", new Rect2(1510, 339, 330, 20),
				12, MUTED, HorizontalAlignment.Right);

		for (var room_index = 0; room_index < room_count; room_index++)
		{
			var room = AsDictionary(GAME_STATE.DUNGEON_ROOMS[room_index]);
			var rect = _dungeon_room_rect(room_index);
			var cleared = room_index <= best_cleared;
			var unlocked = room_index <= best_cleared + 1;
			var wins_key = $"{wing_id}:{room_index}";
			var run_count = game.dungeon_wins.GetValueOrDefault(wins_key, 0).AsInt32();
			var border = new Color(accent, unlocked ? 0.72f : 0.25f);
			_draw_ornate_panel(rect, unlocked ? 0.96f : 0.76f);
			DrawRect(rect, border, false, 1.0f);
			DrawRect(new Rect2(rect.Position.X, rect.Position.Y, 5, rect.Size.Y),
				new Color(accent, unlocked ? 0.78f : 0.22f));
			var room_status = cleared ? $"CLEARED ×{run_count}" : unlocked ? "OPEN" : "SEALED";
			_text(SANS, $"ROOM {room_index + 1:00}  ·  {room_status}",
				new Rect2(rect.Position.X + 24, rect.Position.Y + 13, 540, 17), 10,
				unlocked ? accent : MUTED);
			_text(SERIF_BOLD, str(room["name"]),
				new Rect2(rect.Position.X + 24, rect.Position.Y + 36, 580, 28), 19,
				unlocked ? INK : MUTED);
			var reward_line = $"{str(room["subtitle"])}  ·  {room["first_clear_coins"].AsInt32()} COINS FIRST CLEAR  ·  {GAME_STATE.DUNGEON_REPLAY_REWARD} COINS REPLAY";
			var cache_unclaimed = !game.dungeon_boss_claimed.GetValueOrDefault(wing_id, false).AsBool();
			if (room_index == room_count - 1 && cache_unclaimed)
			{
				if (preview_id != "")
					reward_line += $"  ·  +{GAME_STATE.DUNGEON_BOSS_GEM_REWARD} GEMS  ·  UNIQUE SET RELIC";
				else
					reward_line += $"  ·  +{GAME_STATE.DUNGEON_BOSS_GEM_REWARD} GEMS  ·  +{GAME_STATE.DUNGEON_BOSS_FALLBACK_COINS} COINS IF SET IS EXHAUSTED";
			}
			_text(SANS, reward_line, new Rect2(rect.Position.X + 24, rect.Position.Y + 73, 650, 20), 11, MUTED);
			var button_label = cleared ? "REPLAY ROOM" : unlocked ? "ENTER ROOM" : "SEALED";
			_draw_button(_dungeon_enter_rect(room_index), button_label, unlocked);
		}

		var deck_line = "NO ENERGY COST  ·  CLEARED ROOMS REPLAY FOR COINS  ·  ";
		deck_line += $"DECK {game.selected.Count} / 8";
		_text(SANS, deck_line, new Rect2(305, 874, 1120, 23), 12, game.deck_ready() ? GOLD : MUTED);
		_draw_button(new Rect2(1585, 868, 285, 50), "EDIT YOUR DECK", false);
		if (notice != "")
			_text(SANS, notice, new Rect2(850, 879, 710, 23), 12, new Color("e6ad94"));
	}
}

public partial class Desktop : Hub
{
	protected float _campaign_map_zoom()
	{
		if (!campaign_zoom_active)
			return campaign_biome_open ? CAMPAIGN_DETAIL_ZOOM : 1.0f;
		var progress = Mathf.Clamp((float)(campaign_zoom_elapsed / CAMPAIGN_ZOOM_DURATION), 0.0f, 1.0f);
		progress = progress * progress * (3.0f - 2.0f * progress);
		if (campaign_zooming_in)
			return Mathf.Lerp(1.0f, CAMPAIGN_DETAIL_ZOOM, progress);
		return Mathf.Lerp(CAMPAIGN_DETAIL_ZOOM, 1.0f, progress);
	}

	protected Vector2 _campaign_map_focus_screen()
	{
		if (campaign_selected_biome < 0 || campaign_selected_biome >= CAMPAIGN_BIOME_MAP_CENTERS.Length)
			return CAMPAIGN_MAP_VIEW.GetCenter() + PAGE_CENTER_OFFSET;
		var source_point = CAMPAIGN_BIOME_MAP_CENTERS[campaign_selected_biome];
		var scale = CAMPAIGN_MAP_SCREEN_RECT.Size.X / CAMPAIGN_MAP_SOURCE_SIZE.X;
		return CAMPAIGN_MAP_SCREEN_RECT.Position + source_point * scale;
	}

	protected Vector2 _campaign_map_to_page(Vector2 source_point)
	{
		var scale = CAMPAIGN_MAP_SCREEN_RECT.Size.X / CAMPAIGN_MAP_SOURCE_SIZE.X;
		var screen_point = CAMPAIGN_MAP_SCREEN_RECT.Position + source_point * scale;
		var zoom = _campaign_map_zoom();
		if (zoom != 1.0f)
		{
			var view_center = CAMPAIGN_MAP_VIEW.GetCenter() + PAGE_CENTER_OFFSET;
			screen_point = view_center + (screen_point - _campaign_map_focus_screen()) * zoom;
		}
		return screen_point - PAGE_CENTER_OFFSET;
	}

	protected Rect2 _campaign_map_texture_rect_page()
	{
		var screen_rect = CAMPAIGN_MAP_SCREEN_RECT;
		var zoom = _campaign_map_zoom();
		if (zoom != 1.0f)
		{
			var view_center = CAMPAIGN_MAP_VIEW.GetCenter() + PAGE_CENTER_OFFSET;
			screen_rect.Position = view_center + (screen_rect.Position - _campaign_map_focus_screen()) * zoom;
			screen_rect.Size *= zoom;
		}
		return new Rect2(screen_rect.Position - PAGE_CENTER_OFFSET, screen_rect.Size);
	}

	protected Vector2 _campaign_biome_screen_point(int index)
	{
		if (index < 0 || index >= CAMPAIGN_BIOME_MAP_CENTERS.Length)
			return new Vector2(-1000, -1000);
		return _campaign_map_to_page(CAMPAIGN_BIOME_MAP_CENTERS[index]) + PAGE_CENTER_OFFSET;
	}

	protected int _campaign_biome_at(Vector2 page_pos)
	{
		if (campaign_biome_open || campaign_zoom_active || CAMPAIGN_OVERVIEW_HUD_RECT.HasPoint(page_pos)
			|| !CAMPAIGN_MAP_VIEW.HasPoint(page_pos))
			return -1;
		var screen_pos = page_pos + PAGE_CENTER_OFFSET;
		var scale = CAMPAIGN_MAP_SCREEN_RECT.Size.X / CAMPAIGN_MAP_SOURCE_SIZE.X;
		var source_pos = (screen_pos - CAMPAIGN_MAP_SCREEN_RECT.Position) / scale;
		for (var biome_index = 0; biome_index < CAMPAIGN_BIOME_POLYGONS.Length; biome_index++)
		{
			if (Geometry2D.IsPointInPolygon(source_pos, CAMPAIGN_BIOME_POLYGONS[biome_index]))
				return biome_index;
		}
		return -1;
	}

	protected void _campaign_update_hover(Vector2 page_pos)
	{
		var hovered = modal == "campaign" && !campaign_biome_open ? _campaign_biome_at(page_pos) : -1;
		if (hovered != campaign_hover_biome)
		{
			campaign_hover_biome = hovered;
			QueueRedraw();
		}
	}

	protected PackedVector2Array _campaign_biome_shape_page(int biome_index)
	{
		var points = new PackedVector2Array();
		if (biome_index < 0 || biome_index >= CAMPAIGN_BIOME_POLYGONS.Length)
			return points;
		foreach (var source_point in CAMPAIGN_BIOME_POLYGONS[biome_index])
			points.Append(_campaign_map_to_page(source_point));
		return points;
	}

	protected PackedVector2Array _campaign_route_curve(Vector2 start, Vector2 finish, float bend)
	{
		var points = new PackedVector2Array();
		var direction = finish - start;
		var normal = new Vector2(-direction.Y, direction.X).Normalized();
		var control = (start + finish) * 0.5f + normal * bend;
		for (var segment = 0; segment < 25; segment++)
		{
			var t = segment / 24.0f;
			var inverse_t = 1.0f - t;
			points.Append(start * inverse_t * inverse_t + control * 2.0f * inverse_t * t + finish * t * t);
		}
		return points;
	}

	protected void _campaign_draw_biome_shape(int biome_index, bool hovered = false, bool focused = false)
	{
		var points = _campaign_biome_shape_page(biome_index);
		if (points.Count < 3)
			return;
		var biome = AsDictionary(GAME_STATE.CAMPAIGN_BIOMES[biome_index]);
		var accent = new Color(str(biome["tint"]));
		var frontier = game.campaign_next_stage();
		var is_frontier = frontier >= 0 && frontier / GAME_STATE.CAMPAIGN_NODES_PER_BIOME == biome_index;
		var fill_alpha = focused ? 0.10f : hovered ? 0.045f : !is_frontier ? 0.012f : 0.024f;
		DrawColoredPolygon(points, new Color(accent, fill_alpha));
		var outline = points.Duplicate();
		outline.Append(points[0]);
		if (hovered)
		{
			DrawPolyline(outline, new Color(accent, 0.13f), 22.0f, true);
			DrawPolyline(outline, new Color(accent, 0.24f), 11.0f, true);
			DrawPolyline(outline, new Color(accent, 0.42f), 6.0f, true);
			DrawPolyline(outline, new Color(accent, 0.98f), 2.8f, true);
		}
		else
		{
			var border_alpha = is_frontier || focused ? 0.34f : 0.12f;
			DrawPolyline(outline, new Color(accent, border_alpha), !focused ? 1.6f : 2.2f, true);
			if (is_frontier && !focused && !game.reduced_motion)
			{
				var pulse = 0.40f + 0.16f * (0.5f + 0.5f * Mathf.Sin((float)_atmos_t * 2.0f));
				DrawPolyline(outline, new Color(accent, pulse), 3.0f, true);
			}
		}
	}

	protected int _campaign_biome_cleared_count(int biome_index)
	{
		var first = biome_index * GAME_STATE.CAMPAIGN_NODES_PER_BIOME;
		var cleared = 0;
		for (var offset = 0; offset < GAME_STATE.CAMPAIGN_NODES_PER_BIOME; offset++)
		{
			if (game.campaign_stage_cleared(first + offset))
				cleared++;
		}
		return cleared;
	}

	protected void _draw_campaign_biome_label(int biome_index)
	{
		var biome = AsDictionary(GAME_STATE.CAMPAIGN_BIOMES[biome_index]);
		var accent = new Color(str(biome["tint"]));
		var center = _campaign_map_to_page(CAMPAIGN_BIOME_MAP_CENTERS[biome_index]);
		var hovered = biome_index == campaign_hover_biome;
		var first = biome_index * GAME_STATE.CAMPAIGN_NODES_PER_BIOME;
		var frontier = game.campaign_next_stage();
		var cleared = _campaign_biome_cleared_count(biome_index);
		var status = "SEALED";
		var status_tint = MUTED;
		if (cleared == GAME_STATE.CAMPAIGN_NODES_PER_BIOME)
		{
			status = "CLEARED";
			status_tint = TEAL;
		}
		else if (frontier >= 0 && frontier / GAME_STATE.CAMPAIGN_NODES_PER_BIOME == biome_index)
		{
			status = "CURRENT ROUTE";
			status_tint = accent;
		}
		else if (game.campaign_stage_unlocked(first))
		{
			status = "OPEN";
			status_tint = accent;
		}
		var marker_center = center + new Vector2(0.0f, -31.0f);
		var marker_alpha = hovered || game.campaign_stage_unlocked(first) ? 1.0f : 0.76f;
		if (hovered)
			DrawCircle(marker_center, 36.0f, new Color(accent, 0.12f));
		DrawCircle(marker_center + new Vector2(0, 3), 30.0f, new Color("03080c", 0.68f));
		DrawCircle(marker_center, 27.0f, new Color("111b20", 0.96f));
		DrawArc(marker_center, 26.0f, 0.0f, Mathf.Tau, 48, new Color(accent, 0.72f * marker_alpha), 2.0f, true);
		DrawArc(marker_center, 20.0f, 0.0f, Mathf.Tau, 40, new Color(GOLD, 0.34f * marker_alpha), 1.0f, true);
		var crest = new PackedVector2Array();
		crest.Append(marker_center + new Vector2(0, -10));
		crest.Append(marker_center + new Vector2(7, -2));
		crest.Append(marker_center + new Vector2(0, 6));
		crest.Append(marker_center + new Vector2(-7, -2));
		DrawColoredPolygon(crest, new Color(accent, 0.92f * marker_alpha));
		DrawCircle(marker_center, 2.4f, new Color("fff0c2", 0.92f * marker_alpha));
		_text(SANS, $"{biome_index + 1:00}",
			new Rect2(marker_center.X - 18.0f, marker_center.Y + 10.0f, 36.0f, 12.0f),
			CAMPAIGN_MAP_META_FONT_SIZE, INK, HorizontalAlignment.Center);
		var plaque = new Rect2(center.X - 125.0f, center.Y + 2.0f, 250.0f, 55.0f);
		_nine_slice_flexible(BUTTON_SECONDARY_ORNATE, plaque, 32.0f, 11.0f,
			new Color(1, 1, 1, hovered ? 0.98f : 0.84f));
		if (hovered)
			DrawRect(plaque.Grow(-8.0f), new Color(accent, 0.07f));
		DrawRect(new Rect2(plaque.Position.X + 24.0f, plaque.Position.Y + 3.0f,
			plaque.Size.X - 48.0f, 1.5f), new Color(accent, hovered ? 0.62f : 0.28f));
		_text(SANS, $"BIOME {biome_index + 1:00}  ·  {status}",
			new Rect2(plaque.Position.X + 10.0f, plaque.Position.Y + 7.0f, plaque.Size.X - 20.0f, 12.0f),
			CAMPAIGN_MAP_META_FONT_SIZE, status_tint, HorizontalAlignment.Center);
		_text(SERIF_BOLD, str(biome["name"]),
			new Rect2(plaque.Position.X + 10.0f, plaque.Position.Y + 20.0f, plaque.Size.X - 20.0f, 17.0f),
			CAMPAIGN_MAP_BIOME_NAME_FONT_SIZE, INK, HorizontalAlignment.Center);
		_text(SANS, $"{cleared} / {GAME_STATE.CAMPAIGN_NODES_PER_BIOME} LEVELS CLEARED",
			new Rect2(plaque.Position.X + 10.0f, plaque.Position.Y + 39.0f, plaque.Size.X - 20.0f, 11.0f),
			CAMPAIGN_MAP_META_FONT_SIZE, MUTED, HorizontalAlignment.Center);
	}

	protected void _campaign_draw_world_routes()
	{
		for (var link_index = 0; link_index < CAMPAIGN_BIOME_MAP_CENTERS.Length - 1; link_index++)
		{
			var start = _campaign_map_to_page(CAMPAIGN_BIOME_MAP_CENTERS[link_index]) + new Vector2(0, -31);
			var finish = _campaign_map_to_page(CAMPAIGN_BIOME_MAP_CENTERS[link_index + 1]) + new Vector2(0, -31);
			var to_stage = (link_index + 1) * GAME_STATE.CAMPAIGN_NODES_PER_BIOME;
			var from_stage = to_stage - 1;
			var road_alpha = 0.24f;
			if (game.campaign_stage_unlocked(to_stage))
				road_alpha = 0.58f;
			if (game.campaign_stage_cleared(from_stage))
				road_alpha = 0.86f;
			var points = _campaign_route_curve(start, finish, CAMPAIGN_WORLD_ROUTE_BENDS[link_index]);
			DrawPolyline(points, new Color("061016", 0.68f), 9.0f, true);
			DrawPolyline(points, new Color(GOLD, road_alpha * 0.28f), 5.0f, true);
			for (var segment = 0; segment < points.Count - 1; segment += 3)
				DrawLine(points[segment], points[segment + 1], new Color("f5dda7", road_alpha), 2.0f, true);
			if (game.campaign_next_stage() == to_stage)
				DrawCircle(finish, 7.0f, new Color(GOLD, 0.18f));
		}
	}

	protected void _draw_campaign_compass_rose(Vector2 center)
	{
		DrawCircle(center + new Vector2(0, 2), 31.0f, new Color("050b10", 0.68f));
		DrawCircle(center, 27.0f, new Color("111b20", 0.88f));
		DrawArc(center, 25.0f, 0.0f, Mathf.Tau, 48, new Color(GOLD, 0.62f), 1.4f, true);
		DrawArc(center, 20.0f, 0.0f, Mathf.Tau, 40, new Color(INK, 0.24f), 1.0f, true);
		DrawLine(center + new Vector2(-18, 0), center + new Vector2(18, 0), new Color(INK, 0.24f), 1.0f, true);
		DrawLine(center + new Vector2(0, -18), center + new Vector2(0, 18), new Color(INK, 0.24f), 1.0f, true);
		var north = new PackedVector2Array();
		north.Append(center + new Vector2(0, -19));
		north.Append(center + new Vector2(6, 1));
		north.Append(center);
		north.Append(center + new Vector2(-6, 1));
		var south = new PackedVector2Array();
		south.Append(center);
		south.Append(center + new Vector2(6, 1));
		south.Append(center + new Vector2(0, 19));
		south.Append(center + new Vector2(-6, 1));
		DrawColoredPolygon(north, new Color(GOLD, 0.96f));
		DrawColoredPolygon(south, new Color(TEAL, 0.72f));
		_text(SANS, "N", new Rect2(center.X - 6.0f, center.Y - 39.0f, 12.0f, 11.0f),
			CAMPAIGN_MAP_META_FONT_SIZE, GOLD, HorizontalAlignment.Center);
	}

	protected void _draw_campaign_overview_hud()
	{
		var panel = CAMPAIGN_OVERVIEW_HUD_RECT;
		_draw_ornate_panel(panel, 0.92f);
		DrawRect(new Rect2(panel.Position.X + 12.0f, panel.Position.Y + 10.0f, panel.Size.X - 24.0f, 2.0f), new Color(GOLD, 0.62f));
		_draw_campaign_compass_rose(panel.Position + new Vector2(66.0f, 78.0f));
		var text_x = panel.Position.X + 112.0f;
		var text_width = panel.Size.X - 130.0f;
		_text(SANS, "THE ASHEN ROAD  /  BIOME ATLAS",
			new Rect2(text_x, panel.Position.Y + 16.0f, text_width, 16.0f),
			CAMPAIGN_MAP_META_FONT_SIZE, GOLD);
		if (campaign_hover_biome >= 0 && campaign_hover_biome < GAME_STATE.CAMPAIGN_BIOMES.Count)
		{
			var biome = AsDictionary(GAME_STATE.CAMPAIGN_BIOMES[campaign_hover_biome]);
			var accent = new Color(str(biome["tint"]));
			_text(SERIF_BOLD, str(biome["name"]),
				new Rect2(text_x, panel.Position.Y + 39.0f, text_width, 28.0f), 19, INK);
			_text_wrap(SANS, str(biome["subtitle"]),
				new Rect2(text_x, panel.Position.Y + 70.0f, text_width, 36.0f),
				CAMPAIGN_DETAIL_BODY_FONT_SIZE, MUTED, 2);
			_text(SANS, $"CLICK TO EXPLORE  ·  {_campaign_biome_cleared_count(campaign_hover_biome)} / {GAME_STATE.CAMPAIGN_NODES_PER_BIOME} LEVELS CLEARED",
				new Rect2(text_x, panel.Position.Y + 119.0f, text_width, 14.0f),
				CAMPAIGN_MAP_META_FONT_SIZE, accent);
		}
		else
		{
			_text(SERIF_BOLD, "Choose a region", new Rect2(text_x, panel.Position.Y + 40.0f, text_width, 25.0f), 18, INK);
			_text_fit(SANS, "Ten biomes. One hundred levels. Your next frontier awaits.",
				new Rect2(text_x, panel.Position.Y + 72.0f, text_width, 30.0f),
				CAMPAIGN_DETAIL_BODY_FONT_SIZE, CAMPAIGN_DETAIL_SUPPORT_FONT_SIZE, MUTED);
			_text(SANS, "HOVER TO PREVIEW  ·  CLICK TO ENTER",
				new Rect2(text_x, panel.Position.Y + 119.0f, text_width, 14.0f),
				CAMPAIGN_MAP_META_FONT_SIZE, GOLD);
		}
	}

	protected Vector2 _campaign_stage_center(int index)
	{
		if (index < 0 || index >= GAME_STATE.STAGES.Count)
			return new Vector2(-1000, -1000);
		var route_slot = index % GAME_STATE.CAMPAIGN_NODES_PER_BIOME;
		return CAMPAIGN_LEVEL_POSITIONS[route_slot];
	}

	protected Rect2 _campaign_node_rect(int index)
	{
		var center = _campaign_stage_center(index);
		var route_slot = index % GAME_STATE.CAMPAIGN_NODES_PER_BIOME;
		var radius = CAMPAIGN_NODE_RADIUS + (route_slot == GAME_STATE.CAMPAIGN_GUARDIAN_SLOT ? 7.0f : 0.0f);
		return new Rect2(center.X - 116.0f, center.Y - radius - 4.0f, 232.0f, radius + 96.0f);
	}

	protected string _campaign_kind_label(int index)
	{
		return CAMPAIGN_KIND_LABELS.GetValueOrDefault(game.campaign_stage_kind(index), "CAMPAIGN NODE");
	}

	protected bool _campaign_node_visible(int index)
	{
		if (index < 0 || index >= GAME_STATE.STAGES.Count || !campaign_biome_open || campaign_zoom_active)
			return false;
		if (index / GAME_STATE.CAMPAIGN_NODES_PER_BIOME != campaign_selected_biome)
			return false;
		var center = _campaign_stage_center(index);
		var route_slot = index % GAME_STATE.CAMPAIGN_NODES_PER_BIOME;
		var radius = CAMPAIGN_NODE_RADIUS + (route_slot == GAME_STATE.CAMPAIGN_GUARDIAN_SLOT ? 7.0f : 0.0f);
		return CAMPAIGN_MAP_VIEW.Encloses(new Rect2(center - Vector2.One * (radius + 4.0f),
			Vector2.One * (radius + 4.0f) * 2.0f));
	}

	protected GdDictionary _campaign_biome_for_stage(int index)
	{
		if (index < 0 || index >= GAME_STATE.STAGES.Count)
			return new GdDictionary();
		var biome_index = index / GAME_STATE.CAMPAIGN_NODES_PER_BIOME;
		if (biome_index < 0 || biome_index >= GAME_STATE.CAMPAIGN_BIOMES.Count)
			return new GdDictionary();
		return AsDictionary(GAME_STATE.CAMPAIGN_BIOMES[biome_index]);
	}

	protected void _campaign_focus_stage(int index)
	{
		if (index < 0 || index >= GAME_STATE.STAGES.Count)
			return;
		campaign_selected_stage = index;
		campaign_selected_biome = index / GAME_STATE.CAMPAIGN_NODES_PER_BIOME;
		campaign_biome_open = true;
		campaign_zoom_active = false;
		campaign_zoom_elapsed = 0.0;
		campaign_hover_biome = -1;
		QueueRedraw();
	}

	protected void _focus_campaign_frontier()
	{
		var frontier = game.campaign_next_stage();
		var target = frontier >= 0 ? frontier : GAME_STATE.STAGES.Count - 1;
		if (target >= 0)
		{
			campaign_selected_stage = target;
			campaign_selected_biome = target / GAME_STATE.CAMPAIGN_NODES_PER_BIOME;
		}
		campaign_biome_open = false;
		campaign_zoom_active = false;
		campaign_zoom_elapsed = 0.0;
		campaign_hover_biome = -1;
	}

	protected void _campaign_open_biome(int biome_index)
	{
		if (biome_index < 0 || biome_index >= GAME_STATE.CAMPAIGN_BIOMES.Count)
			return;
		campaign_selected_biome = biome_index;
		var first = biome_index * GAME_STATE.CAMPAIGN_NODES_PER_BIOME;
		var frontier = game.campaign_next_stage();
		campaign_selected_stage = first;
		if (frontier >= first && frontier < first + GAME_STATE.CAMPAIGN_NODES_PER_BIOME)
			campaign_selected_stage = frontier;
		else
		{
			for (var index = first; index < first + GAME_STATE.CAMPAIGN_NODES_PER_BIOME; index++)
			{
				if (game.campaign_stage_unlocked(index) && !game.campaign_stage_cleared(index))
				{
					campaign_selected_stage = index;
					break;
				}
			}
		}
		campaign_biome_open = true;
		campaign_hover_biome = -1;
		campaign_zooming_in = true;
		campaign_zoom_elapsed = 0.0;
		campaign_zoom_active = !game.reduced_motion && transitions_enabled;
		notice = "";
		AudioManager.play_sfx("ui_click");
		QueueRedraw();
	}

	protected void _campaign_close_biome()
	{
		if (!campaign_biome_open || campaign_zoom_active)
			return;
		campaign_zooming_in = false;
		campaign_zoom_elapsed = 0.0;
		if (game.reduced_motion || !transitions_enabled)
		{
			campaign_zoom_active = false;
			campaign_biome_open = false;
			campaign_selected_biome = -1;
			campaign_hover_biome = -1;
		}
		else
			campaign_zoom_active = true;
		QueueRedraw();
	}

	protected GdArray _campaign_edges()
	{
		// The graph is static presentation data; cache it once instead of rebuilding
		// 109 edge arrays every frame while drawing the selected-biome route.
		if (!_campaign_visual_edges_cache.IsEmpty())
			return _campaign_visual_edges_cache;
		for (var biome_index = 0; biome_index < GAME_STATE.CAMPAIGN_BIOMES.Count; biome_index++)
		{
			var first = biome_index * GAME_STATE.CAMPAIGN_NODES_PER_BIOME;
			var guardian = first + GAME_STATE.CAMPAIGN_GUARDIAN_SLOT;
			_campaign_visual_edges_cache.Add(new GdArray { first, first + 1 });
			_campaign_visual_edges_cache.Add(new GdArray { first, first + 2 });
			_campaign_visual_edges_cache.Add(new GdArray { first + 1, first + 3 });
			_campaign_visual_edges_cache.Add(new GdArray { first + 2, first + 3 });
			for (var stage_index = first + 3; stage_index < guardian; stage_index++)
				_campaign_visual_edges_cache.Add(new GdArray { stage_index, stage_index + 1 });
			if (biome_index + 1 < GAME_STATE.CAMPAIGN_BIOMES.Count)
				_campaign_visual_edges_cache.Add(new GdArray { guardian, guardian + 1 });
		}
		return _campaign_visual_edges_cache;
	}

	protected void _draw_campaign_link(int from_index, int to_index, Color tint)
	{
		var start = _campaign_stage_center(from_index);
		var finish = _campaign_stage_center(to_index);
		var bend = (from_index + to_index) % 2 == 0 ? 13.0f : -13.0f;
		var points = _campaign_route_curve(start, finish, bend);
		var alpha = tint.A;
		var road_tint = GOLD.Lerp(tint, 0.22f);
		DrawPolyline(points, new Color(0.01f, 0.025f, 0.03f, 0.84f), 9.0f, true);
		DrawPolyline(points, new Color(road_tint, alpha * 0.18f), 6.0f, true);
		DrawPolyline(points, new Color(road_tint, alpha * 0.72f), 2.6f, true);
		for (var segment = 0; segment < points.Count - 1; segment += 4)
			DrawLine(points[segment], points[segment + 1], new Color("fff0c2", alpha * 0.72f), 1.25f, true);
	}

	protected void _draw_campaign_node_glyph(int index, Vector2 center, Color tint)
	{
		var kind = game.campaign_stage_kind(index);
		var glyph_center = center + new Vector2(0, -4);
		if (kind == "boss")
		{
			var crown = new PackedVector2Array();
			crown.Append(glyph_center + new Vector2(-11, 7));
			crown.Append(glyph_center + new Vector2(-9, -4));
			crown.Append(glyph_center + new Vector2(-3, 2));
			crown.Append(glyph_center + new Vector2(0, -10));
			crown.Append(glyph_center + new Vector2(4, 2));
			crown.Append(glyph_center + new Vector2(10, -4));
			crown.Append(glyph_center + new Vector2(11, 7));
			crown.Append(glyph_center + new Vector2(-11, 7));
			DrawPolyline(crown, tint, 1.9f, true);
			DrawLine(glyph_center + new Vector2(-10, 10), glyph_center + new Vector2(10, 10), tint, 1.8f, true);
		}
		else if (kind == "treasure")
		{
			var chest = new Rect2(glyph_center.X - 9, glyph_center.Y - 4, 18, 13);
			DrawRect(chest, WithAlpha(tint, 0.16f));
			DrawRect(chest, tint, false, 1.8f);
			DrawLine(new Vector2(chest.Position.X, chest.Position.Y + 3),
				new Vector2(chest.End.X, chest.Position.Y + 3), tint, 1.5f, true);
			DrawLine(glyph_center, glyph_center + new Vector2(0, 4), tint, 1.5f, true);
		}
		else if (kind == "rest")
		{
			DrawLine(glyph_center + new Vector2(-11, 8), glyph_center + new Vector2(0, -9), tint, 1.8f, true);
			DrawLine(glyph_center + new Vector2(0, -9), glyph_center + new Vector2(11, 8), tint, 1.8f, true);
			DrawLine(glyph_center + new Vector2(-11, 8), glyph_center + new Vector2(11, 8), tint, 1.8f, true);
			DrawLine(glyph_center + new Vector2(0, -4), glyph_center + new Vector2(0, 8), tint, 1.5f, true);
		}
		else if (kind == "event")
		{
			var star = new PackedVector2Array();
			star.Append(glyph_center + new Vector2(0, -11));
			star.Append(glyph_center + new Vector2(3, -3));
			star.Append(glyph_center + new Vector2(11, 0));
			star.Append(glyph_center + new Vector2(3, 3));
			star.Append(glyph_center + new Vector2(0, 11));
			star.Append(glyph_center + new Vector2(-3, 3));
			star.Append(glyph_center + new Vector2(-11, 0));
			star.Append(glyph_center + new Vector2(-3, -3));
			DrawColoredPolygon(star, WithAlpha(tint, 0.72f));
			DrawCircle(glyph_center, 2.0f, new Color("fff0c2", 0.94f));
		}
		else
		{
			DrawLine(glyph_center + new Vector2(-8, 8), glyph_center + new Vector2(8, -8), tint, 2.0f, true);
			DrawLine(glyph_center + new Vector2(8, 8), glyph_center + new Vector2(-8, -8), tint, 2.0f, true);
			DrawLine(glyph_center + new Vector2(-10, 6), glyph_center + new Vector2(-5, 11), tint, 1.7f, true);
			DrawLine(glyph_center + new Vector2(10, 6), glyph_center + new Vector2(5, 11), tint, 1.7f, true);
		}
	}
}

// UNVERIFIED PORT of scripts/desktop.gd
// Source: lines 3368-4099 of 12431
// Chunk: D6
// Gaps in this chunk: Godot drawing, geometry, Font text-measurement/wrapping, resource, and UI API mappings plus dynamic Godot collection/Variant conversions are inferred and remain unverified.
public partial class Desktop : Hub
{
	protected void _draw_campaign_node(int index)
	{
		if (!_campaign_node_visible(index))
			return;
		var stage = AsDictionary(GAME_STATE.STAGES[index]);
		var center = _campaign_stage_center(index);
		var route_slot = index % GAME_STATE.CAMPAIGN_NODES_PER_BIOME;
		var boss = route_slot == GAME_STATE.CAMPAIGN_NODES_PER_BIOME - 1;
		var radius = CAMPAIGN_NODE_RADIUS + (boss ? 7.0f : 0.0f);
		var biome = _campaign_biome_for_stage(index);
		var accent = new Color(str(biome.GetValueOrDefault("tint", "d9b978")));
		var cleared = game.campaign_stage_cleared(index);
		var unlocked = game.campaign_stage_unlocked(index);
		var selected = index == campaign_selected_stage;
		var frontier = index == game.campaign_next_stage();
		var core = new Color("121b20");
		var ring = new Color("59656a");
		if (cleared)
		{
			core = new Color("25473f");
			ring = new Color("9ad7ad");
		}
		else if (unlocked)
		{
			core = new Color("342c20");
			ring = accent;
		}
		if (frontier && !game.reduced_motion)
			DrawCircle(center, radius + 14.0f, new Color(accent, 0.10f + 0.05f * Mathf.Sin((float)_atmos_t * 2.0f)));
		if (selected)
		{
			DrawCircle(center, radius + 12.0f, new Color(GOLD, 0.10f));
			DrawArc(center, radius + 11.0f, 0.0f, Mathf.Tau, 56, new Color(GOLD, 0.86f), 2.2f, true);
		}
		DrawCircle(center + new Vector2(0, 5), radius + 6.0f, new Color(0, 0, 0, 0.64f));
		DrawCircle(center, radius + 4.0f, new Color("080f13"));
		DrawCircle(center, radius, core);
		DrawArc(center, radius, 0.0f, Mathf.Tau, 56, ring, unlocked ? 3.0f : 2.0f, true);
		DrawArc(center, radius - 5.0f, 0.0f, Mathf.Tau, 48, new Color(accent, unlocked ? 0.44f : 0.22f), 1.0f, true);
		for (var tick = 0; tick < 8; tick++)
		{
			var angle = Mathf.Tau * tick / 8.0f;
			var direction = new Vector2(Mathf.Cos(angle), Mathf.Sin(angle));
			DrawLine(center + direction * (radius + 1.0f), center + direction * (radius + 5.0f),
				new Color(ring, 0.66f), 1.0f, true);
		}
		if (boss)
			DrawArc(center, radius - 9.0f, 0.0f, Mathf.Tau, 48, new Color(accent, 0.78f), 1.6f, true);
		var glyph_tint = unlocked ? ring : new Color("9aa4a5");
		_draw_campaign_node_glyph(index, center, glyph_tint);
		var number_color = unlocked ? INK : new Color("9aa1a0");
		_text(SERIF_BOLD, $"{index + 1:00}",
			new Rect2(center.X - radius, center.Y + 11.0f, radius * 2.0f, 13.0f),
			!boss ? CAMPAIGN_MAP_META_FONT_SIZE : CAMPAIGN_MAP_NODE_NAME_FONT_SIZE - 1,
			number_color, HorizontalAlignment.Center);
		var label_rect = new Rect2(center.X - 100.0f, center.Y + radius + 7.0f, 200.0f, 50.0f);
		if (CAMPAIGN_MAP_VIEW.Encloses(label_rect))
		{
			var label_color = unlocked ? INK : new Color("9aa2a1");
			var label_accent = new Color(accent, unlocked ? 0.58f : 0.28f);
			if (selected)
				label_accent = new Color(GOLD, 0.84f);
			DrawRect(label_rect, new Color("081116", 0.78f));
			DrawRect(label_rect, label_accent, false, 1.0f);
			DrawLine(new Vector2(label_rect.Position.X + 18.0f, label_rect.Position.Y + 2.0f),
				new Vector2(label_rect.End.X - 18.0f, label_rect.Position.Y + 2.0f), label_accent, 1.0f, true);
			_text(SERIF_BOLD, str(stage["name"]),
				new Rect2(label_rect.Position.X + 5.0f, label_rect.Position.Y + 4.0f,
					label_rect.Size.X - 10.0f, 13.0f),
				CAMPAIGN_MAP_NODE_NAME_FONT_SIZE, label_color, HorizontalAlignment.Center);
			_text(SANS, $"{str(GAME_STATE.CAMPAIGN_ROUTE_LABELS[route_slot])}  ·  {_campaign_kind_label(index)}",
				new Rect2(label_rect.Position.X + 5.0f, label_rect.Position.Y + 20.0f,
					label_rect.Size.X - 10.0f, 12.0f),
				CAMPAIGN_MAP_META_FONT_SIZE,
				unlocked ? accent : new Color("788283"), HorizontalAlignment.Center);
			var node_state = cleared ? "CLEARED" : unlocked ? "READY" : "SEALED";
			var state_tint = cleared ? TEAL : unlocked ? accent : MUTED;
			_text(SANS, node_state, new Rect2(label_rect.Position.X + 5.0f, label_rect.Position.Y + 35.0f,
				label_rect.Size.X - 10.0f, 11.0f), 9, state_tint, HorizontalAlignment.Center);
		}
	}

	protected void _draw_campaign_map()
	{
		DrawRect(CAMPAIGN_MAP_VIEW, new Color("091419"));
		var map_rect = _campaign_map_texture_rect_page();
		Texture2D campaign_base_texture = _lazy_texture(CAMPAIGN_WORLDMAP_PATH, WORLD_WILDS);
		Texture2D route_texture = campaign_base_texture;
		var route_scene_active = campaign_biome_open && !campaign_zoom_active
			&& campaign_selected_biome >= 0 && campaign_selected_biome < GAME_STATE.CAMPAIGN_BIOMES.Count;
		if (route_scene_active)
		{
			var route_biome = AsDictionary(GAME_STATE.CAMPAIGN_BIOMES[campaign_selected_biome]);
			var route_biome_id = str(route_biome.GetValueOrDefault("id", ""));
			var route_path = CAMPAIGN_ROUTE_BACKDROP_PATHS.GetValueOrDefault(route_biome_id, "");
			if (route_path != "")
				route_texture = _lazy_texture(route_path, campaign_base_texture);
		}
		if (route_texture != campaign_base_texture)
		{
			// Once the overview zoom settles, switch to a purpose-painted region plate.
			// Route node positions and all input/hit geometry remain unchanged.
			map_rect = new Rect2(CAMPAIGN_MAP_SCREEN_RECT.Position - PAGE_CENTER_OFFSET,
				CAMPAIGN_MAP_SCREEN_RECT.Size);
		}
		DrawTextureRect(route_texture, map_rect, false);
		var art_veil = route_texture == campaign_base_texture ? 0.08f : 0.055f;
		DrawRect(map_rect, new Color(0.012f, 0.022f, 0.028f, art_veil));
		DrawRect(CAMPAIGN_MAP_VIEW, new Color(0.008f, 0.015f, 0.02f, 0.035f));
		DrawRect(CAMPAIGN_MAP_VIEW, new Color(GOLD, 0.16f), false, 1.0f);
		if (!campaign_biome_open)
		{
			for (var biome_index = 0; biome_index < GAME_STATE.CAMPAIGN_BIOMES.Count; biome_index++)
				_campaign_draw_biome_shape(biome_index, biome_index == campaign_hover_biome);
			_campaign_draw_world_routes();
			for (var biome_index = 0; biome_index < GAME_STATE.CAMPAIGN_BIOMES.Count; biome_index++)
				_draw_campaign_biome_label(biome_index);
			_draw_campaign_overview_hud();
			return;
		}
		if (campaign_selected_biome < 0 || campaign_selected_biome >= GAME_STATE.CAMPAIGN_BIOMES.Count)
			return;
		if (route_texture == campaign_base_texture)
			_campaign_draw_biome_shape(campaign_selected_biome, false, true);
		if (campaign_zoom_active)
			return;
		DrawRect(CAMPAIGN_MAP_VIEW, new Color(0.008f, 0.014f, 0.02f, 0.035f));
		foreach (Variant edge_value in _campaign_edges())
		{
			var edge = edge_value.AsGodotArray();
			var from_index = edge[0].AsInt32();
			var to_index = edge[1].AsInt32();
			if (from_index / GAME_STATE.CAMPAIGN_NODES_PER_BIOME != campaign_selected_biome
				|| to_index / GAME_STATE.CAMPAIGN_NODES_PER_BIOME != campaign_selected_biome)
				continue;
			var selected_biome = AsDictionary(GAME_STATE.CAMPAIGN_BIOMES[campaign_selected_biome]);
			var tint = new Color(str(selected_biome["tint"]));
			var edge_alpha = 0.22f;
			if (game.campaign_stage_cleared(from_index))
				edge_alpha = 0.86f;
			_draw_campaign_link(from_index, to_index, new Color(tint, edge_alpha));
		}
		for (var index = 0; index < GAME_STATE.STAGES.Count; index++)
			_draw_campaign_node(index);
	}

	protected string _campaign_enemy_preview_portrait_id(int stage_index, int enemy_index, GdArray enemies)
	{
		if (stage_index < 0 || stage_index >= GAME_STATE.STAGES.Count
			|| enemy_index < 0 || enemy_index >= enemies.Count)
			return "hollow";
		var enemy = AsDictionary(enemies[enemy_index]);
		var explicit_preview_id = str(enemy.GetValueOrDefault("preview_portrait", ""));
		if (explicit_preview_id != "")
			return explicit_preview_id;
		var source_portrait = str(enemy.GetValueOrDefault("portrait", ""));
		if (source_portrait != "" && source_portrait != "hollow")
			return source_portrait;
		if (enemy_index == 0)
			return "hollow";
		var stage = AsDictionary(GAME_STATE.STAGES[stage_index]);
		var biome_id = str(stage.GetValueOrDefault("biome", ""));
		var profile = AsDictionary(CAMPAIGN_ENEMY_PREVIEW_PROFILES.GetValueOrDefault(biome_id, new GdDictionary()));
		var role = str(enemy.GetValueOrDefault("type", "melee")) == "ranged" ? "ranged" : "melee";
		var portrait_ids = profile.GetValueOrDefault(role, new GdArray()).AsGodotArray();
		if (portrait_ids.Count == 0)
			return "hollow";
		var role_ordinal = 0;
		for (var previous_index = 1; previous_index < enemy_index; previous_index++)
		{
			var previous_enemy = AsDictionary(enemies[previous_index]);
			var previous_role = str(previous_enemy.GetValueOrDefault("type", "melee")) == "ranged" ? "ranged" : "melee";
			if (previous_role == role)
				role_ordinal++;
		}
		var route_slot = stage_index % GAME_STATE.CAMPAIGN_NODES_PER_BIOME;
		return str(portrait_ids[(route_slot + role_ordinal) % portrait_ids.Count]);
	}

	protected GdArray _campaign_enemy_preview_roster(int stage_index)
	{
		if (stage_index < 0 || stage_index >= GAME_STATE.STAGES.Count || !game.campaign_stage_is_battle(stage_index))
			return new GdArray();
		if (_campaign_enemy_preview_cache_stage != stage_index)
		{
			_campaign_enemy_preview_cache_stage = stage_index;
			_campaign_enemy_preview_cache = battle.campaign_enemy_sources(stage_index);
			_campaign_enemy_preview_portrait_ids.Clear();
			for (var enemy_index = 0; enemy_index < _campaign_enemy_preview_cache.Count; enemy_index++)
				_campaign_enemy_preview_portrait_ids.Add(
					_campaign_enemy_preview_portrait_id(stage_index, enemy_index, _campaign_enemy_preview_cache));
		}
		return _campaign_enemy_preview_cache;
	}

	protected Texture2D _campaign_enemy_preview_texture(string portrait_id)
	{
		if (string.IsNullOrEmpty(portrait_id) || portrait_id == "hollow")
			return HOLLOW_PORTRAIT;
		return _lazy_texture(UNIT_PORTRAIT_DIR + portrait_id + ".png", HOLLOW_PORTRAIT);
	}

	protected Texture2D _campaign_enemy_preview_role_icon(GdDictionary enemy)
	{
		var role = str(enemy.GetValueOrDefault("type", "melee")) == "ranged" ? "ranged" : "melee";
		return ICONS[role];
	}

	protected string _campaign_enemy_preview_display_name(string value)
	{
		// Preview tiles are deliberately compact. Keep proper compound-name breaks
		// readable, and only omit a leading article or location prefix if needed to
		// preserve the full identifying part within the two-line name well.
		var max_width = CAMPAIGN_ENEMY_PREVIEW_TILE_SIZE.X - 45.0f;
		var candidate = value;
		if (candidate.Contains("-") && SANS.GetStringSize(
			candidate, HorizontalAlignment.Left, -1.0f,
			CAMPAIGN_ENEMY_PREVIEW_NAME_FONT_SIZE).X > max_width)
			candidate = candidate.Replace("-", "- ");
		if (!_wrap_text_layout(SANS, candidate, max_width, CAMPAIGN_ENEMY_PREVIEW_NAME_FONT_SIZE, 2)
			.GetValueOrDefault("truncated", true).AsBool())
			return candidate;
		if (candidate.StartsWith("The ", StringComparison.Ordinal))
			candidate = candidate.Substring(4);
		if (!_wrap_text_layout(SANS, candidate, max_width, CAMPAIGN_ENEMY_PREVIEW_NAME_FONT_SIZE, 2)
			.GetValueOrDefault("truncated", true).AsBool())
			return candidate;
		var words = candidate.Split(' ', StringSplitOptions.RemoveEmptyEntries).ToList();
		while (words.Count > 2)
		{
			words.RemoveAt(0);
			var shortened = "… " + string.Join(" ", words);
			if (!_wrap_text_layout(SANS, shortened, max_width, CAMPAIGN_ENEMY_PREVIEW_NAME_FONT_SIZE, 2)
				.GetValueOrDefault("truncated", true).AsBool())
				return shortened;
		}
		return candidate;
	}

	protected Rect2 _campaign_enemy_preview_tile_rect(int enemy_index, float top_y)
	{
		var column = enemy_index % CAMPAIGN_ENEMY_PREVIEW_COLUMNS;
		var row = enemy_index / CAMPAIGN_ENEMY_PREVIEW_COLUMNS;
		var content_x = CAMPAIGN_DETAIL_PANEL.Position.X + 34.0f;
		var column_step = CAMPAIGN_ENEMY_PREVIEW_TILE_SIZE.X + CAMPAIGN_ENEMY_PREVIEW_COLUMN_GAP;
		var row_step = CAMPAIGN_ENEMY_PREVIEW_TILE_SIZE.Y + CAMPAIGN_ENEMY_PREVIEW_ROW_GAP;
		return new Rect2(
			content_x + column * column_step,
			top_y + row * row_step,
			CAMPAIGN_ENEMY_PREVIEW_TILE_SIZE.X,
			CAMPAIGN_ENEMY_PREVIEW_TILE_SIZE.Y);
	}

	protected void _draw_campaign_enemy_roster(GdArray enemies, List<string> portrait_ids, float top_y = 448.0f)
	{
		if (enemies.Count != 9)
			return;
		for (var enemy_index = 0; enemy_index < enemies.Count; enemy_index++)
		{
			var enemy = AsDictionary(enemies[enemy_index]);
			var tile = _campaign_enemy_preview_tile_rect(enemy_index, top_y);
			var rarity = str(enemy.GetValueOrDefault("rarity", "common"));
			var rarity_tint = RARITY_COLORS.GetValueOrDefault(rarity, RARITY_COLORS["common"]);
			DrawRect(tile, new Color("08131a", 0.94f));
			DrawRect(new Rect2(tile.Position.X, tile.Position.Y, 3.0f, tile.Size.Y), new Color(rarity_tint, 0.88f));
			DrawRect(tile, new Color(rarity_tint, 0.55f), false, 1.0f);
			var portrait_rect = new Rect2(tile.Position + new Vector2(4.0f, 4.0f), new Vector2(34.0f, 44.0f));
			var portrait_id = enemy_index < portrait_ids.Count ? portrait_ids[enemy_index] : "hollow";
			_draw_art_cover(_campaign_enemy_preview_texture(portrait_id), portrait_rect);
			DrawRect(portrait_rect, new Color(rarity_tint, 0.76f), false, 1.0f);
			if (enemy_index == 0)
			{
				var leader_badge = new Rect2(portrait_rect.Position + new Vector2(2.0f, 2.0f), new Vector2(14.0f, 14.0f));
				DrawRect(leader_badge, new Color("071115", 0.92f));
				DrawRect(leader_badge, new Color(GOLD, 0.72f), false, 1.0f);
				_text(SANS, "L", new Rect2(leader_badge.Position.X, leader_badge.Position.Y + 1.0f,
					leader_badge.Size.X, 11.0f), 8, GOLD, HorizontalAlignment.Center);
			}
			var preview_text_rect = new Rect2(tile.Position.X + 41.0f, tile.Position.Y + 3.0f, tile.Size.X - 45.0f, 30.0f);
			var display_name = _campaign_enemy_preview_display_name(str(enemy.GetValueOrDefault("name", "Enemy")));
			_text_wrap(SANS, display_name, preview_text_rect, CAMPAIGN_ENEMY_PREVIEW_NAME_FONT_SIZE, INK, 2);
			DrawLine(new Vector2(preview_text_rect.Position.X, tile.Position.Y + 33.0f),
				new Vector2(preview_text_rect.End.X, tile.Position.Y + 33.0f), new Color(rarity_tint, 0.28f), 1.0f, true);
			var stat_y = tile.Position.Y + 36.0f;
			DrawTextureRect(_campaign_enemy_preview_role_icon(enemy),
				new Rect2(preview_text_rect.Position.X, stat_y, 13.0f, 13.0f), false, new Color(0.92f, 0.90f, 0.78f));
			_text_fit(SANS, $"{enemy.GetValueOrDefault("strength", 0).AsInt32()} STR",
				new Rect2(preview_text_rect.Position.X + 17.0f, stat_y,
					preview_text_rect.Size.X - 17.0f, 13.0f),
				CAMPAIGN_ENEMY_PREVIEW_STAT_FONT_SIZE,
				CAMPAIGN_ENEMY_PREVIEW_STAT_FONT_SIZE, MUTED);
		}
	}

	protected string _campaign_formation_status_text()
	{
		var selected_count = Mathf.Min(game.selected.Count, 8);
		if (game.deck_ready())
			return $"{selected_count} / 8 UNITS  ·  FORMATION READY";
		return $"{selected_count} / 8 UNITS  ·  FORMATION INCOMPLETE";
	}

	protected string _campaign_battle_action_label(int index)
	{
		if (!game.deck_ready())
			return "BUILD YOUR FORMATION";
		return game.campaign_stage_cleared(index) ? "REPLAY BATTLE" : "ENTER BATTLE";
	}
}

public partial class Desktop : Hub
{
	protected void _draw_campaign_details(int index)
	{
		var panel = CAMPAIGN_DETAIL_PANEL;
		var content_x = panel.Position.X + 34.0f;
		var content_width = panel.Size.X - 68.0f;
		_draw_ornate_panel(panel);
		if (index < 0 || index >= GAME_STATE.STAGES.Count)
		{
			_text(SERIF_BOLD, "THE LONG ROAD",
				new Rect2(content_x, panel.Position.Y + 300.0f, content_width, 32), 22, INK,
				HorizontalAlignment.Center);
			return;
		}
		var stage = AsDictionary(GAME_STATE.STAGES[index]);
		var biome = _campaign_biome_for_stage(index);
		var route_slot = index % GAME_STATE.CAMPAIGN_NODES_PER_BIOME;
		var kind = game.campaign_stage_kind(index);
		var is_battle = game.campaign_stage_is_battle(index);
		var accent = new Color(str(biome["tint"]));
		var cleared = game.campaign_stage_cleared(index);
		var unlocked = game.campaign_stage_unlocked(index);
		var frontier = game.campaign_next_stage();
		var biome_index = index / GAME_STATE.CAMPAIGN_NODES_PER_BIOME;
		var banner = new Rect2(panel.Position.X + 18.0f, panel.Position.Y + 18.0f, panel.Size.X - 36.0f, 28.0f);
		DrawRect(banner, new Color(accent, 0.17f));
		DrawRect(new Rect2(banner.Position.X, banner.Position.Y, banner.Size.X, 1.0f), new Color(GOLD, 0.42f));
		_text(SANS, $"BIOME {biome_index + 1:00}  ·  {str(biome["name"]).ToUpperInvariant()}",
			new Rect2(content_x, panel.Position.Y + 24.0f, content_width, 16.0f),
			CAMPAIGN_DETAIL_META_FONT_SIZE, accent);
		_text(SANS, $"LEVEL {index + 1:00} / {GAME_STATE.STAGES.Count:00}  ·  {str(GAME_STATE.CAMPAIGN_ROUTE_LABELS[route_slot])}",
			new Rect2(content_x, panel.Position.Y + 64.0f, content_width, 16.0f),
			CAMPAIGN_DETAIL_META_FONT_SIZE, MUTED);
		_text(SERIF_BOLD, str(stage["name"]),
			new Rect2(content_x, panel.Position.Y + 88.0f, content_width, 48.0f), 22, INK);
		_text_wrap(SANS, str(stage["subtitle"]),
			new Rect2(content_x, panel.Position.Y + 137.0f, content_width, 48.0f),
			CAMPAIGN_DETAIL_BODY_FONT_SIZE, MUTED, 2);
		var divider_y = panel.Position.Y + 224.0f;
		DrawLine(new Vector2(content_x, divider_y), new Vector2(content_x + content_width, divider_y), new Color(GOLD, 0.30f), 1.0f);
		var status = cleared && is_battle
			? $"CLEARED  ·  REPLAY FOR {GAME_STATE.REPLAY_REWARD} COINS"
			: cleared ? "ROUTE RESOLVED" : unlocked ? "ROUTE OPEN  ·  YOUR CHOICE" : "SEALED  ·  FOLLOW A CONNECTED PATH";
		var status_color = cleared ? TEAL : unlocked ? GOLD : MUTED;
		var status_rect = new Rect2(content_x, panel.Position.Y + 240.0f, content_width, 28.0f);
		DrawRect(status_rect, new Color(status_color, 0.10f));
		DrawRect(status_rect, new Color(status_color, 0.34f), false, 1.0f);
		_text(SERIF_BOLD, status, new Rect2(status_rect.Position.X + 8.0f, status_rect.Position.Y + 5.0f,
			status_rect.Size.X - 16.0f, 18.0f),
			CAMPAIGN_DETAIL_BODY_FONT_SIZE, status_color);
		var info_y = panel.Position.Y + 272.0f;
		var enemies = new GdArray();
		var team_line = "";
		if (is_battle)
		{
			enemies = _campaign_enemy_preview_roster(index);
			var total_strength = 0;
			foreach (Variant enemy_value in enemies)
				total_strength += AsDictionary(enemy_value).GetValueOrDefault("strength", 0).AsInt32();
			team_line = $"ENEMY SQUAD  ·  {enemies.Count} CARDS  ·  {total_strength} TOTAL STR";
			if (kind == "elite")
				team_line += $"  ·  ELITE +{stage.GetValueOrDefault("elite_bonus", 0).AsInt32()}";
		}
		if (!unlocked)
		{
			var requirements = game.campaign_stage_requirements(index);
			var route_names = new List<string>();
			foreach (Variant parent_value in requirements)
			{
				var parent_index = parent_value.AsInt32();
				route_names.Add(str(AsDictionary(GAME_STATE.STAGES[parent_index])["name"]));
			}
			var requirement_text = "CLEAR: " + string.Join(" OR ", route_names);
			_text_wrap(SANS, requirement_text, new Rect2(content_x, info_y, content_width, 28.0f),
				CAMPAIGN_DETAIL_SUPPORT_FONT_SIZE, MUTED, 2);
			if (is_battle)
				_text(SANS, team_line, new Rect2(content_x, info_y + 22.0f, content_width, 15.0f),
					CAMPAIGN_DETAIL_SUPPORT_FONT_SIZE, MUTED);
		}
		else if (is_battle)
			_text(SANS, team_line, new Rect2(content_x, info_y, content_width, 16.0f),
				CAMPAIGN_DETAIL_SUPPORT_FONT_SIZE, MUTED);
		else
		{
			var node_copy = kind == "event" ? "Choose aid or collect at this travel event." :
				kind == "treasure" ? "A sealed cache waits off the road." :
				"A quiet camp offers time to rest and gather supplies.";
			_text_wrap(SANS, node_copy, new Rect2(content_x, info_y, content_width, 36.0f),
				CAMPAIGN_DETAIL_BODY_FONT_SIZE, MUTED, 2);
		}
		if (is_battle)
		{
			_draw_campaign_enemy_roster(enemies, _campaign_enemy_preview_portrait_ids, !unlocked ? 466.0f : 448.0f);
			var formation_ready = game.deck_ready();
			var formation_color = formation_ready ? new Color("8fd0ac") : new Color("e2bd7a");
			var formation_rect = CAMPAIGN_FORMATION_STATUS_RECT;
			_draw_modern_surface(formation_rect,
				formation_ready ? new Color("0f272a", 0.88f) : new Color("2c251b", 0.88f),
				new Color(formation_color, 0.48f), 8, 1);
			DrawCircle(new Vector2(formation_rect.Position.X + 13.0f, formation_rect.GetCenter().Y),
				4.0f, formation_color);
			_text_fit(SANS, _campaign_formation_status_text(),
				new Rect2(formation_rect.Position.X + 25.0f, formation_rect.Position.Y + 1.0f,
					formation_rect.Size.X - 32.0f, 16.0f), 11, 9, formation_color);
		}
		var first_clear_base = game.campaign_battle_first_clear_reward(index, 1);
		var first_clear_max = game.campaign_battle_first_clear_reward(index, 3);
		var reward_line = $"FIRST CLEAR  ·  {first_clear_base}–{first_clear_max} COINS";
		if (cleared && is_battle)
			reward_line = $"REPLAY PURSE  ·  {GAME_STATE.REPLAY_REWARD} COINS";
		else if (kind == "treasure")
			reward_line = cleared ? "CACHE  ·  CLAIMED" : $"CACHE  ·  {GAME_STATE.CAMPAIGN_TREASURE_BASE + biome_index * 10} COINS";
		else if (kind == "rest")
			reward_line = cleared ? "SUPPLIES  ·  CLAIMED" : $"REST SUPPLIES  ·  {GAME_STATE.CAMPAIGN_REST_BASE + biome_index * 5} COINS";
		else if (kind == "event")
			reward_line = cleared ? "EVENT REWARD  ·  CLAIMED" :
				$"AID  ·  {GAME_STATE.CAMPAIGN_EVENT_AID_BASE + biome_index * 5} COINS  /  TOLL  ·  {GAME_STATE.CAMPAIGN_EVENT_TOLL_BASE + biome_index * 10} COINS";
		else if (cleared)
			reward_line = "FIRST VISIT REWARD  ·  CLAIMED";
		var reward_y = is_battle ? 658.0f : 574.0f;
		_text(SANS, reward_line, new Rect2(content_x, reward_y, content_width, 18.0f),
			CAMPAIGN_DETAIL_META_FONT_SIZE, accent);
		if (!is_battle)
		{
			var claim_note = kind == "event"
				? "Choose one offer; a resolved event cannot be claimed again."
				: "One-time coin claim; no battle is required.";
			_text_wrap(SANS, claim_note, new Rect2(content_x, 607.0f, content_width, 42.0f),
				CAMPAIGN_DETAIL_SUPPORT_FONT_SIZE, MUTED, 2);
		}
		if (is_battle)
		{
			var earned_stars = game.stars.GetValueOrDefault(str(stage["id"]), 0).AsInt32();
			_text(SANS, "BEST SURVIVOR RATING", new Rect2(content_x, 686.0f, 190.0f, 18.0f),
				CAMPAIGN_DETAIL_META_FONT_SIZE, MUTED);
			for (var star = 0; star < 3; star++)
				DrawTextureRect(STAR_ICON, new Rect2(content_x + 210.0f + star * 34.0f, 682.0f, 27.0f, 27.0f), false,
					new Color(1, 1, 1, star < earned_stars ? 1.0f : 0.18f));
		}
		var frontier_label = frontier >= 0 ? "JUMP TO FRONTIER" : "MAIN ROAD COMPLETE";
		if (frontier >= 0 && game.campaign_stage_is_optional_route(frontier))
			frontier_label = "JUMP TO OPTIONAL PATH";
		if (kind == "event")
		{
			if (cleared)
				_draw_button(CAMPAIGN_ENTER_RECT, "EVENT RESOLVED", false);
			else
			{
				var aid_reward = GAME_STATE.CAMPAIGN_EVENT_AID_BASE + biome_index * 5;
				var toll_reward = GAME_STATE.CAMPAIGN_EVENT_TOLL_BASE + biome_index * 10;
				_draw_button(CAMPAIGN_EVENT_AID_RECT, $"AID  +{aid_reward}", unlocked);
				_draw_button(CAMPAIGN_EVENT_TOLL_RECT, $"COLLECT  +{toll_reward}", unlocked);
			}
		}
		else
		{
			var action_label = _campaign_battle_action_label(index);
			if (!is_battle)
			{
				action_label = kind == "treasure" ? "CLAIM CACHE" : "REST AT CAMP";
				if (cleared)
					action_label = "ROUTE RESOLVED";
			}
			_draw_button(CAMPAIGN_ENTER_RECT, action_label, unlocked && (is_battle || !cleared));
		}
		_draw_button(CAMPAIGN_FRONTIER_RECT, frontier_label, frontier >= 0);
		_draw_button(CAMPAIGN_EDIT_DECK_RECT, "EDIT YOUR DECK", false);
		if (notice != "")
			_text_wrap(SANS, notice, new Rect2(content_x, 900.0f, content_width, 34.0f), 9, new Color("e6ad94"), 2);
	}

	protected void _draw_desktop_campaign()
	{
		if (campaign_selected_stage < 0 || campaign_selected_stage >= GAME_STATE.STAGES.Count)
		{
			var frontier = game.campaign_next_stage();
			campaign_selected_stage = frontier >= 0 ? frontier : Mathf.Max(0, GAME_STATE.STAGES.Count - 1);
		}
		_draw_campaign_map();
		if (!campaign_biome_open || campaign_zoom_active)
			return;
		if (campaign_selected_biome < 0 || campaign_selected_biome >= GAME_STATE.CAMPAIGN_BIOMES.Count)
			return;
		var biome = AsDictionary(GAME_STATE.CAMPAIGN_BIOMES[campaign_selected_biome]);
		var accent = new Color(str(biome["tint"]));
		_draw_button(CAMPAIGN_BACK_RECT, "‹  BACK TO WORLD MAP", false);
		_text(SANS, $"WORLD MAP  >  BIOME {campaign_selected_biome + 1:00}: {str(biome["name"]).ToUpperInvariant()}",
			new Rect2(206, 204, 940, 18), 11, accent);
		var biome_cleared = _campaign_biome_cleared_count(campaign_selected_biome);
		_text(SANS, $"{biome_cleared} / {GAME_STATE.CAMPAIGN_NODES_PER_BIOME} NODES CLEARED",
			new Rect2(206, 250, 300, 16), 9, GOLD);
		var progress_track = new Rect2(206, 274, 332, 6);
		DrawRect(progress_track, new Color("091116", 0.84f));
		if (biome_cleared > 0)
			DrawRect(new Rect2(progress_track.Position,
				new Vector2(progress_track.Size.X * (float)biome_cleared / GAME_STATE.CAMPAIGN_NODES_PER_BIOME,
					progress_track.Size.Y)), new Color(accent, 0.92f));
		DrawRect(progress_track, new Color(GOLD, 0.48f), false, 1.0f);
		_draw_campaign_details(campaign_selected_stage);
	}

	protected void _campaign_enter_stage(int index)
	{
		if (!game.campaign_stage_unlocked(index))
		{
			notice = "That node is sealed. Clear a connected route first.";
			return;
		}
		if (!game.campaign_stage_is_battle(index))
		{
			if (game.campaign_stage_kind(index) == "event")
			{
				notice = "Choose how to resolve this event.";
				return;
			}
			_campaign_resolve_action(index);
			return;
		}
		if (!game.deck_ready())
		{
			notice = "Select exactly eight units in your deck first.";
			return;
		}
		if (battle.start(game, index))
		{
			stage_index = index;
			battle_arena_tier = -1;
			battle_dungeon_id = "";
			battle_dungeon_floor = -1;
			_reset_battle_reward();
			_transition_to("battle");
			_fx_battle_entry(GOLD);
			notice = "";
		}
		else
			notice = "This campaign node cannot be entered yet.";
	}

	protected void _campaign_resolve_action(int index, string choice = "")
	{
		var result = game.resolve_campaign_node(index, choice);
		if (!result.GetValueOrDefault("ok", false).AsBool())
		{
			notice = str(result.GetValueOrDefault("error", "The campaign action could not be resolved."));
			return;
		}
		var reward = result.GetValueOrDefault("reward", 0).AsInt32();
		if (result.GetValueOrDefault("first_clear", false).AsBool())
		{
			notice = $"Route resolved. +{reward} coins.";
			var source = CAMPAIGN_ENTER_RECT.GetCenter();
			if (choice == "aid")
				source = CAMPAIGN_EVENT_AID_RECT.GetCenter();
			else if (choice == "toll")
				source = CAMPAIGN_EVENT_TOLL_RECT.GetCenter();
			_fx_page_reward(source, GOLD, "gold");
			if (fx != null)
				fx.coins(_page_fx_pos(source), new Vector2(1560, 46), 4);
			AudioManager.play_sfx("coin_reward");
		}
		else
			notice = "This route has already been resolved.";
		QueueRedraw();
	}
}

public partial class Desktop : Hub
{
	protected GdArray _deck_filtered_units()
	{
		// Collection entries honour Black Deck RE's dual filters: CardType kind
		// (all/hero/units) plus AttackType mode (all/melee/ranged). The hero is
		// kept whenever the kind allows it and is never attack-filtered out.
		var entries = new GdArray();
		if (deck_kind == "all" || deck_kind == "hero")
			entries.Add(GAME_STATE.HERO);
		if (deck_kind == "all" || deck_kind == "units")
		{
			foreach (Variant unit_value in game.all_units())
			{
				var unit = AsDictionary(unit_value);
				if (deck_filter == "melee" && str(unit["type"]) != "melee")
					continue;
				if (deck_filter == "ranged" && str(unit["type"]) != "ranged")
					continue;
				entries.Add(unit);
			}
		}
		return entries;
	}

	protected GdArray _deck_lineup()
	{
		// Battle order: the selected eight units in selection order.
		var output = new GdArray();
		foreach (Variant id_value in game.selected)
		{
			var unit = game.unit_by_id(str(id_value));
			if (!unit.IsEmpty())
				output.Add(unit);
		}
		return output;
	}

	protected Rect2 _deck_grid_rect(int slot)
	{
		// One compact eight-card formation rail at the foot of the Deck page.
		var column = slot % 8;
		var row = slot / 8;
		return new Rect2(DECK_GRID_ORIGIN + new Vector2(
			column * (DECK_GRID_CARD.X + DECK_GRID_GAP.X),
			row * (DECK_GRID_CARD.Y + DECK_GRID_GAP.Y)), DECK_GRID_CARD);
	}

	protected Rect2 _deck_coll_rect(int slot)
	{
		// Two-row, six-column collection page (page coordinates).
		var column = slot % COLL_COLUMNS;
		var row = slot / COLL_COLUMNS;
		return new Rect2(COLL_ORIGIN + new Vector2(
			column * (COLL_CARD.X + COLL_GAP),
			row * (COLL_CARD.Y + COLL_ROW_GAP)), COLL_CARD);
	}

	protected int _deck_page_count(GdArray units)
	{
		return Mathf.Max(1, Mathf.CeilToInt((float)units.Count / COLL_PAGE));
	}

	protected Rect2 _deck_kind_filter_rect(int index)
	{
		return new Rect2(DECK_KIND_ROW.Position + new Vector2(index * DECK_FILTER_CHIP_STEP, 0.0f), DECK_FILTER_CHIP_SIZE);
	}

	protected Rect2 _deck_attack_filter_rect(int index)
	{
		return new Rect2(DECK_ATTACK_ROW.Position + new Vector2(index * DECK_FILTER_CHIP_STEP, 0.0f), DECK_FILTER_CHIP_SIZE);
	}

	protected GdArray _deck_keyboard_focus_targets()
	{
		var targets = new GdArray();
		if (modal != "deck" || card_info_open)
			return targets;
		var lineup = _deck_lineup();
		for (var slot = 0; slot < Mathf.Min(8, lineup.Count); slot++)
		{
			var unit = AsDictionary(lineup[slot]);
			var unit_id = str(unit.GetValueOrDefault("id", ""));
			targets.Add(new GdDictionary
			{
				["key"] = $"lineup:{unit_id}",
				["kind"] = "lineup_card",
				["rect"] = _deck_grid_rect(slot),
				["slot"] = slot,
				["id"] = unit_id,
			});
		}
		var collection = _deck_filtered_units();
		var page_count = _deck_page_count(collection);
		deck_page = Mathf.Clamp(deck_page, 0, page_count - 1);
		var page_start = deck_page * COLL_PAGE;
		var visible_count = Mathf.Min(COLL_PAGE, Mathf.Max(0, collection.Count - page_start));
		for (var slot = 0; slot < visible_count; slot++)
		{
			var unit = AsDictionary(collection[page_start + slot]);
			var unit_id = str(unit.GetValueOrDefault("id", ""));
			targets.Add(new GdDictionary
			{
				["key"] = $"collection:{unit_id}",
				["kind"] = "collection_card",
				["rect"] = _deck_coll_rect(slot),
				["slot"] = slot,
				["id"] = unit_id,
			});
		}
		for (var index = 0; index < 3; index++)
		{
			targets.Add(new GdDictionary
			{
				["key"] = $"kind:{index}",
				["kind"] = "kind_filter",
				["rect"] = _deck_kind_filter_rect(index),
				["index"] = index,
			});
			targets.Add(new GdDictionary
			{
				["key"] = $"attack:{index}",
				["kind"] = "attack_filter",
				["rect"] = _deck_attack_filter_rect(index),
				["index"] = index,
			});
		}
		if (deck_page > 0)
			targets.Add(new GdDictionary
			{
				["key"] = "page:previous",
				["kind"] = "page_previous",
				["rect"] = DECK_COLL_PAGE_BACK_RECT,
			});
		if (deck_page < page_count - 1)
			targets.Add(new GdDictionary
			{
				["key"] = "page:next",
				["kind"] = "page_next",
				["rect"] = DECK_COLL_PAGE_NEXT_RECT,
			});
		targets.Add(new GdDictionary
		{
			["key"] = "view:artifacts",
			["kind"] = "view_artifacts",
			["rect"] = DECK_VIEW_ARTIFACTS_RECT,
		});
		targets.Add(new GdDictionary
		{
			["key"] = "view:campaign",
			["kind"] = "view_campaign",
			["rect"] = DECK_VIEW_CAMPAIGN_RECT,
		});
		return targets;
	}

	protected void _deck_keyboard_focus_begin()
	{
		var targets = _deck_keyboard_focus_targets();
		if (targets.IsEmpty())
		{
			deck_keyboard_focus = false;
			deck_focus_index = 0;
			return;
		}
		shell_keyboard_focus = false;
		shell_focus_return_valid = false;
		deck_keyboard_focus = true;
		deck_focus_index = 0;
		deck_focus_return_valid = false;
	}

	protected void _deck_keyboard_focus_move(int direction)
	{
		var targets = _deck_keyboard_focus_targets();
		if (targets.IsEmpty())
		{
			deck_keyboard_focus = false;
			deck_focus_index = 0;
			return;
		}
		deck_focus_index = Mathf.PosMod(deck_focus_index + direction, targets.Count);
	}

	protected void _deck_keyboard_focus_restore(string target_key, int fallback_index)
	{
		if (modal != "deck" || card_info_open)
		{
			deck_keyboard_focus = false;
			deck_focus_index = 0;
			return;
		}
		var targets = _deck_keyboard_focus_targets();
		if (targets.IsEmpty())
		{
			deck_keyboard_focus = false;
			deck_focus_index = 0;
			return;
		}
		deck_focus_index = Mathf.Clamp(fallback_index, 0, targets.Count - 1);
		for (var index = 0; index < targets.Count; index++)
		{
			var target = AsDictionary(targets[index]);
			if (str(target.GetValueOrDefault("key", "")) == target_key)
			{
				deck_focus_index = index;
				break;
			}
		}
		deck_keyboard_focus = true;
	}

	protected void _deck_restore_keyboard_focus_after_detail()
	{
		if (!deck_focus_return_valid)
			return;
		var return_key = deck_focus_return_key;
		var return_index = deck_focus_return_index;
		deck_focus_return_valid = false;
		deck_focus_return_key = "";
		_deck_keyboard_focus_restore(return_key, return_index);
	}

	protected void _deck_keyboard_focus_activate()
	{
		var targets = _deck_keyboard_focus_targets();
		if (targets.IsEmpty())
		{
			deck_keyboard_focus = false;
			deck_focus_index = 0;
			return;
		}
		deck_focus_index = Mathf.Clamp(deck_focus_index, 0, targets.Count - 1);
		var target = AsDictionary(targets[deck_focus_index]);
		var target_key = str(target.GetValueOrDefault("key", ""));
		var target_rect = target.GetValueOrDefault("rect", new Rect2()).AsRect2();
		var target_kind = str(target.GetValueOrDefault("kind", ""));
		var previous_index = deck_focus_index;
		if (target_kind == "lineup_card" || target_kind == "collection_card")
		{
			deck_focus_return_valid = true;
			deck_focus_return_index = previous_index;
			deck_focus_return_key = target_key;
			_desktop_deck_click(target_rect.GetCenter());
			if (card_info_open)
			{
				deck_keyboard_focus = false;
				card_info_keyboard_focus = false;
				card_info_focus_index = 0;
			}
			else
			{
				deck_focus_return_valid = false;
				deck_focus_return_key = "";
				_deck_keyboard_focus_restore(target_key, previous_index);
			}
			return;
		}
		_desktop_deck_click(target_rect.GetCenter());
		if (modal == "deck")
			_deck_keyboard_focus_restore(target_key, previous_index);
	}

	protected Rect2 _deck_keyboard_focus_rect()
	{
		var targets = _deck_keyboard_focus_targets();
		if (targets.IsEmpty())
			return new Rect2();
		deck_focus_index = Mathf.Clamp(deck_focus_index, 0, targets.Count - 1);
		return AsDictionary(targets[deck_focus_index]).GetValueOrDefault("rect", new Rect2()).AsRect2();
	}

	protected string _deck_keyboard_hint_copy()
	{
		if (deck_keyboard_focus)
			return "D-PAD / ARROWS / TAB MOVE  ·  A / ENTER SELECT  ·  X / F EXIT";
		return "F / CONTROLLER X: FOCUS FORMATION, COLLECTION AND FILTERS";
	}

	protected void _draw_deck_keyboard_focus()
	{
		if (!deck_keyboard_focus)
			return;
		var focus_rect = _deck_keyboard_focus_rect();
		if (focus_rect.Size.X <= 0.0f || focus_rect.Size.Y <= 0.0f)
			return;
		DrawRect(focus_rect.Grow(5.0f), new Color("071119", 0.96f), false, 4.0f);
		DrawRect(focus_rect.Grow(3.0f), new Color(TEAL, 0.98f), false, 2.0f);
	}

	protected Rect2 _ci_window()
	{
		return new Rect2(330, 140, 1260, 800);
	}

	protected Rect2 _ci_close()
	{
		// Inside the ornate window's title bar (between the frame corners).
		var window = _ci_window();
		return new Rect2(window.End.X - 184, window.Position.Y + 16, 44, 40);
	}

	protected Rect2 _hg_close()
	{
		// Shared close button for the history and guide overlays.
		return new Rect2(1127, 236, 44, 40);
	}
}

// UNVERIFIED PORT of scripts/desktop.gd
// Source: lines 4100-4829 of 12431
// Chunk: D7
// Gaps in this chunk: Godot Font measurement and drawing APIs, modal/card interactions, dynamic Godot collections and Variant conversions, and visual behavior are inferred and remain unverified.
public partial class Desktop : Hub
{
	protected void _draw_window_chrome(Rect2 box, string title, Rect2 close_rect, bool ornate = true, Color bar_tint = default)
	{
		// Reusable modern modal sheet: compact title row, quiet border and a clear
		// text close button. The supplied close hit rectangle remains authoritative.
		var panel_radius = ornate ? 18 : 14;
		_draw_modern_surface(box, new Color("0d1922", 0.985f), new Color("718791", 0.50f), panel_radius, 1);
		var header = new Rect2(box.Position + new Vector2(1.0f, 1.0f), new Vector2(box.Size.X - 2.0f, 62.0f));
		var accent = bar_tint == default || bar_tint == Colors.White ? TEAL : bar_tint;
		_draw_modern_surface(header, new Color("14232c", 0.98f), new Color(accent, 0.34f), 14, 1);
		DrawLine(new Vector2(header.Position.X + 18.0f, header.End.Y - 1.0f),
			new Vector2(header.End.X - 18.0f, header.End.Y - 1.0f), new Color(accent, 0.34f), 1.0f);
		if (title != "")
		{
			var title_rect = new Rect2(box.Position.X + 26.0f, box.Position.Y + 17.0f,
				box.Size.X - 150.0f, 30.0f);
			_text_fit(SERIF_BOLD, title, title_rect, 21, 13, INK);
		}
		if (close_rect.Size.X >= 8.0f)
		{
			var hovered = _hovered(close_rect);
			_draw_modern_surface(close_rect,
				hovered ? new Color("263740") : new Color("19262f"),
				hovered ? new Color(TEAL, 0.70f) : new Color("72858e", 0.52f), 10, 1);
			var center = close_rect.GetCenter();
			var mark_color = hovered ? new Color("a5e4e5") : new Color("f0e8d9");
			DrawLine(center + new Vector2(-6.0f, -6.0f), center + new Vector2(6.0f, 6.0f), mark_color, 2.0f, true);
			DrawLine(center + new Vector2(6.0f, -6.0f), center + new Vector2(-6.0f, 6.0f), mark_color, 2.0f, true);
		}
	}

	protected Rect2 _escape_hint_rect(Rect2 panel, Rect2 close_rect)
	{
		// Reserve a stable keycap slot left of the close affordance in modal bars.
		return new Rect2(close_rect.Position.X - 108.0f, panel.Position.Y + 18.0f, 100.0f, 28.0f);
	}

	protected void _draw_escape_hint(Rect2 panel, Rect2 close_rect)
	{
		var hint = _escape_hint_rect(panel, close_rect);
		_draw_modern_surface(hint, new Color("0c1720", 0.94f), new Color("60737e", 0.42f), 9, 1);
		var keycap = new Rect2(hint.Position + new Vector2(5.0f, 4.0f), new Vector2(34.0f, 20.0f));
		_draw_modern_surface(keycap, new Color("20303a"), new Color(TEAL, 0.36f), 5, 1);
		_text(SANS, "ESC", new Rect2(keycap.Position.X, keycap.Position.Y + 3.0f,
			keycap.Size.X, 13.0f), 8, new Color("b9e5e6"), HorizontalAlignment.Center);
		_text(SANS, "TO CLOSE", new Rect2(hint.Position.X + 43.0f, hint.Position.Y + 6.0f,
			hint.Size.X - 47.0f, 15.0f), 8, new Color("aab8bd"), HorizontalAlignment.Center);
	}

	protected Rect2 _ci_equipment_panel()
	{
		return new Rect2(760, 322, 370, 374);
	}

	protected Rect2 _ci_progression_panel()
	{
		return new Rect2(1145, 322, 405, 374);
	}

	protected Rect2 _ci_skill_box()
	{
		return new Rect2(1161, 362, 373, 116);
	}

	protected Rect2 _ci_rank_upgrade()
	{
		return new Rect2(1161, 490, 373, 42);
	}

	protected Rect2 _ci_skill_upgrade()
	{
		return new Rect2(1161, 540, 373, 42);
	}

	protected Rect2 _ci_slot(int i)
	{
		var column = i % 2;
		var row = i / 2;
		return new Rect2(776.0f + column * 174.0f, 388.0f + row * 64.0f, 166.0f, 58.0f);
	}

	protected Rect2 _ci_relic_page_back()
	{
		return new Rect2(1050, 338, 24, 24);
	}

	protected Rect2 _ci_relic_page_next()
	{
		return new Rect2(1080, 338, 24, 24);
	}

	protected Rect2 _ci_skill_popup()
	{
		return new Rect2(540, 250, 840, 540);
	}

	protected Rect2 _ci_art_popup()
	{
		return new Rect2(540, 180, 840, 680);
	}

	protected Rect2 _ci_pop_close(Rect2 box)
	{
		return new Rect2(box.End.X - 184, box.Position.Y + 14, 40, 36);
	}

	protected Rect2 _ci_lineup_earlier()
	{
		return new Rect2(776, 770, 180, 44);
	}

	protected Rect2 _ci_lineup_later()
	{
		return new Rect2(976, 770, 180, 44);
	}

	protected Rect2 _ci_lineup_remove()
	{
		return new Rect2(776, 826, 380, 40);
	}

	protected Rect2 _ci_lineup_add()
	{
		return new Rect2(776, 776, 380, 52);
	}

	protected Rect2 _ci_lineup_summon()
	{
		return new Rect2(776, 770, 380, 52);
	}

	protected Rect2 _ci_art_upgrade()
	{
		return new Rect2(580, 630, 380, 56);
	}

	protected Rect2 _ci_art_equip()
	{
		return new Rect2(980, 630, 360, 56);
	}

	protected void _open_card_info(string id)
	{
		card_info_open = true;
		card_info_id = id;
		card_info_skill = false;
		card_info_artifact = "";
		card_info_artifact_page = 0;
		card_info_keyboard_focus = false;
		card_info_focus_index = 0;
		card_info_focus_return_valid = false;
		card_info_focus_return_index = 0;
		notice = "";
	}

	protected GdArray _ci_owned_relics()
	{
		var output = new GdArray();
		foreach (Variant artifact_value in GAME_STATE.ARTIFACTS)
		{
			var artifact = AsDictionary(artifact_value);
			var artifact_id = str(artifact["id"]);
			if (game.artifacts_owned.Contains(artifact_id))
				output.Add(artifact_id);
		}
		return output;
	}

	protected int _ci_set_pieces(string card_id, string set_name)
	{
		var count = 0;
		foreach (Variant artifact_value in GAME_STATE.ARTIFACTS)
		{
			var artifact = AsDictionary(artifact_value);
			var artifact_id = str(artifact["id"]);
			if (str(artifact.GetValueOrDefault("set", "")) == set_name
				&& str(game.equipment.GetValueOrDefault(artifact_id, "")) == card_id)
				count++;
		}
		return count;
	}

	protected int _fit_font_size(Font font, string value, float max_width, int preferred_size, int minimum_size = 9)
	{
		// Measure shared action/value labels before draw_string's width clipping can crop live text.
		var size = Mathf.Max(1, preferred_size);
		var floor_size = Mathf.Min(size, Mathf.Max(1, minimum_size));
		while (size > floor_size)
		{
			var measured_width = font.GetStringSize(value, HorizontalAlignment.Left, -1.0f, size).X;
			if (measured_width <= max_width)
				break;
			size--;
		}
		return size;
	}

	protected void _text_fit(Font font, string value, Rect2 rect, int preferred_size, int minimum_size, Color color,
		HorizontalAlignment alignment = HorizontalAlignment.Left)
	{
		var fitted_size = _fit_font_size(font, value, Mathf.Max(1.0f, rect.Size.X), preferred_size, minimum_size);
		_text(font, value, rect, fitted_size, color, alignment);
	}

	protected List<string> _split_text_token(Font font, string token, float max_width, int font_size)
	{
		// Keep long IDs/names readable when a single unspaced token exceeds its box.
		var chunks = new List<string>();
		var current = "";
		for (var character_index = 0; character_index < token.Length; character_index++)
		{
			var character = token.Substring(character_index, 1);
			var candidate = current + character;
			var measured_width = font.GetStringSize(candidate, HorizontalAlignment.Left, -1.0f, font_size).X;
			if (current != "" && measured_width > max_width)
			{
				chunks.Add(current);
				current = character;
			}
			else
				current = candidate;
		}
		if (current != "")
			chunks.Add(current);
		return chunks;
	}

	protected GdDictionary _wrap_text_layout(Font font, string value, float max_width, int font_size, int max_lines)
	{
		var lines = new GdArray();
		if (max_width <= 0.0f || font_size <= 0 || max_lines <= 0)
			return new GdDictionary { ["lines"] = lines, ["truncated"] = false };
		var current = "";
		var normalized_value = value.Replace("\n", " ").Replace("\t", " ");
		var words = normalized_value.Split(' ', StringSplitOptions.RemoveEmptyEntries);
		for (var word_index = 0; word_index < words.Length; word_index++)
		{
			var chunks = _split_text_token(font, words[word_index], max_width, font_size);
			for (var chunk_index = 0; chunk_index < chunks.Count; chunk_index++)
			{
				var chunk = chunks[chunk_index];
				if (chunk_index == 0 && current != "")
				{
					var candidate = current + " " + chunk;
					var candidate_width = font.GetStringSize(candidate, HorizontalAlignment.Left, -1.0f, font_size).X;
					if (candidate_width <= max_width)
						current = candidate;
					else
					{
						lines.Add(current);
						current = "";
						if (lines.Count >= max_lines)
							return new GdDictionary { ["lines"] = lines, ["truncated"] = true };
						current = chunk;
					}
				}
				else
					current = chunk;
				if (chunk_index < chunks.Count - 1)
				{
					lines.Add(current);
					current = "";
					if (lines.Count >= max_lines)
						return new GdDictionary { ["lines"] = lines, ["truncated"] = true };
				}
			}
		}
		if (current != "" && lines.Count < max_lines)
			lines.Add(current);
		return new GdDictionary { ["lines"] = lines, ["truncated"] = false };
	}

	protected void _text_wrap(Font font, string value, Rect2 rect, int font_size, Color color, int max_lines = 4)
	{
		// draw_string clips instead of wrapping; fit whole words and split only when
		// one unbroken token cannot fit. Cap line count by both height and the caller.
		if (rect.Size.X <= 0.0f || rect.Size.Y <= 0.0f || font_size <= 0 || max_lines <= 0)
			return;
		var line_step = font_size + 6.0f;
		var height_lines = Mathf.Max(1, Mathf.FloorToInt((rect.Size.Y + 6.0f) / line_step));
		var visible_lines = Mathf.Min(max_lines, height_lines);
		var layout = _wrap_text_layout(font, value, rect.Size.X, font_size, visible_lines);
		var lines = layout["lines"].AsGodotArray();
		if (layout["truncated"].AsBool() && !lines.IsEmpty())
		{
			var last_line = str(lines[lines.Count - 1]);
			var ellipsis_candidate = last_line + "…";
			var ellipsis_width = font.GetStringSize(ellipsis_candidate, HorizontalAlignment.Left, -1.0f, font_size).X;
			while (last_line != "" && ellipsis_width > rect.Size.X)
			{
				last_line = last_line.Substring(0, last_line.Length - 1);
				ellipsis_candidate = last_line + "…";
				ellipsis_width = font.GetStringSize(ellipsis_candidate, HorizontalAlignment.Left, -1.0f, font_size).X;
			}
			if (ellipsis_width <= rect.Size.X)
				lines[lines.Count - 1] = ellipsis_candidate;
		}
		for (var line_index = 0; line_index < lines.Count; line_index++)
		{
			var y = rect.Position.Y + line_index * line_step;
			var line_rect = new Rect2(rect.Position.X, y, rect.Size.X, line_step);
			_text(font, str(lines[line_index]), line_rect, font_size, color);
		}
	}
}

public partial class Desktop : Hub
{
	protected void _draw_card_info_window()
	{
		var unit = game.unit_by_id(card_info_id);
		if (unit.IsEmpty() || card_info_id == str(GAME_STATE.HERO["id"]))
		{
			card_info_open = false;
			return;
		}
		var id = card_info_id;
		var owned = game.owned.Contains(id);
		var selected = game.selected.Contains(id);
		var rarity = str(unit.GetValueOrDefault("rarity", "common"));
		var glow = RARITY_COLORS.GetValueOrDefault(rarity, RARITY_COLORS["common"]);
		DrawRect(new Rect2(0, 0, 1920, 1080), new Color(0.02f, 0.04f, 0.05f, 0.74f));
		var win = _ci_window();
		_draw_window_chrome(win, "CARD DETAILS - " + str(unit["name"]).ToUpperInvariant(), _ci_close());
		_draw_escape_hint(win, _ci_close());
		// Left: the card itself. Artwork is fitted to the real transparent well,
		// not the outer card bounds, so the metal frame always remains on top.
		var frame_rect = new Rect2(400, 230, 320, 440);
		var frame_key = "unit-" + rarity;
		var frame = CARD_FRAMES.GetValueOrDefault(frame_key, UNIT_FRAME);
		var portrait = _card_frame_aperture(frame_rect, frame_key);
		DrawRect(portrait, new Color("17282d"));
		_draw_art_cover(_unit_portrait(id), portrait);
		DrawTextureRect(frame, frame_rect, false);
		_draw_frame_beam(frame_rect, glow, _rarity_tier(rarity));
		var card_stats_panel = new Rect2(370, 682, 380, 178);
		_draw_modern_surface(card_stats_panel, new Color("0c1820", 0.97f), new Color(glow, 0.42f), 14, 1);
		DrawLine(new Vector2(card_stats_panel.Position.X + 18.0f, card_stats_panel.Position.Y + 1.0f),
			new Vector2(card_stats_panel.End.X - 18.0f, card_stats_panel.Position.Y + 1.0f), new Color(glow, 0.44f), 1.0f);
		_text(SANS, "STRENGTH", new Rect2(400, 694, 320, 16), 10, MUTED, HorizontalAlignment.Center);
		var modified_card = game.modified_card(unit);
		_text(SERIF_BOLD, $"{unit.GetValueOrDefault("strength", 0).AsInt32()} trained  →  {modified_card.GetValueOrDefault("strength", 0).AsInt32()} effective",
			new Rect2(370, 714, 380, 24), 15, TEAL, HorizontalAlignment.Center);
		_text(SANS, $"CARD RANK {game.card_rank(id)} / {game.CARD_RANK_MAX}  ·  DRILL LEVEL {game.unit_level(id) + 1}",
			new Rect2(400, 750, 320, 20), 11, GOLD, HorizontalAlignment.Center);
		var meta = str(unit["type"]).ToUpperInvariant();
		if (unit.ContainsKey("element"))
			meta += "  ·  " + str(unit["element"]).ToUpperInvariant();
		_text(SANS, meta, new Rect2(400, 780, 320, 18), 11, glow, HorizontalAlignment.Center);
		if (unit.ContainsKey("family"))
			_text(SANS, str(unit["family"]).ToUpperInvariant() + " FAMILY", new Rect2(400, 804, 320, 18), 11, MUTED, HorizontalAlignment.Center);
		_text(SANS, "RARITY", new Rect2(410, 826, 78, 18), 10, MUTED);
		_draw_rarity_stars(new Vector2(604, 835), rarity, 14.0f, 3.0f);

		// Right: name, skill, equipment collection and lineup controls.
		var detail_header = new Rect2(760, 222, 790, 88);
		_draw_modern_surface(detail_header, new Color("101f28", 0.96f), new Color("728791", 0.40f), 12, 1);
		DrawRect(new Rect2(detail_header.Position.X + 1.0f, detail_header.Position.Y + 16.0f,
			3.0f, detail_header.Size.Y - 32.0f), new Color(glow, 0.82f));
		_text_fit(SERIF_BOLD, str(unit["name"]), new Rect2(790, 234, 604, 38), 30, 18, owned ? INK : MUTED);
		var ownership_label = "SEALED";
		if (owned)
			ownership_label = selected ? $"IN LINEUP #{game.selected.IndexOf(id) + 1}" : "OWNED";
		var ownership_fill = !owned ? new Color("30291c", 0.94f) : selected ? new Color("15373d", 0.96f) : new Color("17262e", 0.96f);
		var ownership_border = !owned ? new Color(GOLD, 0.58f) : selected ? new Color(TEAL, 0.72f) : new Color("82949b", 0.52f);
		_draw_modern_surface(new Rect2(1410, 236, 126, 28), ownership_fill, ownership_border, 9, 1);
		var ownership_color = !owned ? new Color("ecd6a6") : selected ? new Color("9fe3dc") : new Color("c1cccd");
		_text_fit(SANS, ownership_label, new Rect2(1414, 243, 118, 15), 10, 8, ownership_color,
			HorizontalAlignment.Center);
		var line2 = rarity.ToUpperInvariant() + "  ·  " + str(unit["type"]).ToUpperInvariant();
		if (unit.ContainsKey("element"))
			line2 += "  ·  " + str(unit["element"]).ToUpperInvariant();
		if (unit.ContainsKey("family"))
			line2 += $"  ·  {str(unit["family"]).ToUpperInvariant()} FAMILY";
		_text(SANS, line2, new Rect2(760, 282, 790, 18), 12, glow);
		var equipment_panel = _ci_equipment_panel();
		_draw_box(equipment_panel, new Color("0b161b"), new Color(GOLD, 0.4f));
		_text(SERIF_BOLD, "EQUIPMENT COLLECTION", new Rect2(776, 338, 210, 20), 13, new Color("e4d5b2"));
		var relics = _ci_owned_relics();
		var relic_page_count = Mathf.Max(1, Mathf.CeilToInt((float)relics.Count / game.MAX_ARTIFACTS_PER_CARD));
		card_info_artifact_page = Mathf.Clamp(card_info_artifact_page, 0, relic_page_count - 1);
		var relic_page_start = card_info_artifact_page * game.MAX_ARTIFACTS_PER_CARD;
		_text_fit(SANS, $"EQUIPPED {game.equipped_count(id)} / {game.MAX_ARTIFACTS_PER_CARD}  ·  OWNED {relics.Count}",
			new Rect2(776, 361, 250, 16), 10, 8, MUTED);
		var can_relic_page_back = card_info_artifact_page > 0;
		var can_relic_page_next = card_info_artifact_page < relic_page_count - 1;
		_draw_box(_ci_relic_page_back(), can_relic_page_back ? new Color("294044") : new Color("111b20"),
			new Color(GOLD, can_relic_page_back ? 0.7f : 0.2f));
		_draw_box(_ci_relic_page_next(), can_relic_page_next ? new Color("294044") : new Color("111b20"),
			new Color(GOLD, can_relic_page_next ? 0.7f : 0.2f));
		_text(SANS, $"{card_info_artifact_page + 1} / {relic_page_count}",
			new Rect2(991, 342, 52, 16), 9, MUTED, HorizontalAlignment.Center);
		_text(SANS, "‹", _ci_relic_page_back(), 15, can_relic_page_back ? GOLD : MUTED, HorizontalAlignment.Center);
		_text(SANS, "›", _ci_relic_page_next(), 15, can_relic_page_next ? GOLD : MUTED, HorizontalAlignment.Center);
		DrawLine(new Vector2(equipment_panel.Position.X + 16.0f, 382.0f),
			new Vector2(equipment_panel.End.X - 16.0f, 382.0f), new Color("91a5ab", 0.22f), 1.0f);
		_draw_card_info_window_remainder(id, unit, owned, selected, rarity, glow, relics, relic_page_start, equipment_panel);
	}
}

public partial class Desktop : Hub
{
	protected void _draw_card_info_window_remainder(string id, GdDictionary unit, bool owned, bool selected,
		string rarity, Color glow, GdArray relics, int relic_page_start, Rect2 equipment_panel)
	{
		for (var i = 0; i < game.MAX_ARTIFACTS_PER_CARD; i++)
		{
			var slot = _ci_slot(i);
			var relic_index = relic_page_start + i;
			if (relic_index < relics.Count)
			{
				var aid = str(relics[relic_index]);
				var art = game.artifact_by_id(aid);
				var art_rarity = str(art.GetValueOrDefault("rarity", "common"));
				var owner_id = str(game.equipment.GetValueOrDefault(aid, ""));
				var on_card = owner_id == id;
				var ownership_line = on_card ? "EQUIPPED HERE" : (owner_id != "" ? "EQUIPPED ELSEWHERE" : "OWNED  ·  READY");
				var border = new Color(RARITY_COLORS.GetValueOrDefault(art_rarity, GOLD), _hovered(slot) ? 0.85f : 0.52f);
				if (card_info_artifact == aid)
					border = new Color(GOLD, 0.95f);
				_draw_box(slot, new Color("101a20"), border);
				DrawTextureRect(_relic_icon(aid, ICONS["forge"]),
					new Rect2(slot.Position + new Vector2(5, 8), new Vector2(42, 42)), false);
				var level = game.upgrades.GetValueOrDefault(aid, 0).AsInt32();
				var name_width = level == 0 ? 106.0f : 78.0f;
				_text_fit(SANS, str(art.GetValueOrDefault("name", "Unknown Relic")),
					new Rect2(slot.Position.X + 52, slot.Position.Y + 8, name_width, 18), 11, 8, INK);
				_text_fit(SANS, ownership_line, new Rect2(slot.Position.X + 52, slot.Position.Y + 34, 106, 14),
					9, 7, on_card ? TEAL : (owner_id == "" ? GOLD : MUTED));
				if (level > 0)
				{
					DrawRect(new Rect2(slot.End.X - 27, slot.Position.Y + 5, 22, 16), new Color("071115", 0.92f));
					_text(SANS, $"+{level}", new Rect2(slot.End.X - 27, slot.Position.Y + 6, 22, 14), 8, GOLD, HorizontalAlignment.Center);
				}
			}
			else
			{
				_draw_box(slot, new Color("0a1216"), new Color(GOLD, _hovered(slot) ? 0.42f : 0.2f));
				_text(SANS, "+", new Rect2(slot.Position.X + 5, slot.Position.Y + 8, 36, 38), 22, new Color(GOLD, 0.5f), HorizontalAlignment.Center);
				_text(SANS, "EMPTY", new Rect2(slot.Position.X + 48, slot.Position.Y + 8, 108, 16), 10, MUTED);
				_text_fit(SANS, "BUY OR FIND A RELIC", new Rect2(slot.Position.X + 48, slot.Position.Y + 30, 108, 14),
					9, 7, new Color(MUTED, 0.8f));
			}
		}
		_text_fit(SANS, "Inspect a relic for its effect, set bonus, and actions.",
			new Rect2(776, 590, 338, 24), 10, 8, MUTED);

		var progression_panel = _ci_progression_panel();
		_draw_box(progression_panel, new Color("0b161b"), new Color(GOLD, 0.4f));
		_text(SERIF_BOLD, "SKILL & PROGRESSION", new Rect2(1161, 338, 373, 20), 13, new Color("e4d5b2"));
		var sbox = _ci_skill_box();
		_draw_box(sbox, new Color("101a20"), new Color(GOLD, _hovered(sbox) ? 0.75f : 0.4f));
		var skill = game.skill_for(unit);
		var sname = str(skill["name"]);
		if (SKILL_ICON_PATHS.ContainsKey(sname))
		{
			var skill_icon_path = str(SKILL_ICON_PATHS[sname]);
			DrawTextureRect(_lazy_texture(skill_icon_path, ICONS["forge"]),
				new Rect2(sbox.Position + new Vector2(12, 14), new Vector2(46, 46)), false);
		}
		else if (str(skill.GetValueOrDefault("element", "")) != "" && ICONS.ContainsKey(str(skill["element"])))
		{
			DrawTextureRect(ICONS[str(skill["element"])],
				new Rect2(sbox.Position + new Vector2(12, 14), new Vector2(46, 46)), false);
		}
		_text_fit(SANS, $"SKILL  ·  {sname}  ·  LEVEL {game.card_skill_level(id)} / {game.CARD_SKILL_MAX_LEVEL}",
			new Rect2(sbox.Position.X + 68, sbox.Position.Y + 12, 292, 20), 12, 9, GOLD);
		_text_fit(SANS, game.card_skill_effect_summary(id),
			new Rect2(sbox.Position.X + 68, sbox.Position.Y + 38, 292, 32), 12, 9, TEAL);
		var pips = "";
		for (var p = 0; p < game.passive_slots(rarity); p++)
			pips += "●";
		for (var p = 0; p < 3 - game.passive_slots(rarity); p++)
			pips += "○";
		_text_fit(SANS, "PASSIVE SLOTS  " + pips, new Rect2(sbox.Position.X + 12, sbox.Position.Y + 86, 185, 16),
			10, 8, MUTED);
		_text(SANS, "DETAILS ›", new Rect2(sbox.Position.X + 222, sbox.Position.Y + 86, 138, 16),
			10, _hovered(sbox) ? GOLD : MUTED, HorizontalAlignment.Right);
		var rank_cost = game.card_rank_upgrade_cost(id);
		var rank_label = rank_cost < 0 ? "RANK MAX" : $"RANK {game.card_rank(id)}  →  {game.card_rank(id) + 1}  ·  {rank_cost} COINS";
		if (!owned)
			rank_label = "OWN TO UPGRADE RANK";
		_draw_button(_ci_rank_upgrade(), rank_label, owned && rank_cost >= 0 && game.coins >= rank_cost);
		var skill_cost = game.card_skill_upgrade_cost(id);
		var skill_label = "NO INNATE SKILL";
		if (game.card_has_innate_skill(id))
			skill_label = skill_cost < 0 ? "SKILL MAX" : $"SKILL {game.card_skill_level(id)}  →  {game.card_skill_level(id) + 1}  ·  {skill_cost} COINS";
		if (!owned)
			skill_label = "OWN TO TRAIN SKILL";
		_draw_button(_ci_skill_upgrade(), skill_label, owned && skill_cost >= 0 && game.coins >= skill_cost);
		_text_fit(SANS, "Rank raises strength; skill training improves its innate effect.",
			new Rect2(1161, 596, 373, 24), 11, 9, MUTED);
		_draw_box(new Rect2(760, 716, 790, 164), new Color("0b161b"), new Color(GOLD, 0.4f));
		if (!owned)
		{
			_text(SANS, "SEALED — AVAILABLE THROUGH THE SUMMON RITE", new Rect2(776, 738, 758, 18), 12, MUTED);
			_draw_button(_ci_lineup_summon(), "OPEN SUMMON RITE", true);
		}
		else if (selected)
		{
			_text(SANS, $"IN LINEUP AS #{game.selected.IndexOf(id) + 1} OF 8", new Rect2(776, 738, 758, 18), 13, GOLD);
			_draw_button(_ci_lineup_earlier(), "‹ EARLIER", false);
			_draw_button(_ci_lineup_later(), "LATER ›", false);
			_draw_button(_ci_lineup_remove(), "REMOVE FROM LINEUP", false);
		}
		else
		{
			_text(SANS, $"NOT IN LINEUP  ·  {game.selected.Count} / 8 SELECTED", new Rect2(776, 742, 758, 18), 13, MUTED);
			_draw_button(_ci_lineup_add(), "ADD TO LINEUP", true);
		}
		_text_fit(SANS, "TAB / D-PAD FOCUS  ·  ENTER / A SELECT  ·  ESC / B BACK",
			new Rect2(372, 894, 360, 18), 9, 8, MUTED, HorizontalAlignment.Center);
		if (notice != "")
			_text_fit(SANS, notice, new Rect2(760, 894, 790, 20), 12, 9, new Color("e6ad94"));
		if (card_info_skill)
			_draw_card_info_skill();
		if (card_info_artifact != "")
			_draw_card_info_artifact();
		_draw_card_info_keyboard_focus();
	}
}

public partial class Desktop : Hub
{
	protected void _draw_card_info_skill()
	{
		var unit = game.unit_by_id(card_info_id);
		if (unit.IsEmpty())
		{
			card_info_skill = false;
			return;
		}
		var rarity = str(unit.GetValueOrDefault("rarity", "common"));
		var glow = RARITY_COLORS.GetValueOrDefault(rarity, RARITY_COLORS["common"]);
		var skill = game.skill_for(unit);
		var sname = str(skill["name"]);
		var box = _ci_skill_popup();
		DrawRect(new Rect2(0, 0, 1920, 1080), new Color(0.01f, 0.02f, 0.03f, 0.5f));
		_draw_window_chrome(box, "SKILL DETAIL", _ci_pop_close(box));
		_draw_escape_hint(box, _ci_pop_close(box));
		var icon_plate = new Rect2(box.Position.X + 40, box.Position.Y + 70, 128, 128);
		_draw_box(icon_plate, new Color("0a1419"), new Color(glow, 0.7f));
		if (SKILL_ICON_PATHS.ContainsKey(sname))
		{
			var skill_icon_path = str(SKILL_ICON_PATHS[sname]);
			DrawTextureRect(_lazy_texture(skill_icon_path, ICONS["forge"]),
				new Rect2(icon_plate.Position + new Vector2(14, 14), new Vector2(100, 100)), false);
		}
		else if (str(skill.GetValueOrDefault("element", "")) != "" && ICONS.ContainsKey(str(skill["element"])))
		{
			DrawTextureRect(ICONS[str(skill["element"])],
				new Rect2(icon_plate.Position + new Vector2(14, 14), new Vector2(100, 100)), false);
		}
		else
			_text(SANS, "?", new Rect2(icon_plate.Position.X, icon_plate.Position.Y + 26, 128, 70), 48, MUTED, HorizontalAlignment.Center);
		_text(SERIF_BOLD, sname, new Rect2(box.Position.X + 196, box.Position.Y + 78, 580, 36), 28, INK);
		var chip = str(skill.GetValueOrDefault("element", "")).ToUpperInvariant();
		if (chip == "")
			chip = "PASSIVE";
		else
			chip += " SKILL";
		_text(SANS, chip, new Rect2(box.Position.X + 196, box.Position.Y + 126, 580, 20), 13, glow);
		_text(SANS, $"INNATE  ·  {rarity.ToUpperInvariant()} CARD",
			new Rect2(box.Position.X + 196, box.Position.Y + 156, 580, 18), 11, MUTED);
		_text_wrap(SANS, game.card_skill_effect_summary(card_info_id),
			new Rect2(box.Position.X + 40, box.Position.Y + 240, 760, 120), 17, INK, 4);
		DrawRect(new Rect2(box.Position.X + 40, box.Position.Y + 350, 760, 1), new Color(GOLD, 0.3f));
		var level_line = $"CARD SKILL LEVEL  {game.card_skill_level(card_info_id)} / {game.CARD_SKILL_MAX_LEVEL}  ·  UPGRADE FROM CARD DETAIL";
		if (sname == "NONE")
			level_line = "NO INNATE SKILL  ·  SKILL UPGRADES UNAVAILABLE";
		_text(SANS, level_line, new Rect2(box.Position.X + 40, box.Position.Y + 372, 760, 18), 12, MUTED);
		var pips = "";
		for (var p = 0; p < game.passive_slots(rarity); p++)
			pips += "●";
		for (var p = 0; p < 3 - game.passive_slots(rarity); p++)
			pips += "○";
		_text(SANS, "PASSIVE SLOTS  " + pips + "   ·   EQUIPMENT FILLS THEM",
			new Rect2(box.Position.X + 40, box.Position.Y + 404, 760, 18), 12, TEAL);
		if (sname == "NONE")
			_text(SANS, "This card relies on relics for extra power.",
				new Rect2(box.Position.X + 40, box.Position.Y + 448, 760, 18), 12, MUTED);
		_text_fit(SANS, "TAB / D-PAD FOCUS  ·  ENTER / A SELECT  ·  ESC / B BACK",
			new Rect2(box.Position.X + 40, box.End.Y - 26.0f, 760, 16), 9, 8, MUTED,
			HorizontalAlignment.Center);
	}

	protected void _draw_card_info_artifact()
	{
		var aid = card_info_artifact;
		var art = game.artifact_by_id(aid);
		var unit = game.unit_by_id(card_info_id);
		if (art.IsEmpty() || unit.IsEmpty())
		{
			card_info_artifact = "";
			return;
		}
		var box = _ci_art_popup();
		DrawRect(new Rect2(0, 0, 1920, 1080), new Color(0.01f, 0.02f, 0.03f, 0.5f));
		_draw_window_chrome(box, "RELIC DETAIL", _ci_pop_close(box));
		_draw_escape_hint(box, _ci_pop_close(box));
		var art_rarity = str(art.GetValueOrDefault("rarity", "common"));
		var glow = RARITY_COLORS.GetValueOrDefault(art_rarity, RARITY_COLORS["common"]);
		var on_card = str(game.equipment.GetValueOrDefault(aid, "")) == card_info_id;
		var level = game.upgrades.GetValueOrDefault(aid, 0).AsInt32();
		var cost = game.upgrade_cost(aid);
		var icon_plate = new Rect2(box.Position.X + 40, box.Position.Y + 64, 140, 140);
		_draw_box(icon_plate, new Color("0a1419"), new Color(glow, 0.7f));
		DrawTextureRect(_relic_icon(aid, ICONS["forge"]),
			new Rect2(icon_plate.Position + new Vector2(15, 15), new Vector2(110, 110)), false);
		_text(SERIF_BOLD, str(art["name"]), new Rect2(box.Position.X + 210, box.Position.Y + 70, 580, 34), 26, INK);
		_text(SANS, art_rarity.ToUpperInvariant() + " RELIC  ·  SET " + str(art.GetValueOrDefault("set", "")).ToUpperInvariant(),
			new Rect2(box.Position.X + 210, box.Position.Y + 112, 580, 18), 12, glow);
		_text_wrap(SANS, game.artifact_effect_label(art, level),
			new Rect2(box.Position.X + 210, box.Position.Y + 144, 580, 60), 15, TEAL, 3);
		_text(SANS, "UPGRADE LEVEL", new Rect2(box.Position.X + 40, box.Position.Y + 236, 300, 16), 11, MUTED);
		_text(SERIF_BOLD, $"+{level}", new Rect2(box.Position.X + 40, box.Position.Y + 258, 90, 40), 32, GOLD);
		for (var p = 0; p < game.MAX_UPGRADE; p++)
		{
			var pip = new Rect2(box.Position.X + 140.0f + p * 34.0f, box.Position.Y + 268, 26, 26);
			var pip_active = p < level;
			_draw_modern_surface(pip, pip_active ? new Color("594624") : new Color("101d25"),
				new Color(GOLD, pip_active ? 0.78f : 0.34f), 8, 1);
			if (pip_active)
				DrawCircle(pip.GetCenter(), 3.0f, new Color("fff0c6", 0.88f));
		}
		_text(SANS, $"MAX +{game.MAX_UPGRADE}", new Rect2(box.Position.X + 260, box.Position.Y + 268, 300, 20), 12, MUTED);
		DrawRect(new Rect2(box.Position.X + 40, box.Position.Y + 320, 760, 1), new Color(GOLD, 0.3f));
		var set_name = str(art.GetValueOrDefault("set", ""));
		var pieces = _ci_set_pieces(card_info_id, set_name);
		_text(SANS, $"SET  ·  {set_name.ToUpperInvariant()}  ·  {pieces} WORN ON THIS CARD",
			new Rect2(box.Position.X + 40, box.Position.Y + 340, 760, 18), 13, glow);
		var set_label = game.set_ability_label(set_name, pieces);
		if (set_label != "")
			_text(SANS, set_label, new Rect2(box.Position.X + 40, box.Position.Y + 368, 760, 18), 13, TEAL);
		else
			_text(SANS, "Wear two pieces of this set on one card to activate its bonus.",
				new Rect2(box.Position.X + 40, box.Position.Y + 368, 760, 18), 12, MUTED);
		if (on_card)
			_text(SANS, "EQUIPPED ON THIS CARD", new Rect2(box.Position.X + 40, box.Position.Y + 410, 760, 18), 13, GOLD);
		else if (str(game.equipment.GetValueOrDefault(aid, "")) != "")
		{
			var owner = game.unit_by_id(str(game.equipment.GetValueOrDefault(aid, "")));
			_text(SANS, $"EQUIPPED ON  {str(owner.GetValueOrDefault("name", "another card")).ToUpperInvariant()}",
				new Rect2(box.Position.X + 40, box.Position.Y + 410, 760, 18), 13, MUTED);
		}
		else
			_text(SANS, "IN COLLECTION  ·  NOT EQUIPPED", new Rect2(box.Position.X + 40, box.Position.Y + 410, 760, 18), 13, MUTED);
		var afford = cost >= 0 && game.coins >= cost;
		_draw_button(_ci_art_upgrade(), cost >= 0 ? $"UPGRADE  ·  {cost} COINS" : "MAX LEVEL", cost >= 0 && afford);
		var can_equip = game.owned.Contains(card_info_id) || on_card;
		var equip_label = on_card ? "UNEQUIP" : (can_equip ? "EQUIP" : "OWN CARD FIRST");
		_draw_button(_ci_art_equip(), equip_label, can_equip);
		if (cost >= 0)
			_text(SANS, $"COST {cost} COINS  ·  YOU HOLD {game.coins}",
				new Rect2(box.Position.X + 40, box.Position.Y + 528, 760, 18), 12, afford ? GOLD : new Color("e6ad94"));
		else
			_text(SANS, "THIS RELIC IS AT MAXIMUM LEVEL", new Rect2(box.Position.X + 40, box.Position.Y + 528, 760, 18), 12, MUTED);
		_text_fit(SANS, "TAB / D-PAD FOCUS  ·  ENTER / A SELECT  ·  ESC / B BACK",
			new Rect2(box.Position.X + 40, box.End.Y - 26.0f, 760, 16), 9, 8, MUTED,
			HorizontalAlignment.Center);
	}
}

public partial class Desktop : Hub
{
	protected void _desktop_card_info_click(Vector2 pos)
	{
		// Sub-popup: relic detail (topmost layer).
		if (card_info_artifact != "")
		{
			var box = _ci_art_popup();
			if (_ci_pop_close(box).HasPoint(pos) || !box.HasPoint(pos))
			{
				card_info_artifact = "";
				return;
			}
			var aid = card_info_artifact;
			if (_ci_art_upgrade().HasPoint(pos))
			{
				var cost = game.upgrade_cost(aid);
				if (cost < 0)
					notice = "This relic is at maximum level.";
				else if (game.upgrade_artifact(aid))
				{
				notice = $"Relic upgraded to +{game.upgrades.GetValueOrDefault(aid, 0).AsInt32()}.";
					_fx_page_spend(_ci_art_upgrade().GetCenter(), cost, 4);
					_fx_page_reward(_ci_art_upgrade().GetCenter(), GOLD, "gold");
				}
				else if (!game.last_save_ok)
					notice = "Could not save; upgrade unchanged.";
				else
					notice = "Not enough coins. Win battles to earn more.";
				return;
			}
			if (_ci_art_equip().HasPoint(pos))
			{
				var was_equipped = str(game.equipment.GetValueOrDefault(aid, "")) == card_info_id;
				if (!game.owned.Contains(card_info_id) && !was_equipped)
				{
					notice = "Add this unit to your collection before equipping relics.";
					return;
				}
				if (game.toggle_artifact(aid, card_info_id))
				{
					notice = game.last_save_ok ? "Equipment saved." : "Could not save on this device.";
					if (was_equipped)
						_fx_page_ping(_ci_art_equip().GetCenter(), new Color("b9c7c1"), 96.0f);
					else
						_fx_page_reward(_ci_art_equip().GetCenter(), new Color("8fd0c4"), "teal");
				}
				else if (!game.last_save_ok)
					notice = "Could not save; equipment unchanged.";
				else
					notice = "This card has no free relic slots.";
				return;
			}
			return;
		}
		// Sub-popup: skill detail.
		if (card_info_skill)
		{
			var sbox = _ci_skill_popup();
			if (_ci_pop_close(sbox).HasPoint(pos) || !sbox.HasPoint(pos))
				card_info_skill = false;
			return;
		}
		// Base window: close on X or outside; everything else stays inside.
		if (_ci_close().HasPoint(pos) || !_ci_window().HasPoint(pos))
		{
			card_info_open = false;
			return;
		}
		if (_ci_rank_upgrade().HasPoint(pos))
		{
			var rank_cost = game.card_rank_upgrade_cost(card_info_id);
			var rank_result = game.upgrade_card_rank(card_info_id);
			if (rank_result.GetValueOrDefault("ok", false).AsBool())
			{
				notice = $"Card rank increased to {rank_result.GetValueOrDefault("rank", 1).AsInt32()}.";
				_fx_page_spend(_ci_rank_upgrade().GetCenter(), rank_cost, 4);
				_fx_page_reward(_ci_rank_upgrade().GetCenter(), GOLD, "gold");
			}
			else
				notice = str(rank_result.GetValueOrDefault("error", "Card rank could not be upgraded."));
			QueueRedraw();
			return;
		}
		if (_ci_skill_upgrade().HasPoint(pos))
		{
			var skill_cost = game.card_skill_upgrade_cost(card_info_id);
			var skill_result = game.upgrade_card_skill(card_info_id);
			if (skill_result.GetValueOrDefault("ok", false).AsBool())
			{
				notice = $"Card skill increased to level {skill_result.GetValueOrDefault("level", 0).AsInt32()}.";
				_fx_page_spend(_ci_skill_upgrade().GetCenter(), skill_cost, 4);
				_fx_page_reward(_ci_skill_upgrade().GetCenter(), TEAL, "teal");
			}
			else
				notice = str(skill_result.GetValueOrDefault("error", "Card skill could not be upgraded."));
			QueueRedraw();
			return;
		}
		if (_ci_skill_box().HasPoint(pos))
		{
			var skill_parent_targets = _card_info_focus_targets();
			card_info_focus_return_index = skill_parent_targets.IndexOf(_ci_skill_box());
			card_info_focus_return_valid = card_info_focus_return_index >= 0;
			card_info_skill = true;
			notice = "";
			_fx_page_ping(_ci_skill_box().GetCenter(), TEAL, 112.0f);
			return;
		}
		var relics = _ci_owned_relics();
		var relic_page_count = Mathf.Max(1, Mathf.CeilToInt((float)relics.Count / game.MAX_ARTIFACTS_PER_CARD));
		if (_ci_relic_page_back().HasPoint(pos))
		{
			card_info_artifact_page = Mathf.Max(0, card_info_artifact_page - 1);
			return;
		}
		if (_ci_relic_page_next().HasPoint(pos))
		{
			card_info_artifact_page = Mathf.Min(relic_page_count - 1, card_info_artifact_page + 1);
			return;
		}
		var relic_page_start = card_info_artifact_page * game.MAX_ARTIFACTS_PER_CARD;
		for (var i = 0; i < game.MAX_ARTIFACTS_PER_CARD; i++)
		{
			if (_ci_slot(i).HasPoint(pos))
			{
				var relic_index = relic_page_start + i;
				if (relic_index < relics.Count)
				{
					var relic_parent_targets = _card_info_focus_targets();
					card_info_focus_return_index = relic_parent_targets.IndexOf(_ci_slot(i));
					card_info_focus_return_valid = card_info_focus_return_index >= 0;
					card_info_artifact = str(relics[relic_index]);
					notice = "";
					_fx_page_ping(_ci_slot(i).GetCenter(), GOLD, 96.0f);
				}
				else
					notice = "This inventory tile is empty. Find a relic in the Market or on a dungeon road.";
				return;
			}
		}
		if (!game.owned.Contains(card_info_id))
		{
			if (_ci_lineup_summon().HasPoint(pos))
			{
				card_info_open = false;
				_navigate("summon");
				notice = "Seek sealed units at the Summon rite.";
			}
			return;
		}
		var id = card_info_id;
		if (game.selected.Contains(id))
		{
			if (_ci_lineup_earlier().HasPoint(pos))
			{
				if (game.move_unit(id, -1))
				{
					notice = "Lineup order saved.";
					var moved_to = game.selected.IndexOf(id);
					if (moved_to >= 0)
						_fx_page_ping(_deck_grid_rect(moved_to).GetCenter(), TEAL, 118.0f);
				}
				else
					notice = game.last_save_ok ? "Already at the front of the lineup." : "Could not save; lineup unchanged.";
				return;
			}
			if (_ci_lineup_later().HasPoint(pos))
			{
				if (game.move_unit(id, 1))
				{
					notice = "Lineup order saved.";
					var moved_to = game.selected.IndexOf(id);
					if (moved_to >= 0)
						_fx_page_ping(_deck_grid_rect(moved_to).GetCenter(), TEAL, 118.0f);
				}
				else
					notice = game.last_save_ok ? "Already at the end of the lineup." : "Could not save; lineup unchanged.";
				return;
			}
			if (_ci_lineup_remove().HasPoint(pos))
			{
				if (game.toggle_unit(id))
				{
					notice = game.last_save_ok ? "Lineup saved." : "Could not save on this device.";
					_fx_page_ping(_ci_lineup_remove().GetCenter(), new Color("b9c7c1"), 104.0f);
				}
				else
					notice = "Could not save; lineup unchanged.";
				return;
			}
		}
		else if (_ci_lineup_add().HasPoint(pos))
		{
			if (game.toggle_unit(id))
			{
				notice = game.last_save_ok ? "Lineup saved." : "Could not save on this device.";
				var unit_slot = game.selected.IndexOf(id);
				var feedback_point = _ci_lineup_add().GetCenter();
				if (unit_slot >= 0)
					feedback_point = _deck_grid_rect(unit_slot).GetCenter();
				_fx_page_reward(feedback_point, TEAL, "teal");
			}
			else
				notice = game.last_save_ok ? "Remove a unit before adding another." : "Could not save; lineup unchanged.";
			return;
		}
	}

	protected float _deck_k(float delay)
	{
		// First-entry stagger (oil-ui): hero leads, cards follow at 60ms steps.
		// Reduced motion or a non-deck visit lands everything instantly.
		if (game.reduced_motion || deck_entrance < 0.0f)
			return 1.0f;
		return Mathf.Ease(Mathf.Clamp((elapsed - deck_entrance - delay) / 0.3f, 0.0f, 1.0f), -1.6f);
	}
}

// UNVERIFIED PORT of scripts/desktop.gd
// Source: lines 4830-6281 of 12431
// Chunk: D8+D9
// Actual source budget used: 1452/1500 lines.
// Godot drawing, resource, dynamic collection, game-state, and visual mappings remain unverified.
public partial class Desktop : Hub
{
	protected bool _deck_push(Rect2 rect, float k, string key, bool allow_hover = true)
	{
		// Actionable cards grow slightly on hover. Static profile art can opt out.
		var target = 1.0f;
		if (allow_hover && k >= 0.999f && _hovered(rect))
			target = 1.045f;
		var cur = deck_hover_scales.GetValueOrDefault(key, 1.0f).AsSingle();
		cur = Mathf.Lerp(cur, target, 1.0f - Mathf.Exp(-deck_draw_dt * 16.0f));
		deck_hover_scales[key] = cur;
		var s = (0.94f + 0.06f * k) * cur;
		var dy = (1.0f - k) * 26.0f;
		if (Mathf.Abs(s - 1.0f) < 0.002f && Mathf.Abs(dy) < 0.01f)
			return false;
		var c = rect.GetCenter();
		// Compose this local transform with the page transform to avoid a hover jump.
		var page_origin = PAGE_CENTER_OFFSET + new Vector2(_transition_content_offset(), 0.0f);
		DrawSetTransform(page_origin + c * (1.0f - s) + new Vector2(0, dy), 0.0f, new Vector2(s, s));
		return true;
	}

	protected void _deck_pop(bool pushed)
	{
		if (pushed)
			DrawSetTransform(PAGE_CENTER_OFFSET + new Vector2(_transition_content_offset(), 0));
	}

	protected int _rarity_tier(string rarity)
	{
		var order = new[] { "common", "uncommon", "rare", "epic", "legendary" };
		return Array.IndexOf(order, rarity.ToLowerInvariant()) + 1;
	}

	protected void _draw_frame_beam(Rect2 rect, Color color, int tier)
	{
		if (tier < 1 || fx == null)
			return;
		fx.FrameBeam(rect, color, tier, GetCanvasTransform());
	}

	protected void _deck_gloss(Rect2 rect)
	{
		if (game.reduced_motion || !_hovered(rect))
			return;
		var mouse = GetLocalMousePosition();
		if (page_draw_active)
			mouse -= PAGE_CENTER_OFFSET;
		var n = Mathf.Clamp((mouse.X - rect.GetCenter().X) / (rect.Size.X * 0.5f), -1.0f, 1.0f);
		var band_x = rect.GetCenter().X + n * rect.Size.X * 0.3f - 24.0f;
		DrawRect(new Rect2(band_x, rect.Position.Y, 48.0f, rect.Size.Y), new Color(1, 1, 1, 0.045f));
		var edge_x = n > 0.0f ? rect.End.X : rect.Position.X;
		DrawLine(new Vector2(edge_x, rect.Position.Y), new Vector2(edge_x, rect.End.Y), new Color(GOLD, 0.45f), 2.0f);
	}

	protected void _draw_desktop_deck()
	{
		var deck_backdrop = _lazy_texture(DECK_ARCHIVE_BACKDROP_PATH, WORLD_WILDS);
		_draw_page_backdrop(deck_backdrop, false);
		deck_draw_dt = deck_last_draw_t >= 0.0f ? Mathf.Max(0.001f, elapsed - deck_last_draw_t) : 0.016f;
		deck_last_draw_t = elapsed;
		if (fx != null)
			fx.SetShimmer(new Rect2(), null, false);

		var coll = _deck_filtered_units();
		var page_count = _deck_page_count(coll);
		deck_page = Mathf.Clamp(deck_page, 0, page_count - 1);
		var start = deck_page * COLL_PAGE;
		var sealed_count = 0;
		if (deck_kind != "hero")
		{
			foreach (Variant unit_value in game.all_units())
			{
				var unit = AsDictionary(unit_value);
				if (deck_filter != "all" && str(unit["type"]) != deck_filter)
					continue;
				if (!game.owned.Contains(str(unit["id"])))
					sealed_count++;
			}
		}

		_draw_modern_surface(DECK_COLLECTION_PANEL, new Color("09151d", 0.88f), new Color("748992", 0.42f), 18, 1);
		_draw_modern_surface(DECK_COLLECTION_HEADER, new Color("14242d", 0.98f), new Color("718790", 0.48f), 11, 1);
		_text(SERIF_BOLD, "COLLECTION", new Rect2(218, 160, 148, 24), 15, new Color("e6d6b2"));
		_text_fit(SANS, $"{coll.Count} CARDS  ·  {sealed_count} SEALED", new Rect2(374, 163, 500, 18), 11, 9, new Color("aab9bd"));
		_text(SANS, $"PAGE {deck_page + 1} / {page_count}", new Rect2(1242, 165, 144, 16), 10, MUTED, HorizontalAlignment.Right);
		_draw_button(DECK_COLL_PAGE_BACK_RECT, "‹", deck_page > 0);
		_draw_button(DECK_COLL_PAGE_NEXT_RECT, "›", deck_page < page_count - 1);
		_draw_deck_filters();

		var visible_count = Mathf.Min(COLL_PAGE, Mathf.Max(0, coll.Count - start));
		for (var slot = 0; slot < visible_count; slot++)
		{
			var card_rect = _deck_coll_rect(slot);
			var s_k = _deck_k(0.55f + 0.025f * slot);
			var item = AsDictionary(coll[start + slot]);
			var s_pushed = _deck_push(card_rect, s_k, "coll:" + str(item["id"]));
			_draw_coll_card(item, card_rect);
			_deck_gloss(card_rect);
			_deck_pop(s_pushed);
		}

		var hero_pushed = _deck_push(HERO_PANEL, _deck_k(0.0f), "hero", false);
		_draw_deck_hero();
		_deck_pop(hero_pushed);

		_draw_modern_surface(DECK_LINEUP_PANEL, new Color("09151d", 0.88f), new Color("748992", 0.42f), 16, 1);
		_draw_modern_surface(DECK_LINEUP_HEADER, new Color("14242d", 0.98f), new Color("718790", 0.44f), 10, 1);
		_text(SANS, "FORMATION", new Rect2(218, 811, 220, 18), 11, new Color("8bd7d9"));
		var ready = game.deck_ready();
		var lineup_status = ready
			? $"READY FOR BATTLE  ·  {game.selected.Count} / 8 UNITS"
			: $"SELECT EXACTLY EIGHT  ·  {game.selected.Count} / 8";
		_text_fit(SANS, lineup_status, new Rect2(460, 811, 620, 18), 11, 9,
			ready ? new Color("8fd9d3") : new Color("e59c84"));
		_draw_button(DECK_VIEW_ARTIFACTS_RECT, "EQUIP RELICS  ·  E", false);
		_draw_button(DECK_VIEW_CAMPAIGN_RECT, "VIEW CAMPAIGN", true);

		var lineup = _deck_lineup();
		for (var slot = 0; slot < 8; slot++)
		{
			var rect = _deck_grid_rect(slot);
			var k = _deck_k(0.12f + 0.06f * slot);
			var pushed = false;
			if (slot < lineup.Count)
			{
				var unit = AsDictionary(lineup[slot]);
				pushed = _deck_push(rect, k, "grid:" + str(unit["id"]));
				_draw_deck_card(unit, rect);
				_deck_gloss(rect);
			}
			else
			{
				pushed = _deck_push(rect, k, $"empty:{slot}");
				_draw_modern_surface(rect, new Color("0c171e", 0.88f), new Color("73858d", 0.35f), 10, 1);
				DrawLine(new Vector2(rect.Position.X + 12.0f, rect.Position.Y + 2.0f),
					new Vector2(rect.End.X - 12.0f, rect.Position.Y + 2.0f), new Color("8da0a5", 0.42f), 1.0f);
				_text(SANS, "+", new Rect2(rect.Position.X, rect.Position.Y + 18.0f, rect.Size.X, 30.0f),
					22, new Color("a8b7bb", 0.62f), HorizontalAlignment.Center);
				_text_fit(SANS, "OPEN SLOT", new Rect2(rect.Position.X + 6.0f, rect.Position.Y + 51.0f,
					rect.Size.X - 12.0f, 16.0f), 9, 8, new Color("91a2a8"), HorizontalAlignment.Center);
			}
			_deck_pop(pushed);
		}

		if (notice != "" && !deck_keyboard_focus)
			_text_fit(SANS, notice, DECK_KEYBOARD_HINT_RECT, 12, 9, new Color("e6ad94"), HorizontalAlignment.Center);
		else
			_text_fit(SANS, _deck_keyboard_hint_copy(), DECK_KEYBOARD_HINT_RECT, 10, 8, new Color("aebfc5"), HorizontalAlignment.Center);
		_draw_deck_keyboard_focus();
	}

	protected Rect2 _deck_grid_earlier_rect(Rect2 rect)
	{
		return new Rect2(rect.Position + new Vector2(102.0f, 4.0f), new Vector2(18.0f, 18.0f));
	}

	protected Rect2 _deck_grid_later_rect(Rect2 rect)
	{
		return new Rect2(rect.Position + new Vector2(126.0f, 4.0f), new Vector2(18.0f, 18.0f));
	}

	protected void _draw_deck_card(GdDictionary unit, Rect2 rect)
	{
		var id = str(unit["id"]);
		var rarity = str(unit.GetValueOrDefault("rarity", "common"));
		var glow = RARITY_COLORS.GetValueOrDefault(rarity, RARITY_COLORS["common"]);
		var hover = _hovered(rect);
		_draw_modern_surface(rect, hover ? new Color("172b34") : new Color("101c24"), new Color(glow, hover ? 0.72f : 0.42f), 9, 1);
		DrawRect(new Rect2(rect.Position.X + 10.0f, rect.Position.Y + 1.0f, rect.Size.X - 20.0f, 2.0f),
			new Color(glow, hover ? 0.66f : 0.40f));

		var art_rect = new Rect2(rect.Position + new Vector2(6.0f, 23.0f), new Vector2(44.0f, 50.0f));
		_draw_modern_surface(art_rect, new Color("0a151b"), new Color(glow, 0.40f), 5, 1);
		_draw_portrait(unit, art_rect);
		var frame_key = "unit-" + rarity;
		var frame = CARD_FRAMES.GetValueOrDefault(frame_key, UNIT_FRAME);
		DrawTextureRect(frame, art_rect, false);
		_draw_frame_beam(rect, glow, _rarity_tier(rarity));

		var badge = new Rect2(rect.Position + new Vector2(5.0f, 4.0f), new Vector2(31.0f, 16.0f));
		_draw_modern_surface(badge, new Color("08141a", 0.94f), new Color(glow, 0.55f), 6, 1);
		_text(SANS, $"#{game.selected.IndexOf(id) + 1}", new Rect2(badge.Position.X, badge.Position.Y + 1.0f, badge.Size.X, 14.0f),
			9, glow, HorizontalAlignment.Center);
		var earlier = _deck_grid_earlier_rect(rect);
		var later = _deck_grid_later_rect(rect);
		_draw_modern_surface(earlier, _hovered(earlier) ? new Color("172832") : new Color("0d1920"), new Color("81979d", 0.52f), 6, 1);
		_draw_modern_surface(later, _hovered(later) ? new Color("172832") : new Color("0d1920"), new Color("81979d", 0.52f), 6, 1);
		_text(SANS, "‹", earlier, 12, new Color("d2d9d5"), HorizontalAlignment.Center);
		_text(SANS, "›", later, 12, new Color("d2d9d5"), HorizontalAlignment.Center);

		var info_x = rect.Position.X + 56.0f;
		var info_width = rect.Size.X - 62.0f;
		_text_wrap(SERIF_BOLD, str(unit.GetValueOrDefault("name", "Unknown")), new Rect2(info_x, rect.Position.Y + 22.0f, info_width, 27.0f), 10, INK, 2);
		var type_line = str(unit.GetValueOrDefault("type", "unit")).ToUpperInvariant();
		if (unit.ContainsKey("element"))
			type_line += "  ·  " + str(unit["element"]).ToUpperInvariant();
		else if (str(unit.GetValueOrDefault("passive", "")) == "regenerate")
			type_line += "  ·  REGEN +1";
		_text_fit(SANS, type_line, new Rect2(info_x, rect.Position.Y + 49.0f, info_width, 12.0f), 8, 7, MUTED);
		_text_fit(SANS, $"STR {game.modified_card(unit).GetValueOrDefault("strength", 0).AsInt32()}",
			new Rect2(info_x, rect.Position.Y + 62.0f, info_width, 14.0f), 11, 9, glow);
	}

	protected void _draw_coll_card(GdDictionary unit, Rect2 rect)
	{
		var id = str(unit["id"]);
		var is_leader = id == str(GAME_STATE.HERO["id"]);
		var owned = game.owned.Contains(id) || is_leader;
		var selected = game.selected.Contains(id) || is_leader;
		var rarity = str(unit.GetValueOrDefault("rarity", "common"));
		var glow = RARITY_COLORS.GetValueOrDefault(rarity, RARITY_COLORS["common"]);
		var hover = _hovered(rect);
		var edge = selected ? new Color(TEAL, 0.90f) : new Color(glow, hover ? 0.62f : 0.38f);
		var fill = hover ? new Color("152a33") : new Color("0e1b23");
		_draw_modern_surface(rect, fill, edge, 11, 1);
		var art_rect = new Rect2(rect.Position + new Vector2(6.0f, 6.0f), new Vector2(rect.Size.X - 12.0f, 154.0f));
		_draw_modern_surface(art_rect, new Color("071119"), new Color(glow, 0.42f), 8, 1);
		if (id == str(GAME_STATE.HERO["id"]))
			_draw_art_cover(HERO_PORTRAIT, art_rect);
		else
			_draw_art_cover(_unit_portrait(id), art_rect);
		var frame_key = (id == str(GAME_STATE.HERO["id"]) ? "hero-" : "unit-") + rarity;
		var frame = CARD_FRAMES.GetValueOrDefault(frame_key, UNIT_FRAME);
		DrawTextureRect(frame, art_rect, false);
		if (!owned)
		{
			DrawRect(art_rect.Grow(-2.0f), new Color(0.02f, 0.04f, 0.05f, 0.40f));
			DrawTextureRect(LOCK_ICON, new Rect2(art_rect.GetCenter() - new Vector2(17.0f, 17.0f), new Vector2(34.0f, 34.0f)), false);
		}
		if (selected)
		{
			var selected_badge = new Rect2(art_rect.Position + new Vector2(7.0f, 7.0f), new Vector2(76.0f, 20.0f));
			_draw_modern_surface(selected_badge, new Color("0b3033", 0.97f), new Color(TEAL, 0.86f), 7, 1);
			var selected_label = is_leader ? "LEADER" : $"SELECTED  #{game.selected.IndexOf(id) + 1}";
			_text_fit(SANS, selected_label, new Rect2(selected_badge.Position.X + 2.0f, selected_badge.Position.Y + 2.0f,
				selected_badge.Size.X - 4.0f, 16.0f), 8, 7, new Color("b9eeea"), HorizontalAlignment.Center);
		}

		DrawLine(new Vector2(rect.Position.X + 10.0f, rect.Position.Y + 166.0f), new Vector2(rect.End.X - 10.0f, rect.Position.Y + 166.0f), new Color("8da2a8", 0.24f), 1.0f);
		var name_color = owned ? INK : new Color("a5b0b3");
		_text_wrap(SERIF_BOLD, str(unit.GetValueOrDefault("name", "Unknown")),
			new Rect2(rect.Position.X + 10.0f, rect.Position.Y + 171.0f, rect.Size.X - 20.0f, 28.0f), 13, name_color, 2);
		var type_line = str(unit.GetValueOrDefault("type", "unit")).ToUpperInvariant();
		if (unit.ContainsKey("element"))
			type_line += "  ·  " + str(unit["element"]).ToUpperInvariant();
		else if (str(unit.GetValueOrDefault("passive", "")) == "regenerate")
			type_line += "  ·  REGEN +1";
		_text_fit(SANS, type_line, new Rect2(rect.Position.X + 10.0f, rect.Position.Y + 199.0f, rect.Size.X - 20.0f, 14.0f), 9, 7, MUTED);
		_text_fit(SERIF_BOLD, $"STR  {game.modified_card(unit).GetValueOrDefault("strength", 0).AsInt32()}",
			new Rect2(rect.Position.X + 10.0f, rect.Position.Y + 214.0f, 94.0f, 18.0f), 13, 10, owned ? glow : MUTED);
		_text_fit(SANS, rarity.ToUpperInvariant(), new Rect2(rect.Position.X + 108.0f, rect.Position.Y + 216.0f, rect.Size.X - 118.0f, 14.0f), 8, 7, glow, HorizontalAlignment.Right);
		if (!owned)
		{
			var sealed_badge = new Rect2(rect.Position.X + rect.Size.X - 74.0f, rect.Position.Y + 230.0f, 64.0f, 13.0f);
			_draw_modern_surface(sealed_badge, new Color("25241f", 0.94f), new Color("b19767", 0.52f), 6, 1);
			_text(SANS, "SEALED", sealed_badge, 7, new Color("d0bd98"), HorizontalAlignment.Center);
		}
		_draw_frame_beam(rect, glow, _rarity_tier(rarity));
	}

	protected void _draw_deck_hero()
	{
		var rect = HERO_PANEL;
		_draw_modern_surface(rect, new Color("0b171f", 0.96f), new Color("899da4", 0.52f), 18, 1);
		_draw_frame_beam(rect, GOLD, _rarity_tier(str(GAME_STATE.HERO["rarity"])));
		_text(SANS, "FIXED LEADER", new Rect2(rect.Position.X + 20.0f, rect.Position.Y + 12.0f, rect.Size.X - 40.0f, 18.0f), 10, new Color("8bd7d9"), HorizontalAlignment.Center);

		var art = new Rect2(rect.Position.X + 18.0f, rect.Position.Y + 36.0f, rect.Size.X - 36.0f, 318.0f);
		_draw_modern_surface(art, new Color("0a141a"), new Color(GOLD, 0.58f), 11, 1);
		_draw_art_cover(HERO_PORTRAIT, art.Grow(-2.0f));
		var name_rect = new Rect2(rect.Position.X + 18.0f, rect.Position.Y + 361.0f, rect.Size.X - 36.0f, 32.0f);
		_text_fit(SERIF_BOLD, str(GAME_STATE.HERO["name"]).ToUpperInvariant(), name_rect, 22, 15, new Color("eee2cb"), HorizontalAlignment.Center);
		var rarity = str(GAME_STATE.HERO.GetValueOrDefault("rarity", "rare"));
		_text_fit(SANS, "LEADER  ·  MELEE  ·  " + rarity.ToUpperInvariant(),
			new Rect2(rect.Position.X + 20.0f, rect.Position.Y + 394.0f, rect.Size.X - 40.0f, 18.0f), 10, 8, new Color("a9c2c6"), HorizontalAlignment.Center);

		var strength_well = new Rect2(rect.Position.X + 20.0f, rect.Position.Y + 418.0f, rect.Size.X - 40.0f, 42.0f);
		_draw_modern_surface(strength_well, new Color("13242d", 0.96f), new Color(GOLD, 0.48f), 10, 1);
		_text(SANS, "STRENGTH", new Rect2(strength_well.Position.X + 14.0f, strength_well.Position.Y + 12.0f, 112.0f, 18.0f), 10, MUTED);
		_text_fit(SERIF_BOLD, str(game.modified_card(GAME_STATE.HERO).GetValueOrDefault("strength", 0)),
			new Rect2(strength_well.Position.X + 126.0f, strength_well.Position.Y + 4.0f, strength_well.Size.X - 140.0f, 34.0f), 27, 18, GOLD, HorizontalAlignment.Right);

		var ability = new Rect2(rect.Position.X + 18.0f, rect.Position.Y + 472.0f, rect.Size.X - 36.0f, 138.0f);
		_draw_modern_surface(ability, new Color("0d1a22", 0.97f), new Color("71868e", 0.42f), 12, 1);
		DrawTextureRect(RALLY_ICON, new Rect2(ability.Position.X + 12.0f, ability.Position.Y + 38.0f, 48.0f, 48.0f), false);
		_text(SANS, "HERO ABILITY", new Rect2(ability.Position.X + 70.0f, ability.Position.Y + 12.0f, ability.Size.X - 84.0f, 16.0f), 9, MUTED);
		_text(SERIF_BOLD, "RALLY", new Rect2(ability.Position.X + 70.0f, ability.Position.Y + 32.0f, ability.Size.X - 84.0f, 24.0f), 17, new Color("e6d6b2"));
		_text_fit(SANS, "+3 STRENGTH FOR FOUR TURNS", new Rect2(ability.Position.X + 70.0f, ability.Position.Y + 59.0f, ability.Size.X - 84.0f, 18.0f), 11, 8, INK);
		_text_fit(SANS, "COOLDOWN 4  ·  START OF YOUR TURN", new Rect2(ability.Position.X + 70.0f, ability.Position.Y + 84.0f, ability.Size.X - 84.0f, 18.0f), 9, 7, MUTED);
		_text_wrap(SANS, "Always leads the battle lineup and inspires nearby units down the Ashen Road.",
			new Rect2(rect.Position.X + 22.0f, rect.Position.Y + 624.0f, rect.Size.X - 44.0f, 54.0f), 11, MUTED, 3);
		DrawLine(new Vector2(rect.Position.X + 22.0f, rect.Position.Y + 730.0f), new Vector2(rect.End.X - 22.0f, rect.Position.Y + 730.0f), new Color("92a7ae", 0.24f), 1.0f);
		var assigned = new Rect2(rect.Position.X + 20.0f, rect.Position.Y + 750.0f, rect.Size.X - 40.0f, 38.0f);
		_draw_modern_surface(assigned, new Color("15262e", 0.96f), new Color("80949b", 0.46f), 10, 1);
		_text_fit(SANS, "ASSIGNED LEADER  ·  ALWAYS IN FORMATION", assigned, 10, 8, new Color("d8dfd5"), HorizontalAlignment.Center);
	}

	protected void _draw_deck_filter_chip(Rect2 rect, string label, bool active)
	{
		var hovered = _hovered(rect);
		var fill = active ? new Color("183b40", 0.97f) : new Color("101c24", 0.88f);
		var border = active ? new Color(TEAL, 0.76f) : new Color("6e838c", 0.42f);
		var text_color = active ? new Color("dff4ef") : new Color("aab9bd");
		if (hovered && !active)
		{
			fill = new Color("1a3038", 0.96f);
			border = new Color("8ca2a9", 0.68f);
			text_color = new Color("e4ece8");
		}
		_draw_modern_surface(rect, fill, border, 10, 1);
		if (active)
			DrawLine(new Vector2(rect.Position.X + 13.0f, rect.End.Y - 3.0f), new Vector2(rect.End.X - 13.0f, rect.End.Y - 3.0f), new Color(TEAL, 0.90f), 2.0f);
		_text(SANS, label, rect, 11, text_color, HorizontalAlignment.Center);
	}

	protected void _draw_deck_filters()
	{
		var kind_ids = new[] { "all", "hero", "units" };
		var kind_labels = new[] { "ALL", "HEROES", "UNITS" };
		var mode_ids = new[] { "all", "melee", "ranged" };
		var mode_labels = new[] { "ALL", "MELEE", "RANGED" };
		for (var index = 0; index < 3; index++)
			_draw_deck_filter_chip(_deck_kind_filter_rect(index), kind_labels[index], deck_kind == kind_ids[index]);
		for (var index = 0; index < 3; index++)
			_draw_deck_filter_chip(_deck_attack_filter_rect(index), mode_labels[index], deck_filter == mode_ids[index]);
		var divider_x = (DECK_KIND_ROW.End.X + DECK_ATTACK_ROW.Position.X) * 0.5f;
		DrawLine(new Vector2(divider_x, DECK_KIND_ROW.Position.Y + 7.0f), new Vector2(divider_x, DECK_KIND_ROW.End.Y - 7.0f), new Color("9bb0b6", 0.30f), 1.0f);
	}
}

public partial class Desktop : Hub
{
	protected GdArray _inventory_relics()
	{
		var relics = new GdArray();
		foreach (Variant artifact_value in GAME_STATE.ARTIFACTS)
		{
			var artifact = AsDictionary(artifact_value);
			if (game.artifacts_owned.Contains(str(artifact.GetValueOrDefault("id", ""))))
				relics.Add(artifact);
		}
		return relics;
	}

	protected int _inventory_page_count(int relic_count)
	{
		return Mathf.Max(1, Mathf.CeilToInt((float)relic_count / INVENTORY_PAGE_SIZE));
	}

	protected Rect2 _inventory_card_rect(int index)
	{
		var column = Mathf.PosMod(index, INVENTORY_GRID_COLUMNS);
		var row = index / INVENTORY_GRID_COLUMNS;
		var origin = INVENTORY_CARD_ORIGIN + new Vector2(column * INVENTORY_CARD_STEP, row * INVENTORY_CARD_ROW_STEP);
		return new Rect2(origin, INVENTORY_CARD_SIZE);
	}

	protected Rect2 _inventory_card_content_rect(int index, Vector2 offset, Vector2 size)
	{
		return new Rect2(_inventory_card_rect(index).Position + offset, size);
	}

	protected Rect2 _inventory_equip_rect(int index)
	{
		return _inventory_card_content_rect(index, INVENTORY_CARD_EQUIP_OFFSET, INVENTORY_CARD_ACTION_SIZE);
	}

	protected Rect2 _inventory_upgrade_rect(int index)
	{
		return _inventory_card_content_rect(index, INVENTORY_CARD_UPGRADE_OFFSET, INVENTORY_CARD_ACTION_SIZE);
	}

	protected bool _inventory_equip_available(string relic_id, string card_id)
	{
		return str(game.equipment.GetValueOrDefault(relic_id, "")) == card_id
			|| game.equipped_count(card_id) < game.MAX_ARTIFACTS_PER_CARD;
	}

	protected bool _inventory_upgrade_available(string relic_id)
	{
		var cost = game.upgrade_cost(relic_id);
		return cost >= 0 && game.coins >= cost;
	}

	protected string _inventory_card_set(string card_id, GdArray relics)
	{
		var equipped_progress = game.set_progress(card_id);
		var active_sets = new List<string>();
		foreach (Variant set_value in equipped_progress.Keys)
			active_sets.Add(str(set_value));
		active_sets.Sort(StringComparer.Ordinal);
		var selected_set = "";
		var selected_pieces = -1;
		foreach (var set_name in active_sets)
		{
			var set_progress = AsDictionary(equipped_progress.GetValueOrDefault(set_name, new GdDictionary()));
			var pieces = set_progress.GetValueOrDefault("pieces", 0).AsInt32();
			if (pieces > selected_pieces)
			{
				selected_set = set_name;
				selected_pieces = pieces;
			}
		}
		if (selected_set != "")
			return selected_set;
		foreach (Variant relic_value in relics)
		{
			var relic = AsDictionary(relic_value);
			var set_name = str(relic.GetValueOrDefault("set", ""));
			if (set_name != "")
				return set_name;
		}
		return "standard";
	}

	protected int _inventory_next_set_milestone(int pieces, int set_size)
	{
		foreach (var milestone in new[] { 2, 3, 4 })
		{
			if (milestone > pieces && milestone <= set_size)
				return milestone;
		}
		return 0;
	}

	protected GdDictionary _inventory_rarity_counts(GdArray relics)
	{
		var counts = new GdDictionary();
		foreach (Variant rarity_value in GAME_STATE.RARITY_ORDER)
			counts[str(rarity_value)] = 0;
		foreach (Variant item_value in relics)
		{
			var item = AsDictionary(item_value);
			var rarity = str(item.GetValueOrDefault("rarity", "common"));
			counts[rarity] = counts.GetValueOrDefault(rarity, 0).AsInt32() + 1;
		}
		return counts;
	}

	protected int _inventory_rarity_star_count(string rarity)
	{
		return Mathf.Clamp(GAME_STATE.RARITY_ORDER.IndexOf(rarity) + 1, 1, GAME_STATE.RARITY_ORDER.Count);
	}

	protected PackedVector2Array _rarity_star_points(Vector2 center, float radius)
	{
		var points = new PackedVector2Array();
		for (var point_index = 0; point_index < 10; point_index++)
		{
			var angle = -Mathf.Pi * 0.5f + Mathf.Pi * point_index / 5.0f;
			var point_radius = point_index % 2 == 0 ? radius : radius * 0.46f;
			points.Append(center + new Vector2(Mathf.Cos(angle), Mathf.Sin(angle)) * point_radius);
		}
		return points;
	}

	protected void _draw_rarity_stars(Vector2 center, string rarity, float star_size, float star_gap)
	{
		var star_slots = GAME_STATE.RARITY_ORDER.Count;
		var star_row_width = star_size * star_slots + star_gap * (star_slots - 1);
		var star_row_x = center.X - star_row_width * 0.5f;
		var filled_star_count = _inventory_rarity_star_count(rarity);
		for (var star_index = 0; star_index < star_slots; star_index++)
		{
			var star_tint = new Color(0.38f, 0.45f, 0.50f, 0.68f);
			if (star_index < filled_star_count)
				star_tint = RARITY_COLORS.GetValueOrDefault(rarity, GOLD);
			var star_center = new Vector2(star_row_x + star_index * (star_size + star_gap) + star_size * 0.5f, center.Y);
			var star_points = _rarity_star_points(star_center, star_size * 0.44f);
			var star_outline = star_points.Duplicate();
			star_outline.Append(star_points[0]);
			DrawColoredPolygon(star_points, star_tint);
			DrawPolyline(star_outline, new Color("08131a", 0.94f), 1.1f, true);
		}
	}

	protected int _inventory_set_size(string set_name)
	{
		var count = 0;
		foreach (Variant artifact_value in GAME_STATE.ARTIFACTS)
		{
			var artifact = AsDictionary(artifact_value);
			if (str(artifact.GetValueOrDefault("set", "")) == set_name)
				count++;
		}
		return count;
	}

	protected string _inventory_card_set_label(string set_name, int pieces, int bonus_pct)
	{
		var set_size = Mathf.Max(1, _inventory_set_size(set_name));
		var next_milestone = _inventory_next_set_milestone(pieces, set_size);
		if (next_milestone > 0)
		{
			if (bonus_pct > 0)
				return $"{str(GAME_STATE.SET_NAMES.GetValueOrDefault(set_name, set_name))} · {pieces}/{next_milestone} · +{bonus_pct}% ACTIVE";
			var next_bonus = GAME_STATE.SET_BONUS_BY_PIECES.GetValueOrDefault(next_milestone, 0).AsInt32();
			return $"{str(GAME_STATE.SET_NAMES.GetValueOrDefault(set_name, set_name))} · {pieces}/{next_milestone} · +{next_bonus}% NEXT";
		}
		return $"{str(GAME_STATE.SET_NAMES.GetValueOrDefault(set_name, set_name))} · MAX BONUS +{bonus_pct}% · {pieces} PIECES";
	}

	protected GdDictionary _inventory_ledger_row_layout(int row_index)
	{
		var ledger = INVENTORY_LEDGER_RECT;
		var left = ledger.Position.X + 30.0f;
		var width = ledger.Size.X - 60.0f;
		var row_y = ledger.Position.Y + 57.0f + row_index * 30.0f;
		var value_x = left + width * 0.66f;
		return new GdDictionary
		{
			["icon"] = new Rect2(left, row_y - 1.0f, 22.0f, 22.0f),
			["label"] = new Rect2(left + 30.0f, row_y, width * 0.60f - 30.0f, 22.0f),
			["value"] = new Rect2(value_x, row_y - 2.0f, ledger.End.X - 24.0f - value_x, 24.0f),
			["divider_y"] = row_y + 25.0f,
		};
	}

	protected void _draw_inventory_ledger(GdArray relics, string card_id)
	{
		var ledger = INVENTORY_LEDGER_RECT;
		_draw_modern_surface(ledger, new Color("0b1720", 0.96f), new Color("82969e", 0.54f), 18, 1);
		var left = ledger.Position.X + 30.0f;
		var width = ledger.Size.X - 60.0f;
		var ledger_title_well = new Rect2(left - 8.0f, ledger.Position.Y + 10.0f, 238.0f, 34.0f);
		_draw_modern_surface(ledger_title_well, new Color("14242d", 0.98f), new Color("7c929a", 0.42f), 10, 1);
		_text(SERIF_BOLD, "RELIC LEDGER", new Rect2(left, ledger.Position.Y + 16.0f, width, 26.0f), 16, new Color("e6d6b2"));
		DrawLine(new Vector2(left, ledger.Position.Y + 50.0f), new Vector2(ledger.End.X - 24.0f, ledger.Position.Y + 50.0f), new Color("8fa4aa", 0.34f), 1.0f);

		var upgrades_bought = 0;
		foreach (Variant upgrade_value in game.upgrades.Values)
			upgrades_bought += upgrade_value.AsInt32();
		var stat_rows = new GdArray
		{
			new GdDictionary { ["label"] = "RELICS RECOVERED", ["value"] = $"{relics.Count} / {GAME_STATE.ARTIFACTS.Count}" },
			new GdDictionary { ["label"] = "EQUIPPED", ["value"] = str(game.equipment.Count) },
			new GdDictionary { ["label"] = "UPGRADES BOUGHT", ["value"] = str(upgrades_bought) },
			new GdDictionary { ["label"] = "COIN PURSE", ["value"] = str(game.coins) },
		};
		for (var row_index = 0; row_index < stat_rows.Count; row_index++)
		{
			var row = AsDictionary(stat_rows[row_index]);
			var row_layout = _inventory_ledger_row_layout(row_index);
			var icon_key = str(INVENTORY_LEDGER_ICONS[row_index]);
			DrawTextureRect(ICONS[icon_key], row_layout.GetValueOrDefault("icon", Rect2()).AsRect2(), false, new Color(1, 1, 1, 0.92f));
			_text(SANS, str(row["label"]), row_layout.GetValueOrDefault("label", Rect2()).AsRect2(), 12, MUTED);
			_text_fit(SERIF_BOLD, str(row["value"]), row_layout.GetValueOrDefault("value", Rect2()).AsRect2(), 20, 14,
				row_index == 3 ? GOLD : INK, HorizontalAlignment.Right);
			if (row_index < stat_rows.Count - 1)
			{
				var divider_y = row_layout.GetValueOrDefault("divider_y", 0.0f).AsSingle();
				DrawLine(new Vector2(left, divider_y), new Vector2(ledger.End.X - 24.0f, divider_y), new Color(INK, 0.22f), 1.0f);
			}
		}

		var completion = (float)relics.Count / Mathf.Max(1, GAME_STATE.ARTIFACTS.Count);
		var completion_track = new Rect2(left, ledger.Position.Y + 178.0f, width, 6.0f);
		DrawRect(completion_track, new Color("081318"));
		if (completion > 0.0f)
			DrawRect(new Rect2(completion_track.Position, new Vector2(completion_track.Size.X * completion, completion_track.Size.Y)), GOLD);
		DrawRect(completion_track, new Color(GOLD, 0.42f), false, 1.0f);

		_text(SANS, "RARITY DISTRIBUTION", new Rect2(left, ledger.Position.Y + 197.0f, width, 20.0f), 13, MUTED);
		var rarity_counts = _inventory_rarity_counts(relics);
		var largest_bucket = 1;
		foreach (Variant rarity_value in GAME_STATE.RARITY_ORDER)
			largest_bucket = Mathf.Max(largest_bucket, rarity_counts.GetValueOrDefault(str(rarity_value), 0).AsInt32());
		var rarity_gap = 9.0f;
		var rarity_cell_width = (width - rarity_gap * (GAME_STATE.RARITY_ORDER.Count - 1)) / Mathf.Max(1, GAME_STATE.RARITY_ORDER.Count);
		for (var rarity_index = 0; rarity_index < GAME_STATE.RARITY_ORDER.Count; rarity_index++)
		{
			var rarity = str(GAME_STATE.RARITY_ORDER[rarity_index]);
			var tint = RARITY_COLORS.GetValueOrDefault(rarity, GOLD);
			var cell_x = left + rarity_index * (rarity_cell_width + rarity_gap);
			DrawTextureRect(STAR_ICON, new Rect2(cell_x + 5.0f, ledger.Position.Y + 220.0f, 18.0f, 18.0f), false, new Color(tint, 0.92f));
			_text_fit(SANS, rarity.ToUpperInvariant(), new Rect2(cell_x + 26.0f, ledger.Position.Y + 220.0f, rarity_cell_width - 28.0f, 18.0f), 12, 9, tint);
			var count_track = new Rect2(cell_x + 3.0f, ledger.Position.Y + 242.0f, rarity_cell_width - 6.0f, 6.0f);
			DrawRect(count_track, new Color(tint, 0.18f));
			var count_ratio = (float)rarity_counts.GetValueOrDefault(rarity, 0).AsInt32() / largest_bucket;
			if (count_ratio > 0.0f)
				DrawRect(new Rect2(count_track.Position, new Vector2(count_track.Size.X * count_ratio, count_track.Size.Y)), tint);
			_text(SERIF_BOLD, str(rarity_counts.GetValueOrDefault(rarity, 0)), new Rect2(cell_x, ledger.Position.Y + 251.0f, rarity_cell_width, 22.0f), 14, INK, HorizontalAlignment.Center);
		}

		DrawLine(new Vector2(left, ledger.Position.Y + 277.0f), new Vector2(ledger.End.X - 24.0f, ledger.Position.Y + 277.0f), new Color(GOLD, 0.34f), 1.0f);
		DrawTextureRect(ICONS["forge"], new Rect2(left, ledger.Position.Y + 285.0f, 22.0f, 22.0f), false);
		_text(SANS, "SET BONUS PROGRESS  ·  SELECTED CARD", new Rect2(left + 30.0f, ledger.Position.Y + 286.0f, width - 30.0f, 20.0f), 12, MUTED);
		var set_progress = game.set_progress(card_id);
		var set_name = _inventory_card_set(card_id, relics);
		var progress = AsDictionary(set_progress.GetValueOrDefault(set_name, new GdDictionary()));
		var pieces = progress.GetValueOrDefault("pieces", 0).AsInt32();
		var bonus_pct = progress.GetValueOrDefault("bonus", 0).AsInt32();
		var set_size = Mathf.Max(1, _inventory_set_size(set_name));
		var next_milestone = _inventory_next_set_milestone(pieces, set_size);
		var set_display_name = str(GAME_STATE.SET_NAMES.GetValueOrDefault(set_name, set_name)).Capitalize();
		var set_value_label = "";
		var progress_target = Mathf.Max(1, set_size);
		if (next_milestone > 0)
		{
			progress_target = next_milestone;
			var next_bonus = GAME_STATE.SET_BONUS_BY_PIECES.GetValueOrDefault(next_milestone, 0).AsInt32();
			if (bonus_pct > 0)
				set_value_label = $"{set_display_name}  ·  +{bonus_pct}% ACTIVE  ·  {pieces} / {next_milestone} TO +{next_bonus}%";
			else
				set_value_label = $"{set_display_name}  ·  {pieces} / {next_milestone} PIECES  ·  +{next_bonus}% NEXT";
		}
		else
			set_value_label = $"{set_display_name}  ·  MAX BONUS +{bonus_pct}%  ·  {pieces} PIECES";
		_text_fit(SERIF_BOLD, set_value_label, new Rect2(left, ledger.Position.Y + 312.0f, width, 24.0f), 17, 12, INK);
		var set_track = new Rect2(left, ledger.Position.Y + 344.0f, width, 12.0f);
		DrawRect(set_track, new Color("081318"));
		var set_ratio = Mathf.Clamp((float)pieces / progress_target, 0.0f, 1.0f);
		if (set_ratio > 0.0f)
			DrawRect(new Rect2(set_track.Position, new Vector2(set_track.Size.X * set_ratio, set_track.Size.Y)), TEAL);
		DrawRect(set_track, new Color(TEAL, 0.38f), false, 1.0f);
		var set_effect = str(game.set_ability_label(set_name, pieces));
		if (set_effect == "")
			set_effect = "Equip matching relics to unlock the set effect.";
		_text_fit(SANS, set_effect, new Rect2(left, ledger.Position.Y + 366.0f, width, 24.0f), 12, 10, TEAL);
		_text_fit(SANS, $"{game.equipped_count(card_id)} EQUIPPED RELICS  ·  {upgrades_bought} UPGRADES BOUGHT",
			new Rect2(left, ledger.Position.Y + 424.0f, width, 20.0f), 11, 9, GOLD);
	}
}

public partial class Desktop : Hub
{
	protected string _inventory_card_context_label(string card_id)
	{
		var formation_slot = game.selected.IndexOf(card_id);
		if (formation_slot >= 0)
			return $"FORMATION MEMBER {formation_slot + 1} / 8";
		if (card_id == str(GAME_STATE.HERO.GetValueOrDefault("id", "")))
			return "FIXED LEADER";
		return "OWNED · NOT IN FORMATION";
	}

	protected GdArray _inventory_keyboard_focus_targets()
	{
		var targets = new GdArray();
		var cards = _inventory_cards();
		if (cards.Count == 0)
			return targets;
		var selected_index = Mathf.Clamp(inventory_card_index, 0, cards.Count - 1);
		var selected_card = AsDictionary(cards[selected_index]);
		var selected_card_id = str(selected_card.GetValueOrDefault("id", ""));
		targets.Add(new GdDictionary { ["id"] = "select_previous", ["kind"] = "select_previous", ["rect"] = INVENTORY_CARD_SELECT_PREVIOUS });
		targets.Add(new GdDictionary { ["id"] = "select_next", ["kind"] = "select_next", ["rect"] = INVENTORY_CARD_SELECT_NEXT });
		var relics = _inventory_relics();
		var page_count = _inventory_page_count(relics.Count);
		var page = Mathf.Clamp(inventory_relic_page, 0, page_count - 1);
		var page_start = page * INVENTORY_PAGE_SIZE;
		var page_end = Mathf.Min(page_start + INVENTORY_PAGE_SIZE, relics.Count);
		for (var slot = 0; slot < page_end - page_start; slot++)
		{
			var relic = AsDictionary(relics[page_start + slot]);
			var relic_id = str(relic.GetValueOrDefault("id", ""));
			if (str(game.equipment.GetValueOrDefault(relic_id, "")) == selected_card_id
				|| _inventory_equip_available(relic_id, selected_card_id))
				targets.Add(new GdDictionary { ["id"] = "equip:" + relic_id, ["kind"] = "equip", ["slot"] = slot, ["rect"] = _inventory_equip_rect(slot) });
			if (_inventory_upgrade_available(relic_id))
				targets.Add(new GdDictionary { ["id"] = "upgrade:" + relic_id, ["kind"] = "upgrade", ["slot"] = slot, ["rect"] = _inventory_upgrade_rect(slot) });
		}
		if (page > 0)
			targets.Add(new GdDictionary { ["id"] = "page_previous", ["kind"] = "page_previous", ["rect"] = INVENTORY_PAGE_BACK });
		if (page < page_count - 1)
			targets.Add(new GdDictionary { ["id"] = "page_next", ["kind"] = "page_next", ["rect"] = INVENTORY_PAGE_NEXT });
		return targets;
	}

	protected Rect2 _inventory_keyboard_focus_rect()
	{
		var targets = _inventory_keyboard_focus_targets();
		if (targets.Count == 0)
			return new Rect2();
		var index = Mathf.Clamp(inventory_focus_index, 0, targets.Count - 1);
		return AsDictionary(targets[index]).GetValueOrDefault("rect", new Rect2()).AsRect2();
	}

	protected void _inventory_keyboard_focus_begin()
	{
		var targets = _inventory_keyboard_focus_targets();
		if (targets.Count == 0)
		{
			inventory_keyboard_focus = false;
			return;
		}
		shell_keyboard_focus = false;
		shell_focus_return_valid = false;
		inventory_keyboard_focus = true;
		inventory_focus_index = 0;
	}

	protected void _inventory_keyboard_focus_move(int direction)
	{
		var targets = _inventory_keyboard_focus_targets();
		if (targets.Count == 0)
		{
			inventory_keyboard_focus = false;
			inventory_focus_index = 0;
			return;
		}
		inventory_focus_index = Mathf.PosMod(inventory_focus_index + direction, targets.Count);
	}

	protected void _inventory_keyboard_focus_activate()
	{
		var targets = _inventory_keyboard_focus_targets();
		if (targets.Count == 0)
		{
			inventory_keyboard_focus = false;
			inventory_focus_index = 0;
			return;
		}
		inventory_focus_index = Mathf.Clamp(inventory_focus_index, 0, targets.Count - 1);
		var target = AsDictionary(targets[inventory_focus_index]);
		var target_id = str(target.GetValueOrDefault("id", ""));
		var target_rect = target.GetValueOrDefault("rect", new Rect2()).AsRect2();
		switch (str(target.GetValueOrDefault("kind", "")))
		{
			case "select_previous":
			case "select_next":
			case "equip":
			case "upgrade":
			case "page_previous":
			case "page_next":
				_desktop_inventory_click(target_rect.GetCenter());
				break;
		}
		var updated_targets = _inventory_keyboard_focus_targets();
		if (updated_targets.Count == 0)
		{
			inventory_keyboard_focus = false;
			inventory_focus_index = 0;
			return;
		}
		for (var index = 0; index < updated_targets.Count; index++)
		{
			var updated_target = AsDictionary(updated_targets[index]);
			if (str(updated_target.GetValueOrDefault("id", "")) == target_id)
			{
				inventory_focus_index = index;
				return;
			}
		}
		inventory_focus_index = Mathf.Clamp(inventory_focus_index, 0, updated_targets.Count - 1);
	}

	protected string _inventory_keyboard_hint_copy()
	{
		return inventory_keyboard_focus
			? "D-PAD / ARROWS MOVE  ·  A / ENTER SELECT  ·  X / F EXIT"
			: "F / X: FOCUS LOADOUT  ·  TAB / D-PAD TO NAVIGATE";
	}

	protected void _draw_desktop_inventory()
	{
		_draw_page_backdrop(_lazy_texture(ARTIFACT_ARCHIVE_BG_PATH, WORLD_WILDS), false);
		var header_left = INVENTORY_HEADER_LEFT;
		_text(SANS, "ARTIFACT COLLECTION", new Rect2(header_left, 99.0f, 650.0f, 20.0f), 12, new Color("8bd7d9"));
		_text(SERIF_BOLD, "EQUIP YOUR CARDS", new Rect2(header_left, 130.0f, 1050.0f, 48.0f), 32, new Color("eee4d1"));
		_text_fit(SANS, "Stars mark each relic’s rarity. Equip matching pieces to unlock set bonuses.",
			new Rect2(header_left + 3.0f, 189.0f, 1690.0f, 24.0f), 14, 11, new Color("aab8bd"));
		DrawLine(new Vector2(header_left, 221.0f), new Vector2(INVENTORY_FOOTER.End.X, 221.0f), new Color("8fa3aa", 0.34f), 1.0f);

		var cards = _inventory_cards();
		if (cards.Count == 0)
			return;
		inventory_card_index = Mathf.Clamp(inventory_card_index, 0, cards.Count - 1);
		var card = AsDictionary(cards[inventory_card_index]);
		var card_id = str(card["id"]);
		var selector = new Rect2(205.0f, 245.0f, 1775.0f, 100.0f);
		_draw_modern_surface(selector, new Color("101f28", 0.96f), new Color("7c9299", 0.52f), 16, 1);
		DrawRect(new Rect2(selector.Position.X + 16.0f, selector.Position.Y + 1.0f, selector.Size.X - 32.0f, 2.0f), new Color(TEAL, 0.34f));
		_draw_button(INVENTORY_CARD_SELECT_PREVIOUS, "‹", false);
		_draw_portrait(card, INVENTORY_SELECTED_PORTRAIT_RECT);
		_text_fit(SERIF_BOLD, str(card.GetValueOrDefault("name", "Unknown")), new Rect2(430.0f, 257.0f, 930.0f, 32.0f), 23, 16, INK);
		var modified_card = game.modified_card(card);
		_text(SANS, $"{modified_card.GetValueOrDefault("strength", 0).AsInt32()} STRENGTH  ·  {game.equipped_count(card_id)} / {game.MAX_ARTIFACTS_PER_CARD} ARTIFACTS",
			new Rect2(430.0f, 303.0f, 700.0f, 20.0f), 12, GOLD);
		var inventory_context = _inventory_card_context_label(card_id);
		var inventory_context_color = inventory_context.StartsWith("FORMATION MEMBER", StringComparison.Ordinal)
			? TEAL : (inventory_context == "FIXED LEADER" ? GOLD : MUTED);
		_text_fit(SANS, inventory_context, new Rect2(1636.0f, 285.0f, 230.0f, 22.0f), 12, 9, inventory_context_color, HorizontalAlignment.Right);
		_draw_button(INVENTORY_CARD_SELECT_NEXT, "›", false);

		var relics = _inventory_relics();
		var relic_page_total = _inventory_page_count(relics.Count);
		inventory_relic_page = Mathf.Clamp(inventory_relic_page, 0, relic_page_total - 1);
		var page_start = inventory_relic_page * INVENTORY_PAGE_SIZE;
		var page_end = Mathf.Min(page_start + INVENTORY_PAGE_SIZE, relics.Count);
		var page_relics = new GdArray();
		for (var page_index = page_start; page_index < page_end; page_index++)
			page_relics.Add(relics[page_index]);
		if (page_relics.Count == 0)
		{
			var inventory_grid_size = new Vector2((INVENTORY_GRID_COLUMNS - 1) * INVENTORY_CARD_STEP + INVENTORY_CARD_SIZE.X, INVENTORY_LEDGER_RECT.Size.Y);
			var empty_collection = new Rect2(INVENTORY_CARD_ORIGIN, inventory_grid_size);
			_draw_modern_surface(empty_collection, new Color("0b171f", 0.86f), new Color("758992", 0.38f), 16, 1);
			_text(SERIF_BOLD, "NO RELICS RECOVERED", new Rect2(empty_collection.Position.X + 40.0f, empty_collection.Position.Y + 190.0f, empty_collection.Size.X - 80.0f, 36.0f), 21, INK, HorizontalAlignment.Center);
			_text_fit(SANS, "Relics you recover or purchase will appear here.", new Rect2(empty_collection.Position.X + 40.0f, empty_collection.Position.Y + 238.0f, empty_collection.Size.X - 80.0f, 22.0f), 12, 10, MUTED, HorizontalAlignment.Center);
		}
		for (var i = 0; i < page_relics.Count; i++)
		{
			var item = AsDictionary(page_relics[i]);
			var id = str(item["id"]);
			var rect = _inventory_card_rect(i);
			var level = game.upgrades.GetValueOrDefault(id, 0).AsInt32();
			var owner = str(game.equipment.GetValueOrDefault(id, ""));
			var equipped = owner == card_id;
			var rarity = str(item.GetValueOrDefault("rarity", "common"));
			var rarity_tint = RARITY_COLORS.GetValueOrDefault(rarity, GOLD);
			var card_border = equipped ? new Color(TEAL, 0.82f) : (owner != "" ? new Color(GOLD, 0.58f) : new Color(rarity_tint, 0.48f));
			_draw_modern_surface(rect, new Color("0d1a22", 0.98f), card_border, 12, 1);
			DrawRect(new Rect2(rect.Position.X + 10.0f, rect.Position.Y + 1.0f, rect.Size.X - 20.0f, 2.0f), new Color(rarity_tint, 0.82f));
			_draw_rarity_stars(rect.Position + INVENTORY_CARD_STAR_CENTER_OFFSET, rarity, INVENTORY_CARD_STAR_SIZE, INVENTORY_CARD_STAR_GAP);
			_text_fit(SERIF_BOLD, $"{str(item.GetValueOrDefault("name", "Relic"))}  +{level}",
				_inventory_card_content_rect(i, INVENTORY_CARD_TITLE_OFFSET, INVENTORY_CARD_TITLE_SIZE), 16, 10, INK);

			var icon_rect = _inventory_card_content_rect(i, INVENTORY_CARD_ICON_OFFSET, INVENTORY_CARD_ICON_SIZE);
			_draw_modern_surface(icon_rect.Grow(3.0f), new Color("09151c", 0.88f), new Color(rarity_tint, 0.46f), 8, 1);
			DrawTextureRect(_relic_icon(id, ICONS["forge"]), icon_rect, false);

			var bonus = "";
			if (item.GetValueOrDefault("flat", 0).AsInt32() > 0)
				bonus = $"+{item.GetValueOrDefault("flat", 0).AsInt32() + level} STRENGTH";
			else if (item.GetValueOrDefault("percent", 0).AsInt32() > 0)
				bonus = $"+{item.GetValueOrDefault("percent", 0).AsInt32() + 5 * level}% BASE STRENGTH";
			else
				bonus = game.artifact_effect_label(item, level);
			_text_fit(SANS, str(item.GetValueOrDefault("ability", "")), _inventory_card_content_rect(i, INVENTORY_CARD_ABILITY_OFFSET, INVENTORY_CARD_INFO_SIZE), 11, 9, TEAL);
			_text_fit(SANS, bonus, _inventory_card_content_rect(i, INVENTORY_CARD_BONUS_OFFSET, INVENTORY_CARD_INFO_SIZE), 11, 9, INK);

			var owner_label = "UNEQUIPPED";
			if (owner != "")
			{
				var owner_unit = game.card_by_id(owner);
				var owner_name = str(owner_unit.GetValueOrDefault("name", "Unknown")).ToUpperInvariant();
				owner_label = "EQUIPPED: " + owner_name;
			}
			var owner_badge = _inventory_card_content_rect(i, INVENTORY_CARD_OWNER_OFFSET, INVENTORY_CARD_OWNER_SIZE);
			var owner_badge_fill = equipped ? new Color("14343a", 0.92f) : new Color("101d25", 0.92f);
			var owner_badge_border = equipped ? new Color(TEAL, 0.60f) : (owner != "" ? new Color(GOLD, 0.44f) : new Color("70838c", 0.30f));
			_draw_modern_surface(owner_badge, owner_badge_fill, owner_badge_border, 7, 1);
			var owner_badge_color = equipped ? new Color("a0ded8") : (owner != "" ? new Color("dfc68e") : MUTED);
			_text_fit(SANS, owner_label, _inventory_card_content_rect(i, INVENTORY_CARD_OWNER_TEXT_OFFSET, INVENTORY_CARD_OWNER_TEXT_SIZE), 10, 8, owner_badge_color, HorizontalAlignment.Center);

			var current_set_progress = game.set_progress(card_id);
			var set_name = str(item.GetValueOrDefault("set", ""));
			var set_progress = AsDictionary(current_set_progress.GetValueOrDefault(set_name, new GdDictionary()));
			var pieces = set_progress.GetValueOrDefault("pieces", 0).AsInt32();
			var bonus_pct = set_progress.GetValueOrDefault("bonus", 0).AsInt32();
			var set_label = _inventory_card_set_label(set_name, pieces, bonus_pct);
			_text_fit(SANS, set_label, _inventory_card_content_rect(i, INVENTORY_CARD_SET_OFFSET, INVENTORY_CARD_SET_SIZE), INVENTORY_CARD_SET_FONT_SIZE, INVENTORY_CARD_SET_MIN_FONT_SIZE, GOLD);

			var equip_available = _inventory_equip_available(id, card_id);
			var equip_label = equipped ? "UNEQUIP" : (equip_available ? "EQUIP" : "SLOTS FULL");
			_draw_button(_inventory_equip_rect(i), equip_label, !equipped && equip_available);
			var cost = game.upgrade_cost(id);
			var upgrade_available = _inventory_upgrade_available(id);
			var upgrade_label = cost < 0 ? "MAX LEVEL" : (upgrade_available ? $"UPGRADE  ·  {cost} COINS" : $"NEED {cost} COINS");
			_draw_button(_inventory_upgrade_rect(i), upgrade_label, upgrade_available);
		}
		_draw_inventory_ledger(relics, card_id);
		_draw_modern_surface(INVENTORY_FOOTER, new Color("101e27", 0.97f), new Color("7e939b", 0.48f), 14, 1);
		DrawTextureRect(ICONS["gold"], new Rect2(230.0f, 902.0f, 36.0f, 36.0f), false);
		_text_fit(SERIF_BOLD, $"{game.coins} COINS", new Rect2(276.0f, 906.0f, 280.0f, 26.0f), 17, 12, GOLD);
		var collection_summary = $"COLLECTION  ·  {relics.Count} / {GAME_STATE.ARTIFACTS.Count} RELICS OWNED";
		if (notice != "")
			collection_summary = notice;
		_text_fit(SANS, collection_summary, new Rect2(1210.0f, 908.0f, 480.0f, 22.0f), 12, 9, INK, HorizontalAlignment.Center);
		_draw_button(INVENTORY_PAGE_BACK, "‹", inventory_relic_page > 0);
		_text(SANS, $"PAGE {inventory_relic_page + 1} / {relic_page_total}", new Rect2(1777.0f, 910.0f, 136.0f, 20.0f), 12, GOLD, HorizontalAlignment.Center);
		_draw_button(INVENTORY_PAGE_NEXT, "›", inventory_relic_page < relic_page_total - 1);
		_text_fit(SANS, _inventory_keyboard_hint_copy(), INVENTORY_KEYBOARD_HINT_RECT, INVENTORY_KEYBOARD_HINT_FONT_SIZE, INVENTORY_KEYBOARD_HINT_FONT_SIZE, MUTED, HorizontalAlignment.Center);
		if (inventory_keyboard_focus)
		{
			var inventory_focus_rect = _inventory_keyboard_focus_rect();
			if (inventory_focus_rect.Size.X > 0.0f && inventory_focus_rect.Size.Y > 0.0f)
				DrawRect(inventory_focus_rect.Grow(4.0f), new Color(TEAL, 0.96f), false, 1.7f);
		}
	}
}

public partial class Desktop : Hub
{
	protected void _open_results(bool victory)
	{
		results_open = true;
		results_keyboard_focus = true;
		results_victory = victory;
		results_t = game.reduced_motion ? 1.0f : 0.0f;
		results_reduced_settled = game.reduced_motion;
		results_reward_audio_played = false;
		if (game.reduced_motion)
		{
			if (fx != null)
				fx.ClearAll();
			if (victory)
				_play_results_reward_audio();
			return;
		}
		if (fx != null && victory)
		{
			fx.Glow("gold", new Vector2(950, 360), 460.0f, 1.3f);
			fx.Burst("star", new Vector2(950, 350), 1.6f);
			fx.Shake(4.0f, 0.25f);
			if ((int)battle_reward > 0)
				fx.Coins(new Vector2(950, 470), new Vector2(1560, 46), (int)battle_reward);
		}
	}

	protected void _play_results_reward_audio()
	{
		if (results_reward_audio_played || !results_victory)
			return;
		if (battle_dungeon_artifact != "")
		{
			results_reward_audio_played = true;
			AudioManager.play_sfx("relic_reward");
		}
		else if ((int)battle_reward > 0)
		{
			results_reward_audio_played = true;
			AudioManager.play_sfx("coin_reward");
		}
	}

	protected float _results_time_for_presentation()
	{
		return game != null && game.reduced_motion ? 1.0f : results_t;
	}

	protected void _update_results(float delta)
	{
		if (!results_open)
			return;
		if (game.reduced_motion)
		{
			if (results_t < 1.0f)
				results_t = 1.0f;
			if (!results_reduced_settled)
			{
				if (fx != null)
					fx.ClearAll();
				if (results_victory)
					_play_results_reward_audio();
				results_reduced_settled = true;
			}
			return;
		}
		results_reduced_settled = false;
		if (results_t >= 2.5f)
			return;
		var before = results_t;
		results_t += delta;
		if (results_victory && before < 1.0f && results_t >= 1.0f)
		{
			if (fx != null)
			{
				fx.Glow("gold", new Vector2(1445, 245), 320.0f, 1.1f);
				fx.Burst("star", new Vector2(1445, 245), 1.25f);
				if ((int)battle_reward > 0)
					fx.Coins(new Vector2(1445, 265), new Vector2(1560, 46), (int)battle_reward);
			}
			_play_results_reward_audio();
		}
	}

	protected GdDictionary _battle_keyboard_hint_copy()
	{
		if (battle.result != "")
		{
			if (battle_reward_pending)
				return new GdDictionary { ["first"] = "REWARD SAVE PENDING  ·  ENTER / A RETRY", ["second"] = "ESC / B OPENS THE STAY / LEAVE CHOICE" };
			return new GdDictionary { ["first"] = "BATTLE COMPLETE", ["second"] = "ENTER / A RETURNS TO THE ROUTE" };
		}
		if (battle_keyboard_focus && battle.selected >= 0)
			return new GdDictionary { ["first"] = "LEGAL TARGET  ·  ENTER / A STRIKE", ["second"] = "BACKSPACE CHANGE ATTACKER  ·  Y EXIT  ·  B RETREAT" };
		if (battle_keyboard_focus)
			return new GdDictionary { ["first"] = "ENTER / A READY ATTACKER", ["second"] = "D-PAD / ARROWS / TAB MOVE  ·  Y EXIT" };
		return new GdDictionary { ["first"] = "MOUSE: SELECT ATTACKER, THEN TARGET", ["second"] = "B / Y FOCUS  ·  D-PAD MOVE  ·  B / ESC RETREAT" };
	}

	protected string _battle_campaign_result_status(int stars)
	{
		return $"THIS RUN: {Mathf.Clamp(stars, 0, 3)} / 3 STARS  ·  REWARD SAVED";
	}

	protected GdDictionary _battle_defeat_copy()
	{
		if (battle_dungeon_id != "")
			return new GdDictionary { ["summary"] = "NO ROOM REWARD AWARDED  ·  THIS ROOM REMAINS OPEN", ["next_step"] = "Return to the Dungeon and try this room again." };
		if (battle_arena_tier >= 0)
			return new GdDictionary { ["summary"] = "NO PURSE AWARDED  ·  THE BOUT REMAINS AVAILABLE", ["next_step"] = "Return to Arena to retry or change your formation." };
		return new GdDictionary { ["summary"] = "NO COINS OR STARS AWARDED  ·  THE NODE REMAINS OPEN", ["next_step"] = "Adjust your formation, then return to Campaign to retry." };
	}

	protected void _draw_results_overlay()
	{
		var reveal_time = _results_time_for_presentation();
		DrawRect(new Rect2(130, 0, 1920, 1080), new Color(0.005f, 0.01f, 0.015f, 0.94f));
		_nine_slice(TEX_GILT, new Rect2(540, 96, 1100, 800), 18.0f);
		var survivors = battle.player_alive_total();
		var arena_mode = battle_arena_tier >= 0;
		var dungeon_mode = battle_dungeon_id != "";
		if (results_victory)
		{
			var stars = game.stars_for(survivors);
			if (dungeon_mode)
			{
				var wing = _dungeon_data(battle_dungeon_id);
				var room = AsDictionary(GAME_STATE.DUNGEON_ROOMS[battle_dungeon_floor]);
				_text(SERIF_BOLD, "CHAMBER CLEARED", new Rect2(590, 140, 1000, 48), 34, GOLD, HorizontalAlignment.Center);
				var chamber_title = $"{str(wing.GetValueOrDefault("name", "THE DEEP ROADS"))}  ·  ROOM {battle_dungeon_floor + 1:00}  ·  {str(room["name"])}";
				_text(SANS, chamber_title, new Rect2(590, 196, 1000, 24), 15, MUTED, HorizontalAlignment.Center);
			}
			else if (arena_mode)
			{
				var won_bout = AsDictionary(GAME_STATE.ARENA_BOUTS[battle_arena_tier]);
				_text(SERIF_BOLD, "BOUT WON", new Rect2(590, 140, 1000, 48), 34, GOLD, HorizontalAlignment.Center);
				_text(SANS, $"{str(won_bout["name"])}  ·  THE ASHEN CIRCUIT", new Rect2(590, 196, 1000, 24), 15, MUTED, HorizontalAlignment.Center);
			}
			else
			{
				_text(SERIF_BOLD, $"NODE {stage_index + 1:00} CLEARED", new Rect2(590, 140, 1000, 48), 34, GOLD, HorizontalAlignment.Center);
				_text(SANS, str(AsDictionary(GAME_STATE.STAGES[stage_index])["name"]), new Rect2(590, 196, 1000, 24), 15, MUTED, HorizontalAlignment.Center);
			}
			if (!arena_mode && !dungeon_mode)
			{
				for (var i = 0; i < 3; i++)
				{
					var start = 0.15f + i * 0.3f;
					var slam = Mathf.Clamp((reveal_time - start) / 0.28f, 0.0f, 1.0f);
					if (slam <= 0.0f)
						continue;
					var c1 = 1.70158f;
					var c3 = c1 + 1.0f;
					var eased = 1.0f + c3 * Mathf.Pow(slam - 1.0f, 3.0f) + c1 * Mathf.Pow(slam - 1.0f, 2.0f);
					var star_scale = 0.4f + 0.6f * eased;
					var center = new Vector2(950 + i * 140, 350);
					var earned = i < stars;
					if (earned && slam < 1.0f)
					{
						var ray_size = 130.0f + slam * 250.0f;
						DrawTextureRect(FX_STAR_RAYS, new Rect2(center - Vector2.One * ray_size * 0.5f, Vector2.One * ray_size), false, new Color(1, 0.95f, 0.8f, 0.75f * (1.0f - slam)));
					}
					var star_rect = new Rect2(center - Vector2.One * 46.0f * star_scale, Vector2.One * 92.0f * star_scale);
					DrawTextureRect(STAR_ICON, star_rect, false, new Color(1, 1, 1, earned ? 1.0f : 0.16f));
				}
			}
			var coins_shown = (int)((float)battle_reward * Mathf.Clamp(reveal_time / 0.8f, 0.0f, 1.0f));
			if (arena_mode || dungeon_mode)
			{
				var burst = Mathf.Clamp(reveal_time / 0.6f, 0.0f, 1.0f);
				var burst_size = 260.0f + burst * 180.0f;
				DrawTextureRect(FX_COINS, new Rect2(new Vector2(950, 380) - Vector2.One * burst_size * 0.5f, Vector2.One * burst_size), false, new Color(1, 0.95f, 0.8f, 0.85f * (1.0f - burst)));
			}
			var purse_line = $"+{coins_shown} COINS";
			if (dungeon_mode && battle_reward_gems > 0)
				purse_line += $"  ·  +{battle_reward_gems} GEMS";
			var purse_font_size = battle_reward_gems > 0 ? 36 : 40;
			_text(SERIF_BOLD, purse_line, new Rect2(590, 452, 1000, 56), purse_font_size, GOLD, HorizontalAlignment.Center);
			if (dungeon_mode)
			{
				if (battle_dungeon_artifact != "")
				{
					var found = game.artifact_by_id(battle_dungeon_artifact);
					var cache_note = $"BOSS CACHE  ·  {str(found.GetValueOrDefault("name", "RELIC SECURED"))}";
					_text(SANS, cache_note, new Rect2(590, 516, 1000, 24), 14, GOLD, HorizontalAlignment.Center);
				}
				else if (battle_dungeon_floor == GAME_STATE.DUNGEON_ROOMS.Count - 1 && battle_reward_gems > 0)
					_text(SANS, "BOSS CACHE  ·  THEMED RELICS EXHAUSTED  ·  COIN SUBSTITUTE", new Rect2(590, 516, 1000, 24), 14, MUTED, HorizontalAlignment.Center);
				else if (battle_dungeon_floor == GAME_STATE.DUNGEON_ROOMS.Count - 1)
					_text(SANS, "BOSS CACHE  ·  ALREADY CLAIMED", new Rect2(590, 516, 1000, 24), 14, MUTED, HorizontalAlignment.Center);
				else
				{
					var next_room_note = $"ROOM {battle_dungeon_floor + 1} OF {GAME_STATE.DUNGEON_ROOMS.Count} CLEARED  ·  THE NEXT SEAL IS OPEN";
					_text(SANS, next_room_note, new Rect2(590, 516, 1000, 24), 14, MUTED, HorizontalAlignment.Center);
				}
			}
			else if (arena_mode)
				_text(SANS, "The circuit pays in full. No stars are kept here.", new Rect2(590, 516, 1000, 24), 14, MUTED, HorizontalAlignment.Center);
			else
				_text(SANS, _battle_campaign_result_status(stars), new Rect2(590, 516, 1000, 24), 14, MUTED, HorizontalAlignment.Center);
		}
		else
		{
			if (dungeon_mode)
			{
				var wing = _dungeon_data(battle_dungeon_id);
				var room = AsDictionary(GAME_STATE.DUNGEON_ROOMS[battle_dungeon_floor]);
				_text(SERIF_BOLD, "THE DEPTHS HOLD", new Rect2(590, 170, 1000, 48), 34, new Color("df9d8b"), HorizontalAlignment.Center);
				var defeat_note = $"{str(wing.GetValueOrDefault("name", "THE DEEP ROADS"))}  ·  {str(room["name"])} remains sealed.";
				_text(SANS, defeat_note, new Rect2(590, 230, 1000, 24), 15, MUTED, HorizontalAlignment.Center);
			}
			else if (arena_mode)
			{
				var lost_bout = AsDictionary(GAME_STATE.ARENA_BOUTS[battle_arena_tier]);
				_text(SERIF_BOLD, "BOUT LOST", new Rect2(590, 170, 1000, 48), 34, new Color("df9d8b"), HorizontalAlignment.Center);
				_text(SANS, $"{str(lost_bout["name"])}  ·  The circuit keeps its coins.", new Rect2(590, 230, 1000, 24), 15, MUTED, HorizontalAlignment.Center);
			}
			else
			{
				var stage = AsDictionary(GAME_STATE.STAGES[stage_index]);
				_text(SERIF_BOLD, "THE ROAD CONTINUES", new Rect2(590, 170, 1000, 48), 34, new Color("df9d8b"), HorizontalAlignment.Center);
				_text(SANS, $"Defeat at Node {stage_index + 1:00}  ·  {str(stage["name"])}", new Rect2(590, 230, 1000, 24), 15, MUTED, HorizontalAlignment.Center);
			}
			var defeat_copy = _battle_defeat_copy();
			_text_fit(SANS, str(defeat_copy.GetValueOrDefault("summary", "")), new Rect2(590, 368, 1000, 24), 15, 12, new Color("df9d8b"), HorizontalAlignment.Center);
			_text_fit(SANS, str(defeat_copy.GetValueOrDefault("next_step", "")), new Rect2(590, 402, 1000, 24), 14, 11, MUTED, HorizontalAlignment.Center);
		}
		var pip_start = 1090.0f - 9.0f * 44.0f * 0.5f + 22.0f;
		for (var i = 0; i < 9; i++)
		{
			var alive = i < survivors;
			var pip_center = new Vector2(pip_start + i * 44.0f, 590);
			DrawCircle(pip_center, 11.0f, alive ? new Color(GOLD, 0.85f) : new Color(0.12f, 0.15f, 0.16f, 0.9f));
			DrawCircle(pip_center, 11.0f, new Color(GOLD, 0.35f), false, 1.5f);
		}
		_text(SANS, $"SURVIVORS  {survivors} / 9", new Rect2(590, 618, 1000, 22), 13, MUTED, HorizontalAlignment.Center);
		if (results_victory)
		{
			var chest_rect = new Rect2(1350, 150, 190, 190);
			DrawTextureRect(reveal_time >= 1.0f ? CHEST_OPEN : CHEST_CLOSED, chest_rect, false);
			if (arena_mode)
			{
				var medal_keys = new[] { "bronze", "silver", "gold" };
				var medal_key = medal_keys[Mathf.Min(battle_arena_tier, 2)];
				var stamp = Mathf.Clamp((reveal_time - 0.55f) / 0.3f, 0.0f, 1.0f);
				if (stamp > 0.0f)
				{
					var eased = 1.0f - Mathf.Pow(1.0f - stamp, 3.0f);
					var ms = 96.0f * (1.6f - 0.6f * eased);
					var mcenter = new Vector2(690, 342);
					if (stamp < 1.0f && !game.reduced_motion)
					{
						var ring = 130.0f + 240.0f * stamp;
						DrawTextureRect(FX_RING, new Rect2(mcenter - Vector2.One * ring * 0.5f, Vector2.One * ring), false, new Color(1, 0.9f, 0.7f, 0.65f * (1.0f - stamp)));
					}
					DrawTextureRect(MEDALS[medal_key], new Rect2(mcenter - Vector2.One * ms * 0.5f, Vector2.One * ms), false, new Color(1, 1, 1, eased));
				}
			}
			else if (dungeon_mode && battle_dungeon_artifact != "")
			{
				var artifact_icon = _relic_icon(battle_dungeon_artifact, TEX_CARD_FACE);
				var stamp = Mathf.Clamp((reveal_time - 0.55f) / 0.3f, 0.0f, 1.0f);
				var eased = 1.0f - Mathf.Pow(1.0f - stamp, 3.0f);
				var relic_size = 112.0f * (1.4f - 0.4f * eased);
				var relic_center = new Vector2(690, 342);
				if (stamp < 1.0f && !game.reduced_motion)
				{
					var ring = 130.0f + 240.0f * stamp;
					var ring_rect = new Rect2(relic_center - Vector2.One * ring * 0.5f, Vector2.One * ring);
					DrawTextureRect(FX_RING, ring_rect, false, new Color(1, 0.9f, 0.7f, 0.65f * (1.0f - stamp)));
				}
				var relic_rect = new Rect2(relic_center - Vector2.One * relic_size * 0.5f, Vector2.One * relic_size);
				DrawTextureRect(artifact_icon, relic_rect, false, new Color(1, 1, 1, eased));
			}
		}
		var return_label = "RETURN TO CAMPAIGN";
		if (arena_mode)
			return_label = "RETURN TO ARENA";
		else if (dungeon_mode)
			return_label = "RETURN TO DUNGEON";
		_draw_button(RESULTS_CONTINUE_RECT, return_label, true);
		if (results_keyboard_focus)
			DrawRect(RESULTS_CONTINUE_RECT.Grow(4.0f), new Color(TEAL, 0.92f), false, 1.5f);
		_text(SANS, "ENTER / SPACE TO RETURN  ·  ESC KEEPS THIS SUMMARY OPEN", RESULTS_KEYBOARD_HINT_RECT, 9, MUTED, HorizontalAlignment.Center);
	}
}

public partial class Desktop : Hub
{
	protected void _build_town_viewport()
	{
		if (town_viewport != null)
			return;
		// Town trophy is created only when the Records tab is first opened.
		town_viewport = new SubViewport();
		_viewport_sync_key = "";
		town_viewport.Size = new Vector2I(430, 250);
		town_viewport.TransparentBg = true;
		town_viewport.RenderTargetUpdateMode = SubViewport.UpdateModeEnum.Disabled;
		AddChild(town_viewport);
		var scene_root = new Node3D();
		town_viewport.AddChild(scene_root);
		town_medallion_spin = new Node3D();
		scene_root.AddChild(town_medallion_spin);
		var medallion = RECORDS_MEDALLION;
		if (medallion is PackedScene medallion_scene)
		{
			var instance = medallion_scene.Instantiate();
			if (instance is Node3D medal)
			{
				town_medallion_spin.AddChild(medal);
				var bounds = _node_bounds(medal);
				var longest = Mathf.Max(bounds.Size.X, Mathf.Max(bounds.Size.Y, bounds.Size.Z));
				if (longest > 0.001f)
				{
					var factor = 2.5f / longest;
					medal.Scale = Vector3.One * factor;
					bounds = _node_bounds(medal);
					medal.Position = new Vector3(
						medal.Position.X - (bounds.Position.X + bounds.Size.X * 0.5f),
						medal.Position.Y - bounds.Position.Y,
						medal.Position.Z - (bounds.Position.Z + bounds.Size.Z * 0.5f));
				}
			}
		}
		var camera = new Camera3D();
		camera.Position = new Vector3(0, 1.5f, 4.6f);
		camera.RotationDegrees = new Vector3(-3, 0, 0);
		camera.Fov = 42.0f;
		town_viewport.AddChild(camera);
		camera.Current = true;
		_begin_light_group(0);
		var key_light = _make_directional_light(new Color("ffe2b0"), 1.4f, new Vector3(-40, -30, 0));
		town_viewport.AddChild(key_light);
		var rim = _make_omni_light(new Color("6fd0de"), 14.0f, 8.0f, new Vector3(-2.5f, 2.5f, -1.5f));
		town_viewport.AddChild(rim);
	}

	protected void _update_town(float delta)
	{
		if (town_medallion_spin != null && modal == "town" && town_tab == 1 && !game.reduced_motion)
			town_medallion_spin.RotateY(delta * 0.5f);
	}

	protected GdArray _town_services()
	{
		return new GdArray
		{
			new GdArray { new Rect2(305, 360, 760, 270), "campaign" },
			new GdArray { new Rect2(1110, 360, 760, 270), "inventory" },
			new GdArray { new Rect2(305, 650, 760, 270), "shop" },
			new GdArray { new Rect2(1110, 650, 760, 270), "summon" },
		};
	}

	protected GdDictionary _town_stats()
	{
		var stars_total = 0;
		foreach (Variant key in game.stars.Keys)
			stars_total += game.stars.GetValueOrDefault(str(key), 0).AsInt32();
		var owned = 0;
		foreach (Variant unit_value in game.all_units())
			if (game.owned.Contains(str(AsDictionary(unit_value)["id"])))
				owned++;
		return new GdDictionary
		{
			["stars"] = stars_total,
			["cleared"] = game.completed,
			["owned"] = owned,
			["rites"] = game.summon_count,
			["relics"] = game.artifacts_owned.Count,
		};
	}

	protected void _draw_desktop_town()
	{
		_draw_page_backdrop(_lazy_texture(TOWN_HALL_PATH, WORLD_SETTLEMENT));
		_section_header("THE TOWN HALL", "Shelter on the Ashen Road", "Records of your expedition and the services that keep it moving.");
		_text(SANS, $"{game.tokens} TOKENS  ·  {game.coins} COINS", new Rect2(1405, 274, 460, 26), 16, GOLD, HorizontalAlignment.Right);
		var tabs = new[] { "SERVICES", "RECORDS", "FACTIONS" };
		for (var t = 0; t < 3; t++)
			_draw_tab(_town_tab_rect(t), tabs[t], town_tab == t);
		if (town_keyboard_focus)
			DrawRect(_town_tab_focus_rect().Grow(3.0f), new Color(TEAL, 0.96f), false, 1.5f);
		_text(SANS, "TAB / D-PAD FOCUS  ·  ENTER / A SELECT", new Rect2(890, 309, 500, 18), 9, MUTED);
		if (town_tab == 0)
			_draw_town_services();
		else if (town_tab == 1)
			_draw_town_records();
		else
			_draw_town_factions();
		if (notice != "")
			_text(SANS, notice, TOWN_NOTICE_RECT, 13, new Color("e6ad94"));
	}

	protected void _draw_town_services()
	{
		var services = new GdArray
		{
			new GdArray { "WAR TABLE", "Plan the next stage push.", "campaign" },
			new GdArray { "FORGE", "Equip and upgrade relics.", "forge" },
			new GdArray { "QUARTERMASTER", "Trade coins for relics.", "shop" },
			new GdArray { "THE SIGIL SUMMONS", "Four banners, four pities.", "summon" },
		};
		var service_rects = _town_services();
		for (var i = 0; i < services.Count; i++)
		{
			var entry = AsGodotArray(services[i]);
			var rect = AsGodotArray(service_rects[i])[0].AsRect2();
			DrawRect(rect.Grow(7), new Color(0, 0, 0, 0.45f));
			if (TEX_GLOW_GOLD != null)
				DrawTextureRect(TEX_GLOW_GOLD, new Rect2(rect.Position + new Vector2(-24, -18), rect.Size + new Vector2(48, 40)), false, new Color(1, 0.86f, 0.55f, 0.16f));
			var hovered = _hovered(rect);
			_draw_ornate_panel(rect, hovered ? 0.94f : 0.86f);
			DrawRect(rect, new Color(GOLD, hovered ? 0.82f : 0.42f), false, 1.0f);
			var icon_key = str(entry[2]);
			DrawTextureRect(ICONS.GetValueOrDefault(icon_key, ICONS["town"]), new Rect2(rect.Position + new Vector2(44, 60), new Vector2(150, 150)), false, new Color(1, 1, 1, 0.95f));
			_text(SERIF_BOLD, str(entry[0]), new Rect2(rect.Position.X + 234, rect.Position.Y + 64, 490, 34), 24, INK);
			_text(SANS, str(entry[1]), new Rect2(rect.Position.X + 234, rect.Position.Y + 110, 490, 24), 14, MUTED);
			DrawLine(new Vector2(rect.Position.X + 234, rect.Position.Y + 156), new Vector2(rect.Position.X + 716, rect.Position.Y + 156), new Color(GOLD, 0.3f), 1.0f);
			_text(SANS, "OPEN  ›", new Rect2(rect.Position.X + 234, rect.Position.Y + 186, 490, 22), 13, TEAL);
		}
	}

	protected void _draw_town_records()
	{
		var records_panel = new Rect2(505, 360, 920, 460);
		_draw_ornate_panel(records_panel, 0.96f);
		_draw_panel_heading(records_panel, "RECORDS OF THE ROAD", 22, HorizontalAlignment.Center);
		if (town_viewport != null)
			DrawTextureRect(town_viewport.GetTexture(), new Rect2(545, 444, 380, 300), false);
		_text(SANS, "The road remembers.", new Rect2(545, 756, 380, 20), 12, MUTED, HorizontalAlignment.Center);
		var stats = _town_stats();
		var battle_nodes = 0;
		for (var index = 0; index < GAME_STATE.STAGES.Count; index++)
			if (game.campaign_stage_is_battle(index))
				battle_nodes++;
		var rows = new GdArray
		{
			new GdArray { "STARS EARNED", $"{stats.GetValueOrDefault("stars", 0).AsInt32()} / {battle_nodes * 3}" },
			new GdArray { "NODES CLEARED", $"{stats.GetValueOrDefault("cleared", 0).AsInt32()} / {GAME_STATE.STAGES.Count}" },
			new GdArray { "COLLECTION", $"{stats.GetValueOrDefault("owned", 0).AsInt32()} / {game.all_units().Count} UNITS" },
			new GdArray { "RITES PERFORMED", str(stats.GetValueOrDefault("rites", 0)) },
			new GdArray { "RELICS RECOVERED", $"{stats.GetValueOrDefault("relics", 0).AsInt32()} / {GAME_STATE.ARTIFACTS.Count}" },
		};
		for (var i = 0; i < rows.Count; i++)
		{
			var row = AsGodotArray(rows[i]);
			var y = 456 + i * 52;
			_text(SANS, str(row[0]), new Rect2(975, y, 280, 22), 13, MUTED);
			_text(SERIF_BOLD, str(row[1]), new Rect2(1235, y - 4, 150, 28), 17, GOLD, HorizontalAlignment.Right);
			DrawLine(new Vector2(975, y + 34), new Vector2(1385, y + 34), new Color(GOLD, 0.22f), 1.0f);
		}
	}

	protected void _draw_town_factions()
	{
		_text(SANS, "FACTION BINDINGS  ·  each level grants +2% Strength to that element", new Rect2(305, 352, 1400, 20), 13, TEAL);
		for (var i = 0; i < GAME_STATE.FACTIONS.Count; i++)
		{
			var element = str(GAME_STATE.FACTIONS[i]);
			var rect = _faction_rect(i);
			var level = game.faction_level(element);
			var maxed = game.faction_cost(element) == -1;
			var afford = !maxed && game.coins >= game.faction_cost(element);
			var tint = ELEMENT_TINTS.GetValueOrDefault(element, GOLD);
			_draw_ornate_panel(rect, 0.94f);
			DrawRect(rect, new Color(tint, 0.62f), false, 1.0f);
			_text(SERIF_BOLD, str(GAME_STATE.FACTION_NAMES.GetValueOrDefault(element, element.ToUpperInvariant())), new Rect2(rect.Position.X + 28, rect.Position.Y + 26, 420, 32), 24, tint);
			_text(SANS, $"LVL {level}  /  {GAME_STATE.FACTION_MAX_LEVEL}", new Rect2(rect.Position.X + 28, rect.Position.Y + 70, 300, 24), 14, MUTED);
			_text(SANS, $"+{game.faction_boost(element)}% STRENGTH TO EVERY {element.ToUpperInvariant()} UNIT", new Rect2(rect.Position.X + 28, rect.Position.Y + 108, 560, 24), 14, TEAL);
			_text(SANS, "Bindings persist with your save and stack with relic bonuses.", new Rect2(rect.Position.X + 28, rect.Position.Y + 144, 560, 22), 12, MUTED);
			_text(SERIF_BOLD, str(level), new Rect2(rect.Position.X + 560, rect.Position.Y + 34, 170, 74), 52, tint, HorizontalAlignment.Center);
			_text(SANS, $"LEVEL  ·  {level} / {GAME_STATE.FACTION_MAX_LEVEL}", new Rect2(rect.Position.X + 560, rect.Position.Y + 110, 170, 18), 10, MUTED, HorizontalAlignment.Center);
			var faction_track = new Rect2(rect.Position.X + 560, rect.Position.Y + 150, 170, 8);
			DrawRect(faction_track, new Color("081318"));
			if (level > 0)
			{
				var faction_ratio = (float)level / GAME_STATE.FACTION_MAX_LEVEL;
				DrawRect(new Rect2(faction_track.Position, new Vector2(faction_track.Size.X * faction_ratio, faction_track.Size.Y)), tint);
			}
			DrawRect(faction_track, new Color(tint, 0.4f), false, 1.0f);
			if (maxed)
				_text(SERIF_BOLD, "MAXIMUM BINDING", new Rect2(rect.Position.X + 28, rect.Position.Y + 188, 400, 30), 17, GOLD);
			else
			{
				_text(SANS, $"NEXT LEVEL  ·  +{GAME_STATE.FACTION_GAIN}% STRENGTH", new Rect2(rect.Position.X + 28, rect.Position.Y + 164, 360, 16), 10, TEAL);
				_draw_button(_faction_upgrade_rect(i), $"{game.faction_cost(element)} COINS", afford);
			}
		}
	}

	protected Rect2 _faction_rect(int index)
	{
		var col = index % 2;
		var row = index / 2;
		return new Rect2(305.0f + col * 805.0f, 390.0f + row * 270.0f, 760.0f, 250.0f);
	}

	protected Rect2 _faction_upgrade_rect(int index)
	{
		var rect = _faction_rect(index);
		return new Rect2(rect.Position + new Vector2(28, 184), new Vector2(240, 50));
	}

	protected void _draw_tab(Rect2 tab, string label, bool active)
	{
		_draw_button(tab, label, active);
		if (active)
			DrawRect(new Rect2(tab.Position.X + 8, tab.End.Y - 4, tab.Size.X - 16, 3), new Color(GOLD, 0.95f));
	}

	protected Rect2 _town_tab_rect(int i)
	{
		return new Rect2(305.0f + i * 186.0f, 296.0f, 170.0f, 44.0f);
	}

	protected Rect2 _town_tab_focus_rect()
	{
		return _town_tab_rect(Mathf.Clamp(town_focus_index, 0, 2));
	}

	protected void _town_move_keyboard_focus(int direction)
	{
		if (!town_keyboard_focus)
		{
			town_focus_index = town_tab;
			if (direction < 0)
				town_focus_index = Mathf.PosMod(town_focus_index + direction, 3);
		}
		else
			town_focus_index = Mathf.PosMod(town_focus_index + direction, 3);
		town_keyboard_focus = true;
	}

	protected void _town_activate_keyboard_focus()
	{
		if (!town_keyboard_focus)
		{
			town_focus_index = town_tab;
			town_keyboard_focus = true;
		}
		_select_town_tab(town_focus_index, true);
	}

	protected void _select_town_tab(int index, bool keyboard_activation = false)
	{
		town_tab = Mathf.Clamp(index, 0, 2);
		town_keyboard_focus = keyboard_activation;
		town_focus_index = town_tab;
		if (town_tab == 1 && town_viewport == null)
			_build_town_viewport();
		_viewport_sync_key = "";
		_sync_viewport_updates();
		notice = "";
		_fx_page_ping(_town_tab_rect(town_tab).GetCenter(), GOLD, 88.0f);
	}

	protected void _desktop_town_click(Vector2 pos)
	{
		for (var t = 0; t < 3; t++)
		{
			if (_town_tab_rect(t).HasPoint(pos))
			{
				_select_town_tab(t);
				return;
			}
		}
		if (town_tab == 0)
		{
			var services = _town_services();
			foreach (Variant entry_value in services)
			{
				var entry = AsGodotArray(entry_value);
				if (entry[0].AsRect2().HasPoint(pos))
				{
					_navigate(str(entry[1]));
					return;
				}
			}
		}
		else if (town_tab == 2)
		{
			for (var i = 0; i < GAME_STATE.FACTIONS.Count; i++)
			{
				var element = str(GAME_STATE.FACTIONS[i]);
				if (game.faction_cost(element) >= 0 && _faction_upgrade_rect(i).HasPoint(pos))
				{
					var cost_before = game.faction_cost(element);
					var outcome = game.level_faction(element);
					notice = outcome.GetValueOrDefault("ok", false).AsBool()
						? $"{str(GAME_STATE.FACTION_NAMES.GetValueOrDefault(element, element))} binding at +{game.faction_boost(element)}% Strength."
						: str(outcome.GetValueOrDefault("error", ""));
					if (outcome.GetValueOrDefault("ok", false).AsBool())
					{
						var faction_point = _faction_rect(i).Position + new Vector2(148, 209);
						_fx_page_spend(faction_point, cost_before, 5);
						var faction_tint = ELEMENT_TINTS.GetValueOrDefault(element, GOLD);
						_fx_page_reward(faction_point, faction_tint, "teal");
					}
				return;
			}
		}
	}

	protected GdArray _arena_bout_rects()
	{
		return new GdArray
		{
			new Rect2(830, 364, 1035, 156),
			new Rect2(830, 536, 1035, 156),
			new Rect2(830, 708, 1035, 156),
		};
	}

	protected void _build_arena_viewport()
	{
		if (arena_viewport != null)
			return;
		arena_viewport = new SubViewport();
		_viewport_sync_key = "";
		arena_viewport.Size = new Vector2I(470, 400);
		arena_viewport.TransparentBg = true;
		arena_viewport.RenderTargetUpdateMode = SubViewport.UpdateModeEnum.Disabled;
		AddChild(arena_viewport);
		var scene_root = new Node3D();
		arena_viewport.AddChild(scene_root);
		arena_totem_spin = new Node3D();
		scene_root.AddChild(arena_totem_spin);
		var totem = ARENA_TOTEM;
		if (totem is PackedScene totem_scene)
		{
			var instance = totem_scene.Instantiate();
			if (instance is Node3D idol)
			{
				arena_totem_spin.AddChild(idol);
				var bounds = _node_bounds(idol);
				var longest = Mathf.Max(bounds.Size.X, Mathf.Max(bounds.Size.Y, bounds.Size.Z));
				if (longest > 0.001f)
				{
					var factor = 2.9f / longest;
					idol.Scale = Vector3.One * factor;
					bounds = _node_bounds(idol);
					idol.Position = new Vector3(
						idol.Position.X - (bounds.Position.X + bounds.Size.X * 0.5f),
						idol.Position.Y - bounds.Position.Y,
						idol.Position.Z - (bounds.Position.Z + bounds.Size.Z * 0.5f));
				}
			}
		}
		var camera = new Camera3D();
		camera.Position = new Vector3(0, 1.9f, 5.4f);
		camera.RotationDegrees = new Vector3(-6, 0, 0);
		camera.Fov = 42.0f;
		arena_viewport.AddChild(camera);
		camera.Current = true;
		_begin_light_group(0);
		var key_light = _make_directional_light(new Color("ffd9a6"), 1.5f, new Vector3(-38, -25, 0));
		arena_viewport.AddChild(key_light);
		var rim = _make_omni_light(new Color("7fb8d8"), 12.0f, 8.0f, new Vector3(-2.4f, 3.0f, -1.4f));
		arena_viewport.AddChild(rim);
		var ember = _make_omni_light(new Color("ffb066"), 10.0f, 7.0f, new Vector3(1.8f, 1.2f, 2.0f));
		arena_viewport.AddChild(ember);
		var chest = DOOM_CHEST;
		if (chest is PackedScene chest_scene)
		{
			var chest_instance = chest_scene.Instantiate();
			if (chest_instance is Node3D chest_3d)
			{
				chest_3d.Name = "DoomChest";
				scene_root.AddChild(chest_3d);
				var chest_bounds = _node_bounds(chest_3d);
				var chest_longest = Mathf.Max(chest_bounds.Size.X, Mathf.Max(chest_bounds.Size.Y, chest_bounds.Size.Z));
				if (chest_longest > 0.001f)
					chest_3d.Scale = Vector3.One * (1.1f / chest_longest);
				chest_bounds = _node_bounds(chest_3d);
				chest_3d.Position = new Vector3(
					1.55f - (chest_bounds.Position.X + chest_bounds.Size.X * 0.5f),
					-chest_bounds.Position.Y,
					0.6f);
				var chest_light = _make_omni_light(new Color("ffd9a6"), 7.0f, 3.5f, new Vector3(1.55f, 1.1f, 1.4f));
				arena_viewport.AddChild(chest_light);
			}
		}
	}

	protected void _update_arena(float delta)
	{
		if (arena_totem_spin != null && modal == "arena" && !game.reduced_motion)
			arena_totem_spin.RotateY(delta * 0.35f);
	}
}

// Chunk: D10
// Source: scripts/desktop.gd lines 6282-7004 of 12431.
public partial class Desktop : Hub
{
	protected void _draw_desktop_arena()
	{
		_draw_page_backdrop(_lazy_texture(ARENA_BG_PATH, WORLD_SETTLEMENT));
		_section_header("THE ASHEN CIRCUIT", "Exhibition bouts", "Three fixed bouts, fixed purses. No stars, no stage progress — coin and crowns only.");
		_text(SANS, $"{game.coins} COINS", new Rect2(1465, 274, 400, 26), 16, GOLD, HorizontalAlignment.Right);
		var totem_panel = new Rect2(305, 300, 470, 550);
		_draw_ornate_panel(totem_panel, 0.96f);
		_draw_panel_heading(totem_panel, "CIRCUIT TOTEM", 20, HorizontalAlignment.Center);
		if (arena_viewport != null)
			DrawTextureRect(arena_viewport.GetTexture(), new Rect2(325, 356, 430, 400), false);
		_text(SANS, "BOUTS PAY INTO YOUR PURSE", new Rect2(325, 776, 430, 20), 11, TEAL, HorizontalAlignment.Center);
		_text(SANS, "Exhibition rules: no stars, no stage progress.", new Rect2(325, 802, 430, 20), 11, MUTED, HorizontalAlignment.Center);
		var lamp_a = 0.7f;
		var lamp_b = 0.7f;
		if (native_atmosphere != null)
		{
			lamp_a = native_atmosphere.Call("sample_lantern", 6, elapsed, game.reduced_motion).AsSingle();
			lamp_b = native_atmosphere.Call("sample_lantern", 7, elapsed, game.reduced_motion).AsSingle();
		}
		DrawTextureRect(WORLD_LIGHT, new Rect2(1420, 140, 300, 160), true, new Color(1.0f, 0.6f, 0.26f, 0.20f * lamp_a));
		DrawTextureRect(WORLD_LIGHT, new Rect2(260, 120, 260, 140), true, new Color(1.0f, 0.6f, 0.26f, 0.14f * lamp_b));
		var strip = new Rect2(830, 300, 1035, 48);
		_draw_box(strip, new Color("132229"), new Color(GOLD, 0.4f));
		var hero_id = str(GAME_STATE.HERO["id"]);
		_draw_art_cover(_unit_portrait(hero_id), new Rect2(strip.Position.X + 8, strip.Position.Y + 6, 48, 36));
		_text(SANS, "FIGHTER", new Rect2(strip.Position.X + 68, strip.Position.Y + 6, 140, 16), 10, GOLD);
		_text(SERIF_BOLD, str(GAME_STATE.HERO["name"]), new Rect2(strip.Position.X + 68, strip.Position.Y + 21, 260, 22), 15, INK);
		var deck_ok = game.deck_ready();
		_text(SANS, deck_ok ? "DECK READY  ·  8 / 8" : "DECK NOT READY  ·  OPEN THE DECK",
			new Rect2(strip.Position.X + 350, strip.Position.Y + 15, 360, 20), 13,
			deck_ok ? TEAL : new Color("df9d8b"), HorizontalAlignment.Center);
		_text(SANS, "EXHIBITION  ·  NO STARS  ·  NO STAGE PROGRESS", new Rect2(strip.Position.X + 700, strip.Position.Y + 16, 315, 18), 11, MUTED, HorizontalAlignment.Right);
		var rects = _arena_bout_rects();
		var flavor = new[] { "Clean scrap. No elements yet.", "Fire joins the circuit.", "Fire and frost both. Bring your best." };
		for (var tier = 0; tier < rects.Count; tier++)
		{
			var rect = rects[tier].AsRect2();
			var bout = AsDictionary(GAME_STATE.ARENA_BOUTS[tier]);
			var hovered = _hovered(rect);
			_draw_ornate_panel(rect, hovered ? 0.96f : 0.88f);
			DrawRect(rect, new Color(GOLD, hovered ? 0.8f : 0.4f), false, 1.0f);
			var card_frame = new Rect2(rect.Position.X + 17, rect.Position.Y + 7, 106, 142);
			var frame_key = "unit-rare";
			var card_art = _card_frame_aperture(card_frame, frame_key);
			DrawRect(card_art, new Color("17282d"));
			_draw_art_cover(HOLLOW_PORTRAIT, card_art);
			DrawTextureRect(CARD_FRAMES[frame_key], card_frame, false);
			var tx = rect.Position.X + 144;
			_text(SERIF_BOLD, str(bout["name"]), new Rect2(tx, rect.Position.Y + 22, 800, 28), 23, INK);
			_text(SANS, $"RIVAL {str(bout["hero"]).ToUpperInvariant()}   ·   +{bout.GetValueOrDefault("modifier", 0).AsInt32()} STRENGTH",
				new Rect2(tx, rect.Position.Y + 56, 800, 22), 13, GOLD);
			_text(SANS, $"PURSE {bout.GetValueOrDefault("purse", 0).AsInt32()} COINS   ·   {flavor[tier]}",
				new Rect2(tx, rect.Position.Y + 86, 800, 22), 12, MUTED);
			_draw_button(new Rect2(1600, rect.Position.Y + 53, 230, 50), "ENTER BOUT", true);
		}
		if (notice != "")
			_text(SANS, notice, new Rect2(305, 872, 1565, 24), 13, new Color("e6ad94"), HorizontalAlignment.Center);
	}

	protected void _desktop_arena_click(Vector2 pos)
	{
		var rects = _arena_bout_rects();
		for (var tier = 0; tier < rects.Count; tier++)
		{
			var rect = rects[tier].AsRect2();
			if (new Rect2(1600, rect.Position.Y + 55, 230, 50).HasPoint(pos))
			{
				if (!game.deck_ready())
				{
					notice = "Select exactly eight units in your deck first.";
					return;
				}
				if (battle.start_arena(game, tier))
				{
					stage_index = -1;
					battle_arena_tier = tier;
					battle_dungeon_id = "";
					battle_dungeon_floor = -1;
					_reset_battle_reward();
					_transition_to("battle");
					_fx_battle_entry(GOLD);
					notice = "";
				}
				return;
			}
		}
	}

	protected void _draw_desktop_battle()
	{
		var dungeon_mode = battle_dungeon_id != "";
		if (dungeon_mode)
		{
			var wing = _dungeon_data(battle_dungeon_id);
			var room = AsDictionary(GAME_STATE.DUNGEON_ROOMS[battle_dungeon_floor]);
			_section_header($"DUNGEON WING  /  {str(wing.GetValueOrDefault("name", "THE DEEP ROADS"))}",
				$"ROOM {battle_dungeon_floor + 1:00}  ·  {str(room["name"])}",
				$"{str(room["subtitle"])}  ·  {str(wing.GetValueOrDefault("element", "")).ToUpperInvariant()} element");
		}
		else if (battle_arena_tier >= 0)
		{
			var arena_bout = AsDictionary(GAME_STATE.ARENA_BOUTS[battle_arena_tier]);
			_section_header($"THE ASHEN CIRCUIT  /  {str(arena_bout["name"])}",
				$"Exhibition bout · purse {arena_bout.GetValueOrDefault("purse", 0).AsInt32()} coins · no stars, no stage progress.", "");
		}
		else
		{
			var stage = AsDictionary(GAME_STATE.STAGES[stage_index]);
			_section_header($"BATTLE  /  NODE {stage_index + 1:00}  ·  {str(stage["name"])}", str(stage["subtitle"]), "");
		}
		_draw_battle_field();
		var result_label = "DEFEAT";
		if (battle.result == "victory")
		{
			if (dungeon_mode)
			{
				if (battle_reward_pending)
					result_label = "VICTORY  ·  REWARD NOT SAVED";
				else if (battle_dungeon_artifact != "")
					result_label = "VICTORY  ·  RELIC SECURED";
				else
					result_label = $"VICTORY  ·  +{battle_reward} COINS";
			}
			else if (battle_arena_tier >= 0)
			{
				if (battle_reward_pending)
					result_label = "VICTORY  ·  PURSE NOT SAVED";
				else
					result_label = $"VICTORY  ·  +{battle_reward} COINS";
			}
			else
			{
				var earned_stars = game.stars_for(battle.player_alive_total());
				if (battle_reward_pending)
					result_label = $"VICTORY  ·  {earned_stars}/3 STARS  ·  REWARD NOT SAVED";
				else
					result_label = $"VICTORY  ·  {earned_stars}/3 STARS  ·  +{battle_reward} COINS";
			}
		}
		_text(SANS, "YOUR SIDE", new Rect2(170, 143, 760, 20), 13, GOLD, HorizontalAlignment.Center);
		_text(SANS, "ENEMY SIDE", new Rect2(1250, 143, 760, 20), 13, new Color("df9d8b"), HorizontalAlignment.Center);
		for (var slot = 0; slot < 6; slot++)
		{
			var player_card = battle.player_card(slot);
			var rect = _battle_slot_rect("player", slot);
			if (player_card.IsEmpty())
				_draw_battle_empty_slot(rect);
			else
			{
				var player_hero = str(player_card.GetValueOrDefault("id", "")) == str(GAME_STATE.HERO["id"]);
				_draw_desktop_card(player_card, rect, player_hero, "player", slot);
			}
		}
		for (var slot = 0; slot < 6; slot++)
		{
			var enemy_card = battle.enemy_card(slot);
			var rect = _battle_slot_rect("enemy", slot);
			if (enemy_card.IsEmpty())
				_draw_battle_empty_slot(rect);
			else
			{
				var enemy_hero = str(enemy_card.GetValueOrDefault("name", "")) == str(battle.enemy_hero.GetValueOrDefault("name", ""));
				_draw_desktop_card(enemy_card, rect, enemy_hero, "enemy", slot);
			}
		}
		_draw_battle_reserves();
		_text(SERIF_BOLD, "VS", new Rect2(1030, 296, 120, 44), 30, GOLD, HorizontalAlignment.Center);
		if (battle.result == "")
		{
			var prompt = battle.selected < 0 ? "PRESS A CARD OF YOURS" : "NOW PRESS AN ENEMY CARD";
			_text(SERIF_BOLD, prompt, new Rect2(950, 356, 280, 46), 15, GOLD, HorizontalAlignment.Center);
			if (battle.selected >= 0)
			{
				var ready = battle.player_card(battle.selected);
				_text(SANS, $"{str(ready.GetValueOrDefault("name", "?"))}  ·  {ready.GetValueOrDefault("strength", 0).AsInt32()} HP",
					new Rect2(950, 402, 280, 20), 12, MUTED, HorizontalAlignment.Center);
			}
		}
		else
			_text(SERIF_BOLD, result_label, new Rect2(950, 352, 280, 70), 19, GOLD, HorizontalAlignment.Center);
		if (notice != "")
			_text(SANS, notice, new Rect2(950, 428, 280, 44), 12, new Color("e6ad94"), HorizontalAlignment.Center);
		var battle_keyboard_hint = _battle_keyboard_hint_copy();
		_text_fit(SANS, str(battle_keyboard_hint.GetValueOrDefault("first", "")), new Rect2(BATTLE_KEYBOARD_HINT_RECT.Position, new Vector2(BATTLE_KEYBOARD_HINT_RECT.Size.X, 13)), 10, 8, MUTED, HorizontalAlignment.Center);
		_text_fit(SANS, str(battle_keyboard_hint.GetValueOrDefault("second", "")), new Rect2(BATTLE_KEYBOARD_HINT_RECT.Position + new Vector2(0, 15), new Vector2(BATTLE_KEYBOARD_HINT_RECT.Size.X, 13)), 10, 8, MUTED, HorizontalAlignment.Center);
		if (battle.result == "")
		{
			_draw_button(new Rect2(975, 700, 110, 46), "GUIDE", false);
			_draw_button(new Rect2(1095, 700, 110, 46), "HISTORY", false);
		}
		else
			_draw_button(new Rect2(970, 700, 240, 64), result_label, true);
		var logs = battle.log_lines;
		var log_start = Mathf.Max(0, logs.Count - 4);
		var log_y = 996;
		for (var i = log_start; i < logs.Count; i++)
		{
			_text(SANS, str(logs[i]), new Rect2(270, log_y, 1640, 20), 12, MUTED, HorizontalAlignment.Center);
			log_y += 20;
		}
		_draw_battle_floaters();
		var danger_ratio = 1.0f;
		foreach (Variant slot_value in battle.alive_player_slots())
		{
			var card = battle.player_card(slot_value.AsInt32());
			var dmax = Mathf.Max(1.0f, card.GetValueOrDefault("max_strength", 1).AsSingle());
			danger_ratio = Mathf.Min(danger_ratio, Mathf.Clamp(card.GetValueOrDefault("strength", 1).AsSingle() / dmax, 0.0f, 1.0f));
		}
		if (danger_ratio < 0.55f)
		{
			var dpower = (0.55f - danger_ratio) / 0.55f;
			DrawTextureRect(TEX_VIGNETTE, new Rect2(-140, 0, 2060, 1080), false, new Color(1.0f, 0.42f, 0.38f, 0.12f + 0.26f * dpower));
		}
	}

	protected Rect2 _battle_slot_rect(string side, int slot)
	{
		var cols = side == "player" ? new[] { 170.0f, 430.0f, 690.0f } : new[] { 1250.0f, 1510.0f, 1770.0f };
		var rows = new[] { 175.0f, BATTLE_SECOND_ROW_Y };
		var col = slot % 3;
		var row = slot < 3 ? 0 : 1;
		return new Rect2(cols[col], rows[row], 240.0f, BATTLE_CARD_HEIGHT);
	}

	protected Rect2 _battle_reserve_count_rect(string side)
	{
		var strip_x = side == "player" ? 170.0f : 1806.0f;
		return new Rect2(strip_x, BATTLE_RESERVE_COUNT_Y, 204.0f, 30.0f);
	}

	protected Rect2 _battle_reserve_icon_rect(string side, int index)
	{
		var strip_x = side == "player" ? 170.0f : 1806.0f;
		return new Rect2(strip_x + index * BATTLE_RESERVE_ICON_STEP, BATTLE_RESERVE_ICON_Y, BATTLE_RESERVE_ICON_SIZE.X, BATTLE_RESERVE_ICON_SIZE.Y);
	}

	protected string _battle_enemy_portrait_id(GdDictionary card)
	{
		var authored_portrait = str(card.GetValueOrDefault("portrait", ""));
		if (authored_portrait != "" && authored_portrait != "hollow")
			return authored_portrait;
		if (battle_arena_tier >= 0 || battle_dungeon_id != "")
			return authored_portrait;
		var enemy_index = -1;
		var enemy_name = str(card.GetValueOrDefault("name", ""));
		for (var i = 0; i < battle.enemy_roster.Count; i++)
		{
			var roster_card = AsDictionary(battle.enemy_roster[i]);
			if (str(roster_card.GetValueOrDefault("name", "")) == enemy_name)
			{
				enemy_index = i;
				break;
			}
		}
		if (enemy_index < 0)
			return authored_portrait;
		return _campaign_enemy_preview_portrait_id(stage_index, enemy_index, battle.enemy_roster);
	}

	protected void _draw_battle_empty_slot(Rect2 rect)
	{
		DrawRect(rect, new Color(0.05f, 0.09f, 0.10f, 0.45f));
		DrawRect(rect, new Color(GOLD, 0.16f), false, 1.0f);
		_text(SANS, "FALLEN", new Rect2(rect.Position.X, rect.Position.Y + rect.Size.Y * 0.47f, rect.Size.X, 20), 12, new Color(GOLD, 0.4f), HorizontalAlignment.Center);
	}

	protected void _draw_battle_reserves()
	{
		foreach (var side in new[] { "player", "enemy" })
		{
			var reserve = side == "player" ? battle.player_reserve : battle.enemy_reserve;
			var tint = side == "player" ? GOLD : new Color("df9d8b");
			_text(SERIF_BOLD, str(reserve.Count), _battle_reserve_count_rect(side), 22, tint, HorizontalAlignment.Center);
			for (var i = 0; i < 3; i++)
			{
				var rect = _battle_reserve_icon_rect(side, i);
				if (i >= reserve.Count)
				{
					DrawRect(rect, new Color(0.05f, 0.09f, 0.10f, 0.4f));
					DrawRect(rect, new Color(GOLD, 0.14f), false, 1.0f);
					continue;
				}
				var unit = AsDictionary(reserve[i]);
				var glow = RARITY_COLORS.GetValueOrDefault(str(unit.GetValueOrDefault("rarity", "common")), RARITY_COLORS["common"]);
				DrawRect(rect, new Color("14242a"));
				DrawRect(rect.Grow(-2), new Color(glow, 0.75f), false, 1.0f);
				var mini_art = new Rect2(rect.Position.X + 5, rect.Position.Y + 6, 50, 44);
				var portrait_override = side == "enemy" ? _battle_enemy_portrait_id(unit) : "";
				_draw_portrait(unit, mini_art, portrait_override);
				_text(SANS, str(unit["name"]), new Rect2(rect.Position.X + 2, rect.Position.Y + 53, rect.Size.X - 4, 14), 8, INK, HorizontalAlignment.Center);
				_text(SANS, str(unit["strength"]), new Rect2(rect.Position.X + 2, rect.Position.Y + 66, rect.Size.X - 4, 15), 10, GOLD, HorizontalAlignment.Center);
			}
		}
	}

	protected void _draw_battle_field()
	{
		var band = new Rect2(0, 132, 2180, 848);
		DrawTextureRect(_lazy_texture(BATTLE_BACKDROP_PATH, WORLD_SETTLEMENT), band, true);
		DrawRect(band, new Color(0.01f, 0.02f, 0.03f, 0.34f));
		if (battle_arena != null)
			DrawTextureRect(battle_arena.GetTexture(), band, false);
		DrawTextureRect(LIGHT_SHAFT, new Rect2(1010, 132, 340, 420), true, new Color(1, 1, 1, 0.18f));
		var lamp_a = 0.65f;
		var lamp_b = 0.65f;
		if (native_atmosphere != null)
		{
			lamp_a = native_atmosphere.Call("sample_lantern", 7, elapsed, game.reduced_motion).AsSingle();
			lamp_b = native_atmosphere.Call("sample_lantern", 8, elapsed, game.reduced_motion).AsSingle();
		}
		DrawTextureRect(WORLD_LIGHT, new Rect2(190, 620, 300, 140), true, new Color(1.0f, 0.62f, 0.27f, 0.16f * lamp_a));
		DrawTextureRect(WORLD_LIGHT, new Rect2(1690, 620, 300, 140), true, new Color(1.0f, 0.62f, 0.27f, 0.16f * lamp_b));
		_draw_mist_bands(470.0f, 0.12f);
		DrawRect(band, new Color(GOLD, 0.35f), false, 1.0f);
	}
}

public partial class Desktop : Hub
{
	protected void _coin_roll(float delta)
	{
		if (game == null)
			return;
		if (coin_shown < 0.0f || game.reduced_motion)
		{
			coin_shown = game.coins;
			return;
		}
		if (Mathf.Abs(coin_shown - game.coins) > 0.5f)
		{
			var gap = Mathf.Abs(game.coins - coin_shown);
			coin_shown = Mathf.MoveToward(coin_shown, game.coins, Mathf.Max(45.0f, gap * 4.0f) * delta);
		}
		else
			coin_shown = game.coins;
	}

	protected void _update_battle_fx()
	{
		var max_seq = 0;
		foreach (Variant event_value in battle.fx_events)
		{
			var event_data = AsDictionary(event_value);
			max_seq = Mathf.Max(max_seq, event_data.GetValueOrDefault("seq", 0).AsInt32());
		}
		if (max_seq < _fx_max_seq)
		{
			fx_spawn.Clear();
			fx_impact_done.Clear();
			lunge = new GdDictionary { ["side"] = "", ["t"] = -1.0f };
			target_mark = new GdDictionary { ["side"] = "", ["t"] = -1.0f };
			status_attach.Clear();
			status_tick.Clear();
			status_out.Clear();
		}
		_fx_max_seq = max_seq;
		var live = new GdDictionary();
		var cue_stack_counts = new GdDictionary();
		foreach (Variant event_value in battle.fx_events)
		{
			var evt = AsDictionary(event_value);
			var seq = evt.GetValueOrDefault("seq", 0).AsInt32();
			live[seq] = true;
			var is_new = !fx_spawn.ContainsKey(seq);
			var event_data = AsDictionary(evt.GetValueOrDefault("data", new GdDictionary()));
			var cue_key = _battle_fx_key(str(evt.GetValueOrDefault("side", "")), event_data.GetValueOrDefault("slot", 0).AsInt32());
			var has_cue = _battle_event_has_ability_cue(evt);
			var stack_index = cue_stack_counts.GetValueOrDefault(cue_key, 0).AsInt32();
			if (is_new)
			{
				fx_spawn[seq] = elapsed;
				_spawn_battle_event(evt, stack_index);
				if (has_cue)
					cue_stack_counts[cue_key] = stack_index + 1;
				if (str(evt.GetValueOrDefault("kind", "")) == "damage")
					_play_battle_damage_sound(evt);
			}
			else if (has_cue)
			{
				var cue_age = elapsed - fx_spawn.GetValueOrDefault(seq, 0.0f).AsSingle();
				if (cue_age >= -1.3f && cue_age <= 1.3f)
					cue_stack_counts[cue_key] = stack_index + 1;
			}
			if (str(evt.GetValueOrDefault("kind", "")) == "damage" && !event_data.IsEmpty()
				&& !fx_impact_done.GetValueOrDefault(seq, false).AsBool()
				&& elapsed >= fx_spawn.GetValueOrDefault(seq, 0.0f).AsSingle())
			{
				fx_impact_done[seq] = true;
				_battle_impact(evt);
			}
		}
		var expired = new List<Variant>();
		foreach (Variant key in fx_spawn.Keys)
			if (!live.ContainsKey(key))
				expired.Add(key);
		foreach (Variant key in expired)
		{
			fx_spawn.Remove(key);
			fx_impact_done.Remove(key);
		}
	}

	protected void _play_battle_damage_sound(GdDictionary evt)
	{
		var data = AsDictionary(evt.GetValueOrDefault("data", new GdDictionary()));
		var element = str(data.GetValueOrDefault("element", ""));
		var sound_id = "attack_melee";
		if (new[] { "fire", "frost", "poison", "lightning" }.Contains(element))
			sound_id = "attack_" + element;
		else if (data.GetValueOrDefault("ranged", false).AsBool())
			sound_id = "attack_ranged";
		AudioManager.play_sfx(sound_id, GD.RandfRange(0.96f, 1.04f));
	}

	protected void _update_nav_slab(float delta)
	{
		var target_x = _nav_rect(_shell_current_navigation_index()).Position.X;
		if (nav_slab_x < 0.0f)
			nav_slab_x = target_x;
		if (game.reduced_motion)
		{
			nav_slab_x = target_x;
			return;
		}
		if (native_slab_spring == null && ClassDB.ClassExists("DeckSpringMotion"))
		{
			native_slab_spring = ClassDB.Instantiate("DeckSpringMotion");
			native_slab_spring.Call("configure", nav_slab_x, target_x, 350.0f, 26.0f, false);
		}
		if (native_slab_spring != null)
		{
			native_slab_spring.Call("set_target", target_x);
			native_slab_spring.Call("step", delta);
			nav_slab_x = native_slab_spring.Call("value").AsSingle();
		}
		else
			nav_slab_x = Mathf.Lerp(nav_slab_x, target_x, 1.0f - Mathf.Exp(-delta * 14.0f));
	}

	protected void _update_bg_pan(float delta)
	{
		var target = 0.0f;
		if (transition_active)
		{
			var p = transition_elapsed / Mathf.Max(0.001f, transition_duration);
			target = 60.0f * transition_direction * Mathf.Sin(Mathf.Pi * p);
		}
		if (game.reduced_motion)
		{
			bg_pan = target;
			return;
		}
		if (native_pan_spring == null && ClassDB.ClassExists("DeckSpringMotion"))
		{
			native_pan_spring = ClassDB.Instantiate("DeckSpringMotion");
			native_pan_spring.Call("configure", bg_pan, target, 160.0f, 34.0f, false);
		}
		if (native_pan_spring != null)
		{
			native_pan_spring.Call("set_target", target);
			native_pan_spring.Call("step", delta);
			bg_pan = native_pan_spring.Call("value").AsSingle();
		}
		else
			bg_pan = Mathf.Lerp(bg_pan, target, 1.0f - Mathf.Exp(-delta * 9.0f));
	}

	protected float _transition_content_offset()
	{
		if (!transition_active)
			return 0.0f;
		var p = transition_elapsed / Mathf.Max(0.001f, transition_duration);
		if (p < 0.5f)
			return -80.0f * transition_direction * (p / 0.5f);
		return 80.0f * transition_direction * ((1.0f - p) / 0.5f);
	}

	protected void _expire_battle_fx_state()
	{
		if (str(lunge.GetValueOrDefault("key", "")) != "" && elapsed - lunge.GetValueOrDefault("t", -1.0f).AsSingle() >= LUNGE_DURATION)
			lunge = new GdDictionary { ["key"] = "", ["target"] = "", ["t"] = -1.0f };
		if (str(target_mark.GetValueOrDefault("key", "")) != "" && elapsed - target_mark.GetValueOrDefault("t", -1.0f).AsSingle() >= 0.45f)
			target_mark = new GdDictionary { ["key"] = "", ["t"] = -1.0f };
		foreach (var clock in new[] { hit_shake, hit_tint })
		{
			foreach (Variant key in clock.Keys)
				if (clock.GetValueOrDefault(key, -1.0f).AsSingle() >= 0.0f && elapsed - clock.GetValueOrDefault(key, -1.0f).AsSingle() > 1.0f)
					clock[key] = -1.0f;
		}
		foreach (var bank in new[] { status_attach, status_tick, status_out })
		{
			var old_keys = new List<Variant>();
			foreach (Variant key in bank.Keys)
				if (elapsed - bank.GetValueOrDefault(key, 0.0f).AsSingle() > 1.2f)
					old_keys.Add(key);
			foreach (Variant key in old_keys)
				bank.Remove(key);
		}
	}

	protected string _battle_fx_key(string side, int slot)
	{
		return (side.Length > 0 ? side.Substring(0, 1) : "") + slot;
	}

	protected Vector2 _battle_slot_center(string side, int slot)
	{
		return _battle_slot_rect(side, slot).GetCenter() + PAGE_CENTER_OFFSET;
	}

	protected Vector2 _battle_slot_above_center(string side, int slot)
	{
		var card_rect = _battle_slot_rect(side, slot);
		return new Vector2(card_rect.GetCenter().X, card_rect.Position.Y - BATTLE_FX_ABOVE_GAP) + PAGE_CENTER_OFFSET;
	}

	protected string _battle_ability_label(string ability, int amount)
	{
		var amount_labels = new Dictionary<string, string>
		{
			["thorns"] = "THORNS", ["lifesteal"] = "LIFESTEAL", ["chain"] = "CHAIN ARC",
			["trample"] = "TRAMPLE", ["regen"] = "REGEN", ["regenerate"] = "REGEN",
			["resurrect"] = "REVIVED", ["summon"] = "SUMMONED",
		};
		if (amount_labels.ContainsKey(ability))
		{
			var has_positive_amount = new[] { "lifesteal", "regen", "regenerate", "resurrect", "summon" }.Contains(ability);
			var sign = has_positive_amount ? "+" : "-";
			return $"{amount_labels[ability]}  {sign}{amount}";
		}
		var fixed_labels = new Dictionary<string, string>
		{
			["crit"] = "CRITICAL", ["critical"] = "CRITICAL", ["savage"] = "FRENZY",
			["reaper"] = "REAPER", ["dispel"] = "DISPEL", ["piercing"] = "PIERCING",
			["protect"] = "PROTECTED", ["shield"] = "SHIELDED", ["taunt"] = "TAUNT",
			["cleanse"] = "CLEANSE", ["evade"] = "EVADED", ["stealth"] = "STEALTH",
			["scorch"] = "SCORCH", ["deep_chill"] = "DEEP CHILL", ["venom"] = "VENOM", ["surge"] = "SURGE",
		};
		return fixed_labels.GetValueOrDefault(ability, ability.ToUpperInvariant());
	}
}

public partial class Desktop : Hub
{
	protected void _spawn_battle_ability_cue(string ability, string side, int slot, int amount, int stack_index = 0)
	{
		if (fx == null || ability == "")
			return;
		var label = _battle_ability_label(ability, amount);
		var tint = new Color("f2c775");
		var glow_kind = "gold";
		var burst_kind = "spark";
		var glow_size = 148.0f;
		var burst_scale = 0.72f;
		var font_size = 15;
		switch (ability)
		{
			case "crit":
			case "critical":
				tint = new Color("f2c775"); burst_kind = "star"; break;
			case "savage":
				tint = new Color("ef9b64"); glow_kind = "ember"; burst_kind = "fire"; break;
			case "reaper":
				tint = new Color("c2a8f1"); glow_kind = "violet"; burst_kind = "star"; break;
			case "dispel":
				tint = new Color("b6dce2"); glow_kind = "steel"; burst_kind = "cleave"; break;
			case "piercing":
				tint = new Color("dfe7ee"); glow_kind = "steel"; burst_kind = "cleave"; break;
			case "protect":
			case "shield":
				tint = new Color("87dce5"); glow_kind = "blue"; burst_kind = "shield"; break;
			case "thorns":
				tint = new Color("8fd376"); glow_kind = "green"; burst_kind = "spark"; break;
			case "lifesteal":
				tint = new Color("ef9b89"); glow_kind = "ember"; burst_kind = "arrow_up"; break;
			case "chain":
				tint = new Color("d5c7ff"); glow_kind = "violet"; burst_kind = "lightning"; burst_scale = 0.9f; break;
			case "trample":
				tint = new Color("f2c775"); glow_kind = "gold"; burst_kind = "cleave"; burst_scale = 0.88f; break;
			case "taunt":
				tint = new Color("df9d8b"); glow_kind = "ember"; burst_kind = "shield"; break;
			case "cleanse":
				tint = new Color("8fe2aa"); glow_kind = "green"; burst_kind = "spark"; break;
			case "regen":
			case "regenerate":
				tint = new Color("8fe2aa"); glow_kind = "green"; burst_kind = "arrow_up"; break;
			case "resurrect":
				tint = new Color("f2c775"); glow_kind = "gold"; burst_kind = "star"; burst_scale = 0.9f; break;
			case "summon":
				tint = new Color("c2a8f1"); glow_kind = "violet"; burst_kind = "star"; glow_size = 176.0f; burst_scale = 0.92f; break;
			case "evade":
				tint = new Color("b6dce2"); glow_kind = "steel"; burst_kind = ""; break;
			case "stealth":
				tint = new Color("b6dce2"); glow_kind = "violet"; burst_kind = "star"; break;
			case "scorch":
				tint = new Color("ef9b64"); glow_kind = "ember"; burst_kind = "fire"; break;
			case "deep_chill":
				tint = new Color("87dce5"); glow_kind = "blue"; burst_kind = "frost"; break;
			case "venom":
				tint = new Color("8fd376"); glow_kind = "green"; burst_kind = "poison"; break;
			case "surge":
				tint = new Color("d5c7ff"); glow_kind = "violet"; burst_kind = "lightning"; burst_scale = 0.9f; break;
		}
		var cue_pos = _battle_slot_above_center(side, slot) + new Vector2(0, -18.0f - 20.0f * stack_index);
		fx.FloatText(cue_pos, label, tint, font_size);
		if (game.reduced_motion)
			return;
		fx.Glow(glow_kind, cue_pos, glow_size, 0.48f);
		if (burst_kind != "")
			fx.Burst(burst_kind, cue_pos, burst_scale);
		fx.Ping(cue_pos, tint, glow_size * 0.82f, 0.3f);
		if (new[] { "scorch", "deep_chill", "venom", "surge" }.Contains(ability))
			fx.Burst("arrow_down", cue_pos + new Vector2(0, -28), 0.62f);
	}

	protected void _battle_impact(GdDictionary evt)
	{
		if (game.reduced_motion || fx == null || modal != "battle")
			return;
		var side = str(evt.GetValueOrDefault("side", ""));
		var data = AsDictionary(evt.GetValueOrDefault("data", new GdDictionary()));
		var slot = data.GetValueOrDefault("slot", 0).AsInt32();
		var key = _battle_fx_key(side, slot);
		var defender = _battle_slot_above_center(side, slot);
		var element = str(data.GetValueOrDefault("element", ""));
		hit_shake[key] = elapsed;
		tint_element[key] = element != "" ? element : "hit";
		hit_tint[key] = elapsed;
		if (!data.ContainsKey("ranged") && !data.ContainsKey("attacker_slot"))
			return;
		impact_tint = ATTACK_TINT.GetValueOrDefault(element, ATTACK_TINT[""]);
		if (native_impact != null)
		{
			native_impact.Call("start", defender.X, defender.Y, false);
			fx.SparkStart(native_impact, impact_tint, PAGE_CENTER_OFFSET);
		}
		if (data.GetValueOrDefault("ranged", false).AsBool())
		{
			if (element != "" && !fx.BattleVfx(element, "ranged_impact", defender, 0.95f))
				fx.Burst(element, defender, 0.9f);
			return;
		}
		if (element != "" && fx.BattleVfx(element, "melee", defender, 1.15f))
			return;
		var burst_kind = FX_DIRECTOR.HasBurst(element) ? element : "cleave";
		fx.Burst(burst_kind, defender, 1.15f);
	}

	protected bool _battle_event_has_ability_cue(GdDictionary evt)
	{
		var kind = str(evt.GetValueOrDefault("kind", ""));
		if (new[] { "ability", "heal", "evade", "summon" }.Contains(kind))
			return true;
		var data = AsDictionary(evt.GetValueOrDefault("data", new GdDictionary()));
		if (data.ContainsKey("ability"))
			return true;
		var abilities = data.GetValueOrDefault("abilities", new GdArray()).AsGodotArray();
		return !abilities.IsEmpty();
	}

	protected void _spawn_battle_event(GdDictionary evt, int ability_stack_index = 0)
	{
		if (fx == null || modal != "battle")
			return;
		var kind = str(evt.GetValueOrDefault("kind", ""));
		var side = str(evt.GetValueOrDefault("side", ""));
		var data = AsDictionary(evt.GetValueOrDefault("data", new GdDictionary()));
		var slot = data.GetValueOrDefault("slot", 0).AsInt32();
		var key = _battle_fx_key(side, slot);
		var defender = _battle_slot_center(side, slot);
		var above = _battle_slot_above_center(side, slot);
		var other = side == "player" ? "enemy" : "player";
		var attacker = defender;
		if (data.ContainsKey("attacker_slot"))
			attacker = _battle_slot_center(other, data["attacker_slot"].AsInt32());
		switch (kind)
		{
			case "damage":
			{
				var element = str(evt.GetValueOrDefault("element", ""));
				if (data.ContainsKey("attacker_slot"))
				{
					var shot = str(data.GetValueOrDefault("element", element));
					if (data.GetValueOrDefault("ranged", false).AsBool())
					{
						if (!game.reduced_motion)
						{
							fx.Projectile(attacker, above, shot);
							fx_spawn[evt.GetValueOrDefault("seq", 0).AsInt32()] = elapsed + FX_DIRECTOR.FlightDuration(shot);
						}
					}
					else
					{
						if (!game.reduced_motion)
						{
							if (str(lunge.GetValueOrDefault("key", "")) == "")
								lunge = new GdDictionary
								{
									["key"] = _battle_fx_key(other, data.GetValueOrDefault("attacker_slot", 0).AsInt32()),
									["target"] = key, ["t"] = elapsed,
								};
							target_mark = new GdDictionary { ["key"] = key, ["t"] = elapsed };
							fx_spawn[evt.GetValueOrDefault("seq", 0).AsInt32()] = elapsed + 0.16f;
						}
						fx.Shake(4.0f, 0.18f);
					}
				}
				else
				{
					if (element != "" && !game.reduced_motion)
					{
						fx.Burst(element, above, 1.05f);
						tint_element[key] = element;
						hit_tint[key] = elapsed;
						hit_shake[key] = elapsed;
					}
				}
				var damage_ability = str(data.GetValueOrDefault("ability", ""));
				if (damage_ability != "")
					_spawn_battle_ability_cue(damage_ability, side, slot, evt.GetValueOrDefault("amount", 0).AsInt32(), ability_stack_index);
				break;
			}
			case "status":
			{
				var applied = str(evt.GetValueOrDefault("element", ""));
				var status_ability = str(data.GetValueOrDefault("ability", ""));
				if (status_ability != "")
					_spawn_battle_ability_cue(status_ability, side, slot, evt.GetValueOrDefault("amount", 0).AsInt32(), ability_stack_index);
				else if (!game.reduced_motion)
				{
					fx.Burst(applied, above, 1.15f);
					fx.Burst("arrow_down", above + new Vector2(0, -28), 0.72f);
				}
				status_attach[$"{key}/{applied}"] = elapsed;
				break;
			}
			case "decay":
				status_tick[$"{key}/{str(evt.GetValueOrDefault("element", ""))}"] = elapsed;
				break;
			case "break":
			{
				var gone = str(evt.GetValueOrDefault("element", ""));
				if (gone != "")
				{
					if (!game.reduced_motion)
						status_out[$"{key}/{gone}"] = elapsed;
					if (!game.reduced_motion && !data.ContainsKey("ability") && !data.GetValueOrDefault("suppress_generic", false).AsBool())
						fx.Burst(gone, above, 0.85f);
				}
				var break_ability = str(data.GetValueOrDefault("ability", ""));
				if (break_ability != "")
					_spawn_battle_ability_cue(break_ability, side, slot, evt.GetValueOrDefault("amount", 0).AsInt32(), ability_stack_index);
				break;
			}
			case "heal":
			{
				var restored = evt.GetValueOrDefault("amount", 0).AsInt32();
				var heal_ability = str(data.GetValueOrDefault("ability", ""));
				if (heal_ability != "")
					_spawn_battle_ability_cue(heal_ability, side, slot, restored, ability_stack_index);
				else
				{
					var heal_pos = above + new Vector2(0, -18.0f - 20.0f * ability_stack_index);
					fx.FloatText(heal_pos, $"+{restored} HP", new Color("8fe2aa"), 18);
					if (!game.reduced_motion)
					{
						fx.Glow("green", heal_pos, 154.0f, 0.52f);
						fx.Burst("arrow_up", heal_pos + new Vector2(0, -22), 0.62f);
						fx.Ping(heal_pos, new Color("8fe2aa"), 112.0f, 0.3f);
					}
				}
				break;
			}
			case "evade":
				_spawn_battle_ability_cue(str(data.GetValueOrDefault("ability", "evade")), side, slot, 0, ability_stack_index);
				break;
			case "summon":
				_spawn_battle_ability_cue("summon", side, slot, evt.GetValueOrDefault("amount", 0).AsInt32(), ability_stack_index);
				break;
			case "ability":
			{
				var ability = str(data.GetValueOrDefault("ability", ""));
				if (ability != "")
					_spawn_battle_ability_cue(ability, side, slot, evt.GetValueOrDefault("amount", 0).AsInt32(), ability_stack_index);
				var extra_abilities = data.GetValueOrDefault("abilities", new GdArray()).AsGodotArray();
				for (var index = 0; index < extra_abilities.Count; index++)
					_spawn_battle_ability_cue(str(extra_abilities[index]), side, slot,
						evt.GetValueOrDefault("amount", 0).AsInt32(), ability_stack_index + index + 1);
				break;
			}
			case "fall":
			{
				var rarity = str(data.GetValueOrDefault("rarity", "common"));
				var frame = CARD_FRAMES.GetValueOrDefault("unit-" + rarity, UNIT_FRAME);
				var card_rect = _battle_slot_rect(side, slot);
				if (!game.reduced_motion)
				{
					fx.Dissolve(new Rect2(card_rect.Position + PAGE_CENTER_OFFSET, card_rect.Size), frame);
					fx.Burst("star", above, 0.8f);
				}
				break;
			}
		}
	}
}

// Chunk: D11
// Source: scripts/desktop.gd lines 7005-7728 of 12431.
public partial class Desktop : Hub
{
	protected void _draw_battle_floaters()
	{
		foreach (Variant event_value in battle.fx_events)
		{
			var evt = AsDictionary(event_value);
			var seq = evt.GetValueOrDefault("seq", 0).AsInt32();
			if (!fx_spawn.ContainsKey(seq))
				continue;
			var age = elapsed - fx_spawn.GetValueOrDefault(seq, 0.0f).AsSingle();
			if (age < 0.0f || age > 1.3f)
				continue;
			var side = str(evt.GetValueOrDefault("side", ""));
			var kind = str(evt.GetValueOrDefault("kind", ""));
			var evt_data = AsDictionary(evt.GetValueOrDefault("data", new GdDictionary()));
			var slot = evt_data.GetValueOrDefault("slot", 0).AsInt32();
			var base_pos = _battle_slot_rect(side, slot).GetCenter();
			var above = _battle_slot_above_center(side, slot);
			var alpha = 1.0f - age / 1.3f;
			var is_projectile = evt_data.GetValueOrDefault("ranged", false).AsBool() || str(evt.GetValueOrDefault("element", "")) != "";
			if (kind == "damage" && age < 0.4f && !game.reduced_motion && !is_projectile)
			{
				var slash_alpha = (0.4f - age) / 0.4f * 0.9f;
				var tilt = side == "player" ? -0.4f : 0.4f;
				DrawSetTransform(PAGE_CENTER_OFFSET + base_pos, tilt, Vector2.One);
				DrawTextureRect(FX_SLASH, new Rect2(-90, -90, 180, 180), false, new Color(1, 0.95f, 0.9f, slash_alpha));
				DrawSetTransform(PAGE_CENTER_OFFSET);
			}
			var text = "";
			var color = new Color("df9d8b");
			var width = 140.0f;
			var font_size = 22;
			if (kind == "damage")
				text = $"-{evt.GetValueOrDefault("amount", 0).AsInt32()}";
			else if (kind == "status")
			{
				if (!evt_data.ContainsKey("ability"))
					text = str(evt.GetValueOrDefault("element", "")).ToUpperInvariant();
				var colors = new Dictionary<string, Color>
				{
					["fire"] = new Color("ef9b64"), ["poison"] = new Color("8fd376"),
					["frost"] = new Color("87dce5"), ["lightning"] = new Color("d5c7ff"),
				};
				color = colors.GetValueOrDefault(str(evt.GetValueOrDefault("element", "")), new Color("78ce9b"));
			}
			else if (kind == "break")
			{
				if (!evt_data.ContainsKey("ability") && !evt_data.GetValueOrDefault("suppress_generic", false).AsBool())
					text = str(evt.GetValueOrDefault("element", "")).ToUpperInvariant() + " FADES";
				var fade_colors = new Dictionary<string, Color>
				{
					["fire"] = new Color("ef9b64"), ["poison"] = new Color("8fd376"),
					["frost"] = new Color("87dce5"), ["lightning"] = new Color("d5c7ff"),
				};
				color = fade_colors.GetValueOrDefault(str(evt.GetValueOrDefault("element", "")), MUTED);
				width = 220.0f;
				font_size = 15;
			}
			if (text == "")
				continue;
			var rise = game.reduced_motion ? 0.0f : age * 54.0f;
			var pop = 1.0f;
			if (!game.reduced_motion)
				pop = 1.0f + 0.45f * (1.0f - Mathf.Ease(Mathf.Min(age / 0.15f, 1.0f), -1.6f));
			var pos = above + new Vector2(0, -rise);
			DrawSetTransform(pos, 0.0f, new Vector2(pop, pop));
			_text(SERIF_BOLD, text, new Rect2(-width * 0.5f, 0.0f, width, 32), font_size, new Color(color, alpha), HorizontalAlignment.Center);
			DrawSetTransform(PAGE_CENTER_OFFSET);
		}
	}

	protected void _update_battle_arena(float delta)
	{
		if (battle_arena == null || battle_arena_spin == null)
			return;
		if (modal == "battle" && !game.reduced_motion)
			battle_arena_spin.RotateY(delta * 0.25f);
	}

	protected void _build_battle_arena()
	{
		if (battle_arena != null)
			return;
		battle_arena = new SubViewport();
		_viewport_sync_key = "";
		battle_arena.Size = new Vector2I(2180, 848);
		battle_arena.TransparentBg = true;
		battle_arena.RenderTargetUpdateMode = SubViewport.UpdateModeEnum.Disabled;
		AddChild(battle_arena);
		var scene_root = new Node3D();
		battle_arena.AddChild(scene_root);
		battle_arena_spin = new Node3D();
		scene_root.AddChild(battle_arena_spin);
		var stone = new StandardMaterial3D();
		stone.AlbedoColor = new Color("35474d");
		stone.Metallic = 0.10f;
		stone.Roughness = 0.88f;
		var pedestal = GD.Load<PackedScene>("res://assets/production/models/octagonal-pedestal-blockout.glb");
		if (pedestal != null)
		{
			var instance = pedestal.Instantiate();
			if (instance is Node3D pedestal_3d)
			{
				scene_root.AddChild(pedestal_3d);
				foreach (Node part in pedestal_3d.FindChildren("*", "MeshInstance3D", true, false))
					if (part is MeshInstance3D mesh_part)
						mesh_part.MaterialOverride = stone;
				var bounds = _node_bounds(pedestal_3d);
				var longest = Mathf.Max(bounds.Size.X, Mathf.Max(bounds.Size.Y, bounds.Size.Z));
				if (longest > 0.001f)
				{
					var factor = 3.8f / longest;
					pedestal_3d.Scale = Vector3.One * factor;
					bounds = _node_bounds(pedestal_3d);
					pedestal_3d.Position = new Vector3(
						pedestal_3d.Position.X - (bounds.Position.X + bounds.Size.X * 0.5f),
						pedestal_3d.Position.Y - bounds.Position.Y,
						pedestal_3d.Position.Z - (bounds.Position.Z + bounds.Size.Z * 0.5f));
				}
			}
		}
		else
		{
			var fallback = new MeshInstance3D();
			var fallback_mesh = new CylinderMesh { TopRadius = 3.0f, BottomRadius = 3.6f, Height = 1.2f };
			fallback.Mesh = fallback_mesh;
			fallback.MaterialOverride = stone;
			scene_root.AddChild(fallback);
		}
		var ring_material_a = new StandardMaterial3D();
		ring_material_a.AlbedoColor = new Color("2ee6d6", 0.85f);
		ring_material_a.EmissionEnabled = true;
		ring_material_a.Emission = new Color("2ee6d6");
		ring_material_a.EmissionEnergyMultiplier = 2.4f;
		var ring_a = new MeshInstance3D();
		ring_a.Mesh = _ring_mesh(2.35f, 0.09f);
		ring_a.MaterialOverride = ring_material_a;
		ring_a.Position = new Vector3(-5.5f, 1.5f, 0.0f);
		ring_a.RotationDegrees = new Vector3(90, 0, 0);
		battle_arena_spin.AddChild(ring_a);
		var ring_material_b = new StandardMaterial3D();
		ring_material_b.AlbedoColor = new Color("e08a4a", 0.85f);
		ring_material_b.EmissionEnabled = true;
		ring_material_b.Emission = new Color("e08a4a");
		ring_material_b.EmissionEnergyMultiplier = 2.4f;
		var ring_b = new MeshInstance3D();
		ring_b.Mesh = _ring_mesh(2.35f, 0.09f);
		ring_b.MaterialOverride = ring_material_b;
		ring_b.Position = new Vector3(5.5f, 1.5f, 0.0f);
		ring_b.RotationDegrees = new Vector3(90, 0, 0);
		battle_arena_spin.AddChild(ring_b);
		foreach (var side_x in new[] { -9.0f, 9.0f })
		{
			var obelisk = new MeshInstance3D();
			var obelisk_mesh = new BoxMesh { Size = new Vector3(1.1f, 7.0f, 1.1f) };
			obelisk.Mesh = obelisk_mesh;
			obelisk.MaterialOverride = stone;
			obelisk.Position = new Vector3(side_x, 3.5f, -1.5f);
			scene_root.AddChild(obelisk);
		}
		var ground = new MeshInstance3D();
		var ground_mesh = new CylinderMesh { TopRadius = 13.0f, BottomRadius = 13.0f, Height = 0.5f };
		ground.Mesh = ground_mesh;
		var ground_material = new StandardMaterial3D();
		ground_material.AlbedoColor = new Color("0b141a");
		ground_material.Roughness = 1.0f;
		ground.MaterialOverride = ground_material;
		ground.Position = new Vector3(0, -0.26f, 0);
		scene_root.AddChild(ground);
		var camera = new Camera3D();
		camera.Position = new Vector3(0, 8.5f, 15.5f);
		camera.RotationDegrees = new Vector3(-28, 0, 0);
		camera.Fov = 46.0f;
		scene_root.AddChild(camera);
		_begin_light_group(0);
		var key_light = _make_directional_light(new Color("9fd7ea"), 1.15f, new Vector3(-55, -25, 0));
		scene_root.AddChild(key_light);
		var warm_fill = _make_omni_light(new Color("ff9f5a"), 8.0f, 22.0f, new Vector3(0, 4.5f, 6));
		scene_root.AddChild(warm_fill);
	}

	protected TorusMesh _ring_mesh(float radius, float thickness)
	{
		return new TorusMesh { InnerRadius = radius - thickness, OuterRadius = radius + thickness };
	}

	protected void _apply_summon_portal_profile()
	{
		var profile = _summon_portal_profile();
		var accent = new Color(str(profile.GetValueOrDefault("accent", "78ce9b")));
		var secondary = new Color(str(profile.GetValueOrDefault("secondary", "66c9e8")));
		var rarity = _summon_portal_rarity_for_banner(summon_banner);
		var world_profile = _summon_world_profile(summon_banner);
		if (summon_portal_surface_material != null)
		{
			var source_center = world_profile.GetValueOrDefault("aperture_center", new Vector2(689.0f, 410.0f)).AsVector2();
			var source_size = world_profile.GetValueOrDefault("aperture_size", new Vector2(180.0f, 312.0f)).AsVector2();
			var source_top_left = source_center - source_size * 0.5f;
			var source_uv_rect = new Vector4(source_top_left.X / SUMMON_WORLD_SOURCE_SIZE.X, source_top_left.Y / SUMMON_WORLD_SOURCE_SIZE.Y,
				source_size.X / SUMMON_WORLD_SOURCE_SIZE.X, source_size.Y / SUMMON_WORLD_SOURCE_SIZE.Y);
			summon_portal_surface_material.SetShaderParameter("world_uv_rect", source_uv_rect);
			summon_portal_surface_material.SetShaderParameter("primary_color", accent);
			summon_portal_surface_material.SetShaderParameter("secondary_color", secondary);
			summon_portal_surface_material.SetShaderParameter("aperture_shape", world_profile.GetValueOrDefault("aperture_shape", 0.0f).AsSingle());
			summon_portal_surface_material.SetShaderParameter("flow_rate", profile.GetValueOrDefault("surface_speed", 0.56f).AsSingle());
		}
		if (summon_portal_glow != null)
		{
			summon_portal_glow.Texture = SUMMON_PORTAL_GLOWS.GetValueOrDefault(summon_banner, FX_SPARK);
			summon_portal_glow.Modulate = new Color(accent, 0.17f);
		}
		var particle_texture = new[] { "leaf", "sigil" }.Contains(str(profile.GetValueOrDefault("motif", ""))) ? FX_RUNE_MOTE : FX_SPARK;
		foreach (Variant particle_value in summon_portal_particles)
		{
			var particle = particle_value.AsGodotObject() as Sprite2D;
			if (particle != null)
			{
				particle.Texture = particle_texture;
				particle.Modulate = new Color(secondary, 0.44f);
			}
		}
		for (var i = 0; i < summon_portal_rings.Count; i++)
		{
			var tint = i % 2 == 0 ? accent : secondary;
			if (summon_banner == "rainbow")
			{
				var spectrum = new[] { new Color("d89181"), new Color("d8bd79"), new Color("8fbea0"), new Color("8daec8") };
				tint = spectrum[i % spectrum.Length];
			}
			var ring = summon_portal_rings[i].AsGodotObject() as CanvasItem;
			if (ring != null)
				ring.Modulate = new Color(tint, 0.22f);
		}
		if (native_summon_portal_effect != null)
			native_summon_portal_effect.Call("configure", SUMMON_PORTAL_TIER_BY_RARITY.GetValueOrDefault(rarity, 0));
		summon_portal_profile_id = summon_banner;
	}

	protected AABB _node_bounds(Node3D node)
	{
		var bounds = new AABB();
		var started = false;
		var stack = new Stack<Node>();
		stack.Push(node);
		while (stack.Count > 0)
		{
			var current = stack.Pop();
			if (current is MeshInstance3D mesh_instance)
			{
				var local = mesh_instance.GetAabb();
				var world = mesh_instance.GlobalTransform * local;
				if (!started)
				{
					bounds = world;
					started = true;
				}
				else
					bounds = bounds.Merge(world);
			}
			foreach (Node child in current.GetChildren())
				if (child is Node3D)
					stack.Push(child);
		}
		return bounds;
	}
}

public partial class Desktop : Hub
{
	protected Rect2 _battle_key_rect(string key)
	{
		if (key.Length < 2)
			return new Rect2();
		var side = key.Substring(0, 1) == "p" ? "player" : "enemy";
		return _battle_slot_rect(side, int.Parse(key.Substring(1)));
	}

	protected Rect2 _battle_card_rect(Rect2 rect, string key)
	{
		if (game.reduced_motion)
			return rect;
		var offset = Vector2.Zero;
		var scale = 1.0f;
		if (str(lunge.GetValueOrDefault("key", "")) == key && lunge.GetValueOrDefault("t", -1.0f).AsSingle() >= 0.0f)
		{
			var k = _lunge_curve((elapsed - lunge.GetValueOrDefault("t", -1.0f).AsSingle()) / LUNGE_DURATION);
			var target = _battle_key_rect(str(lunge.GetValueOrDefault("target", "")));
			var direction = target.GetCenter() - rect.GetCenter();
			var distance = direction.Length();
			if (distance > 1.0f)
				offset = direction.Normalized() * Mathf.Min(distance * 0.4f, 300.0f) * k;
			offset.Y -= 30.0f * Mathf.Sin(Mathf.Pi * k);
			scale = 1.0f + 0.08f * k;
		}
		var shake_t = hit_shake.GetValueOrDefault(key, -1.0f).AsSingle();
		if (shake_t >= 0.0f)
		{
			var st = (elapsed - shake_t) / 0.35f;
			if (st < 1.0f)
			{
				offset.X += Mathf.Sin((elapsed - shake_t) * 55.0f) * 6.0f * (1.0f - st);
				offset.Y += Mathf.Cos((elapsed - shake_t) * 61.0f) * 3.0f * (1.0f - st);
			}
		}
		if (scale != 1.0f)
		{
			var new_size = rect.Size * scale;
			return new Rect2(rect.Position + offset - (new_size - rect.Size) * 0.5f, new_size);
		}
		return new Rect2(rect.Position + offset, rect.Size);
	}

	protected float _lunge_curve(float t)
	{
		if (t < 0.0f)
			return 0.0f;
		if (t < 0.4f)
			return Mathf.Ease(t / 0.4f, -1.6f);
		if (t < 0.55f)
			return 1.0f;
		if (t < 1.0f)
			return 1.0f - Mathf.Ease((t - 0.55f) / 0.45f, -1.6f);
		return 0.0f;
	}

	protected void _draw_desktop_card(GdDictionary card, Rect2 rect, bool hero, string side, int slot)
	{
		var rarity = str(card.GetValueOrDefault("rarity", "common"));
		var glow = RARITY_COLORS.GetValueOrDefault(rarity, RARITY_COLORS["common"]);
		var key = _battle_fx_key(side, slot);
		rect = _battle_card_rect(rect, key);
		var frame_key = (hero ? "hero-" : "unit-") + rarity;
		var frame = CARD_FRAMES.GetValueOrDefault(frame_key, hero ? HERO_FRAME : UNIT_FRAME);
		var card_content_scale_y = BATTLE_CARD_HEIGHT / 330.0f;
		var art = _card_frame_aperture(rect, frame_key, 86.0f * card_content_scale_y);
		var pulse = game.reduced_motion ? 0.08f : 0.075f + 0.025f * (Mathf.Sin(elapsed * 1.8f) + 1.0f);
		for (var i = 8; i >= 1; i--)
			DrawRect(rect.Grow(i * 3.0f), new Color(glow, pulse * 0.12f));
		DrawRect(rect, new Color("1a2d32"));
		var portrait_override = side == "enemy" ? _battle_enemy_portrait_id(card) : "";
		_draw_portrait(card, art, portrait_override);
		var tint_t = hit_tint.GetValueOrDefault(key, -1.0f).AsSingle();
		if (!game.reduced_motion && tint_t >= 0.0f)
		{
			var tt = (elapsed - tint_t) / 0.3f;
			if (tt < 1.0f)
			{
				var tint_col = new Color(1, 1, 1);
				var tint_key = str(tint_element.GetValueOrDefault(key, "hit"));
				var element_colors = new Dictionary<string, Color>
				{
					["fire"] = new Color("ef9b64"), ["poison"] = new Color("8fd376"),
					["frost"] = new Color("87dce5"), ["lightning"] = new Color("d5c7ff"),
				};
				if (element_colors.ContainsKey(tint_key))
					tint_col = element_colors[tint_key];
				DrawRect(art, new Color(tint_col, (1.0f - tt) * 0.4f));
			}
		}
		var effects = AsDictionary(card.GetValueOrDefault("effects", new GdDictionary()));
		foreach (var effect in new[] { "fire", "poison", "frost", "lightning" })
		{
			if (effects.GetValueOrDefault(effect, 0).AsInt32() <= 0)
				continue;
			var wash_colors = new Dictionary<string, Color>
			{
				["fire"] = new Color("ef9b64"), ["poison"] = new Color("8fd376"),
				["frost"] = new Color("87dce5"), ["lightning"] = new Color("d5c7ff"),
			};
			var wash_col = wash_colors.GetValueOrDefault(effect, TEAL);
			var alpha = 0.13f;
			var wipe = 1.0f;
			var status_key = $"{key}/{effect}";
			if (!game.reduced_motion && status_attach.ContainsKey(status_key))
			{
				var sk = (elapsed - status_attach.GetValueOrDefault(status_key, 0.0f).AsSingle()) / 0.5f;
				if (sk < 1.0f)
					wipe = Mathf.Ease(Mathf.Max(sk, 0.0f), -1.6f);
			}
			DrawRect(new Rect2(art.Position, new Vector2(art.Size.X * wipe, art.Size.Y)), new Color(wash_col, alpha * (0.4f + 0.6f * wipe)));
			DrawRect(art, new Color(wash_col, 0.45f), false, 2.0f);
		}
		foreach (Variant out_key_value in status_out.Keys)
		{
			if (game.reduced_motion)
				continue;
			var out_key = str(out_key_value);
			if (!out_key.StartsWith(key + "/", StringComparison.Ordinal))
				continue;
			var ok = (elapsed - status_out.GetValueOrDefault(out_key_value, 0.0f).AsSingle()) / 0.5f;
			if (ok < 1.0f)
			{
				var out_colors = new Dictionary<string, Color>
				{
					["fire"] = new Color("ef9b64"), ["poison"] = new Color("8fd376"),
					["frost"] = new Color("87dce5"), ["lightning"] = new Color("d5c7ff"),
				};
				var effect = out_key.Split('/')[1];
				var out_col = out_colors.GetValueOrDefault(effect, TEAL);
				DrawRect(art, new Color(out_col, (1.0f - ok) * 0.28f));
			}
		}
		DrawTextureRect(frame, rect, false);
		_draw_frame_beam(rect, glow, _rarity_tier(rarity));
		var target_hovered = side == "enemy" && _battle_target_is_legal(slot) && _hovered(rect);
		if (side == "enemy" && _battle_target_is_legal(slot))
			DrawRect(rect.Grow(5.0f), new Color(new Color("df9d8b"), target_hovered ? 0.88f : 0.42f), false, target_hovered ? 2.0f : 1.2f);
		if (battle_keyboard_focus && battle_keyboard_focus_side == side && battle_keyboard_focus_slot == slot)
		{
			DrawRect(rect.Grow(8.0f), new Color(TEAL, 0.96f), false, 3.0f);
			DrawRect(rect.Grow(4.5f), new Color(TEAL, 0.34f), false, 1.0f);
		}
		if (side == "player" && battle.selected == slot && battle.result == "")
		{
			DrawRect(rect.Grow(6.0f), new Color(GOLD, 0.95f), false, 3.0f);
			DrawRect(rect.Grow(11.0f), new Color(GOLD, 0.3f), false, 1.0f);
			_text(SANS, "READY", new Rect2(rect.Position.X, rect.Position.Y - 26, rect.Size.X, 18), 11, GOLD, HorizontalAlignment.Center);
		}
		else if (side == "enemy" && battle.selected >= 0 && battle.result == "" && _hovered(rect))
		{
			DrawRect(rect.Grow(6.0f), new Color("df9d8b", 0.95f), false, 3.0f);
			_text(SANS, "STRIKE", new Rect2(rect.Position.X, rect.Position.Y - 26, rect.Size.X, 18), 11, new Color("df9d8b"), HorizontalAlignment.Center);
		}
		if (!game.reduced_motion && str(target_mark.GetValueOrDefault("key", "")) == key && target_mark.GetValueOrDefault("t", -1.0f).AsSingle() >= 0.0f)
		{
			var mk = (elapsed - target_mark.GetValueOrDefault("t", -1.0f).AsSingle()) / 0.45f;
			if (mk < 1.0f)
				DrawRect(rect.Grow(6.0f), new Color(GOLD, 0.75f * (1.0f - mk) * (0.6f + 0.4f * Mathf.Sin(mk * 18.0f))), false, 3.0f);
		}
		if (!game.reduced_motion)
		{
			for (var i = 0; i < 4; i++)
			{
				var phase = elapsed * 0.8f + i * 1.8f;
				var x = i % 2 == 0 ? rect.Position.X + 12.0f : rect.End.X - 12.0f;
				var y = rect.Position.Y + 28.0f + (0.5f + 0.5f * Mathf.Sin(phase)) * (rect.Size.Y - 56.0f);
				DrawCircle(new Vector2(x, y), 2.0f, new Color(glow, 0.28f + 0.14f * Mathf.Sin(phase)));
			}
		}
		var inner_x = rect.Position.X + 24;
		var inner_w = rect.Size.X - 48;
		DrawRect(new Rect2(inner_x, rect.Position.Y + 8, inner_w, 20), new Color(0.025f, 0.04f, 0.045f, 0.86f));
		_text(SANS, (hero ? "HERO" : "UNIT") + "  ·  " + rarity.ToUpperInvariant(), new Rect2(inner_x, rect.Position.Y + 10, inner_w, 16), 10, glow, HorizontalAlignment.Center);
		var element = str(card.GetValueOrDefault("element", ""));
		if (ICONS.ContainsKey(element))
			DrawTextureRect(ICONS[element], new Rect2(art.End.X - 46, art.Position.Y + 6, 40, 40), false);
		var effect_row = 0;
		foreach (var effect in new[] { "fire", "poison", "frost", "lightning" })
		{
			if (!effects.ContainsKey(effect))
				continue;
			var p = new Vector2(art.Position.X + 6 + effect_row * 34.0f, art.End.Y - 34);
			var effect_color = ELEMENT_COLORS.GetValueOrDefault(effect, TEAL);
			DrawCircle(p + new Vector2(14, 14), 16, new Color(effect_color, 0.22f));
			var icon = ICONS.GetValueOrDefault(effect, ICONS.GetValueOrDefault("campaign", UNIT_FRAME));
			DrawTextureRect(icon, new Rect2(p + new Vector2(3, 3), new Vector2(22, 22)), false, new Color(1, 1, 1, 0.95f));
			var status_key = $"{key}/{effect}";
			var count = effects.GetValueOrDefault(effect, 0).AsInt32();
			if (!game.reduced_motion && status_tick.ContainsKey(status_key))
			{
				var tk = (elapsed - status_tick.GetValueOrDefault(status_key, 0.0f).AsSingle()) / 0.35f;
				if (tk < 1.0f)
				{
					var pop = 1.0f + 0.5f * (1.0f - Mathf.Ease(Mathf.Max(tk, 0.0f), -1.6f));
					DrawCircle(p + new Vector2(14, 14), 16.0f * pop, new Color(1, 1, 1, 0.35f * (1.0f - tk)));
				}
			}
			_text(SANS, str(count), new Rect2(p.X, p.Y - 2, 28, 16), 10, new Color("fff6e2"), HorizontalAlignment.Center);
			effect_row++;
		}
		_text(SERIF_BOLD, str(card.GetValueOrDefault("name", "")), new Rect2(inner_x + 2, rect.Position.Y + 170.0f * card_content_scale_y, inner_w - 4, 24.0f * card_content_scale_y), 15, INK, HorizontalAlignment.Center);
		var type_line = str(card.GetValueOrDefault("type", "")).ToUpperInvariant();
		if (element != "")
			type_line += "  ·  " + element.ToUpperInvariant();
		_text(SANS, type_line, new Rect2(inner_x, rect.Position.Y + 194.0f * card_content_scale_y, inner_w, 16.0f * card_content_scale_y), 10, MUTED, HorizontalAlignment.Center);
		var hpr = Mathf.Clamp(card.GetValueOrDefault("strength", 0).AsSingle() / Mathf.Max(1.0f, card.GetValueOrDefault("max_strength", 1).AsSingle()), 0.0f, 1.0f);
		var hp_color = hpr > 0.5f ? new Color("78ce9b") : (hpr > 0.25f ? new Color("e0b45c") : new Color("df6b5f"));
		var hp_bar_rect = new Rect2(inner_x, rect.Position.Y + 216.0f * card_content_scale_y, inner_w, 12.0f * card_content_scale_y);
		DrawRect(hp_bar_rect, new Color(0.02f, 0.03f, 0.035f, 0.9f));
		DrawRect(new Rect2(hp_bar_rect.Position, new Vector2(inner_w * hpr, hp_bar_rect.Size.Y)), hp_color);
		DrawRect(hp_bar_rect, new Color(GOLD, 0.35f), false, 1.0f);
		_text(SERIF_BOLD, str(card.GetValueOrDefault("strength", 0)), new Rect2(inner_x, rect.Position.Y + 232.0f * card_content_scale_y, inner_w, 40.0f * card_content_scale_y), 30, GOLD, HorizontalAlignment.Center);
		_text(SANS, "HP", new Rect2(inner_x, rect.Position.Y + 274.0f * card_content_scale_y, inner_w, 16.0f * card_content_scale_y), 10, MUTED, HorizontalAlignment.Center);
		if (card.GetValueOrDefault("shield", 0).AsInt32() > 0)
			_text(SANS, $"SHIELD {card.GetValueOrDefault("shield", 0).AsInt32()}", new Rect2(inner_x, rect.Position.Y + 290.0f * card_content_scale_y, inner_w, 14.0f * card_content_scale_y), 11, new Color("66c9e8"), HorizontalAlignment.Center);
	}
}

public partial class Desktop : Hub
{
	protected void _draw_portrait(GdDictionary card, Rect2 rect, string portrait_override = "")
	{
		var id = str(card.GetValueOrDefault("id", ""));
		var portrait_id = portrait_override != "" ? portrait_override : str(card.GetValueOrDefault("portrait", ""));
		DrawRect(rect, new Color("17282d"));
		if (id == str(GAME_STATE.HERO["id"]))
			_draw_art_cover(_unit_portrait("wayfarer"), rect);
		else if (portrait_id == "hollow")
			_draw_art_cover(HOLLOW_PORTRAIT, rect);
		else if (portrait_id == "")
			_draw_art_cover(_unit_portrait(id), rect, new Color(1, 1, 1, 0.9f));
		else
			_draw_art_cover(_unit_portrait(portrait_id), rect);
	}

	protected void _draw_desktop_unavailable()
	{
		var copy = DESCRIPTIONS.GetValueOrDefault(modal, new[] { "This destination awaits.", "This feature is not implemented yet." });
		_section_header("THE WORLD", _title_for(modal), str(copy[0]));
		_draw_ornate_panel(new Rect2(305, 295, 1565, 500), 0.94f);
		if (ICONS.ContainsKey(modal))
			DrawTextureRect(ICONS[modal], new Rect2(983, 355, 210, 210), false);
		_text(SERIF, str(copy[1]), new Rect2(420, 603, 1330, 32), 19, MUTED, HorizontalAlignment.Center);
		_draw_button(new Rect2(862, 685, 450, 65), "RETURN TO WORLD", false);
	}

	protected bool _codex_is_discovered(GdDictionary card, string kind)
	{
		var id = str(card.GetValueOrDefault("id", ""));
		if (kind == "hero" && id == str(GAME_STATE.HERO["id"]))
			return true;
		return game.owned.Contains(id);
	}

	protected GdDictionary _codex_record(GdDictionary card, string kind)
	{
		return new GdDictionary
		{
			["id"] = str(card.GetValueOrDefault("id", "")),
			["card"] = card,
			["kind"] = kind,
			["discovered"] = _codex_is_discovered(card, kind),
		};
	}

	protected bool _codex_status_matches(bool discovered)
	{
		if (codex_status == "discovered")
			return discovered;
		if (codex_status == "undiscovered")
			return !discovered;
		return true;
	}

	protected GdArray _codex_category_records(string category_id)
	{
		var records = new GdArray();
		if (codex_kind == "all" || codex_kind == "heroes")
		{
			foreach (Variant card_value in GAME_STATE.HEROES)
			{
				var card = AsDictionary(card_value);
				if (str(card.GetValueOrDefault("category", "")) != category_id)
					continue;
				var record = _codex_record(card, "hero");
				if (_codex_status_matches(record.GetValueOrDefault("discovered", false).AsBool()))
					records.Add(record);
			}
		}
		if (codex_kind == "all" || codex_kind == "units")
		{
			foreach (Variant card_value in game.all_units())
			{
				var card = AsDictionary(card_value);
				if (str(card.GetValueOrDefault("category", "")) != category_id)
					continue;
				var record = _codex_record(card, "unit");
				if (_codex_status_matches(record.GetValueOrDefault("discovered", false).AsBool()))
					records.Add(record);
			}
		}
		return records;
	}

	protected GdArray _codex_visible_records()
	{
		var records = new GdArray();
		foreach (Variant biome_value in GAME_STATE.CAMPAIGN_BIOMES)
		{
			var category_id = str(AsDictionary(biome_value)["id"]);
			if (codex_category != "ALL" && codex_category != category_id)
				continue;
			foreach (Variant record in _codex_category_records(category_id))
				records.Add(record);
		}
		return records;
	}

	protected GdArray _codex_category_counts(string category_id)
	{
		var total = 0;
		var discovered = 0;
		if (codex_kind == "all" || codex_kind == "heroes")
		{
			foreach (Variant card_value in GAME_STATE.HEROES)
			{
				var card = AsDictionary(card_value);
				if (str(card.GetValueOrDefault("category", "")) == category_id)
				{
					total++;
					if (_codex_is_discovered(card, "hero")) discovered++;
				}
			}
		}
		if (codex_kind == "all" || codex_kind == "units")
		{
			foreach (Variant card_value in game.all_units())
			{
				var card = AsDictionary(card_value);
				if (str(card.GetValueOrDefault("category", "")) == category_id)
				{
					total++;
					if (_codex_is_discovered(card, "unit")) discovered++;
				}
			}
		}
		return new GdArray { discovered, total };
	}

	protected int _codex_page_count(GdArray records)
	{
		return Mathf.Max(1, Mathf.CeilToInt(records.Count / 4.0f));
	}

	protected Rect2 _codex_card_rect(int index)
	{
		var column = index % 2;
		var row = index / 2;
		return new Rect2(CODEX_GRID_ORIGIN + new Vector2(column * (CODEX_CARD_SIZE.X + CODEX_CARD_GAP.X), row * (CODEX_CARD_SIZE.Y + CODEX_CARD_GAP.Y)), CODEX_CARD_SIZE);
	}

	protected Rect2 _codex_category_rect(int index)
	{
		return new Rect2(315, 412.0f + index * 40.0f, 230, 34);
	}

	protected int _codex_record_index(GdArray records, string id)
	{
		for (var index = 0; index < records.Count; index++)
			if (str(AsDictionary(records[index]).GetValueOrDefault("id", "")) == id)
				return index;
		return -1;
	}

	protected GdDictionary _codex_biome_data(string category_id)
	{
		foreach (Variant biome_value in GAME_STATE.CAMPAIGN_BIOMES)
		{
			var biome = AsDictionary(biome_value);
			if (str(biome.GetValueOrDefault("id", "")) == category_id)
				return biome;
		}
		return new GdDictionary();
	}

	protected void _draw_codex_filters()
	{
		var kinds = new[] { "all", "heroes", "units" };
		for (var index = 0; index < CODEX_KIND_RECTS.Length; index++)
			_draw_button(CODEX_KIND_RECTS[index], CODEX_KIND_BUTTONS[index], codex_kind == kinds[index]);
		var statuses = new[] { "all", "discovered", "undiscovered" };
		for (var index = 0; index < CODEX_STATUS_RECTS.Length; index++)
			_draw_button(CODEX_STATUS_RECTS[index], CODEX_STATUS_BUTTONS[index], codex_status == statuses[index]);
	}

	protected void _draw_codex_sidebar()
	{
		_draw_ornate_panel(CODEX_SIDEBAR, 0.97f);
		_text(SANS, "BIOME INDEX", new Rect2(323, 346, 160, 18), 10, GOLD);
		_text(SANS, "FOUND / ALL", new Rect2(430, 346, 110, 18), 9, MUTED, HorizontalAlignment.Right);
		var all_active = codex_category == "ALL";
		_draw_box(CODEX_CATEGORY_ALL_RECT, all_active ? new Color("294044") : new Color("17272d"), new Color(GOLD, all_active ? 0.82f : 0.3f));
		var all_counts = new[] { 0, 0 };
		foreach (Variant biome_value in GAME_STATE.CAMPAIGN_BIOMES)
		{
			var counts = _codex_category_counts(str(AsDictionary(biome_value)["id"]));
			all_counts[0] += counts[0].AsInt32();
			all_counts[1] += counts[1].AsInt32();
		}
		_text(SANS, "ALL BIOMES", new Rect2(326, 380, 130, 16), 11, all_active ? GOLD : INK);
		_text(SANS, $"{all_counts[0]} / {all_counts[1]}", new Rect2(452, 380, 84, 16), 10, TEAL, HorizontalAlignment.Right);
		for (var index = 0; index < GAME_STATE.CAMPAIGN_BIOMES.Count; index++)
		{
			var biome = AsDictionary(GAME_STATE.CAMPAIGN_BIOMES[index]);
			var category_id = str(biome["id"]);
			var rect = _codex_category_rect(index);
			var active = codex_category == category_id;
			var hover = _hovered(rect);
			_draw_box(rect, active || hover ? new Color("294044") : new Color("17272d"), new Color(GOLD, active ? 0.78f : 0.28f));
			_text(SANS, category_id, new Rect2(rect.Position.X + 10, rect.Position.Y + 9, 116, 16), 10, active ? GOLD : INK);
			var counts = _codex_category_counts(category_id);
			_text(SANS, $"{counts[0].AsInt32()} / {counts[1].AsInt32()}", new Rect2(rect.End.X - 92, rect.Position.Y + 9, 80, 16), 10, TEAL, HorizontalAlignment.Right);
		}
	}
}

public partial class Desktop : Hub
{
	protected void _draw_codex_card(GdDictionary record, Rect2 rect)
	{
		var card = AsDictionary(record["card"]);
		var id = str(record["id"]);
		var kind = str(record["kind"]);
		var discovered = record.GetValueOrDefault("discovered", false).AsBool();
		var rarity = str(card.GetValueOrDefault("rarity", "common"));
		var rarity_color = RARITY_COLORS.GetValueOrDefault(rarity, RARITY_COLORS["common"]);
		var selected = id == codex_selected_id;
		var hover = _hovered(rect);
		_draw_box(rect, selected || hover ? new Color("18282e") : new Color("111e24"), new Color(GOLD, selected ? 0.92f : (hover ? 0.58f : 0.28f)));
		DrawRect(new Rect2(rect.Position, new Vector2(rect.Size.X, 5)), new Color(rarity_color, 0.9f));
		var frame_key = kind + "-" + rarity;
		var frame = CARD_FRAMES.GetValueOrDefault(frame_key, UNIT_FRAME);
		var frame_rect = new Rect2(rect.Position + new Vector2(12, 16), new Vector2(100, 166));
		var aperture = _card_frame_aperture(frame_rect, frame_key);
		DrawRect(aperture, new Color("101a20"));
		var portrait = id == str(GAME_STATE.HERO["id"]) ? HERO_PORTRAIT : _unit_portrait(id);
		_draw_art_cover(portrait, aperture);
		DrawTextureRect(frame, frame_rect, false);
		if (!discovered)
		{
			DrawRect(aperture, new Color(0.01f, 0.025f, 0.035f, 0.48f));
			DrawTextureRect(LOCK_ICON, new Rect2(aperture.GetCenter() - Vector2.One * 16, Vector2.One * 32), false);
		}
		var text_x = rect.Position.X + 122;
		var text_width = rect.Size.X - 134;
		_text(SANS, (kind == "hero" ? "HERO" : "UNIT") + "  ·  " + rarity.ToUpperInvariant(), new Rect2(text_x, rect.Position.Y + 17, text_width, 16), 9, rarity_color);
		_text_wrap(SERIF_BOLD, str(card.GetValueOrDefault("name", "Unknown")), new Rect2(text_x, rect.Position.Y + 39, text_width, 39), 13, discovered ? INK : MUTED, 2);
		_text(SANS, str(card.GetValueOrDefault("category", "UNKNOWN")), new Rect2(text_x, rect.Position.Y + 83, text_width, 16), 10, GOLD);
		var style = str(card.GetValueOrDefault("type", "melee")).ToUpperInvariant();
		if (card.ContainsKey("element"))
			style += "  ·  " + str(card["element"]).ToUpperInvariant();
		else
			style += "  ·  NEUTRAL";
		_text(SANS, style, new Rect2(text_x, rect.Position.Y + 106, text_width, 18), 9, TEAL);
		_text(SANS, game.rarity_stars(rarity), new Rect2(text_x, rect.Position.Y + 128, text_width, 16), 10, GOLD);
		_text(SERIF_BOLD, $"STR  {card.GetValueOrDefault("strength", 0).AsInt32()}", new Rect2(text_x, rect.Position.Y + 150, text_width, 22), 14, discovered ? GOLD : MUTED);
		DrawLine(new Vector2(rect.Position.X + 12, rect.Position.Y + 192), new Vector2(rect.End.X - 12, rect.Position.Y + 192), new Color(GOLD, 0.25f), 1.0f);
		var status = discovered ? "DISCOVERED" : (kind == "unit" ? "SEALED · SUMMON POOL" : "FIELD LEGEND");
		_text(SANS, status, new Rect2(rect.Position.X + 14, rect.Position.Y + 207, rect.Size.X - 28, 20), 9, discovered ? TEAL : MUTED);
		if (card.ContainsKey("element") && ICONS.ContainsKey(str(card["element"])))
			DrawTextureRect(ICONS[str(card["element"])], new Rect2(rect.End.X - 36, rect.End.Y - 38, 24, 24), false);
	}

	protected void _draw_codex_detail(GdDictionary record)
	{
		var panel = CODEX_DETAIL_PANEL;
		_draw_ornate_panel(panel, 0.97f);
		_text(SANS, "RECORD DETAIL", new Rect2(panel.Position.X + 18, panel.Position.Y + 14, 330, 18), 10, GOLD);
		if (record.IsEmpty())
		{
			_text(SERIF_BOLD, "No record selected", new Rect2(panel.Position.X + 18, panel.Position.Y + 92, 335, 34), 19, INK, HorizontalAlignment.Center);
			_text_wrap(SANS, "Try another biome or clear a filter to widen the field ledger.", new Rect2(panel.Position.X + 28, panel.Position.Y + 142, 315, 80), 12, MUTED, 3);
			return;
		}
		var card = AsDictionary(record["card"]);
		var id = str(record["id"]);
		var kind = str(record["kind"]);
		var discovered = record.GetValueOrDefault("discovered", false).AsBool();
		var rarity = str(card.GetValueOrDefault("rarity", "common"));
		var rarity_color = RARITY_COLORS.GetValueOrDefault(rarity, RARITY_COLORS["common"]);
		var frame_key = kind + "-" + rarity;
		var frame = CARD_FRAMES.GetValueOrDefault(frame_key, UNIT_FRAME);
		var frame_rect = new Rect2(panel.Position.X + 18, panel.Position.Y + 54, 126, 186);
		var aperture = _card_frame_aperture(frame_rect, frame_key);
		DrawRect(aperture, new Color("101a20"));
		var portrait = id == str(GAME_STATE.HERO["id"]) ? HERO_PORTRAIT : _unit_portrait(id);
		_draw_art_cover(portrait, aperture);
		DrawTextureRect(frame, frame_rect, false);
		if (!discovered)
		{
			DrawRect(aperture, new Color(0.01f, 0.025f, 0.035f, 0.48f));
			DrawTextureRect(LOCK_ICON, new Rect2(aperture.GetCenter() - Vector2.One * 21, Vector2.One * 42), false);
		}
		var info_x = panel.Position.X + 158;
		var info_width = panel.Size.X - 178;
		_text(SANS, kind == "hero" ? "HERO  /  CHRONICLE" : "UNIT  /  COLLECTION", new Rect2(info_x, panel.Position.Y + 62, info_width, 18), 9, rarity_color);
		_text_wrap(SERIF_BOLD, str(card.GetValueOrDefault("name", "Unknown")), new Rect2(info_x, panel.Position.Y + 86, info_width, 48), 17, INK, 2);
		_text(SANS, str(card.GetValueOrDefault("category", "UNKNOWN")), new Rect2(info_x, panel.Position.Y + 140, info_width, 18), 11, GOLD);
		_text(SANS, $"{rarity.ToUpperInvariant()}  ·  {str(card.GetValueOrDefault("type", "melee")).ToUpperInvariant()}", new Rect2(info_x, panel.Position.Y + 165, info_width, 18), 10, rarity_color);
		var record_strength = card.GetValueOrDefault("strength", 0).AsInt32();
		var owned_card = discovered ? game.card_by_id(id) : new GdDictionary();
		if (!owned_card.IsEmpty())
			record_strength = game.modified_card(owned_card).GetValueOrDefault("strength", record_strength).AsInt32();
		_text(SERIF_BOLD, $"STRENGTH  {record_strength}", new Rect2(info_x, panel.Position.Y + 193, info_width, 26), 16, TEAL);
		_text(SANS, "RARITY STARS  ·  " + game.rarity_stars(rarity), new Rect2(info_x, panel.Position.Y + 220, info_width, 18), 10, GOLD);
		if (card.ContainsKey("element"))
			_text(SANS, "ELEMENT  ·  " + str(card["element"]).ToUpperInvariant(), new Rect2(info_x, panel.Position.Y + 241, info_width, 18), 10, TEAL);
		DrawLine(new Vector2(panel.Position.X + 18, panel.Position.Y + 267), new Vector2(panel.End.X - 18, panel.Position.Y + 267), new Color(GOLD, 0.30f), 1.0f);
		var biome = _codex_biome_data(str(card.GetValueOrDefault("category", "")));
		var biome_name = str(biome.GetValueOrDefault("name", card.GetValueOrDefault("category", "the unknown")));
		var biome_copy = str(biome.GetValueOrDefault("subtitle", "A road not yet mapped."));
		var description = kind == "hero"
			? $"A recorded hero of {biome_name}. {biome_copy}"
			: $"A {str(card.GetValueOrDefault("type", "melee"))} unit from {biome_name}. {biome_copy}";
		_text_wrap(SANS, description, new Rect2(panel.Position.X + 20, panel.Position.Y + 282, panel.Size.X - 40, 78), 11, MUTED, 4);
		var status = discovered ? "IN YOUR COLLECTION" : (kind == "unit" ? "SUMMON POOL · NOT YET OWNED" : "FIELD LEGEND · NOT IN YOUR FORMATION");
		_text(SANS, status, new Rect2(panel.Position.X + 18, panel.Position.Y + 374, panel.Size.X - 36, 18), 9, discovered ? TEAL : GOLD, HorizontalAlignment.Center);
		var progression_panel = new Rect2(panel.Position.X + 18, panel.Position.Y + 402, panel.Size.X - 36, 102);
		if (kind == "hero")
		{
			_draw_box(progression_panel, new Color("0b161b"), new Color(GOLD, 0.34f));
			if (id == str(GAME_STATE.HERO["id"]))
			{
				_text(SANS, "ACTIVE HERO ABILITY", new Rect2(progression_panel.Position.X + 12, progression_panel.Position.Y + 10, progression_panel.Size.X - 24, 15), 9, GOLD);
				_text(SERIF_BOLD, "RALLY", new Rect2(progression_panel.Position.X + 12, progression_panel.Position.Y + 30, progression_panel.Size.X - 24, 22), 15, INK);
				_text_wrap(SANS, "+3 Strength for four turns. Cooldown 4; cast at the start of your turn.", new Rect2(progression_panel.Position.X + 12, progression_panel.Position.Y + 55, progression_panel.Size.X - 24, 38), 10, TEAL, 2);
			}
			else
			{
				_text(SANS, "HERO CHRONICLE", new Rect2(progression_panel.Position.X + 12, progression_panel.Position.Y + 10, progression_panel.Size.X - 24, 15), 9, GOLD);
				var hero_record_copy = card.ContainsKey("element")
					? "Elemental affinity · " + str(card.GetValueOrDefault("element", "neutral")).ToUpperInvariant()
					: "This field legend is not the active leader.";
				_text_wrap(SANS, hero_record_copy, new Rect2(progression_panel.Position.X + 12, progression_panel.Position.Y + 32, progression_panel.Size.X - 24, 52), 10, MUTED, 3);
			}
		}
		else if (discovered)
		{
			_draw_box(progression_panel, new Color("0b161b"), new Color(GOLD, 0.34f));
			var record_unit = game.unit_by_id(id);
			if (record_unit.IsEmpty())
				record_unit = card;
			var record_skill = game.skill_for(record_unit);
			_text(SANS, $"INNATE SKILL  ·  {str(record_skill.GetValueOrDefault("name", "NONE"))}", new Rect2(progression_panel.Position.X + 12, progression_panel.Position.Y + 9, progression_panel.Size.X - 24, 16), 10, GOLD);
			_text_wrap(SANS, str(record_skill.GetValueOrDefault("text", "No skill record.")), new Rect2(progression_panel.Position.X + 12, progression_panel.Position.Y + 31, progression_panel.Size.X - 24, 38), 10, TEAL, 2);
			var passive_pips = "";
			for (var pip = 0; pip < 3; pip++)
				passive_pips += pip < game.passive_slots(rarity) ? "●" : "○";
			_text(SANS, "PASSIVE SLOTS  " + passive_pips, new Rect2(progression_panel.Position.X + 12, progression_panel.Position.Y + 76, progression_panel.Size.X - 24, 15), 9, MUTED);
		}
		else if (kind == "unit")
		{
			_text(SANS, "Sealed records reveal their skill when added to your collection.", new Rect2(panel.Position.X + 22, panel.Position.Y + 404, panel.Size.X - 44, 38), 10, MUTED, HorizontalAlignment.Center);
			_draw_button(CODEX_SUMMON_BUTTON, "VISIT THE SUMMON RITE", true);
		}
	}
}

// Chunk: D12
public partial class Desktop : Hub
{
	protected void _draw_desktop_codex()
	{
		_draw_page_backdrop(_lazy_texture(VAULT_BG_PATH, WORLD_WILDS));
		_section_header("THE WAYFARER'S FIELD CODEX", "Records of the road",
			"Heroes and creatures are grouped by biome; sealed units can be pursued through the Summon rite.");
		_draw_codex_filters();
		_draw_codex_sidebar();
		var records = _codex_visible_records();
		var page_count = _codex_page_count(records);
		codex_page = Mathf.Clamp(codex_page, 0, page_count - 1);
		var page_start = codex_page * 4;
		var selected_record = new GdDictionary();
		if (records.Count == 0)
		{
			codex_selected_id = "";
		}
		else
		{
			var selected_index = _codex_record_index(records, codex_selected_id);
			if (selected_index < page_start || selected_index >= Mathf.Min(records.Count, page_start + 4))
				codex_selected_id = str(AsDictionary(records[page_start])["id"]);
			for (var slot = 0; slot < Mathf.Min(4, records.Count - page_start); slot++)
			{
				var index = page_start + slot;
				_draw_codex_card(AsDictionary(records[index]), _codex_card_rect(slot));
			}
			selected_index = _codex_record_index(records, codex_selected_id);
			if (selected_index >= 0)
				selected_record = AsDictionary(records[selected_index]);
		}
		_draw_codex_detail(selected_record);
		if (records.Count == 0)
		{
			_draw_ornate_panel(new Rect2(575, 344, 586, 518), 0.95f);
			_text(SERIF_BOLD, "No records in this entry", new Rect2(610, 520, 516, 34), 19, INK, HorizontalAlignment.Center);
			_text(SANS, "Change the filters or select another biome.", new Rect2(610, 565, 516, 22), 12, MUTED, HorizontalAlignment.Center);
		}
		var back_enabled = codex_page > 0;
		var next_enabled = codex_page < page_count - 1;
		_draw_button(CODEX_PAGE_BACK, "‹", back_enabled);
		_draw_button(CODEX_PAGE_NEXT, "›", next_enabled);
		_text(SANS, $"{codex_page + 1} / {page_count}  ·  {records.Count} RECORDS",
			new Rect2(1226, 893, 140, 20), 9, MUTED, HorizontalAlignment.Center);
	}

	protected Rect2 _retreat_focus_rect()
	{
		return retreat_focus_index == RETREAT_FOCUS_LEAVE ? RETREAT_LEAVE_BUTTON : RETREAT_STAY_BUTTON;
	}

	protected void _retreat_confirmation_action(int index)
	{
		retreat_keyboard_focus = false;
		retreat_focus_index = RETREAT_FOCUS_STAY;
		if (index == RETREAT_FOCUS_STAY)
		{
			confirm_retreat = false;
			return;
		}
		if (index == RETREAT_FOCUS_LEAVE)
		{
			confirm_retreat = false;
			_transition_to(pending_route);
			notice = "";
		}
	}

	protected void _draw_retreat_confirmation()
	{
		DrawRect(new Rect2(0, 0, 1920, 1080), new Color(0.005f, 0.01f, 0.015f, 0.8f));
		// BDe color-coded tops: danger context gets Window_top_red.
		_draw_window_chrome(new Rect2(605, 335, 710, 340), "", new Rect2(), false, new Color(1.0f, 0.5f, 0.45f));
		_text(SERIF_BOLD, battle_reward_pending ? "LEAVE WITHOUT REWARD?" : "RETREAT FROM BATTLE?",
			new Rect2(635, 412, 650, 40), 25, INK, HorizontalAlignment.Center);
		_text(SANS, battle_reward_pending ? "The reward could not be saved and will be lost." : "Your current battle will be lost. No coins are awarded.",
			new Rect2(640, 460, 640, 25), 14, MUTED, HorizontalAlignment.Center);
		_draw_button(RETREAT_STAY_BUTTON, battle_reward_pending ? "STAY" : "KEEP FIGHTING", false);
		_draw_button(RETREAT_LEAVE_BUTTON, battle_reward_pending ? "LEAVE" : "RETREAT", true);
		if (retreat_keyboard_focus)
			DrawRect(_retreat_focus_rect().Grow(4.0f), new Color(TEAL, 0.92f), false, 1.5f);
		_text(SANS, "TAB / D-PAD SELECT  ·  ENTER / A CONFIRM  ·  ESC / B CANCEL",
			new Rect2(650, 635, 620, 18), 9, MUTED, HorizontalAlignment.Center);
	}

	protected string _battle_return_route()
	{
		if (battle_dungeon_id != "")
			return "dungeon";
		return battle_arena_tier >= 0 ? "arena" : "campaign";
	}

	protected void _navigate(string destination)
	{
		_controller_clear_navigation();
		battle_keyboard_focus = false;
		battle_keyboard_focus_slot = -1;
		history_open = false;
		audio_settings_open = false;
		audio_keyboard_focus = false;
		audio_focus_index = AUDIO_FOCUS_MUTE;
		audio_drag_index = -1;
		confirm_retreat = false;
		retreat_keyboard_focus = false;
		retreat_focus_index = RETREAT_FOCUS_STAY;
		battle_guide_open = false;
		results_open = false;
		results_keyboard_focus = false;
		summon_pool_open = false;
		summon_pool_keyboard_focus = false;
		summon_results_keyboard_focus = false;
		summon_idle_keyboard_focus = false;
		summon_idle_focus_index = 0;
		inventory_keyboard_focus = false;
		inventory_focus_index = 0;
		deck_keyboard_focus = false;
		deck_focus_index = 0;
		deck_focus_return_valid = false;
		deck_focus_return_index = 0;
		deck_focus_return_key = "";
		more_menu_open = false;
		more_menu_keyboard_focus = false;
		more_menu_focus_index = 0;
		town_keyboard_focus = false;
		sparring_info = -1;
		sparring_info_keyboard_focus = false;
		sparring_info_focus_index = SPARRING_INFO_FOCUS_CLOSE;
		sparring_pick = -1;
		sparring_picker_page = 0;
		sparring_picker_keyboard_focus = false;
		sparring_picker_focus_index = 0;
		if (modal == "battle" && (battle.result == "" || battle_reward_pending) && destination != "battle")
		{
			pending_route = destination;
			confirm_retreat = true;
			retreat_keyboard_focus = true;
			retreat_focus_index = RETREAT_FOCUS_STAY;
			return;
		}
		_transition_to(destination);
		notice = "";
		desktop_message = "";
	}
}

// Chunk: D13
public partial class Desktop : Hub
{
	protected bool _controller_uses_local_navigation()
	{
		return audio_settings_open || confirm_retreat || results_open || history_open
			|| battle_guide_open || card_info_open || more_menu_open
			|| (modal == "deck" && deck_keyboard_focus)
			|| (modal == "inventory" && inventory_keyboard_focus)
			|| (modal == "summon" && (summon_pool_open || summon_phase != "idle" || summon_idle_keyboard_focus))
			|| (modal == "battle" && battle_keyboard_focus)
			|| modal == "town"
			|| (modal == "sparring" && (sparring_info >= 0 || sparring_pick >= 0));
	}

	protected int _controller_button_keycode(int button_index)
	{
		switch (button_index)
		{
			case (int)JoyButton.A:
				return (int)Key.Enter;
			case (int)JoyButton.B:
			case (int)JoyButton.Back:
				return (int)Key.Escape;
			case (int)JoyButton.X:
				if (modal == "deck" || modal == "inventory" || modal == "summon")
					return (int)Key.F;
				return (int)Key.Space;
			case (int)JoyButton.Y:
				return modal == "battle" ? (int)Key.B : (int)Key.Tab;
			case (int)JoyButton.Start:
			case (int)JoyButton.RightShoulder:
			case (int)JoyButton.LeftShoulder:
				return (int)Key.Tab;
		}
		return (int)Key.None;
	}

	protected bool _controller_button_shifted(int button_index)
	{
		return button_index == (int)JoyButton.LeftShoulder;
	}

	protected int _controller_direction_for_button(int button_index)
	{
		switch (button_index)
		{
			case (int)JoyButton.DpadUp:
				return (int)Key.Up;
			case (int)JoyButton.DpadDown:
				return (int)Key.Down;
			case (int)JoyButton.DpadLeft:
				return (int)Key.Left;
			case (int)JoyButton.DpadRight:
				return (int)Key.Right;
		}
		return (int)Key.None;
	}

	protected void _controller_dispatch_key(int keycode, bool shift_pressed = false)
	{
		var key_event = new InputEventKey();
		key_event.Keycode = (Key)keycode;
		key_event.Pressed = true;
		key_event.ShiftPressed = shift_pressed;
		_unhandled_key_input(key_event);
	}

	protected void _controller_dispatch_direction(int direction_key)
	{
		if (!_controller_uses_local_navigation() && _shell_keyboard_available())
		{
			_controller_dispatch_key((int)Key.Tab, direction_key == (int)Key.Left || direction_key == (int)Key.Up);
			return;
		}
		var mapped_key = direction_key;
		if (more_menu_open || (results_open && modal == "battle") || (history_open && modal == "battle"))
		{
			if (direction_key == (int)Key.Left || direction_key == (int)Key.Up)
				mapped_key = (int)Key.Up;
			else
				mapped_key = (int)Key.Down;
		}
		_controller_dispatch_key(mapped_key);
	}

	protected int _controller_axis_direction_key()
	{
		if (Mathf.Max(Mathf.Abs(controller_axis_x), Mathf.Abs(controller_axis_y)) < 0.45f)
			return (int)Key.None;
		if (Mathf.Abs(controller_axis_x) >= Mathf.Abs(controller_axis_y))
			return controller_axis_x < 0.0f ? (int)Key.Left : (int)Key.Right;
		return controller_axis_y < 0.0f ? (int)Key.Up : (int)Key.Down;
	}

	protected void _controller_set_repeat_direction(int direction_key, string source)
	{
		controller_repeat_direction = direction_key;
		controller_repeat_source = source;
		controller_repeat_timer = 0.34f;
		_controller_dispatch_direction(direction_key);
	}

	protected void _controller_clear_repeat_direction(string source)
	{
		if (controller_repeat_source != source)
			return;
		controller_repeat_direction = (int)Key.None;
		controller_repeat_source = "";
		controller_repeat_timer = 0.0f;
	}

	protected void _controller_clear_navigation()
	{
		controller_axis_x = 0.0f;
		controller_axis_y = 0.0f;
		controller_axis_direction = (int)Key.None;
		controller_repeat_direction = (int)Key.None;
		controller_repeat_source = "";
		controller_repeat_timer = 0.0f;
	}

	protected void _controller_update_repeat(float delta)
	{
		if (controller_repeat_direction == (int)Key.None)
			return;
		controller_repeat_timer -= delta;
		if (controller_repeat_timer > 0.0f)
			return;
		_controller_dispatch_direction(controller_repeat_direction);
		controller_repeat_timer = 0.13f;
	}
}

// Chunk: D14
// Source lines 8,027–8,795 (769 lines)
public partial class Desktop : Hub
{
	public override void _UnhandledInput(InputEvent @event)
	{
		if (@event is InputEventJoypadButton button)
		{
			var direction_key = _controller_direction_for_button((int)button.ButtonIndex);
			if (direction_key != (int)Key.None)
			{
				var direction_source = $"button:{button.Device}:{(int)button.ButtonIndex}";
				if (button.Pressed)
					_controller_set_repeat_direction(direction_key, direction_source);
				else
					_controller_clear_repeat_direction(direction_source);
				GetViewport().SetInputAsHandled();
				return;
			}
			if (!button.Pressed)
				return;
			var keycode = _controller_button_keycode((int)button.ButtonIndex);
			if (keycode == (int)Key.None)
				return;
			_controller_dispatch_key(keycode, _controller_button_shifted((int)button.ButtonIndex));
			GetViewport().SetInputAsHandled();
			return;
		}
		if (@event is not InputEventJoypadMotion motion)
			return;
		if (motion.Axis == JoyAxis.LeftX)
			controller_axis_x = motion.AxisValue;
		else if (motion.Axis == JoyAxis.LeftY)
			controller_axis_y = motion.AxisValue;
		else
			return;
		var axis_direction = _controller_axis_direction_key();
		if (axis_direction != controller_axis_direction)
		{
			controller_axis_direction = axis_direction;
			var axis_source = $"axis:{motion.Device}";
			if (axis_direction == (int)Key.None)
				_controller_clear_repeat_direction(axis_source);
			else
				_controller_set_repeat_direction(axis_direction, axis_source);
		}
		GetViewport().SetInputAsHandled();
	}

	public override void _UnhandledKeyInput(InputEvent @event)
	{
		_unhandled_key_input(@event);
	}

	protected void _unhandled_key_input(InputEvent @event)
	{
		if (@event is not InputEventKey key || !key.Pressed || key.Echo)
			return;
		if (transition_active)
		{
			// A directional wipe owns the whole canvas; do not route shortcuts through the veil.
			GetViewport().SetInputAsHandled();
			return;
		}
		if (opening_intro_active)
		{
			if (key.Keycode == Key.Escape || key.Keycode == Key.Enter || key.Keycode == Key.KpEnter || key.Keycode == Key.Space)
				_finish_opening_intro();
			QueueRedraw();
			GetViewport().SetInputAsHandled();
			return;
		}
		if (audio_settings_open)
		{
			if (key.Keycode == Key.Escape)
			{
				audio_settings_open = false;
				audio_keyboard_focus = false;
				audio_focus_index = AUDIO_FOCUS_MUTE;
				audio_drag_index = -1;
				dragging = false;
				dragged = false;
				_shell_restore_return_focus();
			}
			else if (key.Keycode == Key.Tab || key.Keycode == Key.Up || key.Keycode == Key.Down)
			{
				var focus_direction = key.ShiftPressed || key.Keycode == Key.Up ? -1 : 1;
				if (!audio_keyboard_focus)
					audio_focus_index = focus_direction < 0 ? AUDIO_FOCUS_CLOSE : AUDIO_FOCUS_MUTE;
				else
					audio_focus_index = (audio_focus_index + focus_direction + AUDIO_FOCUS_COUNT) % AUDIO_FOCUS_COUNT;
				audio_keyboard_focus = true;
			}
			else if (key.Keycode == Key.Left || key.Keycode == Key.Right)
			{
				var volume_direction = key.Keycode == Key.Left ? -1 : 1;
				if (!audio_keyboard_focus)
				{
					audio_keyboard_focus = true;
					audio_focus_index = AUDIO_FOCUS_MUSIC;
				}
				_audio_adjust_focused_volume(volume_direction);
			}
			else if (key.Keycode == Key.Enter || key.Keycode == Key.KpEnter || key.Keycode == Key.Space)
			{
				if (!audio_keyboard_focus)
				{
					audio_keyboard_focus = true;
					audio_focus_index = AUDIO_FOCUS_MUTE;
				}
				else if (audio_focus_index == AUDIO_FOCUS_MUTE)
					AudioManager.set_muted(!AudioManager.muted);
				else if (audio_focus_index == AUDIO_FOCUS_PREVIEW)
					AudioManager.play_sfx("card_select");
				else if (audio_focus_index == AUDIO_FOCUS_DONE || audio_focus_index == AUDIO_FOCUS_CLOSE)
				{
					audio_settings_open = false;
					audio_keyboard_focus = false;
					audio_focus_index = AUDIO_FOCUS_MUTE;
					audio_drag_index = -1;
					dragging = false;
					dragged = false;
					_shell_restore_return_focus();
				}
			}
			QueueRedraw();
			GetViewport().SetInputAsHandled();
			return;
		}
		if (confirm_retreat)
		{
			if (key.Keycode == Key.Escape)
			{
				confirm_retreat = false;
				retreat_keyboard_focus = false;
				retreat_focus_index = RETREAT_FOCUS_STAY;
			}
			else if (key.Keycode == Key.Tab || key.Keycode == Key.Left || key.Keycode == Key.Right || key.Keycode == Key.Up || key.Keycode == Key.Down)
			{
				var retreat_direction = key.ShiftPressed || key.Keycode == Key.Left || key.Keycode == Key.Up ? -1 : 1;
				if (!retreat_keyboard_focus)
					retreat_focus_index = retreat_direction < 0 ? RETREAT_FOCUS_LEAVE : RETREAT_FOCUS_STAY;
				else
					retreat_focus_index = Mathf.PosMod(retreat_focus_index + retreat_direction, RETREAT_FOCUS_COUNT);
				retreat_keyboard_focus = true;
			}
			else if (key.Keycode == Key.Enter || key.Keycode == Key.KpEnter || key.Keycode == Key.Space)
			{
				if (!retreat_keyboard_focus)
				{
					retreat_keyboard_focus = true;
					retreat_focus_index = RETREAT_FOCUS_STAY;
				}
				else
					_retreat_confirmation_action(retreat_focus_index);
			}
			QueueRedraw();
			GetViewport().SetInputAsHandled();
			return;
		}
		if (results_open && modal == "battle")
		{
			if (key.Keycode == Key.Tab || key.Keycode == Key.Up || key.Keycode == Key.Down)
				results_keyboard_focus = true;
			else if (key.Keycode == Key.Enter || key.Keycode == Key.KpEnter || key.Keycode == Key.Space)
				_navigate(_battle_return_route());
			QueueRedraw();
			GetViewport().SetInputAsHandled();
			return;
		}
		if (battle_guide_open && modal == "battle")
		{
			if (key.Keycode == Key.Escape || key.Keycode == Key.F1 || key.Keycode == Key.Enter || key.Keycode == Key.KpEnter || key.Keycode == Key.Space)
				battle_guide_open = false;
			QueueRedraw();
			GetViewport().SetInputAsHandled();
			return;
		}
		if (history_open && modal == "battle")
		{
			if (key.Keycode == Key.Escape || key.Keycode == Key.H)
				history_open = false;
			else if (key.Keycode == Key.Up)
				_history_scroll(1);
			else if (key.Keycode == Key.Down)
				_history_scroll(-1);
			QueueRedraw();
			GetViewport().SetInputAsHandled();
			return;
		}
		if (card_info_open && modal == "deck")
		{
			if (key.Keycode == Key.Escape)
			{
				if (card_info_artifact != "")
				{
					card_info_artifact = "";
					_card_info_restore_parent_focus();
				}
				else if (card_info_skill)
				{
					card_info_skill = false;
					_card_info_restore_parent_focus();
				}
				else
				{
					card_info_open = false;
					card_info_keyboard_focus = false;
					card_info_focus_return_valid = false;
					_deck_restore_keyboard_focus_after_detail();
				}
			}
			else if (key.Keycode == Key.Tab || key.Keycode == Key.Left || key.Keycode == Key.Right || key.Keycode == Key.Up || key.Keycode == Key.Down)
			{
				var card_direction = key.ShiftPressed || key.Keycode == Key.Left || key.Keycode == Key.Up ? -1 : 1;
				_card_info_move_focus(card_direction);
			}
			else if (key.Keycode == Key.Enter || key.Keycode == Key.KpEnter || key.Keycode == Key.Space)
				_card_info_activate_focus();
			QueueRedraw();
			GetViewport().SetInputAsHandled();
			return;
		}
		if (more_menu_open)
		{
			if (key.Keycode == Key.Escape)
			{
				more_menu_open = false;
				more_menu_keyboard_focus = false;
				more_menu_focus_index = 0;
				_shell_restore_return_focus();
			}
			else if (key.Keycode == Key.Tab)
			{
				var menu_direction = key.ShiftPressed ? -1 : 1;
				if (!more_menu_keyboard_focus)
				{
					more_menu_keyboard_focus = true;
					more_menu_focus_index = menu_direction > 0 ? 0 : 3;
				}
				else
					more_menu_focus_index = Mathf.PosMod(more_menu_focus_index + menu_direction, 4);
			}
			else if (key.Keycode == Key.Down)
			{
				if (!more_menu_keyboard_focus)
				{
					more_menu_keyboard_focus = true;
					more_menu_focus_index = 0;
				}
				else
					more_menu_focus_index = (more_menu_focus_index + 1) % 4;
			}
			else if (key.Keycode == Key.Up)
			{
				if (!more_menu_keyboard_focus)
				{
					more_menu_keyboard_focus = true;
					more_menu_focus_index = 3;
				}
				else
					more_menu_focus_index = (more_menu_focus_index + 3) % 4;
			}
			else if (key.Keycode == Key.Enter || key.Keycode == Key.KpEnter || key.Keycode == Key.Space)
			{
				if (!more_menu_keyboard_focus)
				{
					more_menu_keyboard_focus = true;
					more_menu_focus_index = 0;
				}
				else
					_more_menu_click(more_menu_focus_index, true);
			}
			QueueRedraw();
			GetViewport().SetInputAsHandled();
			return;
		}
		if (modal == "summon" && summon_pool_open)
		{
			if (key.Keycode == Key.Escape)
			{
				summon_pool_open = false;
				summon_pool_keyboard_focus = false;
			}
			else if (key.Keycode == Key.Tab || key.Keycode == Key.Left || key.Keycode == Key.Right || key.Keycode == Key.Up || key.Keycode == Key.Down)
				summon_pool_keyboard_focus = true;
			else if (key.Keycode == Key.Enter || key.Keycode == Key.KpEnter || key.Keycode == Key.Space)
			{
				if (summon_pool_keyboard_focus)
				{
					summon_pool_open = false;
					summon_pool_keyboard_focus = false;
				}
				else
					summon_pool_keyboard_focus = true;
			}
			QueueRedraw();
			GetViewport().SetInputAsHandled();
			return;
		}
		if (modal == "summon" && summon_phase != "idle")
		{
			if (summon_phase == "reveal")
			{
				if (key.Keycode == Key.Escape)
					_desktop_summon_click(_summon_reveal_action_rect().GetCenter(), true);
				else if (key.Keycode == Key.Tab || key.Keycode == Key.Left || key.Keycode == Key.Right || key.Keycode == Key.Up || key.Keycode == Key.Down)
					summon_results_keyboard_focus = true;
				else if (key.Keycode == Key.Enter || key.Keycode == Key.KpEnter || key.Keycode == Key.Space)
				{
					if (summon_results_keyboard_focus)
						_desktop_summon_click(_summon_reveal_action_rect().GetCenter(), true);
					else
						summon_results_keyboard_focus = true;
				}
			}
			QueueRedraw();
			GetViewport().SetInputAsHandled();
			return;
		}
		if (modal == "summon" && summon_phase == "idle" && key.Keycode == Key.F)
		{
			if (summon_idle_keyboard_focus)
				summon_idle_keyboard_focus = false;
			else
				_summon_idle_focus_begin();
			QueueRedraw();
			GetViewport().SetInputAsHandled();
			return;
		}
		if (modal == "summon" && summon_phase == "idle" && summon_idle_keyboard_focus
			&& (key.Keycode == Key.Tab || key.Keycode == Key.Left || key.Keycode == Key.Right || key.Keycode == Key.Up || key.Keycode == Key.Down
				|| key.Keycode == Key.Enter || key.Keycode == Key.KpEnter || key.Keycode == Key.Space))
		{
			if (key.Keycode == Key.Tab)
				_summon_idle_focus_move(key.ShiftPressed ? -1 : 1);
			else if (key.Keycode == Key.Left || key.Keycode == Key.Up)
				_summon_idle_focus_move(-1);
			else if (key.Keycode == Key.Right || key.Keycode == Key.Down)
				_summon_idle_focus_move(1);
			else
				_summon_idle_focus_activate();
			QueueRedraw();
			GetViewport().SetInputAsHandled();
			return;
		}
		if (sparring_info >= 0 && modal == "sparring")
		{
			if (key.Keycode == Key.Escape)
			{
				sparring_info = -1;
				sparring_info_keyboard_focus = false;
				sparring_info_focus_index = SPARRING_INFO_FOCUS_CLOSE;
			}
			else if (key.Keycode == Key.Tab || key.Keycode == Key.Left || key.Keycode == Key.Right || key.Keycode == Key.Up || key.Keycode == Key.Down)
			{
				var sparring_direction = key.ShiftPressed || key.Keycode == Key.Left || key.Keycode == Key.Up ? -1 : 1;
				if (!sparring_info_keyboard_focus)
					sparring_info_focus_index = sparring_direction < 0 ? SPARRING_INFO_FOCUS_CLOSE : SPARRING_INFO_FOCUS_ACTION;
				else
					sparring_info_focus_index = Mathf.PosMod(sparring_info_focus_index + sparring_direction, SPARRING_INFO_FOCUS_COUNT);
				sparring_info_keyboard_focus = true;
			}
			else if (key.Keycode == Key.Enter || key.Keycode == Key.KpEnter || key.Keycode == Key.Space)
			{
				if (!sparring_info_keyboard_focus)
				{
					sparring_info_keyboard_focus = true;
					sparring_info_focus_index = SPARRING_INFO_FOCUS_CLOSE;
				}
				else if (sparring_info_focus_index == SPARRING_INFO_FOCUS_ACTION)
					_desktop_sparring_info_click(_sp_info_action().GetCenter());
				else
					_desktop_sparring_info_click(_sp_info_closebtn().GetCenter());
			}
			QueueRedraw();
			GetViewport().SetInputAsHandled();
			return;
		}
		if (sparring_pick >= 0 && modal == "sparring")
		{
			if (key.Keycode == Key.Escape)
			{
				sparring_pick = -1;
				sparring_picker_page = 0;
				sparring_picker_keyboard_focus = false;
				sparring_picker_focus_index = 0;
			}
			else if (key.Keycode == Key.Tab || key.Keycode == Key.Left || key.Keycode == Key.Right || key.Keycode == Key.Up || key.Keycode == Key.Down)
			{
				var picker_direction = key.ShiftPressed || key.Keycode == Key.Left || key.Keycode == Key.Up ? -1 : 1;
				_sparring_picker_move_focus(picker_direction);
			}
			else if (key.Keycode == Key.Enter || key.Keycode == Key.KpEnter || key.Keycode == Key.Space)
				_sparring_picker_activate_focus();
			QueueRedraw();
			GetViewport().SetInputAsHandled();
			return;
		}
		if (modal == "town" && (key.Keycode == Key.Tab || key.Keycode == Key.Left || key.Keycode == Key.Right || key.Keycode == Key.Up || key.Keycode == Key.Down))
		{
			var town_direction = key.Keycode == Key.Left || key.Keycode == Key.Up || (key.Keycode == Key.Tab && key.ShiftPressed) ? -1 : 1;
			_town_move_keyboard_focus(town_direction);
			QueueRedraw();
			GetViewport().SetInputAsHandled();
			return;
		}
		if (modal == "town" && (key.Keycode == Key.Enter || key.Keycode == Key.KpEnter || key.Keycode == Key.Space))
		{
			_town_activate_keyboard_focus();
			QueueRedraw();
			GetViewport().SetInputAsHandled();
			return;
		}
		if (modal == "deck" && key.Keycode == Key.F)
		{
			if (deck_keyboard_focus)
			{
				deck_keyboard_focus = false;
				deck_focus_index = 0;
				deck_focus_return_valid = false;
				deck_focus_return_key = "";
			}
			else
				_deck_keyboard_focus_begin();
			QueueRedraw();
			GetViewport().SetInputAsHandled();
			return;
		}
		if (modal == "deck" && deck_keyboard_focus
			&& (key.Keycode == Key.Tab || key.Keycode == Key.Left || key.Keycode == Key.Right || key.Keycode == Key.Up || key.Keycode == Key.Down
				|| key.Keycode == Key.Enter || key.Keycode == Key.KpEnter || key.Keycode == Key.Space))
		{
			if (key.Keycode == Key.Tab)
				_deck_keyboard_focus_move(key.ShiftPressed ? -1 : 1);
			else if (key.Keycode == Key.Left || key.Keycode == Key.Up)
				_deck_keyboard_focus_move(-1);
			else if (key.Keycode == Key.Right || key.Keycode == Key.Down)
				_deck_keyboard_focus_move(1);
			else
				_deck_keyboard_focus_activate();
			QueueRedraw();
			GetViewport().SetInputAsHandled();
			return;
		}
		if (modal == "inventory" && key.Keycode == Key.F)
		{
			if (inventory_keyboard_focus)
				inventory_keyboard_focus = false;
			else
				_inventory_keyboard_focus_begin();
			QueueRedraw();
			GetViewport().SetInputAsHandled();
			return;
		}
		if (modal == "inventory" && inventory_keyboard_focus
			&& (key.Keycode == Key.Tab || key.Keycode == Key.Left || key.Keycode == Key.Right || key.Keycode == Key.Up || key.Keycode == Key.Down
				|| key.Keycode == Key.Enter || key.Keycode == Key.KpEnter || key.Keycode == Key.Space))
		{
			if (key.Keycode == Key.Tab)
				_inventory_keyboard_focus_move(key.ShiftPressed ? -1 : 1);
			else if (key.Keycode == Key.Left || key.Keycode == Key.Up)
				_inventory_keyboard_focus_move(-1);
			else if (key.Keycode == Key.Right || key.Keycode == Key.Down)
				_inventory_keyboard_focus_move(1);
			else
				_inventory_keyboard_focus_activate();
			QueueRedraw();
			GetViewport().SetInputAsHandled();
			return;
		}
		if (modal == "deck" && key.Keycode == Key.E)
		{
			_open_formation_loadout();
			QueueRedraw();
			GetViewport().SetInputAsHandled();
			return;
		}
		if (key.Keycode == Key.F1 && modal == "battle")
		{
			battle_guide_open = true;
			QueueRedraw();
			GetViewport().SetInputAsHandled();
			return;
		}
		if (key.Keycode == Key.H && modal == "battle")
		{
			history_open = true;
			history_offset = 0;
			QueueRedraw();
			GetViewport().SetInputAsHandled();
			return;
		}
		if (_handle_battle_keyboard_input(key))
		{
			QueueRedraw();
			GetViewport().SetInputAsHandled();
			return;
		}
		switch (key.Keycode)
		{
			case Key.Escape:
				if (modal == "summon" && summon_pool_open)
					summon_pool_open = false;
				else if (modal == "campaign" && campaign_biome_open)
					_campaign_close_biome();
				else
				{
					var escape_destination = modal == "battle" ? _battle_return_route() : "";
					_navigate(escape_destination);
					if (shell_keyboard_focus && !confirm_retreat)
						shell_focus_index = _shell_navigation_index_for(escape_destination);
				}
				break;
			case Key.Key1: _shell_focus_and_navigate(0); break;
			case Key.Key2: _shell_focus_and_navigate(1); break;
			case Key.Key3: _shell_focus_and_navigate(2); break;
			case Key.Key4: _shell_focus_and_navigate(3); break;
			case Key.Key5: _shell_focus_and_navigate(4); break;
			case Key.Tab: _shell_move_focus(key.ShiftPressed ? -1 : 1); break;
			case Key.Enter:
			case Key.KpEnter:
				if (shell_keyboard_focus)
					_shell_activate_focus();
				else if (modal == "" && _world_expedition_visible())
					_activate_world_expedition();
				else
					return;
				break;
			case Key.Left:
				if (modal == "") target_offset = 0.0f;
				break;
			case Key.Right:
				if (modal == "") target_offset = 720.0f;
				break;
			case Key.Space:
				if (shell_keyboard_focus)
					_shell_activate_focus();
				else if (modal == "battle" && battle.result == "" && battle.selected >= 0)
				{
					var aim_slot = -1;
					for (var slot = 0; slot < 6; slot++)
					{
						if (!AsDictionary(battle.enemy_card(slot)).IsEmpty())
						{
							aim_slot = slot;
							break;
						}
					}
					if (aim_slot >= 0)
						_desktop_battle_click(_battle_slot_rect("enemy", aim_slot).GetCenter());
				}
				break;
			default:
				return;
		}
		QueueRedraw();
		GetViewport().SetInputAsHandled();
	}

	protected bool _world_drag_allowed()
	{
		return modal == "" && !opening_intro_active && !transition_active
			&& !audio_settings_open && !more_menu_open && !confirm_retreat
			&& !results_open && !history_open && !battle_guide_open
			&& !card_info_open;
	}

	protected void _clear_keyboard_focus_for_pointer()
	{
		shell_keyboard_focus = false;
		shell_focus_return_valid = false;
		town_keyboard_focus = false;
		more_menu_keyboard_focus = false;
		audio_keyboard_focus = false;
		card_info_keyboard_focus = false;
		card_info_focus_return_valid = false;
		retreat_keyboard_focus = false;
		results_keyboard_focus = false;
		battle_keyboard_focus = false;
		battle_keyboard_focus_slot = -1;
		sparring_info_keyboard_focus = false;
		if (sparring_picker_keyboard_focus)
			sparring_picker_focus_index = 0;
		sparring_picker_keyboard_focus = false;
		summon_pool_keyboard_focus = false;
		summon_results_keyboard_focus = false;
		summon_idle_keyboard_focus = false;
		inventory_keyboard_focus = false;
		deck_keyboard_focus = false;
		deck_focus_index = 0;
		deck_focus_return_valid = false;
		deck_focus_return_key = "";
	}

	protected void _desktop_down(Vector2 pos)
	{
		_controller_clear_navigation();
		_clear_keyboard_focus_for_pointer();
		press_pos = pos;
		last_pos = pos;
		dragging = true;
		dragged = false;
		audio_drag_index = -1;
		if (audio_settings_open)
		{
			if (AUDIO_MUSIC_HIT.HasPoint(pos))
				audio_drag_index = AUDIO_FOCUS_MUSIC;
			else if (AUDIO_SFX_HIT.HasPoint(pos))
				audio_drag_index = AUDIO_FOCUS_SFX;
		}
		QueueRedraw();
	}

	protected void _desktop_move(Vector2 pos)
	{
		if (opening_intro_active || !dragging)
			return;
		if (pos.DistanceTo(press_pos) > 12.0f)
			dragged = true;
		if (pos != last_pos)
			QueueRedraw();
		if (audio_settings_open && (audio_drag_index == AUDIO_FOCUS_MUSIC || audio_drag_index == AUDIO_FOCUS_SFX))
		{
			if (dragged)
				_audio_set_volume_at_pointer(audio_drag_index, pos, false);
			last_pos = pos;
			return;
		}
		if (_world_drag_allowed() && WORLD_VIEW.HasPoint(press_pos) && dragged)
			world_offset = Mathf.Clamp(world_offset - (pos.X - last_pos.X) * 720.0f / WORLD_VIEW.Size.X, 0.0f, 720.0f);
		last_pos = pos;
	}

	protected void _desktop_up(Vector2 pos)
	{
		if (opening_intro_active)
		{
			dragging = false;
			dragged = false;
			_desktop_click(pos);
			return;
		}
		if (!dragging)
			return;
		dragging = false;
		QueueRedraw();
		if (audio_settings_open && (audio_drag_index == AUDIO_FOCUS_MUSIC || audio_drag_index == AUDIO_FOCUS_SFX))
		{
			var finished_audio_drag = dragged;
			var audio_index = audio_drag_index;
			audio_drag_index = -1;
			if (finished_audio_drag)
			{
				_audio_set_volume_at_pointer(audio_index, pos);
				AudioManager.play_sfx("ui_click");
				dragged = false;
				QueueRedraw();
				return;
			}
		}
		if (dragged)
		{
			if (_world_drag_allowed() && WORLD_VIEW.HasPoint(press_pos))
			{
				var movement = pos.X - press_pos.X;
				target_offset = Mathf.Abs(movement) > 75.0f
					? (movement < 0.0f ? 720.0f : 0.0f)
					: (world_offset > 360.0f ? 720.0f : 0.0f);
				if (game.reduced_motion)
					world_offset = target_offset;
				QueueRedraw();
			}
			return;
		}
		_desktop_click(pos);
	}

	protected void _desktop_click(Vector2 pos)
	{
		_clear_keyboard_focus_for_pointer();
		QueueRedraw();
		if (opening_intro_active)
		{
			if (opening_intro_time >= OPENING_BEGIN_START || OPENING_SKIP_RECT.HasPoint(pos))
				_finish_opening_intro();
			return;
		}
		if (transition_active)
			return;
		if (audio_settings_open)
		{
			_audio_settings_click(pos);
			return;
		}
		if (confirm_retreat)
		{
			if (RETREAT_STAY_BUTTON.HasPoint(pos))
				_retreat_confirmation_action(RETREAT_FOCUS_STAY);
			else if (RETREAT_LEAVE_BUTTON.HasPoint(pos))
				_retreat_confirmation_action(RETREAT_FOCUS_LEAVE);
			return;
		}
		if (results_open && modal == "battle")
		{
			results_keyboard_focus = false;
			_desktop_battle_click(pos);
			return;
		}
		if (battle_guide_open && modal == "battle")
		{
			if (new Rect2(790, 825, 340, 55).HasPoint(pos) || _hg_close().HasPoint(pos))
				battle_guide_open = false;
			return;
		}
		if (history_open && modal == "battle")
		{
			if (_hg_close().HasPoint(pos) || new Rect2(1080, 815, 180, 55).HasPoint(pos))
				history_open = false;
			else if (new Rect2(660, 815, 180, 55).HasPoint(pos))
				_history_scroll(12);
			else if (new Rect2(870, 815, 180, 55).HasPoint(pos))
				_history_scroll(-12);
			return;
		}
		if (card_info_open && modal == "deck")
		{
			_desktop_card_info_click(pos);
			return;
		}
		if (modal == "sparring" && (sparring_info >= 0 || sparring_pick >= 0))
		{
			_desktop_sparring_click(pos - PAGE_CENTER_OFFSET);
			return;
		}
		if (AUDIO_SETTINGS_BUTTON.HasPoint(pos))
		{
			more_menu_open = false;
			more_menu_keyboard_focus = false;
			summon_pool_keyboard_focus = false;
			summon_results_keyboard_focus = false;
			audio_settings_open = true;
			audio_keyboard_focus = false;
			audio_focus_index = AUDIO_FOCUS_MUTE;
			audio_drag_index = -1;
			AudioManager.play_sfx("ui_click");
			return;
		}
		if (more_menu_open)
		{
			if (MORE_MENU_BUTTON.HasPoint(pos) || MORE_MENU_CLOSE_RECT.HasPoint(pos))
			{
				more_menu_open = false;
				more_menu_keyboard_focus = false;
				AudioManager.play_sfx("ui_click");
				return;
			}
			if (MORE_MENU_PANEL.HasPoint(pos))
			{
				for (var menu_index = 0; menu_index < 4; menu_index++)
				{
					if (_more_menu_item_rect(menu_index).HasPoint(pos))
					{
						_more_menu_click(menu_index);
						return;
					}
				}
				return;
			}
			more_menu_open = false;
			more_menu_keyboard_focus = false;
			var over_primary_navigation = false;
			for (var menu_nav_index = 0; menu_nav_index < NAV_ITEMS.Count; menu_nav_index++)
			{
				if (_nav_rect(menu_nav_index).HasPoint(pos))
				{
					over_primary_navigation = true;
					break;
				}
			}
			if (!over_primary_navigation)
			{
				AudioManager.play_sfx("ui_click");
				return;
			}
		}
		if (MORE_MENU_BUTTON.HasPoint(pos))
		{
			more_menu_open = true;
			more_menu_keyboard_focus = false;
			more_menu_focus_index = 0;
			summon_pool_keyboard_focus = false;
			summon_results_keyboard_focus = false;
			AudioManager.play_sfx("ui_click");
			return;
		}
		for (var i = 0; i < NAV_ITEMS.Count; i++)
		{
			if (_nav_rect(i).HasPoint(pos))
			{
				_navigate(str(AsDictionary(NAV_ITEMS[i]).GetValueOrDefault("id", "")));
				return;
			}
		}
		if (modal == "summon" && summon_phase == "reveal")
		{
			_desktop_summon_click(pos - PAGE_CENTER_OFFSET);
			return;
		}
		if (modal != "")
			pos -= PAGE_CENTER_OFFSET;
		switch (modal)
		{
			case "": _desktop_world_click(pos); break;
			case "campaign": _desktop_campaign_click(pos); break;
			case "deck": _desktop_deck_click(pos); break;
			case "summon": _desktop_summon_click(pos); break;
			case "shop": _desktop_shop_click(pos); break;
			case "store": _desktop_store_click(pos); break;
			case "sparring": _desktop_sparring_click(pos); break;
			case "inventory": _desktop_inventory_click(pos); break;
			case "town": _desktop_town_click(pos); break;
			case "arena": _desktop_arena_click(pos); break;
			case "dungeon": _desktop_dungeon_click(pos); break;
			case "battle": _desktop_battle_click(pos); break;
			case "codex": _desktop_codex_click(pos); break;
			default:
				if (new Rect2(862, 685, 450, 65).HasPoint(pos))
					_navigate("");
				break;
		}
	}

	protected void _desktop_codex_click(Vector2 pos)
	{
		var kind_ids = new[] { "all", "heroes", "units" };
		for (var index = 0; index < CODEX_KIND_RECTS.Length; index++)
		{
			if (!CODEX_KIND_RECTS[index].HasPoint(pos))
				continue;
			codex_kind = kind_ids[index];
			codex_page = 0;
			codex_selected_id = "";
			_fx_page_ping(CODEX_KIND_RECTS[index].GetCenter(), TEAL, 88.0f);
			return;
		}
		var status_ids = new[] { "all", "discovered", "undiscovered" };
		for (var index = 0; index < CODEX_STATUS_RECTS.Length; index++)
		{
			if (!CODEX_STATUS_RECTS[index].HasPoint(pos))
				continue;
			codex_status = status_ids[index];
			codex_page = 0;
			codex_selected_id = "";
			_fx_page_ping(CODEX_STATUS_RECTS[index].GetCenter(), TEAL, 88.0f);
			return;
		}
		if (CODEX_CATEGORY_ALL_RECT.HasPoint(pos))
		{
			codex_category = "ALL";
			codex_page = 0;
			codex_selected_id = "";
			_fx_page_ping(CODEX_CATEGORY_ALL_RECT.GetCenter(), GOLD, 88.0f);
			return;
		}
		for (var index = 0; index < GAME_STATE.CAMPAIGN_BIOMES.Count; index++)
		{
			if (!_codex_category_rect(index).HasPoint(pos))
				continue;
			var biome = AsDictionary(GAME_STATE.CAMPAIGN_BIOMES[index]);
			codex_category = str(biome.GetValueOrDefault("id", ""));
			codex_page = 0;
			codex_selected_id = "";
			var category_tint = new Color(str(biome.GetValueOrDefault("tint", "")));
			_fx_page_ping(_codex_category_rect(index).GetCenter(), category_tint, 92.0f);
			return;
		}
		var records = _codex_visible_records();
		var page_count = _codex_page_count(records);
		codex_page = Mathf.Clamp(codex_page, 0, page_count - 1);
		if (CODEX_PAGE_BACK.HasPoint(pos) && codex_page > 0)
		{
			codex_page--;
			codex_selected_id = str(AsDictionary(records[codex_page * 4]).GetValueOrDefault("id", ""));
			_fx_page_ping(CODEX_PAGE_BACK.GetCenter(), GOLD, 74.0f);
			return;
		}
		if (CODEX_PAGE_NEXT.HasPoint(pos) && codex_page < page_count - 1)
		{
			codex_page++;
			codex_selected_id = str(AsDictionary(records[codex_page * 4]).GetValueOrDefault("id", ""));
			_fx_page_ping(CODEX_PAGE_NEXT.GetCenter(), GOLD, 74.0f);
			return;
		}
		var selected_index = _codex_record_index(records, codex_selected_id);
		if (selected_index >= 0 && CODEX_SUMMON_BUTTON.HasPoint(pos))
		{
			var selected_record = AsDictionary(records[selected_index]);
			if (str(selected_record.GetValueOrDefault("kind", "")) == "unit" && !selected_record.GetValueOrDefault("discovered", false).AsBool())
				_navigate("summon");
			return;
		}
		var page_start = codex_page * 4;
		for (var slot = 0; slot < Mathf.Min(4, records.Count - page_start); slot++)
		{
			if (!_codex_card_rect(slot).HasPoint(pos))
				continue;
			var clicked_record = AsDictionary(records[page_start + slot]);
			codex_selected_id = str(clicked_record.GetValueOrDefault("id", ""));
			var clicked_card = AsDictionary(clicked_record.GetValueOrDefault("card", new GdDictionary()));
			var rarity_tint = RARITY_COLORS.GetValueOrDefault(str(clicked_card.GetValueOrDefault("rarity", "common")), GOLD);
			_fx_page_ping(_codex_card_rect(slot).GetCenter(), rarity_tint, 126.0f);
			AudioManager.play_sfx("card_select");
			return;
		}
	}

	protected void _desktop_world_click(Vector2 pos)
	{
		if (WORLD_PAGE_BACK.HasPoint(pos))
		{
			target_offset = 0.0f;
			AudioManager.play_sfx("ui_click");
			return;
		}
		if (WORLD_PAGE_NEXT.HasPoint(pos))
		{
			target_offset = 720.0f;
			AudioManager.play_sfx("ui_click");
			return;
		}
		if (WORLD_EXPEDITION_BUTTON.HasPoint(pos) && _world_expedition_visible())
		{
			_activate_world_expedition();
			return;
		}
		if (!WORLD_VIEW.HasPoint(pos))
			return;
		foreach (Variant place_value in WORLD_PLACES)
		{
			var place = AsDictionary(place_value);
			var marker_position = _world_marker_position(place);
			if (marker_position.X < WORLD_VIEW.Position.X + 110 || marker_position.X > WORLD_VIEW.End.X - 110)
				continue;
			if (!_world_marker_contains_point(marker_position, pos))
				continue;
			var destination = str(place.GetValueOrDefault("id", ""));
			if (destination == "forge")
				destination = "inventory";
			_navigate(destination);
			return;
		}
	}

	protected void _desktop_dungeon_click(Vector2 pos)
	{
		if (new Rect2(1585, 868, 285, 50).HasPoint(pos))
		{
			_navigate("deck");
			return;
		}
		for (var i = 0; i < GAME_STATE.DUNGEON_WINGS.Count; i++)
		{
			var wing_rect = _dungeon_wing_rect(i);
			if (!wing_rect.HasPoint(pos))
				continue;
			dungeon_selected = i;
			notice = "";
			var selected_wing = AsDictionary(GAME_STATE.DUNGEON_WINGS[i]);
			var wing_tint = ATTACK_TINT.GetValueOrDefault(str(selected_wing.GetValueOrDefault("element", "")), GOLD);
			_fx_page_ping(wing_rect.GetCenter(), wing_tint, 116.0f);
			AudioManager.play_sfx("ui_click");
			return;
		}
		for (var room_index = 0; room_index < GAME_STATE.DUNGEON_ROOMS.Count; room_index++)
		{
			if (!_dungeon_enter_rect(room_index).HasPoint(pos))
				continue;
			var wing = AsDictionary(GAME_STATE.DUNGEON_WINGS[dungeon_selected]);
			var wing_id = str(wing.GetValueOrDefault("id", ""));
			if (!game.deck_ready())
			{
				notice = "Select exactly eight units in your deck first.";
				return;
			}
			if (!game.can_enter_dungeon(wing_id, room_index))
			{
				notice = "Clear the previous room before descending.";
				return;
			}
			if (battle.start_dungeon(game, wing_id, room_index))
			{
				stage_index = -1;
				battle_arena_tier = -1;
				battle_dungeon_id = wing_id;
				battle_dungeon_floor = room_index;
				_reset_battle_reward();
				_transition_to("battle");
				var room_tint = ATTACK_TINT.GetValueOrDefault(str(wing.GetValueOrDefault("element", "")), GOLD);
				_fx_battle_entry(room_tint);
				notice = "";
			}
			else
				notice = "That room cannot be entered yet.";
			return;
		}
	}
}

// Chunk: D15
// Source lines 8,796–9,503 (708 lines)
public partial class Desktop : Hub
{
	protected void _desktop_campaign_click(Vector2 pos)
	{
		if (campaign_zoom_active)
			return;
		if (!campaign_biome_open)
		{
			if (CAMPAIGN_MAP_VIEW.HasPoint(pos))
			{
				var biome_index = _campaign_biome_at(pos);
				if (biome_index >= 0)
					_campaign_open_biome(biome_index);
			}
			return;
		}
		if (CAMPAIGN_BACK_RECT.HasPoint(pos))
		{
			_campaign_close_biome();
			return;
		}
		if (CAMPAIGN_EDIT_DECK_RECT.HasPoint(pos))
		{
			_navigate("deck");
			return;
		}
		if (CAMPAIGN_FRONTIER_RECT.HasPoint(pos))
		{
			var frontier = game.campaign_next_stage();
			if (frontier >= 0)
			{
				var frontier_biome = frontier / GAME_STATE.CAMPAIGN_NODES_PER_BIOME;
				if (frontier_biome != campaign_selected_biome)
				{
					campaign_selected_stage = frontier;
					_campaign_close_biome();
					return;
				}
				campaign_selected_stage = frontier;
				notice = "";
				var frontier_data = _campaign_biome_for_stage(frontier);
				_fx_page_ping(_campaign_stage_center(frontier), new Color(str(frontier_data.GetValueOrDefault("tint", "d9b978"))), 124.0f);
				QueueRedraw();
			}
			return;
		}
		if (game.campaign_stage_kind(campaign_selected_stage) == "event")
		{
			if (CAMPAIGN_EVENT_AID_RECT.HasPoint(pos))
			{
				_campaign_resolve_action(campaign_selected_stage, "aid");
				return;
			}
			if (CAMPAIGN_EVENT_TOLL_RECT.HasPoint(pos))
			{
				_campaign_resolve_action(campaign_selected_stage, "toll");
				return;
			}
		}
		if (CAMPAIGN_ENTER_RECT.HasPoint(pos))
		{
			if (game.campaign_stage_is_battle(campaign_selected_stage) && !game.deck_ready())
			{
				_navigate("deck");
				return;
			}
			_campaign_enter_stage(campaign_selected_stage);
			return;
		}
		if (!CAMPAIGN_MAP_VIEW.HasPoint(pos))
			return;
		for (var index = 0; index < GAME_STATE.STAGES.Count; index++)
		{
			if (!_campaign_node_visible(index) || !_campaign_node_rect(index).HasPoint(pos))
				continue;
			campaign_selected_stage = index;
			notice = "";
			var biome = _campaign_biome_for_stage(index);
			_fx_page_ping(_campaign_stage_center(index), new Color(str(biome.GetValueOrDefault("tint", "d9b978"))), 124.0f);
			AudioManager.play_sfx("card_select");
			QueueRedraw();
			break;
		}
	}

	protected void _open_formation_loadout()
	{
		var cards = _inventory_cards();
		if (cards.Count == 0)
			return;
		notice = "";
		var lineup = _deck_lineup();
		inventory_card_index = 0;
		if (lineup.Count > 0)
		{
			var lead_unit_id = str(AsDictionary(lineup[0]).GetValueOrDefault("id", ""));
			for (var card_index = 0; card_index < cards.Count; card_index++)
			{
				if (str(AsDictionary(cards[card_index]).GetValueOrDefault("id", "")) == lead_unit_id)
				{
					inventory_card_index = card_index;
					break;
				}
			}
		}
		inventory_relic_page = 0;
		_navigate("inventory");
	}

	protected void _desktop_deck_click(Vector2 pos)
	{
		notice = "";
		if (DECK_VIEW_ARTIFACTS_RECT.HasPoint(pos))
		{
			_open_formation_loadout();
			return;
		}
		if (DECK_VIEW_CAMPAIGN_RECT.HasPoint(pos))
		{
			_navigate("campaign");
			return;
		}
		var kind_ids = new[] { "all", "hero", "units" };
		for (var i = 0; i < 3; i++)
		{
			var kind_rect = _deck_kind_filter_rect(i);
			if (!kind_rect.HasPoint(pos))
				continue;
			deck_kind = kind_ids[i];
			deck_page = 0;
			_fx_page_ping(kind_rect.GetCenter(), TEAL, 82.0f);
			return;
		}
		var mode_ids = new[] { "all", "melee", "ranged" };
		for (var i = 0; i < 3; i++)
		{
			var mode_rect = _deck_attack_filter_rect(i);
			if (!mode_rect.HasPoint(pos))
				continue;
			deck_filter = mode_ids[i];
			deck_page = 0;
			_fx_page_ping(mode_rect.GetCenter(), TEAL, 82.0f);
			return;
		}
		var collection = _deck_filtered_units();
		var page_count = _deck_page_count(collection);
		deck_page = Mathf.Clamp(deck_page, 0, page_count - 1);
		if (DECK_COLL_PAGE_BACK_RECT.HasPoint(pos) && deck_page > 0)
		{
			deck_page--;
			_fx_page_ping(DECK_COLL_PAGE_BACK_RECT.GetCenter(), GOLD, 72.0f);
			return;
		}
		if (DECK_COLL_PAGE_NEXT_RECT.HasPoint(pos) && deck_page < page_count - 1)
		{
			deck_page++;
			_fx_page_ping(DECK_COLL_PAGE_NEXT_RECT.GetCenter(), GOLD, 72.0f);
			return;
		}
		var start = deck_page * COLL_PAGE;
		for (var slot = 0; slot < Mathf.Min(COLL_PAGE, Mathf.Max(0, collection.Count - start)); slot++)
		{
			var card_rect = _deck_coll_rect(slot);
			if (!card_rect.HasPoint(pos))
				continue;
			var unit = AsDictionary(collection[start + slot]);
			var id = str(unit.GetValueOrDefault("id", ""));
			var rarity_tint = RARITY_COLORS.GetValueOrDefault(str(unit.GetValueOrDefault("rarity", "common")), GOLD);
			_fx_page_ping(card_rect.GetCenter(), rarity_tint, 108.0f);
			if (id == str(GAME_STATE.HERO["id"]))
			{
				notice = "The Wayfarer leads every formation and cannot be removed.";
				return;
			}
			_open_card_info(id);
			return;
		}
		var lineup = _deck_lineup();
		for (var slot = 0; slot < Mathf.Min(8, lineup.Count); slot++)
		{
			var grid_rect = _deck_grid_rect(slot);
			if (!grid_rect.HasPoint(pos))
				continue;
			var grid_id = str(AsDictionary(lineup[slot]).GetValueOrDefault("id", ""));
			if (_deck_grid_earlier_rect(grid_rect).HasPoint(pos))
			{
				if (game.move_unit(grid_id, -1))
				{
					notice = "Lineup order saved.";
					var moved_to = game.selected.IndexOf(grid_id);
					if (moved_to >= 0)
						_fx_page_ping(_deck_grid_rect(moved_to).GetCenter(), TEAL, 118.0f);
				}
				else
					notice = game.last_save_ok ? "Already at the front of the lineup." : "Could not save; lineup unchanged.";
				return;
			}
			if (_deck_grid_later_rect(grid_rect).HasPoint(pos))
			{
				if (game.move_unit(grid_id, 1))
				{
					notice = "Lineup order saved.";
					var moved_to = game.selected.IndexOf(grid_id);
					if (moved_to >= 0)
						_fx_page_ping(_deck_grid_rect(moved_to).GetCenter(), TEAL, 118.0f);
				}
				else
					notice = game.last_save_ok ? "Already at the end of the lineup." : "Could not save; lineup unchanged.";
				return;
			}
			var focused_card = game.card_by_id(grid_id);
			var focused_tint = RARITY_COLORS.GetValueOrDefault(str(focused_card.GetValueOrDefault("rarity", "common")), GOLD);
			_fx_page_ping(grid_rect.GetCenter(), focused_tint, 118.0f);
			_open_card_info(grid_id);
			return;
		}
	}

	protected void _desktop_inventory_click(Vector2 pos)
	{
		var cards = _inventory_cards();
		inventory_card_index = Mathf.Clamp(inventory_card_index, 0, cards.Count - 1);
		if (INVENTORY_CARD_SELECT_PREVIOUS.HasPoint(pos))
		{
			inventory_card_index = Mathf.PosMod(inventory_card_index - 1, cards.Count);
			notice = "";
			_fx_page_ping(new Rect2(373.0f, 295.0f, 1.0f, 1.0f).GetCenter(), TEAL, 88.0f);
			return;
		}
		if (INVENTORY_CARD_SELECT_NEXT.HasPoint(pos))
		{
			inventory_card_index = Mathf.PosMod(inventory_card_index + 1, cards.Count);
			notice = "";
			_fx_page_ping(new Rect2(373.0f, 295.0f, 1.0f, 1.0f).GetCenter(), TEAL, 88.0f);
			return;
		}
		var relics = _inventory_relics();
		var relic_page_total = _inventory_page_count(relics.Count);
		inventory_relic_page = Mathf.Clamp(inventory_relic_page, 0, relic_page_total - 1);
		if (relic_page_total > 1)
		{
			if (INVENTORY_PAGE_BACK.HasPoint(pos))
			{
				var previous_page = inventory_relic_page;
				inventory_relic_page = Mathf.Max(0, inventory_relic_page - 1);
				notice = "";
				if (inventory_relic_page != previous_page)
					_fx_page_ping(INVENTORY_PAGE_BACK.GetCenter(), GOLD, 70.0f);
				return;
			}
			if (INVENTORY_PAGE_NEXT.HasPoint(pos))
			{
				var previous_page = inventory_relic_page;
				inventory_relic_page = Mathf.Min(relic_page_total - 1, inventory_relic_page + 1);
				notice = "";
				if (inventory_relic_page != previous_page)
					_fx_page_ping(INVENTORY_PAGE_NEXT.GetCenter(), GOLD, 70.0f);
				return;
			}
		}
		var page_start = inventory_relic_page * INVENTORY_PAGE_SIZE;
		var page_end = Mathf.Min(page_start + INVENTORY_PAGE_SIZE, relics.Count);
		var selected_card_id = str(AsDictionary(cards[inventory_card_index]).GetValueOrDefault("id", ""));
		for (var relic_index = page_start; relic_index < page_end; relic_index++)
		{
			var visible_index = relic_index - page_start;
			var id = str(AsDictionary(relics[relic_index]).GetValueOrDefault("id", ""));
			if (_inventory_equip_rect(visible_index).HasPoint(pos))
			{
				var was_equipped = str(game.equipment.GetValueOrDefault(id, "")) == selected_card_id;
				if (game.toggle_artifact(id, selected_card_id))
				{
					notice = game.last_save_ok ? "Equipment saved." : "Could not save on this device.";
					var equip_center = _inventory_card_rect(visible_index).Position + new Vector2(125.0f, 70.0f);
					if (was_equipped)
						_fx_page_ping(equip_center, new Color("b9c7c1"), 96.0f);
					else
						_fx_page_reward(equip_center, new Color("8fd0c4"), "teal");
				}
				else
					notice = game.last_save_ok ? "This card has no free artifact slots." : "Could not save; equipment unchanged.";
				return;
			}
			if (_inventory_upgrade_rect(visible_index).HasPoint(pos))
			{
				var cost_before = game.upgrade_cost(id);
				if (game.upgrade_artifact(id))
				{
					notice = game.last_save_ok ? "Artifact upgraded." : "Could not save on this device.";
					var upgrade_center = _inventory_card_rect(visible_index).Position + new Vector2(125.0f, 70.0f);
					_fx_page_spend(upgrade_center, cost_before, 4);
					_fx_page_reward(upgrade_center, GOLD, "gold");
				}
				else if (!game.last_save_ok)
					notice = "Could not save; upgrade unchanged.";
				else if (game.upgrade_cost(id) < 0)
					notice = "This artifact is at maximum level.";
				else
					notice = "Not enough coins. Win campaign stages to earn more.";
				return;
			}
		}
	}

	protected void _desktop_battle_click(Vector2 pos)
	{
		if (results_open)
		{
			if (RESULTS_CONTINUE_RECT.HasPoint(pos))
				_navigate(_battle_return_route());
			return;
		}
		if (battle.result != "")
		{
			if (battle_reward_pending && new Rect2(970, 700, 240, 64).HasPoint(pos))
			{
				_claim_battle_reward();
				if (!battle_reward_pending)
					_open_results(true);
			}
			return;
		}
		if (new Rect2(975, 700, 110, 46).HasPoint(pos))
		{
			battle_guide_open = true;
			return;
		}
		if (new Rect2(1095, 700, 110, 46).HasPoint(pos))
		{
			history_open = true;
			history_offset = 0;
			return;
		}
		for (var slot = 0; slot < 6; slot++)
		{
			if (!_battle_slot_rect("player", slot).HasPoint(pos))
				continue;
			if (battle.selected == slot)
			{
				battle.clear_selection();
				_fx_page_ping(_battle_slot_rect("player", slot).GetCenter(), new Color("a9b9c5"), 104.0f);
				AudioManager.play_sfx("card_deselect");
			}
			else if (battle.select_player(slot))
			{
				notice = "";
				var ready_card = AsDictionary(battle.player_card(slot));
				var ready_tint = RARITY_COLORS.GetValueOrDefault(str(ready_card.GetValueOrDefault("rarity", "common")), GOLD);
				_fx_page_ping(_battle_slot_rect("player", slot).GetCenter(), ready_tint, 124.0f);
				AudioManager.play_sfx("card_select");
			}
			return;
		}
		for (var slot = 0; slot < 6; slot++)
		{
			if (!_battle_slot_rect("enemy", slot).HasPoint(pos))
				continue;
			if (battle.selected < 0)
			{
				notice = "Press one of your cards first.";
				return;
			}
			if (AsDictionary(battle.enemy_card(slot)).IsEmpty())
			{
				notice = "There is no card there.";
				return;
			}
			if (!battle.attack_target(slot))
				return;
			notice = "";
			attack_flash = game.reduced_motion ? 0.0f : 0.6f;
			if (battle.result == "victory")
			{
				AudioManager.play_sfx("battle_victory");
				_claim_battle_reward();
				if (!battle_reward_pending)
					_open_results(true);
			}
			else if (battle.result == "defeat")
			{
				AudioManager.play_sfx("battle_defeat");
				_open_results(false);
			}
			return;
		}
	}

	protected bool _battle_target_is_legal(int slot)
	{
		if (battle.result != "" || battle.selected < 0)
			return false;
		var target = AsDictionary(battle.enemy_card(slot));
		return !target.IsEmpty() && target.GetValueOrDefault("strength", 0).AsInt32() > 0;
	}

	protected GdArray _battle_keyboard_focus_candidates(string side)
	{
		var candidates = new GdArray();
		for (var slot = 0; slot < 6; slot++)
		{
			if (side == "enemy")
			{
				if (_battle_target_is_legal(slot))
					candidates.Add(slot);
				continue;
			}
			var card = AsDictionary(battle.player_card(slot));
			if (!card.IsEmpty() && card.GetValueOrDefault("strength", 0).AsInt32() > 0)
				candidates.Add(slot);
		}
		return candidates;
	}

	protected void _battle_keyboard_focus_first(string side, int preferred_slot = -1, bool reverse = false)
	{
		var candidates = _battle_keyboard_focus_candidates(side);
		if (candidates.Count == 0)
		{
			battle_keyboard_focus = false;
			battle_keyboard_focus_slot = -1;
			return;
		}
		battle_keyboard_focus = true;
		battle_keyboard_focus_side = side;
		if (candidates.Contains(preferred_slot))
			battle_keyboard_focus_slot = preferred_slot;
		else
			battle_keyboard_focus_slot = candidates[reverse ? candidates.Count - 1 : 0].AsInt32();
	}

	protected void _battle_keyboard_focus_begin(bool reverse = false)
	{
		shell_keyboard_focus = false;
		shell_focus_return_valid = false;
		var focus_side = battle.selected >= 0 ? "enemy" : "player";
		_battle_keyboard_focus_first(focus_side, -1, reverse);
	}

	protected void _battle_keyboard_focus_move(int keycode, int direction = 0)
	{
		var candidates = _battle_keyboard_focus_candidates(battle_keyboard_focus_side);
		if (candidates.Count == 0)
		{
			battle_keyboard_focus = false;
			battle_keyboard_focus_slot = -1;
			return;
		}
		if (keycode == (int)Key.Tab)
		{
			var current_index = candidates.IndexOf(battle_keyboard_focus_slot);
			if (current_index < 0)
				current_index = direction > 0 ? -1 : 0;
			battle_keyboard_focus_slot = candidates[Mathf.PosMod(current_index + direction, candidates.Count)].AsInt32();
			return;
		}
		var row = battle_keyboard_focus_slot / 3;
		var column = battle_keyboard_focus_slot % 3;
		var candidate_slot = battle_keyboard_focus_slot;
		if (keycode == (int)Key.Left)
			candidate_slot = row * 3 + Mathf.PosMod(column - 1, 3);
		else if (keycode == (int)Key.Right)
			candidate_slot = row * 3 + Mathf.PosMod(column + 1, 3);
		else if (keycode == (int)Key.Up || keycode == (int)Key.Down)
			candidate_slot = (1 - row) * 3 + column;
		if (candidates.Contains(candidate_slot))
			battle_keyboard_focus_slot = candidate_slot;
	}

	protected void _battle_keyboard_focus_activate()
	{
		var slot = battle_keyboard_focus_slot;
		if (battle_keyboard_focus_side == "player")
		{
			var attacker = AsDictionary(battle.player_card(slot));
			if (attacker.IsEmpty() || attacker.GetValueOrDefault("strength", 0).AsInt32() <= 0)
				return;
			if (battle.is_frozen(attacker))
			{
				notice = $"{str(attacker.GetValueOrDefault("name", "This card"))} is frozen solid and cannot act.";
				return;
			}
			_desktop_battle_click(_battle_slot_rect("player", slot).GetCenter());
			if (battle.selected == slot)
			{
				battle_keyboard_last_player_slot = slot;
				_battle_keyboard_focus_first("enemy");
			}
			return;
		}
		if (!_battle_target_is_legal(slot))
			return;
		_desktop_battle_click(_battle_slot_rect("enemy", slot).GetCenter());
		if (battle.result != "" || results_open)
		{
			battle_keyboard_focus = false;
			battle_keyboard_focus_slot = -1;
			return;
		}
		_battle_keyboard_focus_first("player", battle_keyboard_last_player_slot);
	}

	protected bool _handle_battle_keyboard_input(InputEventKey key)
	{
		if (modal != "battle")
			return false;
		if (key.Keycode == Key.Escape)
		{
			battle_keyboard_focus = false;
			battle_keyboard_focus_slot = -1;
			return false;
		}
		if (battle.result != "")
		{
			if (!results_open && battle_reward_pending && (key.Keycode == Key.Enter || key.Keycode == Key.KpEnter || key.Keycode == Key.Space))
			{
				_desktop_battle_click(new Rect2(970, 700, 240, 64).GetCenter());
				return true;
			}
			return false;
		}
		var handled = true;
		if (key.Keycode == Key.B)
		{
			if (battle_keyboard_focus)
			{
				battle_keyboard_focus = false;
				battle_keyboard_focus_slot = -1;
			}
			else
				_battle_keyboard_focus_begin(key.ShiftPressed);
		}
		else if (key.Keycode == Key.Backspace && battle.selected >= 0)
		{
			battle_keyboard_last_player_slot = battle.selected;
			battle.clear_selection();
			notice = "";
			_battle_keyboard_focus_first("player", battle_keyboard_last_player_slot);
		}
		else if (battle_keyboard_focus)
		{
			if (key.Keycode == Key.Tab)
				_battle_keyboard_focus_move((int)Key.Tab, key.ShiftPressed ? -1 : 1);
			else if (key.Keycode == Key.Left || key.Keycode == Key.Right || key.Keycode == Key.Up || key.Keycode == Key.Down)
				_battle_keyboard_focus_move((int)key.Keycode);
			else if (key.Keycode == Key.Enter || key.Keycode == Key.KpEnter || key.Keycode == Key.Space)
				_battle_keyboard_focus_activate();
			else
				handled = false;
		}
		else
			handled = false;
		return handled;
	}

	protected bool _hovered(Rect2 rect)
	{
		if (transition_active)
			return false;
		var mouse = GetLocalMousePosition();
		var local_mouse = page_draw_active ? mouse - PAGE_CENTER_OFFSET : mouse;
		if (opening_intro_active)
		{
			if (rect == OPENING_SKIP_RECT)
				return opening_intro_time < OPENING_BEGIN_START && rect.HasPoint(local_mouse);
			if (rect == OPENING_BEGIN_RECT)
				return opening_intro_time >= OPENING_BEGIN_START && rect.HasPoint(local_mouse);
			return false;
		}
		if (audio_settings_open)
			return AUDIO_SETTINGS_PANEL.Encloses(rect) && rect.HasPoint(mouse);
		if (confirm_retreat)
			return (rect == RETREAT_STAY_BUTTON || rect == RETREAT_LEAVE_BUTTON) && rect.HasPoint(mouse);
		if (results_open && modal == "battle")
			return RESULTS_CONTINUE_RECT.Encloses(rect) && rect.HasPoint(mouse);
		if (battle_guide_open && modal == "battle")
			return (rect == new Rect2(790, 825, 340, 55) || rect == _hg_close()) && rect.HasPoint(mouse);
		if (history_open && modal == "battle")
			return (rect == new Rect2(660, 815, 180, 55) || rect == new Rect2(870, 815, 180, 55)
				|| rect == new Rect2(1080, 815, 180, 55) || rect == _hg_close()) && rect.HasPoint(mouse);
		if (card_info_open && modal == "deck")
		{
			if (card_info_artifact != "")
				return _ci_art_popup().Encloses(rect) && rect.HasPoint(mouse);
			if (card_info_skill)
				return _ci_skill_popup().Encloses(rect) && rect.HasPoint(mouse);
			return _ci_window().Encloses(rect) && rect.HasPoint(mouse);
		}
		if (more_menu_open)
		{
			if (rect == MORE_MENU_BUTTON || rect == AUDIO_SETTINGS_BUTTON)
				return rect.HasPoint(mouse);
			for (var index = 0; index < NAV_ITEMS.Count; index++)
				if (rect == _nav_rect(index))
					return rect.HasPoint(mouse);
			return MORE_MENU_PANEL.Encloses(rect) && rect.HasPoint(mouse);
		}
		if (modal == "summon" && summon_pool_open)
		{
			if (!page_draw_active)
			{
				if (rect == MORE_MENU_BUTTON || rect == AUDIO_SETTINGS_BUTTON)
					return rect.HasPoint(mouse);
				for (var index = 0; index < NAV_ITEMS.Count; index++)
					if (rect == _nav_rect(index))
						return rect.HasPoint(mouse);
			}
			return SUMMON_POOL_WINDOW.Encloses(rect) && rect.HasPoint(local_mouse);
		}
		if (modal == "summon" && summon_phase == "reveal")
		{
			if (rect == MORE_MENU_BUTTON || rect == AUDIO_SETTINGS_BUTTON)
				return rect.HasPoint(mouse);
			for (var index = 0; index < NAV_ITEMS.Count; index++)
				if (rect == _nav_rect(index))
					return rect.HasPoint(mouse);
			var reveal_action = _summon_reveal_action_rect();
			return rect == reveal_action && reveal_action.HasPoint(local_mouse);
		}
		if (sparring_info >= 0 && modal == "sparring" && !_sp_info_box().Encloses(rect))
			return false;
		if (sparring_pick >= 0 && modal == "sparring" && !SPARRING_PICKER_RECT.Encloses(rect))
			return false;
		return rect.HasPoint(local_mouse);
	}

	protected void _nine_slice_flexible(
		Texture2D tex,
		Rect2 rect,
		float border_x,
		float border_y,
		Color modulate = default,
		float target_border_x = -1.0f,
		float target_border_y = -1.0f
	)
	{
		if (rect.Size.X < 2.0f || rect.Size.Y < 2.0f)
			return;
		var sw = (float)tex.GetWidth();
		var sh = (float)tex.GetHeight();
		var destination_x = target_border_x < 0.0f ? border_x : target_border_x;
		var destination_y = target_border_y < 0.0f ? border_y : target_border_y;
		var bx = Mathf.Min(destination_x, rect.Size.X * 0.5f);
		var by = Mathf.Min(destination_y, rect.Size.Y * 0.5f);
		var sx = Mathf.Min(border_x, sw * 0.5f);
		var sy = Mathf.Min(border_y, sh * 0.5f);
		DrawTextureRectRegion(tex, new Rect2(rect.Position, new Vector2(bx, by)), new Rect2(0.0f, 0.0f, sx, sy), modulate);
		DrawTextureRectRegion(tex, new Rect2(rect.Position + new Vector2(rect.Size.X - bx, 0.0f), new Vector2(bx, by)), new Rect2(sw - sx, 0.0f, sx, sy), modulate);
		DrawTextureRectRegion(tex, new Rect2(rect.Position + new Vector2(0.0f, rect.Size.Y - by), new Vector2(bx, by)), new Rect2(0.0f, sh - sy, sx, sy), modulate);
		DrawTextureRectRegion(tex, new Rect2(rect.Position + new Vector2(rect.Size.X - bx, rect.Size.Y - by), new Vector2(bx, by)), new Rect2(sw - sx, sh - sy, sx, sy), modulate);
		DrawTextureRectRegion(tex, new Rect2(rect.Position + new Vector2(bx, 0.0f), new Vector2(rect.Size.X - 2.0f * bx, by)), new Rect2(sx, 0.0f, sw - 2.0f * sx, sy), modulate);
		DrawTextureRectRegion(tex, new Rect2(rect.Position + new Vector2(bx, rect.Size.Y - by), new Vector2(rect.Size.X - 2.0f * bx, by)), new Rect2(sx, sh - sy, sw - 2.0f * sx, sy), modulate);
		DrawTextureRectRegion(tex, new Rect2(rect.Position + new Vector2(0.0f, by), new Vector2(bx, rect.Size.Y - 2.0f * by)), new Rect2(0.0f, sy, sx, sh - 2.0f * sy), modulate);
		DrawTextureRectRegion(tex, new Rect2(rect.Position + new Vector2(rect.Size.X - bx, by), new Vector2(bx, rect.Size.Y - 2.0f * by)), new Rect2(sw - sx, sy, sx, sh - 2.0f * sy), modulate);
		DrawTextureRectRegion(tex, new Rect2(rect.Position + new Vector2(bx, by), new Vector2(rect.Size.X - 2.0f * bx, rect.Size.Y - 2.0f * by)), new Rect2(sx, sy, sw - 2.0f * sx, sh - 2.0f * sy), modulate);
	}

	protected void _draw_modern_surface(Rect2 rect, Color fill, Color border, int corner_radius = 14, int border_width = 1)
	{
		if (ui_design_system != null)
			ui_design_system.draw_surface(this, rect, fill, border, corner_radius, border_width);
	}

	protected new void _draw_box(Rect2 rect, Color fill, Color border)
	{
		var radius = (int)Mathf.Clamp(Mathf.Min(rect.Size.X, rect.Size.Y) * 0.12f, 5.0f, 16.0f);
		_draw_modern_surface(rect, fill, border, radius, 1);
	}

	protected void _draw_ornate_panel(Rect2 rect, float alpha = 1.0f)
	{
		var min_edge = Mathf.Min(rect.Size.X, rect.Size.Y);
		var radius = (int)Mathf.Clamp(min_edge * 0.045f, 5.0f, 18.0f);
		var fill = new Color(0.035f, 0.057f, 0.073f, Mathf.Clamp(alpha, 0.0f, 1.0f));
		var border = new Color(0.43f, 0.56f, 0.63f, 0.42f * Mathf.Clamp(alpha, 0.0f, 1.0f));
		_draw_modern_surface(rect, fill, border, radius, 1);
		if (rect.Size.X > 2.0f * radius + 4.0f)
			DrawLine(new Vector2(rect.Position.X + radius, rect.Position.Y + 1.0f),
				new Vector2(rect.End.X - radius, rect.Position.Y + 1.0f), new Color(TEAL, 0.12f * alpha), 1.0f);
	}

	protected void _draw_button_label(Rect2 rect, string label, Color color, int preferred_size, int minimum_size)
	{
		var inset = rect.Size.X < 150.0f ? 16.0f : 26.0f;
		var label_width = Mathf.Max(8.0f, rect.Size.X - inset);
		var fitted_size = _fit_font_size(SANS, label, label_width, preferred_size, minimum_size);
		var vertical_shift = (float)(preferred_size - fitted_size) * 0.5f;
		var label_y = rect.Position.Y + (rect.Size.Y - 22.0f) * 0.5f + vertical_shift;
		_text(SANS, label, new Rect2(rect.Position.X, label_y, rect.Size.X, 26.0f), fitted_size, color, HorizontalAlignment.Center);
	}

	protected new void _draw_button(Rect2 rect, string label, bool primary)
	{
		var hovered = _hovered(rect);
		var pressed = hovered && Input.IsMouseButtonPressed(MouseButton.Left);
		var fill = primary ? new Color("17343b") : new Color("15232c");
		var border = primary ? new Color(GOLD, 0.84f) : new Color("687d87", 0.60f);
		var label_color = primary ? new Color("f1eadb") : new Color("c4d0d2");
		if (hovered)
		{
			fill = primary ? new Color("21454b") : new Color("1c3039");
			border = primary ? new Color(TEAL, 0.86f) : new Color("91a5ad", 0.76f);
			label_color = new Color("ffffff");
		}
		if (pressed)
		{
			fill = primary ? new Color("10272d") : new Color("101b23");
			label_color = new Color("e6eff0");
		}
		var radius = (int)Mathf.Clamp(Mathf.Min(rect.Size.Y * 0.32f, rect.Size.X * 0.12f), 4.0f, 16.0f);
		var button_rect = rect;
		if (pressed)
			button_rect.Position += new Vector2(0.0f, 1.0f);
		_draw_modern_surface(button_rect, fill, border, radius, 1);
		if (primary && rect.Size.X > 80.0f && rect.Size.Y > 30.0f)
			DrawLine(new Vector2(button_rect.Position.X + radius, button_rect.Position.Y + 1.0f),
				new Vector2(button_rect.End.X - radius, button_rect.Position.Y + 1.0f),
				new Color(TEAL, hovered ? 0.42f : 0.20f), 1.0f);
		var font_size = rect.Size.Y >= 44.0f ? 14 : 12;
		var min_font_size = rect.Size.Y < 44.0f ? 9 : 10;
		_draw_button_label(rect, label, label_color, font_size, min_font_size);
	}

	protected bool _contains_any_rect(GdArray rects, Vector2 point)
	{
		foreach (Variant rect_value in rects)
			if (rect_value.AsRect2().HasPoint(point))
				return true;
		return false;
	}

	protected bool _card_info_interactive(Vector2 pos)
	{
		if (!card_info_open)
			return false;
		if (card_info_artifact != "")
		{
			var artifact_targets = new GdArray { _ci_pop_close(_ci_art_popup()), _ci_art_upgrade(), _ci_art_equip() };
			return _contains_any_rect(artifact_targets, pos);
		}
		if (card_info_skill)
			return _ci_pop_close(_ci_skill_popup()).HasPoint(pos);
		var targets = new GdArray { _ci_close(), _ci_rank_upgrade(), _ci_skill_upgrade(), _ci_skill_box() };
		var relics = _ci_owned_relics();
		var page_count = Mathf.Max(1, Mathf.CeilToInt((float)relics.Count / game.MAX_ARTIFACTS_PER_CARD));
		card_info_artifact_page = Mathf.Clamp(card_info_artifact_page, 0, page_count - 1);
		if (card_info_artifact_page > 0)
			targets.Add(_ci_relic_page_back());
		if (card_info_artifact_page < page_count - 1)
			targets.Add(_ci_relic_page_next());
		for (var slot = 0; slot < game.MAX_ARTIFACTS_PER_CARD; slot++)
			targets.Add(_ci_slot(slot));
		if (!game.owned.Contains(card_info_id))
			targets.Add(_ci_lineup_summon());
		else if (game.selected.Contains(card_info_id))
		{
			targets.Add(_ci_lineup_earlier());
			targets.Add(_ci_lineup_later());
			targets.Add(_ci_lineup_remove());
		}
		else
			targets.Add(_ci_lineup_add());
		return _contains_any_rect(targets, pos);
	}

	protected GdArray _card_info_focus_targets()
	{
		var targets = new GdArray();
		if (!card_info_open)
			return targets;
		if (card_info_artifact != "")
		{
			var artifact = game.artifact_by_id(card_info_artifact);
			if (artifact.IsEmpty())
				return targets;
			targets.Add(_ci_pop_close(_ci_art_popup()));
			var artifact_cost = game.upgrade_cost(card_info_artifact);
			if (artifact_cost >= 0 && game.coins >= artifact_cost)
				targets.Add(_ci_art_upgrade());
			var equipped_here = str(game.equipment.GetValueOrDefault(card_info_artifact, "")) == card_info_id;
			if (game.owned.Contains(card_info_id) || equipped_here)
				targets.Add(_ci_art_equip());
			return targets;
		}
		if (card_info_skill)
		{
			targets.Add(_ci_pop_close(_ci_skill_popup()));
			return targets;
		}
		var unit = game.unit_by_id(card_info_id);
		if (unit.IsEmpty() || card_info_id == str(GAME_STATE.HERO["id"]))
			return targets;
		targets.Add(_ci_close());
		if (game.owned.Contains(card_info_id))
		{
			var rank_cost = game.card_rank_upgrade_cost(card_info_id);
			if (rank_cost >= 0 && game.coins >= rank_cost)
				targets.Add(_ci_rank_upgrade());
			var skill_cost = game.card_skill_upgrade_cost(card_info_id);
			if (game.card_has_innate_skill(card_info_id) && skill_cost >= 0 && game.coins >= skill_cost)
				targets.Add(_ci_skill_upgrade());
		}
		targets.Add(_ci_skill_box());
		for (var slot = 0; slot < game.MAX_ARTIFACTS_PER_CARD; slot++)
			targets.Add(_ci_slot(slot));
		var relics = _ci_owned_relics();
		var page_count = Mathf.Max(1, Mathf.CeilToInt((float)relics.Count / game.MAX_ARTIFACTS_PER_CARD));
		card_info_artifact_page = Mathf.Clamp(card_info_artifact_page, 0, page_count - 1);
		if (card_info_artifact_page > 0)
			targets.Add(_ci_relic_page_back());
		if (card_info_artifact_page < page_count - 1)
			targets.Add(_ci_relic_page_next());
		if (!game.owned.Contains(card_info_id))
			targets.Add(_ci_lineup_summon());
		else if (game.selected.Contains(card_info_id))
		{
			targets.Add(_ci_lineup_earlier());
			targets.Add(_ci_lineup_later());
			targets.Add(_ci_lineup_remove());
		}
		else
			targets.Add(_ci_lineup_add());
		return targets;
	}

	protected Rect2 _card_info_focus_rect()
	{
		var targets = _card_info_focus_targets();
		if (targets.Count == 0)
			return new Rect2();
		card_info_focus_index = Mathf.Clamp(card_info_focus_index, 0, targets.Count - 1);
		return targets[card_info_focus_index].AsRect2();
	}

	protected void _card_info_move_focus(int direction)
	{
		var targets = _card_info_focus_targets();
		if (targets.Count == 0)
			return;
		if (!card_info_keyboard_focus)
			card_info_focus_index = direction < 0 ? targets.Count - 1 : 0;
		else
			card_info_focus_index = Mathf.PosMod(card_info_focus_index + direction, targets.Count);
		card_info_keyboard_focus = true;
		QueueRedraw();
	}

	protected void _card_info_restore_parent_focus()
	{
		var targets = _card_info_focus_targets();
		if (card_info_focus_return_valid && targets.Count > 0)
		{
			card_info_focus_index = Mathf.Clamp(card_info_focus_return_index, 0, targets.Count - 1);
			card_info_keyboard_focus = true;
		}
		else
			card_info_keyboard_focus = false;
		card_info_focus_return_valid = false;
		QueueRedraw();
	}
}

// Chunk: D16
// Source lines 9,504–10,185 (682 lines)
public partial class Desktop : Hub
{
	protected void _card_info_activate_focus()
	{
		var targets = _card_info_focus_targets();
		if (targets.Count == 0)
			return;
		if (!card_info_keyboard_focus)
		{
			card_info_focus_index = 0;
			card_info_keyboard_focus = true;
			card_info_focus_return_valid = false;
			QueueRedraw();
			return;
		}
		card_info_focus_index = Mathf.Clamp(card_info_focus_index, 0, targets.Count - 1);
		var previous_focus_index = card_info_focus_index;
		var was_nested = card_info_skill || card_info_artifact != "";
		_desktop_card_info_click(targets[card_info_focus_index].AsRect2().GetCenter());
		var is_nested = card_info_skill || card_info_artifact != "";
		if (!was_nested && is_nested)
		{
			card_info_focus_return_index = previous_focus_index;
			card_info_focus_return_valid = true;
			card_info_focus_index = 0;
			card_info_keyboard_focus = true;
		}
		else if (was_nested && !is_nested)
			_card_info_restore_parent_focus();
		else if (!card_info_open)
		{
			card_info_keyboard_focus = false;
			card_info_focus_return_valid = false;
			_deck_restore_keyboard_focus_after_detail();
		}
		QueueRedraw();
	}

	protected void _draw_card_info_keyboard_focus()
	{
		if (!card_info_keyboard_focus)
			return;
		var focus_rect = _card_info_focus_rect();
		if (focus_rect.Size.X > 0.0f && focus_rect.Size.Y > 0.0f)
			DrawRect(focus_rect.Grow(4.0f), new Color(TEAL, 0.96f), false, 2.0f);
	}

	protected bool _is_interactive(Vector2 pos)
	{
		if (opening_intro_active)
			return opening_intro_time >= OPENING_BEGIN_START || OPENING_SKIP_RECT.HasPoint(pos);
		if (transition_active)
			return false;
		if (audio_settings_open)
			return AUDIO_CLOSE_BUTTON.HasPoint(pos) || AUDIO_MUTE_BUTTON.HasPoint(pos)
				|| AUDIO_MUSIC_HIT.HasPoint(pos) || AUDIO_SFX_HIT.HasPoint(pos)
				|| AUDIO_TEST_BUTTON.HasPoint(pos) || AUDIO_DONE_BUTTON.HasPoint(pos);
		if (confirm_retreat)
			return RETREAT_STAY_BUTTON.HasPoint(pos) || RETREAT_LEAVE_BUTTON.HasPoint(pos);
		if (results_open && modal == "battle")
			return RESULTS_CONTINUE_RECT.HasPoint(pos);
		if (battle_guide_open && modal == "battle")
			return new Rect2(790, 825, 340, 55).HasPoint(pos) || _hg_close().HasPoint(pos);
		if (history_open && modal == "battle")
			return _hg_close().HasPoint(pos) || new Rect2(660, 815, 180, 55).HasPoint(pos)
				|| new Rect2(870, 815, 180, 55).HasPoint(pos) || new Rect2(1080, 815, 180, 55).HasPoint(pos);
		if (card_info_open && modal == "deck")
			return _card_info_interactive(pos);
		if (modal == "sparring" && (sparring_info >= 0 || sparring_pick >= 0))
		{
			var sparring_page_pos = pos - PAGE_CENTER_OFFSET;
			if (sparring_info >= 0)
				return _sp_info_close().HasPoint(sparring_page_pos)
					|| _sp_info_closebtn().HasPoint(sparring_page_pos)
					|| _sp_info_action().HasPoint(sparring_page_pos);
			foreach (Variant target_value in _sparring_picker_focus_targets())
			{
				var target = AsDictionary(target_value);
				if (target.GetValueOrDefault("rect", new Rect2()).AsRect2().HasPoint(sparring_page_pos))
					return true;
			}
			return false;
		}
		if (more_menu_open)
		{
			if (MORE_MENU_BUTTON.HasPoint(pos) || MORE_MENU_CLOSE_RECT.HasPoint(pos) || AUDIO_SETTINGS_BUTTON.HasPoint(pos))
				return true;
			for (var index = 0; index < 4; index++)
				if (_more_menu_item_rect(index).HasPoint(pos))
					return true;
			for (var index = 0; index < NAV_ITEMS.Count; index++)
				if (_nav_rect(index).HasPoint(pos))
					return true;
			return false;
		}
		if (AUDIO_SETTINGS_BUTTON.HasPoint(pos) || MORE_MENU_BUTTON.HasPoint(pos))
			return true;
		for (var i = 0; i < NAV_ITEMS.Count; i++)
			if (_nav_rect(i).HasPoint(pos))
				return true;
		if (modal == "summon" && summon_phase == "reveal")
			return _summon_reveal_action_rect().HasPoint(pos - PAGE_CENTER_OFFSET);
		if (modal != "")
			pos -= PAGE_CENTER_OFFSET;
		switch (modal)
		{
			case "":
			{
				if (WORLD_PAGE_BACK.HasPoint(pos) || WORLD_PAGE_NEXT.HasPoint(pos)
					|| (WORLD_EXPEDITION_BUTTON.HasPoint(pos) && _world_expedition_visible()))
					return true;
				foreach (Variant place_value in WORLD_PLACES)
				{
					var place = AsDictionary(place_value);
					var point = _world_marker_position(place);
					if (point.X < WORLD_VIEW.Position.X + 110 || point.X > WORLD_VIEW.End.X - 110)
						continue;
					if (_world_marker_contains_point(point, pos))
						return true;
				}
				break;
			}
			case "campaign":
			{
				if (campaign_zoom_active)
					return false;
				if (!campaign_biome_open)
					return CAMPAIGN_MAP_VIEW.HasPoint(pos) && _campaign_biome_at(pos) >= 0;
				if (CAMPAIGN_BACK_RECT.HasPoint(pos) || CAMPAIGN_EDIT_DECK_RECT.HasPoint(pos))
					return true;
				if (CAMPAIGN_FRONTIER_RECT.HasPoint(pos) && game.campaign_next_stage() >= 0)
					return true;
				var selected_kind = game.campaign_stage_kind(campaign_selected_stage);
				var selected_open = game.campaign_stage_unlocked(campaign_selected_stage);
				var selected_cleared = game.campaign_stage_cleared(campaign_selected_stage);
				if (selected_kind == "event" && selected_open && !selected_cleared
					&& (CAMPAIGN_EVENT_AID_RECT.HasPoint(pos) || CAMPAIGN_EVENT_TOLL_RECT.HasPoint(pos)))
					return true;
				if (CAMPAIGN_ENTER_RECT.HasPoint(pos) && selected_open
					&& (game.campaign_stage_is_battle(campaign_selected_stage) || !selected_cleared))
					return true;
				if (CAMPAIGN_MAP_VIEW.HasPoint(pos))
				{
					for (var index = 0; index < GAME_STATE.STAGES.Count; index++)
						if (_campaign_node_visible(index) && _campaign_node_rect(index).HasPoint(pos))
							return true;
				}
				break;
			}
			case "deck":
			{
				if (DECK_VIEW_ARTIFACTS_RECT.HasPoint(pos) || DECK_VIEW_CAMPAIGN_RECT.HasPoint(pos))
					return true;
				for (var i = 0; i < 3; i++)
					if (_deck_kind_filter_rect(i).HasPoint(pos) || _deck_attack_filter_rect(i).HasPoint(pos))
						return true;
				var deck_units = _deck_filtered_units();
				var page_count = _deck_page_count(deck_units);
				if ((deck_page > 0 && DECK_COLL_PAGE_BACK_RECT.HasPoint(pos))
					|| (deck_page < page_count - 1 && DECK_COLL_PAGE_NEXT_RECT.HasPoint(pos)))
					return true;
				var deck_start = deck_page * COLL_PAGE;
				for (var slot = 0; slot < Mathf.Min(COLL_PAGE, Mathf.Max(0, deck_units.Count - deck_start)); slot++)
					if (_deck_coll_rect(slot).HasPoint(pos))
						return true;
				var deck_line = _deck_lineup();
				for (var slot = 0; slot < Mathf.Min(8, deck_line.Count); slot++)
					if (_deck_grid_rect(slot).HasPoint(pos))
						return true;
				break;
			}
			case "codex":
			{
				foreach (var rect in CODEX_KIND_RECTS)
					if (rect.HasPoint(pos)) return true;
				foreach (var rect in CODEX_STATUS_RECTS)
					if (rect.HasPoint(pos)) return true;
				if (CODEX_CATEGORY_ALL_RECT.HasPoint(pos)) return true;
				for (var index = 0; index < GAME_STATE.CAMPAIGN_BIOMES.Count; index++)
					if (_codex_category_rect(index).HasPoint(pos)) return true;
				var records = _codex_visible_records();
				var page_count = _codex_page_count(records);
				if ((codex_page > 0 && CODEX_PAGE_BACK.HasPoint(pos))
					|| (codex_page < page_count - 1 && CODEX_PAGE_NEXT.HasPoint(pos)))
					return true;
				var selected_index = _codex_record_index(records, codex_selected_id);
				if (selected_index >= 0)
				{
					var selected_record = AsDictionary(records[selected_index]);
					if (str(selected_record.GetValueOrDefault("kind", "")) == "unit"
						&& !selected_record.GetValueOrDefault("discovered", false).AsBool()
						&& CODEX_SUMMON_BUTTON.HasPoint(pos))
						return true;
				}
				var page_start = codex_page * 4;
				for (var slot = 0; slot < Mathf.Min(4, records.Count - page_start); slot++)
					if (_codex_card_rect(slot).HasPoint(pos)) return true;
				break;
			}
			case "summon":
			{
				if (summon_pool_open)
					return SUMMON_POOL_CLOSE_RECT.HasPoint(pos);
				if (summon_phase == "reveal")
				{
					var reveal_results = summon_receipt.GetValueOrDefault("results", new GdArray()).AsGodotArray();
					if (summon_reveal_i < reveal_results.Count && new Rect2(1440, 866, 190, 50).HasPoint(pos))
						return true;
					return summon_reveal_i >= reveal_results.Count && new Rect2(940, 866, 300, 56).HasPoint(pos);
				}
				if (summon_phase != "idle") return false;
				for (var i = 0; i < GAME_STATE.SUMMON_BANNERS.Count; i++)
					if (_summon_banner_rect(i).HasPoint(pos)) return true;
				return _summon_pull_rect(1).HasPoint(pos) || _summon_pull_rect(10).HasPoint(pos);
			}
			case "shop":
			{
				for (var tab = 0; tab < 2; tab++)
					if (_shop_tab_rect(tab).HasPoint(pos)) return true;
				if (shop_tab == "tokens")
				{
					for (var i = 0; i < GAME_STATE.TOKEN_PACKS.Count; i++)
						if (_market_pack_buy(i).HasPoint(pos)) return true;
					return _market_store_rect().HasPoint(pos);
				}
				var sale = _shop_page_items();
				if (_market_detail_buy_rect().HasPoint(pos)) return true;
				for (var i = 0; i < sale.Count; i++)
					if (_market_slot_rect(i).HasPoint(pos)) return true;
				var market_page_count = Mathf.CeilToInt((float)_shop_sale_items().Count / MARKET_PAGE_SIZE);
				return market_page_count > 1
					&& ((shop_page > 0 && MARKET_PAGE_BACK_RECT.HasPoint(pos))
						|| (shop_page < market_page_count - 1 && MARKET_PAGE_NEXT_RECT.HasPoint(pos)));
			}
			case "sparring":
			{
				if (sparring_info >= 0)
					return _sp_info_close().HasPoint(pos) || _sp_info_closebtn().HasPoint(pos) || _sp_info_action().HasPoint(pos);
				if (sparring_pick >= 0)
				{
					foreach (Variant target_value in _sparring_picker_focus_targets())
						if (AsDictionary(target_value).GetValueOrDefault("rect", new Rect2()).AsRect2().HasPoint(pos)) return true;
					return false;
				}
				for (var i = 0; i < GAME_STATE.SPARRING_SLOT_COSTS.Count; i++)
					if (_sparring_slot_rect(i).HasPoint(pos)) return true;
				return false;
			}
			case "store":
			{
				if (STORE_DAILY_CLAIM_RECT.HasPoint(pos) || STORE_WEEKLY_CLAIM_RECT.HasPoint(pos) || STORE_BACK_RECT.HasPoint(pos))
					return true;
				for (var i = 0; i < GAME_STATE.SUPPLY_PACKS.Count; i++)
					if (_store_supply_buy_rect(i).HasPoint(pos)) return true;
				return false;
			}
			case "inventory":
			{
				if (INVENTORY_CARD_SELECT_PREVIOUS.HasPoint(pos) || INVENTORY_CARD_SELECT_NEXT.HasPoint(pos))
					return true;
				var relics = _inventory_relics();
				var relic_page_total = _inventory_page_count(relics.Count);
				inventory_relic_page = Mathf.Clamp(inventory_relic_page, 0, relic_page_total - 1);
				if ((inventory_relic_page > 0 && INVENTORY_PAGE_BACK.HasPoint(pos))
					|| (inventory_relic_page < relic_page_total - 1 && INVENTORY_PAGE_NEXT.HasPoint(pos)))
					return true;
				var page_start = inventory_relic_page * INVENTORY_PAGE_SIZE;
				var page_end = Mathf.Min(page_start + INVENTORY_PAGE_SIZE, relics.Count);
				var cards = _inventory_cards();
				var selected_card_id = str(AsDictionary(cards[inventory_card_index]).GetValueOrDefault("id", ""));
				for (var i = 0; i < page_end - page_start; i++)
				{
					var relic_id = str(AsDictionary(relics[page_start + i]).GetValueOrDefault("id", ""));
					if (_inventory_equip_rect(i).HasPoint(pos) && _inventory_equip_available(relic_id, selected_card_id)) return true;
					if (_inventory_upgrade_rect(i).HasPoint(pos) && _inventory_upgrade_available(relic_id)) return true;
				}
				break;
			}
			case "town":
			{
				for (var tab = 0; tab < 3; tab++)
					if (_town_tab_rect(tab).HasPoint(pos)) return true;
				if (town_tab == 0)
				{
					foreach (Variant entry_value in _town_services())
					{
						var entry = entry_value.AsGodotArray();
						if (entry[0].AsRect2().HasPoint(pos)) return true;
					}
				}
				else if (town_tab == 2)
				{
					for (var i = 0; i < GAME_STATE.FACTIONS.Count; i++)
					{
						var element = str(GAME_STATE.FACTIONS[i]);
						if (game.faction_cost(element) >= 0 && _faction_upgrade_rect(i).HasPoint(pos)) return true;
					}
				}
				break;
			}
			case "arena":
				foreach (Variant rect_value in _arena_bout_rects())
					if (rect_value.AsRect2().HasPoint(pos)) return true;
				break;
			case "dungeon":
			{
				if (new Rect2(1585, 868, 285, 50).HasPoint(pos)) return true;
				for (var i = 0; i < GAME_STATE.DUNGEON_WINGS.Count; i++)
					if (_dungeon_wing_rect(i).HasPoint(pos)) return true;
				for (var i = 0; i < GAME_STATE.DUNGEON_ROOMS.Count; i++)
					if (_dungeon_enter_rect(i).HasPoint(pos)) return true;
				return false;
			}
			case "battle":
			{
				if (results_open) return RESULTS_CONTINUE_RECT.HasPoint(pos);
				if (new Rect2(975, 700, 110, 46).HasPoint(pos) || new Rect2(1095, 700, 110, 46).HasPoint(pos)) return true;
				if (battle.result != "" && new Rect2(970, 700, 240, 64).HasPoint(pos)) return true;
				if (battle.result == "")
				{
					for (var slot = 0; slot < 6; slot++)
						if (_battle_slot_rect("player", slot).HasPoint(pos) && !AsDictionary(battle.player_card(slot)).IsEmpty()) return true;
						else if (_battle_slot_rect("enemy", slot).HasPoint(pos) && !AsDictionary(battle.enemy_card(slot)).IsEmpty()) return true;
				}
				return false;
			}
			default:
				return new Rect2(862, 685, 450, 65).HasPoint(pos);
		}
		return false;
	}

	protected void _history_scroll(int steps)
	{
		history_offset = Mathf.Clamp(history_offset + steps, 0, Mathf.Max(0, battle.history.Count - 14));
		QueueRedraw();
	}

	protected void _draw_history()
	{
		DrawRect(new Rect2(0, 0, 1920, 1080), new Color(0.005f, 0.01f, 0.015f, 0.86f));
		var panel = new Rect2(605, 220, 710, 680);
		_draw_window_chrome(panel, "BATTLE  /  EVENTS", _hg_close());
		_draw_escape_hint(panel, _hg_close());
		_text(SERIF_BOLD, "Battle history", new Rect2(650, 295, 540, 35), 24, INK);
		DrawLine(new Vector2(650, 348), new Vector2(1270, 348), new Color(GOLD, 0.35f), 1.0f);
		var last = Mathf.Max(0, battle.history.Count - history_offset);
		var first = Mathf.Max(0, last - 14);
		for (var i = first; i < last; i++)
		{
			var y = 365.0f + (i - first) * 29.0f;
			_text(SANS, str(battle.history[i]), new Rect2(650, y, 620, 22), 13, INK);
		}
		_text(SANS, $"{(last > 0 ? first + 1 : 0)}–{last} / {battle.history.Count}  ·  WHEEL OR ARROWS TO SCROLL",
			new Rect2(650, 776, 620, 20), 10, MUTED, HorizontalAlignment.Center);
		if (battle.history.Count > 14)
		{
			var track = new Rect2(1286, 365, 6, 400);
			DrawRect(track, new Color(0, 0, 0, 0.55f));
			var thumb_h = Mathf.Max(36.0f, track.Size.Y * 14.0f / battle.history.Count);
			var denom = (float)Mathf.Max(1, battle.history.Count - 14);
			var thumb_y = track.Position.Y + (track.Size.Y - thumb_h) * Mathf.Clamp((float)history_offset / denom, 0.0f, 1.0f);
			DrawRect(new Rect2(track.Position.X - 2, thumb_y, 10, thumb_h), new Color(GOLD, 0.85f));
		}
		_draw_button(new Rect2(660, 815, 180, 55), "OLDER", false);
		_draw_button(new Rect2(870, 815, 180, 55), "NEWER", false);
		_draw_button(new Rect2(1080, 815, 180, 55), "CLOSE", false);
	}

	protected void _draw_battle_guide()
	{
		DrawRect(new Rect2(0, 0, 1920, 1080), new Color(0.005f, 0.01f, 0.015f, 0.86f));
		var panel = new Rect2(605, 220, 710, 680);
		_draw_window_chrome(panel, "BATTLE  /  FIELD GUIDE", _hg_close());
		_draw_escape_hint(panel, _hg_close());
		_text(SERIF_BOLD, "How battle works", new Rect2(650, 292, 560, 35), 24, INK);
		DrawLine(new Vector2(650, 345), new Vector2(1270, 345), new Color(GOLD, 0.35f), 1.0f);
		for (var i = 0; i < BATTLE_GUIDE_RULES.Count; i++)
		{
			var rule_rect = new Rect2(BATTLE_GUIDE_BODY_RECT.Position + new Vector2(0.0f, i * BATTLE_GUIDE_BODY_LINE_STEP), BATTLE_GUIDE_BODY_RECT.Size);
			_text(SANS, str(BATTLE_GUIDE_RULES[i]), rule_rect, 13, INK);
		}
		_text_fit(SANS, "MOUSE: CLICK SELECT / STRIKE  ·  KEYBOARD B / PAD Y FOCUS  ·  H HISTORY",
			BATTLE_GUIDE_FIRST_HINT_RECT, 10, 8, MUTED, HorizontalAlignment.Center);
		_text_fit(SANS, "D-PAD / ARROWS MOVE  ·  ENTER / PAD A SELECT OR CLOSE  ·  ESC / PAD B BACK",
			BATTLE_GUIDE_SECOND_HINT_RECT, 10, 8, MUTED, HorizontalAlignment.Center);
		_draw_button(new Rect2(790, 825, 340, 55), "CLOSE  [ENTER / F1]", false);
	}

	protected void _update_summon(float delta)
	{
		_update_summon_portal(delta);
		if (summon_flash > 0.0f)
			summon_flash = Mathf.Max(0.0f, summon_flash - delta);
		if (summon_shock_t < SUMMON_SHOCK_TIME)
			summon_shock_t = Mathf.Min(SUMMON_SHOCK_TIME, summon_shock_t + delta);
		foreach (Variant key in summon_arrivals.Keys)
			summon_arrivals[key] = Mathf.Min(99.0f, summon_arrivals.GetValueOrDefault(key, 0.0f).AsSingle() + delta);
		switch (summon_phase)
		{
			case "channel":
				summon_phase_t += delta;
				if (summon_phase_t >= SUMMON_CHANNEL_TIME)
					_begin_summon_reveal();
				break;
			case "reveal":
				var total = summon_receipt.GetValueOrDefault("results", new GdArray()).AsGodotArray().Count;
				if (summon_reveal_i < total)
				{
					summon_phase_t += delta;
					var sequence = _reveal_sequence();
					while (summon_phase_t >= SUMMON_REVEAL_STEP && summon_reveal_i < total)
					{
						summon_phase_t -= SUMMON_REVEAL_STEP;
						summon_reveal_i++;
						var shown = summon_reveal_i - 1;
						if (shown < sequence.Count)
						{
							var reveal_index = sequence[shown].AsInt32();
						if (!summon_arrivals.ContainsKey(reveal_index))
							summon_arrivals[reveal_index] = 0.0f;
						}
					}
				}
				break;
		}
	}

	protected Color _summon_tint()
	{
		var banner = game.banner_by_id(summon_banner);
		return new Color(str(banner.GetValueOrDefault("tint", "78ce9b")));
	}

	protected GdDictionary _summon_portal_profile(string banner_id = "")
	{
		var key = banner_id == "" ? summon_banner : banner_id;
		return AsDictionary(SUMMON_PORTAL_PROFILES.GetValueOrDefault(key, SUMMON_PORTAL_PROFILES["verdant"]));
	}

	protected string _summon_portal_rarity_for_banner(string banner_id)
	{
		foreach (Variant banner_value in GAME_STATE.SUMMON_BANNERS)
		{
			var banner = AsDictionary(banner_value);
			if (str(banner.GetValueOrDefault("id", "")) != banner_id)
				continue;
			var rarity = str(banner.GetValueOrDefault("featured", ""));
			if (SUMMON_PORTAL_TIER_BY_RARITY.ContainsKey(rarity))
				return rarity;
		}
		return "uncommon";
	}

	protected GdDictionary _summon_world_profile(string banner_id = "")
	{
		var key = banner_id == "" ? summon_banner : banner_id;
		var rarity = _summon_portal_rarity_for_banner(key);
		return AsDictionary(SUMMON_WORLD_PROFILES_BY_RARITY.GetValueOrDefault(rarity, SUMMON_WORLD_PROFILES_BY_RARITY["uncommon"]));
	}

	protected void _update_summon_portal(float delta)
	{
		if (summon_portal_profile_id != summon_banner)
			_apply_summon_portal_profile();
		var profile = _summon_portal_profile();
		var accent = new Color(str(profile.GetValueOrDefault("accent", "78ce9b")));
		var secondary = new Color(str(profile.GetValueOrDefault("secondary", "66c9e8")));
		if (summon_phase == "channel")
			summon_portal_progress = Mathf.Clamp(summon_phase_t / SUMMON_CHANNEL_TIME, 0.0f, 1.0f);
		else if (summon_phase == "reveal")
			summon_portal_progress = 1.6f;
		else
			summon_portal_progress = 0.0f;
		var effect_active = summon_viewport != null && modal == "summon";
		var step = effect_active && !game.reduced_motion ? delta : 0.0f;
		if (effect_active && step > 0.0f)
			summon_vortex_time += step;
		if (summon_portal_surface_material != null)
			summon_portal_surface_material.SetShaderParameter("motion_time", summon_vortex_time);
		if (native_summon_portal_effect != null)
			native_summon_portal_effect.Call("advance", step, summon_portal_progress, game.reduced_motion);
		var glow_state = new Vector3(0.48f, 0.16f, 0.5f);
		if (native_summon_portal_effect != null)
			glow_state = native_summon_portal_effect.Call("sample_glow").AsVector3();
		if (summon_portal_glow != null)
		{
			summon_portal_glow.Position = SUMMON_PORTAL_VIEW_CENTER;
			summon_portal_glow.Scale = Vector2.One * glow_state.X;
			summon_portal_glow.Modulate = new Color(accent, glow_state.Y * 0.72f);
		}
		if (summon_portal_bloom != null)
		{
			summon_portal_bloom.Position = SUMMON_PORTAL_VIEW_CENTER;
			summon_portal_bloom.Scale = Vector2.One * Mathf.Clamp(glow_state.X * 5.25f, 2.0f, 2.9f);
			summon_portal_bloom.Modulate = new Color(accent, Mathf.Clamp(glow_state.Y * 0.34f, 0.025f, 0.08f));
		}
		for (var i = 0; i < summon_portal_rings.Count; i++)
		{
			var ring = summon_portal_rings[i];
			var ring_state = new Vector3(0.0f, 0.32f, 0.18f);
			if (native_summon_portal_effect != null)
				ring_state = native_summon_portal_effect.Call("sample_ring", i).AsVector3();
			else
			{
				var sign = i == 1 ? -1.0f : 1.0f;
				ring_state.X = game.reduced_motion ? 0.0f : summon_vortex_time * profile.GetValueOrDefault("orbit_speed", 0.1f).AsSingle() * sign;
				ring_state.Y = 0.30f + i * 0.035f;
				ring_state.Z = 0.17f;
			}
			var orbit_angle = ring_state.X + Mathf.Tau * i / Mathf.Max(1, summon_portal_rings.Count);
			var orbit_radius = 58.0f + i * 12.0f;
			ring.Position = SUMMON_PORTAL_VIEW_CENTER + new Vector2(Mathf.Cos(orbit_angle), Mathf.Sin(orbit_angle)) * orbit_radius;
			ring.Rotation = ring_state.X;
			ring.Scale = Vector2.One * ring_state.Y * 0.29f;
			var ring_tint = i % 2 == 0 ? accent : secondary;
			if (summon_banner == "rainbow")
			{
				var spectrum = new[] { new Color("d89181"), new Color("d8bd79"), new Color("8fbea0"), new Color("8daec8") };
				ring_tint = spectrum[i % spectrum.Length];
			}
			ring.Modulate = new Color(ring_tint, ring_state.Z * 0.90f);
		}
		var particle_count = game.reduced_motion ? 6 : profile.GetValueOrDefault("ambient_count", 14).AsInt32();
		if (native_summon_portal_effect != null)
			particle_count = native_summon_portal_effect.Call("get_particle_count").AsInt32();
		for (var i = 0; i < summon_portal_particles.Count; i++)
		{
			var sprite = summon_portal_particles[i];
			var sample = new Vector3(SUMMON_PORTAL_VIEW_CENTER.X, SUMMON_PORTAL_VIEW_CENTER.Y, 0.0f);
			var particle_scale = 0.055f;
			var particle_rotation = 0.0f;
			if (i < particle_count)
			{
				if (native_summon_portal_effect != null)
				{
					sample = native_summon_portal_effect.Call("sample_particle", i).AsVector3();
					particle_scale = native_summon_portal_effect.Call("sample_particle_scale", i).AsSingle();
					particle_rotation = native_summon_portal_effect.Call("sample_particle_rotation", i).AsSingle();
				}
				else
				{
					var angle = Mathf.Tau * i / Mathf.Max(1, particle_count) + summon_vortex_time * profile.GetValueOrDefault("orbit_speed", 0.1f).AsSingle();
					sample = new Vector3(
						SUMMON_PORTAL_VIEW_CENTER.X + Mathf.Cos(angle) * 106.0f,
						SUMMON_PORTAL_VIEW_CENTER.Y + Mathf.Sin(angle) * 78.0f,
						game.reduced_motion ? 0.20f : 0.28f);
					particle_rotation = angle;
				}
				sprite.Position = new Vector2(sample.X, sample.Y);
				sprite.Scale = Vector2.One * particle_scale;
				sprite.Rotation = particle_rotation;
				sprite.Modulate = new Color(i % 3 == 0 ? secondary : accent, sample.Z);
				sprite.Visible = effect_active;
			}
			else
				sprite.Visible = false;
		}
	}

	protected string _summon_spend_copy()
	{
		return $"-{summon_receipt.GetValueOrDefault("price", 0).AsInt32()} TOKENS";
	}

	protected string _summon_refund_copy()
	{
		var refunds = summon_receipt.GetValueOrDefault("refunds", 0).AsInt32();
		return refunds > 0 ? $"+{refunds} COINS" : "";
	}

	protected string _summon_reveal_caption()
	{
		var transaction_copy = $"{summon_receipt.GetValueOrDefault("price", 0).AsInt32()} TOKENS SPENT";
		var refunds = summon_receipt.GetValueOrDefault("refunds", 0).AsInt32();
		if (refunds > 0)
			transaction_copy += $"  ·  {refunds} COINS REFUNDED";
		return $"{transaction_copy}  ·  These results are the saved receipt; skipping only fast-forwards the reveal.";
	}

	protected string _summon_reveal_status()
	{
		var banner = game.banner_by_id(summon_banner);
		var pity_cap = Mathf.Max(1, banner.GetValueOrDefault("pity", 1).AsInt32());
		var pity_now = Mathf.Clamp(game.banner_pity.GetValueOrDefault(summon_banner, 0).AsInt32(), 0, pity_cap);
		var pulls_remaining = Mathf.Max(0, pity_cap - pity_now);
		var guarantee = str(banner.GetValueOrDefault("guarantee", "rare")).ToUpperInvariant();
		var guarantee_copy = "GUARANTEE READY";
		if (pulls_remaining > 0)
			guarantee_copy = $"{pulls_remaining} {(pulls_remaining == 1 ? "PULL" : "PULLS")} TO GUARANTEED {guarantee}";
		var new_units = 0;
		var duplicates = 0;
		foreach (Variant entry_value in summon_receipt.GetValueOrDefault("results", new GdArray()).AsGodotArray())
		{
			var entry = AsDictionary(entry_value);
			if (entry.GetValueOrDefault("dupe", false).AsBool()) duplicates++;
			else new_units++;
		}
		return $"AFTER RITE  ·  PITY {pity_now} / {pity_cap}  ·  {guarantee_copy}  ·  {new_units} NEW  ·  {duplicates} DUPLICATES";
	}

	protected void _start_summon(int count)
	{
		var outcome = game.summon_on_banner(summon_banner, count);
		if (!outcome.GetValueOrDefault("ok", false).AsBool())
		{
			notice = str(outcome.GetValueOrDefault("error", ""));
			return;
		}
		summon_receipt = AsDictionary(outcome.GetValueOrDefault("receipt", new GdDictionary()));
		notice = "";
		var banner = game.banner_by_id(summon_banner);
		var banner_tint = new Color(str(banner.GetValueOrDefault("tint", "d9b978")));
		var summon_button = _summon_pull_rect(count);
		_fx_page_ping(summon_button.GetCenter(), banner_tint, 118.0f);
		if (fx != null)
		{
			fx.float_text(_page_fx_pos(summon_button.GetCenter()), _summon_spend_copy(), new Color("df9d8b"), 17);
			var refund_copy = _summon_refund_copy();
			if (refund_copy != "")
				fx.float_text(_page_fx_pos(summon_button.GetCenter() + new Vector2(0, -30)), refund_copy, GOLD, 15);
		}
		AudioManager.play_sfx("ui_click");
		summon_results_keyboard_focus = false;
		summon_reveal_i = 0;
		summon_phase_t = 0.0f;
		summon_flash = 0.0f;
		summon_shock_t = SUMMON_SHOCK_TIME;
		summon_arrivals = new GdDictionary();
		if (game.reduced_motion)
			_begin_summon_reveal();
		else
			summon_phase = "channel";
	}

	protected void _begin_summon_reveal()
	{
		if (fx != null)
		{
			fx.clear_float_text(_summon_spend_copy());
			var refund_copy = _summon_refund_copy();
			if (refund_copy != "") fx.clear_float_text(refund_copy);
		}
		summon_phase = "reveal";
		summon_results_keyboard_focus = false;
		summon_phase_t = 0.0f;
		AudioManager.play_sfx("summon_reveal");
		var total = summon_receipt.GetValueOrDefault("results", new GdArray()).AsGodotArray().Count;
		summon_reveal_i = game.reduced_motion ? total : 0;
		summon_arrivals = new GdDictionary();
		if (game.reduced_motion)
		{
			summon_shock_t = SUMMON_SHOCK_TIME;
			for (var i = 0; i < total; i++) summon_arrivals[i] = 99.0f;
		}
		else
		{
			summon_flash = SUMMON_FLASH_TIME;
			summon_shock_t = 0.0f;
			var portal_center = _summon_portal_page_center();
			if (native_impact != null) native_impact.start(portal_center.X, portal_center.Y, false);
			fx.spark_start(native_impact, TEAL, PAGE_CENTER_OFFSET);
			if (fx != null)
			{
				fx.burst("star", portal_center + PAGE_CENTER_OFFSET, 1.7f);
				fx.glow("teal", portal_center + PAGE_CENTER_OFFSET, 480.0f, 1.1f);
				fx.shake(5.0f, 0.3f);
			}
		}
	}

	protected float _ambience_time()
	{
		return game != null && game.reduced_motion ? 0.0f : (float)_atmos_t;
	}

	protected void _draw_mist_bands(float base_y, float alpha)
	{
		if (TEX_MIST == null) return;
		var t = _ambience_time();
		for (var layer = 0; layer < 2; layer++)
		{
			var speed = 16.0f + layer * 11.0f;
			var off = Mathf.PosMod(t * speed + layer * 613.0f, 1024.0f);
			for (var k = 0; k < 3; k++)
			{
				var tile_x = -894.0f + off + k * 1024.0f;
				var y = base_y + layer * 150.0f;
				var layer_alpha = alpha * (layer == 0 ? 1.0f : 0.7f);
				DrawTextureRect(TEX_MIST, new Rect2(tile_x, y, 1024, 220), false, new Color(0.78f, 0.88f, 0.94f, layer_alpha));
			}
		}
	}

	protected void _draw_page_backdrop(Texture2D texture, bool repeat_texture = false)
	{
		var t = _ambience_time();
		var drift = new Vector2(Mathf.Sin(t * 0.11f) * 10.0f, Mathf.Cos(t * 0.07f) * 6.0f);
		var pan = bg_pan * 0.7f;
		DrawTextureRect(texture, new Rect2(114 + drift.X + pan, -16 + drift.Y, 1952, 1112), repeat_texture);
		DrawRect(new Rect2(34 + pan, -16, 2112, 1112), new Color(0.015f, 0.025f, 0.035f, 0.42f));
		_draw_mist_bands(540.0f, 0.13f);
		var sway = Mathf.Sin(t * 0.35f) * 24.0f;
		var pulse = 0.09f + 0.05f * (0.5f + 0.5f * Mathf.Sin(t * 0.6f));
		DrawTextureRect(LIGHT_SHAFT, new Rect2(830 + sway, -60, 520, 640), true, new Color(0.85f, 0.95f, 1.0f, pulse));
		var f1 = 0.5f + 0.5f * Mathf.Sin(t * 7.3f) * Mathf.Sin(t * 3.1f + 1.7f);
		var f2 = 0.5f + 0.5f * Mathf.Sin(t * 6.1f + 2.2f) * Mathf.Sin(t * 2.7f + 0.6f);
		DrawTextureRect(WORLD_LIGHT, new Rect2(150, 80, 340, 210), true, new Color(1.0f, 0.62f, 0.28f, 0.10f + 0.14f * f1));
		DrawTextureRect(WORLD_LIGHT, new Rect2(1630, 120, 320, 190), true, new Color(1.0f, 0.60f, 0.26f, 0.08f + 0.12f * f2));
	}

	protected Rect2 _summon_reference_rect(Rect2 screen_rect)
	{
		return new Rect2(screen_rect.Position * SUMMON_REFERENCE_SCALE + SUMMON_REFERENCE_OFFSET,
			screen_rect.Size * SUMMON_REFERENCE_SCALE);
	}

	protected Rect2 _summon_preview_card_rect(int index)
	{
		var reference_rect = new Rect2(1174, 168, 132, 166);
		if (index == 1) reference_rect = new Rect2(1174, 399, 136, 181);
		return _summon_reference_rect(reference_rect);
	}

	protected Rect2 _summon_preview_name_rect(Rect2 card_rect)
	{
		return new Rect2(card_rect.Position.X + 28.0f, card_rect.End.Y - 47.0f, card_rect.Size.X - 56.0f, 20.0f);
	}

	protected Rect2 _summon_pull_rect(int count)
	{
		var reference_rect = count >= 10 ? SUMMON_PULL_TEN_REFERENCE_RECT : SUMMON_PULL_ONE_REFERENCE_RECT;
		return _summon_reference_rect(reference_rect);
	}

	protected void _draw_summon_header(GdDictionary selected)
	{
		var band = _summon_reference_rect(new Rect2(0, 0, 1600, 104));
		DrawRect(band, new Color("071219", 0.24f));
		DrawLine(new Vector2(band.Position.X, band.End.Y), new Vector2(band.End.X, band.End.Y), new Color("c3b17d", 0.18f), 1.0f);
		_text(SERIF_BOLD, "DECK OF DOOM", _summon_reference_rect(new Rect2(46, 28, 294, 30)), 31, new Color("f1e8d4"));
		_text(SANS, "THE ASHEN ROAD", _summon_reference_rect(new Rect2(49, 60, 230, 14)), 11, new Color("a9b9b4"));
		var selected_name = str(selected.GetValueOrDefault("name", "Verdant Sigil")).ToUpperInvariant();
		_text(SERIF_BOLD, $"SUMMON  /  {selected_name}", _summon_reference_rect(new Rect2(560, 31, 480, 28)), 19, new Color("eee6d7"), HorizontalAlignment.Center);
		var shown_coins = coin_shown < 0.0f ? game.coins : Mathf.RoundToInt(coin_shown);
		_draw_resource_capsule_group(shown_coins, _summon_reference_rect(new Rect2(1142, 24, 394, 55)), 19, 34.0f);
	}
}

// Chunk: D17
// Source lines 10,186–10,999 (814 lines)
public partial class Desktop : Hub
{
	protected void _draw_desktop_summon()
	{
		var selected = game.banner_by_id(summon_banner);
		var world_profile = _summon_world_profile(summon_banner);
		var background_path = str(world_profile.GetValueOrDefault("path", ""));
		Texture2D background = WORLD_WILDS;
		if (background_path != "")
			background = _lazy_texture(background_path, WORLD_WILDS);
		_draw_summon_backdrop(background);
		_draw_chamber_motes();
		_draw_summon_light_spill();

		_draw_summon_header(selected);
		for (var i = 0; i < GAME_STATE.SUMMON_BANNERS.Count; i++)
		{
			var banner = AsDictionary(GAME_STATE.SUMMON_BANNERS[i]);
			_draw_summon_banner_tab(banner, _summon_banner_rect(i));
		}
		_draw_summon_ritual();
		var previews = _summon_featured_preview_units(selected);
		if (previews.Count > 0)
			_draw_summon_preview_card(AsDictionary(previews[0]), _summon_preview_card_rect(0));
		if (previews.Count > 1)
			_draw_summon_preview_card(AsDictionary(previews[1]), _summon_preview_card_rect(1));
		_draw_summon_pity_dial(selected);

		var rate_labels = new List<string>();
		foreach (Variant section_value in _summon_pool_sections())
		{
			var section = AsDictionary(section_value);
			var weight = section.GetValueOrDefault("weight", 0).AsInt32();
			if (weight > 0)
				rate_labels.Add($"{str(section.GetValueOrDefault("rarity", "")).Substring(0, 3).ToUpperInvariant()} {weight}%");
		}
		_draw_button(SUMMON_POOL_OPEN_RECT, "VIEW DROP RATES & POOL", false);
		_text(SANS, string.Join("  ·  ", rate_labels), new Rect2(290, 889, 460, 18), SUMMON_POOL_SUMMARY_FONT_SIZE, MUTED);

		var ledger = "LAST RITES  ·  no pulls recorded yet";
		if (game.summon_history.Count > 0)
		{
			ledger = "LAST RITES";
			for (var i = 0; i < Mathf.Min(3, game.summon_history.Count); i++)
			{
				var hist = AsDictionary(game.summon_history[i]);
				var new_count = 0;
				foreach (Variant result_value in hist.GetValueOrDefault("results", new GdArray()).AsGodotArray())
				{
					var result = AsDictionary(result_value);
					if (!result.GetValueOrDefault("dupe", false).AsBool())
						new_count++;
				}
				ledger += $"  ·  {str(hist.GetValueOrDefault("banner", "rite")).ToUpperInvariant()} x{hist.GetValueOrDefault("count", 0).AsInt32()}  ·  {new_count} NEW";
			}
		}
		_text(SANS, ledger, new Rect2(1440, 889, 560, 28), 9, MUTED, HorizontalAlignment.Right);

		var idle = summon_phase == "idle" && !summon_pool_open;
		var pull_cost = selected.GetValueOrDefault("cost", 10).AsInt32();
		_draw_button(_summon_pull_rect(1), $"PULL x1  ·  {pull_cost} TOK", game.tokens >= pull_cost && idle);
		_draw_button(_summon_pull_rect(10), $"PULL x10  ·  {pull_cost * 10} TOK", game.tokens >= pull_cost * 10 && idle);
		if (summon_idle_keyboard_focus)
			DrawRect(_summon_idle_focus_rect(summon_idle_focus_index).Grow(4.0f), new Color(TEAL, 0.96f), false, 1.7f);
		if (summon_phase == "channel")
			_text(SANS, "THE CIRCLE ANSWERS...", new Rect2(750, 805, 600, 18), 12, TEAL, HorizontalAlignment.Center);
		if (notice != "")
			_text(SANS, notice, new Rect2(740, 911, 620, 18), 12, new Color("e6ad94"), HorizontalAlignment.Center);
		if (summon_phase == "idle" && !summon_pool_open)
			_text_fit(SANS, _summon_idle_keyboard_hint_copy(), SUMMON_IDLE_KEYBOARD_HINT_RECT,
				SUMMON_IDLE_KEYBOARD_HINT_FONT_SIZE, SUMMON_IDLE_KEYBOARD_HINT_FONT_SIZE,
				MUTED, HorizontalAlignment.Center);
		if (summon_pool_open)
		{
			DrawRect(new Rect2(130, 96, 1920, 862), new Color(0.005f, 0.012f, 0.02f, 0.76f));
			_draw_window_chrome(SUMMON_POOL_WINDOW, "LIVE DROP RATES & CARD POOL", SUMMON_POOL_CLOSE_RECT);
			_draw_escape_hint(SUMMON_POOL_WINDOW, SUMMON_POOL_CLOSE_RECT);
			_draw_summon_vault(selected);
			if (summon_pool_keyboard_focus)
				DrawRect(SUMMON_POOL_CLOSE_RECT.Grow(4.0f), new Color(TEAL, 0.96f), false, 1.5f);
			_text(SANS, "TAB / D-PAD FOCUS  ·  ENTER / A CLOSE  ·  ESC / B BACK",
				SUMMON_POOL_KEYBOARD_HINT_RECT, SUMMON_POOL_HINT_FONT_SIZE, MUTED, HorizontalAlignment.Center);
		}
		if (summon_phase == "reveal")
			_draw_summon_overlay();
		if (summon_flash > 0.0f)
		{
			var alpha = Mathf.Clamp(summon_flash / SUMMON_FLASH_TIME, 0.0f, 1.0f) * 0.55f;
			DrawRect(new Rect2(130, 0, 1920, 1080), new Color(1.0f, 0.93f, 0.75f, alpha));
		}
	}

	protected GdArray _summon_pool_sections()
	{
		var rates = AsDictionary(GAME_STATE.BANNER_RATES[summon_banner]);
		var sections = new GdArray();
		foreach (Variant rarity_value in GAME_STATE.RARITY_ORDER)
		{
			var rarity = str(rarity_value);
			var pool = new GdArray();
			foreach (Variant unit_value in game.all_units())
			{
				var unit = AsDictionary(unit_value);
				if (str(unit.GetValueOrDefault("rarity", "common")) == rarity)
					pool.Add(unit);
			}
			var weight = rates.GetValueOrDefault(rarity, 0).AsInt32();
			var each = 0.0f;
			if (pool.Count > 0)
				each = (float)weight / pool.Count;
			sections.Add(new GdDictionary
			{
				["rarity"] = rarity,
				["weight"] = weight,
				["pool"] = pool,
				["each"] = each,
			});
		}
		return sections;
	}

	protected string _summon_card_chance_text(float each)
	{
		if (each <= 0.0f)
			return "--";
		if (each < 1.0f)
			return $"{each:0.00}%";
		return $"{each:0.0}%";
	}

	protected Rect2 _summon_vault_rect(int i)
	{
		return new Rect2(200 + i * 358, 598, 348, 200);
	}

	protected void _draw_summon_vault(GdDictionary selected)
	{
		var tint = new Color(str(selected.GetValueOrDefault("tint", "a9b9c5")));
		_draw_ornate_panel(new Rect2(200, 566, 1780, 242));
		_draw_box(new Rect2(218, 596, 1744, 196), new Color("10171e", 0.70f), new Color(tint, 0.20f));
		foreach (var header_rect in new[] { SUMMON_POOL_ODDS_HEADER_RECT, SUMMON_POOL_HINT_HEADER_RECT })
		{
			DrawRect(header_rect, new Color("0d1a20", 0.99f));
			DrawRect(new Rect2(header_rect.Position.X, header_rect.End.Y - 1.0f,
					header_rect.Size.X, 1.0f), new Color(tint, 0.58f));
		}
		_text(SANS, $"PULL ODDS BY RARITY  ·  {str(selected.GetValueOrDefault("name", "")).ToUpperInvariant()}",
			new Rect2(SUMMON_POOL_ODDS_HEADER_RECT.Position + new Vector2(10, 3),
				SUMMON_POOL_ODDS_HEADER_RECT.Size - new Vector2(20, 6)), SUMMON_POOL_CHANCE_FONT_SIZE, tint);
		_text(SANS, "each card's chance sits under its portrait  ·  before pity",
			new Rect2(SUMMON_POOL_HINT_HEADER_RECT.Position + new Vector2(10, 3),
				SUMMON_POOL_HINT_HEADER_RECT.Size - new Vector2(20, 6)), SUMMON_POOL_HINT_FONT_SIZE,
			MUTED, HorizontalAlignment.Right);
		var sections = _summon_pool_sections();
		for (var i = 0; i < sections.Count; i++)
		{
			var sec = AsDictionary(sections[i]);
			var rarity = str(sec.GetValueOrDefault("rarity", ""));
			var glow = RARITY_COLORS.GetValueOrDefault(rarity, MUTED);
			var box = _summon_vault_rect(i);
			DrawRect(box, new Color("0d1a20", 0.95f));
			DrawRect(box, new Color(glow, 0.5f), false, 1.0f);
			_text(SERIF_BOLD, rarity.ToUpperInvariant(), new Rect2(box.Position.X + 10, box.Position.Y + 8, 200, 20), 14, glow);
			_text(SERIF_BOLD, $"{sec.GetValueOrDefault("weight", 0).AsInt32()}%",
				new Rect2(box.Position.X + 210, box.Position.Y + 6, 128, 24), 18, glow, HorizontalAlignment.Right);
			var pool = sec.GetValueOrDefault("pool", new GdArray()).AsGodotArray();
			_text(SANS, $"{pool.Count} IN POOL",
				new Rect2(box.Position.X + 10, box.Position.Y + 30, 328, 14), SUMMON_POOL_COUNT_FONT_SIZE, MUTED, HorizontalAlignment.Right);
			var shown = Mathf.Min(4, pool.Count);
			for (var j = 0; j < shown; j++)
			{
				var cell = new Rect2(box.Position.X + 12 + j * 66, box.Position.Y + 50, 60, 86);
				var unit = AsDictionary(pool[j]);
				var frame_key = "unit-" + rarity;
				var face = _card_frame_aperture(cell, frame_key);
				DrawRect(cell, new Color("122128"));
				DrawRect(face, new Color("17282d"));
				_draw_art_cover(_unit_portrait(str(unit.GetValueOrDefault("id", ""))), face);
				DrawTextureRect(CARD_FRAMES.GetValueOrDefault(frame_key, UNIT_FRAME), cell, false);
				_draw_frame_beam(cell, glow, _rarity_tier(rarity));
				_text(SANS, _summon_card_chance_text(sec.GetValueOrDefault("each", 0.0f).AsSingle()),
					new Rect2(cell.Position.X - 4, cell.Position.Y + 90, 68, 14), SUMMON_POOL_CHANCE_FONT_SIZE, glow, HorizontalAlignment.Center);
			}
			if (pool.Count > shown)
			{
				var more = new Rect2(box.Position.X + 12 + shown * 66, box.Position.Y + 50, 60, 86);
				DrawRect(more, new Color("16272d"));
				DrawRect(more, new Color(glow, 0.35f), false, 1.0f);
				_text(SANS, $"+{pool.Count - shown}",
					new Rect2(more.Position.X, more.Position.Y + 34, more.Size.X, 18), 13, glow, HorizontalAlignment.Center);
			}
		}
	}

	protected GdArray _reveal_sequence()
	{
		var results = summon_receipt.GetValueOrDefault("results", new GdArray()).AsGodotArray();
		var order = Enumerable.Range(0, results.Count).ToList();
		order.Sort((a, b) =>
		{
			var result_a = AsDictionary(results[a]);
			var result_b = AsDictionary(results[b]);
			var unit_a = AsDictionary(game.unit_by_id(str(result_a.GetValueOrDefault("id", ""))));
			var unit_b = AsDictionary(game.unit_by_id(str(result_b.GetValueOrDefault("id", ""))));
			var rarity_a = str(unit_a.GetValueOrDefault("rarity", "common"));
			var rarity_b = str(unit_b.GetValueOrDefault("rarity", "common"));
			var rank_a = GAME_STATE.RARITY_ORDER.IndexOf(rarity_a);
			var rank_b = GAME_STATE.RARITY_ORDER.IndexOf(rarity_b);
			if (rank_a == rank_b)
				return a.CompareTo(b);
			return rank_a.CompareTo(rank_b);
		});
		var sequence = new GdArray();
		foreach (var index in order)
			sequence.Add(index);
		return sequence;
	}

	protected GdArray _summon_reveal_rows(GdArray sequence)
	{
		var results = summon_receipt.GetValueOrDefault("results", new GdArray()).AsGodotArray();
		var rows = new GdArray();
		foreach (Variant rarity_value in GAME_STATE.RARITY_ORDER)
		{
			var rarity = str(rarity_value);
			var members = new GdArray();
			foreach (Variant index_value in sequence)
			{
				var index = index_value.AsInt32();
				var result = AsDictionary(results[index]);
				var unit = AsDictionary(game.unit_by_id(str(result.GetValueOrDefault("id", ""))));
				if (str(unit.GetValueOrDefault("rarity", "common")) == rarity)
					members.Add(index);
			}
			if (members.Count > 0)
				rows.Add(new GdDictionary { ["rarity"] = rarity, ["members"] = members });
		}
		return rows;
	}

	protected void _draw_summon_rarity_vfx(string rarity, Vector2 center, float age, float seed)
	{
		if (game.reduced_motion || age >= 1.2f)
			return;
		var flare = FX_FLARE.GetValueOrDefault(rarity);
		switch (rarity)
		{
			case "common":
				if (age < 0.3f)
				{
					for (var k = 0; k < 3; k++)
					{
						var angle = Mathf.Tau * (k / 3.0f + seed * 0.37f);
					var point = center + new Vector2(Mathf.Cos(angle), Mathf.Sin(angle)) * (30.0f + age * 140.0f);
					DrawCircle(point, 4.0f, new Color(1, 1, 1, 0.8f * (1.0f - age / 0.3f)));
					}
				}
				break;
			case "uncommon":
				if (flare != null)
				{
					var size = 170.0f + age * 160.0f;
					DrawTextureRect(flare, new Rect2(center.X - size * 0.5f, center.Y - size * 0.5f, size, size), false,
						new Color(1, 1, 1, 0.85f * (1.0f - age / 0.9f)));
				}
				break;
			case "rare":
				if (age < 0.9f)
					DrawTextureRect(FX_BEAM, new Rect2(center.X - 46.0f, center.Y - 208.0f, 92.0f, 260.0f), true,
						new Color(RARITY_COLORS["rare"], 0.8f * (1.0f - age / 0.9f)));
				if (flare != null)
				{
					var size = 200.0f + age * 180.0f;
					DrawTextureRect(flare, new Rect2(center.X - size * 0.5f, center.Y - size * 0.5f, size, size), false,
						new Color(1, 1, 1, 0.9f * (1.0f - age / 0.9f)));
				}
				break;
			case "epic":
				if (age < 0.7f)
				{
					var burst = 150.0f + age * 460.0f;
					DrawTextureRect(FX_SHOCKWAVE, new Rect2(center.X - burst * 0.5f, center.Y - burst * 0.5f, burst, burst), false,
						new Color(RARITY_COLORS["epic"], 0.8f * (1.0f - age / 0.7f)));
				}
				if (flare != null)
				{
					var size = 240.0f + age * 220.0f;
					DrawTextureRect(flare, new Rect2(center.X - size * 0.5f, center.Y - size * 0.5f, size, size), false,
						new Color(1, 1, 1, 0.95f * (1.0f - age / 1.0f)));
				}
				break;
			case "legendary":
			{
				var veil = 0.30f * (1.0f - Mathf.Clamp(age / 1.2f, 0.0f, 1.0f));
				DrawRect(new Rect2(130, 0, 1920, 1080), new Color(1.0f, 0.85f, 0.5f, veil));
				if (age < 1.1f)
				{
					DrawTextureRect(WORLD_LIGHT, new Rect2(center.X - 420.0f, center.Y - 320.0f, 840.0f, 640.0f), true,
						new Color(1.0f, 0.88f, 0.6f, 0.75f * (1.0f - age / 1.1f)));
					DrawTextureRect(FX_BEAM, new Rect2(center.X - 70.0f, center.Y - 300.0f, 140.0f, 380.0f), true,
						new Color(RARITY_COLORS["legendary"], 0.9f * (1.0f - age / 1.1f)));
					var burst = 220.0f + age * 640.0f;
					DrawTextureRect(FX_SHOCKWAVE, new Rect2(center.X - burst * 0.5f, center.Y - burst * 0.5f, burst, burst), false,
						new Color(1.0f, 0.9f, 0.6f, 0.85f * (1.0f - age / 1.1f)));
				}
				if (flare != null)
				{
					var size = 320.0f + age * 300.0f;
					DrawTextureRect(flare, new Rect2(center.X - size * 0.5f, center.Y - size * 0.5f, size, size), false,
						new Color(1, 1, 1, Mathf.Clamp(1.1f - age * 0.7f, 0.0f, 1.0f)));
				}
				break;
			}
		}
	}

	protected void _draw_summon_banner_tab(GdDictionary banner, Rect2 rect)
	{
		var bid = str(banner.GetValueOrDefault("id", "verdant"));
		var tint = new Color(str(banner.GetValueOrDefault("tint", "a9b9c5")));
		var chosen = summon_banner == bid;
		var hovered = _hovered(rect);
		var pity_now = game.banner_pity.GetValueOrDefault(bid, 0).AsInt32();
		var pity_cap = banner.GetValueOrDefault("pity", 20).AsInt32();
		DrawRect(rect, new Color("0d1a20", 0.96f));
		_nine_slice(chosen ? TEX_GILT : TEX_PANEL, rect, 18.0f, new Color(1, 1, 1, chosen ? 0.9f : 0.72f));
		if (chosen || hovered)
			DrawRect(rect.Grow(-7.0f), new Color(tint, chosen ? 0.06f : 0.035f));
		if ((chosen || hovered) && TEX_GLOW_TEAL != null)
			DrawTextureRect(TEX_GLOW_TEAL, rect.Grow(12.0f), false, new Color(tint, chosen ? 0.16f : 0.10f));
		DrawRect(rect, new Color(tint, chosen ? 0.92f : (hovered ? 0.7f : 0.32f)), false, chosen ? 2.0f : 1.0f);
		var emblem = new Vector2(rect.Position.X + 48.0f, rect.GetCenter().Y);
		DrawCircle(emblem, 34.0f, new Color(tint, chosen ? 0.16f : 0.09f));
		DrawArc(emblem, 32.0f, 0.0f, Mathf.Tau, 48, new Color(tint, 0.8f), 2.0f, true);
		DrawArc(emblem, 25.0f, Mathf.Pi * 0.15f, Mathf.Pi * 1.85f, 48, new Color(GOLD, 0.55f), 1.2f, true);
		var sigil = SUMMON_SIGILS.GetValueOrDefault(bid, SUMMON_SIGILS["verdant"]);
		DrawTextureRect(sigil, new Rect2(emblem - Vector2.One * 25.0f, Vector2.One * 50.0f), false,
			new Color(1, 1, 1, chosen || hovered ? 1.0f : 0.8f));
		var text_x = rect.Position.X + 94.0f;
		_text(SERIF_BOLD, str(banner.GetValueOrDefault("name", "")), new Rect2(text_x, rect.Position.Y + 9.0f, 294.0f, 20.0f),
			15, chosen ? tint : INK);
		_text(SANS, $"FEATURED {str(banner.GetValueOrDefault("featured", "")).ToUpperInvariant()}  ·  GUARANTEED {str(banner.GetValueOrDefault("guarantee", "")).ToUpperInvariant()}",
			new Rect2(text_x, rect.Position.Y + 32.0f, 294.0f, 14.0f), 9, MUTED);
		_text(SANS, $"PITY {pity_now} / {pity_cap}", new Rect2(text_x, rect.Position.Y + 52.0f, 140.0f, 14.0f),
			9, chosen ? tint : MUTED);
		_text(SANS, $"{banner.GetValueOrDefault("cost", 10).AsInt32()} TOK / PULL",
			new Rect2(text_x + 142.0f, rect.Position.Y + 52.0f, 152.0f, 14.0f), 9, GOLD, HorizontalAlignment.Right);
		var pity_bar = new Rect2(text_x, rect.Position.Y + 73.0f, 294.0f, 5.0f);
		DrawRect(pity_bar, new Color(0.015f, 0.025f, 0.035f, 0.9f));
		var ratio = Mathf.Clamp((float)pity_now / Mathf.Max(1, pity_cap), 0.0f, 1.0f);
		if (ratio > 0.0f)
			DrawRect(new Rect2(pity_bar.Position, new Vector2(pity_bar.Size.X * ratio, pity_bar.Size.Y)), tint);
		DrawRect(pity_bar, new Color(tint, 0.45f), false, 1.0f);
	}

	protected GdArray _summon_featured_preview_units(GdDictionary selected)
	{
		var featured_rank = GAME_STATE.RARITY_ORDER.IndexOf(str(selected.GetValueOrDefault("featured", "common")));
		featured_rank = Mathf.Max(0, featured_rank);
		var roster = game.all_units();
		var previews = new GdArray();
		for (var rank = featured_rank; rank < GAME_STATE.RARITY_ORDER.Count; rank++)
		{
			var rarity = str(GAME_STATE.RARITY_ORDER[rank]);
			foreach (Variant unit_value in roster)
			{
				var unit = AsDictionary(unit_value);
				if (str(unit.GetValueOrDefault("rarity", "common")) != rarity)
					continue;
				previews.Add(unit);
				if (previews.Count >= 2)
					return previews;
			}
		}
		return previews;
	}

	protected void _draw_summon_preview_card(GdDictionary unit, Rect2 rect)
	{
		var rarity = str(unit.GetValueOrDefault("rarity", "common"));
		var glow = RARITY_COLORS.GetValueOrDefault(rarity, RARITY_COLORS["common"]);
		var frame_key = "unit-" + rarity;
		var frame = CARD_FRAMES.GetValueOrDefault(frame_key, UNIT_FRAME);
		if (TEX_GLOW_TEAL != null)
			DrawTextureRect(TEX_GLOW_TEAL, rect.Grow(14.0f), false, new Color(glow, 0.14f));
		DrawRect(rect, new Color("0b161c", 0.97f));
		var aperture = _card_frame_aperture(rect, frame_key, rect.Size.Y * 0.70f);
		DrawRect(aperture, new Color("17282d"));
		_draw_art_cover(_unit_portrait(str(unit.GetValueOrDefault("id", ""))), aperture);
		var caption = new Rect2(rect.Position.X + 5.0f,
			rect.Position.Y + rect.Size.Y * 0.69f, rect.Size.X - 10.0f,
			rect.Size.Y * 0.27f);
		DrawRect(caption, new Color("07141b", 0.90f));
		_text_fit(SERIF_BOLD, str(unit.GetValueOrDefault("name", "")),
			_summon_preview_name_rect(rect), 13, 9, INK, HorizontalAlignment.Center);
		var modified = game.modified_card(unit);
		_text(SANS, $"{rarity.ToUpperInvariant()}  ·  {modified.GetValueOrDefault("strength", 0).AsInt32()} STR",
			new Rect2(rect.Position.X + 7.0f, rect.End.Y - 27.0f, rect.Size.X - 14.0f, 14.0f),
			9, glow, HorizontalAlignment.Center);
		DrawTextureRect(frame, rect, false);
		_draw_frame_beam(rect, glow, _rarity_tier(rarity));
	}

	protected void _draw_summon_pity_dial(GdDictionary selected)
	{
		var center = new Vector2(1050.0f, 754.0f);
		var radius = 78.0f;
		var tint = new Color(str(selected.GetValueOrDefault("tint", "78ce9b")));
		var pity_now = game.banner_pity.GetValueOrDefault(summon_banner, 0).AsInt32();
		var pity_cap = selected.GetValueOrDefault("pity", 20).AsInt32();
		var ratio = Mathf.Clamp((float)pity_now / Mathf.Max(1, pity_cap), 0.0f, 1.0f);
		DrawCircle(center, radius, new Color("09141b", 0.94f));
		DrawCircle(center, radius - 8.0f, new Color("15242b", 0.98f));
		DrawArc(center, radius - 4.0f, 0.0f, Mathf.Tau, 80, new Color(GOLD, 0.48f), 2.0f, true);
		if (ratio > 0.0f)
			DrawArc(center, radius - 4.0f, -Mathf.Pi * 0.5f, -Mathf.Pi * 0.5f + Mathf.Tau * ratio, 80, tint, 5.0f, true);
		for (var tick = 0; tick < 16; tick++)
		{
			var angle = Mathf.Tau * tick / 16.0f - Mathf.Pi * 0.5f;
			var inner = center + new Vector2(Mathf.Cos(angle), Mathf.Sin(angle)) * (radius - 15.0f);
			var outer = center + new Vector2(Mathf.Cos(angle), Mathf.Sin(angle)) * (radius - 10.0f);
			DrawLine(inner, outer, new Color(tint, (float)tick / 16.0f <= ratio ? 0.58f : 0.18f), 1.0f);
		}
		_text(SANS, "PITY GUARANTEE", new Rect2(center.X - 88.0f, center.Y - 38.0f, 176.0f, 14.0f),
			9, MUTED, HorizontalAlignment.Center);
		_text(SERIF_BOLD, $"{pity_now} / {pity_cap}", new Rect2(center.X - 84.0f, center.Y - 20.0f, 168.0f, 28.0f),
			21, tint, HorizontalAlignment.Center);
		_text(SANS, $"GUARANTEED {str(selected.GetValueOrDefault("guarantee", "rare")).ToUpperInvariant()}",
			new Rect2(center.X - 92.0f, center.Y + 9.0f, 184.0f, 12.0f), 8, INK, HorizontalAlignment.Center);
		_text(SANS, $"{Mathf.Max(0, pity_cap - pity_now)} PULLS REMAIN",
			new Rect2(center.X - 92.0f, center.Y + 23.0f, 184.0f, 12.0f), 8, MUTED, HorizontalAlignment.Center);
	}

	protected Rect2 _summon_banner_rect(int i)
	{
		return _summon_reference_rect(new Rect2(156.0f, 147.0f + i * 104.0f, 344.0f, 83.0f));
	}

	protected int _summon_idle_focus_count()
	{
		return GAME_STATE.SUMMON_BANNERS.Count + 3;
	}

	protected Rect2 _summon_idle_focus_rect(int focus_index)
	{
		var banner_count = GAME_STATE.SUMMON_BANNERS.Count;
		if (focus_index >= 0 && focus_index < banner_count)
			return _summon_banner_rect(focus_index);
		switch (focus_index - banner_count)
		{
			case 0: return _summon_pull_rect(1);
			case 1: return _summon_pull_rect(10);
			case 2: return SUMMON_POOL_OPEN_RECT;
		}
		return new Rect2();
	}

	protected int _summon_selected_banner_index()
	{
		for (var index = 0; index < GAME_STATE.SUMMON_BANNERS.Count; index++)
			if (str(AsDictionary(GAME_STATE.SUMMON_BANNERS[index]).GetValueOrDefault("id", "")) == summon_banner)
				return index;
		return 0;
	}

	protected void _summon_idle_focus_begin()
	{
		shell_keyboard_focus = false;
		shell_focus_return_valid = false;
		summon_idle_keyboard_focus = true;
		summon_idle_focus_index = _summon_selected_banner_index();
	}

	protected void _summon_idle_focus_move(int direction)
	{
		var count = _summon_idle_focus_count();
		summon_idle_focus_index = (summon_idle_focus_index + direction % count + count) % count;
	}

	protected void _summon_idle_focus_activate()
	{
		var banner_count = GAME_STATE.SUMMON_BANNERS.Count;
		if (summon_idle_focus_index < banner_count)
			_desktop_summon_click(_summon_banner_rect(summon_idle_focus_index).GetCenter(), true);
		else if (summon_idle_focus_index == banner_count)
			_desktop_summon_click(_summon_pull_rect(1).GetCenter(), true);
		else if (summon_idle_focus_index == banner_count + 1)
			_desktop_summon_click(_summon_pull_rect(10).GetCenter(), true);
		else
			_desktop_summon_click(SUMMON_POOL_OPEN_RECT.GetCenter(), true);
		if (summon_pool_open || summon_phase != "idle")
			summon_idle_keyboard_focus = false;
	}

	protected string _summon_idle_keyboard_hint_copy()
	{
		if (summon_idle_keyboard_focus)
			return "D-PAD / ARROWS / TAB MOVE  ·  A / ENTER SELECT  ·  X / F EXIT";
		return "F / X: FOCUS RITE  ·  TAB / D-PAD TO NAVIGATE";
	}

	protected void _draw_summon_ritual()
	{
		if (summon_viewport == null || summon_world_background == null)
			return;
		DrawTextureRect(summon_viewport.GetTexture(), _summon_aperture_rect(), false);
	}

	protected void _draw_summon_backdrop(Texture2D texture)
	{
		var t = _ambience_time();
		var drift = new Vector2(Mathf.Sin(t * 0.11f) * 8.0f, Mathf.Cos(t * 0.07f) * 5.0f);
		var pan = bg_pan * 0.7f;
		if (game.reduced_motion)
			drift = Vector2.Zero;
		summon_world_backdrop_rect = new Rect2(
			SUMMON_WORLD_BACKDROP_BASE.Position + drift + new Vector2(pan, 0.0f),
			SUMMON_WORLD_BACKDROP_BASE.Size);
		_sync_summon_world_texture();
		DrawTextureRect(texture, summon_world_backdrop_rect, false);
		DrawRect(new Rect2(pan, -16.0f, 2050.0f, 1112.0f), new Color(0.015f, 0.025f, 0.035f, 0.49f));
		_draw_mist_bands(548.0f, 0.055f);
	}

	protected void _sync_summon_world_texture()
	{
		var background_path = str(_summon_world_profile(summon_banner).GetValueOrDefault("path", ""));
		var loaded_background = _async_texture_cache.GetValueOrDefault(background_path, default).AsGodotObject() as Texture2D;
		if (loaded_background == summon_world_background)
			return;
		summon_world_background = loaded_background;
		if (summon_portal_surface_material != null && loaded_background != null)
			summon_portal_surface_material.SetShaderParameter("world_texture", loaded_background);
		if (summon_viewport != null && modal == "summon" && game.reduced_motion)
			_set_viewport_update(summon_viewport, true, false, true);
	}

	protected Vector2 _summon_world_source_to_page(Vector2 source_point)
	{
		var normalized = new Vector2(
			source_point.X / SUMMON_WORLD_SOURCE_SIZE.X,
			source_point.Y / SUMMON_WORLD_SOURCE_SIZE.Y);
		return summon_world_backdrop_rect.Position + normalized * summon_world_backdrop_rect.Size;
	}

	protected Vector2 _summon_world_size_to_page(Vector2 source_size)
	{
		return new Vector2(
			source_size.X * summon_world_backdrop_rect.Size.X / SUMMON_WORLD_SOURCE_SIZE.X,
			source_size.Y * summon_world_backdrop_rect.Size.Y / SUMMON_WORLD_SOURCE_SIZE.Y);
	}

	protected Rect2 _summon_aperture_rect()
	{
		var world_profile = _summon_world_profile(summon_banner);
		var source_center = world_profile.GetValueOrDefault("aperture_center", new Vector2(689.0f, 410.0f)).AsVector2();
		var source_size = world_profile.GetValueOrDefault("aperture_size", new Vector2(180.0f, 312.0f)).AsVector2();
		var page_size = _summon_world_size_to_page(source_size);
		var page_center = _summon_world_source_to_page(source_center);
		return new Rect2(page_center - page_size * 0.5f, page_size);
	}

	protected Vector2 _summon_portal_page_center()
	{
		return _summon_aperture_rect().GetCenter();
	}

	protected void _draw_summon_light_spill()
	{
		var world_profile = _summon_world_profile(summon_banner);
		var portal_profile = _summon_portal_profile();
		var accent = new Color(str(portal_profile.GetValueOrDefault("accent", "78ce9b")));
		var secondary = new Color(str(portal_profile.GetValueOrDefault("secondary", "66c9e8")));
		var t = _ambience_time();
		var pulse = 0.5f + 0.5f * Mathf.Sin(t * 1.14f + 0.7f);
		var aperture = _summon_aperture_rect();
		var portal_center = aperture.GetCenter();
		var reflection_center = _summon_world_source_to_page(
			world_profile.GetValueOrDefault("reflection_center", new Vector2(689.0f, 613.0f)).AsVector2());
		var reflection_size = _summon_world_size_to_page(
			world_profile.GetValueOrDefault("reflection_size", new Vector2(390.0f, 82.0f)).AsVector2());
		var halo_size = aperture.Size * 1.55f;
		DrawTextureRect(WORLD_LIGHT, new Rect2(portal_center - halo_size * 0.5f, halo_size), false,
			new Color(accent, 0.035f + pulse * 0.022f));
		var beam_top = portal_center.Y + aperture.Size.Y * 0.28f;
		var beam_height = Mathf.Max(32.0f, reflection_center.Y - beam_top);
		var beam_size = new Vector2(Mathf.Max(62.0f, aperture.Size.X * 0.34f), beam_height);
		var beam_center = new Vector2(portal_center.X + Mathf.Sin(t * 0.27f) * 9.0f, beam_top + beam_height * 0.5f);
		DrawTextureRect(LIGHT_SHAFT, new Rect2(beam_center - beam_size * 0.5f, beam_size), false,
			new Color(accent, 0.045f + pulse * 0.035f));
		var floor_center = reflection_center + new Vector2(Mathf.Sin(t * 0.32f) * 12.0f, 0.0f);
		DrawTextureRect(WORLD_LIGHT, new Rect2(floor_center - reflection_size * 0.5f, reflection_size), false,
			new Color(accent, 0.14f + pulse * 0.07f));
		for (var i = 0; i < 4; i++)
		{
			var phase = t * (0.42f + i * 0.035f) + i * 1.71f;
			var travel = reflection_size.X * 0.31f;
			var streak_center = floor_center + new Vector2(
				Mathf.Sin(phase) * travel,
				Mathf.Sin(phase * 0.73f + 0.6f) * reflection_size.Y * 0.19f);
			var streak_width = 42.0f + 34.0f * (0.5f + 0.5f * Mathf.Sin(phase * 1.2f));
			var streak_size = new Vector2(streak_width, Mathf.Max(7.0f, reflection_size.Y * 0.09f));
			DrawTextureRect(WORLD_LIGHT, new Rect2(streak_center - streak_size * 0.5f, streak_size), false,
				new Color(secondary, 0.10f + pulse * 0.09f));
		}
	}

	protected void _draw_chamber_motes()
	{
		var profile = _summon_portal_profile();
		var count = profile.GetValueOrDefault("ambient_count", 14).AsInt32();
		var motif = str(profile.GetValueOrDefault("motif", "leaf"));
		var tint = new Color(str(profile.GetValueOrDefault("accent", "78ce9b")));
		var secondary = new Color(str(profile.GetValueOrDefault("secondary", "66c9e8")));
		Texture2D texture = motif == "crystal" || motif == "prism" ? FX_SPARK : FX_RUNE_MOTE;
		var t = _ambience_time();
		var drift_speed = 16.0f + profile.GetValueOrDefault("mote_speed", 0.45f).AsSingle() * 12.0f;
		for (var i = 0; i < count; i++)
		{
			var seed = (float)i;
			var spread = 1700.0f / Mathf.Max(1, count);
			var x = 245.0f + seed * spread + Mathf.Sin(t * 0.34f + seed * 1.7f) * (22.0f + i % 3 * 5.0f);
			var y = 940.0f - Mathf.PosMod(t * drift_speed + seed * 97.0f, 880.0f);
			var alpha = 0.08f + 0.14f * (0.5f + 0.5f * Mathf.Sin(t * 1.25f + seed * 2.1f));
			if (game.reduced_motion)
			{
				x = 245.0f + seed * spread;
				y = 360.0f + i % 8 * 74.0f;
				alpha = 0.12f;
			}
			var mote_tint = i % 3 != 0 ? tint : secondary;
			if (summon_banner == "rainbow")
			{
				var spectrum = new[] { new Color("ff8178"), new Color("ffcc68"), new Color("8be6b1"), new Color("80cfff"), new Color("c79aff") };
				mote_tint = spectrum[i % spectrum.Length];
			}
			var mote_size = 10.0f + i % 3 * 3.0f;
			var mote_height = mote_size * (texture == FX_SPARK ? 1.25f : 1.55f);
			DrawTextureRect(texture, new Rect2(x, y, mote_size, mote_height), false, new Color(mote_tint, alpha));
		}
	}

	protected Rect2 _summon_reveal_action_rect()
	{
		var results = summon_receipt.GetValueOrDefault("results", new GdArray()).AsGodotArray();
		return summon_reveal_i < results.Count ? SUMMON_REVEAL_SKIP_RECT : SUMMON_REVEAL_CLOSE_RECT;
	}

	protected void _draw_summon_overlay()
	{
		DrawRect(new Rect2(130, 124, 1920, 818), new Color(0.005f, 0.01f, 0.015f, 0.73f));
		if (summon_shock_t < SUMMON_SHOCK_TIME)
		{
			var sp = summon_shock_t / SUMMON_SHOCK_TIME;
			var portal_center = _summon_portal_page_center();
			var ring = 260.0f + sp * 1500.0f;
			DrawTextureRect(FX_SHOCKWAVE, new Rect2(portal_center - Vector2.One * ring * 0.5f, Vector2.One * ring), false,
				new Color(1.0f, 0.94f, 0.78f, 0.85f * (1.0f - sp)));
			DrawTextureRect(WORLD_LIGHT, new Rect2(portal_center - new Vector2(420.0f, 320.0f), new Vector2(840.0f, 640.0f)), true,
				new Color(1.0f, 0.88f, 0.6f, 0.5f * (1.0f - sp)));
		}
		_text(SERIF_BOLD, "THE RITE IS COMMITTED", new Rect2(590, 150, 1000, 40), 26, GOLD, HorizontalAlignment.Center);
		_text_fit(SANS, _summon_reveal_caption(), new Rect2(590, 196, 1000, 22),
			12, 10, MUTED, HorizontalAlignment.Center);
		_text_fit(SANS, _summon_reveal_status(), SUMMON_REVEAL_STATUS_RECT,
			12, 10, new Color("a8d5c7"), HorizontalAlignment.Center);
		var results = summon_receipt.GetValueOrDefault("results", new GdArray()).AsGodotArray();
		var sequence = _reveal_sequence();
		var reveal_pos = new GdDictionary();
		for (var k = 0; k < sequence.Count; k++)
			reveal_pos[sequence[k].AsInt32()] = k;
		var rows = _summon_reveal_rows(sequence);
		var avail_top = 278.0f;
		var avail_h = 548.0f;
		var row_h = avail_h / Mathf.Max(1, rows.Count);
		var card_h = Mathf.Min(390.0f, row_h - 34.0f);
		var card_w = card_h * 0.724f;
		for (var r = 0; r < rows.Count; r++)
		{
			var row = AsDictionary(rows[r]);
			var rarity = str(row.GetValueOrDefault("rarity", ""));
			var members = row.GetValueOrDefault("members", new GdArray()).AsGodotArray();
			var glow = RARITY_COLORS.GetValueOrDefault(rarity, TEAL);
			var row_y = avail_top + r * row_h;
			var total_w = members.Count * card_w + Mathf.Max(0, members.Count - 1) * 10.0f;
			var start_x = 1070.0f - total_w * 0.5f;
			_text(SANS, $"{rarity.ToUpperInvariant()}  x{members.Count}",
				new Rect2(start_x, row_y, total_w, 16), 11, glow, HorizontalAlignment.Center);
			for (var m = 0; m < members.Count; m++)
			{
				var index = members[m].AsInt32();
				var slot = new Rect2(start_x + m * (card_w + 10.0f), row_y + 20.0f, card_w, card_h);
				var position = reveal_pos.GetValueOrDefault(index, 0).AsInt32();
				if (position >= summon_reveal_i)
				{
					DrawTextureRect(CARD_BACK, slot, false);
					continue;
				}
				var age = 99.0f;
				if (summon_arrivals.ContainsKey(index))
					age = summon_arrivals.GetValueOrDefault(index, 99.0f).AsSingle();
				var fly = Mathf.Clamp(age / SUMMON_FLY_TIME, 0.0f, 1.0f);
				var eased = 1.0f - Mathf.Pow(1.0f - fly, 3.0f);
				var center = _summon_portal_page_center().Lerp(slot.GetCenter(), eased);
				var card_scale = 0.35f + 0.65f * eased;
				var tilt = (1.0f - eased) * 0.7f;
				_draw_summon_rarity_vfx(rarity, center, age, index);
				var fit = Mathf.Min(slot.Size.X / 168.0f, slot.Size.Y / 232.0f);
				DrawSetTransform(PAGE_CENTER_OFFSET + center, tilt, Vector2.One * card_scale * fit);
				_draw_summon_result(new Rect2(-84.0f, -116.0f, 168.0f, 232.0f), AsDictionary(results[index]));
				DrawSetTransform(PAGE_CENTER_OFFSET);
			}
		}
		var results_complete = summon_reveal_i >= results.Count;
		if (results_complete)
			_draw_button(SUMMON_REVEAL_CLOSE_RECT, "CLOSE", true);
		else
			_draw_button(SUMMON_REVEAL_SKIP_RECT, "SKIP REVEAL", false);
		if (summon_results_keyboard_focus)
			DrawRect(_summon_reveal_action_rect().Grow(4.0f), new Color(TEAL, 0.96f), false, 1.5f);
		var results_keyboard_hint = results_complete ? "TAB / ENTER  ·  ESC CLOSES" : "TAB / ENTER  ·  ESC FAST-FORWARDS";
		_text(SANS, results_keyboard_hint, SUMMON_RESULTS_KEYBOARD_HINT_RECT,
			9, MUTED, HorizontalAlignment.Center);
	}

	protected void _draw_summon_result(Rect2 rect, GdDictionary entry)
	{
		var unit = AsDictionary(game.unit_by_id(str(entry.GetValueOrDefault("id", ""))));
		if (unit.Count == 0)
			return;
		var rarity = str(unit.GetValueOrDefault("rarity", "common"));
		var glow = RARITY_COLORS.GetValueOrDefault(rarity, RARITY_COLORS["common"]);
		for (var i = 3; i > 0; i--)
			DrawRect(rect.Grow(i * 2.0f), new Color(glow, 0.06f * i));
		DrawRect(rect, new Color("15262c"));
		var frame_key = "unit-" + rarity;
		var frame = CARD_FRAMES.GetValueOrDefault(frame_key, UNIT_FRAME);
		var portrait = _card_frame_aperture(rect, frame_key, 100.0f);
		DrawRect(portrait, new Color("17282d"));
		_draw_art_cover(_unit_portrait(str(entry.GetValueOrDefault("id", ""))), portrait);
		DrawTextureRect(frame, rect, false);
		_draw_frame_beam(rect, glow, _rarity_tier(rarity));
		_text(SERIF_BOLD, str(unit.GetValueOrDefault("name", "")), new Rect2(rect.Position.X + 6, rect.Position.Y + 148, 156, 20), 13, INK, HorizontalAlignment.Center);
		_text(SANS, rarity.ToUpperInvariant(), new Rect2(rect.Position.X + 6, rect.Position.Y + 172, 156, 16), 10, glow, HorizontalAlignment.Center);
		_text(SERIF_BOLD, str(unit.GetValueOrDefault("strength", 0)), new Rect2(rect.Position.X + 6, rect.Position.Y + 190, 156, 24), 17, GOLD, HorizontalAlignment.Center);
		var dupe = entry.GetValueOrDefault("dupe", false).AsBool();
		var tag = dupe ? $"DUPLICATE  +{GAME_STATE.SUMMON_DUPE_REFUND}" : "NEW UNIT";
		_text(SANS, tag, new Rect2(rect.Position.X + 6, rect.Position.Y + 214, 156, 14), 9, dupe ? MUTED : TEAL, HorizontalAlignment.Center);
	}

	protected void _desktop_summon_click(Vector2 pos, bool keyboard_activation = false)
	{
		if (summon_phase == "reveal")
		{
			if (!keyboard_activation)
				summon_results_keyboard_focus = false;
			var results = summon_receipt.GetValueOrDefault("results", new GdArray()).AsGodotArray();
			if (summon_reveal_i < results.Count)
			{
				if (SUMMON_REVEAL_SKIP_RECT.HasPoint(pos))
				{
					summon_reveal_i = results.Count;
					for (var i = 0; i < results.Count; i++)
						summon_arrivals[i] = 99.0f;
					if (keyboard_activation)
						summon_results_keyboard_focus = true;
				}
				return;
			}
			if (SUMMON_REVEAL_CLOSE_RECT.HasPoint(pos))
			{
				summon_phase = "idle";
				summon_results_keyboard_focus = false;
				summon_phase_t = 0.0f;
				summon_receipt = new GdDictionary();
				summon_reveal_i = 0;
				summon_arrivals = new GdDictionary();
				summon_shock_t = SUMMON_SHOCK_TIME;
				notice = "";
			}
			return;
		}
		if (summon_pool_open)
		{
			if (!keyboard_activation)
				summon_pool_keyboard_focus = false;
			if (SUMMON_POOL_CLOSE_RECT.HasPoint(pos) || !SUMMON_POOL_WINDOW.HasPoint(pos))
			{
				summon_pool_open = false;
				summon_pool_keyboard_focus = false;
			}
			return;
		}
		if (summon_phase != "idle")
			return;
		for (var i = 0; i < GAME_STATE.SUMMON_BANNERS.Count; i++)
		{
			if (!_summon_banner_rect(i).HasPoint(pos))
				continue;
			var chosen_banner = AsDictionary(GAME_STATE.SUMMON_BANNERS[i]);
			summon_banner = str(chosen_banner.GetValueOrDefault("id", ""));
			notice = "";
			_fx_page_ping(_summon_banner_rect(i).GetCenter(), new Color(str(chosen_banner.GetValueOrDefault("tint", ""))), 124.0f);
			return;
		}
		if (SUMMON_POOL_OPEN_RECT.HasPoint(pos))
		{
			summon_pool_open = true;
			summon_pool_keyboard_focus = false;
			return;
		}
		if (_summon_pull_rect(1).HasPoint(pos))
		{
			_start_summon(1);
			return;
		}
		if (_summon_pull_rect(10).HasPoint(pos))
			_start_summon(10);
	}

	protected Rect2 _shop_tab_rect(int i)
	{
		return new Rect2(338.0f, 354.0f + i * 72.0f, 154.0f, 54.0f);
	}

	protected void _draw_market_tab(Rect2 rect, string label, bool active)
	{
		var hovered = _hovered(rect);
		var fill = new Color("14222b");
		var border = new Color("71838a", 0.52f);
		var text_color = new Color("b9c6c9");
		if (active)
		{
			fill = new Color("36bfc1");
			border = new Color("8ce4df", 0.92f);
			text_color = new Color("071a20");
		}
		if (hovered)
		{
			fill = fill.Lightened(0.10f);
			border = new Color(TEAL, 0.95f);
			if (!active)
				text_color = new Color("ecf4ef");
		}
		_draw_modern_surface(rect, fill, border, 10, 1);
		if (active)
			DrawLine(new Vector2(rect.Position.X + 12, rect.Position.Y + 2),
				new Vector2(rect.End.X - 12, rect.Position.Y + 2), new Color(1.0f, 1.0f, 1.0f, 0.32f), 1.0f);
		_text_fit(SANS, label, new Rect2(rect.Position.X + 8, rect.Position.Y + 6,
			rect.Size.X - 16, rect.Size.Y - 12), 15, 10, text_color, HorizontalAlignment.Center);
	}

	protected Rect2 _market_slot_rect(int i)
	{
		return new Rect2(536.0f, 378.0f + i * 156.0f, 568.0f, 144.0f);
	}

	protected Rect2 _market_detail_buy_rect()
	{
		return new Rect2(MARKET_DETAIL_PANEL.Position + new Vector2(28.0f, 492.0f),
			new Vector2(MARKET_DETAIL_PANEL.Size.X - 56.0f, 50.0f));
	}

	protected int _market_selected_slot(GdArray sale)
	{
		if (sale.Count == 0)
			return -1;
		for (var index = 0; index < sale.Count; index++)
			if (str(AsDictionary(sale[index]).GetValueOrDefault("id", "")) == shop_selected_relic_id)
				return index;
		return 0;
	}

	protected void _market_select_page_first()
	{
		var sale = _shop_page_items();
		shop_selected_relic_id = sale.Count > 0 ? str(AsDictionary(sale[0]).GetValueOrDefault("id", "")) : "";
	}

	protected Rect2 _market_pack_rect(int i)
	{
		return new Rect2(536.0f + i * 425.0f, 368.0f, 400.0f, 320.0f);
	}

	protected Rect2 _market_store_rect()
	{
		return new Rect2(1386.0f, 368.0f, 484.0f, 320.0f);
	}

	protected string _market_offer_state(GdDictionary item)
	{
		if (game.artifacts_owned.Contains(str(item.GetValueOrDefault("id", ""))))
			return "owned";
		if (game.save_blocked)
			return "saving_disabled";
		if (game.coins < item.GetValueOrDefault("price", 0).AsInt32())
			return "need_coins";
		return "buy";
	}

	protected void _draw_market_balance()
	{
		var rect = MARKET_BALANCE_RECT;
		_draw_modern_surface(rect, new Color("0c1923", 0.94f), new Color("81949d", 0.48f), 18, 1);
		DrawTextureRect(ICONS["summon"], new Rect2(rect.Position + new Vector2(14, 10), new Vector2(20, 20)), false, new Color("8bdcdb"));
		_text_fit(SANS, $"{game.tokens} TOKENS",
			new Rect2(rect.Position.X + 42, rect.Position.Y + 8, 170, 24), 14, 10,
			new Color("bcebea"));
		DrawLine(new Vector2(rect.Position.X + 236, rect.Position.Y + 9),
			new Vector2(rect.Position.X + 236, rect.End.Y - 9), new Color("86959a", 0.46f), 1.0f);
		DrawTextureRect(ICONS["gold"], new Rect2(rect.Position + new Vector2(254, 10), new Vector2(20, 20)), false);
		_text_fit(SANS, $"{game.coins} COINS",
			new Rect2(rect.Position.X + 282, rect.Position.Y + 8, 180, 24), 14, 10,
			new Color("ead6aa"));
	}
}

// Chunk: D18
// Source lines 11,000–11,530 (531 lines)
public partial class Desktop : Hub
{
	protected void _draw_market_offer_action(Rect2 rect, string label, string state)
	{
		var fill = new Color("16232b");
		var border = new Color("667881", 0.62f);
		var label_color = new Color("c3ced0");
		switch (state)
		{
			case "buy":
				fill = new Color("123a3e");
				border = new Color(TEAL, 0.84f);
				label_color = new Color("ddf5ed");
				break;
			case "need_coins":
				fill = new Color("30271e");
				border = new Color("bf935b", 0.76f);
				label_color = new Color("e6c898");
				break;
			case "owned":
				fill = new Color("14291f");
				border = new Color("69b986", 0.62f);
				label_color = new Color("b2dfbb");
				break;
			case "saving_disabled":
				fill = new Color("171d22");
				border = new Color("667078", 0.48f);
				label_color = new Color("9aa5a8");
				break;
		}
		var hovered = _hovered(rect);
		var pressed = hovered && Input.IsMouseButtonPressed(MouseButton.Left);
		if (hovered)
		{
			fill = fill.Lightened(0.12f);
			border = state == "buy" ? new Color(TEAL, 0.92f) : border.Lightened(0.18f);
			label_color = new Color("f5f5ed");
		}
		if (pressed)
		{
			fill = fill.Darkened(0.12f);
			label_color = new Color("d7e1df");
		}
		var button_rect = rect;
		if (pressed)
			button_rect.Position += new Vector2(0.0f, 1.0f);
		var radius = (int)Mathf.Clamp(Mathf.Min(rect.Size.Y * 0.30f, rect.Size.X * 0.12f), 4.0f, 12.0f);
		_draw_modern_surface(button_rect, fill, border, radius, 1);
		if (state == "buy" && rect.Size.X > 80.0f && rect.Size.Y > 30.0f)
			DrawLine(new Vector2(button_rect.Position.X + radius, button_rect.Position.Y + 1.0f),
				new Vector2(button_rect.End.X - radius, button_rect.Position.Y + 1.0f),
				new Color(TEAL, hovered ? 0.5f : 0.28f), 1.0f);
		_draw_button_label(rect, label, label_color, 14, 9);
	}

	protected string _coin_shortfall_label(int amount)
	{
		var shortfall = Mathf.Max(0, amount);
		var coin_noun = shortfall == 1 ? "COIN" : "COINS";
		return $"NEED {shortfall} MORE {coin_noun}";
	}

	protected string _market_offer_label(string state)
	{
		switch (state)
		{
			case "saving_disabled": return "SAVING DISABLED";
			case "owned": return "OWNED";
			case "buy": return "BUY";
			default: return "NEED COINS";
		}
	}

	protected string _market_detail_offer_label(GdDictionary item, string state)
	{
		switch (state)
		{
			case "saving_disabled": return "SAVING DISABLED";
			case "owned": return "IN COLLECTION";
			case "buy": return $"BUY FOR {item.GetValueOrDefault("price", 0).AsInt32()} COINS";
			default: return _coin_shortfall_label(item.GetValueOrDefault("price", 0).AsInt32() - game.coins);
		}
	}

	protected string _market_pack_state(GdDictionary pack)
	{
		if (game.save_blocked)
			return "saving_disabled";
		return game.coins >= pack.GetValueOrDefault("price", 0).AsInt32() ? "buy" : "need_coins";
	}

	protected string _market_pack_label(GdDictionary pack, string state)
	{
		switch (state)
		{
			case "buy": return "BUY TOKENS";
			case "saving_disabled": return "SAVING DISABLED";
			default: return _coin_shortfall_label(pack.GetValueOrDefault("price", 0).AsInt32() - game.coins);
		}
	}

	protected string _store_daily_state()
	{
		if (game.save_blocked)
			return "saving_disabled";
		return game.can_claim_daily() ? "claim" : "claimed";
	}

	protected string _store_weekly_state()
	{
		if (game.save_blocked)
			return "saving_disabled";
		if (!game.can_claim_weekly())
			return "claimed";
		if (game.coins < GAME_STATE.WEEKLY_GRANT["price"].AsInt32())
			return "need_coins";
		if (!game.has_unowned_market_relic())
			return "all_relics_owned";
		return "buy";
	}

	protected string _store_weekly_label(string state)
	{
		switch (state)
		{
			case "saving_disabled": return "SAVING DISABLED";
			case "claimed": return "CLAIMED THIS WEEK";
			case "need_coins": return _coin_shortfall_label(GAME_STATE.WEEKLY_GRANT["price"].AsInt32() - game.coins);
			case "all_relics_owned": return "ALL RELICS OWNED";
			default: return $"BUY  ·  {GAME_STATE.WEEKLY_GRANT["price"].AsInt32()} COINS";
		}
	}

	protected string _store_supply_state(GdDictionary pack)
	{
		if (game.save_blocked)
			return "saving_disabled";
		return game.coins >= pack.GetValueOrDefault("price", 0).AsInt32() ? "buy" : "need_coins";
	}

	protected string _store_supply_label(GdDictionary pack, string state)
	{
		switch (state)
		{
			case "saving_disabled": return "SAVING DISABLED";
			case "need_coins": return _coin_shortfall_label(pack.GetValueOrDefault("price", 0).AsInt32() - game.coins);
			default: return "BUY";
		}
	}

	protected Rect2 _store_supply_row_rect(int i)
	{
		return new Rect2(STORE_SUPPLIES_RECT.Position + new Vector2(20, 54 + i * 76),
			new Vector2(STORE_SUPPLIES_RECT.Size.X - 40, 66));
	}

	protected Rect2 _store_supply_buy_rect(int i)
	{
		var row = _store_supply_row_rect(i);
		return new Rect2(row.Position + new Vector2(row.Size.X - 134, 12), new Vector2(118, 42));
	}

	protected Rect2 _market_pack_buy(int i)
	{
		var rect = _market_pack_rect(i);
		return new Rect2(rect.Position + new Vector2(24.0f, 256.0f), new Vector2(rect.Size.X - 48.0f, 48.0f));
	}

	protected void _draw_desktop_shop()
	{
		_draw_page_backdrop(_lazy_texture(MARKET_HALL_BG_PATH, WORLD_SETTLEMENT), false);
		_section_header("THE MARKET", "Relics and supplies", "Permanent relics, summon tokens, and the road Shop.");
		_draw_market_balance();
		_draw_modern_surface(MARKET_CONTENT_PANEL, new Color("07121a", 0.82f), new Color("82949b", 0.38f), 18, 1);
		_draw_modern_surface(MARKET_CATEGORY_PANEL, new Color("0b1720", 0.96f), new Color("758991", 0.44f), 14, 1);

		var tabs = new[] { "RELICS", "TOKEN PACKS" };
		for (var tab_index = 0; tab_index < tabs.Length; tab_index++)
		{
			var tab_active = (tab_index == 0 && shop_tab == "relics") || (tab_index == 1 && shop_tab == "tokens");
			_draw_market_tab(_shop_tab_rect(tab_index), tabs[tab_index], tab_active);
		}
		if (shop_tab == "tokens")
		{
			_text(SANS, "TOKEN EXCHANGE", new Rect2(338, 520, 154, 18), 10, new Color("8bd7d9"), HorizontalAlignment.Center);
			_text_wrap(SANS, "Choose a coin pack or visit the daily and weekly Shop.",
				new Rect2(338, 548, 154, 72), 10, MUTED, 4);
			_text(SANS, $"{game.tokens} TOKENS",
				new Rect2(338, 660, 154, 22), 12, new Color("bcebea"), HorizontalAlignment.Center);
			_draw_market_crates();
			if (notice != "")
				_text(SANS, notice, MARKET_TOKEN_NOTICE_RECT, 13, new Color("e6ad94"), HorizontalAlignment.Center);
			return;
		}

		var sale = _shop_page_items();
		var all_sale = _shop_sale_items();
		var owned_count = 0;
		foreach (Variant owned_check_value in all_sale)
			if (game.artifacts_owned.Contains(str(AsDictionary(owned_check_value).GetValueOrDefault("id", ""))))
				owned_count++;
		var selected_slot = _market_selected_slot(sale);
		if (selected_slot >= 0)
			shop_selected_relic_id = str(AsDictionary(sale[selected_slot]).GetValueOrDefault("id", ""));
		var page_total = Mathf.Max(1, Mathf.CeilToInt((float)all_sale.Count / MARKET_PAGE_SIZE));
		var rarity_counts = AsDictionary(_shop_rarity_counts(all_sale));

		_draw_modern_surface(MARKET_CATALOG_PANEL, new Color("0a151e", 0.91f), new Color("6e828a", 0.34f), 14, 1);
		_draw_panel_heading(MARKET_CATALOG_PANEL, MARKET_CATALOG_TITLE, 17, HorizontalAlignment.Left, 16.0f, 8.0f, 36.0f);
		_text_fit(SANS, $"{all_sale.Count} FOR SALE  ·  {owned_count} OWNED",
			new Rect2(MARKET_CATALOG_PANEL.Position.X + 250.0f, MARKET_CATALOG_PANEL.Position.Y + 13.0f,
				MARKET_CATALOG_PANEL.Size.X - 270.0f, 20.0f), 11, 9, MUTED, HorizontalAlignment.Right);

		_text(SANS, MARKET_STOCK_TITLE, new Rect2(338, 520, 154, 18), 10, new Color("8bd7d9"), HorizontalAlignment.Center);
		_text_fit(SERIF_BOLD, $"{owned_count} / {all_sale.Count} OWNED",
			new Rect2(334, 546, 162, 24), 13, 10, GOLD, HorizontalAlignment.Center);
		DrawLine(new Vector2(338, 578), new Vector2(492, 578), new Color("92a5ab", 0.28f), 1.0f);
		for (var rarity_index = 0; rarity_index < GAME_STATE.RARITY_ORDER.Count; rarity_index++)
		{
			var rarity = str(GAME_STATE.RARITY_ORDER[rarity_index]);
			var rarity_color = RARITY_COLORS.GetValueOrDefault(rarity, GOLD);
			var rarity_row = new Rect2(338, 592 + rarity_index * 34.0f, 154, 24);
			_draw_modern_surface(rarity_row, new Color("101d25", 0.74f), new Color(rarity_color, 0.18f), 7, 1);
			_text_fit(SANS, rarity.ToUpperInvariant(),
				new Rect2(rarity_row.Position.X + 8.0f, rarity_row.Position.Y + 3.0f, 104.0f, 18.0f), 9, 8, rarity_color);
			_text(SERIF_BOLD, str(rarity_counts.GetValueOrDefault(rarity, 0)),
				new Rect2(rarity_row.End.X - 34.0f, rarity_row.Position.Y + 3.0f, 26.0f, 18.0f), 11, INK, HorizontalAlignment.Right);
		}
		_text_wrap(SANS, "Starter relics begin in your inventory; only priced offers appear here.",
			new Rect2(338, 786, 154, 62), 10, MUTED, 3);

		for (var slot = 0; slot < sale.Count; slot++)
		{
			var item = AsDictionary(sale[slot]);
			var item_id = str(item.GetValueOrDefault("id", ""));
			var rarity = str(item.GetValueOrDefault("rarity", "common"));
			var rarity_color = RARITY_COLORS.GetValueOrDefault(rarity, GOLD);
			var owned = game.artifacts_owned.Contains(item_id);
			var offer_state = _market_offer_state(item);
			var rect = _market_slot_rect(slot);
			var selected = slot == selected_slot;
			var hovered = _hovered(rect);
			var card_border = selected ? new Color(TEAL, 0.88f) : new Color(rarity_color, hovered ? 0.56f : 0.34f);
			var card_fill = selected ? new Color("11242c", 0.98f) : (!owned ? new Color("0b171d", 0.96f) : new Color("0c1918", 0.94f));
			_draw_modern_surface(rect, card_fill, card_border, 12, 1);
			if (selected)
				DrawRect(new Rect2(rect.Position.X + 1.0f, rect.Position.Y + 14.0f, 3.0f, rect.Size.Y - 28.0f), new Color(TEAL, 0.92f));
			var icon_rect = new Rect2(rect.Position + new Vector2(12.0f, 22.0f), new Vector2(100.0f, 100.0f));
			_draw_modern_surface(icon_rect, new Color("071119", 0.86f), new Color(rarity_color, 0.40f), 9, 1);
			if (TEX_GLOW_GOLD != null)
				DrawTextureRect(TEX_GLOW_GOLD, icon_rect.Grow(6.0f), false, new Color(rarity_color, 0.10f));
			var showcase = slot < shop_showcases.Count ? AsDictionary(shop_showcases[slot]) : new GdDictionary();
			var showcase_view = showcase.GetValueOrDefault("view", default).AsGodotObject() as SubViewport;
			if (showcase_view != null)
				DrawTextureRect(showcase_view.GetTexture(), icon_rect, false);
			else
				DrawTextureRect(_relic_icon(item_id, ICONS["shop"]), icon_rect, false);
			var info_x = rect.Position.X + 126.0f;
			var info_width = rect.Size.X - 258.0f;
			_text_fit(SANS, rarity.ToUpperInvariant(),
				new Rect2(info_x, rect.Position.Y + 13.0f, 150.0f, 17.0f), 10, 8, rarity_color);
			_text_fit(SANS, str(item.GetValueOrDefault("set", "")).Replace("_", " ").ToUpperInvariant(),
				new Rect2(info_x + 152.0f, rect.Position.Y + 13.0f, info_width - 152.0f, 17.0f), 9, 8, MUTED, HorizontalAlignment.Right);
			_text_fit(SERIF_BOLD, str(item.GetValueOrDefault("name", "Unknown")),
				new Rect2(info_x, rect.Position.Y + 37.0f, info_width, 27.0f), 18, 13, INK);
			var bonus = "";
			if (item.GetValueOrDefault("flat", 0).AsInt32() > 0)
				bonus = $"+{item.GetValueOrDefault("flat", 0).AsInt32()} STRENGTH";
			else if (item.GetValueOrDefault("percent", 0).AsInt32() > 0)
				bonus = $"+{item.GetValueOrDefault("percent", 0).AsInt32()}% BASE STRENGTH";
			else
				bonus = game.artifact_effect_label(item);
			_text_fit(SANS, bonus, new Rect2(info_x, rect.Position.Y + 68.0f, info_width, 19.0f), 12, 9, TEAL);
			_text_fit(SANS, "ABILITY  ·  " + str(item.GetValueOrDefault("ability", "")),
				new Rect2(info_x, rect.Position.Y + 91.0f, info_width, 18.0f), 10, 8, MUTED);
			if (owned)
				_text_fit(SANS, "IN COLLECTION", new Rect2(info_x, rect.Position.Y + 119.0f, 178.0f, 16.0f), 10, 8, new Color("9ed7aa"));
			else
			{
				var state_label = offer_state == "buy" ? "READY TO BUY" :
					(offer_state == "need_coins" ? _coin_shortfall_label(item.GetValueOrDefault("price", 0).AsInt32() - game.coins) : "SAVING DISABLED");
				_text_fit(SANS, state_label, new Rect2(info_x, rect.Position.Y + 119.0f, 206.0f, 16.0f),
					9, 8, offer_state == "buy" ? new Color("9dd7b2") : new Color("d3b37d"));
			}
			var price_x = rect.End.X - 119.0f;
			DrawTextureRect(ICONS["gold"], new Rect2(price_x, rect.Position.Y + 38.0f, 22.0f, 22.0f), false);
			_text_fit(SERIF_BOLD, str(item.GetValueOrDefault("price", 0).AsInt32()),
				new Rect2(price_x + 27.0f, rect.Position.Y + 36.0f, 84.0f, 25.0f), 16, 11, GOLD);
			_text(SANS, "COINS", new Rect2(price_x + 27.0f, rect.Position.Y + 60.0f, 84.0f, 15.0f), 8, MUTED);
			_text(SANS, "VIEW DETAILS  ›", new Rect2(price_x - 25.0f, rect.Position.Y + 99.0f, 136.0f, 18.0f),
				9, selected ? new Color("8bd7d9") : MUTED, HorizontalAlignment.Right);

			if (shop_fx_index == slot)
			{
				var fx_progress = Mathf.Clamp((float)(shop_fx_t / 0.9), 0.0f, 1.0f);
				var center = rect.GetCenter();
				var shock = 120.0f + fx_progress * 420.0f;
				DrawTextureRect(FX_SHOCKWAVE, new Rect2(center - Vector2.One * shock * 0.5f, Vector2.One * shock), false,
					new Color(1, 0.92f, 0.7f, 0.85f * (1.0f - fx_progress)));
				for (var coin_i = 0; coin_i < 3; coin_i++)
				{
					var rise = Mathf.Clamp((fx_progress - coin_i * 0.12f) / 0.6f, 0.0f, 1.0f);
					if (rise <= 0.0f || rise >= 1.0f)
						continue;
					var coin_x = rect.Position.X + 96.0f + coin_i * 80.0f;
					var coin_y = rect.Position.Y + 116.0f - rise * 150.0f;
					DrawTextureRect(FX_COINS, new Rect2(coin_x, coin_y, 56, 56), false, new Color(1, 1, 1, 1.0f - rise * 0.85f));
				}
				DrawRect(rect, new Color(1, 0.95f, 0.8f, 0.3f * (1.0f - fx_progress)));
			}
		}

		if (selected_slot >= 0)
		{
			var selected_item = AsDictionary(sale[selected_slot]);
			var selected_id = str(selected_item.GetValueOrDefault("id", ""));
			var selected_rarity = str(selected_item.GetValueOrDefault("rarity", "common"));
			var selected_color = RARITY_COLORS.GetValueOrDefault(selected_rarity, GOLD);
			var offer_state = _market_offer_state(selected_item);
			_draw_modern_surface(MARKET_DETAIL_PANEL, new Color("0b1720", 0.98f), new Color(selected_color, 0.54f), 16, 1);
			_draw_frame_beam(MARKET_DETAIL_PANEL, selected_color, _rarity_tier(selected_rarity));
			_draw_panel_heading(MARKET_DETAIL_PANEL, "SELECTED RELIC", 18, HorizontalAlignment.Left, 20.0f, 10.0f, 38.0f);
			var art_rect = new Rect2(MARKET_DETAIL_PANEL.Position + new Vector2(26.0f, 68.0f), new Vector2(214.0f, 226.0f));
			_draw_modern_surface(art_rect, new Color("071119", 0.94f), new Color(selected_color, 0.40f), 11, 1);
			var selected_showcase = selected_slot < shop_showcases.Count ? AsDictionary(shop_showcases[selected_slot]) : new GdDictionary();
			var selected_view = selected_showcase.GetValueOrDefault("view", default).AsGodotObject() as SubViewport;
			if (selected_view != null)
				DrawTextureRect(selected_view.GetTexture(), art_rect, false);
			else
				DrawTextureRect(_relic_icon(selected_id, ICONS["shop"]), art_rect, false);
			var details_x = MARKET_DETAIL_PANEL.Position.X + 264.0f;
			var details_width = MARKET_DETAIL_PANEL.Size.X - 292.0f;
			_text_fit(SANS, selected_rarity.ToUpperInvariant() + "  ·  " + str(selected_item.GetValueOrDefault("set", "")).Replace("_", " ").ToUpperInvariant(),
				new Rect2(details_x, MARKET_DETAIL_PANEL.Position.Y + 70.0f, details_width, 18.0f), 10, 8, selected_color);
			_text_wrap(SERIF_BOLD, str(selected_item.GetValueOrDefault("name", "Unknown")),
				new Rect2(details_x, MARKET_DETAIL_PANEL.Position.Y + 94.0f, details_width, 58.0f), 23, INK, 2);
			_text(SANS, "ABILITY", new Rect2(details_x, MARKET_DETAIL_PANEL.Position.Y + 160.0f, details_width, 16.0f), 9, MUTED);
			_text_fit(SERIF_BOLD, str(selected_item.GetValueOrDefault("ability", "")),
				new Rect2(details_x, MARKET_DETAIL_PANEL.Position.Y + 180.0f, details_width, 24.0f), 15, 11, new Color("e6d6b2"));
			var detail_effect = "";
			if (selected_item.GetValueOrDefault("flat", 0).AsInt32() > 0)
				detail_effect = $"+{selected_item.GetValueOrDefault("flat", 0).AsInt32()} STRENGTH";
			else if (selected_item.GetValueOrDefault("percent", 0).AsInt32() > 0)
				detail_effect = $"+{selected_item.GetValueOrDefault("percent", 0).AsInt32()}% BASE STRENGTH";
			else
				detail_effect = game.artifact_effect_label(selected_item);
			_text_fit(SANS, detail_effect, new Rect2(details_x, MARKET_DETAIL_PANEL.Position.Y + 214.0f,
				details_width, 20.0f), 13, 10, TEAL);
			_text_wrap(SANS, $"Permanent account-wide equipment from the {str(selected_item.GetValueOrDefault("set", "road")).Replace("_", " ")} set.",
				new Rect2(details_x, MARKET_DETAIL_PANEL.Position.Y + 242.0f, details_width, 48.0f), 11, MUTED, 3);
			var price_well = new Rect2(details_x, MARKET_DETAIL_PANEL.Position.Y + 306.0f, details_width, 62.0f);
			_draw_modern_surface(price_well, new Color("13232a", 0.94f), new Color(GOLD, 0.34f), 10, 1);
			DrawTextureRect(ICONS["gold"], new Rect2(price_well.Position + new Vector2(14.0f, 17.0f), new Vector2(28.0f, 28.0f)), false);
			_text_fit(SERIF_BOLD, $"{selected_item.GetValueOrDefault("price", 0).AsInt32()} COINS",
				new Rect2(price_well.Position.X + 54.0f, price_well.Position.Y + 13.0f,
					price_well.Size.X - 68.0f, 34.0f), 21, 15, GOLD);
			var detail_status = offer_state == "owned" ? "IN COLLECTION · OWNED" :
				(offer_state == "buy" ? "READY TO PURCHASE" :
					(offer_state == "need_coins" ? _coin_shortfall_label(selected_item.GetValueOrDefault("price", 0).AsInt32() - game.coins) : "PURCHASES TEMPORARILY DISABLED"));
			var status_color = offer_state == "owned" ? new Color("9ed7aa") :
				(offer_state == "buy" ? TEAL : new Color("d3b37d"));
			_text_fit(SANS, detail_status, new Rect2(details_x, MARKET_DETAIL_PANEL.Position.Y + 384.0f,
				details_width, 22.0f), 11, 9, status_color);
			_draw_market_offer_action(_market_detail_buy_rect(), _market_detail_offer_label(selected_item, offer_state), offer_state);
		}

		_text(SANS, $"PAGE {shop_page + 1} / {page_total}", MARKET_PAGE_LABEL_RECT,
			13, GOLD, HorizontalAlignment.Center);
		_draw_button(MARKET_PAGE_BACK_RECT, "‹", shop_page > 0);
		_draw_button(MARKET_PAGE_NEXT_RECT, "›", shop_page < page_total - 1);
		if (all_sale.Count == owned_count)
			_text(SANS, "Every relic is already in your collection.", MARKET_RELIC_NOTICE_RECT,
				13, MUTED, HorizontalAlignment.Center);
		else if (notice != "")
			_text(SANS, notice, MARKET_RELIC_NOTICE_RECT, 13, new Color("e6ad94"), HorizontalAlignment.Center);
	}

	protected Rect2 _sparring_slot_rect(int index)
	{
		var col = index % 3;
		var row = index / 3;
		return new Rect2(305 + col * 526, 330 + row * 280, 496, 250);
	}

	protected void _draw_desktop_sparring()
	{
		_draw_page_backdrop(_lazy_texture(SPARRING_YARD_PATH, WORLD_SETTLEMENT), false);
		var sparring_subtitle = "Six stands; one is open at first, the rest unlock with coins. "
			+ "Drills run on a clock and finish with a manual level-up.";
		_section_header("THE SPARRING PIT", "Drill, wait, level up", sparring_subtitle);
		_text(SANS, $"{game.coins} COINS", new Rect2(1465, 274, 400, 26), 16, GOLD, HorizontalAlignment.Right);
		game._ensure_sparring();
		for (var i = 0; i < GAME_STATE.SPARRING_SLOT_COSTS.Count; i++)
		{
			var rect = _sparring_slot_rect(i);
			var open_slot = i < game.sparring_unlocked;
			var slot = AsDictionary(game.sparring_slots[i]);
			var unit_id = str(slot.GetValueOrDefault("unit", ""));
			var state = _sp_state(i);
			Color border = GOLD;
			if (state == "drilling" || state == "ready")
				border = RARITY_COLORS.GetValueOrDefault(str(AsDictionary(game.unit_by_id(unit_id)).GetValueOrDefault("rarity", "common")), GOLD);
			_nine_slice_flexible(TEX_ORNATE_PANEL, rect, 96.0f, 64.0f, new Color(1.0f, 1.0f, 1.0f, 0.96f));
			DrawRect(rect, new Color(border, open_slot ? 0.65f : 0.3f), false, 1.0f);
			_text(SERIF_BOLD, $"SLOT {i + 1}", new Rect2(rect.Position.X + 20, rect.Position.Y + 14, 200, 24), 15, open_slot ? GOLD : MUTED);
			var state_label = "LOCKED";
			Color state_tint = MUTED;
			switch (state)
			{
				case "empty": state_label = "READY FOR UNIT"; state_tint = TEAL; break;
				case "drilling": state_label = "DRILLING"; state_tint = GOLD; break;
				case "ready": state_label = "LEVEL UP READY"; state_tint = new Color("f2c775"); break;
			}
			var state_badge = new Rect2(rect.End.X - 158, rect.Position.Y + 12, 138, 26);
			DrawRect(state_badge, new Color(state_tint, 0.12f));
			DrawRect(state_badge, new Color(state_tint, 0.4f), false, 1.0f);
			_text(SANS, state_label, state_badge, 9, state_tint, HorizontalAlignment.Center);
			if (state == "locked")
			{
				_draw_texture_contain(SPARRING_TRAINING_STAND,
					new Rect2(rect.Position.X + 14, rect.Position.Y + 45, 112, 184), new Color(0.58f, 0.62f, 0.68f, 0.72f));
				var lock_rect = new Rect2(rect.Position.X + 282, rect.Position.Y + 58, 48, 48);
				DrawTextureRect(LOCK_ICON, lock_rect, false, new Color(1, 1, 1, 0.74f));
				_text(SANS, "LOCKED", new Rect2(rect.Position.X + 132, rect.Position.Y + 108, 344, 32), 24, MUTED, HorizontalAlignment.Center);
				if (i == game.sparring_unlocked)
				{
					var slot_cost = GAME_STATE.SPARRING_SLOT_COSTS[i].AsInt32();
					_text(SANS, $"UNLOCK  ·  {slot_cost} COINS",
						new Rect2(rect.Position.X + 132, rect.Position.Y + 150, 344, 24), 14,
						game.coins >= slot_cost ? GOLD : MUTED, HorizontalAlignment.Center);
					if (game.coins < slot_cost)
						_text(SANS, _coin_shortfall_label(slot_cost - game.coins),
							new Rect2(rect.Position.X + 132, rect.Position.Y + 178, 344, 18), 10, MUTED, HorizontalAlignment.Center);
				}
				else
				{
					_text(SANS, $"REQUIRES SLOT {i}",
						new Rect2(rect.Position.X + 132, rect.Position.Y + 150, 344, 24), 14, GOLD, HorizontalAlignment.Center);
					_text(SANS, "Unlock the previous stand first.",
						new Rect2(rect.Position.X + 132, rect.Position.Y + 178, 344, 18), 10, MUTED, HorizontalAlignment.Center);
				}
				_text(SANS, "TAP FOR DETAILS  ›", new Rect2(rect.Position.X + 132, rect.Position.Y + 214, 344, 16), 10, MUTED, HorizontalAlignment.Center);
				continue;
			}
			if (state == "empty")
			{
				_draw_texture_contain(SPARRING_TRAINING_STAND,
					new Rect2(rect.Position.X + 14, rect.Position.Y + 42, 112, 190), new Color(1.0f, 1.0f, 1.0f, 0.92f));
				_text(SANS, "EMPTY STAND", new Rect2(rect.Position.X + 140, rect.Position.Y + 76, 336, 32), 22, MUTED, HorizontalAlignment.Center);
				_text(SANS, "TAP TO ASSIGN A UNIT  ›", new Rect2(rect.Position.X + 140, rect.Position.Y + 116, 336, 22), 13, TEAL, HorizontalAlignment.Center);
				_text(SANS, "Clocked drill · claim the level when ready", new Rect2(rect.Position.X + 140, rect.Position.Y + 148, 336, 18), 10, MUTED, HorizontalAlignment.Center);
				_text(SANS, "TAP FOR DETAILS  ›", new Rect2(rect.Position.X + 140, rect.Position.Y + 210, 336, 16), 10, MUTED, HorizontalAlignment.Center);
				continue;
			}
			var unit = AsDictionary(game.unit_by_id(unit_id));
			var rarity = str(unit.GetValueOrDefault("rarity", "common"));
			_draw_texture_contain(SPARRING_TRAINING_STAND,
				new Rect2(rect.Position.X + 12, rect.Position.Y + 43, 94, 188), new Color(1.0f, 1.0f, 1.0f, 0.86f));
			var art_frame = new Rect2(rect.Position.X + 108, rect.Position.Y + 83, 56, 78);
			var frame_key = "unit-" + rarity;
			var card_art = _card_frame_aperture(art_frame, frame_key);
			DrawRect(card_art, new Color("17282d"));
			_draw_art_cover(_unit_portrait(unit_id), card_art);
			DrawTextureRect(CARD_FRAMES.GetValueOrDefault(frame_key, UNIT_FRAME), art_frame, false);
			var tx = rect.Position.X + 174;
			_text(SERIF_BOLD, str(unit.GetValueOrDefault("name", unit_id)),
				new Rect2(tx, rect.Position.Y + 50, 294, 28), 17, INK);
			var active_stats = $"LEVEL {game.unit_level(unit_id) + 1}  ·  {unit.GetValueOrDefault("strength", 0).AsInt32()} STRENGTH";
			_text(SANS, active_stats, new Rect2(tx, rect.Position.Y + 82, 294, 20), 12, TEAL);
			if (state == "ready")
			{
				var ready_bar = new Rect2(tx, rect.Position.Y + 122, 292, 16);
				DrawRect(ready_bar, new Color(0.02f, 0.03f, 0.035f, 0.9f));
				DrawRect(ready_bar, new Color(GOLD, 0.92f));
				DrawRect(ready_bar, new Color(GOLD, 0.7f), false, 1.0f);
				_text(SERIF_BOLD, "DRILL COMPLETE", new Rect2(tx, rect.Position.Y + 146, 294, 20), 13, GOLD);
				_text(SANS, $"TAP TO CLAIM  ·  +{GAME_STATE.LEVEL_UP_GAIN} STRENGTH",
					new Rect2(tx, rect.Position.Y + 170, 294, 18), 10, INK);
			}
			else
			{
				var left = game.sparring_time_left(i);
				var ratio = 1.0f - left / GAME_STATE.SPARRING_DURATION;
				var bar = new Rect2(tx, rect.Position.Y + 122, 292, 16);
				DrawRect(bar, new Color(0.02f, 0.03f, 0.035f, 0.9f));
				DrawRect(new Rect2(bar.Position, new Vector2(bar.Size.X * Mathf.Clamp(ratio, 0.0f, 1.0f), bar.Size.Y)), GOLD);
				DrawRect(bar, new Color(GOLD, 0.5f), false, 1.0f);
				_text(SANS, $"DRILLING  ·  {(int)Mathf.Ceil(left)} S LEFT", new Rect2(tx, rect.Position.Y + 146, 294, 20), 13, GOLD);
			}
			_text(SANS, "TAP FOR DETAILS  ›", new Rect2(tx, rect.Position.Y + 216, 294, 16), 10, MUTED, HorizontalAlignment.Center);
		}
		if (sparring_pick >= 0)
			_draw_sparring_picker();
		if (sparring_info >= 0)
			_draw_sparring_info();
		if (notice != "")
			_text(SANS, notice, new Rect2(500, 900, 1100, 24), 14, new Color("e6ad94"), HorizontalAlignment.Center);
	}

	protected string _sp_state(int i)
	{
		game._ensure_sparring();
		if (i < 0 || i >= GAME_STATE.SPARRING_SLOT_COSTS.Count)
			return "locked";
		if (i >= game.sparring_unlocked)
			return "locked";
		if (str(AsDictionary(game.sparring_slots[i]).GetValueOrDefault("unit", "")) == "")
			return "empty";
		if (game.sparring_ready(i))
			return "ready";
		return "drilling";
	}

	protected Rect2 _sp_info_box()
	{
		return new Rect2(560, 250, 800, 550);
	}

	protected Rect2 _sp_info_close()
	{
		var box = _sp_info_box();
		return new Rect2(box.End.X - 184, box.Position.Y + 14, 40, 36);
	}

	protected Rect2 _sp_info_action()
	{
		return new Rect2(600, 640, 720, 56);
	}

	protected Rect2 _sp_info_closebtn()
	{
		return new Rect2(600, 712, 720, 44);
	}

	protected Rect2 _sparring_info_focus_rect()
	{
		return sparring_info_focus_index == SPARRING_INFO_FOCUS_CLOSE ? _sp_info_closebtn() : _sp_info_action();
	}
}

// Chunk: D19
// Source lines 11,531–11,976 (446 lines)
public partial class Desktop : Hub
{
	protected void _draw_sparring_info()
	{
		var i = sparring_info;
		if (i < 0 || i >= GAME_STATE.SPARRING_SLOT_COSTS.Count)
		{
			sparring_info = -1;
			return;
		}
		game._ensure_sparring();
		var box = _sp_info_box();
		DrawRect(new Rect2(130, 0, 1920, 1080), new Color(0.005f, 0.01f, 0.015f, 0.86f));
		_draw_window_chrome(box, $"SLOT {i + 1}", _sp_info_close());
		_draw_escape_hint(box, _sp_info_close());
		var state = _sp_state(i);
		if (state == "locked")
		{
			_text(SANS, "LOCKED", new Rect2(box.Position.X + 40, box.Position.Y + 110, 720, 44), 34, MUTED, HorizontalAlignment.Center);
			_text(SANS, "A drill stand waits behind the lock. Unlock it to train one more unit at a time.",
				new Rect2(box.Position.X + 80, box.Position.Y + 174, 640, 46), 14, MUTED, HorizontalAlignment.Center);
			var gate = game.sparring_unlock_cost(i);
			var reachable = gate >= 0 && i == game.sparring_unlocked;
			if (i == game.sparring_unlocked)
			{
				var price = GAME_STATE.SPARRING_SLOT_COSTS[i].AsInt32();
				DrawTextureRect(ICONS["gold"], new Rect2(box.Position.X + 300, box.Position.Y + 254, 34, 34), false);
				_text(SERIF_BOLD, $"{price} COINS", new Rect2(box.Position.X + 346, box.Position.Y + 252, 300, 38), 24, GOLD);
				_draw_button(_sp_info_action(), "UNLOCK SLOT", reachable);
			}
			else
			{
				_text(SANS, "Open the previous slot first.", new Rect2(box.Position.X + 40, box.Position.Y + 262, 720, 24), 14, MUTED, HorizontalAlignment.Center);
				_draw_button(_sp_info_action(), "UNLOCK SLOT", false);
			}
		}
		else if (state == "empty")
		{
			_text(SANS, "NO UNIT ASSIGNED", new Rect2(box.Position.X + 40, box.Position.Y + 110, 720, 40), 28, MUTED, HorizontalAlignment.Center);
			_text_wrap(SANS, "Pick a unit to drill. It trains on a clock and levels up the moment the clock runs out — come back to collect.",
				new Rect2(box.Position.X + 80, box.Position.Y + 180, 640, 90), 15, INK, 4);
			_draw_button(_sp_info_action(), "CHOOSE A UNIT", true);
		}
		else
		{
			var unit_id = str(AsDictionary(game.sparring_slots[i]).GetValueOrDefault("unit", ""));
			var unit = AsDictionary(game.unit_by_id(unit_id));
			var rarity = str(unit.GetValueOrDefault("rarity", "common"));
			var glow = RARITY_COLORS.GetValueOrDefault(rarity, RARITY_COLORS["common"]);
			var art_frame = new Rect2(box.Position.X + 36, box.Position.Y + 88, 186, 250);
			var frame_key = "unit-" + rarity;
			var art = _card_frame_aperture(art_frame, frame_key);
			DrawRect(art, new Color("17282d"));
			_draw_art_cover(_unit_portrait(unit_id), art);
			DrawTextureRect(CARD_FRAMES.GetValueOrDefault(frame_key, UNIT_FRAME), art_frame, false);
			_draw_frame_beam(art_frame, glow, _rarity_tier(rarity));
			var tx = box.Position.X + 250;
			_text(SERIF_BOLD, str(unit.GetValueOrDefault("name", unit_id)), new Rect2(tx, box.Position.Y + 104, 500, 38), 26, INK);
			_text(SANS, $"{rarity.ToUpperInvariant()}  ·  LEVEL {game.unit_level(unit_id) + 1}  ·  {unit.GetValueOrDefault("strength", 0).AsInt32()} STRENGTH",
				new Rect2(tx, box.Position.Y + 152, 500, 22), 13, glow);
			if (state == "ready")
			{
				_text(SERIF_BOLD, "DRILL COMPLETE", new Rect2(tx, box.Position.Y + 210, 500, 32), 22, GOLD);
				_text(SANS, "Claim the level-up now.", new Rect2(tx, box.Position.Y + 248, 500, 20), 13, MUTED);
				_draw_button(_sp_info_action(), "LEVEL UP", true);
			}
			else
			{
				var left = game.sparring_time_left(i);
				var ratio = 1.0f - left / GAME_STATE.SPARRING_DURATION;
				_text(SANS, "DRILLING", new Rect2(tx, box.Position.Y + 206, 500, 24), 15, GOLD);
				var bar = new Rect2(tx, box.Position.Y + 238, 470, 18);
				DrawRect(bar, new Color(0.02f, 0.03f, 0.035f, 0.9f));
				DrawRect(new Rect2(bar.Position, new Vector2(bar.Size.X * Mathf.Clamp(ratio, 0.0f, 1.0f), bar.Size.Y)), GOLD);
				DrawRect(bar, new Color(GOLD, 0.5f), false, 1.0f);
				_text(SANS, $"{(int)Mathf.Ceil(left)} S LEFT  ·  DRILLS TAKE {(int)GAME_STATE.SPARRING_DURATION} S",
					new Rect2(tx, box.Position.Y + 266, 470, 22), 13, GOLD);
				_draw_button(_sp_info_action(), "STILL DRILLING", false);
			}
		}
		_draw_button(_sp_info_closebtn(), "CLOSE", true);
		if (sparring_info_keyboard_focus)
			DrawRect(_sparring_info_focus_rect().Grow(4.0f), new Color(TEAL, 0.92f), false, 1.5f);
		_text(SANS, "TAB / D-PAD FOCUS  ·  ENTER / A SELECT  ·  ESC / B BACK",
			new Rect2(box.Position.X + 40.0f, box.End.Y - 28.0f, box.Size.X - 80.0f, 18.0f),
			9, MUTED, HorizontalAlignment.Center);
	}

	protected GdArray _sparring_picker_units()
	{
		var units = new GdArray();
		foreach (Variant unit_value in game.all_units())
		{
			var unit = AsDictionary(unit_value);
			if (game.owned.Contains(str(unit.GetValueOrDefault("id", ""))))
				units.Add(unit);
		}
		return units;
	}

	protected bool _sparring_unit_busy(string unit_id)
	{
		foreach (Variant slot_value in game.sparring_slots)
			if (str(AsDictionary(slot_value).GetValueOrDefault("unit", "")) == unit_id)
				return true;
		return false;
	}

	protected int _sparring_picker_page_count(int unit_count)
	{
		return Mathf.Max(1, Mathf.CeilToInt((float)unit_count / SPARRING_PICKER_PAGE_SIZE));
	}

	protected Rect2 _sparring_picker_rect(int row)
	{
		return new Rect2(660, 388 + row * 36, 800, 32);
	}

	protected GdArray _sparring_picker_focus_targets()
	{
		var targets = new GdArray();
		var units = _sparring_picker_units();
		var page_count = _sparring_picker_page_count(units.Count);
		sparring_picker_page = Mathf.Clamp(sparring_picker_page, 0, page_count - 1);
		if (sparring_picker_page > 0)
			targets.Add(new GdDictionary { ["kind"] = "page_back", ["rect"] = SPARRING_PICKER_PAGE_BACK });
		var page_start = sparring_picker_page * SPARRING_PICKER_PAGE_SIZE;
		var page_end = Mathf.Min(page_start + SPARRING_PICKER_PAGE_SIZE, units.Count);
		for (var row = 0; row < page_end - page_start; row++)
		{
			var unit = AsDictionary(units[page_start + row]);
			if (!_sparring_unit_busy(str(unit.GetValueOrDefault("id", ""))))
				targets.Add(new GdDictionary { ["kind"] = "unit", ["row"] = row, ["rect"] = _sparring_picker_rect(row) });
		}
		if (sparring_picker_page < page_count - 1)
			targets.Add(new GdDictionary { ["kind"] = "page_next", ["rect"] = SPARRING_PICKER_PAGE_NEXT });
		targets.Add(new GdDictionary { ["kind"] = "close", ["rect"] = SPARRING_PICKER_CLOSE });
		return targets;
	}

	protected Rect2 _sparring_picker_focus_rect()
	{
		var targets = _sparring_picker_focus_targets();
		if (targets.Count == 0)
			return SPARRING_PICKER_CLOSE;
		var target_index = Mathf.Clamp(sparring_picker_focus_index, 0, targets.Count - 1);
		return AsDictionary(targets[target_index]).GetValueOrDefault("rect", new Rect2()).AsRect2();
	}

	protected void _sparring_picker_set_default_focus(int direction = 1)
	{
		var targets = _sparring_picker_focus_targets();
		sparring_picker_focus_index = direction < 0 ? Mathf.Max(0, targets.Count - 1) : 0;
		if (direction >= 0)
		{
			for (var target_index = 0; target_index < targets.Count; target_index++)
				if (str(AsDictionary(targets[target_index]).GetValueOrDefault("kind", "")) == "unit")
				{
					sparring_picker_focus_index = target_index;
					break;
				}
		}
		sparring_picker_keyboard_focus = true;
	}

	protected void _sparring_picker_move_focus(int direction)
	{
		var targets = _sparring_picker_focus_targets();
		if (targets.Count == 0)
		{
			_sparring_picker_set_default_focus(direction);
			return;
		}
		if (!sparring_picker_keyboard_focus)
		{
			_sparring_picker_set_default_focus(direction);
			return;
		}
		sparring_picker_focus_index = Mathf.PosMod(sparring_picker_focus_index + direction, targets.Count);
	}

	protected void _sparring_picker_activate_focus()
	{
		var targets = _sparring_picker_focus_targets();
		if (targets.Count == 0)
			return;
		if (!sparring_picker_keyboard_focus)
		{
			_sparring_picker_set_default_focus();
			return;
		}
		var target_index = Mathf.Clamp(sparring_picker_focus_index, 0, targets.Count - 1);
		var target = AsDictionary(targets[target_index]);
		switch (str(target.GetValueOrDefault("kind", "")))
		{
			case "unit":
				_desktop_sparring_picker_click(_sparring_picker_rect(target.GetValueOrDefault("row", 0).AsInt32()).GetCenter(), true);
				break;
			case "page_back":
				sparring_picker_page--;
				_sparring_picker_set_default_focus();
				break;
			case "page_next":
				sparring_picker_page++;
				_sparring_picker_set_default_focus();
				break;
			case "close":
				_desktop_sparring_picker_click(SPARRING_PICKER_CLOSE.GetCenter(), true);
				break;
		}
	}

	protected void _draw_sparring_picker()
	{
		DrawRect(new Rect2(130, 0, 1920, 1080), new Color(0.005f, 0.01f, 0.015f, 0.86f));
		_nine_slice_flexible(TEX_ORNATE_PANEL, SPARRING_PICKER_RECT, 100.0f, 78.0f);
		_text(SERIF_BOLD, "CHOOSE A UNIT", new Rect2(660, 318, 800, 32), 22, GOLD, HorizontalAlignment.Center);
		var units = _sparring_picker_units();
		var busy_count = 0;
		foreach (Variant unit_value in units)
			if (_sparring_unit_busy(str(AsDictionary(unit_value).GetValueOrDefault("id", ""))))
				busy_count++;
		var picker_summary = $"{units.Count} RECRUITED  ·  {units.Count - busy_count} AVAILABLE  ·  {busy_count} ALREADY DRILLING";
		_text(SANS, picker_summary, new Rect2(660, 350, 800, 18), 10, MUTED, HorizontalAlignment.Center);
		_text(SANS, "TAB / D-PAD FOCUS  ·  ENTER / A SELECT  ·  ESC / B BACK",
			SPARRING_PICKER_KEYBOARD_HINT_RECT, 9, MUTED, HorizontalAlignment.Center);
		var page_count = _sparring_picker_page_count(units.Count);
		sparring_picker_page = Mathf.Clamp(sparring_picker_page, 0, page_count - 1);
		var page_start = sparring_picker_page * SPARRING_PICKER_PAGE_SIZE;
		var page_end = Mathf.Min(page_start + SPARRING_PICKER_PAGE_SIZE, units.Count);
		var picker_focus_rect = sparring_picker_keyboard_focus ? _sparring_picker_focus_rect() : new Rect2();
		for (var row = 0; row < page_end - page_start; row++)
		{
			var unit = AsDictionary(units[page_start + row]);
			var uid = str(unit.GetValueOrDefault("id", ""));
			var busy = _sparring_unit_busy(uid);
			var rarity = str(unit.GetValueOrDefault("rarity", "common"));
			var rarity_tint = RARITY_COLORS.GetValueOrDefault(rarity, RARITY_COLORS["common"]);
			var rect = _sparring_picker_rect(row);
			var focused = sparring_picker_keyboard_focus && picker_focus_rect == rect;
			var hover = !busy && (_hovered(rect) || focused);
			DrawRect(rect, hover ? new Color("1d3238") : (busy ? new Color("111f25") : new Color("16272d")));
			DrawRect(rect, new Color(rarity_tint, hover ? 0.65f : (busy ? 0.18f : 0.34f)), false, 1.0f);
			DrawRect(new Rect2(rect.Position, new Vector2(3, rect.Size.Y)), new Color(rarity_tint, 0.8f));
			if (focused)
				DrawRect(rect.Grow(3.0f), new Color(TEAL, 0.96f), false, 1.5f);
			var portrait_rect = new Rect2(rect.Position + new Vector2(9, 2), new Vector2(36, 28));
			_draw_art_cover(_unit_portrait(uid), portrait_rect);
			_text(SERIF_BOLD, str(unit.GetValueOrDefault("name", uid)),
				new Rect2(rect.Position.X + 56, rect.Position.Y + 5, 220, 22), 13, busy ? MUTED : INK);
			var detail = rarity.ToUpperInvariant() + "  ·  " + str(unit.GetValueOrDefault("type", "melee")).ToUpperInvariant();
			if (unit.ContainsKey("element"))
				detail += "  ·  " + str(unit.GetValueOrDefault("element", "")).ToUpperInvariant();
			_text(SANS, detail, new Rect2(rect.Position.X + 286, rect.Position.Y + 7, 232, 18), 9, rarity_tint);
			_text(SANS, $"LEVEL {game.unit_level(uid) + 1}",
				new Rect2(rect.Position.X + 526, rect.Position.Y + 7, 90, 18), 10, MUTED);
			var modified = game.modified_card(unit);
			_text(SERIF_BOLD, $"{modified.GetValueOrDefault("strength", 0).AsInt32()} STR",
				new Rect2(rect.Position.X + 614, rect.Position.Y + 5, 70, 22), 11, TEAL);
			_text(SANS, busy ? "IN TRAINING" : "AVAILABLE",
				new Rect2(rect.Position.X + 684, rect.Position.Y + 7, 104, 18), 9,
				busy ? MUTED : GOLD, HorizontalAlignment.Right);
		}
		if (units.Count == 0)
			_text(SANS, "No recruited units are available to train yet.",
				new Rect2(660, 508, 800, 28), 14, MUTED, HorizontalAlignment.Center);
		if (page_count > 1)
		{
			_draw_button(SPARRING_PICKER_PAGE_BACK, "‹", sparring_picker_page > 0);
			if (sparring_picker_keyboard_focus && picker_focus_rect == SPARRING_PICKER_PAGE_BACK)
				DrawRect(SPARRING_PICKER_PAGE_BACK.Grow(3.0f), new Color(TEAL, 0.96f), false, 1.5f);
			_text(SANS, $"PAGE {sparring_picker_page + 1} / {page_count}",
				new Rect2(846, 760, 228, 20), 12, GOLD, HorizontalAlignment.Center);
			_draw_button(SPARRING_PICKER_PAGE_NEXT, "›", sparring_picker_page < page_count - 1);
			if (sparring_picker_keyboard_focus && picker_focus_rect == SPARRING_PICKER_PAGE_NEXT)
				DrawRect(SPARRING_PICKER_PAGE_NEXT.Grow(3.0f), new Color(TEAL, 0.96f), false, 1.5f);
		}
		else
			_text(SANS, "PAGE 1 / 1", new Rect2(846, 760, 228, 20), 10, MUTED, HorizontalAlignment.Center);
		_draw_button(SPARRING_PICKER_CLOSE, "CLOSE  ·  ESC", true);
		if (sparring_picker_keyboard_focus && picker_focus_rect == SPARRING_PICKER_CLOSE)
			DrawRect(SPARRING_PICKER_CLOSE.Grow(3.0f), new Color(TEAL, 0.96f), false, 1.5f);
	}

	protected void _desktop_sparring_click(Vector2 pos)
	{
		if (sparring_pick >= 0)
		{
			_desktop_sparring_picker_click(pos);
			return;
		}
		if (sparring_info >= 0)
		{
			_desktop_sparring_info_click(pos);
			return;
		}
		game._ensure_sparring();
		for (var i = 0; i < GAME_STATE.SPARRING_SLOT_COSTS.Count; i++)
		{
			var rect = _sparring_slot_rect(i);
			if (!rect.HasPoint(pos))
				continue;
			sparring_info = i;
			sparring_info_keyboard_focus = false;
			sparring_info_focus_index = SPARRING_INFO_FOCUS_CLOSE;
			notice = "";
			_fx_page_ping(rect.GetCenter(), GOLD, 104.0f);
			return;
		}
	}

	protected void _desktop_sparring_picker_click(Vector2 pos, bool keyboard_activation = false)
	{
		if (!keyboard_activation)
		{
			sparring_picker_keyboard_focus = false;
			sparring_picker_focus_index = 0;
		}
		var picker_units = _sparring_picker_units();
		var picker_page_count = _sparring_picker_page_count(picker_units.Count);
		sparring_picker_page = Mathf.Clamp(sparring_picker_page, 0, picker_page_count - 1);
		if (SPARRING_PICKER_CLOSE.HasPoint(pos))
		{
			sparring_pick = -1;
			sparring_picker_page = 0;
			sparring_picker_keyboard_focus = false;
			sparring_picker_focus_index = 0;
			notice = "";
			return;
		}
		if (sparring_picker_page > 0 && SPARRING_PICKER_PAGE_BACK.HasPoint(pos))
		{
			sparring_picker_page--;
			return;
		}
		if (sparring_picker_page < picker_page_count - 1 && SPARRING_PICKER_PAGE_NEXT.HasPoint(pos))
		{
			sparring_picker_page++;
			return;
		}
		var page_start = sparring_picker_page * SPARRING_PICKER_PAGE_SIZE;
		var page_end = Mathf.Min(page_start + SPARRING_PICKER_PAGE_SIZE, picker_units.Count);
		for (var row = 0; row < page_end - page_start; row++)
		{
			if (!_sparring_picker_rect(row).HasPoint(pos))
				continue;
			var unit = AsDictionary(picker_units[page_start + row]);
			var uid = str(unit.GetValueOrDefault("id", ""));
			if (_sparring_unit_busy(uid))
				return;
			var training_slot = sparring_pick;
			var outcome = AsDictionary(game.start_training(training_slot, uid));
			var start_message = $"{str(unit.GetValueOrDefault("name", uid))} starts drilling.";
			notice = outcome.GetValueOrDefault("ok", false).AsBool() ? start_message : str(outcome.GetValueOrDefault("error", ""));
			if (outcome.GetValueOrDefault("ok", false).AsBool())
			{
				var training_center = _sparring_slot_rect(training_slot).GetCenter();
				_fx_page_ping(training_center, TEAL, 124.0f);
				if (fx != null && !game.reduced_motion)
					fx.float_text(_page_fx_pos(training_center), "DRILL STARTED", TEAL, 16);
				sparring_pick = -1;
				sparring_picker_page = 0;
				sparring_picker_keyboard_focus = false;
				sparring_picker_focus_index = 0;
			}
			return;
		}
	}

	protected void _desktop_sparring_info_click(Vector2 pos)
	{
		sparring_info_keyboard_focus = false;
		sparring_info_focus_index = SPARRING_INFO_FOCUS_CLOSE;
		if (_sp_info_close().HasPoint(pos) || _sp_info_closebtn().HasPoint(pos) || !_sp_info_box().HasPoint(pos))
		{
			sparring_info = -1;
			notice = "";
			return;
		}
		if (!_sp_info_action().HasPoint(pos))
			return;
		var i = sparring_info;
		var state = _sp_state(i);
		if (state == "locked")
		{
			var outcome = AsDictionary(game.unlock_sparring(i));
			notice = outcome.GetValueOrDefault("ok", false).AsBool() ? $"Slot {i + 1} unlocked." : str(outcome.GetValueOrDefault("error", ""));
			if (outcome.GetValueOrDefault("ok", false).AsBool())
			{
				var unlock_center = _sparring_slot_rect(i).GetCenter();
				_fx_page_spend(unlock_center, outcome.GetValueOrDefault("cost", 0).AsInt32(), 4);
				_fx_page_reward(unlock_center, GOLD, "gold");
				sparring_info = -1;
			}
		}
		else if (state == "empty")
		{
			sparring_pick = i;
			sparring_picker_page = 0;
			sparring_picker_keyboard_focus = false;
			sparring_picker_focus_index = 0;
			sparring_info = -1;
			notice = "";
			_fx_page_ping(_sparring_slot_rect(i).GetCenter(), TEAL, 108.0f);
		}
		else if (state == "ready")
		{
			var claim = AsDictionary(game.claim_training(i));
			if (claim.GetValueOrDefault("ok", false).AsBool())
			{
				var claimed_unit = AsDictionary(game.unit_by_id(str(claim.GetValueOrDefault("unit", ""))));
				notice = $"{str(claimed_unit.GetValueOrDefault("name", "?"))} LEVELD UP.";
				var level_center = _sparring_slot_rect(i).GetCenter();
				_fx_page_reward(level_center, GOLD, "gold");
				if (fx != null && !game.reduced_motion)
				{
					var level_text = $"LEVEL {claim.GetValueOrDefault("level", 1).AsInt32()}";
					fx.float_text(_page_fx_pos(level_center), level_text, GOLD, 22);
				}
				sparring_info = -1;
			}
			else
				notice = str(claim.GetValueOrDefault("error", ""));
		}
		else
			notice = "The drill is still running.";
	}

	protected void _draw_market_crates()
	{
		for (var i = 0; i < GAME_STATE.TOKEN_PACKS.Count; i++)
		{
			var pack = AsDictionary(GAME_STATE.TOKEN_PACKS[i]);
			var rect = _market_pack_rect(i);
			var pack_state = _market_pack_state(pack);
			var buy_label = _market_pack_label(pack, pack_state);
			var accent = TEAL;
			if (pack_state == "need_coins")
				accent = new Color("c39a62");
			else if (pack_state == "saving_disabled")
				accent = new Color("829098");
			_draw_modern_surface(rect, new Color("0a151e", 0.96f), new Color(accent, 0.54f), 16, 1);
			DrawRect(new Rect2(rect.Position.X + 22, rect.Position.Y + 14, 48, 3), new Color(accent, 0.88f));
			_text_fit(SANS, "TOKEN PACK", new Rect2(rect.Position.X + 80, rect.Position.Y + 6, 260, 20), 10, 9, new Color("9eafb4"));
			var token_icon_well = new Rect2(rect.Position.X + 24, rect.Position.Y + 48, 48, 48);
			_draw_modern_surface(token_icon_well, new Color("071119", 0.82f), new Color(TEAL, 0.34f), 10, 1);
			DrawTextureRect(ICONS["summon"], new Rect2(token_icon_well.Position + new Vector2(9, 9), new Vector2(30, 30)), false,
				new Color("9ae1dc"));
			_text_fit(SERIF_BOLD, str(pack.GetValueOrDefault("name", "")),
				new Rect2(rect.Position.X + 86, rect.Position.Y + 53, rect.Size.X - 106, 34), 22, 16, INK);
			_text_fit(SERIF_BOLD, str(pack.GetValueOrDefault("tokens", 0).AsInt32()),
				new Rect2(rect.Position.X + 24, rect.Position.Y + 104, 240, 52), 40, 28, TEAL);
			_text(SANS, "SUMMON TOKENS", new Rect2(rect.Position.X + 24, rect.Position.Y + 151, rect.Size.X - 48, 20), 13, MUTED);
			DrawTextureRect(ICONS["gold"], new Rect2(rect.Position.X + 24, rect.Position.Y + 179, 28, 28), false);
			_text_fit(SERIF_BOLD, str(pack.GetValueOrDefault("price", 0).AsInt32()),
				new Rect2(rect.Position.X + 62, rect.Position.Y + 176, 150, 30), 21, 15, GOLD);
			_text(SANS, "COINS", new Rect2(rect.Position.X + 64, rect.Position.Y + 204, 150, 16), 10, MUTED);
			_draw_market_offer_action(_market_pack_buy(i), buy_label, pack_state);
		}
		var store = _market_store_rect();
		var store_hovered = _hovered(store);
		_draw_modern_surface(store, new Color("0b1721", 0.94f),
			new Color(TEAL, store_hovered ? 0.78f : 0.46f), 16, 1);
		DrawRect(new Rect2(store.Position.X + 24, store.Position.Y + 16, store.Size.X - 48, 2),
			new Color(TEAL, store_hovered ? 0.62f : 0.34f));
		_text_fit(SERIF_BOLD, "VISIT THE SHOP",
			new Rect2(store.Position.X + 24, store.Position.Y + 54, store.Size.X - 48, 38), 23, 17,
			store_hovered ? new Color("9fe0dc") : TEAL, HorizontalAlignment.Center);
		_text_fit(SANS, "Daily gift · weekly bundle · road supplies",
			new Rect2(store.Position.X + 28, store.Position.Y + 100, store.Size.X - 56, 38), 13, 10,
			MUTED, HorizontalAlignment.Center);
		_text(SANS, "›", new Rect2(store.End.X - 54, store.Position.Y + 136, 32, 38), 30,
			TEAL, HorizontalAlignment.Center);
	}

	protected Rect2 _panel_heading_plate_rect(
		Rect2 panel,
		string title,
		int font_size,
		HorizontalAlignment alignment = HorizontalAlignment.Left,
		float left_inset = 16.0f,
		float top_inset = 8.0f,
		float plate_height = 40.0f)
	{
		var measured_width = SERIF_BOLD.GetStringSize(title, HorizontalAlignment.Left, -1.0f, font_size).X;
		var available_width = alignment == HorizontalAlignment.Center
			? panel.Size.X - left_inset * 2.0f
			: panel.Size.X - left_inset - 16.0f;
		available_width = Mathf.Max(0.0f, available_width);
		var plate_width = Mathf.Min(available_width, Mathf.Max(112.0f, measured_width + 28.0f));
		var plate_x = panel.Position.X + left_inset;
		if (alignment == HorizontalAlignment.Center)
			plate_x = panel.Position.X + (panel.Size.X - plate_width) * 0.5f;
		return new Rect2(new Vector2(plate_x, panel.Position.Y + top_inset), new Vector2(plate_width, plate_height));
	}

	protected void _draw_panel_heading(
		Rect2 panel,
		string title,
		int font_size,
		HorizontalAlignment alignment = HorizontalAlignment.Left,
		float left_inset = 16.0f,
		float top_inset = 8.0f,
		float plate_height = 40.0f)
	{
		var plate = _panel_heading_plate_rect(panel, title, font_size, alignment, left_inset, top_inset, plate_height);
		DrawRect(plate, new Color("0d1723", 0.99f));
		DrawRect(new Rect2(plate.Position.X, plate.End.Y - 1.0f, plate.Size.X, 1.0f), new Color(GOLD, 0.62f));
		_text(SERIF_BOLD, title, new Rect2(plate.Position.X + 12.0f, plate.Position.Y + 4.0f,
			plate.Size.X - 24.0f, plate.Size.Y - 8.0f), font_size, GOLD, alignment);
	}

	protected Rect2 _store_heading_plate_rect(Rect2 panel, string title, int font_size)
	{
		return _panel_heading_plate_rect(panel, title, font_size);
	}

	protected void _draw_store_heading(Rect2 panel, string title, int font_size = 22)
	{
		_draw_panel_heading(panel, title, font_size);
	}
}

public partial class Desktop : Hub
{
	// UNVERIFIED PORT of scripts/desktop.gd
	// Source: lines 11,977–12,431 of 12,431
	// Chunk: D20
	// Gaps: Godot scene/material/viewport APIs, dynamic Variant collections, native FX calls, and game-model API mappings remain unverified.
	protected void _draw_desktop_store()
	{
		_draw_page_backdrop(_lazy_texture(STORE_FRONT_PATH, WORLD_SETTLEMENT));
		_section_header("THE SHOP", "Daily and weekly offers", "A free gift every day, a bundled deal every week, road supplies on demand. No cards are ever sold here.");
		_draw_market_balance();
		var daily = STORE_DAILY_RECT;
		_draw_ornate_panel(daily, 0.96f);
		_draw_store_heading(daily, "DAILY OFFER");
		_text(SANS, "A free hand of tokens and coin.", new Rect2(daily.Position.X + 24, daily.Position.Y + 54, 472, 20), 13, MUTED);
		var grant = AsDictionary(game.daily_variant());
		_text(SERIF_BOLD, $"{grant.GetValueOrDefault("tokens", 0).AsInt32()} TOKENS  +  {grant.GetValueOrDefault("coins", 0).AsInt32()} COINS",
			new Rect2(daily.Position.X + 24, daily.Position.Y + 96, 472, 34), 20, TEAL);
		var daily_state = _store_daily_state();
		var daily_label = "CLAIM FREE";
		if (daily_state == "claimed")
			daily_label = "CLAIMED TODAY";
		else if (daily_state == "saving_disabled")
			daily_label = "SAVING DISABLED";
		_draw_button(STORE_DAILY_CLAIM_RECT, daily_label, daily_state == "claim");
		_text(SANS, "Resets at the day change.", new Rect2(daily.Position.X + 24, daily.Position.Y + 264, 472, 18), 11, MUTED);

		var weekly = STORE_WEEKLY_RECT;
		_draw_ornate_panel(weekly, 0.96f);
		_draw_store_heading(weekly, "WEEKLY BUNDLE");
		_text(SANS, "Tokens plus one unreached relic.", new Rect2(weekly.Position.X + 24, weekly.Position.Y + 54, 472, 20), 13, MUTED);
		_text(SERIF_BOLD, "100 TOKENS  +  RANDOM RELIC", new Rect2(weekly.Position.X + 24, weekly.Position.Y + 96, 472, 34), 20, TEAL);
		var weekly_state = _store_weekly_state();
		var weekly_label = _store_weekly_label(weekly_state);
		_draw_button(STORE_WEEKLY_CLAIM_RECT, weekly_label, weekly_state == "buy");
		_text(SANS, "Resets each week.", new Rect2(weekly.Position.X + 24, weekly.Position.Y + 264, 472, 18), 11, MUTED);

		var supplies = STORE_SUPPLIES_RECT;
		_draw_ornate_panel(supplies, 0.96f);
		_draw_store_heading(supplies, "SUPPLIES", 20);
		for (var i = 0; i < GAME_STATE.SUPPLY_PACKS.Count; i++)
		{
			var pack = AsDictionary(GAME_STATE.SUPPLY_PACKS[i]);
			var row = _store_supply_row_rect(i);
			_draw_box(row, new Color("16272d"), new Color(GOLD, 0.26f));
			_text(SERIF_BOLD, str(pack.GetValueOrDefault("name", "")), new Rect2(row.Position.X + 14, row.Position.Y + 8, 200, 22), 15, INK);
			_text(SANS, $"{pack.GetValueOrDefault("tokens", 0).AsInt32()} TOKENS", new Rect2(row.Position.X + 14, row.Position.Y + 34, 200, 18), 12, TEAL);
			_text(SERIF_BOLD, str(pack.GetValueOrDefault("price", 0).AsInt32()), new Rect2(row.Position.X + 228, row.Position.Y + 10, 72, 28), 18, GOLD, HorizontalAlignment.Right);
			_text(SANS, "COINS", new Rect2(row.Position.X + 228, row.Position.Y + 40, 72, 14), 10, MUTED, HorizontalAlignment.Right);
			var supply_state = _store_supply_state(pack);
			var supply_label = _store_supply_label(pack, supply_state);
			_draw_button(_store_supply_buy_rect(i), supply_label, supply_state == "buy");
		}
		_draw_button(STORE_BACK_RECT, "BACK TO THE MARKET", true);
		if (notice != "")
			_text(SANS, notice, STORE_NOTICE_RECT, 14, new Color("e6ad94"), HorizontalAlignment.Center);
	}

	protected void _desktop_store_click(Vector2 pos)
	{
		var daily = STORE_DAILY_RECT;
		if (STORE_DAILY_CLAIM_RECT.HasPoint(pos))
		{
			var outcome = AsDictionary(game.claim_daily());
			if (outcome.GetValueOrDefault("ok", false).AsBool())
			{
				var grant = AsDictionary(outcome.GetValueOrDefault("grant", new GdDictionary()));
				notice = $"Daily offer claimed: {grant.GetValueOrDefault("tokens", 0).AsInt32()} tokens and {grant.GetValueOrDefault("coins", 0).AsInt32()} coins.";
				var daily_center = daily.GetCenter();
				_fx_page_reward(daily_center, GOLD, "gold");
				if (fx != null)
				{
					fx.Coins(_page_fx_pos(daily_center), new Vector2(1560, 46), 4);
					if (!game.reduced_motion)
						fx.FloatText(_page_fx_pos(daily_center + new Vector2(0, -42)),
							$"+{grant.GetValueOrDefault("tokens", 0).AsInt32()} TOKENS", TEAL, 18);
				}
			}
			else
				notice = str(outcome.GetValueOrDefault("error", ""));
			return;
		}

		var weekly = STORE_WEEKLY_RECT;
		if (STORE_WEEKLY_CLAIM_RECT.HasPoint(pos))
		{
			var outcome = AsDictionary(game.claim_weekly());
			if (outcome.GetValueOrDefault("ok", false).AsBool())
			{
				var weekly_tokens = outcome.GetValueOrDefault("tokens", 0).AsInt32();
				var weekly_relic = AsDictionary(game.artifact_by_id(str(outcome.GetValueOrDefault("relic", ""))));
				var weekly_relic_name = str(weekly_relic.GetValueOrDefault("name", "one relic"));
				notice = $"Weekly bundle: +{weekly_tokens} tokens, {weekly_relic_name}, -{GAME_STATE.WEEKLY_GRANT["price"].AsInt32()} coins.";
				var weekly_center = weekly.GetCenter();
				_fx_page_reward(weekly_center, new Color("c28fea"), "violet");
				_fx_page_spend(weekly_center, GAME_STATE.WEEKLY_GRANT["price"].AsInt32(), 5);
				if (fx != null && !game.reduced_motion)
					fx.FloatText(_page_fx_pos(weekly_center + new Vector2(0, -42)),
						$"+{weekly_tokens} TOKENS  ·  RELIC", TEAL, 17);
			}
			else
				notice = str(outcome.GetValueOrDefault("error", ""));
			return;
		}

		for (var i = 0; i < GAME_STATE.SUPPLY_PACKS.Count; i++)
		{
			var row = _store_supply_row_rect(i);
			if (!_store_supply_buy_rect(i).HasPoint(pos))
				continue;
			var pack = AsDictionary(GAME_STATE.SUPPLY_PACKS[i]);
			var outcome = AsDictionary(game.buy_supply(str(pack.GetValueOrDefault("id", ""))));
			notice = outcome.GetValueOrDefault("ok", false).AsBool()
				? $"{str(pack.GetValueOrDefault("name", ""))} acquired: +{pack.GetValueOrDefault("tokens", 0).AsInt32()} tokens, -{pack.GetValueOrDefault("price", 0).AsInt32()} coins."
				: str(outcome.GetValueOrDefault("error", ""));
			if (outcome.GetValueOrDefault("ok", false).AsBool())
			{
				var supply_center = row.GetCenter();
				_fx_page_spend(supply_center, pack.GetValueOrDefault("price", 0).AsInt32(), 3);
				_fx_page_reward(supply_center, TEAL, "teal");
				if (fx != null && !game.reduced_motion)
					fx.FloatText(_page_fx_pos(supply_center + new Vector2(105, -12)),
						$"+{pack.GetValueOrDefault("tokens", 0).AsInt32()} TOKENS", TEAL, 16);
			}
			return;
		}
		if (STORE_BACK_RECT.HasPoint(pos))
		{
			notice = "";
			_navigate("shop");
		}
	}

	protected void _desktop_shop_click(Vector2 pos)
	{
		for (var tab_index = 0; tab_index < 2; tab_index++)
		{
			var tab_rect = _shop_tab_rect(tab_index);
			if (!tab_rect.HasPoint(pos))
				continue;
			shop_tab = tab_index == 0 ? "relics" : "tokens";
			if (shop_tab == "relics")
			{
				_ensure_page_viewport("shop");
				var current_sale = _shop_page_items();
				if (shop_selected_relic_id == "" || _market_selected_slot(current_sale) < 0)
					_market_select_page_first();
			}
			_viewport_sync_key = "";
			_sync_viewport_updates();
			shop_fx_index = -1;
			notice = "";
			_fx_page_ping(tab_rect.GetCenter(), GOLD, 88.0f);
			return;
		}

		if (shop_tab == "tokens")
		{
			for (var pack_index = 0; pack_index < GAME_STATE.TOKEN_PACKS.Count; pack_index++)
			{
				if (!_market_pack_buy(pack_index).HasPoint(pos))
					continue;
				var pack = AsDictionary(GAME_STATE.TOKEN_PACKS[pack_index]);
				var outcome = AsDictionary(game.buy_token_pack(str(pack.GetValueOrDefault("id", ""))));
				notice = outcome.GetValueOrDefault("ok", false).AsBool()
					? $"{str(pack.GetValueOrDefault("name", ""))}: +{pack.GetValueOrDefault("tokens", 0).AsInt32()} tokens, -{pack.GetValueOrDefault("price", 0).AsInt32()} coins."
					: str(outcome.GetValueOrDefault("error", ""));
				if (outcome.GetValueOrDefault("ok", false).AsBool())
				{
					var pack_center = _market_pack_rect(pack_index).GetCenter();
					_fx_page_spend(pack_center, pack.GetValueOrDefault("price", 0).AsInt32(), 4);
					_fx_page_reward(pack_center, TEAL, "teal");
					if (fx != null && !game.reduced_motion)
						fx.FloatText(_page_fx_pos(pack_center + new Vector2(0, -30)),
							$"+{pack.GetValueOrDefault("tokens", 0).AsInt32()} TOKENS", TEAL, 18);
				}
				return;
			}
			if (_market_store_rect().HasPoint(pos))
				_navigate("store");
			return;
		}

		var all_sale = _shop_sale_items();
		var page_total = Mathf.Max(1, Mathf.CeilToInt((float)all_sale.Count / MARKET_PAGE_SIZE));
		shop_page = Mathf.Clamp(shop_page, 0, page_total - 1);
		if (MARKET_PAGE_BACK_RECT.HasPoint(pos) && shop_page > 0)
		{
			shop_page--;
			shop_fx_index = -1;
			_market_select_page_first();
			if (shop_showcases.Count > 0)
				_build_shop_showcases();
			notice = "";
			_fx_page_ping(MARKET_PAGE_BACK_RECT.GetCenter(), GOLD, 72.0f);
			return;
		}
		if (MARKET_PAGE_NEXT_RECT.HasPoint(pos) && shop_page < page_total - 1)
		{
			shop_page++;
			shop_fx_index = -1;
			_market_select_page_first();
			if (shop_showcases.Count > 0)
				_build_shop_showcases();
			notice = "";
			_fx_page_ping(MARKET_PAGE_NEXT_RECT.GetCenter(), GOLD, 72.0f);
			return;
		}

		var sale = _shop_page_items();
		for (var slot = 0; slot < sale.Count; slot++)
		{
			var slot_rect = _market_slot_rect(slot);
			if (!slot_rect.HasPoint(pos))
				continue;
			var item = AsDictionary(sale[slot]);
			shop_selected_relic_id = str(item.GetValueOrDefault("id", ""));
			notice = "";
			return;
		}

		if (!_market_detail_buy_rect().HasPoint(pos))
			return;
		var selected_slot = _market_selected_slot(sale);
		if (selected_slot < 0)
			return;
		var selected_item = AsDictionary(sale[selected_slot]);
		var selected_id = str(selected_item.GetValueOrDefault("id", ""));
		var offer_state = _market_offer_state(selected_item);
		if (offer_state == "owned")
		{
			notice = "You already own this relic.";
			return;
		}
		if (offer_state == "need_coins")
		{
			notice = "Not enough coins.";
			return;
		}
		if (offer_state == "saving_disabled")
		{
			notice = "Saving is blocked; purchases are temporarily unavailable.";
			return;
		}
		var outcome = AsDictionary(game.purchase_artifact(selected_id));
		if (outcome.GetValueOrDefault("ok", false).AsBool())
		{
			var item = AsDictionary(outcome.GetValueOrDefault("item", new GdDictionary()));
			notice = $"{str(item.GetValueOrDefault("name", ""))} acquired and saved for {item.GetValueOrDefault("price", 0).AsInt32()} coins.";
			shop_fx_index = !game.reduced_motion ? selected_slot : -1;
			shop_fx_t = 0.0f;
			var purchase_center = _market_slot_rect(selected_slot).GetCenter();
			var relic_tint = RARITY_COLORS.GetValueOrDefault(str(item.GetValueOrDefault("rarity", "common")), GOLD);
			_fx_page_ping(purchase_center, relic_tint, 126.0f);
			_fx_page_spend(purchase_center, item.GetValueOrDefault("price", 0).AsInt32(), 6);
		}
		else
			notice = str(outcome.GetValueOrDefault("error", ""));
	}

	protected GdArray _shop_sale_ids()
	{
		var ids = new GdArray();
		foreach (Variant artifact_value in GAME_STATE.ARTIFACTS)
		{
			var artifact = AsDictionary(artifact_value);
			if (artifact.GetValueOrDefault("price", 0).AsInt32() > 0)
				ids.Add(str(artifact.GetValueOrDefault("id", "")));
		}
		return ids;
	}

	protected GdArray _shop_sale_items()
	{
		var sale = new List<GdDictionary>();
		foreach (Variant artifact_value in GAME_STATE.ARTIFACTS)
		{
			var artifact = AsDictionary(artifact_value);
			if (artifact.GetValueOrDefault("price", 0).AsInt32() > 0)
				sale.Add(artifact);
		}
		sale.Sort((a, b) =>
		{
			var rank_a = GAME_STATE.RARITY_ORDER.IndexOf(str(a.GetValueOrDefault("rarity", "common")));
			var rank_b = GAME_STATE.RARITY_ORDER.IndexOf(str(b.GetValueOrDefault("rarity", "common")));
			if (rank_a == rank_b)
				return string.CompareOrdinal(str(a.GetValueOrDefault("name", "")), str(b.GetValueOrDefault("name", "")));
			return rank_a.CompareTo(rank_b);
		});
		var result = new GdArray();
		foreach (var artifact in sale)
			result.Add(artifact);
		return result;
	}

	protected GdDictionary _shop_rarity_counts(GdArray sale)
	{
		var counts = new GdDictionary();
		foreach (Variant rarity_value in GAME_STATE.RARITY_ORDER)
			counts[str(rarity_value)] = 0;
		foreach (Variant item_value in sale)
		{
			var item = AsDictionary(item_value);
			var rarity = str(item.GetValueOrDefault("rarity", "common"));
			counts[rarity] = counts.GetValueOrDefault(rarity, 0).AsInt32() + 1;
		}
		return counts;
	}

	protected GdArray _shop_page_items()
	{
		var sale = _shop_sale_items();
		var start = shop_page * MARKET_PAGE_SIZE;
		var end = Mathf.Min(start + MARKET_PAGE_SIZE, sale.Count);
		var page_items = new GdArray();
		for (var index = start; index < end; index++)
			page_items.Add(sale[index]);
		return page_items;
	}

	protected void _build_shop_showcases()
	{
		foreach (Variant old_showcase_value in shop_showcases)
		{
			var old_showcase = AsDictionary(old_showcase_value);
			var old_view = old_showcase.GetValueOrDefault("view", default).AsGodotObject() as Node;
			old_view?.QueueFree();
		}
		shop_showcases.Clear();
		var page_items = _shop_page_items();
		for (var tier = 0; tier < Mathf.Min(3, page_items.Count); tier++)
		{
			var view = new SubViewport();
			view.Size = new Vector2I(240, 240);
			view.OwnWorld3D = true;
			view.TransparentBg = true;
			view.RenderTargetUpdateMode = SubViewport.UpdateMode.Disabled;
			AddChild(view);
			var scene_root = new Node3D();
			view.AddChild(scene_root);
			var spin = new Node3D();
			scene_root.AddChild(spin);
			Node3D pedestal_root = null;
			var pedestal_material = new StandardMaterial3D();
			pedestal_material.AlbedoColor = new Color("1b2a31");
			pedestal_material.Roughness = 0.84f;
			pedestal_material.Metallic = 0.08f;
			pedestal_material.VertexColorUseAsAlbedo = false;
			if (PEDESTAL != null)
			{
				var instance = PEDESTAL.Instantiate();
				if (instance is Node3D plinth)
				{
					pedestal_root = plinth;
					if (plinth is MeshInstance3D plinth_mesh)
						plinth_mesh.MaterialOverride = pedestal_material;
					foreach (Node mesh_value in plinth.FindChildren("*", "MeshInstance3D", true, false))
						if (mesh_value is MeshInstance3D mesh)
							mesh.MaterialOverride = pedestal_material;
					spin.AddChild(plinth);
					var bounds = _node_bounds(plinth);
					var longest = Mathf.Max(bounds.Size.X, Mathf.Max(bounds.Size.Y, bounds.Size.Z));
					if (longest > 0.001f)
					{
						var factor = 1.7f / longest;
						plinth.Scale = Vector3.One * factor;
						bounds = _node_bounds(plinth);
						plinth.Position = new Vector3(
							plinth.Position.X - bounds.Position.X - bounds.Size.X * 0.5f,
							plinth.Position.Y - bounds.Position.Y,
							plinth.Position.Z - bounds.Position.Z - bounds.Size.Z * 0.5f);
					}
				}
			}
			var icon_quad = new MeshInstance3D();
			var quad = new QuadMesh();
			quad.Size = new Vector2(1.15f, 1.15f);
			icon_quad.Mesh = quad;
			var page_item = AsDictionary(page_items[tier]);
			var icon_id = str(page_item.GetValueOrDefault("id", ""));
			var icon_mat = new StandardMaterial3D();
			icon_mat.AlbedoTexture = _relic_icon(icon_id, ICONS["shop"]);
			icon_mat.Transparency = BaseMaterial3D.TransparencyEnum.Alpha;
			icon_mat.BillboardMode = BaseMaterial3D.BillboardModeEnum.Enabled;
			icon_quad.MaterialOverride = icon_mat;
			icon_quad.Position = new Vector3(0, 1.3f, 0);
			spin.AddChild(icon_quad);
			var camera = new Camera3D();
			camera.Position = new Vector3(0, 1.45f, 3.1f);
			camera.RotationDegrees = new Vector3(-7, 0, 0);
			camera.Fov = 45.0f;
			view.AddChild(camera);
			camera.Current = true;
			_begin_light_group(0);
			var warm = _make_omni_light(new Color("ffd9a0"), 1.3f, 4.6f, new Vector3(1.6f, 2.2f, 1.6f));
			warm.Name = "MarketWarmKey";
			view.AddChild(warm);
			var cool = _make_omni_light(new Color("7ec8de"), 0.9f, 4.4f, new Vector3(-1.7f, 2.4f, -1.2f));
			cool.Name = "MarketCoolFill";
			view.AddChild(cool);
			shop_showcases.Add(new GdDictionary
			{
				["view"] = view,
				["spin"] = spin,
				["icon_id"] = icon_id,
				["icon_material"] = icon_mat,
				["pedestal_root"] = pedestal_root,
				["pedestal_material"] = pedestal_material,
				["warm_light"] = warm,
				["cool_light"] = cool,
			});
		}
		_viewport_sync_key = "";
	}

	protected void _update_shop(float delta)
	{
		if (modal != "shop" || shop_tab != "relics")
			return;
		for (var i = 0; i < shop_showcases.Count; i++)
		{
			var showcase = AsDictionary(shop_showcases[i]);
			var spin = showcase.GetValueOrDefault("spin", default).AsGodotObject() as Node3D;
			if (spin != null && !game.reduced_motion)
			{
				var rotation = spin.Rotation;
				spin.Rotation = new Vector3(rotation.X, rotation.Y + delta * (0.5f + 0.15f * i), rotation.Z);
				var position = spin.Position;
				spin.Position = new Vector3(position.X, Mathf.Sin((float)elapsed * 1.6f + i * 2.1f) * 0.06f, position.Z);
			}
		}
	}

	protected void _update_shop_fx(float delta)
	{
		if (game.reduced_motion)
		{
			shop_fx_index = -1;
			shop_fx_t = 0.0f;
			return;
		}
		if (shop_fx_index >= 0)
		{
			shop_fx_t += delta;
			if (shop_fx_t >= 0.9f)
			{
				shop_fx_index = -1;
				shop_fx_t = 0.0f;
			}
		}
	}

	protected void _update_sparring_ready_fx()
	{
		if (game == null)
			return;
		game._ensure_sparring();
		for (var i = 0; i < GAME_STATE.SPARRING_SLOT_COSTS.Count; i++)
		{
			var ready = game.sparring_ready(i);
			var was_ready = sparring_ready_seen.GetValueOrDefault(i, ready).AsBool();
			if (ready && !was_ready && modal == "sparring")
			{
				var center = _sparring_slot_rect(i).GetCenter();
				if (!game.reduced_motion)
					_fx_page_reward(center, GOLD, "gold");
				if (fx != null)
					fx.FloatText(_page_fx_pos(center), "DRILL READY", GOLD, 15);
			}
			sparring_ready_seen[i] = ready;
		}
	}

	protected void _build_summon_portal_viewport()
	{
		if (summon_viewport != null)
			return;
		summon_viewport = new SubViewport();
		_viewport_sync_key = "";
		summon_viewport.Size = SUMMON_PORTAL_VIEWPORT_SIZE;
		summon_viewport.TransparentBg = true;
		summon_viewport.RenderTargetUpdateMode = SubViewport.UpdateMode.Disabled;
		AddChild(summon_viewport);
		summon_portal_viewport_root = new Node2D();
		summon_portal_viewport_root.Name = "SummonApertureEffects";
		summon_viewport.AddChild(summon_portal_viewport_root);

		var shaft = new Sprite2D();
		shaft.Name = "ApertureLightShaft2D";
		shaft.Texture = LIGHT_SHAFT;
		shaft.Position = new Vector2(260.0f, 260.0f);
		shaft.Scale = new Vector2(0.36f, 0.56f);
		shaft.Modulate = new Color("a7d5d0", 0.07f);
		summon_portal_viewport_root.AddChild(shaft);

		summon_portal_glow = new Sprite2D();
		summon_portal_glow.Name = "ApertureAura2D";
		summon_portal_glow.Position = SUMMON_PORTAL_VIEW_CENTER;
		summon_portal_glow.Scale = Vector2.One * 0.52f;
		summon_portal_viewport_root.AddChild(summon_portal_glow);

		summon_portal_surface = new ColorRect();
		summon_portal_surface.Name = "IntegratedApertureFlow";
		summon_portal_surface.Position = Vector2.Zero;
		summon_portal_surface.Size = new Vector2(SUMMON_PORTAL_VIEWPORT_SIZE);
		summon_portal_surface.MouseFilter = Control.MouseFilterEnum.Ignore;
		summon_portal_surface_material = new ShaderMaterial();
		summon_portal_surface_material.Shader = SUMMON_APERTURE_SHADER;
		summon_portal_surface.Material = summon_portal_surface_material;
		summon_portal_viewport_root.AddChild(summon_portal_surface);

		summon_portal_bloom = new Sprite2D();
		summon_portal_bloom.Name = "ApertureEmissiveBloom2D";
		summon_portal_bloom.Centered = true;
		summon_portal_bloom.Texture = WORLD_LIGHT;
		var bloom_material = new CanvasItemMaterial();
		bloom_material.BlendMode = CanvasItemMaterial.BlendModeEnum.Add;
		summon_portal_bloom.Material = bloom_material;
		summon_portal_bloom.Position = SUMMON_PORTAL_VIEW_CENTER;
		summon_portal_bloom.Scale = Vector2.One * 2.3f;
		summon_portal_bloom.Modulate = new Color("8bd5ef", 0.08f);
		summon_portal_viewport_root.AddChild(summon_portal_bloom);

		for (var i = 0; i < 3; i++)
		{
			var ring = new Sprite2D();
			ring.Name = $"PortalOrbitSprite_{i}";
			ring.Centered = true;
			ring.Texture = FX_RING;
			ring.Position = SUMMON_PORTAL_VIEW_CENTER;
			ring.Scale = Vector2.One * (0.30f + i * 0.035f);
			ring.Modulate = new Color("78ce9b", 0.18f);
			summon_portal_rings.Add(ring);
			summon_portal_viewport_root.AddChild(ring);
		}
		for (var i = 0; i < 24; i++)
		{
			var mote = new Sprite2D();
			mote.Name = $"PortalMoteSprite_{i:00}";
			mote.Centered = true;
			mote.Texture = FX_SPARK;
			mote.Scale = Vector2.One * 0.055f;
			mote.Modulate = new Color("78ce9b", 0.2f);
			mote.Visible = false;
			summon_portal_particles.Add(mote);
			summon_portal_viewport_root.AddChild(mote);
		}
		_apply_summon_portal_profile();
		_update_summon_portal(0.0f);
	}

	// UNVERIFIED PORT of scripts/desktop.gd
	// Source: lines 1,061–1,116 of 12,431 (deferred into D20)
	// Chunk: D20-deferred-1
	// Gaps: Godot process override/cursor APIs, native extension calls, delta conversions, and lifecycle ordering remain unverified.
	public override void _Process(double delta)
	{
		base._Process(delta);
		_controller_update_repeat((float)delta);
		_poll_async_textures();
		if (opening_intro_active)
		{
			_process_opening_intro(delta);
			MouseDefaultCursorShape = _is_interactive(GetLocalMousePosition()) ? CursorShape.PointingHand : CursorShape.Arrow;
			QueueRedraw();
			return;
		}
		if (modal == "" && world_atlas_viewport == null)
			_build_world_atlas_viewport();
		if (fx != null)
			Position = fx.ShakeOffset();
		_coin_roll((float)delta);
		_atmos_t += delta;
		if (native_impact != null)
			native_impact.Call("advance", delta);
		_update_summon((float)delta);
		_update_battle_arena((float)delta);
		_update_battle_fx();
		_expire_battle_fx_state();
		_update_nav_slab((float)delta);
		_update_bg_pan((float)delta);
		_update_world_atlas_motion();
		_update_results((float)delta);
		_update_town((float)delta);
		_update_arena((float)delta);
		_update_shop((float)delta);
		_update_shop_fx((float)delta);
		_update_sparring_ready_fx();
		if (game.reduced_motion && !dragging && !Mathf.IsEqualApprox(world_offset, target_offset))
		{
			world_offset = target_offset;
			QueueRedraw();
		}
		if (transition_active)
		{
			transition_elapsed = Math.Min(transition_elapsed + delta, transition_duration);
			if (!transition_switched && transition_elapsed >= transition_duration * 0.5)
			{
				modal = transition_destination;
				transition_switched = true;
			}
			if (transition_elapsed >= transition_duration)
				transition_active = false;
		}
		if (campaign_zoom_active)
		{
			campaign_zoom_elapsed = Math.Min(campaign_zoom_elapsed + delta, CAMPAIGN_ZOOM_DURATION);
			if (campaign_zoom_elapsed >= CAMPAIGN_ZOOM_DURATION)
			{
				campaign_zoom_active = false;
				if (!campaign_zooming_in)
				{
					campaign_biome_open = false;
					campaign_selected_biome = -1;
					campaign_hover_biome = -1;
				}
			}
		}
		if (modal == "campaign")
			_campaign_update_hover(GetLocalMousePosition() - PAGE_CENTER_OFFSET);
		_sync_viewport_updates();
		MouseDefaultCursorShape = _is_interactive(GetLocalMousePosition()) ? CursorShape.PointingHand : CursorShape.Arrow;
		if (!game.reduced_motion || campaign_zoom_active)
			QueueRedraw();
	}

	// UNVERIFIED PORT of scripts/desktop.gd
	// Source: lines 7,846–7,915 of 12,431 (deferred into D20)
	// Chunk: D20-deferred-2
	// Gaps: Godot input event/enumeration mappings, event acceptance semantics, and inherited Control behavior remain unverified.
	public override void _GuiInput(InputEvent @event)
	{
		if (transition_active)
		{
			AcceptEvent();
			return;
		}
		if (history_open && @event is InputEventMouseButton wheel && wheel.Pressed
			&& (wheel.ButtonIndex == MouseButton.WheelUp || wheel.ButtonIndex == MouseButton.WheelDown))
		{
			_history_scroll(wheel.ButtonIndex == MouseButton.WheelUp ? 1 : -1);
			AcceptEvent();
			return;
		}
		if (@event is InputEventMouseButton mouse_button && mouse_button.ButtonIndex == MouseButton.Left)
		{
			if (mouse_button.Pressed)
				_desktop_down(mouse_button.Position);
			else
				_desktop_up(mouse_button.Position);
			AcceptEvent();
		}
		else if (@event is InputEventMouseMotion mouse_motion)
		{
			if (dragging)
			{
				_desktop_move(mouse_motion.Position);
				AcceptEvent();
			}
			else
			{
				var redraw_hover = game.reduced_motion;
				if (shell_keyboard_focus)
				{
					shell_keyboard_focus = false;
					redraw_hover = true;
				}
				if (shell_focus_return_valid)
				{
					shell_focus_return_valid = false;
					redraw_hover = true;
				}
				if (more_menu_keyboard_focus)
				{
					more_menu_keyboard_focus = false;
					redraw_hover = true;
				}
				if (audio_keyboard_focus)
				{
					audio_keyboard_focus = false;
					redraw_hover = true;
				}
				if (card_info_keyboard_focus)
				{
					card_info_keyboard_focus = false;
					card_info_focus_return_valid = false;
					redraw_hover = true;
				}
				if (retreat_keyboard_focus)
				{
					retreat_keyboard_focus = false;
					redraw_hover = true;
				}
				if (results_keyboard_focus)
				{
					results_keyboard_focus = false;
					redraw_hover = true;
				}
				if (sparring_info_keyboard_focus)
				{
					sparring_info_keyboard_focus = false;
					redraw_hover = true;
				}
				if (sparring_picker_keyboard_focus)
				{
					sparring_picker_keyboard_focus = false;
					sparring_picker_focus_index = 0;
					redraw_hover = true;
				}
				if (summon_pool_keyboard_focus)
				{
					summon_pool_keyboard_focus = false;
					redraw_hover = true;
				}
				if (summon_results_keyboard_focus)
				{
					summon_results_keyboard_focus = false;
					redraw_hover = true;
				}
				if (redraw_hover)
					QueueRedraw();
			}
		}
		else if (@event is InputEventScreenTouch screen_touch)
		{
			if (screen_touch.Pressed && active_touch == -1)
			{
				active_touch = screen_touch.Index;
				_desktop_down(screen_touch.Position);
			}
			else if (!screen_touch.Pressed && screen_touch.Index == active_touch)
			{
				_desktop_up(screen_touch.Position);
				active_touch = -1;
			}
			AcceptEvent();
		}
		else if (@event is InputEventScreenDrag screen_drag && screen_drag.Index == active_touch)
		{
			_desktop_move(screen_drag.Position);
			AcceptEvent();
		}
	}
}
