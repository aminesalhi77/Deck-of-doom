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
const BATTLE_BACKDROP = preload("res://assets/production/battle/battle-backdrop-source.png")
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
const PORTAL_VORTEX_SHADER = preload("res://shaders/portal_vortex.gdshader")
const PORTAL_ARCH = preload("res://assets/production/models/summon-portal-arch.glb")
const SUMMON_CORE = preload("res://assets/production/models/summon-core.glb")
const DOOM_CHEST = preload("res://assets/production/models/doom-chest.glb")
const BUTTON_PRIMARY_PRESSED = preload("res://assets/ui/buttons/primary-pressed.png")
const BUTTON_SECONDARY_PRESSED = preload("res://assets/ui/buttons/secondary-pressed.png")
const CHEST_CLOSED = preload("res://assets/production/fx/chest-closed.png")
const CHEST_OPEN = preload("res://assets/production/fx/chest-open.png")
const MEDALS = {
	"bronze": preload("res://assets/ui/medals/medal-bronze.png"),
	"silver": preload("res://assets/ui/medals/medal-silver.png"),
	"gold": preload("res://assets/ui/medals/medal-gold.png"),
}
const TOWN_HALL = preload("res://assets/production/town/town-hall-source.png")
const VAULT_BG = preload("res://assets/production/vault/vault-backdrop-source.png")
const CAMPAIGN_ATLAS = preload("res://assets/production/campaign/ashen-road-biome-atlas-clean.png")
const FX_STAR_RAYS = preload("res://assets/production/fx/fx-star-rays.png")
const RECORDS_MEDALLION = preload("res://assets/production/models/records-medallion.glb")
const ARENA_BG = preload("res://assets/production/arena/arena-source.png")
const ARENA_TOTEM = preload("res://assets/production/models/arena-totem.glb")
const SHOP_FRONT = preload("res://assets/production/shop/shop-front-source.png")
const SPARRING_YARD = preload("res://assets/production/sparring/sparring-yard-source.png")
const STORE_FRONT = preload("res://assets/production/store/store-front-source.png")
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
	"campaign": preload("res://assets/production/navigation/ready/icon-campaign.png"),
	"deck": preload("res://assets/production/navigation/ready/icon-deck.png"),
	"summon": preload("res://assets/ui/icons/summon.png"),
	"sparring": preload("res://assets/ui/icons/forge.png"),
	"shop": preload("res://assets/ui/icons/shop.png"),
	"inventory": preload("res://assets/production/navigation/ready/icon-inventory.png"),
}
const DECK_TABLE = preload("res://assets/production/deck/deck-table-v2-source.png")
const SUMMON_CHAMBER = preload("res://assets/production/summon/summon-chamber-source.png")
const SUMMON_CIRCLE = preload("res://assets/production/summon/summon-circle.png")
const FX_RING = preload("res://assets/production/fx/fx-ring.png")
const FX_SPARK = preload("res://assets/production/fx/fx-spark.png")
const LIGHT_SHAFT = preload("res://assets/production/fx/light-shaft.png")
const LOCK_ICON = preload("res://assets/ui/icons/locked.png")
const BUTTON_PRIMARY = preload("res://assets/ui/buttons/primary.png")
const BUTTON_PRIMARY_HOVER = preload("res://assets/ui/buttons/primary-hover.png")
const BUTTON_SECONDARY = preload("res://assets/ui/buttons/secondary.png")
const BUTTON_SECONDARY_HOVER = preload("res://assets/ui/buttons/secondary-hover.png")
const RELIC_ICONS = {
	"ash_blade": preload("res://assets/production/equipment/ash_blade.png"),
	"ward_plate": preload("res://assets/production/equipment/ward_plate.png"),
	"rune_seal": preload("res://assets/production/equipment/rune_seal.png"),
	"ember_idol": preload("res://assets/production/equipment/ember_idol.png"),
	"tide_charm": preload("res://assets/production/equipment/tide_charm.png"),
	"grave_bell": preload("res://assets/production/equipment/grave_bell.png"),
	"volt_scepter": preload("res://assets/production/equipment/volt_scepter.png"),
	"thunder_wrap": preload("res://assets/production/equipment/thunder_wrap.png"),
	"tempest_crown": preload("res://assets/production/equipment/tempest_crown.png"),
	"venom_fang": preload("res://assets/production/equipment/venom_fang.png"),
	"mire_cloak": preload("res://assets/production/equipment/mire_cloak.png"),
	"miasma_urn": preload("res://assets/production/equipment/miasma_urn.png"),
	"dawn_edge": preload("res://assets/production/equipment/dawn_edge.png"),
	"solar_amulet": preload("res://assets/production/equipment/solar_amulet.png"),
	"pyre_crown": preload("res://assets/production/equipment/pyre_crown.png"),
	"ember_gauntlet": preload("res://assets/production/equipment/ember_gauntlet.png"),
	"aegis_plate": preload("res://assets/production/equipment/aegis_plate.png"),
	"bastion_charm": preload("res://assets/production/equipment/bastion_charm.png"),
	"mirror_shield": preload("res://assets/production/equipment/mirror_shield.png"),
	"warden_oath": preload("res://assets/production/equipment/warden_oath.png"),
	"dawn_talisman": preload("res://assets/production/equipment/dawn_talisman.png"),
	"judgment_eye": preload("res://assets/production/equipment/judgment_eye.png"),
	"martyr_sigil": preload("res://assets/production/equipment/martyr_sigil.png"),
	"bone_idol": preload("res://assets/production/equipment/bone_idol.png"),
	"reaver_claw": preload("res://assets/production/equipment/reaver_claw.png"),
	"soulchain": preload("res://assets/production/equipment/soulchain.png"),
	"ice_wrap": preload("res://assets/production/equipment/ice_wrap.png"),
	"frostbite_edge": preload("res://assets/production/equipment/frostbite_edge.png"),
	"glacier_crown": preload("res://assets/production/equipment/glacier_crown.png"),
	"splinter_dagger": preload("res://assets/production/equipment/splinter_dagger.png"),
	"crystal_lance": preload("res://assets/production/equipment/crystal_lance.png"),
	"shatter_axe": preload("res://assets/production/equipment/shatter_axe.png"),
	"rally_horn": preload("res://assets/production/equipment/rally_horn.png"),
	"frenzy_axe": preload("res://assets/production/equipment/frenzy_axe.png"),
	"blood_oath_ring": preload("res://assets/production/equipment/blood_oath_ring.png"),
	"shadow_boots": preload("res://assets/production/equipment/shadow_boots.png"),
	"night_veil": preload("res://assets/production/equipment/night_veil.png"),
	"wraith_shroud": preload("res://assets/production/equipment/wraith_shroud.png"),
	"thorn_gauntlets": preload("res://assets/production/equipment/thorn_gauntlets.png"),
	"briar_armor": preload("res://assets/production/equipment/briar_armor.png"),
	"bramble_helm": preload("res://assets/production/equipment/bramble_helm.png"),
	"storm_ring": preload("res://assets/production/equipment/storm_ring.png"),
	"voltaic_orb": preload("res://assets/production/equipment/voltaic_orb.png"),
	"stormcaller_idol": preload("res://assets/production/equipment/stormcaller_idol.png"),
	"soul_pendant": preload("res://assets/production/equipment/soul_pendant.png"),
	"soul_scythe": preload("res://assets/production/equipment/soul_scythe.png"),
	"headsman_hood": preload("res://assets/production/equipment/headsman_hood.png"),
	"purge_censer": preload("res://assets/production/equipment/purge_censer.png"),
	"sanctified_flask": preload("res://assets/production/equipment/sanctified_flask.png"),
	"absolution_chalice": preload("res://assets/production/equipment/absolution_chalice.png"),
	"prayer_beads": preload("res://assets/production/equipment/prayer_beads.png"),
	"mending_robe": preload("res://assets/production/equipment/mending_robe.png"),
	"serenity_stone": preload("res://assets/production/equipment/serenity_stone.png"),
	"everflame_heart": preload("res://assets/production/equipment/everflame_heart.png"),
	"ankh_relic": preload("res://assets/production/equipment/ankh_relic.png"),
	"ruin_maul": preload("res://assets/production/equipment/ruin_maul.png"),
	"reckless_blade": preload("res://assets/production/equipment/reckless_blade.png"),
	"war_banner": preload("res://assets/production/equipment/war_banner.png"),
	"champion_greaves": preload("res://assets/production/equipment/champion_greaves.png"),
	"bone_flute": preload("res://assets/production/equipment/bone_flute.png"),
	"war_drum": preload("res://assets/production/equipment/war_drum.png"),
	"sealing_knife": preload("res://assets/production/equipment/sealing_knife.png"),
	"dispel_glyph": preload("res://assets/production/equipment/dispel_glyph.png"),
	"rebirth_bracelet": preload("res://assets/production/equipment/rebirth_bracelet.png"),
	"pilgrim_staff": preload("res://assets/production/equipment/pilgrim_staff.png"),
	"charge_boots": preload("res://assets/production/equipment/charge_boots.png"),
	"siege_pauldron": preload("res://assets/production/equipment/siege_pauldron.png"),
	"duelist_bracelet": preload("res://assets/production/equipment/duelist_bracelet.png"),
	"deathless_banner": preload("res://assets/production/equipment/deathless_banner.png"),
	"death_mask": preload("res://assets/production/equipment/death_mask.png"),
	"legion_tome": preload("res://assets/production/equipment/legion_tome.png"),
	"severing_belt": preload("res://assets/production/equipment/severing_belt.png"),
	"dispel_scroll": preload("res://assets/production/equipment/dispel_scroll.png"),
}
const WORLD_WILDS = preload("res://assets/production/world/wilds-panel.png")
const WORLD_SETTLEMENT = preload("res://assets/production/world/settlement-leading-fade.png")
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
const AUDIO_SETTINGS_BUTTON = Rect2(1738, 985, 132, 64)
const OPENING_SKIP_RECT := Rect2(1722, 72, 158, 48)
const OPENING_BEGIN_RECT := Rect2(770, 790, 380, 66)
const OPENING_TITLE_START := 7.8
const OPENING_BEGIN_START := 10.0
const OPENING_TOTAL_TIME := 13.4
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
const AUDIO_SETTINGS_PANEL = Rect2(1300, 500, 570, 430)
const AUDIO_CLOSE_BUTTON = Rect2(1818, 516, 34, 34)
const AUDIO_MUTE_BUTTON = Rect2(1340, 585, 490, 52)
const AUDIO_MUSIC_TRACK = Rect2(1455, 698, 330, 8)
const AUDIO_MUSIC_HIT = Rect2(1440, 680, 360, 44)
const AUDIO_SFX_TRACK = Rect2(1455, 788, 330, 8)
const AUDIO_SFX_HIT = Rect2(1440, 770, 360, 44)
const AUDIO_TEST_BUTTON = Rect2(1340, 850, 220, 48)
const AUDIO_DONE_BUTTON = Rect2(1600, 850, 230, 48)

const WORLD_VIEW = Rect2(45, 126, 1395, 828)
const CAMPAIGN_MAP_VIEW := Rect2(305, 278, 1120, 660)
const CAMPAIGN_DETAIL_PANEL := Rect2(1450, 278, 420, 660)
const CAMPAIGN_REGION_HEIGHT := 690.0
const CAMPAIGN_MAP_TOP := 24.0
const CAMPAIGN_ENTER_RECT := Rect2(1485, 737, 350, 48)
const CAMPAIGN_EVENT_AID_RECT := Rect2(1485, 737, 170, 48)
const CAMPAIGN_EVENT_TOLL_RECT := Rect2(1665, 737, 170, 48)
const CAMPAIGN_FRONTIER_RECT := Rect2(1485, 794, 350, 42)
const CAMPAIGN_EDIT_DECK_RECT := Rect2(1485, 845, 350, 42)
const CAMPAIGN_NODE_RADIUS := 34.0
const CAMPAIGN_KIND_LABELS := {
	"battle": "BATTLE", "elite": "ELITE BATTLE", "event": "TRAVEL EVENT",
	"treasure": "TREASURE CACHE", "rest": "REST STOP", "boss": "BIOME GUARDIAN",
}
const NAV_ITEMS = [
	{"id": "", "name": "WORLD", "icon": "town", "key": "1"},
	{"id": "campaign", "name": "CAMPAIGN", "icon": "campaign", "key": "2"},
	{"id": "deck", "name": "DECK", "icon": "deck", "key": "3"},
	{"id": "summon", "name": "SUMMON", "icon": "summon", "key": "4"},
	{"id": "shop", "name": "MARKET", "icon": "shop", "key": "5"},
	{"id": "inventory", "name": "ARTIFACTS", "icon": "inventory", "key": "6"},
]
const WORLD_PLACES = [
	{"id": "treasure", "label": "TREASURE TOWER", "pos": Vector2(200, 165), "page": 0},
	{"id": "dungeon", "label": "DUNGEONS", "pos": Vector2(915, 165), "page": 0},
	{"id": "campaign", "label": "CAMPAIGN", "pos": Vector2(565, 365), "page": 0},
	{"id": "arena", "label": "ARENA", "pos": Vector2(235, 618), "page": 0},
	{"id": "quests", "label": "QUESTS", "pos": Vector2(900, 618), "page": 0},
	{"id": "town", "label": "TOWN HALL", "pos": Vector2(200, 165), "page": 1},
	{"id": "guild", "label": "GUILD", "pos": Vector2(915, 165), "page": 1},
	{"id": "forge", "label": "FORGE", "pos": Vector2(335, 380), "page": 1},
	{"id": "alchemist", "label": "ALCHEMIST", "pos": Vector2(800, 380), "page": 1},
	{"id": "sparring", "label": "SPARRING PIT", "pos": Vector2(235, 618), "page": 1},
	{"id": "shop", "label": "MARKET", "pos": Vector2(900, 618), "page": 1},
]
const PAGE_CENTER_OFFSET := Vector2(-130, 0)
var page_draw_active := false
var native_impact: Object
var desktop_message := ""
var confirm_retreat := false
var pending_route := ""
var history_open := false
var battle_guide_open := false
# Deck screen state
var deck_filter := "all"
var deck_page := 0
var deck_focus := ""
# Card info window (BDe CardInfoPopUp + SkillInfoPopUp + ArtifactInfoPopUp).
var card_info_open := false
var card_info_id := ""
var card_info_skill := false
var card_info_artifact := ""
var card_info_artifact_page := 0
# Summon presentation state: commits live in game_state; this only plays receipts.
const SUMMON_CHANNEL_TIME := 0.9
const SUMMON_FLASH_TIME := 0.25
const SUMMON_REVEAL_STEP := 0.12
const SUMMON_SHOCK_TIME := 0.55
const SUMMON_FLY_TIME := 0.45
var summon_phase := "idle"
var summon_phase_t := 0.0
var summon_banner := "verdant"          # selected sigil banner (pass-10 C)
var sparring_pick := -1                 # slot awaiting a unit choice (-1 = closed)
var sparring_info := -1                  # slot info popup open (BDe UpgradeSlotPopUp)
var sparring_ready_seen: Dictionary = {} # transition-only ready notices; presentation, not game state

const ELEMENT_TINTS := {"fire": "f2766b", "frost": "8fc6e8", "lightning": "f2d479", "poison": "9fd18a"}
# Batch-1 starter portraits (ART_DIRECTION.md): BDe-style busts, wired with
# an aspect-cover draw so vertical art never squashes in wide wells.
const HOLLOW_PORTRAIT := preload("res://assets/cards/portraits/hollow.png")
const UNIT_PORTRAITS := {
	"wayfarer": preload("res://assets/production/units/wayfarer.png"),
	"warden": preload("res://assets/production/units/warden.png"),
	"guard": preload("res://assets/production/units/guard.png"),
	"scout": preload("res://assets/production/units/scout.png"),
	"archer": preload("res://assets/production/units/archer.png"),
	"lancer": preload("res://assets/production/units/lancer.png"),
	"slinger": preload("res://assets/production/units/slinger.png"),
	"veteran": preload("res://assets/production/units/veteran.png"),
	"bowyer": preload("res://assets/production/units/bowyer.png"),
	# Family variants: same archetype, element palette swap (batch 2).
	"ember_scout": preload("res://assets/production/units/ember_scout.png"),
	"frost_archer": preload("res://assets/production/units/frost_archer.png"),
	"storm_slinger": preload("res://assets/production/units/storm_slinger.png"),
	"grave_lancer": preload("res://assets/production/units/grave_lancer.png"),
	# Full element spread (batch 2b): remaining family members.
	"storm_archer": preload("res://assets/production/units/storm_archer.png"),
	"venom_archer": preload("res://assets/production/units/venom_archer.png"),
	"storm_scout": preload("res://assets/production/units/storm_scout.png"),
	"venom_scout": preload("res://assets/production/units/venom_scout.png"),
	"cinder_slinger": preload("res://assets/production/units/cinder_slinger.png"),
	"frost_slinger": preload("res://assets/production/units/frost_slinger.png"),
	"ember_lancer": preload("res://assets/production/units/ember_lancer.png"),
	"storm_lancer": preload("res://assets/production/units/storm_lancer.png"),
	# Summon creatures (batch 3).
	"clockwork_sentry": preload("res://assets/production/units/clockwork_sentry.png"),
	"thorn_beast": preload("res://assets/production/units/thorn_beast.png"),
	"tide_wraith": preload("res://assets/production/units/tide_wraith.png"),
	"grave_choir": preload("res://assets/production/units/grave_choir.png"),
	"ash_colossus": preload("res://assets/production/units/ash_colossus.png"),
	# Roster expansion (batch 4).
	"mire_toad": preload("res://assets/production/units/mire_toad.png"),
	"spark_sprite": preload("res://assets/production/units/spark_sprite.png"),
	"ember_fox": preload("res://assets/production/units/ember_fox.png"),
	"iron_scarecrow": preload("res://assets/production/units/iron_scarecrow.png"),
	"frost_finback": preload("res://assets/production/units/frost_finback.png"),
	"glacier_rhino": preload("res://assets/production/units/glacier_rhino.png"),
	"sandwyrm": preload("res://assets/production/units/sandwyrm.png"),
	"grimoire_wisp": preload("res://assets/production/units/grimoire_wisp.png"),
	"obsidian_panther": preload("res://assets/production/units/obsidian_panther.png"),
	# Batch 4b: first units that had no art at all (sentinel, hunter)
	# plus eight more roster members.
	"sentinel": preload("res://assets/production/units/sentinel.png"),
	"hunter": preload("res://assets/production/units/hunter.png"),
	"crystal_archon": preload("res://assets/production/units/crystal_archon.png"),
	"storm_ram": preload("res://assets/production/units/storm_ram.png"),
	"frost_mammoth": preload("res://assets/production/units/frost_mammoth.png"),
	"ember_stag": preload("res://assets/production/units/ember_stag.png"),
	"pumpkin_brute": preload("res://assets/production/units/pumpkin_brute.png"),
	# Unique replacements + new units (collisions with BDe roster removed).
	"mire_hog": preload("res://assets/production/units/mire_hog.png"),
	"iron_pangolin": preload("res://assets/production/units/iron_pangolin.png"),
	"murk_octopus": preload("res://assets/production/units/murk_octopus.png"),
	"flame_moth": preload("res://assets/production/units/flame_moth.png"),
	"volt_jelly": preload("res://assets/production/units/volt_jelly.png"),
	"pyre_phoenix": preload("res://assets/production/units/pyre_phoenix.png"),
	"gloom_mole": preload("res://assets/production/units/gloom_mole.png"),
	"aurora_owl": preload("res://assets/production/units/aurora_owl.png"),
	"cactus_brute": preload("res://assets/production/units/cactus_brute.png"),
	"ember_crab": preload("res://assets/production/units/ember_crab.png"),
	# Mythical/legendary creatures (batch 6).
	"mossback": preload("res://assets/production/units/mossback.png"),
	"crimson_shogun": preload("res://assets/production/units/crimson_shogun.png"),
	"cinder_tyrant": preload("res://assets/production/units/cinder_tyrant.png"),
	"gorehorn": preload("res://assets/production/units/gorehorn.png"),
	"stonegaze": preload("res://assets/production/units/stonegaze.png"),
	"omen_hound": preload("res://assets/production/units/omen_hound.png"),
	"dust_sultan": preload("res://assets/production/units/dust_sultan.png"),
	"howl_spectre": preload("res://assets/production/units/howl_spectre.png"),
	"antler_wraith": preload("res://assets/production/units/antler_wraith.png"),
	"storm_talon": preload("res://assets/production/units/storm_talon.png"),
	# Mythical batch 2.
	"oculus_titan": preload("res://assets/production/units/oculus_titan.png"),
	"primordial_ooze": preload("res://assets/production/units/primordial_ooze.png"),
	"grave_jackal": preload("res://assets/production/units/grave_jackal.png"),
	"shade_stalker": preload("res://assets/production/units/shade_stalker.png"),
	"graveforged": preload("res://assets/production/units/graveforged.png"),
	"glimmerfae": preload("res://assets/production/units/glimmerfae.png"),
	"sunwing_gryphon": preload("res://assets/production/units/sunwing_gryphon.png"),
	"dawnwing_seraph": preload("res://assets/production/units/dawnwing_seraph.png"),
	"piper_satyr": preload("res://assets/production/units/piper_satyr.png"),
	"thunderhead": preload("res://assets/production/units/thunderhead.png"),
	# International mythology batch.
	"crypt_djinn": preload("res://assets/production/units/crypt_djinn.png"),
	"pazuzu": preload("res://assets/production/units/pazuzu.png"),
	"rakshasa": preload("res://assets/production/units/rakshasa.png"),
	"ammit": preload("res://assets/production/units/ammit.png"),
	"bunyip": preload("res://assets/production/units/bunyip.png"),
	"taotie": preload("res://assets/production/units/taotie.png"),
	"kikimora": preload("res://assets/production/units/kikimora.png"),
	"lamassu": preload("res://assets/production/units/lamassu.png"),
	"popobawa": preload("res://assets/production/units/popobawa.png"),
	# Balance batch.
	"crimson_dragon": preload("res://assets/production/units/crimson_dragon.png"),
	"celestial_loong": preload("res://assets/production/units/celestial_loong.png"),
	"monkey_king": preload("res://assets/production/units/monkey_king.png"),
	"yurei": preload("res://assets/production/units/yurei.png"),
	"leviathan": preload("res://assets/production/units/leviathan.png"),
	"trench_stalker": preload("res://assets/production/units/trench_stalker.png"),
	"gargoyle": preload("res://assets/production/units/gargoyle.png"),
	"springheeled": preload("res://assets/production/units/springheeled.png"),
	"drowned_prophet": preload("res://assets/production/units/drowned_prophet.png"),
	"dune_wight": preload("res://assets/production/units/dune_wight.png"),
	# Human portraits batch.
	"ember_shaolin": preload("res://assets/production/units/ember_shaolin.png"),
	"frost_shaolin": preload("res://assets/production/units/frost_shaolin.png"),
	"venom_shaolin": preload("res://assets/production/units/venom_shaolin.png"),
	"storm_shaolin": preload("res://assets/production/units/storm_shaolin.png"),
	"veiled_fist": preload("res://assets/production/units/veiled_fist.png"),
	"night_arrow": preload("res://assets/production/units/night_arrow.png"),
	"noh_mask": preload("res://assets/production/units/noh_mask.png"),
	"veiled_lance": preload("res://assets/production/units/veiled_lance.png"),
	"crown_bannerman": preload("res://assets/production/units/crown_bannerman.png"),
	"crossbow_captain": preload("res://assets/production/units/crossbow_captain.png"),
	# User-requested characters (phase 1) + hero card.
	"yellow_mustache": preload("res://assets/production/units/yellow_mustache.png"),
	"sightless_sage": preload("res://assets/production/units/sightless_sage.png"),
	"salt_reaver": preload("res://assets/production/units/salt_reaver.png"),
	"mirage_blade": preload("res://assets/production/units/mirage_blade.png"),
	"dark_knight": preload("res://assets/production/units/dark_knight.png"),
	# Phase 2: least-populated categories.
	"coral_revenant": preload("res://assets/production/units/coral_revenant.png"),
	"umbral_devourer": preload("res://assets/production/units/umbral_devourer.png"),
	"fen_knight": preload("res://assets/production/units/fen_knight.png"),
	"dune_bandit": preload("res://assets/production/units/dune_bandit.png"),
	# Balance batch.
	"hadal_eel": preload("res://assets/production/units/hadal_eel.png"),
	"drowned_colossus": preload("res://assets/production/units/drowned_colossus.png"),
	"carrion_baron": preload("res://assets/production/units/carrion_baron.png"),
	"fossil_knight": preload("res://assets/production/units/fossil_knight.png"),
	"bog_body": preload("res://assets/production/units/bog_body.png"),
	"leech_mother": preload("res://assets/production/units/leech_mother.png"),
	"moray_titan": preload("res://assets/production/units/moray_titan.png"),
	"hull_horror": preload("res://assets/production/units/hull_horror.png"),
	"sulfur_fiend": preload("res://assets/production/units/sulfur_fiend.png"),
	# Cultural legend heroes.
	"hannibal": preload("res://assets/production/units/hannibal.png"),
	"dido": preload("res://assets/production/units/dido.png"),
	"davy_jones": preload("res://assets/production/units/davy_jones.png"),
	"leonidas": preload("res://assets/production/units/leonidas.png"),
	"joan_of_arc": preload("res://assets/production/units/joan_of_arc.png"),
	"genghis_khan": preload("res://assets/production/units/genghis_khan.png"),
	"sinbad": preload("res://assets/production/units/sinbad.png"),
	"la_llorona": preload("res://assets/production/units/la_llorona.png"),
	"cuchulainn": preload("res://assets/production/units/cuchulainn.png"),
	# Cultural heroes wave 2 (+ thor portrait from the deferred turn).
	"al_kahina": preload("res://assets/production/units/al_kahina.png"),
	"ah_puch": preload("res://assets/production/units/ah_puch.png"),
	"yama": preload("res://assets/production/units/yama.png"),
	"persephone": preload("res://assets/production/units/persephone.png"),
	"sango": preload("res://assets/production/units/sango.png"),
	"mansa_musa": preload("res://assets/production/units/mansa_musa.png"),
	# Category heroes wave: DEEP and FEN.
	"scylla": preload("res://assets/production/units/scylla.png"),
	"dagon": preload("res://assets/production/units/dagon.png"),
	"abzu": preload("res://assets/production/units/abzu.png"),
	"jormungandr": preload("res://assets/production/units/jormungandr.png"),
	"abyss_phantom": preload("res://assets/production/units/abyss_phantom.png"),
	"kelpie": preload("res://assets/production/units/kelpie.png"),
	"jorogumo": preload("res://assets/production/units/jorogumo.png"),
	"bog_queen": preload("res://assets/production/units/bog_queen.png"),
	"wisp_sovereign": preload("res://assets/production/units/wisp_sovereign.png"),
	"sluagh": preload("res://assets/production/units/sluagh.png"),
	# Category heroes wave: GROVE, SPIRE, SANCTUM (+ thor portrait retry).
	"wendigo": preload("res://assets/production/units/wendigo.png"),
	"hyakume": preload("res://assets/production/units/hyakume.png"),
	"griffin": preload("res://assets/production/units/griffin.png"),
	"quetzalcoatl": preload("res://assets/production/units/quetzalcoatl.png"),
	"anubis": preload("res://assets/production/units/anubis.png"),
	"kali": preload("res://assets/production/units/kali.png"),
	"dangun": preload("res://assets/production/units/dangun.png"),
	"ash_hyena": preload("res://assets/production/units/ash_hyena.png"),
	"plague_beak": preload("res://assets/production/units/plague_beak.png"),
	"totem_warden": preload("res://assets/production/units/totem_warden.png"),
	"sand_vulture": preload("res://assets/production/units/sand_vulture.png"),
	"spore_hag": preload("res://assets/production/units/spore_hag.png"),
	"thor": preload("res://assets/production/units/thor.png"),
	"ifrit": preload("res://assets/production/units/ifrit.png"),
	"zahhak": preload("res://assets/production/units/zahhak.png"),
	"kupe": preload("res://assets/production/units/kupe.png"),
	"gilgamesh": preload("res://assets/production/units/gilgamesh.png"),
	"maui": preload("res://assets/production/units/maui.png"),
	"prince_marko": preload("res://assets/production/units/prince_marko.png"),
	"hela": preload("res://assets/production/units/hela.png"),
	"rostam": preload("res://assets/production/units/rostam.png"),
	"namaka": preload("res://assets/production/units/namaka.png"),
	"nimrod": preload("res://assets/production/units/nimrod.png"),
	"enkidu": preload("res://assets/production/units/enkidu.png"),
	"grave_duelist": preload("res://assets/production/units/grave_duelist.png"),
	"dock_brawler": preload("res://assets/production/units/dock_brawler.png"),
	"peak_raider": preload("res://assets/production/units/peak_raider.png"),
}

func _unit_portrait(id: String) -> Texture2D:
	return UNIT_PORTRAITS.get(id, TEX_CARD_FACE)


func _draw_art_cover(tex: Texture2D, rect: Rect2) -> void:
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
	draw_texture_rect_region(tex, rect, src)


const SKILL_ICONS := {
	"SCORCH": preload("res://assets/production/skills/icon-scorch.png"),
	"DEEP CHILL": preload("res://assets/production/skills/icon-deep-chill.png"),
	"VENOM": preload("res://assets/production/skills/icon-venom.png"),
	"SURGE": preload("res://assets/production/skills/icon-surge.png"),
	"REGENERATE": preload("res://assets/production/skills/icon-regenerate.png"),
}
# Portal choreography: phase-driven vortex/camera/light, shockwave, card fly-ins.
var summon_shock_t := SUMMON_SHOCK_TIME
var summon_arrivals: Dictionary = {}
var summon_portal_progress := 0.0
var summon_vortex_time := 0.0
var summon_camera: Camera3D = null
var summon_portal_light: OmniLight3D = null
var summon_motes: CPUParticles3D = null
var summon_vortex_mat: ShaderMaterial = null
# Results procession (battle payoff) and the Town Hall trophy viewport.
var results_open := false
var results_t := 0.0
var results_victory := true
var results_reduced_settled := false
var results_reward_audio_played := false
var town_viewport: SubViewport = null
var town_medallion_spin: Node3D = null
# Arena screen: circuit totem viewport.
var arena_viewport: SubViewport = null
var arena_totem_spin: Node3D = null
# Market showcase pedestals and the purchase celebration.
var shop_showcases: Array = []
var shop_page := 0
var inventory_relic_page := 0            # relic grid page (6 per page, overflow fix)
var town_tab := 0                        # TownHallWindow-style tabs: 0 services, 1 records, 2 factions
var shop_tab := "relics"  # Black Deck MarketWindow tabs: relics grid | token packs
var dungeon_selected := 0
var campaign_selected_stage := 0
var campaign_scroll := 0.0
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
const HERO_PANEL := Rect2(305, 344, 430, 500)
const DECK_GRID_ORIGIN := Vector2(757, 344)
const DECK_GRID_CARD := Vector2(156, 200)
const DECK_GRID_GAP := Vector2(16, 14)
const DECK_KIND_ROW := Rect2(757, 770, 334, 38)
const DECK_ATTACK_ROW := Rect2(1099, 770, 334, 38)
const COLL_ORIGIN := Vector2(757, 848)
const COLL_CARD := Vector2(106, 136)
const COLL_GAP := 11.0
const COLL_PAGE := 6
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
var summon_gate: Node3D = null
var history_offset := 0
var transition_active := false
var transition_elapsed := 0.0
var transition_duration := 0.32
var transition_switched := false
var transition_destination := ""
# Tests may disable transitions to check interaction state deterministically.
var transitions_enabled := true
var audio_settings_open := false
var more_menu_open := false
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
	# The shared atmosphere instance is created by hub.gd's _ready via super._ready().
	_build_summon_gate()
	_build_battle_arena()
	_build_town_viewport()
	_build_arena_viewport()
	_build_shop_showcases()
	fx = FX_DIRECTOR.new()
	fx.name = "FxDirector"
	add_child(fx)
	fx.setup(game)
	coin_shown = float(game.coins)
	game._ensure_sparring()
	for i in range(GAME_STATE.SPARRING_SLOT_COSTS.size()):
		sparring_ready_seen[i] = game.sparring_ready(i)
	_start_opening_intro()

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

func _process(delta: float) -> void:
	super._process(delta)
	if opening_intro_active:
		_process_opening_intro(delta)
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if _is_interactive(get_local_mouse_position()) else Control.CURSOR_ARROW
		queue_redraw()
		return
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
	_update_results(delta)
	_update_town(delta)
	_update_arena(delta)
	_update_shop(delta)
	_update_shop_fx(delta)
	_update_sparring_ready_fx()
	if game.reduced_motion and not dragging:
		world_offset = target_offset
	if transition_active:
		transition_elapsed = minf(transition_elapsed + delta, transition_duration)
		if not transition_switched and transition_elapsed >= transition_duration * 0.5:
			modal = transition_destination
			transition_switched = true
		if transition_elapsed >= transition_duration:
			transition_active = false
	var hand := _is_interactive(get_local_mouse_position())
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if hand else Control.CURSOR_ARROW
	if not game.reduced_motion:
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
		return
	transition_destination = destination
	transition_elapsed = 0.0
	transition_switched = false
	transition_active = true
	dragging = false

func _draw() -> void:
	if fx != null:
		fx.frame_beam_reset()
	if opening_intro_active:
		_draw_opening_intro()
		return
	draw_rect(Rect2(0, 0, 1920, 1080), Color("0a141a"))
	if fx != null:
		fx.set_sheen(Rect2(), null, false)
	# Background texture remains separate from the two interactive world pages.
	# Original wilds art grounds every page; the portrait-era concept textures
	# (which carried foreign UI labels) are no longer displayed on PC.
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

	var story_one := _opening_window_alpha(time_value, 0.85, 3.35)
	var story_two := _opening_window_alpha(time_value, 4.25, 7.05)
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
		var skip_hover := OPENING_SKIP_RECT.has_point(get_local_mouse_position())
		_draw_box(OPENING_SKIP_RECT, Color("17262c", 0.88), Color(GOLD, 0.8 if skip_hover else 0.42))
		_text(SANS, "SKIP INTRO  ›", Rect2(OPENING_SKIP_RECT.position.x + 8,
				OPENING_SKIP_RECT.position.y + 14, OPENING_SKIP_RECT.size.x - 16, 20),
				11, INK if skip_hover else MUTED, HORIZONTAL_ALIGNMENT_CENTER)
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
			ignition = _opening_smoothstep((time_value - 4.05 - float(index - 1) * 0.14) / 0.62)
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

func _draw_desktop_header() -> void:
	draw_rect(Rect2(0, 0, 1920, 96), Color("101e25"))
	draw_line(Vector2(0, 95), Vector2(1920, 95), Color(GOLD, 0.65), 2)
	_text(SERIF_BOLD, "DECK OF DOOM", Rect2(35, 22, 440, 34), 27, INK)
	_text(SANS, "THE ASHEN ROAD", Rect2(37, 62, 350, 18), 11, GOLD)
	if game.save_blocked:
		_text(SANS, game.load_error, Rect2(455, 34, 680, 32), 13, Color("ffb4a4"))
	_text(SANS, "CAMPAIGN PROGRESS", Rect2(1175, 28, 260, 18), 11, MUTED)
	_text(SANS, "%d / %d NODES" % [game.completed, GAME_STATE.STAGES.size()], Rect2(1175, 50, 260, 22), 15, INK)
	draw_texture_rect(ICONS["gold"], Rect2(1488, 25, 42, 42), false)
	var shown_coins: int = game.coins if coin_shown < 0.0 else int(round(coin_shown))
	_text(SANS, str(shown_coins), Rect2(1538, 33, 170, 23), 16, GOLD)
	_text(SANS, "COINS", Rect2(1538, 57, 120, 14), 9, MUTED)
	draw_texture_rect(ICONS["gems"], Rect2(1742, 27, 38, 38), false)
	_text(SANS, str(game.gems), Rect2(1788, 37, 105, 24), 15, Color("b8dce1"))

func _nav_rect(index: int) -> Rect2:
	# Six primary entries end before the overflow menu at x=1600.
	return Rect2(55 + index * 257, 974, 245, 80)

func _draw_desktop_navigation() -> void:
	# Persistent bottom navigation is drawn above each page and below dialogs.
	# The active state rides ONE sliding slab (oil-ui tab rule); items light up
	# immediately while the slab eases toward them.
	draw_rect(Rect2(0, 958, 1920, 122), Color("101b21"))
	draw_line(Vector2(0, 958), Vector2(1920, 958), Color(GOLD, 0.6), 2)
	var slab := Rect2(nav_slab_x, 974, 245, 80)
	if TEX_GLOW_VIOLET != null:
		var pulse := 0.30 + 0.10 * sin(_atmos_t * 2.4)
		draw_texture_rect(TEX_GLOW_VIOLET, Rect2(slab.position + Vector2(-8, -8), slab.size + Vector2(16, 16)), false, Color(1, 1, 1, pulse))
	draw_rect(slab, Color("293e40"))
	draw_rect(slab, Color(GOLD, 0.8), false, 2)
	draw_rect(Rect2(slab.position.x + 8, slab.position.y + 4, slab.size.x - 16, 3), GOLD)
	for i in range(NAV_ITEMS.size()):
		var item: Dictionary = NAV_ITEMS[i]
		var rect := _nav_rect(i)
		var active: bool = modal == item["id"]
		var hover := _hovered(rect)
		if hover and not active:
			draw_rect(rect, Color("23383d"))
		var icon_scale := 1.0
		if active and not game.reduced_motion:
			icon_scale = 1.06 + 0.06 * sin(_atmos_t * 2.4)  # selected icon pops <= 1.12
		draw_texture_rect(NAV_ICONS[item["icon"]], Rect2(
				rect.position.x + 8 + 28.0 * (1.0 - icon_scale),
				rect.position.y + 12 + 28.0 * (1.0 - icon_scale),
				56.0 * icon_scale, 56.0 * icon_scale), false)
		_text(SANS, item["name"], Rect2(rect.position.x + 70, rect.position.y + 24, 142, 24), 14, INK if active else MUTED)
		_text(SANS, item["key"], Rect2(rect.end.x - 34, rect.position.y + 27, 24, 20), 12, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	var menu_hover := _hovered(MORE_MENU_BUTTON)
	var menu_fill := Color("253a3c") if menu_hover or more_menu_open else Color("19292e")
	_draw_box(MORE_MENU_BUTTON, menu_fill, Color(GOLD, 0.78 if more_menu_open else 0.45))
	var menu_center_x := MORE_MENU_BUTTON.get_center().x
	for line_index in range(3):
		var line_y := 995.0 + float(line_index) * 9.0
		draw_line(Vector2(menu_center_x - 16.0, line_y), Vector2(menu_center_x + 16.0, line_y),
				Color(GOLD if more_menu_open else INK, 0.96), 2.5)
	_text(SANS, "MENU", Rect2(MORE_MENU_BUTTON.position.x + 4, 1024, MORE_MENU_BUTTON.size.x - 8, 18),
			10, INK, HORIZONTAL_ALIGNMENT_CENTER)
	if game.can_claim_daily():
		draw_circle(Vector2(MORE_MENU_BUTTON.end.x - 10, MORE_MENU_BUTTON.position.y + 10), 4, Color("e8bd67"))
	var audio_fill := Color("253a3c") if _hovered(AUDIO_SETTINGS_BUTTON) else Color("19292e")
	_draw_box(AUDIO_SETTINGS_BUTTON, audio_fill, Color(GOLD, 0.45))
	var audio_label := "SOUND: OFF" if AudioManager.muted else "AUDIO SETTINGS"
	_text(SANS, audio_label, Rect2(1740, 1008, 128, 20), 10, INK, HORIZONTAL_ALIGNMENT_CENTER)
	if desktop_message != "":
		_text(SANS, desktop_message, Rect2(1600, 959, 270, 18), 10, INK, HORIZONTAL_ALIGNMENT_CENTER)
	if more_menu_open:
		_draw_more_menu()

func _more_menu_item_rect(index: int) -> Rect2:
	return Rect2(1355, 610.0 + float(index) * 73.0, 495, 62)

func _draw_more_menu() -> void:
	_draw_box(MORE_MENU_PANEL, Color("0d1a20", 0.98), Color(GOLD, 0.76))
	_text(SANS, "WAYFARER'S KIT", Rect2(1370, 563, 465, 18), 11, GOLD)
	_text(SERIF_BOLD, "Journeys & settings", Rect2(1370, 581, 465, 26), 19, INK)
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
		draw_rect(rect, Color("263a3e") if hover else Color("17282e"))
		draw_rect(rect, Color(GOLD, 0.68 if hover else 0.26), false, 1.0)
		if icons[index] != null:
			draw_texture_rect(icons[index], Rect2(rect.position + Vector2(12, 12), Vector2(38, 38)), false)
		else:
			for stroke in range(3):
				var y := rect.position.y + 18.0 + float(stroke) * 12.0
				draw_line(Vector2(rect.position.x + 15.0, y), Vector2(rect.position.x + 49.0, y),
						Color(TEAL, 0.72), 1.6)
		_text(SERIF_BOLD, labels[index], Rect2(rect.position.x + 62, rect.position.y + 9, 330, 22),
				14, GOLD if hover else INK)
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

func _more_menu_click(index: int) -> void:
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

func _draw_audio_settings() -> void:
	draw_rect(Rect2(0, 0, 1920, 1080), Color(0.005, 0.01, 0.015, 0.48))
	_nine_slice(TEX_GILT, AUDIO_SETTINGS_PANEL, 18.0)
	_text(SANS, "SOUND  /  MIX", Rect2(1340, 519, 380, 18), 11, GOLD)
	_text(SERIF_BOLD, "Audio settings", Rect2(1340, 543, 420, 36), 25, INK)
	_draw_button(AUDIO_CLOSE_BUTTON, "×", false)
	draw_line(Vector2(1340, 575), Vector2(1830, 575), Color(GOLD, 0.35), 1.0)
	var mute_label := "SOUND OFF  ·  CLICK TO UNMUTE" if AudioManager.muted else "SOUND ON  ·  CLICK TO MUTE"
	_draw_button(AUDIO_MUTE_BUTTON, mute_label, not AudioManager.muted)
	_draw_audio_slider("MUSIC", AUDIO_MUSIC_TRACK, AudioManager.music_volume)
	_draw_audio_slider("SOUND EFFECTS", AUDIO_SFX_TRACK, AudioManager.sfx_volume)
	_draw_button(AUDIO_TEST_BUTTON, "PREVIEW A SOUND", false)
	_draw_button(AUDIO_DONE_BUTTON, "DONE", true)

func _draw_audio_slider(label: String, track: Rect2, value: float) -> void:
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

func _audio_settings_click(pos: Vector2) -> void:
	if AUDIO_CLOSE_BUTTON.has_point(pos) or AUDIO_DONE_BUTTON.has_point(pos):
		audio_settings_open = false
		AudioManager.play_sfx("ui_click")
	elif AUDIO_MUTE_BUTTON.has_point(pos):
		AudioManager.set_muted(not AudioManager.muted)
		AudioManager.play_sfx("ui_click")
	elif AUDIO_MUSIC_HIT.has_point(pos):
		var music_amount := (pos.x - AUDIO_MUSIC_TRACK.position.x) / AUDIO_MUSIC_TRACK.size.x
		AudioManager.set_music_volume(music_amount)
		AudioManager.play_sfx("ui_click")
	elif AUDIO_SFX_HIT.has_point(pos):
		var sfx_amount := (pos.x - AUDIO_SFX_TRACK.position.x) / AUDIO_SFX_TRACK.size.x
		AudioManager.set_sfx_volume(sfx_amount)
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

func _world_visible_places() -> Array:
	# Places on the page currently under the viewport (matches the EXPLORE label).
	var page_idx := 0 if world_offset < 360 else 1
	var out: Array = []
	for place in WORLD_PLACES:
		if int(place["page"]) == page_idx:
			out.append(place)
	return out


func _world_place_row_rect(i: int) -> Rect2:
	return Rect2(1505.0, 762.0 + float(i) * 30.0, 348.0, 28.0)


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

func _draw_desktop_world() -> void:
	_draw_world_segment(WORLD_WILDS, 0)
	_draw_world_segment(WORLD_SETTLEMENT, 1)
	_draw_water_glints()
	draw_rect(WORLD_VIEW, Color(0.015, 0.025, 0.035, 0.22))
	var atmosphere := _world_atmosphere_state()
	# The source crop travels far enough to reveal the cloud shapes without
	# running outside the texture bounds. A broad lower bank adds parallax depth.
	var cloud_size := WORLD_CLOUDS.get_size()
	var cloud_source := Rect2(112.0 + atmosphere.x, 0, 800.0, cloud_size.y)
	draw_texture_rect_region(WORLD_CLOUDS, WORLD_VIEW, cloud_source, Color(1, 1, 1, 0.25))
	var lower_motion := _world_atmosphere_state(_ambience_time() * 0.62 + 13.0, world_offset * 0.7)
	var lower_bank := Rect2(WORLD_VIEW.position + Vector2(0, WORLD_VIEW.size.y * 0.60), Vector2(WORLD_VIEW.size.x, WORLD_VIEW.size.y * 0.32))
	var lower_source := Rect2(112.0 + lower_motion.x, 0, 800.0, cloud_size.y)
	draw_texture_rect_region(WORLD_CLOUDS, lower_bank, lower_source, Color(0.78, 0.86, 1.0, 0.12))
	var rays_size := WORLD_RAYS.get_size()
	var ray_source := Rect2(112.0 + atmosphere.y, 0, 800.0, rays_size.y)
	draw_texture_rect_region(WORLD_RAYS, WORLD_VIEW, ray_source, Color(1, 1, 1, 0.23 * atmosphere.z))
	_draw_world_wind()
	_draw_world_lanterns()
	_draw_world_embers()
	draw_rect(WORLD_VIEW, Color(GOLD, 0.4), false, 1)
	for place in WORLD_PLACES:
		var p: Vector2 = _world_marker_position(place)
		if p.x < WORLD_VIEW.position.x + 110 or p.x > WORLD_VIEW.end.x - 110:
			continue
		_draw_world_marker(place, p)
	_draw_box(Rect2(1470, 126, 418, 828), Color("132229"), Color(GOLD, 0.38))
	_text(SANS, "THE WORLD", Rect2(1505, 160, 330, 20), 12, GOLD)
	_text(SERIF, "Choose your path", Rect2(1505, 195, 335, 39), 26, INK)
	_text(SANS, "A world divided between battle", Rect2(1505, 258, 330, 24), 14, MUTED)
	_text(SANS, "and the remnants of a town.", Rect2(1505, 284, 330, 24), 14, MUTED)
	draw_line(Vector2(1505, 337), Vector2(1853, 337), Color(GOLD, 0.3), 1)
	_text(SANS, "EXPLORE", Rect2(1505, 374, 330, 20), 11, GOLD)
	_text(SERIF_BOLD, "THE WILDS" if world_offset < 360 else "THE SETTLEMENT", Rect2(1505, 407, 335, 31), 19, INK)
	_text(SANS, "Drag the world or use the arrows.", Rect2(1505, 452, 335, 23), 13, MUTED)
	_draw_button(Rect2(1505, 510, 160, 60), "‹  WILDS", false)
	_draw_button(Rect2(1680, 510, 172, 60), "TOWN  ›", false)
	draw_line(Vector2(1505, 612), Vector2(1853, 612), Color(GOLD, 0.3), 1)
	_text(SANS, "NEXT OBJECTIVE", Rect2(1505, 626, 330, 18), 11, GOLD)
	var next_campaign_stage := game.campaign_next_stage()
	var objective: String = "The main road is clear" if next_campaign_stage < 0 else str(GAME_STATE.STAGES[next_campaign_stage]["name"])
	if next_campaign_stage >= 0 and game.campaign_stage_is_optional_route(next_campaign_stage):
		objective = "Optional path: " + objective
	_text(SERIF, objective, Rect2(1505, 652, 335, 30), 18, INK)
	_text(SANS, "Open Campaign to continue.", Rect2(1505, 688, 335, 22), 13, MUTED)
	# BDe MainMenuWindow button board: one row per place on this page.
	draw_line(Vector2(1505, 724), Vector2(1853, 724), Color(GOLD, 0.3), 1)
	_text(SANS, "PLACES", Rect2(1505, 738, 330, 18), 11, GOLD)
	var places := _world_visible_places()
	for i in range(places.size()):
		var row := _world_place_row_rect(i)
		var row_hover := _hovered(row)
		draw_rect(row, Color(GOLD, 0.10) if row_hover else Color(0.02, 0.03, 0.035, 0.55))
		draw_rect(row, Color(GOLD, 0.55 if row_hover else 0.22), false, 1)
		_text(SERIF_BOLD, str(places[i]["label"]), Rect2(row.position.x + 12, row.position.y + 6, 270, 18), 12, GOLD if row_hover else INK)
		_text(SANS, "\u203a", Rect2(row.position.x + 304, row.position.y + 3, 32, 20), 15, TEAL, HORIZONTAL_ALIGNMENT_CENTER)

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

func _draw_world_marker(place: Dictionary, p: Vector2) -> void:
	var featured: bool = place["id"] == "campaign"
	var r := 72.0 if featured else 58.0
	var hovered := _hovered(Rect2(p.x - 114, p.y - r, 228, r * 2 + 42))
	if hovered:
		var accent := GOLD if featured else Color("8fd3d1")
		var pulse := 0.62 if game.reduced_motion else 0.48 + 0.24 * sin(_atmos_t * 2.2)
		var halo := r + 50.0
		draw_texture_rect(WORLD_LIGHT, Rect2(p - Vector2.ONE * halo, Vector2.ONE * halo * 2.0),
				true, Color(accent, 0.10 + 0.07 * pulse))
		draw_circle(p, r + 16, Color(accent, 0.12 + 0.08 * pulse))
		var orbit_start := 0.0 if game.reduced_motion else fposmod(_atmos_t * 0.7, TAU)
		draw_arc(p, r + 20.0, orbit_start, orbit_start + PI * 0.84, 40,
				Color(accent, 0.56), 2.0, true)
		draw_arc(p, r + 24.0, orbit_start + PI, orbit_start + PI * 1.78, 40,
				Color(GOLD, 0.34), 1.4, true)
	draw_circle(p, r + 8, Color(0.01, 0.02, 0.025, 0.65))
	draw_circle(p, r - 2, Color("1b3034"))
	draw_texture_rect(CIRCLE, Rect2(p - Vector2.ONE * (r + 7), Vector2.ONE * (r + 7) * 2), false)
	draw_texture_rect(ICONS[place["id"]], Rect2(p - Vector2.ONE * r * 0.59, Vector2.ONE * r * 1.18), false)
	_draw_box(Rect2(p.x - 114, p.y + r - 1, 228, 36), Color("112027"), Color(GOLD, 0.55))
	_text(SERIF_BOLD, place["label"], Rect2(p.x - 110, p.y + r + 9, 220, 20), 12, INK, HORIZONTAL_ALIGNMENT_CENTER)

func _section_header(kicker: String, title: String, subtitle: String) -> void:
	_text(SANS, kicker, Rect2(305, 135, 1200, 22), 12, GOLD)
	_text(SERIF, title, Rect2(305, 168, 1300, 48), 32, INK)
	_text(SANS, subtitle, Rect2(305, 220, 1400, 23), 14, MUTED)
	if TEX_RULE != null:
		draw_texture_rect(TEX_RULE, Rect2(305, 243, 460, 20), false, Color(1, 1, 1, 0.9))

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
	_draw_page_backdrop(VAULT_BG)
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
		var fill := Color("1e3439") if active or hovered else Color("121f25", 0.94)
		var border := Color(item_accent, 0.9 if active else (0.65 if hovered else 0.35))
		_draw_box(rect, fill, border)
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

	_draw_box(Rect2(850, 302, 1020, 105), Color("111f25", 0.96), Color(accent, 0.52))
	draw_texture_rect(ICONS[element], Rect2(872, 321, 66, 66), false)
	_text(SANS, "SELECTED WING", Rect2(958, 314, 470, 16), 10, accent)
	_text(SERIF_BOLD, str(wing["name"]), Rect2(958, 335, 510, 29), 21, INK)
	_text(SANS, str(wing["subtitle"]), Rect2(958, 369, 510, 19), 11, MUTED)
	var preview_id := game.next_dungeon_relic(wing_id)
	var preview: Dictionary = game.artifact_by_id(preview_id) if preview_id != "" else {}
	var cache_label := "FIRST BOSS CACHE  ·  +%d GEMS" % GAME_STATE.DUNGEON_BOSS_GEM_REWARD
	if preview_id != "":
		var preview_icon: Texture2D = RELIC_ICONS.get(preview_id, TEX_CARD_FACE)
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
		var fill := Color("1a2c32") if unlocked else Color("101b20", 0.94)
		var border := Color(accent, 0.72 if unlocked else 0.25)
		_draw_box(rect, fill, border)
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

func _campaign_map_max_scroll() -> float:
	var content_height := CAMPAIGN_MAP_TOP + CAMPAIGN_REGION_HEIGHT * float(GAME_STATE.CAMPAIGN_BIOMES.size()) + 70.0
	return maxf(0.0, content_height - CAMPAIGN_MAP_VIEW.size.y)

func _campaign_region_top(biome_index: int) -> float:
	return CAMPAIGN_MAP_VIEW.position.y + CAMPAIGN_MAP_TOP \
			+ float(biome_index) * CAMPAIGN_REGION_HEIGHT - campaign_scroll

func _campaign_stage_center(index: int) -> Vector2:
	if index < 0 or index >= GAME_STATE.STAGES.size():
		return Vector2(-1000, -1000)
	var biome_index := int(index / GAME_STATE.CAMPAIGN_NODES_PER_BIOME)
	var route_slot := index % GAME_STATE.CAMPAIGN_NODES_PER_BIOME
	var center_x := CAMPAIGN_MAP_VIEW.position.x + CAMPAIGN_MAP_VIEW.size.x * 0.5
	var route_x: float = [0.0, -250.0, 250.0, 0.0, -250.0, 250.0, -250.0, 250.0, -250.0, 0.0][route_slot]
	var route_y: float = [72.0, 145.0, 145.0, 218.0, 270.0, 322.0, 374.0, 426.0, 478.0, 548.0][route_slot]
	return Vector2(center_x + route_x, _campaign_region_top(biome_index) + route_y)

func _campaign_node_rect(index: int) -> Rect2:
	var center := _campaign_stage_center(index)
	var route_slot := index % GAME_STATE.CAMPAIGN_NODES_PER_BIOME
	var radius := CAMPAIGN_NODE_RADIUS + (7.0 if route_slot == GAME_STATE.CAMPAIGN_GUARDIAN_SLOT else 0.0)
	return Rect2(center.x - 116.0, center.y - radius - 4.0, 232.0, radius + 96.0)

func _campaign_kind_label(index: int) -> String:
	return str(CAMPAIGN_KIND_LABELS.get(game.campaign_stage_kind(index), "CAMPAIGN NODE"))

func _campaign_node_visible(index: int) -> bool:
	if index < 0 or index >= GAME_STATE.STAGES.size():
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
	var biome_index := int(index / GAME_STATE.CAMPAIGN_NODES_PER_BIOME)
	var route_slot := index % GAME_STATE.CAMPAIGN_NODES_PER_BIOME
	var route_y: float = [72.0, 145.0, 145.0, 218.0, 270.0, 322.0, 374.0, 426.0, 478.0, 548.0][route_slot]
	var relative_y := CAMPAIGN_MAP_TOP + float(biome_index) * CAMPAIGN_REGION_HEIGHT + route_y
	campaign_scroll = clampf(relative_y - CAMPAIGN_MAP_VIEW.size.y * 0.47,
			0.0, _campaign_map_max_scroll())
		# Selection uses a stable node even when a sibling route is optional.
	queue_redraw()

func _focus_campaign_frontier() -> void:
	var frontier := game.campaign_next_stage()
	_campaign_focus_stage(frontier if frontier >= 0 else GAME_STATE.STAGES.size() - 1)

func _campaign_scroll_by(amount: float) -> void:
	campaign_scroll = clampf(campaign_scroll + amount, 0.0, _campaign_map_max_scroll())
	queue_redraw()

func _campaign_edges() -> Array:
	var edges: Array = []
	for biome_index in range(GAME_STATE.CAMPAIGN_BIOMES.size()):
		var first := biome_index * GAME_STATE.CAMPAIGN_NODES_PER_BIOME
		var guardian := first + GAME_STATE.CAMPAIGN_GUARDIAN_SLOT
		edges.append([first, first + 1])
		edges.append([first, first + 2])
		edges.append([first + 1, first + 3])
		edges.append([first + 2, first + 3])
		for stage_index in range(first + 3, guardian):
			edges.append([stage_index, stage_index + 1])
		if biome_index + 1 < GAME_STATE.CAMPAIGN_BIOMES.size():
			edges.append([guardian, guardian + 1])
	return edges

func _draw_campaign_link(from_index: int, to_index: int, tint: Color) -> void:
	var start := _campaign_stage_center(from_index)
	var finish := _campaign_stage_center(to_index)
	var top := CAMPAIGN_MAP_VIEW.position.y
	var bottom := CAMPAIGN_MAP_VIEW.end.y
	if maxf(start.y, finish.y) < top or minf(start.y, finish.y) > bottom:
		return
	var clipped_start := start
	var clipped_finish := finish
	var dy := finish.y - start.y
	if absf(dy) > 0.001:
		if clipped_start.y < top:
			clipped_start = start.lerp(finish, (top - start.y) / dy)
		if clipped_finish.y > bottom:
			clipped_finish = start.lerp(finish, (bottom - start.y) / dy)
	draw_line(clipped_start, clipped_finish, Color(0.01, 0.025, 0.03, 0.8), 9.0, true)
	draw_line(clipped_start, clipped_finish, tint, 3.0, true)

func _draw_campaign_biome_pattern(biome: Dictionary, band: Rect2) -> void:
	# Each fully visible region gets a restrained original silhouette motif.
	if not CAMPAIGN_MAP_VIEW.encloses(band):
		return
	var accent := Color(str(biome["tint"]))
	var mark := Color(accent, 0.11)
	var x0 := band.position.x + 32.0
	var x1 := band.end.x - 32.0
	var base_y := band.end.y - 20.0
	match str(biome["pattern"]):
		"city":
			for i in range(7):
				var width := 42.0 + float(i % 3) * 12.0
				var height := 42.0 + float((i * 3) % 5) * 13.0
				var building := Rect2(x0 + float(i) * 128.0, base_y - height, width, height)
				draw_rect(building, mark)
				draw_rect(building, Color(accent, 0.16), false, 1.0)
		"waste":
			for i in range(5):
				var x := x0 + float(i) * 185.0
				draw_line(Vector2(x, base_y - 18.0), Vector2(x + 46.0, base_y - 52.0), mark, 2.0)
				draw_line(Vector2(x + 46.0, base_y - 52.0), Vector2(x + 76.0, base_y - 30.0), mark, 2.0)
		"forest":
			for i in range(6):
				var x := x0 + 70.0 + float(i) * 158.0
				var height := 74.0 + float((i * 7) % 4) * 13.0
				draw_line(Vector2(x, base_y), Vector2(x, base_y - height), mark, 3.0)
				draw_line(Vector2(x - 20.0, base_y - height * 0.42), Vector2(x, base_y - height * 0.64), mark, 3.0)
				draw_line(Vector2(x + 20.0, base_y - height * 0.48), Vector2(x, base_y - height * 0.68), mark, 3.0)
		"desert":
			for row in range(3):
				var points := PackedVector2Array()
				for step in range(13):
					var x := x0 + float(step) * (x1 - x0) / 12.0
					var wave := sin(float(step) * 0.62 + float(row)) * 12.0
					points.append(Vector2(x, band.position.y + 265.0 + float(row) * 34.0 + wave))
				draw_polyline(points, mark, 2.0, true)
		"mountain":
			for i in range(4):
				var x := x0 + 90.0 + float(i) * 240.0
				var peak := Vector2(x + 54.0, band.position.y + 258.0 - float(i % 2) * 30.0)
				draw_line(Vector2(x, base_y), peak, mark, 3.0)
				draw_line(peak, Vector2(x + 112.0, base_y), mark, 3.0)
		"swamp":
			for i in range(8):
				var x := x0 + 45.0 + float(i) * 122.0
				var height := 28.0 + float((i * 5) % 5) * 9.0
				draw_line(Vector2(x, base_y), Vector2(x - 2.0, base_y - height), mark, 2.0)
				draw_line(Vector2(x + 10.0, base_y), Vector2(x + 14.0, base_y - height * 0.7), mark, 2.0)
			draw_arc(Vector2(x1 - 120.0, base_y - 8.0), 48.0, 0.0, TAU, 32, mark, 2.0)
		"temple":
			for i in range(6):
				var x := x0 + 50.0 + float(i) * 142.0
				draw_rect(Rect2(x, band.position.y + 250.0, 24.0, 92.0), mark)
				draw_line(Vector2(x - 8.0, band.position.y + 250.0), Vector2(x + 32.0, band.position.y + 250.0), mark, 3.0)
		"crypt":
			for i in range(5):
				var x := x0 + 92.0 + float(i) * 184.0
				draw_arc(Vector2(x, base_y - 5.0), 46.0, PI, TAU, 28, mark, 3.0)
				draw_line(Vector2(x - 46.0, base_y - 5.0), Vector2(x - 46.0, base_y), mark, 3.0)
				draw_line(Vector2(x + 46.0, base_y - 5.0), Vector2(x + 46.0, base_y), mark, 3.0)
		"island":
			for row in range(4):
				var y := band.position.y + 252.0 + float(row) * 24.0
				draw_line(Vector2(x0, y), Vector2(x1, y), mark, 2.0)
			for i in range(4):
				var x := x0 + 100.0 + float(i) * 240.0
				draw_arc(Vector2(x, base_y - 8.0), 32.0, PI, TAU, 24, mark, 2.0)
		"abyss":
			for i in range(4):
				var x := x0 + 90.0 + float(i) * 240.0
				draw_arc(Vector2(x, band.position.y + 260.0), 38.0 + float(i % 2) * 18.0,
						0.0, TAU, 32, mark, 2.0)
				draw_line(Vector2(x, band.position.y + 220.0), Vector2(x, band.position.y + 340.0), mark, 1.5)

func _draw_campaign_biome_band(biome_index: int) -> void:
	var biome: Dictionary = GAME_STATE.CAMPAIGN_BIOMES[biome_index]
	var top := _campaign_region_top(biome_index)
	var band := Rect2(CAMPAIGN_MAP_VIEW.position.x + 12.0, top,
			CAMPAIGN_MAP_VIEW.size.x - 24.0, CAMPAIGN_REGION_HEIGHT - 22.0)
	if not band.intersects(CAMPAIGN_MAP_VIEW):
		return
	var visible_band := band.intersection(CAMPAIGN_MAP_VIEW)
	var atlas_cell_size := Vector2(CAMPAIGN_ATLAS.get_width() / 2.0, CAMPAIGN_ATLAS.get_height() / 5.0)
	var atlas_cell_origin := Vector2(
			float(biome_index % 2) * atlas_cell_size.x,
			float(int(biome_index / 2)) * atlas_cell_size.y)
	var visible_fraction_position := Vector2(
			(visible_band.position.x - band.position.x) / band.size.x,
			(visible_band.position.y - band.position.y) / band.size.y)
	var visible_fraction_size := Vector2(
			visible_band.size.x / band.size.x,
			visible_band.size.y / band.size.y)
	var atlas_source := Rect2(atlas_cell_origin + visible_fraction_position * atlas_cell_size,
			visible_fraction_size * atlas_cell_size)
	draw_texture_rect_region(CAMPAIGN_ATLAS, visible_band, atlas_source, Color(1, 1, 1, 0.88))
	var shade := Color(str(biome["shade"]))
	shade.a = 0.58
	draw_rect(visible_band, shade)
	var tint := Color(str(biome["tint"]))
	draw_rect(Rect2(visible_band.position, Vector2(visible_band.size.x, 2.0)), Color(tint, 0.56))
	draw_rect(Rect2(visible_band.position.x, visible_band.end.y - 1.0, visible_band.size.x, 1.0), Color(tint, 0.22))
	_draw_campaign_biome_pattern(biome, band)
	var header := Rect2(band.position.x + 20.0, top + 9.0, band.size.x - 40.0, 35.0)
	if CAMPAIGN_MAP_VIEW.encloses(header):
		_text(SANS, "BIOME %02d  /  %s" % [biome_index + 1, str(biome["id"])],
				Rect2(header.position.x, header.position.y, 400.0, 16.0), 10, tint)
		_text(SERIF_BOLD, str(biome["name"]),
				Rect2(header.position.x, header.position.y + 14.0, 580.0, 22.0), 15, INK)
		var cleared_nodes := 0
		var first := biome_index * GAME_STATE.CAMPAIGN_NODES_PER_BIOME
		for offset in range(GAME_STATE.CAMPAIGN_NODES_PER_BIOME):
			if game.campaign_stage_cleared(first + offset):
				cleared_nodes += 1
		_text(SANS, "%d / %d NODES CLEARED" % [cleared_nodes, GAME_STATE.CAMPAIGN_NODES_PER_BIOME],
				Rect2(band.end.x - 260.0, header.position.y + 9.0, 230.0, 18.0), 10, MUTED, HORIZONTAL_ALIGNMENT_RIGHT)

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
	var core := Color("172329")
	var ring := Color("566267")
	if cleared:
		core = Color("285147")
		ring = Color("8dd3aa")
	elif unlocked:
		core = Color("3b3427")
		ring = accent
	if frontier and not game.reduced_motion:
		draw_circle(center, radius + 13.0, Color(accent, 0.08 + 0.04 * sin(_atmos_t * 2.0)))
	if selected:
		draw_circle(center, radius + 11.0, Color(INK, 0.8), false, 2.0)
	draw_circle(center + Vector2(0, 4), radius + 5.0, Color(0, 0, 0, 0.55))
	draw_circle(center, radius + 3.0, Color("0b1519"))
	draw_circle(center, radius, core)
	draw_arc(center, radius, 0.0, TAU, 48, ring, 3.0 if unlocked else 2.0, true)
	if boss:
		draw_arc(center, radius - 7.0, 0.0, TAU, 40, Color(accent, 0.65), 1.5, true)
	var number_color := INK if unlocked else Color("859092")
	_text(SERIF_BOLD, "%02d" % (index + 1), Rect2(center.x - radius, center.y - 12.0, radius * 2.0, 24.0), 15 if not boss else 17, number_color, HORIZONTAL_ALIGNMENT_CENTER)
	var label_rect := Rect2(center.x - 116.0, center.y + radius + 4.0, 232.0, 28.0)
	if CAMPAIGN_MAP_VIEW.encloses(label_rect):
		var label_color := INK if unlocked else Color("8b9696")
		_text(SANS, str(stage["name"]), label_rect, 10, label_color, HORIZONTAL_ALIGNMENT_CENTER)
		_text(SANS, GAME_STATE.CAMPAIGN_ROUTE_LABELS[route_slot],
				Rect2(label_rect.position.x, label_rect.position.y + 13.0, label_rect.size.x, 14.0), 8,
				accent if unlocked else Color("667274"), HORIZONTAL_ALIGNMENT_CENTER)
		_text(SANS, _campaign_kind_label(index),
				Rect2(label_rect.position.x, label_rect.position.y + 26.0, label_rect.size.x, 14.0), 8,
				Color("8fd0c4") if cleared else (accent if unlocked else Color("667274")), HORIZONTAL_ALIGNMENT_CENTER)

func _draw_campaign_map() -> void:
	_draw_box(CAMPAIGN_MAP_VIEW, Color("101a20"), Color(GOLD, 0.46))
	draw_rect(CAMPAIGN_MAP_VIEW.grow(-2.0), Color(0.015, 0.025, 0.03, 0.62))
	campaign_scroll = clampf(campaign_scroll, 0.0, _campaign_map_max_scroll())
	for biome_index in range(GAME_STATE.CAMPAIGN_BIOMES.size()):
		_draw_campaign_biome_band(biome_index)
	for edge in _campaign_edges():
		var from_index := int(edge[0])
		var to_index := int(edge[1])
		var biome_index := int(from_index / GAME_STATE.CAMPAIGN_NODES_PER_BIOME)
		var tint := Color(str(GAME_STATE.CAMPAIGN_BIOMES[biome_index]["tint"]))
		var edge_alpha := 0.2
		if game.campaign_stage_cleared(from_index):
			edge_alpha = 0.82
		_draw_campaign_link(from_index, to_index, Color(tint, edge_alpha))
	for index in range(GAME_STATE.STAGES.size()):
		_draw_campaign_node(index)
	# A slim thumb communicates that all ten category biomes are on this one road.
	var track := Rect2(CAMPAIGN_MAP_VIEW.end.x - 10.0, CAMPAIGN_MAP_VIEW.position.y + 14.0, 4.0, CAMPAIGN_MAP_VIEW.size.y - 28.0)
	var content_height := CAMPAIGN_MAP_TOP + CAMPAIGN_REGION_HEIGHT * float(GAME_STATE.CAMPAIGN_BIOMES.size()) + 70.0
	var thumb_height := maxf(46.0, track.size.y * CAMPAIGN_MAP_VIEW.size.y / content_height)
	var scroll_ratio := campaign_scroll / maxf(1.0, _campaign_map_max_scroll())
	var thumb_y := track.position.y + (track.size.y - thumb_height) * scroll_ratio
	draw_rect(track, Color("435154"))
	draw_rect(Rect2(track.position.x - 2.0, thumb_y, 8.0, thumb_height), GOLD)
	var footer := Rect2(CAMPAIGN_MAP_VIEW.position.x + 14.0, CAMPAIGN_MAP_VIEW.end.y - 24.0,
			CAMPAIGN_MAP_VIEW.size.x - 32.0, 22.0)
	draw_rect(footer, Color("101a20", 0.88))
	_text(SANS, "DRAG OR SCROLL TO TRAVEL  ·  EACH BIOME MATCHES A CARD CATEGORY",
			footer, 9, MUTED, HORIZONTAL_ALIGNMENT_CENTER)

func _draw_campaign_enemy_roster(index: int) -> void:
	var enemies: Array = battle.campaign_enemy_sources(index)
	if enemies.size() != 9:
		return
	_text(SANS, "ENEMY LINEUP  ·  LEADER + 8 UNITS", Rect2(1492, 558, 344, 16), 9, MUTED)
	for enemy_index in range(enemies.size()):
		var enemy: Dictionary = enemies[enemy_index]
		var column := enemy_index % 3
		var row := int(enemy_index / 3)
		var tile := Rect2(1492.0 + float(column) * 117.0, 576.0 + float(row) * 32.0, 110.0, 28.0)
		var rarity := str(enemy.get("rarity", "common"))
		var rarity_tint: Color = RARITY_COLORS.get(rarity, RARITY_COLORS["common"])
		draw_rect(tile, Color(rarity_tint, 0.12))
		draw_rect(tile, Color(rarity_tint, 0.48), false, 1.0)
		var display_name := str(enemy.get("name", "Enemy"))
		if enemy_index == 0:
			display_name = "L  ·  " + display_name
		_text(SANS, display_name, Rect2(tile.position.x + 4.0, tile.position.y + 2.0, 102.0, 11.0), 8, INK)
		var attack_type := "RANGED" if str(enemy.get("type", "melee")) == "ranged" else "MELEE"
		var stat_line := "%d STR  ·  %s" % [int(enemy.get("strength", 0)), attack_type]
		_text(SANS, stat_line, Rect2(tile.position.x + 4.0, tile.position.y + 15.0, 102.0, 11.0), 8, MUTED)

func _draw_campaign_details(index: int) -> void:
	_draw_box(CAMPAIGN_DETAIL_PANEL, Color("111e24"), Color(GOLD, 0.48))
	if index < 0 or index >= GAME_STATE.STAGES.size():
		_text(SERIF_BOLD, "THE LONG ROAD", Rect2(1490, 320, 340, 32), 22, INK, HORIZONTAL_ALIGNMENT_CENTER)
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
	draw_rect(Rect2(CAMPAIGN_DETAIL_PANEL.position.x + 18.0, CAMPAIGN_DETAIL_PANEL.position.y + 18.0, 330.0, 28.0), Color(accent, 0.17))
	_text(SANS, "%s  ·  %s  ·  %s" % [str(biome["id"]), str(biome["name"]).to_upper(), GAME_STATE.CAMPAIGN_ROUTE_LABELS[route_slot]],
			Rect2(1494, 290, 340, 22), 10, accent)
	_text(SANS, "NODE %02d / %02d  ·  BIOME %02d / %02d" % [index + 1, GAME_STATE.STAGES.size(),
			int(index / GAME_STATE.CAMPAIGN_NODES_PER_BIOME) + 1, GAME_STATE.CAMPAIGN_BIOMES.size()],
			Rect2(1492, 334, 340, 19), 10, MUTED)
	_text(SERIF_BOLD, str(stage["name"]), Rect2(1492, 362, 340, 52), 21, INK)
	_text_wrap(SANS, str(stage["subtitle"]), Rect2(1492, 414, 340, 50), 12, MUTED, 2)
	draw_line(Vector2(1492, 476), Vector2(1836, 476), Color(GOLD, 0.28), 1.0)
	var status := "CLEARED  ·  REPLAY FOR %d COINS" % GAME_STATE.REPLAY_REWARD if cleared and is_battle else ("ROUTE RESOLVED" if cleared else ("ROUTE OPEN  ·  YOUR CHOICE" if unlocked else "SEALED  ·  FOLLOW A CONNECTED PATH"))
	var status_color := TEAL if cleared else (GOLD if unlocked else MUTED)
	_text(SERIF_BOLD, status, Rect2(1492, 492, 344, 24), 12, status_color)
	var biome_index := int(index / GAME_STATE.CAMPAIGN_NODES_PER_BIOME)
	if not unlocked:
		var requirements: Array = game.campaign_stage_requirements(index)
		var route_names := PackedStringArray()
		for parent in requirements:
			route_names.append(str(GAME_STATE.STAGES[int(parent)]["name"]))
		var requirement_text := "CLEAR: " + " OR ".join(route_names)
		_text_wrap(SANS, requirement_text, Rect2(1492, 520, 344, 34), 10, MUTED, 2)
	elif is_battle:
		var enemies: Array = battle.campaign_enemy_sources(index)
		var total_strength := 0
		for enemy in enemies:
			total_strength += int(enemy.get("strength", 0))
		var team_line := "ENEMY SQUAD  ·  %d CARDS  ·  %d TOTAL STR" % [enemies.size(), total_strength]
		if kind == "elite":
			team_line += "  ·  ELITE +%d" % int(stage.get("elite_bonus", 0))
		_text(SANS, team_line, Rect2(1492, 520, 344, 20), 10, MUTED)
	else:
		var node_copy := "Choose aid or collect at this travel event." if kind == "event" else ("A sealed cache waits off the road." if kind == "treasure" else "A quiet camp offers time to rest and gather supplies.")
		_text_wrap(SANS, node_copy, Rect2(1492, 520, 344, 36), 10, MUTED, 2)
	if is_battle:
		_draw_campaign_enemy_roster(index)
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
	var reward_y := 674.0 if is_battle else 576.0
	_text(SANS, reward_line, Rect2(1492, reward_y, 344, 20), 10, accent)
	if not is_battle:
		var claim_note := "Choose one offer; a resolved event cannot be claimed again." if kind == "event" else "One-time coin claim; no battle is required."
		_text_wrap(SANS, claim_note, Rect2(1492, 610, 344, 42), 10, MUTED, 2)
	if is_battle:
		var earned_stars := int(game.stars.get(str(stage["id"]), 0))
		_text(SANS, "BEST SURVIVOR RATING", Rect2(1492, 700, 180, 18), 9, MUTED)
		for star in range(3):
			draw_texture_rect(STAR_ICON, Rect2(1680 + star * 34, 696, 27, 27), false,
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
		var action_label := "ENTER BATTLE"
		if not is_battle:
			action_label = "CLAIM CACHE" if kind == "treasure" else "REST AT CAMP"
		if cleared:
			action_label = "REPLAY BATTLE" if is_battle else "ROUTE RESOLVED"
		_draw_button(CAMPAIGN_ENTER_RECT, action_label, unlocked and (is_battle or not cleared))
	_draw_button(CAMPAIGN_FRONTIER_RECT, frontier_label, frontier >= 0)
	_draw_button(CAMPAIGN_EDIT_DECK_RECT, "EDIT YOUR DECK", false)
	if notice != "":
		_text_wrap(SANS, notice, Rect2(1492, 894, 344, 34), 10, Color("e6ad94"), 2)

func _draw_desktop_campaign() -> void:
	_section_header("THE LONG ROAD  /  TEN CATEGORY BIOMES", "A world connected by choice", "Clear either opening fork, travel through the biome road, then face its guardian. The sibling fork remains optional.")
	if campaign_selected_stage < 0 or campaign_selected_stage >= GAME_STATE.STAGES.size():
		var frontier := game.campaign_next_stage()
		campaign_selected_stage = frontier if frontier >= 0 else maxi(0, GAME_STATE.STAGES.size() - 1)
	_draw_campaign_map()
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
	# 4 columns x 2 rows of lineup cards (page coordinates).
	var col := slot % 4
	var row := int(slot / 4)
	return Rect2(DECK_GRID_ORIGIN + Vector2(
			float(col) * (DECK_GRID_CARD.x + DECK_GRID_GAP.x),
			float(row) * (DECK_GRID_CARD.y + DECK_GRID_GAP.y)), DECK_GRID_CARD)


func _deck_coll_rect(slot: int) -> Rect2:
	# Collection strip slot (page coordinates).
	return Rect2(COLL_ORIGIN + Vector2(float(slot) * (COLL_CARD.x + COLL_GAP), 0.0), COLL_CARD)


func _deck_page_count(units: Array) -> int:
	return maxi(1, ceili(float(units.size()) / float(COLL_PAGE)))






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
	# BDe window kit: plate body, gold Window_top title bar, filigree frame,
	# CloseButton texture (instead of a plain typed cross).
	_draw_box(box, Color("0f1e24"), Color(GOLD, 0.6))
	var inset := 132.0 if ornate else 16.0
	if ornate:
		_nine_slice(TEX_FRAME_ORNATE, box, 132.0)
	var bar := Rect2(box.position + Vector2(inset, 8.0), Vector2(box.size.x - inset * 2.0, 56.0))
	draw_texture_rect_region(TEX_WINDOW_TOP, bar,
			Rect2(0, 0, TEX_WINDOW_TOP.get_width(), TEX_WINDOW_TOP.get_height()), bar_tint)
	if title != "":
		# Dark nameplate keeps the gold title legible on the gold bar.
		var plate_w := clampf(float(title.length()) * 9.5 + 44.0, 170.0, 380.0)
		var plate := Rect2(bar.position + Vector2(10, 8), Vector2(plate_w, 40))
		_nine_slice(TEX_INSET, plate, 12.0)
		_text(SERIF_BOLD, title, Rect2(plate.position.x + 16, plate.position.y + 6, plate.size.x - 32, 28), 18, GOLD)
	if close_rect.size.x >= 8.0:
		if _hovered(close_rect):
			draw_texture_rect(TEX_GLOW_GOLD, close_rect.grow(9), false, Color(1, 0.9, 0.6, 0.4))
		draw_texture_rect(TEX_CLOSE_BUTTON, close_rect, false)


func _ci_skill_box() -> Rect2:
	return Rect2(760, 322, 790, 140)


func _ci_rank_upgrade() -> Rect2:
	return Rect2(776, 424, 380, 32)


func _ci_skill_upgrade() -> Rect2:
	return Rect2(1170, 424, 380, 32)


func _ci_slot(i: int) -> Rect2:
	var column := i % 3
	var row := int(i / 3)
	return Rect2(776.0 + float(column) * 252.0, 526.0 + float(row) * 64.0, 238.0, 58.0)


func _ci_relic_page_back() -> Rect2:
	return Rect2(1420, 495, 32, 25)


func _ci_relic_page_next() -> Rect2:
	return Rect2(1458, 495, 32, 25)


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


func _text_wrap(font: Font, value: String, rect: Rect2, font_size: int, color: Color, max_lines: int = 4) -> void:
	# draw_string clips instead of wrapping; wrap body copy word by word.
	var words := value.split(" ")
	var line := ""
	var y := rect.position.y
	var lines := 0
	for w in words:
		var probe: String = (line + " " + w).strip_edges()
		if line != "" and font.get_string_size(probe, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > rect.size.x:
			_text(font, line, Rect2(rect.position.x, y, rect.size.x, font_size + 8), font_size, color)
			y += font_size + 6
			lines += 1
			if lines >= max_lines:
				return
			line = w
		else:
			line = probe
	if line != "" and lines < max_lines:
		_text(font, line, Rect2(rect.position.x, y, rect.size.x, font_size + 8), font_size, color)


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
	_draw_window_chrome(win, "CARD DETAIL", _ci_close())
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
	_text(SANS, "STRENGTH", Rect2(400, 694, 320, 16), 10, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SERIF_BOLD, "%d trained  \u2192  %d effective" % [int(unit["strength"]), int(game.modified_card(unit)["strength"])], Rect2(370, 714, 380, 24), 15, TEAL, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "CARD RANK %d / %d  \u00b7  DRILL LEVEL %d" % [game.card_rank(id), game.CARD_RANK_MAX, game.unit_level(id) + 1], Rect2(400, 750, 320, 20), 11, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	var meta := str(unit["type"]).to_upper()
	if unit.has("element"):
		meta += "  \u00b7  " + str(unit["element"]).to_upper()
	_text(SANS, meta, Rect2(400, 780, 320, 18), 11, glow, HORIZONTAL_ALIGNMENT_CENTER)
	if unit.has("family"):
		_text(SANS, str(unit["family"]).to_upper() + " FAMILY", Rect2(400, 804, 320, 18), 11, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "RARITY BASELINE  ·  " + game.rarity_stars(rarity),
			Rect2(400, 826, 320, 18), 9, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	# Right: name, skill, equipment collection and lineup controls.
	_text(SERIF_BOLD, str(unit["name"]), Rect2(760, 234, 790, 38), 30, INK if owned else MUTED)
	var line2 := rarity.to_upper() + "  \u00b7  " + str(unit["type"]).to_upper()
	if unit.has("element"):
		line2 += "  \u00b7  " + str(unit["element"]).to_upper()
	if unit.has("family"):
		line2 += "  \u00b7  %s FAMILY" % str(unit["family"]).to_upper()
	_text(SANS, line2, Rect2(760, 282, 790, 18), 12, glow)
	var sbox := _ci_skill_box()
	_draw_box(sbox, Color("0b161b"), Color(GOLD, 0.75 if _hovered(sbox) else 0.4))
	var skill: Dictionary = game.skill_for(unit)
	var sname := str(skill["name"])
	if SKILL_ICONS.has(sname):
		draw_texture_rect(SKILL_ICONS[sname], Rect2(778, 344, 46, 46), false)
	elif str(skill.get("element", "")) != "" and ICONS.has(str(skill["element"])):
		draw_texture_rect(ICONS[str(skill["element"])], Rect2(778, 344, 46, 46), false)
	_text(SANS, "SKILL  \u00b7  %s  ·  LEVEL %d / %d" % [sname, game.card_skill_level(id), game.CARD_SKILL_MAX_LEVEL], Rect2(842, 342, 690, 20), 13, GOLD)
	_text(SANS, game.card_skill_effect_summary(id), Rect2(842, 370, 690, 18), 12, TEAL)
	var pips := ""
	for p in range(game.passive_slots(rarity)):
		pips += "\u25cf"
	for p in range(3 - game.passive_slots(rarity)):
		pips += "\u25cb"
	_text(SANS, "PASSIVE SLOTS  " + pips, Rect2(842, 404, 300, 16), 10, MUTED)
	_text(SANS, "CLICK FOR DETAILS \u203a", Rect2(1230, 404, 306, 16), 10, GOLD if _hovered(sbox) else MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	var rank_cost := game.card_rank_upgrade_cost(id)
	var rank_label := "RANK MAX" if rank_cost < 0 else "RANK %d  \u2192  %d  ·  %d COINS" % [game.card_rank(id), game.card_rank(id) + 1, rank_cost]
	if not owned:
		rank_label = "OWN TO UPGRADE RANK"
	_draw_button(_ci_rank_upgrade(), rank_label, owned and rank_cost >= 0 and game.coins >= rank_cost)
	var skill_cost := game.card_skill_upgrade_cost(id)
	var skill_label := "NO INNATE SKILL"
	if game.card_has_innate_skill(id):
		skill_label = "SKILL MAX" if skill_cost < 0 else "SKILL %d  \u2192  %d  ·  %d COINS" % [game.card_skill_level(id), game.card_skill_level(id) + 1, skill_cost]
	if not owned:
		skill_label = "OWN TO TRAIN SKILL"
	_draw_button(_ci_skill_upgrade(), skill_label, owned and skill_cost >= 0 and game.coins >= skill_cost)
	_draw_box(Rect2(760, 482, 790, 214), Color("0b161b"), Color(GOLD, 0.4))
	_text(SANS, "EQUIPMENT COLLECTION", Rect2(776, 500, 300, 18), 12, GOLD)
	var relics := _ci_owned_relics()
	var relic_page_count := maxi(1, ceili(float(relics.size()) / float(game.MAX_ARTIFACTS_PER_CARD)))
	card_info_artifact_page = clampi(card_info_artifact_page, 0, relic_page_count - 1)
	var relic_page_start: int = card_info_artifact_page * int(game.MAX_ARTIFACTS_PER_CARD)
	_text(SANS, "EQUIPPED %d / %d  ·  OWNED %d" % [game.equipped_count(id), game.MAX_ARTIFACTS_PER_CARD, relics.size()],
			Rect2(1170, 500, 238, 18), 10, MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	var can_relic_page_back := card_info_artifact_page > 0
	var can_relic_page_next := card_info_artifact_page < relic_page_count - 1
	_draw_box(_ci_relic_page_back(), Color("294044") if can_relic_page_back else Color("111b20"),
			Color(GOLD, 0.7 if can_relic_page_back else 0.2))
	_draw_box(_ci_relic_page_next(), Color("294044") if can_relic_page_next else Color("111b20"),
			Color(GOLD, 0.7 if can_relic_page_next else 0.2))
	_text(SANS, "‹", _ci_relic_page_back(), 17, GOLD if can_relic_page_back else MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "›", _ci_relic_page_next(), 17, GOLD if can_relic_page_next else MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "%d / %d" % [card_info_artifact_page + 1, relic_page_count],
			Rect2(1500, 500, 36, 18), 9, MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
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
			draw_texture_rect(RELIC_ICONS.get(aid, ICONS["forge"]), Rect2(slot.position + Vector2(7, 7), Vector2(44, 44)), false)
			_text_wrap(SANS, str(art.get("name", "Unknown Relic")),
					Rect2(slot.position.x + 58, slot.position.y + 7, 170, 24), 9, INK, 2)
			_text(SANS, ownership_line, Rect2(slot.position.x + 58, slot.position.y + 37, 170, 14),
					8, TEAL if on_card else (GOLD if owner_id == "" else MUTED))
			var level := int(game.upgrades.get(aid, 0))
			if level > 0:
				draw_rect(Rect2(slot.end.x - 36, slot.position.y + 3, 31, 16), Color("071115", 0.92))
				_text(SANS, "+%d" % level, Rect2(slot.end.x - 36, slot.position.y + 4, 31, 14), 8, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		else:
			_draw_box(slot, Color("0a1216"), Color(GOLD, 0.42 if _hovered(slot) else 0.2))
			_text(SANS, "+", Rect2(slot.position.x + 8, slot.position.y + 9, 38, 38), 24, Color(GOLD, 0.5), HORIZONTAL_ALIGNMENT_CENTER)
			_text(SANS, "EMPTY", Rect2(slot.position.x + 52, slot.position.y + 10, 174, 16), 9, MUTED)
			_text(SANS, "BUY OR FIND A RELIC", Rect2(slot.position.x + 52, slot.position.y + 30, 174, 14), 8, Color(MUTED, 0.8))
	_text(SANS, "SELECT A RELIC TO INSPECT ITS EFFECT, SET BONUS, EQUIP AND UPGRADE OPTIONS",
			Rect2(776, 664, 740, 16), 9, MUTED)
	_draw_box(Rect2(760, 716, 790, 164), Color("0b161b"), Color(GOLD, 0.4))
	if not owned:
		_text(SANS, "SEALED \u2014 ANSWERED ONLY AT THE SUMMON RITE", Rect2(776, 738, 758, 18), 12, MUTED)
		_draw_button(_ci_lineup_summon(), "OPEN SUMMON RITE", true)
	elif selected:
		_text(SANS, "IN LINEUP AS #%d OF 8" % (game.selected.find(id) + 1), Rect2(776, 738, 758, 18), 13, GOLD)
		_draw_button(_ci_lineup_earlier(), "\u2039 EARLIER", false)
		_draw_button(_ci_lineup_later(), "LATER \u203a", false)
		_draw_button(_ci_lineup_remove(), "REMOVE FROM LINEUP", false)
	else:
		_text(SANS, "NOT IN LINEUP  \u00b7  %d / 8 SELECTED" % game.selected.size(), Rect2(776, 742, 758, 18), 13, MUTED)
		_draw_button(_ci_lineup_add(), "ADD TO LINEUP", true)
	if notice != "":
		_text(SANS, notice, Rect2(760, 894, 790, 20), 12, Color("e6ad94"))
	if card_info_skill:
		_draw_card_info_skill()
	if card_info_artifact != "":
		_draw_card_info_artifact()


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
	var icon_plate := Rect2(box.position.x + 40, box.position.y + 70, 128, 128)
	_draw_box(icon_plate, Color("0a1419"), Color(glow, 0.7))
	if SKILL_ICONS.has(sname):
		draw_texture_rect(SKILL_ICONS[sname], Rect2(icon_plate.position + Vector2(14, 14), Vector2(100, 100)), false)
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
	var art_rarity := str(art.get("rarity", "common"))
	var glow: Color = RARITY_COLORS.get(art_rarity, RARITY_COLORS["common"])
	var on_card: bool = str(game.equipment.get(aid, "")) == card_info_id
	var level := int(game.upgrades.get(aid, 0))
	var cost := game.upgrade_cost(aid)
	var icon_plate := Rect2(box.position.x + 40, box.position.y + 64, 140, 140)
	_draw_box(icon_plate, Color("0a1419"), Color(glow, 0.7))
	draw_texture_rect(RELIC_ICONS.get(aid, ICONS["forge"]), Rect2(icon_plate.position + Vector2(15, 15), Vector2(110, 110)), false)
	_text(SERIF_BOLD, str(art["name"]), Rect2(box.position.x + 210, box.position.y + 70, 580, 34), 26, INK)
	_text(SANS, art_rarity.to_upper() + " RELIC  \u00b7  SET " + str(art.get("set", "")).to_upper(), Rect2(box.position.x + 210, box.position.y + 112, 580, 18), 12, glow)
	_text_wrap(SANS, game.artifact_effect_label(art, level), Rect2(box.position.x + 210, box.position.y + 144, 580, 60), 15, TEAL, 3)
	_text(SANS, "UPGRADE LEVEL", Rect2(box.position.x + 40, box.position.y + 236, 300, 16), 11, MUTED)
	_text(SERIF_BOLD, "+%d" % level, Rect2(box.position.x + 40, box.position.y + 258, 90, 40), 32, GOLD)
	for p in range(game.MAX_UPGRADE):
		var pip := Rect2(box.position.x + 140.0 + float(p) * 34.0, box.position.y + 268, 26, 26)
		draw_rect(pip, GOLD if p < level else Color(0.16, 0.2, 0.22))
		draw_rect(pip, Color(GOLD, 0.6), false, 1)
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


func _deck_focus_id(units: Array, start: int) -> String:
	# Detail follows CLICKS only (pass-10 A2): never hover. Last clicked card,
	# else the head of the lineup.
	if deck_focus != "" and (deck_focus == str(GAME_STATE.HERO["id"])
			or not game.unit_by_id(deck_focus).is_empty()):
		return deck_focus
	var lineup := _deck_lineup()
	if lineup.size() > 0:
		return str(lineup[0]["id"])
	if units.size() > start:
		return str(units[start]["id"])
	return ""


func _deck_k(delay: float) -> float:
	# First-entry stagger (oil-ui): hero leads, cards follow at 60ms steps.
	# Reduced motion or a non-deck visit lands everything instantly.
	if game.reduced_motion or deck_entrance < 0.0:
		return 1.0
	return ease(clampf((elapsed - deck_entrance - delay) / 0.3, 0.0, 1.0), -1.6)


func _deck_push(rect: Rect2, k: float, key: String) -> bool:
	# Pass-10 A1: hover makes the card a LITTLE BIGGER and nothing else —
	# no tilt, no lateral shift. Eased per card; reduced motion snaps.
	var target := 1.0
	if k >= 0.999 and _hovered(rect):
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
	# Black Deck RE-style builder: big hero panel, 4x2 lineup grid, filter
	# rows underneath, then the paginated collection strip (study §4).
	deck_draw_dt = maxf(0.001, elapsed - deck_last_draw_t) if deck_last_draw_t >= 0.0 else 0.016
	deck_last_draw_t = elapsed
	if fx != null:
		fx.set_shimmer(Rect2(), null, false)
	_section_header("YOUR COLLECTION", "Hero & lineup",
			"Eight units in battle order — the hero always leads. Filter below; sealed cards open the Summon rite.")
	_draw_box(Rect2(305, 258, 1128, 66), Color("1a3034"), Color(GOLD, 0.6))
	_text(SANS, "LINEUP  %d / 8" % game.selected.size(), Rect2(325, 276, 260, 30),
			17, GOLD if game.deck_ready() else Color("e59c84"))
	_text(SANS, ("READY — THE ROAD AWAITS" if game.deck_ready() else "SELECT EXACTLY EIGHT UNITS"),
			Rect2(620, 282, 420, 22), 12, MUTED)
	_text(SANS, "BATTLE ORDER LEFT → RIGHT", Rect2(1050, 282, 360, 22), 11, MUTED,
			HORIZONTAL_ALIGNMENT_RIGHT)
	# Big hero portrait panel (page entry: hero leads the stagger).
	var hero_pushed := _deck_push(HERO_PANEL, _deck_k(0.0), "hero")
	_draw_deck_hero()
	_deck_gloss(HERO_PANEL)
	_deck_pop(hero_pushed)
	# Lineup grid: 4 columns x 2 rows, battle order, arrows to re-arrange.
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
			draw_rect(rect, Color(0.05, 0.09, 0.11, 0.55))
			draw_rect(rect, Color(GOLD, 0.16), false, 1)
			_text(SANS, "+", Rect2(rect.position.x, rect.position.y + 52, rect.size.x, 40),
					28, Color(GOLD, 0.35), HORIZONTAL_ALIGNMENT_CENTER)
			_text(SANS, "EMPTY SLOT", Rect2(rect.position.x, rect.position.y + 104, rect.size.x, 18),
					10, Color("6c7c80"), HORIZONTAL_ALIGNMENT_CENTER)
		_deck_pop(pushed)
	# Filter rows underneath the grid: kind (CardType) then mode (AttackType).
	_draw_deck_filters()
	# Collection label row + pagination + paginated strip.
	var coll := _deck_filtered_units()
	deck_page = clampi(deck_page, 0, _deck_page_count(coll) - 1)
	var start := deck_page * COLL_PAGE
	var sealed := 0
	if deck_kind != "hero":
		for unit in game.all_units():
			if deck_filter != "all" and str(unit["type"]) != deck_filter:
				continue
			if not game.owned.has(str(unit["id"])):
				sealed += 1
	_text(SANS, "COLLECTION", Rect2(757, 816, 170, 20), 12, GOLD)
	_text(SANS, "LINEUP %d / 8  ·  SEALED %d" % [game.selected.size(), sealed],
			Rect2(940, 816, 330, 20), 12, MUTED)
	_draw_button(Rect2(1300, 810, 64, 30), "\u2039", deck_page > 0)
	_draw_button(Rect2(1374, 810, 64, 30), "\u203a", deck_page < _deck_page_count(coll) - 1)
	for slot in range(mini(COLL_PAGE, coll.size() - start)):
		var s_rect := _deck_coll_rect(slot)
		var s_k := _deck_k(0.55 + 0.05 * float(slot))
		var s_pushed := _deck_push(s_rect, s_k, "coll:" + str(coll[start + slot]["id"]))
		_draw_coll_card(coll[start + slot], s_rect)
		_deck_gloss(s_rect)
		_deck_pop(s_pushed)
	var detail_id := _deck_focus_id(coll, start)
	_draw_deck_detail(detail_id)
	# Rarity beam around the detail frame (colour = frame colour, pass-10 A3).
	var detail_rarity := "common"
	if detail_id == str(GAME_STATE.HERO["id"]):
		detail_rarity = str(GAME_STATE.HERO["rarity"])
	elif not game.unit_by_id(detail_id).is_empty():
		detail_rarity = str(game.unit_by_id(detail_id)["rarity"])
	var detail_tier := _rarity_tier(detail_rarity)
	if detail_tier > 0:
		_draw_frame_beam(Rect2(1490, 258, 380, 592),
				RARITY_COLORS.get(detail_rarity, RARITY_COLORS["common"]), detail_tier)
	# Footer readiness + campaign entry; notice sits under the hero panel.
	_text(SANS, ("READY FOR BATTLE  ·  %d / 8 UNITS" % game.selected.size()) if game.deck_ready()
			else ("SELECT EXACTLY EIGHT  ·  %d / 8" % game.selected.size()),
			Rect2(757, 1004, 370, 20), 13, GOLD if game.deck_ready() else Color("e59c84"))
	_draw_button(Rect2(1150, 994, 295, 46), "VIEW CAMPAIGN", true)
	if notice != "":
		_text(SANS, notice, Rect2(305, 866, 430, 44), 13, Color("e6ad94"))

func _draw_deck_card(unit: Dictionary, rect: Rect2) -> void:
	# Lineup grid card (156x200): arrows set battle order, badge shows slot.
	var id: String = unit["id"]
	var is_hero: bool = id == str(GAME_STATE.HERO["id"])
	var rarity := str(unit.get("rarity", "common"))
	var glow: Color = RARITY_COLORS.get(rarity, RARITY_COLORS["common"])
	var hover := _hovered(rect)
	draw_rect(rect, Color("1d3238") if hover else Color("132229"))
	if hover:
		for i in range(4, 0, -1):
			draw_rect(rect.grow(float(i) * 2.0), Color(glow, 0.07 * float(i)))
	draw_rect(rect, Color(GOLD, 0.9 if hover else 0.75), false, 2 if hover else 1)
	var frame_key := ("hero-" if is_hero else "unit-") + rarity
	var frame: Texture2D = CARD_FRAMES.get(frame_key, HERO_FRAME if is_hero else UNIT_FRAME)
	# The card frame's measured aperture is much narrower than its outer edge.
	# Limit the art height so the lineup name/stat rows remain clear below it.
	var portrait := _card_frame_aperture(rect, frame_key, 84.0)
	draw_rect(portrait, Color("17282d"))
	_draw_portrait(unit, portrait)
	draw_texture_rect(frame, rect, false)
	if fx != null and hover and (rarity == "epic" or rarity == "legendary"):
		fx.set_shimmer(Rect2(rect.position + (PAGE_CENTER_OFFSET if page_draw_active else Vector2.ZERO), rect.size),
				frame, true)
	# Rarity light runs the frame ON TOP of the frame art (portrait+frame+effect).
	_draw_frame_beam(rect, glow, _rarity_tier(rarity))
	# Slot badge (battle order) top-left; reorder arrows top-right.
	var badge := Rect2(rect.position.x + 6, rect.position.y + 6, 34, 24)
	draw_rect(badge, Color("0d1a20", 0.92))
	draw_rect(badge, Color(GOLD, 0.7), false, 1)
	_text(SANS, "#%d" % (game.selected.find(id) + 1), Rect2(badge.position.x, badge.position.y + 3, badge.size.x, 18),
			12, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	var earlier := Rect2(rect.end.x - 74, rect.position.y + 6, 32, 24)
	var later := Rect2(rect.end.x - 38, rect.position.y + 6, 32, 24)
	_draw_box(earlier, Color("2a4046") if _hovered(earlier) else Color("15252b"), Color(GOLD, 0.5))
	_draw_box(later, Color("2a4046") if _hovered(later) else Color("15252b"), Color(GOLD, 0.5))
	_text(SANS, "\u2039", Rect2(earlier.position.x, earlier.position.y + 2, earlier.size.x, 20),
			16, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "\u203a", Rect2(later.position.x, later.position.y + 2, later.size.x, 20),
			16, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SERIF_BOLD, unit["name"], Rect2(rect.position.x + 6, rect.position.y + 136, 144, 18),
			13, INK, HORIZONTAL_ALIGNMENT_CENTER)
	var trait_label := str(unit.get("element", "")).to_upper()
	if unit.get("passive", "") == "regenerate":
		trait_label = "REGEN +1"
	var type_line := str(unit["type"]).to_upper() + ("  ·  " + trait_label if trait_label != "" else "")
	_text(SANS, type_line, Rect2(rect.position.x + 6, rect.position.y + 156, 144, 14),
			9, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SERIF_BOLD, str(game.modified_card(unit)["strength"]),
			Rect2(rect.position.x + 6, rect.position.y + 170, 144, 22), 16, GOLD, HORIZONTAL_ALIGNMENT_CENTER)


func _draw_coll_card(unit: Dictionary, rect: Rect2) -> void:
	# Collection strip card (106x136): tap toggles the lineup; sealed opens summon.
	var id: String = unit["id"]
	var owned: bool = game.owned.has(id)
	var selected: bool = game.selected.has(id)
	var rarity := str(unit.get("rarity", "common"))
	var glow: Color = RARITY_COLORS.get(rarity, RARITY_COLORS["common"])
	var hover := _hovered(rect)
	draw_rect(rect, Color("1d3238") if hover else Color("132229"))
	if selected:
		for i in range(3, 0, -1):
			draw_rect(rect.grow(float(i) * 2.0), Color(glow, 0.08 * float(i)))
	draw_rect(rect, Color(GOLD, 0.85 if (hover or selected) else 0.35), false, 2 if (hover or selected) else 1)
	_draw_frame_beam(rect, glow, _rarity_tier(rarity))
	var portrait := Rect2(rect.position.x + 6, rect.position.y + 6, 94, 72)
	draw_rect(portrait, Color("17282d"))
	if id == str(GAME_STATE.HERO["id"]):
		draw_texture_rect(HERO_PORTRAIT, Rect2(portrait.position.x + 11, portrait.position.y, 50, 50), false)
	else:
		_draw_art_cover(_unit_portrait(id), portrait)
	_text(SERIF_BOLD, unit["name"], Rect2(rect.position.x + 4, rect.position.y + 82, 98, 16),
			11, INK if owned else MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SERIF_BOLD, str(game.modified_card(unit)["strength"]),
			Rect2(rect.position.x + 4, rect.position.y + 100, 98, 18), 14, GOLD if owned else MUTED,
			HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, rarity.to_upper(), Rect2(rect.position.x + 4, rect.position.y + 120, 98, 12),
			8, glow if owned else Color("6c7c80"), HORIZONTAL_ALIGNMENT_CENTER)
	if selected:
		var badge := Rect2(rect.end.x - 30, rect.position.y + 4, 26, 18)
		draw_rect(badge, Color("0d1a20", 0.92))
		_text(SANS, "#%d" % (game.selected.find(id) + 1), Rect2(badge.position.x, badge.position.y + 2, badge.size.x, 14),
				10, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	if not owned:
		draw_rect(rect, Color(0.02, 0.04, 0.05, 0.62))
		draw_texture_rect(LOCK_ICON, Rect2(rect.position.x + 37, rect.position.y + 34, 32, 32), false)
		_text(SANS, "SEALED", Rect2(rect.position.x + 4, rect.position.y + 78, 98, 16),
				10, MUTED, HORIZONTAL_ALIGNMENT_CENTER)


func _draw_deck_hero() -> void:
	# Big hero portrait panel: art leads, stats column right, ability below.
	var rect := HERO_PANEL
	_draw_box(rect, Color("16272e"), Color(GOLD, 0.75))
	_draw_frame_beam(rect, GOLD, _rarity_tier(str(GAME_STATE.HERO["rarity"])))
	var art := Rect2(rect.position.x + 16, rect.position.y + 16, 268, 268)
	draw_texture_rect(HERO_PORTRAIT, art, false)
	draw_rect(art, Color(GOLD, 0.7), false, 2)
	# The screen's single ambient motion: a slow sheen sweep over the portrait.
	if not game.reduced_motion:
		var sweep := fposmod(elapsed * 0.05, 1.25) - 0.25
		var band := Rect2(art.position.x + sweep * art.size.x, art.position.y, 56, art.size.y)
		draw_rect(band, Color(1, 1, 1, 0.06))
	var col_x := rect.position.x + 300
	_text(SERIF_BOLD, str(GAME_STATE.HERO["name"]).to_upper(), Rect2(col_x, rect.position.y + 20, 118, 76),
			19, INK)
	_text(SANS, "HERO  ·  LEADS THE LINEUP", Rect2(col_x, rect.position.y + 104, 118, 32),
			10, GOLD)
	_text(SANS, "MELEE", Rect2(col_x, rect.position.y + 140, 118, 16), 10, MUTED)
	_text(SERIF_BOLD, str(game.modified_card(GAME_STATE.HERO)["strength"]),
			Rect2(col_x, rect.position.y + 162, 118, 44), 34, GOLD)
	_text(SANS, "STRENGTH", Rect2(col_x, rect.position.y + 208, 118, 16), 10, MUTED)
	var rarity := str(GAME_STATE.HERO.get("rarity", "rare"))
	_text(SANS, rarity.to_upper(), Rect2(col_x, rect.position.y + 234, 118, 16), 10,
			RARITY_COLORS.get(rarity, RARITY_COLORS["common"]))
	# Ability plate under the portrait.
	var ability := Rect2(rect.position.x + 16, rect.position.y + 300, 398, 116)
	_draw_box(ability, Color("112026"), Color(GOLD, 0.4))
	_text(SANS, "HERO ABILITY", Rect2(ability.position.x + 14, ability.position.y + 10, 370, 16),
			10, MUTED)
	_text(SERIF_BOLD, "RALLY", Rect2(ability.position.x + 14, ability.position.y + 30, 370, 24),
			17, GOLD)
	_text(SANS, "+3 STRENGTH FOR FOUR TURNS", Rect2(ability.position.x + 14, ability.position.y + 58, 370, 18),
			11, INK)
	_text(SANS, "COOLDOWN 4  ·  CAST AT THE START OF YOUR TURN",
			Rect2(ability.position.x + 14, ability.position.y + 82, 370, 18), 10, MUTED)
	_text(SANS, "The hero always leads the lineup and cannot be removed.",
			Rect2(rect.position.x + 16, rect.position.y + 432, 398, 40), 11, MUTED)


func _draw_deck_filters() -> void:
	# Two filter rows under the grid (Black Deck RE): kind then attack mode.
	var kind_ids := ["all", "hero", "units"]
	var kind_labels := ["ALL", "HEROES", "UNITS"]
	var mode_ids := ["all", "melee", "ranged"]
	var mode_labels := ["ALL", "MELEE", "RANGED"]
	for i in range(3):
		var chip := Rect2(DECK_KIND_ROW.position.x + i * 114.0, DECK_KIND_ROW.position.y, 106, 38)
		var active: bool = deck_kind == kind_ids[i]
		_draw_box(chip, Color("2a4046") if active or _hovered(chip) else Color("15252b"),
				Color(GOLD, 0.85 if active else 0.4))
		_text(SANS, kind_labels[i], Rect2(chip.position.x, chip.position.y + 10, chip.size.x, 20),
				12, GOLD if active else MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(3):
		var mode_chip := Rect2(DECK_ATTACK_ROW.position.x + i * 114.0, DECK_ATTACK_ROW.position.y, 106, 38)
		var mode_active: bool = deck_filter == mode_ids[i]
		_draw_box(mode_chip, Color("2a4046") if mode_active or _hovered(mode_chip) else Color("15252b"),
				Color(GOLD, 0.85 if mode_active else 0.4))
		_text(SANS, mode_labels[i], Rect2(mode_chip.position.x, mode_chip.position.y + 10, mode_chip.size.x, 20),
				12, GOLD if mode_active else MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	draw_line(Vector2(1095, DECK_KIND_ROW.position.y + 6), Vector2(1095, DECK_KIND_ROW.end.y - 6),
			Color(GOLD, 0.3), 1)

func _draw_deck_detail(id: String) -> void:
	var panel := Rect2(1490, 258, 380, 592)
	_draw_box(panel, Color("14252b"), Color(GOLD, 0.5))
	if id == str(GAME_STATE.HERO["id"]):
		_draw_deck_hero_detail()
		return
	var unit := game.unit_by_id(id)
	if unit.is_empty():
		_text(SANS, "Select a card to inspect it.", Rect2(1510, 320, 340, 24), 13, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		return
	var rarity := str(unit.get("rarity", "common"))
	var glow: Color = RARITY_COLORS.get(rarity, RARITY_COLORS["common"])
	var owned: bool = game.owned.has(id)
	var selected: bool = game.selected.has(id)
	_text(SANS, "CARD DETAIL", Rect2(1510, 274, 340, 18), 11, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	var detail_frame := Rect2(1570, 292, 220, 300)
	var detail_frame_key := "unit-" + rarity
	var detail_texture: Texture2D = CARD_FRAMES.get(detail_frame_key, UNIT_FRAME)
	var portrait := _card_frame_aperture(detail_frame, detail_frame_key)
	draw_rect(portrait, Color("17282d"))
	_draw_art_cover(_unit_portrait(id), portrait)
	draw_texture_rect(detail_texture, detail_frame, false)
	_draw_frame_beam(detail_frame, glow, _rarity_tier(rarity))
	_text(SERIF_BOLD, unit["name"], Rect2(1510, 604, 340, 26), 19, INK if owned else MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	var line2 := rarity.to_upper() + "  ·  " + str(unit["type"]).to_upper()
	if unit.has("element"):
		line2 += "  ·  " + str(unit["element"]).to_upper()
	if unit.has("family"):
		line2 += "  ·  %s FAMILY" % str(unit["family"]).to_upper()
	_text(SANS, line2, Rect2(1510, 634, 340, 18), 11, glow, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "STRENGTH  %d base  \u2192  %d with artifacts" % [int(unit["strength"]), int(game.modified_card(unit)["strength"])], Rect2(1510, 660, 340, 18), 12, TEAL, HORIZONTAL_ALIGNMENT_CENTER)
	# Card skill block (pass-10 H): innate element skill + passive slots.
	var skill: Dictionary = game.skill_for(unit)
	if SKILL_ICONS.has(str(skill["name"])):
		draw_texture_rect(SKILL_ICONS[str(skill["name"])], Rect2(1814, 680, 30, 30), false)
	_text(SANS, "SKILL  ·  %s" % str(skill["name"]), Rect2(1510, 682, 340, 16), 11, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, str(skill["text"]), Rect2(1510, 700, 340, 16), 10, TEAL, HORIZONTAL_ALIGNMENT_CENTER)
	var slots: int = game.passive_slots(rarity)
	var pips := ""
	for p in range(3):
		pips += "\u25cf" if p < slots else "\u25cb"
	_text(SANS, "PASSIVE SLOTS  %s" % pips, Rect2(1510, 718, 340, 14), 9, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	var equip_line := "ARTIFACTS  "
	var first := true
	for artifact in game.equipment:
		if str(game.equipment[artifact]) == id:
			equip_line += (", " if not first else "") + str(game.artifact_by_id(artifact).get("name", artifact))
			first = false
	if first:
		equip_line += "none"
	_text(SANS, equip_line, Rect2(1510, 734, 340, 16), 10, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	if not owned:
		_text(SANS, "SEALED — ANSWERED ONLY AT THE SUMMON RITE", Rect2(1510, 754, 340, 16), 10, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		_draw_button(Rect2(1510, 776, 340, 56), "OPEN SUMMON RITE", false)
	elif selected:
		_text(SANS, "IN LINEUP AS #%d OF 8" % (game.selected.find(id) + 1), Rect2(1510, 752, 340, 16), 12, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		_draw_button(Rect2(1510, 772, 160, 40), "\u2039 EARLIER", false)
		_draw_button(Rect2(1690, 772, 160, 40), "LATER \u203a", false)
		_draw_button(Rect2(1510, 816, 340, 30), "REMOVE FROM LINEUP", false)
	else:
		_text(SANS, "NOT IN LINEUP  ·  %d / 8 SELECTED" % game.selected.size(), Rect2(1510, 754, 340, 16), 12, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		_draw_button(Rect2(1510, 776, 340, 56), "ADD TO LINEUP", true)


func _draw_deck_hero_detail() -> void:
	# Hero inspection panel: portrait, stats, ability — no roster controls.
	_text(SANS, "HERO DETAIL", Rect2(1510, 274, 340, 18), 11, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	var portrait := Rect2(1580, 302, 200, 200)
	draw_texture_rect(HERO_PORTRAIT, portrait, false)
	_text(SERIF_BOLD, str(GAME_STATE.HERO["name"]), Rect2(1510, 522, 340, 28), 20, INK,
			HORIZONTAL_ALIGNMENT_CENTER)
	var rarity := str(GAME_STATE.HERO.get("rarity", "rare"))
	_text(SANS, "HERO  ·  " + rarity.to_upper() + "  ·  MELEE", Rect2(1510, 556, 340, 18), 11,
			RARITY_COLORS.get(rarity, RARITY_COLORS["common"]), HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "STRENGTH  %d" % int(game.modified_card(GAME_STATE.HERO)["strength"]),
			Rect2(1510, 582, 340, 20), 13, TEAL, HORIZONTAL_ALIGNMENT_CENTER)
	var ability := Rect2(1510, 616, 340, 116)
	_draw_box(ability, Color("112026"), Color(GOLD, 0.4))
	_text(SANS, "HERO ABILITY", Rect2(1524, 626, 312, 16), 10, MUTED)
	_text(SERIF_BOLD, "RALLY", Rect2(1524, 646, 312, 24), 17, GOLD)
	_text(SANS, "+3 STRENGTH FOR FOUR TURNS", Rect2(1524, 674, 312, 18), 11, INK)
	_text(SANS, "COOLDOWN 4", Rect2(1524, 698, 312, 18), 10, MUTED)
	_text(SANS, "The hero always leads the lineup.", Rect2(1510, 748, 340, 18), 12, GOLD,
			HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "No roster controls — the Wayfarer marches regardless.", Rect2(1510, 774, 340, 40),
			11, MUTED, HORIZONTAL_ALIGNMENT_CENTER)

func _draw_desktop_inventory() -> void:
	_draw_page_backdrop(VAULT_BG)
	_section_header("ARTIFACT COLLECTION", "Equip your cards", "Each artifact is unique: stars show its rarity, every piece has a named ability, and 2+ pieces of one set power the card up.")
	var cards := _inventory_cards()
	var card: Dictionary = cards[inventory_card_index]
	var card_id: String = card["id"]
	_draw_box(Rect2(305, 267, 1565, 86), Color("1a3034"), Color(GOLD, 0.6))
	_text(SANS, "‹", Rect2(315, 278, 65, 45), 29, INK, HORIZONTAL_ALIGNMENT_CENTER)
	_draw_portrait(card, Rect2(405, 275, 48, 68))
	_text(SERIF_BOLD, card["name"], Rect2(470, 277, 500, 28), 20, INK)
	_text(SANS, "%d STRENGTH   ·   %d / 6 ARTIFACTS" % [game.modified_card(card)["strength"], game.equipped_count(card_id)], Rect2(470, 316, 650, 20), 12, GOLD)
	_text(SANS, "SELECT CARD", Rect2(1530, 301, 190, 20), 11, MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	_text(SANS, "›", Rect2(1787, 278, 65, 45), 29, INK, HORIZONTAL_ALIGNMENT_CENTER)
	var relics: Array = []
	for artifact in GAME_STATE.ARTIFACTS:
		if game.artifacts_owned.has(str(artifact["id"])):
			relics.append(artifact)
	var relic_page_total := maxi(1, ceili(float(relics.size()) / 6.0))
	inventory_relic_page = clampi(inventory_relic_page, 0, relic_page_total - 1)
	var page_relics: Array = relics.slice(inventory_relic_page * 6, inventory_relic_page * 6 + 6)
	for i in range(page_relics.size()):
		var item: Dictionary = page_relics[i]
		var id: String = item["id"]
		var rect := Rect2(305 + i * 263, 391, 250, 375)
		var level := int(game.upgrades.get(id, 0))
		var owner: String = game.equipment.get(id, "")
		var equipped := owner == card_id
		draw_rect(rect.grow(7), Color(0, 0, 0, 0.45))
		if TEX_GLOW_GOLD != null:
			draw_texture_rect(TEX_GLOW_GOLD, Rect2(rect.position + Vector2(-24, -18), rect.size + Vector2(48, 40)), false, Color(1, 0.86, 0.55, 0.30 if equipped else 0.14))
		_draw_box(rect, Color("182b30"), Color(GOLD, 0.65) if equipped else Color("435456"))
		var rarity := str(item.get("rarity", "common"))
		_text(SANS, game.rarity_stars(rarity), Rect2(rect.position.x + 10, 397, 230, 16),
				12, RARITY_COLORS.get(rarity, GOLD), HORIZONTAL_ALIGNMENT_CENTER)
		draw_texture_rect(RELIC_ICONS.get(id, ICONS["forge"]), Rect2(rect.position.x + 75, 411, 100, 100), false)
		_text(SERIF_BOLD, "%s  +%d" % [item["name"], level], Rect2(rect.position.x + 10, 527, 230, 26), 17, INK, HORIZONTAL_ALIGNMENT_CENTER)
		var bonus := ""
		if int(item["flat"]) > 0:
			bonus = "+%d STRENGTH" % (int(item["flat"]) + level)
		elif int(item["percent"]) > 0:
			bonus = "+%d%% BASE STRENGTH" % (int(item["percent"]) + 5 * level)
		else:
			bonus = game.artifact_effect_label(item, level)
		_text(SANS, "%s  ·  %s" % [str(item.get("ability", "")), bonus], Rect2(rect.position.x + 6, 560, 238, 20), 11, TEAL, HORIZONTAL_ALIGNMENT_CENTER)
		var owner_label := "Unequipped" if owner == "" else "Equipped: " + str(game.card_by_id(owner).get("name", "Unknown"))
		_text(SANS, owner_label, Rect2(rect.position.x + 10, 586, 230, 16), 10, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		# Set tracker for THIS card: pieces worn and the power-up they grant.
		var set_name := str(item.get("set", ""))
		if set_name != "":
			var progress: Dictionary = game.set_progress(card_id).get(set_name, {"pieces": 0, "bonus": 0})
			var pieces := int(progress.get("pieces", 0))
			var bonus_pct := int(progress.get("bonus", 0))
			var set_size := 0
			for artifact in GAME_STATE.ARTIFACTS:
				if str(artifact.get("set", "")) == set_name:
					set_size += 1
			var set_label := "%s  %d / %d" % [str(GAME_STATE.SET_NAMES.get(set_name, set_name)), pieces, set_size]
			if bonus_pct > 0:
				set_label += "  \u2192  +%d%%" % bonus_pct
			_text(SANS, set_label, Rect2(rect.position.x + 6, 608, 238, 16),
					10, GOLD if bonus_pct > 0 else MUTED, HORIZONTAL_ALIGNMENT_CENTER)
			var ability_label := str(game.set_ability_label(set_name, pieces))
			if ability_label != "":
				_text(SANS, ability_label, Rect2(rect.position.x + 6, 624, 238, 14),
						9, TEAL, HORIZONTAL_ALIGNMENT_CENTER)
		_draw_button(Rect2(rect.position.x + 20, 640, 210, 48), "UNEQUIP" if equipped else "EQUIP", false)
		var cost: int = game.upgrade_cost(id)
		_draw_button(Rect2(rect.position.x + 20, 700, 210, 48), "MAX LEVEL" if cost < 0 else "UPGRADE  ·  %d" % cost, false)
	_text(SANS, "%d COINS" % game.coins, Rect2(305, 839, 450, 24), 15, GOLD)
	if relic_page_total > 1:
		_draw_button(Rect2(770, 832, 48, 40), "\u2039", inventory_relic_page > 0)
		_text(SANS, "PAGE %d / %d" % [inventory_relic_page + 1, relic_page_total], Rect2(830, 840, 200, 24), 13, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		_draw_button(Rect2(1040, 832, 48, 40), "\u203a", inventory_relic_page < relic_page_total - 1)
	if notice != "":
		_text(SANS, notice, Rect2(305, 885, 1200, 24), 13, MUTED)
	# Relic ledger: fills the open right side with collection bookkeeping.
	var ledger_x := 305.0 + float(relics.size()) * 263.0 + 18.0
	if ledger_x + 260.0 <= 1870.0:
		var ledger := Rect2(ledger_x, 391.0, 1870.0 - ledger_x, 375.0)
		_nine_slice(TEX_GILT, ledger, 18.0)
		var lx := ledger.position.x + 28.0
		var lw := ledger.size.x - 56.0
		_text(SANS, "RELIC LEDGER", Rect2(lx, 415, lw, 22), 14, GOLD)
		draw_texture_rect(TEX_RULE, Rect2(lx, 442, minf(lw, 420.0), 16), false, Color(1, 1, 1, 0.9))
		var upgrade_total := 0
		for up in game.upgrades.values():
			upgrade_total += int(up)
		var rows := [
			["RECOVERED", "%d  /  %d" % [relics.size(), GAME_STATE.ARTIFACTS.size()]],
			["EQUIPPED", str(game.equipment.size())],
			["UPGRADES BOUGHT", str(upgrade_total)],
			["COIN PURSE", str(game.coins)],
		]
		for row_i in range(rows.size()):
			var row_y := 486 + row_i * 44
			_text(SANS, str(rows[row_i][0]), Rect2(lx, row_y, lw * 0.6, 20), 12, MUTED)
			_text(SERIF_BOLD, str(rows[row_i][1]), Rect2(lx, row_y - 4, lw, 26), 18, INK, HORIZONTAL_ALIGNMENT_RIGHT)
			draw_line(Vector2(lx, row_y + 30), Vector2(lx + lw, row_y + 30), Color(GOLD, 0.25), 1)
		_text(SANS, "Relics remember their keepers.", Rect2(lx, 676, lw, 20), 12, MUTED, HORIZONTAL_ALIGNMENT_CENTER)

func _open_results(victory: bool) -> void:
	results_open = true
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
			var verdict := "The Ashen Road remembers." if stars >= 3 else ("The road takes its due." if stars == 2 else "Every scar is a lesson.")
			_text(SANS, "%d / 3 STARS  ·  %s" % [stars, verdict], Rect2(590, 516, 1000, 24), 14, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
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
		_text(SANS, "Your deck will remember this. The circle still answers.", Rect2(590, 380, 1000, 26), 16, INK, HORIZONTAL_ALIGNMENT_CENTER)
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
			var artifact_icon: Texture2D = RELIC_ICONS.get(battle_dungeon_artifact, TEX_CARD_FACE)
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
	_draw_button(Rect2(940, 800, 300, 56), return_label, true)

func _build_town_viewport() -> void:
	# Town trophy: original records-medallion GLB under warm/cool gallery light.
	town_viewport = SubViewport.new()
	town_viewport.size = Vector2i(430, 250)
	town_viewport.transparent_bg = true
	town_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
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
	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-40, -30, 0)
	key_light.light_color = Color("ffe2b0")
	key_light.light_energy = 1.4
	town_viewport.add_child(key_light)
	var rim := OmniLight3D.new()
	rim.position = Vector3(-2.5, 2.5, -1.5)
	rim.light_color = Color("6fd0de")
	rim.light_energy = 14.0
	rim.omni_range = 8.0
	town_viewport.add_child(rim)

func _update_town(delta: float) -> void:
	if town_medallion_spin != null and modal == "town" and not game.reduced_motion:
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
	_draw_page_backdrop(TOWN_HALL)
	_section_header("THE TOWN HALL", "Shelter on the Ashen Road", "Records of your expedition and the services that keep it moving.")
	_text(SANS, "%d TOKENS  ·  %d COINS" % [game.tokens, game.coins], Rect2(1405, 274, 460, 26), 16, GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	# BDe TownHallWindow: SwapStateButton tab strip with one panel per tab.
	var tabs := ["SERVICES", "RECORDS", "FACTIONS"]
	for t in range(3):
		_draw_tab(_town_tab_rect(t), tabs[t], town_tab == t)
	if town_tab == 0:
		_draw_town_services()
	elif town_tab == 1:
		_draw_town_records()
	else:
		_draw_town_factions()
	if notice != "":
		_text(SANS, notice, Rect2(305, 944, 1545, 22), 13, Color("e6ad94"))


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
		_draw_box(rect, Color("1e3439") if hovered else Color("16272d"), Color(GOLD, 0.85) if hovered else Color(GOLD, 0.5))
		draw_texture_rect(ICONS.get(str(entry[2]), ICONS["town"]), Rect2(rect.position + Vector2(44, 60), Vector2(150, 150)), false, Color(1, 1, 1, 0.95))
		_text(SERIF_BOLD, str(entry[0]), Rect2(rect.position.x + 234, rect.position.y + 64, 490, 34), 24, INK)
		_text(SANS, str(entry[1]), Rect2(rect.position.x + 234, rect.position.y + 110, 490, 24), 14, MUTED)
		draw_line(Vector2(rect.position.x + 234, rect.position.y + 156),
				Vector2(rect.position.x + 716, rect.position.y + 156), Color(GOLD, 0.3), 1)
		_text(SANS, "OPEN  \u203a", Rect2(rect.position.x + 234, rect.position.y + 186, 490, 22), 13, TEAL)


func _draw_town_records() -> void:
	_draw_box(Rect2(505, 360, 920, 460), Color("101d23", 0.94), Color(GOLD, 0.45))
	_text(SERIF_BOLD, "RECORDS OF THE ROAD", Rect2(545, 388, 840, 34), 22, INK, HORIZONTAL_ALIGNMENT_CENTER)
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
		_draw_box(rect, Color("16272d"), Color(tint, 0.7))
		_text(SERIF_BOLD, str(GAME_STATE.FACTION_NAMES.get(element, element.to_upper())), Rect2(rect.position.x + 28, rect.position.y + 26, 420, 32), 24, tint)
		_text(SANS, "LVL %d  /  %d" % [level, GAME_STATE.FACTION_MAX_LEVEL], Rect2(rect.position.x + 28, rect.position.y + 70, 300, 24), 14, MUTED)
		_text(SANS, "+%d%% STRENGTH TO EVERY %s UNIT" % [game.faction_boost(element), str(element).to_upper()], Rect2(rect.position.x + 28, rect.position.y + 108, 560, 24), 14, TEAL)
		_text(SANS, "Bindings persist with your save and stack with relic bonuses.", Rect2(rect.position.x + 28, rect.position.y + 144, 560, 22), 12, MUTED)
		# Big level anchor on the right (BDe stat block).
		_text(SERIF_BOLD, str(level), Rect2(rect.position.x + 560, rect.position.y + 34, 170, 74), 52, tint, HORIZONTAL_ALIGNMENT_CENTER)
		_text(SANS, "LEVEL", Rect2(rect.position.x + 560, rect.position.y + 110, 170, 18), 10, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		if maxed:
			_text(SERIF_BOLD, "MAXIMUM BINDING", Rect2(rect.position.x + 28, rect.position.y + 188, 400, 30), 17, GOLD)
		else:
			_draw_button(Rect2(rect.position.x + 28, rect.position.y + 184, 240, 50), "%d COINS" % int(game.faction_cost(element)), afford)


func _faction_rect(index: int) -> Rect2:
	var col := index % 2
	var row := int(index / 2)
	return Rect2(305.0 + float(col) * 805.0, 390.0 + float(row) * 270.0, 760.0, 250.0)


func _draw_tab(tab: Rect2, label: String, active: bool) -> void:
	var tab_hover: bool = not active and _hovered(tab)
	_draw_box(tab, Color("1c3138") if active else Color("15272d" if tab_hover else "101d23", 0.9),
			Color(GOLD, 0.85 if active else (0.6 if tab_hover else 0.35)))
	_text(SERIF_BOLD, label, Rect2(tab.position.x, tab.position.y + 10, tab.size.x, 26), 15,
			GOLD if active else MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	if active:
		# BDe TabsBG marker: gold underline seating the tab on its panel.
		draw_rect(Rect2(tab.position.x + 6, tab.end.y - 4, tab.size.x - 12, 4), Color(GOLD, 0.95))


func _town_tab_rect(i: int) -> Rect2:
	return Rect2(305.0 + float(i) * 186.0, 296.0, 170.0, 44.0)

func _desktop_town_click(pos: Vector2) -> void:
	for t in range(3):
		if _town_tab_rect(t).has_point(pos):
			town_tab = t
			notice = ""
			_fx_page_ping(_town_tab_rect(t).get_center(), GOLD, 88.0)
			return
	if town_tab == 0:
		for entry in _town_services():
			if (entry[0] as Rect2).has_point(pos):
				_navigate(str(entry[1]))
				return
	elif town_tab == 2:
		for i in range(GAME_STATE.FACTIONS.size()):
			if _faction_rect(i).has_point(pos):
				var element: String = GAME_STATE.FACTIONS[i]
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
	# Circuit totem: original arena-totem GLB under firelight.
	arena_viewport = SubViewport.new()
	arena_viewport.size = Vector2i(470, 400)
	arena_viewport.transparent_bg = true
	arena_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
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
	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-38, -25, 0)
	key_light.light_color = Color("ffd9a6")
	key_light.light_energy = 1.5
	arena_viewport.add_child(key_light)
	var rim := OmniLight3D.new()
	rim.position = Vector3(-2.4, 3.0, -1.4)
	rim.light_color = Color("7fb8d8")
	rim.light_energy = 12.0
	rim.omni_range = 8.0
	arena_viewport.add_child(rim)
	var ember := OmniLight3D.new()
	ember.position = Vector3(1.8, 1.2, 2.0)
	ember.light_color = Color("ffb066")
	ember.light_energy = 10.0
	ember.omni_range = 7.0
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
			var chest_light := OmniLight3D.new()
			chest_light.position = Vector3(1.55, 1.1, 1.4)
			chest_light.light_color = Color("ffd9a6")
			chest_light.light_energy = 7.0
			chest_light.omni_range = 3.5
			arena_viewport.add_child(chest_light)

func _update_arena(delta: float) -> void:
	if arena_totem_spin != null and modal == "arena" and not game.reduced_motion:
		arena_totem_spin.rotation.y += delta * 0.35

func _draw_desktop_arena() -> void:
	_draw_page_backdrop(ARENA_BG)
	_section_header("THE ASHEN CIRCUIT", "Exhibition bouts", "Three fixed bouts, fixed purses. No stars, no stage progress — coin and crowns only.")
	_text(SANS, "%d COINS" % game.coins, Rect2(1465, 274, 400, 26), 16, GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	# Circuit totem trophy in its own viewport.
	_draw_box(Rect2(305, 300, 470, 550), Color("101d23", 0.94), Color(GOLD, 0.45))
	_text(SERIF_BOLD, "CIRCUIT TOTEM", Rect2(325, 320, 430, 30), 20, INK, HORIZONTAL_ALIGNMENT_CENTER)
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
		_draw_box(rect, Color("1e3439") if hovered else Color("16272d"), Color(GOLD, 0.85) if hovered else Color(GOLD, 0.5))
		var card_frame := Rect2(rect.position.x + 17, rect.position.y + 7, 106, 142)
		var frame_key := "unit-rare"
		var card_art := _card_frame_aperture(card_frame, frame_key)
		draw_rect(card_art, Color("17282d"))
		_draw_art_cover(HOLLOW_PORTRAIT, card_art)
		draw_texture_rect(CARD_FRAMES[frame_key], card_frame, false)
		var tx := rect.position.x + 144
		_text(SERIF_BOLD, str(bout["name"]), Rect2(tx, rect.position.y + 18, 700, 32), 23, INK)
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
	var cols: Array = [170.0, 430.0, 690.0] if side == "player" else [1250.0, 1510.0, 1770.0]
	var rows: Array = [175.0, 545.0]
	var col := slot % 3
	var row := 0 if slot < 3 else 1
	return Rect2(float(cols[col]), float(rows[row]), 240.0, 330.0)


func _draw_battle_empty_slot(rect: Rect2) -> void:
	# A hole left by a fallen card with no reserve to fill it.
	draw_rect(rect, Color(0.05, 0.09, 0.10, 0.45))
	draw_rect(rect, Color(GOLD, 0.16), false, 1)
	_text(SANS, "FALLEN", Rect2(rect.position.x, rect.position.y + rect.size.y * 0.47,
			rect.size.x, 20), 12, Color(GOLD, 0.4), HORIZONTAL_ALIGNMENT_CENTER)


func _draw_battle_reserves() -> void:
	# Three reserve cards per side as small icons with the count above them.
	for side in ["player", "enemy"]:
		var reserve: Array = battle.player_reserve if side == "player" else battle.enemy_reserve
		var strip_x := 170.0 if side == "player" else 1806.0
		var tint := GOLD if side == "player" else Color("df9d8b")
		# The count sits ABOVE the card icons (pass-10 Q1).
		_text(SERIF_BOLD, str(reserve.size()), Rect2(strip_x, 856, 204, 30), 22, tint,
				HORIZONTAL_ALIGNMENT_CENTER)
		for i in range(3):
			var rect := Rect2(strip_x + i * 72.0, 892.0, 60.0, 84.0)
			if i >= reserve.size():
				draw_rect(rect, Color(0.05, 0.09, 0.10, 0.4))
				draw_rect(rect, Color(GOLD, 0.14), false, 1)
				continue
			var unit: Dictionary = reserve[i]
			var glow: Color = RARITY_COLORS.get(str(unit.get("rarity", "common")), RARITY_COLORS["common"])
			draw_rect(rect, Color("14242a"))
			draw_rect(rect.grow(-2), Color(glow, 0.75), false, 1)
			var mini_art := Rect2(rect.position.x + 5, rect.position.y + 6, 50, 44)
			_draw_portrait(unit, mini_art)
			_text(SANS, str(unit["name"]), Rect2(rect.position.x + 2, rect.position.y + 53,
					rect.size.x - 4, 14), 8, INK, HORIZONTAL_ALIGNMENT_CENTER)
			_text(SANS, str(unit["strength"]), Rect2(rect.position.x + 2, rect.position.y + 66,
					rect.size.x - 4, 15), 10, GOLD, HORIZONTAL_ALIGNMENT_CENTER)


func _draw_battle_field() -> void:
	# Full-width generated backdrop, live 3D arena, moonlight, lantern glow.
	var band := Rect2(0, 132, 2180, 848)
	draw_texture_rect(BATTLE_BACKDROP, band, true)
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
	for event in battle.fx_events:
		var seq := int(event["seq"])
		live[seq] = true
		var is_new := not fx_spawn.has(seq)
		if is_new:
			fx_spawn[seq] = elapsed
			_spawn_battle_event(event)   # may restamp fx_spawn[seq] past the impact point
			if str(event["kind"]) == "damage":
				_play_battle_damage_sound(event)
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
	# One moving slab (oil-ui tab rule): the indicator chases the active item.
	var target_x := _nav_rect(0).position.x
	for i in range(NAV_ITEMS.size()):
		if str(NAV_ITEMS[i]["id"]) == modal:
			target_x = _nav_rect(i).position.x
			break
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


func _battle_impact(event: Dictionary) -> void:
	# Impact-side FX for a committed strike; never touches rules.
	if game.reduced_motion or fx == null or modal != "battle":
		return
	var side := str(event["side"])
	var data: Dictionary = event.get("data", {})
	var slot := int(data.get("slot", 0))
	var key := _battle_fx_key(side, slot)
	var defender := _battle_slot_center(side, slot)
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
		# Ranged arrivals answer with their element glow ON the struck card
		# (the shot itself already burst when it landed).
		if element != "":
			fx.burst(element, defender, 0.9)
		return
	# Melee lands its attack effect on the struck card: the elemental burst
	# for themed attacks, or the original steel cleave for neutral strikes.
	var burst_kind := element if FX_DIRECTOR.BURSTS.has(element) else "cleave"
	fx.burst(burst_kind, defender, 1.15)


func _spawn_battle_event(event: Dictionary) -> void:
	# Visual response to a committed battle event; never touches rules.
	if fx == null or modal != "battle":
		return
	var kind := str(event["kind"])
	var side := str(event["side"])
	var data: Dictionary = event.get("data", {})
	var slot := int(data.get("slot", 0))
	var key := _battle_fx_key(side, slot)
	var defender := _battle_slot_center(side, slot)
	var other := "enemy" if side == "player" else "player"
	var attacker := defender
	if data.has("attacker_slot"):
		attacker = _battle_slot_center(other, int(data["attacker_slot"]))
	match kind:
		"damage":
			var element := str(event.get("element", ""))
			if element != "":
				# Damage-over-time ticks: the status colour bursts on the holder.
				fx.burst(element, defender, 1.05)
				if not game.reduced_motion:
					tint_element[key] = element
					hit_tint[key] = elapsed
					hit_shake[key] = elapsed
			elif bool(data.get("ranged", false)):
				# Ranged: the card stays PUT while a glowing element shot flies.
				var shot := str(data.get("element", ""))
				fx.projectile(attacker, defender, shot)
				fx_spawn[int(event["seq"])] = elapsed + \
						(0.0 if game.reduced_motion else FX_DIRECTOR.flight_duration(shot))
			else:
				# Melee: the attacker card JUMPS at the target — no particles;
				# the element effect plays on the struck card at impact.
				if not game.reduced_motion:
					if str(lunge.get("key", "")) == "":
						lunge = {"key": _battle_fx_key(other, int(data.get("attacker_slot", 0))),
								"target": key, "t": elapsed}
					target_mark = {"key": key, "t": elapsed}
					fx_spawn[int(event["seq"])] = elapsed + 0.16
			fx.shake(4.0, 0.18)
		"status":
			var applied := str(event.get("element", ""))
			fx.burst(applied, defender, 1.15)
			fx.burst("arrow_down", defender + Vector2(0, -90), 0.9)
			status_attach["%s/%s" % [key, applied]] = elapsed
		"decay":
			# Per-turn countdown: the status icon ticks down with a flash.
			status_tick["%s/%s" % [key, str(event.get("element", ""))]] = elapsed
		"break":
			var gone := str(event.get("element", ""))
			if gone != "":
				status_out["%s/%s" % [key, gone]] = elapsed
				fx.burst(gone, defender, 0.85)
		"fall":
			var rarity := str(data.get("rarity", "common"))
			var frame: Texture2D = CARD_FRAMES.get("unit-" + rarity, UNIT_FRAME)
			var card_rect := _battle_slot_rect(side, slot)
			fx.dissolve(Rect2(card_rect.position + PAGE_CENTER_OFFSET, card_rect.size), frame)
			fx.burst("star", defender, 0.8)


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
			text = str(event["element"]).to_upper()
			var element_colors := {"fire": Color("ef9b64"), "poison": Color("8fd376"), "frost": Color("87dce5"), "lightning": Color("d5c7ff")}
			color = element_colors.get(str(event["element"]), Color("78ce9b"))
		elif kind == "break":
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
		var pos := Vector2(PAGE_CENTER_OFFSET.x + base.x,
				PAGE_CENTER_OFFSET.y + base.y - rise - 24)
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
	# Live 3D band: original blockout pedestal, faction rings, obelisks, camera.
	battle_arena = SubViewport.new()
	battle_arena.size = Vector2i(2180, 848)
	battle_arena.transparent_bg = true
	battle_arena.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(battle_arena)
	var scene_root := Node3D.new()
	battle_arena.add_child(scene_root)
	battle_arena_spin = Node3D.new()
	scene_root.add_child(battle_arena_spin)
	var pedestal = load("res://assets/production/models/octagonal-pedestal-blockout.glb")
	if pedestal is PackedScene:
		var instance: Node = (pedestal as PackedScene).instantiate()
		if instance is Node3D:
			var pedestal_3d := instance as Node3D
			scene_root.add_child(pedestal_3d)
			var bounds := _node_bounds(pedestal_3d)
			var longest: float = maxf(bounds.size.x, maxf(bounds.size.y, bounds.size.z))
			if longest > 0.001:
				var factor := 5.0 / longest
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
		scene_root.add_child(fallback)
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color("1b2b33")
	stone.metallic = 0.25
	stone.roughness = 0.8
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
	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-55, -25, 0)
	key_light.light_color = Color("9fd7ea")
	key_light.light_energy = 1.15
	scene_root.add_child(key_light)
	var warm_fill := OmniLight3D.new()
	warm_fill.position = Vector3(0, 4.5, 6)
	warm_fill.light_color = Color("ff9f5a")
	warm_fill.light_energy = 26
	warm_fill.omni_range = 26
	scene_root.add_child(warm_fill)

func _ring_mesh(radius: float, thickness: float) -> TorusMesh:
	var torus := TorusMesh.new()
	torus.inner_radius = radius - thickness
	torus.outer_radius = radius + thickness
	return torus

func _style_arch(root: Node3D) -> void:
	# The raw GLB ships pale default stone; restyle to dark basalt so the gate
	# reads as part of the ashen chamber instead of a cream blob.
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := node as MeshInstance3D
		if mesh_node == null:
			continue
		var mat := StandardMaterial3D.new()
		var mesh_name := String(mesh_node.name).to_lower()
		if "pillar" in mesh_name or "voussoir" in mesh_name or "keystone" in mesh_name or "arch" in mesh_name:
			mat.albedo_color = Color("5a544b")
		else:
			mat.albedo_color = Color("494340")
		mat.roughness = 0.85
		mat.metallic = 0.06
		mesh_node.material_override = mat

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
	var art := _card_frame_aperture(rect, frame_key, 86.0)
	var pulse := 0.08 if game.reduced_motion else 0.075 + 0.025 * (sin(elapsed * 1.8) + 1.0)
	# Layered translucent silhouettes create a soft outer halo without shaders.
	for i in range(8, 0, -1):
		draw_rect(rect.grow(float(i) * 3.0), Color(glow, pulse * 0.12))
	draw_rect(rect, Color("1a2d32"))
	_draw_portrait(card, art)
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
	_text(SERIF_BOLD, str(card["name"]), Rect2(inner_x + 2, rect.position.y + 170, inner_w - 4, 24),
			15, INK, HORIZONTAL_ALIGNMENT_CENTER)
	var type_line := str(card["type"]).to_upper()
	if element != "":
		type_line += "  ·  " + element.to_upper()
	_text(SANS, type_line,
			Rect2(inner_x, rect.position.y + 194, inner_w, 16), 10, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	# HP bar + big HP number (pass-10: the stat is just HP).
	var hpr := clampf(float(card.get("strength", 0)) / maxf(1.0, float(card.get("max_strength", 1))), 0.0, 1.0)
	var hp_color := Color("78ce9b") if hpr > 0.5 else (Color("e0b45c") if hpr > 0.25 else Color("df6b5f"))
	draw_rect(Rect2(inner_x, rect.position.y + 216, inner_w, 12), Color(0.02, 0.03, 0.035, 0.9))
	draw_rect(Rect2(inner_x, rect.position.y + 216, inner_w * hpr, 12), hp_color)
	draw_rect(Rect2(inner_x, rect.position.y + 216, inner_w, 12), Color(GOLD, 0.35), false, 1)
	_text(SERIF_BOLD, str(card["strength"]), Rect2(inner_x, rect.position.y + 232, inner_w, 40),
			30, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "HP", Rect2(inner_x, rect.position.y + 274, inner_w, 16), 10, MUTED,
			HORIZONTAL_ALIGNMENT_CENTER)
	if int(card.get("shield", 0)) > 0:
		_text(SANS, "SHIELD %d" % int(card["shield"]), Rect2(inner_x, rect.position.y + 290, inner_w, 14),
				11, Color("66c9e8"), HORIZONTAL_ALIGNMENT_CENTER)


func _draw_portrait(card: Dictionary, rect: Rect2) -> void:
	# Real character art (batch 1 wired per ART_DIRECTION.md): hero portrait,
	# starter portraits, then card face for unported roster members.
	var id := str(card.get("id", ""))
	draw_rect(rect, Color("17282d"))
	if id == str(GAME_STATE.HERO["id"]):
		_draw_art_cover(UNIT_PORTRAITS.get("wayfarer", HERO_PORTRAIT), rect)
	elif UNIT_PORTRAITS.has(id):
		_draw_art_cover(UNIT_PORTRAITS[id], rect)
	elif str(card.get("portrait", "")) == "hollow":
		# Hollow enemies (portrait field set by battle.gd) get their face.
		_draw_art_cover(HOLLOW_PORTRAIT, rect)
	else:
		draw_texture_rect(_unit_portrait(id), rect, true, Color(1, 1, 1, 0.9))

func _draw_desktop_unavailable() -> void:
	var copy: Array = DESCRIPTIONS.get(modal, ["This destination awaits.", "This feature is not implemented yet."])
	_section_header("THE WORLD", _title_for(modal), copy[0])
	_draw_box(Rect2(305, 295, 1565, 500), Color("16272d"), Color(GOLD, 0.5))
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
		_draw_box(rect, Color("294044") if active else Color("14242a"),
				Color(GOLD, 0.82 if active else 0.34))
		_text(SANS, CODEX_KIND_BUTTONS[index], Rect2(rect.position.x, rect.position.y + 10, rect.size.x, 20),
				11, GOLD if active else MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	var statuses: Array[String] = ["all", "discovered", "undiscovered"]
	for index in range(CODEX_STATUS_RECTS.size()):
		var rect: Rect2 = CODEX_STATUS_RECTS[index]
		var active: bool = codex_status == statuses[index]
		_draw_box(rect, Color("294044") if active else Color("14242a"),
				Color(GOLD, 0.82 if active else 0.34))
		_text(SANS, CODEX_STATUS_BUTTONS[index], Rect2(rect.position.x, rect.position.y + 10, rect.size.x, 20),
				10, GOLD if active else MUTED, HORIZONTAL_ALIGNMENT_CENTER)

func _draw_codex_sidebar() -> void:
	_draw_box(CODEX_SIDEBAR, Color("101d23", 0.97), Color(GOLD, 0.48))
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
	_draw_box(panel, Color("101d23", 0.97), Color(GOLD, 0.52))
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
	_draw_page_backdrop(VAULT_BG)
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
		_draw_box(Rect2(575, 344, 586, 518), Color("111e24"), Color(GOLD, 0.28))
		_text(SERIF_BOLD, "No records in this entry", Rect2(610, 520, 516, 34), 19, INK, HORIZONTAL_ALIGNMENT_CENTER)
		_text(SANS, "Change the filters or select another biome.", Rect2(610, 565, 516, 22), 12, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	var back_enabled := codex_page > 0
	var next_enabled := codex_page < page_count - 1
	_draw_box(CODEX_PAGE_BACK, Color("294044") if back_enabled else Color("121f24"),
			Color(GOLD, 0.72 if back_enabled else 0.22))
	_draw_box(CODEX_PAGE_NEXT, Color("294044") if next_enabled else Color("121f24"),
			Color(GOLD, 0.72 if next_enabled else 0.22))
	_text(SERIF_BOLD, "‹", Rect2(CODEX_PAGE_BACK.position.x, CODEX_PAGE_BACK.position.y + 7,
			CODEX_PAGE_BACK.size.x, 25), 20, INK, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SERIF_BOLD, "›", Rect2(CODEX_PAGE_NEXT.position.x, CODEX_PAGE_NEXT.position.y + 7,
			CODEX_PAGE_NEXT.size.x, 25), 20, INK, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "%d / %d  ·  %d RECORDS" % [codex_page + 1, page_count, records.size()],
			Rect2(1226, 893, 140, 20), 9, MUTED, HORIZONTAL_ALIGNMENT_CENTER)

func _draw_retreat_confirmation() -> void:
	draw_rect(Rect2(0, 0, 1920, 1080), Color(0.005, 0.01, 0.015, 0.8))
	# BDe color-coded tops: danger context gets Window_top_red.
	_draw_window_chrome(Rect2(605, 335, 710, 340), "", Rect2(), false, Color(1.0, 0.5, 0.45))
	_text(SERIF_BOLD, "LEAVE WITHOUT REWARD?" if battle_reward_pending else "RETREAT FROM BATTLE?", Rect2(635, 412, 650, 40), 25, INK, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "The reward could not be saved and will be lost." if battle_reward_pending else "Your current battle will be lost. No coins are awarded.", Rect2(640, 460, 640, 25), 14, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_draw_button(Rect2(655, 553, 285, 68), "STAY" if battle_reward_pending else "KEEP FIGHTING", false)
	_draw_button(Rect2(980, 553, 285, 68), "LEAVE" if battle_reward_pending else "RETREAT", true)

func _battle_return_route() -> String:
	if battle_dungeon_id != "":
		return "dungeon"
	return "arena" if battle_arena_tier >= 0 else "campaign"

func _navigate(destination: String) -> void:
	history_open = false
	battle_guide_open = false
	results_open = false
	more_menu_open = false
	sparring_info = -1
	sparring_pick = -1
	if modal == "battle" and (battle.result == "" or battle_reward_pending) and destination != "battle":
		pending_route = destination
		confirm_retreat = true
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
	if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and modal == "campaign":
		var wheel_pos: Vector2 = event.position - PAGE_CENTER_OFFSET
		if CAMPAIGN_MAP_VIEW.has_point(wheel_pos):
			_campaign_scroll_by(-150.0 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 150.0)
			accept_event()
			return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_desktop_down(event.position)
		else:
			_desktop_up(event.position)
		accept_event()
	elif event is InputEventMouseMotion and dragging:
		_desktop_move(event.position)
		accept_event()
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

func _unhandled_key_input(event: InputEvent) -> void:
	if transition_active:
		return
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if opening_intro_active:
		if event.keycode in [KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			_finish_opening_intro()
		get_viewport().set_input_as_handled()
		return
	if confirm_retreat:
		if event.keycode == KEY_ESCAPE:
			confirm_retreat = false
		get_viewport().set_input_as_handled()
		return
	if battle_guide_open:
		if event.keycode in [KEY_ESCAPE, KEY_F1]:
			battle_guide_open = false
		get_viewport().set_input_as_handled()
		return
	if card_info_open and modal == "deck":
		if event.keycode == KEY_ESCAPE:
			card_info_open = false
			card_info_skill = false
			card_info_artifact = ""
		get_viewport().set_input_as_handled()
		return
	if sparring_info >= 0 and modal == "sparring":
		if event.keycode == KEY_ESCAPE:
			sparring_info = -1
		get_viewport().set_input_as_handled()
		return
	if results_open:
		get_viewport().set_input_as_handled()
		return
	if event.keycode == KEY_F1 and modal == "battle":
		battle_guide_open = true
		get_viewport().set_input_as_handled()
		return
	if history_open:
		match event.keycode:
			KEY_ESCAPE, KEY_H:
				history_open = false
			KEY_UP:
				_history_scroll(1)
			KEY_DOWN:
				_history_scroll(-1)
		get_viewport().set_input_as_handled()
		return
	if event.keycode == KEY_H and modal == "battle":
		history_open = true
		history_offset = 0
		get_viewport().set_input_as_handled()
		return
	match event.keycode:
		KEY_ESCAPE:
			_navigate(_battle_return_route() if modal == "battle" else "")
		KEY_1:
			_navigate("")
		KEY_2:
			_navigate("campaign")
		KEY_3:
			_navigate("deck")
		KEY_4:
			_navigate("summon")
		KEY_5:
			_navigate("shop")
		KEY_6:
			_navigate("inventory")
		KEY_LEFT:
			if modal == "":
				target_offset = 0
		KEY_RIGHT:
			if modal == "":
				target_offset = 720
		KEY_SPACE:
			# Space confirms the current select/aim step in battle.
			if modal == "battle" and battle.result == "" and battle.selected >= 0:
				var aim_slot := -1
				for slot in range(6):
					if not battle.enemy_card(slot).is_empty():
						aim_slot = slot
						break
				if aim_slot >= 0:
					_desktop_battle_click(_battle_slot_rect("enemy", aim_slot).get_center())
		_:
			return
	get_viewport().set_input_as_handled()

func _desktop_down(pos: Vector2) -> void:
	press_pos = pos
	last_pos = pos
	dragging = true
	dragged = false

func _desktop_move(pos: Vector2) -> void:
	if opening_intro_active or not dragging:
		return
	if pos.distance_to(press_pos) > 12:
		dragged = true
	if not confirm_retreat and modal == "" and WORLD_VIEW.has_point(press_pos) and dragged:
		world_offset = clampf(world_offset - (pos.x - last_pos.x) * 720.0 / WORLD_VIEW.size.x, 0.0, 720.0)
	elif not confirm_retreat and modal == "campaign" and dragged and CAMPAIGN_MAP_VIEW.has_point(press_pos - PAGE_CENTER_OFFSET):
		_campaign_scroll_by(-(pos.y - last_pos.y))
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
	if dragged:
		if modal == "" and WORLD_VIEW.has_point(press_pos):
			var movement := pos.x - press_pos.x
			target_offset = (720.0 if movement < 0 else 0.0) if absf(movement) > 75 else (720.0 if world_offset > 360 else 0.0)
		return
	_desktop_click(pos)

func _desktop_click(pos: Vector2) -> void:
	queue_redraw()
	if opening_intro_active:
		if opening_intro_time >= OPENING_BEGIN_START or OPENING_SKIP_RECT.has_point(pos):
			_finish_opening_intro()
		return
	if audio_settings_open:
		_audio_settings_click(pos)
		return
	if AUDIO_SETTINGS_BUTTON.has_point(pos):
		more_menu_open = false
		audio_settings_open = true
		AudioManager.play_sfx("ui_click")
		return
	if more_menu_open:
		if MORE_MENU_BUTTON.has_point(pos):
			more_menu_open = false
			AudioManager.play_sfx("ui_click")
			return
		if MORE_MENU_PANEL.has_point(pos):
			for menu_index in range(4):
				if _more_menu_item_rect(menu_index).has_point(pos):
					_more_menu_click(menu_index)
					return
			return
		more_menu_open = false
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
		AudioManager.play_sfx("ui_click")
		return
	if battle_guide_open:
		if Rect2(790, 825, 340, 55).has_point(pos) or _hg_close().has_point(pos):
			battle_guide_open = false
		return
	if history_open:
		if _hg_close().has_point(pos) or Rect2(1080, 815, 180, 55).has_point(pos):
			history_open = false
		elif Rect2(660, 815, 180, 55).has_point(pos):
			_history_scroll(12)
		elif Rect2(870, 815, 180, 55).has_point(pos):
			_history_scroll(-12)
		return
	if confirm_retreat:
		if Rect2(655, 553, 285, 68).has_point(pos):
			confirm_retreat = false
		elif Rect2(980, 553, 285, 68).has_point(pos):
			confirm_retreat = false
			_transition_to(pending_route)
			notice = ""
		return
	if card_info_open and modal == "deck":
		_desktop_card_info_click(pos)
		return
	for i in range(NAV_ITEMS.size()):
		if _nav_rect(i).has_point(pos):
			_navigate(NAV_ITEMS[i]["id"])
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
	if Rect2(1505, 510, 160, 60).has_point(pos):
		target_offset = 0.0
		AudioManager.play_sfx("ui_click")
		return
	if Rect2(1680, 510, 172, 60).has_point(pos):
		target_offset = 720.0
		AudioManager.play_sfx("ui_click")
		return
	var places := _world_visible_places()
	for i in range(places.size()):
		if _world_place_row_rect(i).has_point(pos):
			_navigate(str(places[i]["id"]))
			return
	if not WORLD_VIEW.has_point(pos):
		return
	for place in WORLD_PLACES:
		var p: Vector2 = _world_marker_position(place)
		if p.x < WORLD_VIEW.position.x + 110 or p.x > WORLD_VIEW.end.x - 110:
			continue
		if pos.distance_to(p) < 80 or Rect2(p.x - 114, p.y + 55, 228, 60).has_point(pos):
			_navigate(place["id"])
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
	if CAMPAIGN_EDIT_DECK_RECT.has_point(pos):
		_navigate("deck")
		return
	if CAMPAIGN_FRONTIER_RECT.has_point(pos):
		_focus_campaign_frontier()
		notice = ""
		var frontier_biome := _campaign_biome_for_stage(campaign_selected_stage)
		_fx_page_ping(_campaign_stage_center(campaign_selected_stage),
				Color(str(frontier_biome.get("tint", "d9b978"))), 124.0)
		return
	if game.campaign_stage_kind(campaign_selected_stage) == "event":
		if CAMPAIGN_EVENT_AID_RECT.has_point(pos):
			_campaign_resolve_action(campaign_selected_stage, "aid")
			return
		if CAMPAIGN_EVENT_TOLL_RECT.has_point(pos):
			_campaign_resolve_action(campaign_selected_stage, "toll")
			return
	if CAMPAIGN_ENTER_RECT.has_point(pos):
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

func _desktop_deck_click(pos: Vector2) -> void:
	notice = ""
	var coll := _deck_filtered_units()
	deck_page = clampi(deck_page, 0, _deck_page_count(coll) - 1)
	var start := deck_page * COLL_PAGE
	var focus := _deck_focus_id(coll, start)
	# Detail-panel controls (the hero has none — it always leads).
	if Rect2(1490, 258, 380, 592).has_point(pos) and focus != "":
		if focus == str(GAME_STATE.HERO["id"]):
			return
		if not game.owned.has(focus) and Rect2(1510, 772, 340, 56).has_point(pos):
			_navigate("summon")
			notice = "Seek sealed units at the Summon rite."
			return
		if game.owned.has(focus) and game.selected.has(focus):
			if Rect2(1510, 764, 160, 44).has_point(pos):
				if game.move_unit(focus, -1):
					notice = "Lineup order saved."
					var moved_to: int = game.selected.find(focus)
					if moved_to >= 0:
						_fx_page_ping(_deck_grid_rect(moved_to).get_center(), TEAL, 118.0)
				else:
					notice = "Already at the front of the lineup." if game.last_save_ok else "Could not save; lineup unchanged."
				return
			if Rect2(1690, 764, 160, 44).has_point(pos):
				if game.move_unit(focus, 1):
					notice = "Lineup order saved."
					var moved_to: int = game.selected.find(focus)
					if moved_to >= 0:
						_fx_page_ping(_deck_grid_rect(moved_to).get_center(), TEAL, 118.0)
				else:
					notice = "Already at the end of the lineup." if game.last_save_ok else "Could not save; lineup unchanged."
				return
			if Rect2(1510, 814, 340, 34).has_point(pos):
				if game.toggle_unit(focus):
					notice = "Lineup saved." if game.last_save_ok else "Could not save on this device."
					var feedback_point := Rect2(1510, 814, 340, 34).get_center()
					_fx_page_ping(feedback_point, Color("b9c7c1"), 92.0)
				return
		elif game.owned.has(focus) and not game.selected.has(focus) and Rect2(1510, 780, 340, 56).has_point(pos):
			if game.toggle_unit(focus):
				notice = "Lineup saved." if game.last_save_ok else "Could not save on this device."
				var unit_slot: int = game.selected.find(focus)
				var feedback_point := Rect2(1510, 780, 340, 56).get_center()
				if unit_slot >= 0:
					feedback_point = _deck_grid_rect(unit_slot).get_center()
				_fx_page_reward(feedback_point, TEAL, "teal")
			else:
				notice = "Remove a unit before adding another." if game.last_save_ok else "Could not save; lineup unchanged."
			return
	# Kind filter row (CardType): all / hero / units.
	var kind_ids := ["all", "hero", "units"]
	for i in range(3):
		var kind_rect := Rect2(DECK_KIND_ROW.position.x + i * 114.0, DECK_KIND_ROW.position.y, 106, 38)
		if kind_rect.has_point(pos):
			deck_kind = kind_ids[i]
			deck_page = 0
			_fx_page_ping(kind_rect.get_center(), TEAL, 82.0)
			return
	# Attack filter row (AttackType): all / melee / ranged.
	var mode_ids := ["all", "melee", "ranged"]
	for i in range(3):
		var mode_rect := Rect2(DECK_ATTACK_ROW.position.x + i * 114.0, DECK_ATTACK_ROW.position.y, 106, 38)
		if mode_rect.has_point(pos):
			deck_filter = mode_ids[i]
			deck_page = 0
			_fx_page_ping(mode_rect.get_center(), TEAL, 82.0)
			return
	var previous_page := deck_page
	if Rect2(1300, 810, 64, 30).has_point(pos):
		deck_page = maxi(0, deck_page - 1)
		if deck_page != previous_page:
			_fx_page_ping(Rect2(1300, 810, 64, 30).get_center(), GOLD, 72.0)
		return
	if Rect2(1374, 810, 64, 30).has_point(pos):
		deck_page = mini(_deck_page_count(coll) - 1, deck_page + 1)
		if deck_page != previous_page:
			_fx_page_ping(Rect2(1374, 810, 64, 30).get_center(), GOLD, 72.0)
		return
	# Collection strip: any card opens the info window (hero stays focus-only).
	for slot in range(mini(COLL_PAGE, coll.size() - start)):
		var rect := _deck_coll_rect(slot)
		if not rect.has_point(pos):
			continue
		var unit: Dictionary = coll[start + slot]
		var id: String = unit["id"]
		deck_focus = id
		var rarity_tint: Color = RARITY_COLORS.get(str(unit.get("rarity", "common")), GOLD)
		_fx_page_ping(rect.get_center(), rarity_tint, 108.0)
		if id == str(GAME_STATE.HERO["id"]):
			return
		_open_card_info(id)
		return
	# Lineup grid: arrows set battle order, the card body opens the info window.
	var lineup := _deck_lineup()
	for slot in range(mini(8, lineup.size())):
		var grid_rect := _deck_grid_rect(slot)
		if not grid_rect.has_point(pos):
			continue
		var grid_id: String = str(lineup[slot]["id"])
		deck_focus = grid_id
		if Rect2(grid_rect.position + Vector2(82, 6), Vector2(32, 24)).has_point(pos):
			if game.move_unit(grid_id, -1):
				notice = "Lineup order saved."
				var moved_to: int = game.selected.find(grid_id)
				if moved_to >= 0:
					_fx_page_ping(_deck_grid_rect(moved_to).get_center(), TEAL, 118.0)
			else:
				notice = "Already at the front of the lineup." if game.last_save_ok else "Could not save; lineup unchanged."
			return
		if Rect2(grid_rect.position + Vector2(118, 6), Vector2(32, 24)).has_point(pos):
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
		if grid_id == str(GAME_STATE.HERO["id"]):
			return
		_open_card_info(grid_id)
		return
	if Rect2(1150, 994, 295, 46).has_point(pos):
		_navigate("campaign")

func _desktop_inventory_click(pos: Vector2) -> void:
	var cards := _inventory_cards()
	if Rect2(305, 267, 100, 86).has_point(pos):
		inventory_card_index = posmod(inventory_card_index - 1, cards.size())
		notice = ""
		_fx_page_ping(Rect2(405, 275, 48, 68).get_center(), TEAL, 88.0)
		return
	if Rect2(1760, 267, 110, 86).has_point(pos):
		inventory_card_index = posmod(inventory_card_index + 1, cards.size())
		notice = ""
		_fx_page_ping(Rect2(405, 275, 48, 68).get_center(), TEAL, 88.0)
		return
	var relics: Array = []
	for artifact in GAME_STATE.ARTIFACTS:
		if game.artifacts_owned.has(str(artifact["id"])):
			relics.append(artifact)
	var relic_page_total := maxi(1, ceili(float(relics.size()) / 6.0))
	inventory_relic_page = clampi(inventory_relic_page, 0, relic_page_total - 1)
	if relic_page_total > 1:
		if Rect2(770, 832, 48, 40).has_point(pos):
			var previous_page := inventory_relic_page
			inventory_relic_page = maxi(0, inventory_relic_page - 1)
			notice = ""
			if inventory_relic_page != previous_page:
				_fx_page_ping(Rect2(770, 832, 48, 40).get_center(), GOLD, 70.0)
			return
		if Rect2(1040, 832, 48, 40).has_point(pos):
			var previous_page := inventory_relic_page
			inventory_relic_page = mini(relic_page_total - 1, inventory_relic_page + 1)
			notice = ""
			if inventory_relic_page != previous_page:
				_fx_page_ping(Rect2(1040, 832, 48, 40).get_center(), GOLD, 70.0)
			return
	var page_relics: Array = relics.slice(inventory_relic_page * 6, inventory_relic_page * 6 + 6)
	for i in range(page_relics.size()):
		var x := 305.0 + i * 263.0
		var id: String = page_relics[i]["id"]
		if Rect2(x + 20, 640, 210, 48).has_point(pos):
			var was_equipped := str(game.equipment.get(id, "")) == str(cards[inventory_card_index]["id"])
			if game.toggle_artifact(id, cards[inventory_card_index]["id"]):
				notice = "Equipment saved." if game.last_save_ok else "Could not save on this device."
				var equip_center := Vector2(x + 125.0, 461.0)
				if was_equipped:
					_fx_page_ping(equip_center, Color("b9c7c1"), 96.0)
				else:
					_fx_page_reward(equip_center, Color("8fd0c4"), "teal")
			else:
				notice = "This card has no free artifact slots." if game.last_save_ok else "Could not save; equipment unchanged."
			return
		if Rect2(x + 20, 700, 210, 48).has_point(pos):
			var cost_before := game.upgrade_cost(id)
			if game.upgrade_artifact(id):
				notice = "Artifact upgraded." if game.last_save_ok else "Could not save on this device."
				var upgrade_center := Vector2(x + 125.0, 461.0)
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
		if Rect2(940, 800, 300, 56).has_point(pos):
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


func _hovered(rect: Rect2) -> bool:
	if transition_active:
		return false
	if opening_intro_active and rect != OPENING_BEGIN_RECT:
		return false
	if audio_settings_open and not AUDIO_SETTINGS_PANEL.encloses(rect):
		return false
	if more_menu_open and not MORE_MENU_PANEL.encloses(rect) \
			and rect != MORE_MENU_BUTTON and rect != AUDIO_SETTINGS_BUTTON:
		var is_navigation_item := false
		for index in range(NAV_ITEMS.size()):
			if rect == _nav_rect(index):
				is_navigation_item = true
				break
		if not is_navigation_item:
			return false
	if battle_guide_open and rect != Rect2(790, 825, 340, 55) and rect != _hg_close():
		return false
	if history_open and rect not in [Rect2(660, 815, 180, 55), Rect2(870, 815, 180, 55), Rect2(1080, 815, 180, 55), _hg_close()]:
		return false
	if confirm_retreat and rect != Rect2(655, 553, 285, 68) and rect != Rect2(980, 553, 285, 68):
		return false
	if card_info_open and modal == "deck":
		# Only the topmost open layer reacts while the veil is up.
		var inside: bool
		if card_info_artifact != "":
			inside = _ci_art_popup().encloses(rect)
		elif card_info_skill:
			inside = _ci_skill_popup().encloses(rect)
		else:
			inside = _ci_window().encloses(rect)
		if not inside:
			return false
	if sparring_info >= 0 and modal == "sparring":
		if not _sp_info_box().encloses(rect):
			return false
	if sparring_pick >= 0 and modal == "sparring":
		if not Rect2(620, 300, 880, 560).encloses(rect):
			return false
	var mouse := get_local_mouse_position()
	return rect.has_point(mouse - PAGE_CENTER_OFFSET if page_draw_active else mouse)

# A button remains legible without relying on motion or color alone.
func _draw_button(rect: Rect2, label: String, primary: bool) -> void:
	var hover := _hovered(rect)
	var pressed: bool = primary and hover and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	# Nine-slice keeps the gold rim crisp at every button size.
	var surface: Texture2D = BUTTON_PRIMARY_HOVER if primary and hover else (BUTTON_PRIMARY if primary else (BUTTON_SECONDARY_HOVER if hover else BUTTON_SECONDARY))
	if pressed:
		surface = BUTTON_PRIMARY_PRESSED if primary else BUTTON_SECONDARY_PRESSED
	_nine_slice(surface, rect, 24.0)
	if fx != null and primary and hover and not pressed:
		fx.set_sheen(Rect2(rect.position + (PAGE_CENTER_OFFSET if page_draw_active else Vector2.ZERO), rect.size),
				BUTTON_PRIMARY, true)
	var label_color := Color("241703") if primary else Color("efe4cd")
	if hover:
		label_color = Color("160e02") if primary else Color("fff6e2")
	_text(SERIF_BOLD, label, Rect2(rect.position.x, rect.position.y + (rect.size.y - 22) / 2, rect.size.x, 26), 15, label_color, HORIZONTAL_ALIGNMENT_CENTER)

func _is_interactive(pos: Vector2) -> bool:
	if opening_intro_active:
		return opening_intro_time >= OPENING_BEGIN_START or OPENING_SKIP_RECT.has_point(pos)
	if audio_settings_open and not transition_active:
		return AUDIO_SETTINGS_PANEL.has_point(pos)
	if transition_active:
		return false
	if more_menu_open:
		if MORE_MENU_BUTTON.has_point(pos) or AUDIO_SETTINGS_BUTTON.has_point(pos):
			return true
		for index in range(4):
			if _more_menu_item_rect(index).has_point(pos):
				return true
		for index in range(NAV_ITEMS.size()):
			if _nav_rect(index).has_point(pos):
				return true
		return false
	if battle_guide_open:
		return Rect2(790, 825, 340, 55).has_point(pos) or _hg_close().has_point(pos)
	if history_open:
		return _hg_close().has_point(pos) or Rect2(660, 815, 600, 55).has_point(pos)
	if confirm_retreat:
		return Rect2(655, 553, 285, 68).has_point(pos) or Rect2(980, 553, 285, 68).has_point(pos)
	if card_info_open and modal == "deck":
		if _ci_window().has_point(pos):
			return true
		if card_info_skill and _ci_skill_popup().has_point(pos):
			return true
		if card_info_artifact != "" and _ci_art_popup().has_point(pos):
			return true
		return false
	if AUDIO_SETTINGS_BUTTON.has_point(pos) or MORE_MENU_BUTTON.has_point(pos):
		return true
	for i in range(NAV_ITEMS.size()):
		if _nav_rect(i).has_point(pos):
			return true
	if modal != "":
		pos -= PAGE_CENTER_OFFSET
	match modal:
		"":
			if Rect2(1505, 510, 347, 60).has_point(pos):
				return true
			var board_places := _world_visible_places()
			for i in range(board_places.size()):
				if _world_place_row_rect(i).has_point(pos):
					return true
			for place in WORLD_PLACES:
				var p: Vector2 = _world_marker_position(place)
				if p.x >= WORLD_VIEW.position.x + 110 and p.x <= WORLD_VIEW.end.x - 110 and Rect2(p.x - 114, p.y - 72, 228, 186).has_point(pos):
					return true
		"campaign":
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
			if Rect2(1150, 994, 295, 46).has_point(pos):
				return true
			for i in range(3):
				if Rect2(DECK_KIND_ROW.position.x + i * 114.0, DECK_KIND_ROW.position.y, 106, 38).has_point(pos):
					return true
				if Rect2(DECK_ATTACK_ROW.position.x + i * 114.0, DECK_ATTACK_ROW.position.y, 106, 38).has_point(pos):
					return true
			if Rect2(1300, 810, 64, 30).has_point(pos) or Rect2(1374, 810, 64, 30).has_point(pos):
				return true
			if Rect2(1490, 258, 380, 592).has_point(pos):
				return true
			if HERO_PANEL.has_point(pos):
				return true
			var deck_units := _deck_filtered_units()
			var deck_start := deck_page * COLL_PAGE
			for slot in range(mini(COLL_PAGE, deck_units.size() - deck_start)):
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
			return Rect2(820, 830, 220, 60).has_point(pos) or Rect2(1060, 830, 220, 60).has_point(pos)
		"shop":
			for t in range(2):
				if _shop_tab_rect(t).has_point(pos):
					return true
			if shop_tab == "tokens":
				for i in range(GAME_STATE.TOKEN_PACKS.size()):
					if _market_pack_rect(i).has_point(pos):
						return true
				return _market_store_rect().has_point(pos)
			var sale := _shop_page_items()
			for i in range(sale.size()):
				if _market_buy_rect(i).has_point(pos):
					return true
			if Rect2(860, 866, 56, 40).has_point(pos) or Rect2(1244, 866, 56, 40).has_point(pos):
				return true
			return false
		"sparring":
			if sparring_info >= 0:
				return _sp_info_close().has_point(pos) \
					or _sp_info_closebtn().has_point(pos) \
					or _sp_info_action().has_point(pos)
			if sparring_pick >= 0:
				if Rect2(860, 806, 400, 44).has_point(pos):
					return true
				var row := 0
				for unit in game.all_units():
					var uid := str(unit["id"])
					if not game.owned.has(uid):
						continue
					var busy := false
					for slot in game.sparring_slots:
						if str(slot.get("unit", "")) == uid:
							busy = true
					if not busy and _sparring_picker_rect(row).has_point(pos):
						return true
					row += 1
					if row >= 10:
						break
				return false
			for i in range(GAME_STATE.SPARRING_SLOT_COSTS.size()):
				if _sparring_slot_rect(i).has_point(pos):
					return true
			return false
		"store":
			if Rect2(329, 530, 472, 56).has_point(pos) \
					or Rect2(884, 530, 472, 56).has_point(pos) \
					or Rect2(860, 700, 400, 56).has_point(pos):
				return true
			for i in range(GAME_STATE.SUPPLY_PACKS.size()):
				if Rect2(1891, 396 + i * 76, 90, 42).has_point(pos):
					return true
			return false
		"inventory":
			if Rect2(305, 267, 100, 86).has_point(pos) or Rect2(1760, 267, 110, 86).has_point(pos):
				return true
			var owned_relics := 0
			for artifact in GAME_STATE.ARTIFACTS:
				if game.artifacts_owned.has(str(artifact["id"])):
					owned_relics += 1
			var relic_page_total := maxi(1, ceili(float(owned_relics) / 6.0))
			if relic_page_total > 1:
				if Rect2(770, 832, 48, 40).has_point(pos) or Rect2(1040, 832, 48, 40).has_point(pos):
					return true
			var page_start := clampi(inventory_relic_page, 0, relic_page_total - 1) * 6
			for i in range(mini(6, owned_relics - page_start)):
				if Rect2(305 + i * 263, 391, 250, 375).has_point(pos):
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
					if _faction_rect(i).has_point(pos):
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
				return Rect2(940, 800, 300, 56).has_point(pos)
			# Centre controls, the result plate, and every live field card.
			if Rect2(975, 700, 110, 46).has_point(pos) or Rect2(1095, 700, 110, 46).has_point(pos):
				return true
			if battle.result != "" and Rect2(970, 700, 240, 64).has_point(pos):
				return true
			if battle.result == "":
				for slot in range(6):
					if _battle_slot_rect("player", slot).has_point(pos):
						return true
					if _battle_slot_rect("enemy", slot).has_point(pos):
						return true
			return false
		_:
			return Rect2(862, 685, 450, 65).has_point(pos)
	return false

func _history_scroll(steps: int) -> void:
	# Offset counts entries older than the newest. Keep the last page reachable.
	history_offset = clampi(history_offset + steps, 0, maxi(0, battle.history.size() - 14))

func _draw_history() -> void:
	draw_rect(Rect2(0, 0, 1920, 1080), Color(0.005, 0.01, 0.015, 0.86))
	_draw_window_chrome(Rect2(605, 220, 710, 680), "BATTLE  /  EVENTS", _hg_close())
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
	_draw_window_chrome(Rect2(605, 220, 710, 680), "BATTLE  /  FIELD GUIDE", _hg_close())
	_text(SERIF_BOLD, "How battle works", Rect2(650, 292, 560, 35), 24, INK)
	draw_line(Vector2(650, 345), Vector2(1270, 345), Color(GOLD, 0.35), 1)
	var lines := [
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
	for i in range(lines.size()):
		_text(SANS, lines[i], Rect2(650, 373 + i * 42, 620, 28), 13, INK)
	_text(SANS, "CLICK: SELECT  ·  CLICK ENEMY: STRIKE  ·   H: HISTORY", Rect2(650, 770, 620, 20), 11, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_draw_button(Rect2(790, 825, 340, 55), "CLOSE  [F1]", false)

# --- Summon presentation ------------------------------------------------------
# The transaction commits inside game_state before any of this runs; these
# functions can only present the saved receipt.

func _update_summon(delta: float) -> void:
	if summon_gate != null and modal == "summon" and not game.reduced_motion:
		summon_gate.rotation.y += delta * 0.35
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

func _update_summon_portal(delta: float) -> void:
	# Deterministic phase-driven portal state so tests can drive _process directly.
	if summon_phase == "channel":
		summon_portal_progress = clampf(summon_phase_t / SUMMON_CHANNEL_TIME, 0.0, 1.0)
	elif summon_phase == "reveal":
		summon_portal_progress = 1.6
	else:
		summon_portal_progress = 0.0
	if not game.reduced_motion:
		summon_vortex_time += delta
	if summon_vortex_mat != null:
		summon_vortex_mat.set_shader_parameter("u_time", summon_vortex_time)
		summon_vortex_mat.set_shader_parameter("u_progress", summon_portal_progress)
	if summon_camera != null:
		# Camera pushes through the arch while the circle answers.
		summon_camera.position.z = 7.2 - 1.3 * minf(summon_portal_progress, 1.0)
	if summon_portal_light != null:
		var heat := clampf(summon_portal_progress / 1.6, 0.0, 1.0)
		summon_portal_light.light_color = Color("7fd4de").lerp(Color("ffd9a0"), heat)
		summon_portal_light.light_energy = 2.2 + 5.3 * minf(summon_portal_progress, 1.0) + maxf(0.0, summon_portal_progress - 1.0) * 1.6
	if summon_motes != null:
		summon_motes.speed_scale = 0.0 if game.reduced_motion else 0.35 + summon_portal_progress * 1.5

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
	var summon_button := Rect2(820, 830, 220, 60) if count == 1 else Rect2(1060, 830, 220, 60)
	_fx_page_ping(summon_button.get_center(), banner_tint, 118.0)
	if fx != null:
		var receipt: Dictionary = summon_receipt
		fx.float_text(_page_fx_pos(summon_button.get_center()),
				"-%d TOKENS" % int(receipt.get("price", 0)), Color("df9d8b"), 17)
		var coin_refund := int(receipt.get("refunds", 0))
		if coin_refund > 0:
			fx.float_text(_page_fx_pos(summon_button.get_center() + Vector2(0, -30)),
					"+%d COINS" % coin_refund, GOLD, 15)
	AudioManager.play_sfx("ui_click")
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
	summon_phase = "reveal"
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
		if native_impact != null:
			native_impact.start(1050.0, 545.0, false)
		fx.spark_start(native_impact, TEAL, PAGE_CENTER_OFFSET)
		if fx != null:
			fx.burst("star", Vector2(1050, 545) + PAGE_CENTER_OFFSET, 1.7)
			fx.glow("teal", Vector2(1050, 545) + PAGE_CENTER_OFFSET, 480.0, 1.1)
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

func _draw_page_backdrop(texture: Texture2D) -> void:
	# The plate breathes: a slow pan keeps the painting alive (still when reduced).
	# bg_pan rides the directional wipe so page backgrounds stay connected.
	var t := _ambience_time()
	var drift := Vector2(sin(t * 0.11) * 10.0, cos(t * 0.07) * 6.0)
	var pan := bg_pan * 0.7
	draw_texture_rect(texture, Rect2(114 + drift.x + pan, -16 + drift.y, 1952, 1112), true)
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

func _draw_desktop_summon() -> void:
	_draw_page_backdrop(SUMMON_CHAMBER)
	_draw_chamber_motes()
	_section_header("THE SIGIL SUMMONS", "Four banners, four pities", "Each sigil keeps its own pity counter and guarantee. Pay in summon tokens; the rite commits and saves before any reveal begins.")
	_text(SANS, "%d TOKENS  ·  %d COINS" % [game.tokens, game.coins], Rect2(1405, 274, 460, 26), 16, GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	# The rite portal runs first so the four banners sit ON TOP of it —
	# the banners are the screen now, the circle answers underneath.
	_draw_summon_ritual()
	for i in range(GAME_STATE.SUMMON_BANNERS.size()):
		var banner: Dictionary = GAME_STATE.SUMMON_BANNERS[i]
		_draw_summon_banner(banner, _summon_banner_rect(i))
	# Rarity vault: every tier as its own section with the live banner
	# weight on top and each card's individual chance underneath.
	var selected: Dictionary = game.banner_by_id(summon_banner)
	_draw_summon_vault(selected)
	# Compact last-rites line beneath the vault.
	var ledger := "LAST RITES"
	if game.summon_history.is_empty():
		ledger += "  ·  no pulls recorded yet"
	else:
		for i in range(mini(3, game.summon_history.size())):
			var hist: Dictionary = game.summon_history[i]
			var new_count := 0
			for r in hist.get("results", []):
				if not bool(r.get("dupe", false)):
					new_count += 1
			ledger += "  ·  %s x%d  ·  %d NEW" % [str(hist.get("banner", "rite")).to_upper(), int(hist.get("count", 0)), new_count]
	_text(SANS, ledger, Rect2(170, 812, 1780, 16), 10, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	var idle: bool = summon_phase == "idle"
	var pull_cost := int(selected.get("cost", 10))
	_draw_button(Rect2(820, 830, 220, 60), "PULL x1  ·  %d TOK" % pull_cost, game.tokens >= pull_cost and idle)
	_draw_button(Rect2(1060, 830, 220, 60), "PULL x10  ·  %d TOK" % (pull_cost * 10), game.tokens >= pull_cost * 10 and idle)
	if summon_phase == "channel":
		_text(SANS, "THE CIRCLE ANSWERS...", Rect2(750, 806, 600, 20), 13, TEAL, HORIZONTAL_ALIGNMENT_CENTER)
	if notice != "":
		_text(SANS, notice, Rect2(750, 902, 600, 20), 13, Color("e6ad94"), HORIZONTAL_ALIGNMENT_CENTER)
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
	return Rect2(170 + i * 358, 598, 348, 200)


func _draw_summon_vault(selected: Dictionary) -> void:
	# The pool arranged per rarity: header carries the tier's banner %,
	# every visible portrait carries the chance of that exact card.
	var tint := Color(str(selected.get("tint", "a9b9c5")))
	_draw_box(Rect2(170, 566, 1780, 240), Color("101d23", 0.96), Color(tint, 0.40))
	_text(SANS, "PULL ODDS BY RARITY  ·  %s" % str(selected.get("name", "")).to_upper(),
			Rect2(190, 574, 900, 18), 11, tint)
	_text(SANS, "each card's chance sits under its portrait  ·  before pity",
			Rect2(1050, 574, 880, 18), 10, MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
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
				Rect2(box.position.x + 10, box.position.y + 30, 328, 14), 9, MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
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
					Rect2(cell.position.x - 4, cell.position.y + 90, 68, 14), 9, glow, HORIZONTAL_ALIGNMENT_CENTER)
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


func _draw_summon_banner(banner: Dictionary, rect: Rect2) -> void:
	# One big sigil card: emblem, featured tier, live pity bar, token price.
	var bid := str(banner["id"])
	var tint := Color(str(banner.get("tint", "a9b9c5")))
	var chosen := summon_banner == bid
	var pity_now := int(game.banner_pity.get(bid, 0))
	var pity_cap := int(banner.get("pity", 20))
	var banner_hover := _hovered(rect)
	draw_rect(rect, Color("0d1a20", 0.97))
	if (chosen or banner_hover) and TEX_GLOW_TEAL != null:
		draw_texture_rect(TEX_GLOW_TEAL, rect.grow(16), false, Color(tint, 0.20 if chosen else 0.12))
	draw_rect(rect, Color(tint, 0.95 if chosen else (0.8 if banner_hover else 0.45)), false,
			3 if chosen else (2 if banner_hover else 1))
	# Animated sigil emblem (left side); reduced motion keeps it static.
	var emblem := Vector2(rect.position.x + 78, rect.position.y + 84)
	var spin := elapsed * 0.5 if (chosen and not game.reduced_motion) else 0.0
	draw_circle(emblem, 46, Color(tint, 0.22 if chosen else 0.12))
	draw_arc(emblem, 44, 0.0, TAU, 48, Color(tint, 0.9), 3.0, true)
	draw_arc(emblem, 34, 0.0, TAU, 48, Color(GOLD, 0.55), 1.5, true)
	for spoke in range(6):
		var a := TAU * float(spoke) / 6.0 + spin
		draw_line(emblem + Vector2(cos(a), sin(a)) * 17.0,
				emblem + Vector2(cos(a), sin(a)) * 32.0, Color(tint, 0.85), 2.0)
	draw_circle(emblem, 12, Color(tint, 0.9))
	_text(SERIF_BOLD, str(banner.get("name", "")), Rect2(rect.position.x + 148, rect.position.y + 20, 262, 26), 17, tint)
	_text(SANS, "FEATURED %s  ·  GUAR %s" % [str(banner.get("featured", "")).to_upper(), str(banner.get("guarantee", "")).to_upper()],
			Rect2(rect.position.x + 148, rect.position.y + 50, 262, 16), 10, MUTED)
	if chosen:
		_text(SANS, "SELECTED", Rect2(rect.position.x + 300, rect.position.y + 14, 114, 16), 10, GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	draw_line(Vector2(rect.position.x + 24, rect.position.y + 110),
			Vector2(rect.position.x + 406, rect.position.y + 110), Color(tint, 0.35), 1)
	_text(SANS, "PITY", Rect2(rect.position.x + 24, rect.position.y + 122, 100, 14), 10, MUTED)
	_text(SERIF_BOLD, "%d / %d" % [pity_now, pity_cap], Rect2(rect.position.x + 24, rect.position.y + 140, 200, 30), 22, tint)
	var bar := Rect2(rect.position.x + 24, rect.position.y + 178, 382, 14)
	draw_rect(bar, Color(0.02, 0.03, 0.035, 0.9))
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(float(pity_now) / float(maxi(1, pity_cap)), 0.0, 1.0), bar.size.y)), tint)
	draw_rect(bar, Color(tint, 0.5), false, 1)
	_text(SANS, "featured or better resets  ·  cap guarantees",
			Rect2(rect.position.x + 24, rect.position.y + 198, 382, 14), 9, MUTED)
	_text(SERIF_BOLD, "%d TOK / PULL  ·  %d TOK / TEN" % [int(banner.get("cost", 10)), int(banner.get("cost", 10)) * 10],
			Rect2(rect.position.x + 24, rect.position.y + 220, 382, 18), 13, GOLD)


func _summon_banner_rect(i: int) -> Rect2:
	# Four sigil cards in one row across the top of the rite.
	return Rect2(170 + i * 450, 300, 430, 250)


func _draw_summon_ritual() -> void:
	var center := Vector2(1050, 545)
	var shaft_alpha := 0.5
	if summon_phase == "channel":
		shaft_alpha = 0.5 + 0.45 * clampf(summon_phase_t / SUMMON_CHANNEL_TIME, 0.0, 1.0)
	elif summon_phase == "reveal":
		shaft_alpha = 0.9
	if game.reduced_motion:
		shaft_alpha = 0.55
	draw_texture_rect(LIGHT_SHAFT, Rect2(center.x - 170, 250, 340, 360), true, Color(1, 1, 1, 0.5 * shaft_alpha))
	var angle := 0.0
	if not game.reduced_motion:
		angle = elapsed * (0.5 if summon_phase == "channel" else 0.12)
	var circle_alpha := 0.85
	if summon_phase == "channel":
		circle_alpha = 0.85 + 0.15 * clampf(summon_phase_t / SUMMON_CHANNEL_TIME, 0.0, 1.0)
	draw_set_transform(center + PAGE_CENTER_OFFSET, angle, Vector2.ONE)
	draw_texture_rect(SUMMON_CIRCLE, Rect2(-265, -265, 530, 530), false, Color(1, 1, 1, circle_alpha))
	draw_set_transform(PAGE_CENTER_OFFSET)
	if summon_viewport != null:
		if TEX_GLOW_TEAL != null:
			var pool := 0.30 + (0.25 if summon_phase == "channel" else 0.0)
			draw_texture_rect(TEX_GLOW_TEAL, Rect2(center.x - 310, center.y - 310, 620, 620), false, Color(1, 1, 1, pool))
		draw_texture_rect(summon_viewport.get_texture(), Rect2(center.x - 260, center.y - 260, 520, 520), false)
	draw_texture_rect(WORLD_LIGHT, Rect2(center.x - 190, center.y + 110, 380, 150), true, Color(0.45, 0.85, 0.9, 0.16 + (0.10 if summon_phase == "channel" else 0.0)))
	if summon_phase == "channel":
		var p := clampf(summon_phase_t / SUMMON_CHANNEL_TIME, 0.0, 1.0)
		var size := 180.0 + p * 560.0
		draw_texture_rect(FX_RING, Rect2(center.x - size * 0.5, center.y - size * 0.5, size, size), false, Color(1, 1, 1, 0.7 * (1.0 - 0.6 * p)))
	if not game.reduced_motion:
		for i in range(6):
			var a := TAU * float(i) / 6.0 + elapsed * 0.15
			var twinkle := 0.35 + 0.3 * sin(elapsed * 2.0 + float(i) * 1.7)
			var p2 := center + Vector2(cos(a), sin(a)) * 215.0
			draw_texture_rect(FX_SPARK, Rect2(p2 - Vector2.ONE * 14, Vector2.ONE * 28), false, Color(1, 1, 1, twinkle))

func _draw_chamber_motes() -> void:
	# Slow drifting rune dust over the chamber; frozen under reduced motion.
	for i in range(10):
		var x := 330.0 + float(i) * 155.0 + sin(elapsed * 0.6 + float(i)) * 26.0
		var y := 940.0 - fmod(elapsed * 16.0 + float(i) * 97.0, 880.0)
		var alpha := 0.16 + 0.14 * (0.5 + 0.5 * sin(elapsed * 1.7 + float(i) * 2.1))
		if game.reduced_motion:
			y = 400.0 + float(i) * 45.0
			alpha = 0.2
		draw_texture_rect(FX_RUNE_MOTE, Rect2(x, y, 16, 16), false, Color(0.7, 0.95, 1.0, alpha))

func _draw_summon_overlay() -> void:
	draw_rect(Rect2(130, 0, 1920, 1080), Color(0.005, 0.01, 0.015, 0.92))
	# Portal burst: shockwave ring and gold bloom from the ritual center.
	if summon_shock_t < SUMMON_SHOCK_TIME:
		var sp := summon_shock_t / SUMMON_SHOCK_TIME
		var ring := 260.0 + sp * 1500.0
		draw_texture_rect(FX_SHOCKWAVE, Rect2(1050.0 - ring * 0.5, 545.0 - ring * 0.5, ring, ring), false, Color(1.0, 0.94, 0.78, 0.85 * (1.0 - sp)))
		draw_texture_rect(WORLD_LIGHT, Rect2(630.0, 225.0, 840.0, 640.0), true, Color(1.0, 0.88, 0.6, 0.5 * (1.0 - sp)))
	_text(SERIF_BOLD, "THE RITE IS COMMITTED", Rect2(590, 150, 1000, 40), 26, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "These results are the saved receipt. Skipping only fast-forwards the reveal.", Rect2(590, 196, 1000, 22), 12, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	var results: Array = summon_receipt.get("results", [])
	# Arranged per rarity: common rows first, the legend waits at the
	# bottom; face-down backs hold their slots until their moment.
	var seq: Array = _reveal_sequence()
	var reveal_pos: Dictionary = {}
	for k in range(seq.size()):
		reveal_pos[int(seq[k])] = k
	var rows: Array = _summon_reveal_rows(seq)
	var avail_top := 236.0
	var avail_h := 616.0
	var row_h := avail_h / float(maxi(1, rows.size()))
	var card_h := minf(232.0, row_h - 34.0)
	var card_w := card_h * 0.724
	for r in range(rows.size()):
		var rarity: String = str(rows[r]["rarity"])
		var members: Array = rows[r]["members"]
		var glow: Color = RARITY_COLORS.get(rarity, TEAL)
		var row_y := avail_top + float(r) * row_h
		var total_w := float(members.size()) * card_w + float(maxi(0, members.size() - 1)) * 10.0
		var start_x := 1050.0 - total_w * 0.5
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
			var center := Vector2(1050, 545).lerp(slot.get_center(), eased)
			var card_scale := 0.35 + 0.65 * eased
			var tilt := (1.0 - eased) * 0.7
			_draw_summon_rarity_vfx(rarity, center, age, float(idx))
			# Content is laid out for 168x232; shrink the whole card into
			# squeezed slots (row_h - 34) so text never spills past the frame.
			var fit := minf(slot.size.x / 168.0, slot.size.y / 232.0)
			draw_set_transform(PAGE_CENTER_OFFSET + center, tilt, Vector2.ONE * card_scale * fit)
			_draw_summon_result(Rect2(-84.0, -116.0, 168.0, 232.0), results[idx])
			draw_set_transform(PAGE_CENTER_OFFSET)
	if summon_reveal_i < results.size():
		_draw_button(Rect2(1440, 866, 190, 50), "SKIP REVEAL", false)
	else:
		_draw_button(Rect2(940, 866, 300, 56), "CLOSE", true)

func _draw_summon_result(rect: Rect2, entry: Dictionary) -> void:
	var unit := game.unit_by_id(str(entry.get("id", "")))
	if unit.is_empty():
		return
	var rarity := str(unit.get("rarity", "common"))
	var glow: Color = RARITY_COLORS.get(rarity, RARITY_COLORS["common"])
	for i in range(6, 0, -1):
		draw_rect(rect.grow(float(i) * 3.0), Color(glow, 0.045 * float(i)))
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

func _desktop_summon_click(pos: Vector2) -> void:
	if summon_phase == "reveal":
		var results: Array = summon_receipt.get("results", [])
		if summon_reveal_i < results.size():
			if Rect2(1440, 866, 190, 50).has_point(pos):
				summon_reveal_i = results.size()
				for i in range(results.size()):
					summon_arrivals[i] = 99.0
			return
		if Rect2(940, 866, 300, 56).has_point(pos):
			summon_phase = "idle"
			summon_phase_t = 0.0
			summon_receipt = {}
			summon_reveal_i = 0
			summon_arrivals = {}
			summon_shock_t = SUMMON_SHOCK_TIME
			notice = ""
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
	if Rect2(820, 830, 220, 60).has_point(pos):
		_start_summon(1)
		return
	if Rect2(1060, 830, 220, 60).has_point(pos):
		_start_summon(10)
		return

# --- Market -------------------------------------------------------------------

func _shop_tab_rect(i: int) -> Rect2:
	return Rect2(305.0 + float(i) * 186.0, 296.0, 170.0, 44.0)


func _market_slot_rect(i: int) -> Rect2:
	var col := i % 4
	var row := int(i / 4)
	return Rect2(305.0 + float(col) * 396.0, 356.0 + float(row) * 172.0, 372.0, 156.0)


func _market_buy_rect(i: int) -> Rect2:
	var rect := _market_slot_rect(i)
	return Rect2(rect.position + Vector2(250, 94), Vector2(106, 44))


func _market_pack_rect(i: int) -> Rect2:
	return Rect2(305.0 + float(i) * 508.0, 356.0, 480.0, 300.0)


func _market_store_rect() -> Rect2:
	return Rect2(1321, 356, 549, 300)


func _market_pack_buy(i: int) -> Rect2:
	var rect := _market_pack_rect(i)
	return Rect2(rect.position + Vector2(24, 236), Vector2(432, 52))


func _draw_desktop_shop() -> void:
	_draw_page_backdrop(SHOP_FRONT)
	_section_header("THE MARKET", "Tokens and equipment", "Summon tokens by the crate, plus permanent equipment sorted by rarity. Each relic can be owned once.")
	_text(SANS, "%d TOKENS  ·  %d COINS" % [game.tokens, game.coins], Rect2(1405, 274, 460, 26), 16, GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	# BDe ShopWindow-style tab strip.
	var tabs := ["RELICS", "TOKENS"]
	for t in range(2):
		_draw_tab(_shop_tab_rect(t), tabs[t], (t == 0 and shop_tab == "relics") or (t == 1 and shop_tab == "tokens"))
	if shop_tab == "tokens":
		_draw_market_crates()
		if notice != "":
			_text(SANS, notice, Rect2(305, 952, 1565, 24), 13, Color("e6ad94"), HORIZONTAL_ALIGNMENT_CENTER)
		return
	# Relic slot grid (BDe MarketSlotElement: rarity strip, icon, name,
	# effect, price row, buy button).
	var sale := _shop_page_items()
	var all_sale := _shop_sale_items()
	var owned_count := 0
	for owned_check in all_sale:
		if game.artifacts_owned.has(str(owned_check["id"])):
			owned_count += 1
	var all_owned: bool = owned_count == all_sale.size()
	for i in range(sale.size()):
		var item: Dictionary = sale[i]
		var id: String = item["id"]
		var owned: bool = game.artifacts_owned.has(id)
		var rect := _market_slot_rect(i)
		var relic_rarity := str(item.get("rarity", "common"))
		var tier: Color = RARITY_COLORS.get(relic_rarity, GOLD)
		draw_rect(rect.grow(5), Color(0, 0, 0, 0.45))
		_draw_box(rect, Color("15241f") if owned else Color("182b30"), Color(tier, 0.7 if not owned else 0.38))
		draw_rect(Rect2(rect.position, Vector2(rect.size.x, 24)), Color(tier, 0.92))
		_text(SANS, relic_rarity.to_upper(), Rect2(rect.position.x + 10, rect.position.y + 5, 160, 16), 11, Color("0d1a20"))
		_text(SANS, str(item.get("set", "")).to_upper(), Rect2(rect.position.x + 172, rect.position.y + 5, 190, 16), 10, Color("0d1a20"), HORIZONTAL_ALIGNMENT_RIGHT)
		var icon_rect := Rect2(rect.position + Vector2(14, 34), Vector2(104, 104))
		if TEX_GLOW_GOLD != null:
			draw_texture_rect(TEX_GLOW_GOLD, icon_rect.grow(8), false, Color(1, 0.9, 0.62, 0.2))
		if i < shop_showcases.size() and shop_showcases[i] != null:
			draw_texture_rect((shop_showcases[i]["view"] as SubViewport).get_texture(), icon_rect, false)
		else:
			draw_texture_rect(RELIC_ICONS.get(id, ICONS["shop"]), icon_rect, false)
		_text(SERIF_BOLD, str(item["name"]), Rect2(rect.position.x + 132, rect.position.y + 34, 228, 24), 17, MUTED if owned else INK)
		var bonus := ""
		if int(item["flat"]) > 0:
			bonus = "+%d STRENGTH" % int(item["flat"])
		elif int(item["percent"]) > 0:
			bonus = "+%d%% BASE STRENGTH" % int(item["percent"])
		else:
			bonus = game.artifact_effect_label(item)
		_text(SANS, bonus, Rect2(rect.position.x + 132, rect.position.y + 62, 228, 18), 11, TEAL)
		if owned:
			_text(SANS, "IN COLLECTION", Rect2(rect.position.x + 132, rect.position.y + 100, 228, 18), 12, GOLD)
		else:
			draw_texture_rect(ICONS["gold"], Rect2(rect.position.x + 132, rect.position.y + 96, 24, 24), false)
			_text(SERIF_BOLD, str(int(item["price"])), Rect2(rect.position.x + 162, rect.position.y + 96, 70, 24), 16, GOLD)
			_text(SANS, "COINS", Rect2(rect.position.x + 164, rect.position.y + 120, 70, 14), 9, MUTED)
		_draw_button(_market_buy_rect(i), "OWNED" if owned else "BUY", not owned)
		if shop_fx_index == i:
			var fx := clampf(shop_fx_t / 0.9, 0.0, 1.0)
			var center := rect.position + Vector2(186, 78)
			var shock := 120.0 + fx * 420.0
			draw_texture_rect(FX_SHOCKWAVE, Rect2(center - Vector2.ONE * shock * 0.5, Vector2.ONE * shock), false, Color(1, 0.92, 0.7, 0.85 * (1.0 - fx)))
			for coin_i in range(3):
				var rise := clampf((fx - float(coin_i) * 0.12) / 0.6, 0.0, 1.0)
				if rise <= 0.0 or rise >= 1.0:
					continue
				var coin_x := rect.position.x + 96.0 + float(coin_i) * 80.0
				var coin_y := rect.position.y + 130.0 - rise * 150.0
				draw_texture_rect(FX_COINS, Rect2(coin_x, coin_y, 56, 56), false, Color(1, 1, 1, 1.0 - rise * 0.85))
			draw_rect(rect, Color(1, 0.95, 0.8, 0.3 * (1.0 - fx)))
	var page_total := ceili(float(all_sale.size()) / 12.0)
	_text(SANS, "%d RELICS  ·  %d OWNED" % [all_sale.size(), owned_count], Rect2(305, 874, 420, 24), 13, GOLD)
	if page_total > 1:
		_draw_button(Rect2(860, 866, 56, 40), "\u2039", shop_page > 0)
		_text(SANS, "PAGE %d / %d" % [shop_page + 1, page_total], Rect2(930, 874, 300, 24), 14, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		_draw_button(Rect2(1244, 866, 56, 40), "\u203a", shop_page < page_total - 1)
	if all_owned:
		_text(SANS, "Every relic has been claimed. Win battles to fund the next expedition.", Rect2(305, 916, 1565, 24), 13, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	else:
		_text(SANS, "Relics are permanent, account-wide and saved with your progress.", Rect2(305, 916, 1565, 24), 12, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	if notice != "":
		_text(SANS, notice, Rect2(305, 952, 1565, 24), 13, Color("e6ad94"), HORIZONTAL_ALIGNMENT_CENTER)

# --- Sparring Pit (pass-10 F) ----------------------------------------------

func _sparring_slot_rect(index: int) -> Rect2:
	var col := index % 3
	var row := int(index / 3)
	return Rect2(305 + col * 526, 330 + row * 280, 496, 250)


func _draw_desktop_sparring() -> void:
	_draw_page_backdrop(SPARRING_YARD)
	_section_header("THE SPARRING PIT", "Drill, wait, level up", "Six slots. One opens with the pit; the rest unlock with coins. Every drill runs on a clock and finishes with a manual LEVEL UP.")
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
		_draw_box(rect, Color("101d23", 0.95), Color(border, 0.65 if open_slot else 0.3))
		_text(SERIF_BOLD, "SLOT %d" % (i + 1), Rect2(rect.position.x + 20, rect.position.y + 14, 200, 24), 15, GOLD if open_slot else MUTED)
		if state == "locked":
			_text(SANS, "LOCKED", Rect2(rect.position.x + 20, rect.position.y + 76, 456, 32), 26, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
			if i == game.sparring_unlocked:
				_text(SANS, "UNLOCK  ·  %d COINS" % int(GAME_STATE.SPARRING_SLOT_COSTS[i]), Rect2(rect.position.x + 20, rect.position.y + 124, 456, 24), 15, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
			else:
				_text(SANS, "Open the previous slot first.", Rect2(rect.position.x + 20, rect.position.y + 124, 456, 20), 12, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
			_text(SANS, "TAP FOR DETAILS \u203a", Rect2(rect.position.x + 20, rect.position.y + 214, 456, 16), 10, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
			continue
		if state == "empty":
			_text(SANS, "EMPTY STAND", Rect2(rect.position.x + 20, rect.position.y + 76, 456, 32), 24, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
			_text(SANS, "TAP TO ASSIGN A UNIT \u203a", Rect2(rect.position.x + 20, rect.position.y + 130, 456, 22), 13, TEAL, HORIZONTAL_ALIGNMENT_CENTER)
			_text(SANS, "Trains on a clock \u00b7 levels up on claim", Rect2(rect.position.x + 20, rect.position.y + 172, 456, 18), 11, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
			continue
		var unit: Dictionary = game.unit_by_id(unit_id)
		var rarity := str(unit.get("rarity", "common"))
		# Portrait thumbnail in deck-card language (art + frame).
		var art_frame := Rect2(rect.position.x + 13, rect.position.y + 41, 102, 138)
		var frame_key := "unit-" + rarity
		var card_art := _card_frame_aperture(art_frame, frame_key)
		draw_rect(card_art, Color("17282d"))
		_draw_art_cover(_unit_portrait(unit_id), card_art)
		draw_texture_rect(CARD_FRAMES.get(frame_key, UNIT_FRAME), art_frame, false)
		var tx := rect.position.x + 128
		_text(SERIF_BOLD, str(unit.get("name", unit_id)), Rect2(tx, rect.position.y + 50, 348, 28), 19, INK)
		_text(SANS, "LEVEL %d  ·  %d STRENGTH" % [game.unit_level(unit_id) + 1, int(unit.get("strength", 0))], Rect2(tx, rect.position.y + 82, 348, 20), 13, TEAL)
		if state == "ready":
			_text(SERIF_BOLD, "DRILL COMPLETE \u2014 TAP TO LEVEL UP \u203a", Rect2(tx, rect.position.y + 126, 348, 24), 13, GOLD)
		else:
			var left := game.sparring_time_left(i)
			var ratio := 1.0 - left / GAME_STATE.SPARRING_DURATION
			var bar := Rect2(tx, rect.position.y + 122, 344, 16)
			draw_rect(bar, Color(0.02, 0.03, 0.035, 0.9))
			draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(ratio, 0.0, 1.0), bar.size.y)), GOLD)
			draw_rect(bar, Color(GOLD, 0.5), false, 1)
			_text(SANS, "DRILLING  ·  %d S LEFT" % int(ceil(left)), Rect2(tx, rect.position.y + 146, 348, 20), 13, GOLD)
		_text(SANS, "TAP FOR DETAILS \u203a", Rect2(rect.position.x + 18, rect.position.y + 216, 460, 16), 10, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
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


func _sparring_picker_rect(row: int) -> Rect2:
	return Rect2(660, 372 + row * 44, 800, 40)


func _draw_sparring_picker() -> void:
	draw_rect(Rect2(130, 0, 1920, 1080), Color(0.005, 0.01, 0.015, 0.86))
	_draw_box(Rect2(620, 300, 880, 560), Color("101d23", 0.98), Color(GOLD, 0.7))
	_text(SERIF_BOLD, "CHOOSE A UNIT", Rect2(660, 320, 800, 32), 22, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	var row := 0
	for unit in game.all_units():
		var uid := str(unit["id"])
		if not game.owned.has(uid):
			continue
		var busy := false
		for slot in game.sparring_slots:
			if str(slot.get("unit", "")) == uid:
				busy = true
		var rect := _sparring_picker_rect(row)
		var hover := _hovered(rect)
		draw_rect(rect, Color("1d3238") if hover else Color("16272d"))
		draw_rect(rect, Color(GOLD, 0.6 if hover else 0.3), false, 1)
		_text(SERIF_BOLD, str(unit.get("name", uid)), Rect2(rect.position.x + 16, rect.position.y + 8, 420, 24), 15, INK)
		_text(SANS, "LVL %d  ·  %d STR%s" % [game.unit_level(uid) + 1, int(unit.get("strength", 0)), "  ·  TRAINING" if busy else ""],
				Rect2(rect.position.x + 450, rect.position.y + 10, 330, 20), 12, MUTED if busy else TEAL, HORIZONTAL_ALIGNMENT_RIGHT)
		row += 1
		if row >= 10:
			break
	_draw_button(Rect2(860, 806, 400, 44), "CLOSE", true)


func _desktop_sparring_click(pos: Vector2) -> void:
	if sparring_pick >= 0:
		if Rect2(860, 806, 400, 44).has_point(pos):
			sparring_pick = -1
			notice = ""
			return
		var row := 0
		for unit in game.all_units():
			var uid := str(unit["id"])
			if not game.owned.has(uid):
				continue
			var busy := false
			for slot in game.sparring_slots:
				if str(slot.get("unit", "")) == uid:
					busy = true
			if not busy and _sparring_picker_rect(row).has_point(pos):
				var training_slot := sparring_pick
				var outcome: Dictionary = game.start_training(training_slot, uid)
				notice = ("%s starts drilling." % str(unit.get("name", uid))) if outcome["ok"] else str(outcome["error"])
				if bool(outcome.get("ok", false)):
					var training_center := _sparring_slot_rect(training_slot).get_center()
					_fx_page_ping(training_center, TEAL, 124.0)
					if fx != null and not game.reduced_motion:
						fx.float_text(_page_fx_pos(training_center), "DRILL STARTED", TEAL, 16)
				sparring_pick = -1
				return
			row += 1
			if row >= 10:
				break
		return
	# Slot info popup (BDe UpgradeSlotPopUp) owns its own actions.
	if sparring_info >= 0:
		if _sp_info_close().has_point(pos) or _sp_info_closebtn().has_point(pos) \
				or not _sp_info_box().has_point(pos):
			sparring_info = -1
			notice = ""
			return
		if _sp_info_action().has_point(pos):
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
				sparring_info = -1
				notice = ""
				_fx_page_ping(_sparring_slot_rect(i).get_center(), TEAL, 108.0)
			elif state == "ready":
				var claim: Dictionary = game.claim_training(i)
				if claim["ok"]:
					notice = "%s LEVELD UP." % str(game.unit_by_id(str(claim["unit"])).get("name", "?"))
					var level_center := _sparring_slot_rect(i).get_center()
					_fx_page_reward(level_center, GOLD, "gold")
					if fx != null and not game.reduced_motion:
						fx.float_text(_page_fx_pos(level_center), "LEVEL %d" % int(claim.get("level", 1)), GOLD, 22)
					sparring_info = -1
				else:
					notice = str(claim["error"])
			else:
				notice = "The drill is still running."
		return
	game._ensure_sparring()
	for i in range(GAME_STATE.SPARRING_SLOT_COSTS.size()):
		var rect := _sparring_slot_rect(i)
		if not rect.has_point(pos):
			continue
		sparring_info = i
		notice = ""
		_fx_page_ping(rect.get_center(), GOLD, 104.0)
		return


# --- Market: token crates (pass-10 D) ---------------------------------------

func _draw_market_crates() -> void:
	# Tokens tab: token packs (BDe ShopPackElement anatomy) + the Shop door.
	for i in range(GAME_STATE.TOKEN_PACKS.size()):
		var pack: Dictionary = GAME_STATE.TOKEN_PACKS[i]
		var rect := _market_pack_rect(i)
		var afford: bool = game.coins >= int(pack["price"])
		draw_rect(rect.grow(5), Color(0, 0, 0, 0.45))
		_draw_box(rect, Color("16272d"), Color(TEAL, 0.7 if afford else 0.4))
		draw_rect(Rect2(rect.position, Vector2(rect.size.x, 26)), Color(TEAL, 0.85))
		_text(SANS, "TOKEN PACK", Rect2(rect.position.x + 12, rect.position.y + 5, 300, 16), 11, Color("08131a"))
		_text(SERIF_BOLD, str(pack["name"]), Rect2(rect.position.x + 24, rect.position.y + 48, 432, 34), 24, INK)
		_text(SERIF_BOLD, "%d" % int(pack["tokens"]), Rect2(rect.position.x + 24, rect.position.y + 94, 240, 52), 40, TEAL)
		_text(SANS, "SUMMON TOKENS", Rect2(rect.position.x + 24, rect.position.y + 150, 432, 20), 13, MUTED)
		draw_texture_rect(ICONS["gold"], Rect2(rect.position.x + 24, rect.position.y + 176, 30, 30), false)
		_text(SERIF_BOLD, str(int(pack["price"])), Rect2(rect.position.x + 64, rect.position.y + 174, 160, 34), 22, GOLD)
		_text(SANS, "COINS", Rect2(rect.position.x + 66, rect.position.y + 206, 160, 16), 10, MUTED)
		_draw_button(_market_pack_buy(i), "BUY TOKENS", afford)
	var store := _market_store_rect()
	draw_rect(store.grow(5), Color(0, 0, 0, 0.45))
	_draw_box(store, Color("15262c"), Color(TEAL, 0.75 if _hovered(store) else 0.5))
	_text(SERIF_BOLD, "VISIT THE SHOP", Rect2(store.position.x + 40, store.position.y + 96, store.size.x - 130, 44), 30, TEAL, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "Daily gift · weekly bundle · road supplies", Rect2(store.position.x + 40, store.position.y + 152, store.size.x - 130, 22), 14, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "\u203a", Rect2(store.end.x - 80, store.position.y + 118, 50, 60), 42, TEAL, HORIZONTAL_ALIGNMENT_CENTER)


func _draw_desktop_store() -> void:
	# The Shop (pass-10 D): a free daily, a weekly bundle and supply crates.
	_draw_page_backdrop(STORE_FRONT)
	_section_header("THE SHOP", "Daily and weekly offers", "A free gift every day, a bundled deal every week, road supplies on demand. No cards are ever sold here.")
	_text(SANS, "%d TOKENS  ·  %d COINS" % [game.tokens, game.coins], Rect2(1405, 274, 460, 26), 16, GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	# Daily gift.
	var daily := Rect2(305, 330, 520, 300)
	_draw_box(daily, Color("101d23", 0.96), Color(GOLD, 0.6))
	_text(SERIF_BOLD, "DAILY OFFER", Rect2(daily.position.x + 24, daily.position.y + 18, 472, 30), 22, GOLD)
	_text(SANS, "A free hand of tokens and coin.", Rect2(daily.position.x + 24, daily.position.y + 54, 472, 20), 13, MUTED)
	var grant: Dictionary = game.daily_variant()
	_text(SERIF_BOLD, "%d TOKENS  +  %d COINS" % [int(grant["tokens"]), int(grant["coins"])], Rect2(daily.position.x + 24, daily.position.y + 96, 472, 34), 20, TEAL)
	var daily_ready: bool = game.can_claim_daily()
	_draw_button(Rect2(daily.position.x + 24, daily.position.y + 200, 472, 56),
			"CLAIM FREE" if daily_ready else "CLAIMED TODAY", daily_ready)
	_text(SANS, "Resets at the day change.", Rect2(daily.position.x + 24, daily.position.y + 264, 472, 18), 11, MUTED)
	# Weekly bundle.
	var weekly := Rect2(860, 330, 520, 300)
	_draw_box(weekly, Color("101d23", 0.96), Color(GOLD, 0.6))
	_text(SERIF_BOLD, "WEEKLY BUNDLE", Rect2(weekly.position.x + 24, weekly.position.y + 18, 472, 30), 22, GOLD)
	_text(SANS, "Tokens plus one unreached relic.", Rect2(weekly.position.x + 24, weekly.position.y + 54, 472, 20), 13, MUTED)
	_text(SERIF_BOLD, "100 TOKENS  +  RANDOM RELIC", Rect2(weekly.position.x + 24, weekly.position.y + 96, 472, 34), 20, TEAL)
	var weekly_ready: bool = game.can_claim_weekly() and game.coins >= int(GAME_STATE.WEEKLY_GRANT["price"]) and not game._pick_unowned_relic().is_empty()
	_draw_button(Rect2(weekly.position.x + 24, weekly.position.y + 200, 472, 56),
			"BUY  ·  %d COINS" % int(GAME_STATE.WEEKLY_GRANT["price"]) if game.can_claim_weekly() else "CLAIMED THIS WEEK", weekly_ready)
	_text(SANS, "Resets each week.", Rect2(weekly.position.x + 24, weekly.position.y + 264, 472, 18), 11, MUTED)
	# Supplies: repeatable token crates.
	var supplies := Rect2(1415, 330, 600, 300)
	_draw_box(supplies, Color("101d23", 0.96), Color(GOLD, 0.6))
	_text(SERIF_BOLD, "SUPPLIES", Rect2(supplies.position.x + 24, supplies.position.y + 14, 552, 28), 20, GOLD)
	for i in range(GAME_STATE.SUPPLY_PACKS.size()):
		var pack: Dictionary = GAME_STATE.SUPPLY_PACKS[i]
		var row := Rect2(supplies.position.x + 20, supplies.position.y + 54 + i * 76, 560, 66)
		draw_rect(row, Color("16272d"))
		_text(SERIF_BOLD, str(pack["name"]), Rect2(row.position.x + 14, row.position.y + 8, 300, 22), 15, INK)
		_text(SANS, "%d TOKENS" % int(pack["tokens"]), Rect2(row.position.x + 14, row.position.y + 34, 300, 18), 12, TEAL)
		_text(SERIF_BOLD, "%d" % int(pack["price"]), Rect2(row.position.x + 350, row.position.y + 10, 92, 28), 18, GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
		_text(SANS, "COINS", Rect2(row.position.x + 350, row.position.y + 40, 92, 14), 10, MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
		_draw_button(Rect2(row.position.x + 456, row.position.y + 12, 90, 42), "BUY", game.coins >= int(pack["price"]))
	# Back to the market square.
	_draw_button(Rect2(860, 700, 400, 56), "BACK TO THE MARKET", true)
	if notice != "":
		_text(SANS, notice, Rect2(500, 790, 1100, 24), 14, Color("e6ad94"), HORIZONTAL_ALIGNMENT_CENTER)


func _desktop_store_click(pos: Vector2) -> void:
	var daily := Rect2(305, 330, 520, 300)
	if Rect2(daily.position.x + 24, daily.position.y + 200, 472, 56).has_point(pos):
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
	var weekly := Rect2(860, 330, 520, 300)
	if Rect2(weekly.position.x + 24, weekly.position.y + 200, 472, 56).has_point(pos):
		var outcome: Dictionary = game.claim_weekly()
		if outcome["ok"]:
			var weekly_tokens := int(outcome.get("tokens", 0))
			notice = "Weekly bundle claimed: %d tokens and one relic." % weekly_tokens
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
		var row := Rect2(1435, 384 + i * 76, 560, 66)
		if Rect2(row.position.x + 456, row.position.y + 12, 90, 42).has_point(pos):
			var pack: Dictionary = GAME_STATE.SUPPLY_PACKS[i]
			var outcome: Dictionary = game.buy_supply(str(pack["id"]))
			notice = ("%s acquired: %d tokens." % [str(pack["name"]), int(pack["tokens"])]) if outcome["ok"] else str(outcome["error"])
			if bool(outcome.get("ok", false)):
				var supply_center := row.get_center()
				_fx_page_spend(supply_center, int(pack["price"]), 3)
				_fx_page_reward(supply_center, TEAL, "teal")
				if fx != null and not game.reduced_motion:
					fx.float_text(_page_fx_pos(supply_center + Vector2(105, -12)),
							"+%d TOKENS" % int(pack["tokens"]), TEAL, 16)
			return
	if Rect2(860, 700, 400, 56).has_point(pos):
		notice = ""
		_navigate("shop")
		return


func _desktop_shop_click(pos: Vector2) -> void:
	# Tab strip first (BDe TabsPanel).
	for t in range(2):
		if _shop_tab_rect(t).has_point(pos):
			shop_tab = "relics" if t == 0 else "tokens"
			shop_fx_index = -1
			notice = ""
			_fx_page_ping(_shop_tab_rect(t).get_center(), GOLD, 88.0)
			return
	if shop_tab == "tokens":
		for i in range(GAME_STATE.TOKEN_PACKS.size()):
			if _market_pack_buy(i).has_point(pos):
				var pack: Dictionary = GAME_STATE.TOKEN_PACKS[i]
				var outcome: Dictionary = game.buy_token_pack(str(pack["id"]))
				notice = ("%s: %d tokens acquired." % [str(pack["name"]), int(pack["tokens"])]) if outcome["ok"] else str(outcome["error"])
				if bool(outcome.get("ok", false)):
					var pack_center := _market_pack_rect(i).get_center()
					_fx_page_spend(pack_center, int(pack["price"]), 4)
					_fx_page_reward(pack_center, TEAL, "teal")
					if fx != null and not game.reduced_motion:
						fx.float_text(_page_fx_pos(pack_center + Vector2(0, -30)),
								"+%d TOKENS" % int(pack["tokens"]), TEAL, 18)
				return
		if _market_store_rect().has_point(pos):
			notice = ""
			modal = "store"
			return
		return
	var all_sale := _shop_sale_items()
	var page_total := ceili(float(all_sale.size()) / 12.0)
	if Rect2(860, 866, 56, 40).has_point(pos) and shop_page > 0:
		shop_page -= 1
		shop_fx_index = -1
		_build_shop_showcases()
		notice = ""
		_fx_page_ping(Rect2(860, 866, 56, 40).get_center(), GOLD, 72.0)
		return
	if Rect2(1244, 866, 56, 40).has_point(pos) and shop_page < page_total - 1:
		shop_page += 1
		shop_fx_index = -1
		_build_shop_showcases()
		notice = ""
		_fx_page_ping(Rect2(1244, 866, 56, 40).get_center(), GOLD, 72.0)
		return
	var sale := _shop_page_items()
	for i in range(sale.size()):
		if not _market_buy_rect(i).has_point(pos):
			continue
		var id: String = sale[i]["id"]
		if game.artifacts_owned.has(id):
			notice = "You already own this relic."
			return
		var outcome: Dictionary = game.purchase_artifact(id)
		if outcome["ok"]:
			notice = "%s acquired and saved." % str(outcome["item"]["name"])
			shop_fx_index = i if not game.reduced_motion else -1
			shop_fx_t = 0.0
			var rect := _market_slot_rect(i)
			var purchase_center := rect.position + Vector2(186, 78)
			var relic_tint: Color = RARITY_COLORS.get(str(outcome["item"].get("rarity", "common")), GOLD)
			_fx_page_ping(purchase_center, relic_tint, 126.0)
			_fx_page_spend(purchase_center, int(outcome["item"].get("price", 0)), 6)
		else:
			notice = str(outcome["error"])
		return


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
	return sale


func _shop_page_items() -> Array:
	# BDe market slot grid: twelve slots per page (4 x 3).
	var sale := _shop_sale_items()
	var start := shop_page * 12
	return sale.slice(start, mini(start + 12, sale.size()))


func _build_shop_showcases() -> void:
	# Three pedestal vignettes per market page: shared GLB plinth, billboarded relic icon.
	for old_view in shop_showcases:
		(old_view["view"] as Node).queue_free()
	shop_showcases.clear()
	var page_items := _shop_page_items()
	for tier in range(page_items.size()):
		var view := SubViewport.new()
		view.size = Vector2i(240, 240)
		view.transparent_bg = true
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(view)
		var scene_root := Node3D.new()
		view.add_child(scene_root)
		var spin := Node3D.new()
		scene_root.add_child(spin)
		var pedestal := PEDESTAL
		if pedestal is PackedScene:
			var instance: Node = pedestal.instantiate()
			if instance is Node3D:
				var plinth := instance as Node3D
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
		var icon_mat := StandardMaterial3D.new()
		icon_mat.albedo_texture = RELIC_ICONS.get(str(page_items[tier]["id"]), ICONS["shop"])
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
		var warm := OmniLight3D.new()
		warm.position = Vector3(1.6, 2.2, 1.6)
		warm.light_color = Color("ffd9a0")
		warm.light_energy = 9.0
		warm.omni_range = 6.0
		view.add_child(warm)
		var cool := OmniLight3D.new()
		cool.position = Vector3(-1.7, 2.4, -1.2)
		cool.light_color = Color("7ec8de")
		cool.light_energy = 7.0
		cool.omni_range = 6.0
		view.add_child(cool)
		shop_showcases.append({"view": view, "spin": spin})

func _update_shop(delta: float) -> void:
	if modal != "shop":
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

# --- Summon 3D gate (original runtime-built primitive assembly) ---------------

func _build_summon_gate() -> void:
	# Portal scene: original GLB arch, shader vortex disc, rune motes, phase light.
	summon_viewport = SubViewport.new()
	summon_viewport.size = Vector2i(520, 520)
	summon_viewport.transparent_bg = true
	summon_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(summon_viewport)
	summon_gate = Node3D.new()
	summon_gate.name = "SummonGate"
	summon_viewport.add_child(summon_gate)
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color("39474d")
	stone.roughness = 0.9
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color("65c9d8")
	glow.emission_enabled = true
	glow.emission = Color("3fa8b8")
	glow.emission_energy_multiplier = 1.5
	var floor_mesh := CylinderMesh.new()
	floor_mesh.top_radius = 2.35
	floor_mesh.bottom_radius = 2.5
	floor_mesh.height = 0.22
	var floor_node := MeshInstance3D.new()
	floor_node.mesh = floor_mesh
	floor_node.material_override = stone
	floor_node.position.y = -0.9
	summon_gate.add_child(floor_node)
	# Original portal arch (GLB), normalized and seated on the floor disc.
	var arch := PORTAL_ARCH
	if arch is PackedScene:
		var arch_instance: Node = arch.instantiate()
		if arch_instance is Node3D:
			var arch_3d := arch_instance as Node3D
			arch_3d.name = "PortalArch"
			summon_gate.add_child(arch_3d)
			var bounds := _node_bounds(arch_3d)
			if bounds.size.y > 0.001:
				var factor := 3.6 / bounds.size.y
				arch_3d.scale = Vector3.ONE * factor
				bounds = _node_bounds(arch_3d)
				arch_3d.position.x -= bounds.position.x + bounds.size.x * 0.5
				arch_3d.position.y += -0.79 - bounds.position.y
				arch_3d.position.z -= bounds.position.z + bounds.size.z * 0.5
			_style_arch(arch_3d)
	else:
		# Fallback: two primitive pillars if the model cannot load.
		for x in [-1.15, 1.15]:
			var pillar := BoxMesh.new()
			pillar.size = Vector3(0.5, 3.4, 0.5)
			var pillar_node := MeshInstance3D.new()
			pillar_node.mesh = pillar
			pillar_node.material_override = stone
			pillar_node.position = Vector3(x, 0.9, 0.0)
			summon_gate.add_child(pillar_node)
	# Floating core orb (original GLB): emissive heart of the portal.
	var core := SUMMON_CORE
	if core is PackedScene:
		var core_instance: Node = core.instantiate()
		if core_instance is Node3D:
			var core_3d := core_instance as Node3D
			core_3d.name = "SummonCoreOrb"
			summon_gate.add_child(core_3d)
			var core_bounds := _node_bounds(core_3d)
			var core_longest := maxf(core_bounds.size.x, maxf(core_bounds.size.y, core_bounds.size.z))
			if core_longest > 0.001:
				core_3d.scale = Vector3.ONE * (0.85 / core_longest)
			core_3d.position = Vector3(0, 0.62, 0.04)
	# Vortex disc: the portal surface inside the arch.
	var disc := MeshInstance3D.new()
	disc.name = "VortexDisc"
	var disc_mesh := CylinderMesh.new()
	disc_mesh.top_radius = 0.9
	disc_mesh.bottom_radius = 0.9
	disc_mesh.height = 0.02
	disc.mesh = disc_mesh
	disc.rotation_degrees = Vector3(90, 0, 0)
	disc.position = Vector3(0, 0.62, 0.02)
	summon_vortex_mat = ShaderMaterial.new()
	summon_vortex_mat.shader = PORTAL_VORTEX_SHADER
	disc.material_override = summon_vortex_mat
	summon_gate.add_child(disc)
	# Two standing rune rings, one perpendicular to the other.
	var ring_specs := [[1.5, 1.66, 0.0], [1.08, 1.2, PI * 0.5]]
	for spec in ring_specs:
		var torus := TorusMesh.new()
		torus.inner_radius = spec[0]
		torus.outer_radius = spec[1]
		var ring := MeshInstance3D.new()
		ring.mesh = torus
		ring.material_override = glow
		ring.position.y = 0.9
		ring.rotation.x = PI / 2
		ring.rotation.y = spec[2]
		summon_gate.add_child(ring)
	for corner in [Vector2(1.6, 1.6), Vector2(-1.6, 1.6), Vector2(1.6, -1.6), Vector2(-1.6, -1.6)]:
		var cap := SphereMesh.new()
		cap.radius = 0.13
		cap.height = 0.26
		var cap_node := MeshInstance3D.new()
		cap_node.mesh = cap
		cap_node.material_override = glow
		cap_node.position = Vector3(corner.x, 1.62, corner.y)
		summon_gate.add_child(cap_node)
	# Rising rune motes through the portal; speed follows the phase progress.
	summon_motes = CPUParticles3D.new()
	summon_motes.amount = 26
	summon_motes.lifetime = 2.4
	summon_motes.preprocess = 2.4
	summon_motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	summon_motes.emission_box_extents = Vector3(1.3, 0.25, 0.4)
	summon_motes.position = Vector3(0, 0.35, 0.12)
	summon_motes.direction = Vector3(0, 1, 0)
	summon_motes.spread = 26.0
	summon_motes.gravity = Vector3(0, 0.7, 0)
	summon_motes.initial_velocity_min = 0.35
	summon_motes.initial_velocity_max = 0.95
	summon_motes.scale_amount_min = 0.35
	summon_motes.scale_amount_max = 1.0
	var mote_mesh := QuadMesh.new()
	mote_mesh.size = Vector2(0.1, 0.1)
	var mote_mat := StandardMaterial3D.new()
	mote_mat.albedo_texture = FX_RUNE_MOTE
	mote_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mote_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mote_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mote_mat.albedo_color = Color(0.55, 0.95, 1.0, 0.9)
	mote_mesh.material = mote_mat
	summon_motes.mesh = mote_mesh
	summon_motes.speed_scale = 0.35
	summon_gate.add_child(summon_motes)
	# Phase light: teal at rest, gold at the burst; energy ramps with progress.
	summon_portal_light = OmniLight3D.new()
	summon_portal_light.light_color = Color("7fd4de")
	summon_portal_light.omni_range = 9.0
	summon_portal_light.light_energy = 2.2
	summon_portal_light.position = Vector3(0, 1.6, 0.6)
	summon_gate.add_child(summon_portal_light)
	summon_camera = Camera3D.new()
	summon_camera.position = Vector3(0, 1.7, 7.2)
	summon_camera.rotation_degrees = Vector3(-8, 0, 0)
	summon_camera.fov = 45.0
	summon_viewport.add_child(summon_camera)
	summon_camera.current = true
