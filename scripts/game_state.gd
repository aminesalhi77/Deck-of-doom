extends RefCounted
## Persistent collection and campaign progress. Combat has no save side effects.

const SAVE_PATH = "user://deck_of_doom_save.json"
const HERO = {"id": "wayfarer", "category": "CITY", "name": "The Wayfarer", "strength": 18, "type": "melee", "rarity": "rare"}

# Hero roster (grows toward 20): HERO stays the active hero; HEROES is
# the codex pool. Heroes count toward their category.
const DARK_KNIGHT = {"id": "dark_knight", "category": "ABYSS", "name": "Dark Knight", "strength": 18, "type": "melee", "element": "frost", "rarity": "legendary"}
# Cultural legends (country pride program): famous heroes from real
# nations — a player who finds their country's legend keeps playing.
# Target ~6 heroes per category (counted inside the ~30 per category).
const HANNIBAL = {"id": "hannibal", "category": "CITY", "name": "Hannibal", "strength": 18, "type": "melee", "rarity": "legendary"}
const DIDO = {"id": "dido", "category": "CITY", "name": "Dido", "strength": 16, "type": "ranged", "rarity": "legendary"}
const DAVY_JONES = {"id": "davy_jones", "category": "ISLAND", "name": "Davy Jones", "strength": 17, "type": "melee", "element": "frost", "rarity": "legendary"}
const LEONIDAS = {"id": "leonidas", "category": "MOUNTAIN", "name": "Leonidas", "strength": 18, "type": "melee", "rarity": "legendary"}
const JOAN_OF_ARC = {"id": "joan_of_arc", "category": "TEMPLE", "name": "Joan of Arc", "strength": 16, "type": "melee", "element": "fire", "rarity": "legendary"}
const GENGHIS_KHAN = {"id": "genghis_khan", "category": "WASTELAND", "name": "Genghis Khan", "strength": 18, "type": "ranged", "element": "fire", "rarity": "legendary"}
const THOR = {"id": "thor", "category": "MOUNTAIN", "name": "Thor", "strength": 19, "type": "melee", "element": "lightning", "rarity": "legendary"}
const SINBAD = {"id": "sinbad", "category": "DESERT", "name": "Sinbad", "strength": 16, "type": "melee", "rarity": "legendary"}
const LA_LLORONA = {"id": "la_llorona", "category": "SWAMP", "name": "La Llorona", "strength": 15, "type": "ranged", "element": "frost", "rarity": "legendary"}
const CUCHULAINN = {"id": "cuchulainn", "category": "FOREST", "name": "Cuchulainn", "strength": 18, "type": "melee", "element": "fire", "rarity": "legendary"}
const AL_KAHINA = {"id": "al_kahina", "category": "WASTELAND", "name": "Al-Kahina", "strength": 17, "type": "melee", "rarity": "legendary"}
const AH_PUCH = {"id": "ah_puch", "category": "CRYPT", "name": "Ah Puch", "strength": 16, "type": "ranged", "element": "poison", "rarity": "legendary"}
const YAMA = {"id": "yama", "category": "CRYPT", "name": "Yama", "strength": 17, "type": "melee", "rarity": "legendary"}
const PERSEPHONE = {"id": "persephone", "category": "CRYPT", "name": "Persephone", "strength": 15, "type": "ranged", "element": "poison", "rarity": "legendary"}
const SANGO = {"id": "sango", "category": "FOREST", "name": "Sango", "strength": 17, "type": "melee", "element": "lightning", "rarity": "legendary"}
const MAUI = {"id": "maui", "category": "ISLAND", "name": "Maui", "strength": 17, "type": "melee", "element": "fire", "rarity": "legendary"}
const DANGUN = {"id": "dangun", "category": "CITY", "name": "Dangun", "strength": 16, "type": "melee", "element": "lightning", "rarity": "legendary"}
const MANSA_MUSA = {"id": "mansa_musa", "category": "DESERT", "name": "Mansa Musa", "strength": 16, "type": "melee", "rarity": "legendary"}
const SCYLLA = {"id": "scylla", "category": "ABYSS", "name": "Scylla", "strength": 18, "type": "melee", "element": "poison", "rarity": "legendary"}
const DAGON = {"id": "dagon", "category": "ABYSS", "name": "Dagon", "strength": 17, "type": "melee", "element": "frost", "rarity": "legendary"}
const ABZU = {"id": "abzu", "category": "ABYSS", "name": "Abzu", "strength": 17, "type": "ranged", "element": "poison", "rarity": "legendary"}
const JORMUNGANDR = {"id": "jormungandr", "category": "ABYSS", "name": "Jormungandr", "strength": 19, "type": "melee", "element": "frost", "rarity": "legendary"}
const ABYSS_PHANTOM = {"id": "abyss_phantom", "category": "ABYSS", "name": "Abyss Phantom", "strength": 16, "type": "ranged", "rarity": "legendary"}
const KELPIE = {"id": "kelpie", "category": "SWAMP", "name": "Kelpie", "strength": 17, "type": "melee", "element": "frost", "rarity": "legendary"}
const JOROGUMO = {"id": "jorogumo", "category": "SWAMP", "name": "Jorogumo", "strength": 16, "type": "ranged", "element": "poison", "rarity": "legendary"}
const BOG_QUEEN = {"id": "bog_queen", "category": "SWAMP", "name": "Bog Queen", "strength": 15, "type": "ranged", "rarity": "legendary"}
const WISP_SOVEREIGN = {"id": "wisp_sovereign", "category": "SWAMP", "name": "Wisp Sovereign", "strength": 16, "type": "ranged", "element": "fire", "rarity": "legendary"}
const SLUAGH = {"id": "sluagh", "category": "SWAMP", "name": "Sluagh", "strength": 17, "type": "ranged", "element": "frost", "rarity": "legendary"}
const WENDIGO = {"id": "wendigo", "category": "FOREST", "name": "Wendigo", "strength": 18, "type": "melee", "rarity": "legendary"}
const HYAKUME = {"id": "hyakume", "category": "FOREST", "name": "Hyakume", "strength": 17, "type": "ranged", "element": "fire", "rarity": "legendary"}
const GRIFFIN = {"id": "griffin", "category": "MOUNTAIN", "name": "Griffin", "strength": 18, "type": "melee", "rarity": "legendary"}
const QUETZALCOATL = {"id": "quetzalcoatl", "category": "TEMPLE", "name": "Quetzalcoatl", "strength": 17, "type": "melee", "rarity": "legendary"}
const ANUBIS = {"id": "anubis", "category": "TEMPLE", "name": "Anubis", "strength": 17, "type": "melee", "element": "poison", "rarity": "legendary"}
const KALI = {"id": "kali", "category": "TEMPLE", "name": "Kali", "strength": 18, "type": "melee", "element": "fire", "rarity": "legendary"}
const IFRIT = {"id": "ifrit", "category": "WASTELAND", "name": "Ifrit", "strength": 17, "type": "ranged", "element": "fire", "rarity": "legendary"}
const ZAHHAK = {"id": "zahhak", "category": "WASTELAND", "name": "Zahhak", "strength": 17, "type": "ranged", "element": "poison", "rarity": "legendary"}
const KUPE = {"id": "kupe", "category": "ISLAND", "name": "Kupe", "strength": 17, "type": "ranged", "rarity": "legendary"}
const GILGAMESH = {"id": "gilgamesh", "category": "DESERT", "name": "Gilgamesh", "strength": 18, "type": "melee", "rarity": "legendary"}
const PRINCE_MARKO = {"id": "prince_marko", "category": "MOUNTAIN", "name": "Prince Marko", "strength": 17, "type": "melee", "rarity": "legendary"}
const HELA = {"id": "hela", "category": "CRYPT", "name": "Hela", "strength": 17, "type": "ranged", "element": "frost", "rarity": "legendary"}
const ROSTAM = {"id": "rostam", "category": "DESERT", "name": "Rostam", "strength": 18, "type": "melee", "rarity": "legendary"}
const NAMAKA = {"id": "namaka", "category": "ISLAND", "name": "Namaka", "strength": 16, "type": "ranged", "element": "fire", "rarity": "legendary"}
const NIMROD = {"id": "nimrod", "category": "WASTELAND", "name": "Nimrod", "strength": 17, "type": "ranged", "rarity": "legendary"}
const ENKIDU = {"id": "enkidu", "category": "WASTELAND", "name": "Enkidu", "strength": 17, "type": "melee", "rarity": "legendary"}
const KRISHNA = {"id": "krishna", "category": "TEMPLE", "name": "Krishna", "strength": 17, "type": "ranged", "element": "lightning", "rarity": "legendary"}
const ARCHANGEL_MICHAEL = {"id": "archangel_michael", "category": "TEMPLE", "name": "Archangel Michael", "strength": 18, "type": "melee", "element": "fire", "rarity": "legendary"}
const ARTEMIS = {"id": "artemis", "category": "FOREST", "name": "Artemis", "strength": 17, "type": "ranged", "element": "frost", "rarity": "legendary"}
const LESHY = {"id": "leshy", "category": "FOREST", "name": "Leshy", "strength": 17, "type": "melee", "element": "poison", "rarity": "legendary"}
const MULAN = {"id": "mulan", "category": "CITY", "name": "Mulan", "strength": 16, "type": "melee", "rarity": "legendary"}
const ROBIN_HOOD = {"id": "robin_hood", "category": "CITY", "name": "Robin Hood", "strength": 16, "type": "ranged", "rarity": "legendary"}
const VALKYRIE = {"id": "valkyrie", "category": "CRYPT", "name": "Valkyrie", "strength": 17, "type": "ranged", "element": "frost", "rarity": "legendary"}
const OSIRIS = {"id": "osiris", "category": "CRYPT", "name": "Osiris", "strength": 17, "type": "melee", "rarity": "legendary"}
const SARGON = {"id": "sargon", "category": "DESERT", "name": "Sargon", "strength": 17, "type": "melee", "rarity": "legendary"}
const SHAMASH = {"id": "shamash", "category": "DESERT", "name": "Shamash", "strength": 17, "type": "ranged", "element": "fire", "rarity": "legendary"}
const TAGALOA = {"id": "tagaloa", "category": "ISLAND", "name": "Tagaloa", "strength": 17, "type": "ranged", "rarity": "legendary"}
const MANANNAN = {"id": "manannan", "category": "ISLAND", "name": "Manannan", "strength": 17, "type": "ranged", "element": "frost", "rarity": "legendary"}
const LOKI = {"id": "loki", "category": "MOUNTAIN", "name": "Loki", "strength": 16, "type": "melee", "element": "poison", "rarity": "legendary"}
const SIEGFRIED = {"id": "siegfried", "category": "MOUNTAIN", "name": "Siegfried", "strength": 18, "type": "melee", "element": "fire", "rarity": "legendary"}
const HEROES := [HERO, DARK_KNIGHT, HANNIBAL, DIDO, DAVY_JONES, LEONIDAS, JOAN_OF_ARC, GENGHIS_KHAN, THOR, SINBAD, LA_LLORONA, CUCHULAINN, AL_KAHINA, AH_PUCH, YAMA, PERSEPHONE, SANGO, MAUI, DANGUN, MANSA_MUSA, SCYLLA, DAGON, ABZU, JORMUNGANDR, ABYSS_PHANTOM, KELPIE, JOROGUMO, BOG_QUEEN, WISP_SOVEREIGN, SLUAGH, WENDIGO, HYAKUME, GRIFFIN, QUETZALCOATL, ANUBIS, KALI, IFRIT, ZAHHAK, KUPE, GILGAMESH, PRINCE_MARKO, HELA, ROSTAM, NAMAKA, NIMROD, ENKIDU, KRISHNA, ARCHANGEL_MICHAEL, ARTEMIS, LESHY, MULAN, ROBIN_HOOD, VALKYRIE, OSIRIS, SARGON, SHAMASH, TAGALOA, MANANNAN, LOKI, SIEGFRIED]
const UNITS = [
	{"id": "warden", "category": "MOUNTAIN", "name": "Ash Warden", "strength": 12, "type": "melee", "element": "fire", "rarity": "common"},
	{"id": "scout", "category": "WASTELAND", "name": "Ruin Scout", "strength": 8, "type": "ranged", "element": "frost", "rarity": "uncommon", "family": "scout"},
	{"id": "guard", "category": "CITY", "name": "Iron Guard", "strength": 14, "type": "melee", "element": "lightning", "rarity": "common"},
	{"id": "archer", "category": "FOREST", "name": "Vale Archer", "strength": 7, "type": "ranged", "element": "fire", "rarity": "uncommon", "family": "archer"},
	{"id": "lancer", "category": "CRYPT", "name": "Hollow Lancer", "strength": 11, "type": "melee", "element": "frost", "rarity": "common", "family": "lancer"},
	{"id": "slinger", "category": "DESERT", "name": "Stone Slinger", "strength": 8, "type": "ranged", "element": "poison", "rarity": "uncommon", "family": "slinger"},
	{"id": "veteran", "category": "CITY", "name": "Gate Veteran", "strength": 13, "type": "melee", "passive": "regenerate", "rarity": "rare"},
	{"id": "bowyer", "category": "SWAMP", "name": "Dusk Bowyer", "strength": 7, "type": "ranged", "element": "lightning", "rarity": "rare"},
	{"id": "sentinel", "category": "ABYSS", "name": "Mist Sentinel", "strength": 10, "type": "melee", "rarity": "common"},
	{"id": "hunter", "category": "SWAMP", "name": "Marsh Hunter", "strength": 9, "type": "ranged", "element": "fire", "rarity": "rare"},
]
const CAMPAIGN_BIOMES = [
	{"id": "CITY", "name": "Crownfall City", "subtitle": "A broken capital still guards its last lanterns.", "tint": "d9b978", "shade": "252c2b", "pattern": "city", "foes": "Crown Guard", "elements": ["lightning", "poison", "fire"]},
	{"id": "WASTELAND", "name": "The Ashen Expanse", "subtitle": "Wind-carved ruins lead toward a crown of cinders.", "tint": "e58e65", "shade": "302522", "pattern": "waste", "foes": "Ashbound Raider", "elements": ["fire", "poison", "lightning"]},
	{"id": "FOREST", "name": "Greenwake Wilds", "subtitle": "Old roots braid over paths that never stay still.", "tint": "91bf82", "shade": "202d26", "pattern": "forest", "foes": "Rootbound Stalker", "elements": ["poison", "frost", "fire"]},
	{"id": "DESERT", "name": "The Glasswind Desert", "subtitle": "A sea of shifting dunes hides the old roads.", "tint": "dfbd73", "shade": "302b20", "pattern": "desert", "foes": "Glasswind Nomad", "elements": ["fire", "lightning", "poison"]},
	{"id": "MOUNTAIN", "name": "Stormpeak Range", "subtitle": "Thin air and old thunder guard every pass.", "tint": "8eb7d1", "shade": "202a33", "pattern": "mountain", "foes": "Cragwatch Raider", "elements": ["frost", "lightning", "fire"]},
	{"id": "SWAMP", "name": "Mirefen Marshes", "subtitle": "The fen keeps every name swallowed by its waters.", "tint": "a6c47d", "shade": "252d23", "pattern": "swamp", "foes": "Mirefen Warden", "elements": ["poison", "frost", "lightning"]},
	{"id": "TEMPLE", "name": "Dawnspire Sanctum", "subtitle": "A pilgrimage through a city of sealed bells.", "tint": "edd38a", "shade": "302b24", "pattern": "temple", "foes": "Sunveil Disciple", "elements": ["fire", "lightning", "frost"]},
	{"id": "CRYPT", "name": "Boneveil Necropolis", "subtitle": "Candles gutter where the dead remember the way.", "tint": "b49acb", "shade": "282333", "pattern": "crypt", "foes": "Gravebound Keeper", "elements": ["poison", "frost", "fire"]},
	{"id": "ISLAND", "name": "Blacktide Isles", "subtitle": "Salt roads and reef gates split the storm-dark sea.", "tint": "72c6c7", "shade": "1d3033", "pattern": "island", "foes": "Blacktide Marauder", "elements": ["frost", "lightning", "poison"]},
	{"id": "ABYSS", "name": "The Gloam Abyss", "subtitle": "The last road descends beneath the world's edge.", "tint": "b39ce8", "shade": "292238", "pattern": "abyss", "foes": "Gloam-Touched", "elements": ["fire", "frost", "poison", "lightning"]},
]
const LEGACY_CAMPAIGN_NODES_PER_BIOME := 4
const LEGACY_CAMPAIGN_STAGE_IDS := [
	"city_entry", "city_north", "city_south", "city_boss", "wasteland_entry", "wasteland_north", "wasteland_south", "wasteland_boss", "forest_entry", "forest_north", "forest_south", "forest_boss", "desert_entry", "desert_north", "desert_south", "desert_boss", "mountain_entry", "mountain_north", "mountain_south", "mountain_boss", "swamp_entry", "swamp_north", "swamp_south", "swamp_boss", "temple_entry", "temple_north", "temple_south", "temple_boss", "crypt_entry", "crypt_north", "crypt_south", "crypt_boss", "island_entry", "island_north", "island_south", "island_boss", "abyss_entry", "abyss_north", "abyss_south", "abyss_boss"
]
const CAMPAIGN_NODES_PER_BIOME := 10
const CAMPAIGN_GUARDIAN_SLOT := 9
const CAMPAIGN_ROUTE_LABELS := ["TRAILHEAD", "NORTH PATH", "SOUTH PATH", "LEVEL 04", "LEVEL 05", "LEVEL 06", "LEVEL 07", "LEVEL 08", "LEVEL 09", "GUARDIAN"]
const CAMPAIGN_TREASURE_BASE := 100
const CAMPAIGN_REST_BASE := 35
const CAMPAIGN_EVENT_AID_BASE := 30
const CAMPAIGN_EVENT_TOLL_BASE := 80
const STAGES = [
	{"id": "city_entry", "kind": "battle", "biome": "CITY", "route": "entry", "name": "The Broken Road", "subtitle": "The first crossing", "hero": 10, "units": [5, 6, 5, 7, 6, 6, 7, 8], "enemy_hero": "Road Hollow", "enemy_prefix": "Road Hollow", "hero_element": "", "rarity": "common"},
	{"id": "city_north", "kind": "battle", "biome": "CITY", "route": "north", "name": "Lantern Keep", "subtitle": "Through the old gates", "hero": 14, "units": [7, 8, 7, 9, 8, 8, 9, 10], "enemy_hero": "Keep Watcher", "enemy_prefix": "Lantern Guard", "hero_element": "lightning", "rarity": "uncommon"},
	{"id": "city_south", "kind": "elite", "elite_bonus": 2, "biome": "CITY", "route": "south", "name": "The Hollow Court", "subtitle": "The guardian awaits", "hero": 18, "units": [9, 9, 10, 9, 10, 11, 10, 12], "enemy_hero": "Court Revenant", "enemy_prefix": "Court Revenant", "hero_element": "lightning", "rarity": "rare"},
	{"id": "city_level_04", "kind": "battle", "biome": "CITY", "route": "level_04", "name": "The Copper Ward", "subtitle": "The old watch marks the road beyond the twin gates.", "hero": 19, "units": [9, 10, 10, 11, 10, 11, 10, 12], "enemy_hero": "The Copper Ward Keeper", "enemy_prefix": "Crown Guard", "hero_element": "lightning", "rarity": "rare", "enemy_elements": {2: "lightning", 5: "poison", 6: "fire"}},
	{"id": "city_level_05", "kind": "battle", "biome": "CITY", "route": "level_05", "name": "Old Aqueduct", "subtitle": "Water still moves beneath the cracked streets.", "hero": 20, "units": [10, 11, 11, 12, 11, 12, 11, 13], "enemy_hero": "Old Aqueduct Keeper", "enemy_prefix": "Crown Guard", "hero_element": "lightning", "rarity": "rare", "enemy_elements": {2: "lightning", 5: "poison", 6: "fire"}},
	{"id": "city_level_06", "kind": "elite", "elite_bonus": 2, "biome": "CITY", "route": "level_06", "name": "The Bellwright's Yard", "subtitle": "A foundry bell calls its wardens to the line.", "hero": 21, "units": [11, 12, 12, 13, 12, 13, 12, 14], "enemy_hero": "The Bellwright's Yard Keeper", "enemy_prefix": "Crown Guard", "hero_element": "lightning", "rarity": "rare", "enemy_elements": {2: "lightning", 5: "poison", 6: "fire"}},
	{"id": "city_level_07", "kind": "rest", "biome": "CITY", "route": "level_07", "name": "Lantern Refuge", "subtitle": "A half-lit camp shelters those who made it across.", "hero": 22, "units": [12, 13, 13, 14, 13, 14, 13, 15], "enemy_hero": "Lantern Refuge Keeper", "enemy_prefix": "Crown Guard", "hero_element": "lightning", "rarity": "rare", "enemy_elements": {2: "lightning", 5: "poison", 6: "fire"}},
	{"id": "city_level_08", "kind": "battle", "biome": "CITY", "route": "level_08", "name": "Crownfall Archive", "subtitle": "Torn ledgers point toward the last crown road.", "hero": 23, "units": [13, 14, 14, 15, 14, 15, 14, 16], "enemy_hero": "Crownfall Archive Keeper", "enemy_prefix": "Crown Guard", "hero_element": "lightning", "rarity": "rare", "enemy_elements": {2: "lightning", 5: "poison", 6: "fire"}},
	{"id": "city_level_09", "kind": "elite", "elite_bonus": 2, "biome": "CITY", "route": "level_09", "name": "Ashen Crown Approach", "subtitle": "The final watch gathers beyond the old square.", "hero": 24, "units": [14, 15, 15, 16, 15, 16, 15, 17], "enemy_hero": "Ashen Crown Approach Keeper", "enemy_prefix": "Crown Guard", "hero_element": "lightning", "rarity": "rare", "enemy_elements": {2: "lightning", 5: "poison", 6: "fire"}},
	{"id": "city_boss", "kind": "boss", "biome": "CITY", "route": "boss", "name": "The Drowned Ford", "subtitle": "A crossing under mist", "hero": 26, "units": [16, 17, 16, 18, 17, 18, 17, 19], "enemy_hero": "Drowned Shade", "enemy_prefix": "Drowned Shade", "hero_element": "lightning", "rarity": "rare", "enemy_elements": {2: "frost", 3: "poison", 6: "lightning"}},
	{"id": "wasteland_entry", "kind": "battle", "biome": "WASTELAND", "route": "entry", "name": "The Ember Vault", "subtitle": "Ash beneath the stone", "hero": 20, "units": [10, 10, 11, 10, 11, 12, 11, 13], "enemy_hero": "Vault Ashling", "enemy_prefix": "Vault Ashling", "hero_element": "fire", "rarity": "rare", "enemy_elements": {2: "fire", 3: "fire", 5: "frost", 6: "poison"}},
	{"id": "wasteland_north", "kind": "elite", "elite_bonus": 2, "biome": "WASTELAND", "route": "north", "name": "Throne of Cinders", "subtitle": "The road's last sentinel", "hero": 22, "units": [10, 11, 11, 12, 11, 12, 12, 14], "enemy_hero": "Cinder Sentinel", "enemy_prefix": "Cinder Sentinel", "hero_element": "fire", "rarity": "epic", "enemy_elements": {2: "fire", 3: "poison", 5: "frost", 6: "lightning"}},
	{"id": "wasteland_south", "kind": "treasure", "biome": "WASTELAND", "route": "south", "name": "Ashfall Causeway", "subtitle": "Caravans vanish along the glass-black causeway.", "hero": 22, "units": [11, 12, 10, 13, 12, 14, 13, 15], "enemy_hero": "Ashfall Marauder", "enemy_prefix": "Ashfall Raider", "hero_element": "fire", "rarity": "rare", "enemy_elements": {2: "fire", 5: "poison", 6: "lightning"}},
	{"id": "wasteland_level_04", "kind": "battle", "biome": "WASTELAND", "route": "level_04", "name": "Cinder Flats", "subtitle": "Cinder wind sweeps across a newly opened route.", "hero": 23, "units": [14, 15, 13, 16, 15, 17, 16, 18], "enemy_hero": "Cinder Flats Keeper", "enemy_prefix": "Ashbound Raider", "hero_element": "fire", "rarity": "rare", "enemy_elements": {2: "fire", 5: "poison", 6: "lightning"}},
	{"id": "wasteland_level_05", "kind": "battle", "biome": "WASTELAND", "route": "level_05", "name": "The Glass Barrens", "subtitle": "A glass ridge hides a watchful raider band.", "hero": 24, "units": [14, 15, 13, 16, 15, 17, 16, 18], "enemy_hero": "The Glass Barrens Keeper", "enemy_prefix": "Ashbound Raider", "hero_element": "fire", "rarity": "rare", "enemy_elements": {2: "fire", 5: "poison", 6: "lightning"}},
	{"id": "wasteland_level_06", "kind": "elite", "elite_bonus": 2, "biome": "WASTELAND", "route": "level_06", "name": "Rider's Rest", "subtitle": "The ashbound elite holds the narrow descent.", "hero": 25, "units": [14, 15, 13, 16, 15, 17, 16, 18], "enemy_hero": "Rider's Rest Keeper", "enemy_prefix": "Ashbound Raider", "hero_element": "fire", "rarity": "rare", "enemy_elements": {2: "fire", 5: "poison", 6: "lightning"}},
	{"id": "wasteland_level_07", "kind": "treasure", "biome": "WASTELAND", "route": "level_07", "name": "Ashfall Vault", "subtitle": "A buried cache glints beneath the black sand.", "hero": 26, "units": [15, 16, 14, 17, 16, 18, 17, 19], "enemy_hero": "Ashfall Vault Keeper", "enemy_prefix": "Ashbound Raider", "hero_element": "fire", "rarity": "rare", "enemy_elements": {2: "fire", 5: "poison", 6: "lightning"}},
	{"id": "wasteland_level_08", "kind": "battle", "biome": "WASTELAND", "route": "level_08", "name": "Sootwind Ridge", "subtitle": "Soot-dark scouts press the road ahead.", "hero": 27, "units": [16, 17, 15, 18, 17, 19, 18, 20], "enemy_hero": "Sootwind Ridge Keeper", "enemy_prefix": "Ashbound Raider", "hero_element": "fire", "rarity": "rare", "enemy_elements": {2: "fire", 5: "poison", 6: "lightning"}},
	{"id": "wasteland_level_09", "kind": "elite", "elite_bonus": 2, "biome": "WASTELAND", "route": "level_09", "name": "Cinder Stair", "subtitle": "The regent's guard seals the final stair.", "hero": 28, "units": [17, 18, 16, 19, 18, 20, 19, 21], "enemy_hero": "Cinder Stair Keeper", "enemy_prefix": "Ashbound Raider", "hero_element": "fire", "rarity": "rare", "enemy_elements": {2: "fire", 5: "poison", 6: "lightning"}},
	{"id": "wasteland_boss", "kind": "boss", "biome": "WASTELAND", "route": "boss", "name": "The Cinder Regent", "subtitle": "The regent waits beneath a crown of flame.", "hero": 30, "units": [19, 20, 18, 21, 20, 22, 21, 23], "enemy_hero": "The Cinder Regent", "enemy_prefix": "Cinderbound", "hero_element": "fire", "rarity": "rare", "enemy_elements": {2: "fire", 5: "poison", 6: "lightning"}},
	{"id": "forest_entry", "kind": "battle", "biome": "FOREST", "route": "entry", "name": "Greenwake Trail", "subtitle": "Roots reclaim the trail beyond the city wall.", "hero": 22, "units": [10, 11, 9, 12, 11, 13, 12, 14], "enemy_hero": "Rootwake Scout", "enemy_prefix": "Rootbound Stalker", "hero_element": "poison", "rarity": "epic", "enemy_elements": {2: "poison", 5: "frost", 6: "fire"}},
	{"id": "forest_north", "kind": "event", "biome": "FOREST", "route": "north", "name": "Hollowbark Crossing", "subtitle": "A timber fort watches the northern canopy.", "hero": 24, "units": [12, 13, 11, 14, 13, 15, 14, 16], "enemy_hero": "Hollowbark Keeper", "enemy_prefix": "Hollowbark Guard", "hero_element": "poison", "rarity": "epic", "enemy_elements": {2: "poison", 5: "frost", 6: "fire"}},
	{"id": "forest_south", "kind": "battle", "biome": "FOREST", "route": "south", "name": "Thornsong Path", "subtitle": "Thorn and mist hide the southern trail.", "hero": 24, "units": [12, 13, 11, 14, 13, 15, 14, 16], "enemy_hero": "Thornsong Stalker", "enemy_prefix": "Thornsong Hunter", "hero_element": "poison", "rarity": "epic", "enemy_elements": {2: "poison", 5: "frost", 6: "fire"}},
	{"id": "forest_level_04", "kind": "battle", "biome": "FOREST", "route": "level_04", "name": "Rootwake Hollow", "subtitle": "Old roots close around the newly cleared trail.", "hero": 25, "units": [15, 16, 14, 17, 16, 18, 17, 19], "enemy_hero": "Rootwake Hollow Keeper", "enemy_prefix": "Rootbound Stalker", "hero_element": "poison", "rarity": "epic", "enemy_elements": {2: "poison", 5: "frost", 6: "fire"}},
	{"id": "forest_level_05", "kind": "battle", "biome": "FOREST", "route": "level_05", "name": "Mossglass Path", "subtitle": "Moss hides the footprints of the northern patrol.", "hero": 26, "units": [15, 16, 14, 17, 16, 18, 17, 19], "enemy_hero": "Mossglass Path Keeper", "enemy_prefix": "Rootbound Stalker", "hero_element": "poison", "rarity": "epic", "enemy_elements": {2: "poison", 5: "frost", 6: "fire"}},
	{"id": "forest_level_06", "kind": "elite", "elite_bonus": 2, "biome": "FOREST", "route": "level_06", "name": "Old Growth Patrol", "subtitle": "The forest's elite stands beneath the thorn canopy.", "hero": 27, "units": [15, 16, 14, 17, 16, 18, 17, 19], "enemy_hero": "Old Growth Patrol Keeper", "enemy_prefix": "Rootbound Stalker", "hero_element": "poison", "rarity": "epic", "enemy_elements": {2: "poison", 5: "frost", 6: "fire"}},
	{"id": "forest_level_07", "kind": "event", "biome": "FOREST", "route": "level_07", "name": "Whisperleaf Camp", "subtitle": "A traveler's choice waits beneath the hollow boughs.", "hero": 28, "units": [16, 17, 15, 18, 17, 19, 18, 20], "enemy_hero": "Whisperleaf Camp Keeper", "enemy_prefix": "Rootbound Stalker", "hero_element": "poison", "rarity": "epic", "enemy_elements": {2: "poison", 5: "frost", 6: "fire"}},
	{"id": "forest_level_08", "kind": "battle", "biome": "FOREST", "route": "level_08", "name": "Thornsong Basin", "subtitle": "Rootbound hunters stalk the eastern switchback.", "hero": 29, "units": [17, 18, 16, 19, 18, 20, 19, 21], "enemy_hero": "Thornsong Basin Keeper", "enemy_prefix": "Rootbound Stalker", "hero_element": "poison", "rarity": "epic", "enemy_elements": {2: "poison", 5: "frost", 6: "fire"}},
	{"id": "forest_level_09", "kind": "elite", "elite_bonus": 2, "biome": "FOREST", "route": "level_09", "name": "Heartwood Reach", "subtitle": "A veteran grove guard protects the heartwood road.", "hero": 30, "units": [18, 19, 17, 20, 19, 21, 20, 22], "enemy_hero": "Heartwood Reach Keeper", "enemy_prefix": "Rootbound Stalker", "hero_element": "poison", "rarity": "epic", "enemy_elements": {2: "poison", 5: "frost", 6: "fire"}},
	{"id": "forest_boss", "kind": "boss", "biome": "FOREST", "route": "boss", "name": "The Oldroot Warden", "subtitle": "The oldest tree stirs beneath the green hush.", "hero": 32, "units": [20, 21, 19, 22, 21, 23, 22, 24], "enemy_hero": "The Oldroot Warden", "enemy_prefix": "Gloamroot", "hero_element": "poison", "rarity": "epic", "enemy_elements": {2: "poison", 5: "frost", 6: "fire"}},
	{"id": "desert_entry", "kind": "battle", "biome": "DESERT", "route": "entry", "name": "Glasswind Pass", "subtitle": "Heat-shimmer bends the path ahead.", "hero": 24, "units": [11, 12, 10, 13, 12, 14, 13, 15], "enemy_hero": "Glasswind Seer", "enemy_prefix": "Glasswind Nomad", "hero_element": "fire", "rarity": "epic", "enemy_elements": {2: "fire", 5: "lightning", 6: "poison"}},
	{"id": "desert_north", "kind": "treasure", "biome": "DESERT", "route": "north", "name": "Saffron Outpost", "subtitle": "A brass outpost clings to the northern ridge.", "hero": 26, "units": [13, 14, 12, 15, 14, 16, 15, 17], "enemy_hero": "Saffron Marshal", "enemy_prefix": "Saffron Guard", "hero_element": "fire", "rarity": "epic", "enemy_elements": {2: "fire", 5: "lightning", 6: "poison"}},
	{"id": "desert_south", "kind": "rest", "biome": "DESERT", "route": "south", "name": "The Shifting Dunes", "subtitle": "The dunes move when the wind falls silent.", "hero": 26, "units": [13, 14, 12, 15, 14, 16, 15, 17], "enemy_hero": "Dune Wraith", "enemy_prefix": "Dune Stalker", "hero_element": "fire", "rarity": "epic", "enemy_elements": {2: "fire", 5: "lightning", 6: "poison"}},
	{"id": "desert_level_04", "kind": "battle", "biome": "DESERT", "route": "level_04", "name": "Sunscar Road", "subtitle": "Sun-scarred stones lead farther into the glasswind.", "hero": 27, "units": [16, 17, 15, 18, 17, 19, 18, 20], "enemy_hero": "Sunscar Road Keeper", "enemy_prefix": "Glasswind Nomad", "hero_element": "fire", "rarity": "epic", "enemy_elements": {2: "fire", 5: "lightning", 6: "poison"}},
	{"id": "desert_level_05", "kind": "battle", "biome": "DESERT", "route": "level_05", "name": "The Saltglass Convoy", "subtitle": "A convoy guard blocks the ridge above the dunes.", "hero": 28, "units": [16, 17, 15, 18, 17, 19, 18, 20], "enemy_hero": "The Saltglass Convoy Keeper", "enemy_prefix": "Glasswind Nomad", "hero_element": "fire", "rarity": "epic", "enemy_elements": {2: "fire", 5: "lightning", 6: "poison"}},
	{"id": "desert_level_06", "kind": "elite", "elite_bonus": 2, "biome": "DESERT", "route": "level_06", "name": "The Brass Wastes", "subtitle": "The elite watch patrols a shifting salt basin.", "hero": 29, "units": [16, 17, 15, 18, 17, 19, 18, 20], "enemy_hero": "The Brass Wastes Keeper", "enemy_prefix": "Glasswind Nomad", "hero_element": "fire", "rarity": "epic", "enemy_elements": {2: "fire", 5: "lightning", 6: "poison"}},
	{"id": "desert_level_07", "kind": "rest", "biome": "DESERT", "route": "level_07", "name": "Saffron Oasis", "subtitle": "A quiet rest site offers a moment out of the glare.", "hero": 30, "units": [17, 18, 16, 19, 18, 20, 19, 21], "enemy_hero": "Saffron Oasis Keeper", "enemy_prefix": "Glasswind Nomad", "hero_element": "fire", "rarity": "epic", "enemy_elements": {2: "fire", 5: "lightning", 6: "poison"}},
	{"id": "desert_level_08", "kind": "battle", "biome": "DESERT", "route": "level_08", "name": "The Mirage Garden", "subtitle": "Mirage-marked sentries gather around the old well.", "hero": 31, "units": [18, 19, 17, 20, 19, 21, 20, 22], "enemy_hero": "The Mirage Garden Keeper", "enemy_prefix": "Glasswind Nomad", "hero_element": "fire", "rarity": "epic", "enemy_elements": {2: "fire", 5: "lightning", 6: "poison"}},
	{"id": "desert_level_09", "kind": "elite", "elite_bonus": 2, "biome": "DESERT", "route": "level_09", "name": "Buried Well Approach", "subtitle": "The sultan's last shield rises before the buried gate.", "hero": 32, "units": [19, 20, 18, 21, 20, 22, 21, 23], "enemy_hero": "Buried Well Approach Keeper", "enemy_prefix": "Glasswind Nomad", "hero_element": "fire", "rarity": "epic", "enemy_elements": {2: "fire", 5: "lightning", 6: "poison"}},
	{"id": "desert_boss", "kind": "boss", "biome": "DESERT", "route": "boss", "name": "The Mirage Sultan", "subtitle": "The Sultan's mirage guards the buried well.", "hero": 34, "units": [21, 22, 20, 23, 22, 24, 23, 25], "enemy_hero": "The Mirage Sultan", "enemy_prefix": "Mirage-Bound", "hero_element": "fire", "rarity": "epic", "enemy_elements": {2: "fire", 5: "lightning", 6: "poison"}},
	{"id": "mountain_entry", "kind": "battle", "biome": "MOUNTAIN", "route": "entry", "name": "Stormpeak Ascent", "subtitle": "A narrow stair winds into high blue air.", "hero": 26, "units": [12, 13, 11, 14, 13, 15, 14, 16], "enemy_hero": "Peakbound Scout", "enemy_prefix": "Peakbound Raider", "hero_element": "frost", "rarity": "epic", "enemy_elements": {2: "frost", 5: "lightning", 6: "fire"}},
	{"id": "mountain_north", "kind": "elite", "elite_bonus": 3, "biome": "MOUNTAIN", "route": "north", "name": "Cragwatch Hold", "subtitle": "The northern keep watches the storm line.", "hero": 28, "units": [14, 15, 13, 16, 15, 17, 16, 18], "enemy_hero": "Cragwatch Captain", "enemy_prefix": "Cragwatch Guard", "hero_element": "frost", "rarity": "epic", "enemy_elements": {2: "frost", 5: "lightning", 6: "fire"}},
	{"id": "mountain_south", "kind": "event", "biome": "MOUNTAIN", "route": "south", "name": "Thunder Bridge", "subtitle": "Lightning bridges the southern ravine.", "hero": 28, "units": [14, 15, 13, 16, 15, 17, 16, 18], "enemy_hero": "Stormbridge Duelist", "enemy_prefix": "Stormbridge Warden", "hero_element": "frost", "rarity": "epic", "enemy_elements": {2: "frost", 5: "lightning", 6: "fire"}},
	{"id": "mountain_level_04", "kind": "battle", "biome": "MOUNTAIN", "route": "level_04", "name": "Rimewall Pass", "subtitle": "A narrow ledge opens beyond the first storm pass.", "hero": 29, "units": [17, 18, 16, 19, 18, 20, 19, 21], "enemy_hero": "Rimewall Pass Keeper", "enemy_prefix": "Cragwatch Raider", "hero_element": "frost", "rarity": "epic", "enemy_elements": {2: "frost", 5: "lightning", 6: "fire"}},
	{"id": "mountain_level_05", "kind": "battle", "biome": "MOUNTAIN", "route": "level_05", "name": "Galehook Bridge", "subtitle": "Gale-scarred sentries defend the high bridge.", "hero": 30, "units": [17, 18, 16, 19, 18, 20, 19, 21], "enemy_hero": "Galehook Bridge Keeper", "enemy_prefix": "Cragwatch Raider", "hero_element": "frost", "rarity": "epic", "enemy_elements": {2: "frost", 5: "lightning", 6: "fire"}},
	{"id": "mountain_level_06", "kind": "elite", "elite_bonus": 2, "biome": "MOUNTAIN", "route": "level_06", "name": "The Shard Crags", "subtitle": "The cragwatch elite holds the split in the ridge.", "hero": 31, "units": [17, 18, 16, 19, 18, 20, 19, 21], "enemy_hero": "The Shard Crags Keeper", "enemy_prefix": "Cragwatch Raider", "hero_element": "frost", "rarity": "epic", "enemy_elements": {2: "frost", 5: "lightning", 6: "fire"}},
	{"id": "mountain_level_07", "kind": "event", "biome": "MOUNTAIN", "route": "level_07", "name": "Stormwatch Shelter", "subtitle": "A storm shelter waits below the lightning line.", "hero": 32, "units": [18, 19, 17, 20, 19, 21, 20, 22], "enemy_hero": "Stormwatch Shelter Keeper", "enemy_prefix": "Cragwatch Raider", "hero_element": "frost", "rarity": "epic", "enemy_elements": {2: "frost", 5: "lightning", 6: "fire"}},
	{"id": "mountain_level_08", "kind": "battle", "biome": "MOUNTAIN", "route": "level_08", "name": "Thunderline Rise", "subtitle": "Peakbound scouts close in through the broken scree.", "hero": 33, "units": [19, 20, 18, 21, 20, 22, 21, 23], "enemy_hero": "Thunderline Rise Keeper", "enemy_prefix": "Cragwatch Raider", "hero_element": "frost", "rarity": "epic", "enemy_elements": {2: "frost", 5: "lightning", 6: "fire"}},
	{"id": "mountain_level_09", "kind": "elite", "elite_bonus": 2, "biome": "MOUNTAIN", "route": "level_09", "name": "Peak Crown Road", "subtitle": "The thunder guard watches the mountain's crown.", "hero": 34, "units": [20, 21, 19, 22, 21, 23, 22, 24], "enemy_hero": "Peak Crown Road Keeper", "enemy_prefix": "Cragwatch Raider", "hero_element": "frost", "rarity": "epic", "enemy_elements": {2: "frost", 5: "lightning", 6: "fire"}},
	{"id": "mountain_boss", "kind": "boss", "biome": "MOUNTAIN", "route": "boss", "name": "The Thunder Titan", "subtitle": "A titan sleeps beneath the peak's crown.", "hero": 36, "units": [22, 23, 21, 24, 23, 25, 24, 26], "enemy_hero": "The Thunder Titan", "enemy_prefix": "Thunderbound", "hero_element": "frost", "rarity": "epic", "enemy_elements": {2: "frost", 5: "lightning", 6: "fire"}},
	{"id": "swamp_entry", "kind": "battle", "biome": "SWAMP", "route": "entry", "name": "Mirefen Crossing", "subtitle": "Black water parts around a half-sunken road.", "hero": 28, "units": [13, 14, 12, 15, 14, 16, 15, 17], "enemy_hero": "Mirefen Lookout", "enemy_prefix": "Mirefen Warden", "hero_element": "poison", "rarity": "epic", "enemy_elements": {2: "poison", 5: "frost", 6: "lightning"}},
	{"id": "swamp_north", "kind": "rest", "biome": "SWAMP", "route": "north", "name": "The Sunken Bell", "subtitle": "A bell tolls below the northern reed beds.", "hero": 30, "units": [15, 16, 14, 17, 16, 18, 17, 19], "enemy_hero": "Bell-Ringer", "enemy_prefix": "Bell Keeper", "hero_element": "poison", "rarity": "epic", "enemy_elements": {2: "poison", 5: "frost", 6: "lightning"}},
	{"id": "swamp_south", "kind": "battle", "biome": "SWAMP", "route": "south", "name": "The Reed Maze", "subtitle": "The southern maze shifts with each step.", "hero": 30, "units": [15, 16, 14, 17, 16, 18, 17, 19], "enemy_hero": "Reedmaze Hunter", "enemy_prefix": "Reedmaze Stalker", "hero_element": "poison", "rarity": "epic", "enemy_elements": {2: "poison", 5: "frost", 6: "lightning"}},
	{"id": "swamp_level_04", "kind": "battle", "biome": "SWAMP", "route": "level_04", "name": "Reedblack Ford", "subtitle": "Reeds part around a road the mire tried to swallow.", "hero": 31, "units": [18, 19, 17, 20, 19, 21, 20, 22], "enemy_hero": "Reedblack Ford Keeper", "enemy_prefix": "Mirefen Warden", "hero_element": "poison", "rarity": "epic", "enemy_elements": {2: "poison", 5: "frost", 6: "lightning"}},
	{"id": "swamp_level_05", "kind": "battle", "biome": "SWAMP", "route": "level_05", "name": "The Pale Mire", "subtitle": "Pale shapes move through the half-drowned fen.", "hero": 32, "units": [18, 19, 17, 20, 19, 21, 20, 22], "enemy_hero": "The Pale Mire Keeper", "enemy_prefix": "Mirefen Warden", "hero_element": "poison", "rarity": "epic", "enemy_elements": {2: "poison", 5: "frost", 6: "lightning"}},
	{"id": "swamp_level_06", "kind": "elite", "elite_bonus": 3, "biome": "SWAMP", "route": "level_06", "name": "Muckroot Causeway", "subtitle": "Mirefen elites guard the causeway's old stones.", "hero": 33, "units": [18, 19, 17, 20, 19, 21, 20, 22], "enemy_hero": "Muckroot Causeway Keeper", "enemy_prefix": "Mirefen Warden", "hero_element": "poison", "rarity": "epic", "enemy_elements": {2: "poison", 5: "frost", 6: "lightning"}},
	{"id": "swamp_level_07", "kind": "treasure", "biome": "SWAMP", "route": "level_07", "name": "Bellwater Refuge", "subtitle": "A cache lies beneath the bell-water shallows.", "hero": 34, "units": [19, 20, 18, 21, 20, 22, 21, 23], "enemy_hero": "Bellwater Refuge Keeper", "enemy_prefix": "Mirefen Warden", "hero_element": "poison", "rarity": "epic", "enemy_elements": {2: "poison", 5: "frost", 6: "lightning"}},
	{"id": "swamp_level_08", "kind": "battle", "biome": "SWAMP", "route": "level_08", "name": "The Drowned Orchard", "subtitle": "The drowned orchard stirs with Gloam-touched life.", "hero": 35, "units": [20, 21, 19, 22, 21, 23, 22, 24], "enemy_hero": "The Drowned Orchard Keeper", "enemy_prefix": "Mirefen Warden", "hero_element": "poison", "rarity": "epic", "enemy_elements": {2: "poison", 5: "frost", 6: "lightning"}},
	{"id": "swamp_level_09", "kind": "elite", "elite_bonus": 3, "biome": "SWAMP", "route": "level_09", "name": "Mire Throne Stair", "subtitle": "The sovereign's wardens wait above the black throne.", "hero": 36, "units": [21, 22, 20, 23, 22, 24, 23, 25], "enemy_hero": "Mire Throne Stair Keeper", "enemy_prefix": "Mirefen Warden", "hero_element": "poison", "rarity": "epic", "enemy_elements": {2: "poison", 5: "frost", 6: "lightning"}},
	{"id": "swamp_boss", "kind": "boss", "biome": "SWAMP", "route": "boss", "name": "The Mire Sovereign", "subtitle": "The mire sovereign rises from the drowned throne.", "hero": 38, "units": [23, 24, 22, 25, 24, 26, 25, 27], "enemy_hero": "The Mire Sovereign", "enemy_prefix": "Mirebound", "hero_element": "poison", "rarity": "epic", "enemy_elements": {2: "poison", 5: "frost", 6: "lightning"}},
	{"id": "temple_entry", "kind": "battle", "biome": "TEMPLE", "route": "entry", "name": "Pilgrim's Steps", "subtitle": "Pilgrim stones climb toward the first gate.", "hero": 30, "units": [14, 15, 13, 16, 15, 17, 16, 18], "enemy_hero": "Pilgrim Guard", "enemy_prefix": "Pilgrim Shade", "hero_element": "fire", "rarity": "legendary", "enemy_elements": {2: "fire", 5: "lightning", 6: "frost"}},
	{"id": "temple_north", "kind": "event", "biome": "TEMPLE", "route": "north", "name": "Veiled Sanctuary", "subtitle": "A veiled sanctuary bars the northern stair.", "hero": 32, "units": [16, 17, 15, 18, 17, 19, 18, 20], "enemy_hero": "Veilbound Priest", "enemy_prefix": "Sunveil Disciple", "hero_element": "fire", "rarity": "legendary", "enemy_elements": {2: "fire", 5: "lightning", 6: "frost"}},
	{"id": "temple_south", "kind": "treasure", "biome": "TEMPLE", "route": "south", "name": "The Censer Hall", "subtitle": "Incense coils through the southern hall.", "hero": 32, "units": [16, 17, 15, 18, 17, 19, 18, 20], "enemy_hero": "Censer Keeper", "enemy_prefix": "Censer Keeper", "hero_element": "fire", "rarity": "legendary", "enemy_elements": {2: "fire", 5: "lightning", 6: "frost"}},
	{"id": "temple_level_04", "kind": "battle", "biome": "TEMPLE", "route": "level_04", "name": "Pilgrim's Ash Road", "subtitle": "Pilgrims once marked this ash road with bright bells.", "hero": 33, "units": [19, 20, 18, 21, 20, 22, 21, 23], "enemy_hero": "Pilgrim's Ash Road Keeper", "enemy_prefix": "Sunveil Disciple", "hero_element": "fire", "rarity": "legendary", "enemy_elements": {2: "fire", 5: "lightning", 6: "frost"}},
	{"id": "temple_level_05", "kind": "battle", "biome": "TEMPLE", "route": "level_05", "name": "The Sunken Cloister", "subtitle": "Sunveil sentries gather in the sealed cloister.", "hero": 34, "units": [19, 20, 18, 21, 20, 22, 21, 23], "enemy_hero": "The Sunken Cloister Keeper", "enemy_prefix": "Sunveil Disciple", "hero_element": "fire", "rarity": "legendary", "enemy_elements": {2: "fire", 5: "lightning", 6: "frost"}},
	{"id": "temple_level_06", "kind": "elite", "elite_bonus": 3, "biome": "TEMPLE", "route": "level_06", "name": "Censer Stair", "subtitle": "An elite procession blocks the steps to the altar.", "hero": 35, "units": [19, 20, 18, 21, 20, 22, 21, 23], "enemy_hero": "Censer Stair Keeper", "enemy_prefix": "Sunveil Disciple", "hero_element": "fire", "rarity": "legendary", "enemy_elements": {2: "fire", 5: "lightning", 6: "frost"}},
	{"id": "temple_level_07", "kind": "event", "biome": "TEMPLE", "route": "level_07", "name": "Quiet Bell Court", "subtitle": "A traveler's vow must be answered before the gate.", "hero": 36, "units": [20, 21, 19, 22, 21, 23, 22, 24], "enemy_hero": "Quiet Bell Court Keeper", "enemy_prefix": "Sunveil Disciple", "hero_element": "fire", "rarity": "legendary", "enemy_elements": {2: "fire", 5: "lightning", 6: "frost"}},
	{"id": "temple_level_08", "kind": "battle", "biome": "TEMPLE", "route": "level_08", "name": "Dawn's Anvil", "subtitle": "Dawn-bound guardians hold the inner passage.", "hero": 37, "units": [21, 22, 20, 23, 22, 24, 23, 25], "enemy_hero": "Dawn's Anvil Keeper", "enemy_prefix": "Sunveil Disciple", "hero_element": "fire", "rarity": "legendary", "enemy_elements": {2: "fire", 5: "lightning", 6: "frost"}},
	{"id": "temple_level_09", "kind": "elite", "elite_bonus": 3, "biome": "TEMPLE", "route": "level_09", "name": "Sanctum Outer Wall", "subtitle": "The Arbiter's final ward stands before the sanctum.", "hero": 38, "units": [22, 23, 21, 24, 23, 25, 24, 26], "enemy_hero": "Sanctum Outer Wall Keeper", "enemy_prefix": "Sunveil Disciple", "hero_element": "fire", "rarity": "legendary", "enemy_elements": {2: "fire", 5: "lightning", 6: "frost"}},
	{"id": "temple_boss", "kind": "boss", "biome": "TEMPLE", "route": "boss", "name": "The Dawn Arbiter", "subtitle": "The arbiter keeps the sanctum's final seal.", "hero": 40, "units": [24, 25, 23, 26, 25, 27, 26, 28], "enemy_hero": "The Dawn Arbiter", "enemy_prefix": "Dawnbound", "hero_element": "fire", "rarity": "legendary", "enemy_elements": {2: "fire", 5: "lightning", 6: "frost"}},
	{"id": "crypt_entry", "kind": "battle", "biome": "CRYPT", "route": "entry", "name": "Boneveil Gate", "subtitle": "A bone arch marks the silent descent.", "hero": 32, "units": [15, 16, 14, 17, 16, 18, 17, 19], "enemy_hero": "Boneveil Sentry", "enemy_prefix": "Boneveil Keeper", "hero_element": "poison", "rarity": "legendary", "enemy_elements": {2: "poison", 5: "frost", 6: "fire"}},
	{"id": "crypt_north", "kind": "elite", "elite_bonus": 3, "biome": "CRYPT", "route": "north", "name": "Candleless Hall", "subtitle": "Candleless halls open along the northern wall.", "hero": 34, "units": [17, 18, 16, 19, 18, 20, 19, 21], "enemy_hero": "Grave Cantor", "enemy_prefix": "Grave Cantor", "hero_element": "poison", "rarity": "legendary", "enemy_elements": {2: "poison", 5: "frost", 6: "fire"}},
	{"id": "crypt_south", "kind": "rest", "biome": "CRYPT", "route": "south", "name": "The Mourner's Walk", "subtitle": "The mourners' path curls through old names.", "hero": 34, "units": [17, 18, 16, 19, 18, 20, 19, 21], "enemy_hero": "Mourner's Shade", "enemy_prefix": "Mourner's Shade", "hero_element": "poison", "rarity": "legendary", "enemy_elements": {2: "poison", 5: "frost", 6: "fire"}},
	{"id": "crypt_level_04", "kind": "battle", "biome": "CRYPT", "route": "level_04", "name": "Bonechain Passage", "subtitle": "Bone chains sway above the newly opened descent.", "hero": 35, "units": [20, 21, 19, 22, 21, 23, 22, 24], "enemy_hero": "Bonechain Passage Keeper", "enemy_prefix": "Gravebound Keeper", "hero_element": "poison", "rarity": "legendary", "enemy_elements": {2: "poison", 5: "frost", 6: "fire"}},
	{"id": "crypt_level_05", "kind": "battle", "biome": "CRYPT", "route": "level_05", "name": "Candlevault", "subtitle": "Candleless keepers haunt the vault's narrow turns.", "hero": 36, "units": [20, 21, 19, 22, 21, 23, 22, 24], "enemy_hero": "Candlevault Keeper", "enemy_prefix": "Gravebound Keeper", "hero_element": "poison", "rarity": "legendary", "enemy_elements": {2: "poison", 5: "frost", 6: "fire"}},
	{"id": "crypt_level_06", "kind": "elite", "elite_bonus": 3, "biome": "CRYPT", "route": "level_06", "name": "The Epitaph Gallery", "subtitle": "The elite choir defends the gallery of names.", "hero": 37, "units": [20, 21, 19, 22, 21, 23, 22, 24], "enemy_hero": "The Epitaph Gallery Keeper", "enemy_prefix": "Gravebound Keeper", "hero_element": "poison", "rarity": "legendary", "enemy_elements": {2: "poison", 5: "frost", 6: "fire"}},
	{"id": "crypt_level_07", "kind": "rest", "biome": "CRYPT", "route": "level_07", "name": "The Mourning Rest", "subtitle": "A quiet niche offers a brief rest among the dead.", "hero": 38, "units": [21, 22, 20, 23, 22, 24, 23, 25], "enemy_hero": "The Mourning Rest Keeper", "enemy_prefix": "Gravebound Keeper", "hero_element": "poison", "rarity": "legendary", "enemy_elements": {2: "poison", 5: "frost", 6: "fire"}},
	{"id": "crypt_level_08", "kind": "battle", "biome": "CRYPT", "route": "level_08", "name": "Grave Lantern Loop", "subtitle": "Grave lanterns mark the path to the old regent.", "hero": 39, "units": [22, 23, 21, 24, 23, 25, 24, 26], "enemy_hero": "Grave Lantern Loop Keeper", "enemy_prefix": "Gravebound Keeper", "hero_element": "poison", "rarity": "legendary", "enemy_elements": {2: "poison", 5: "frost", 6: "fire"}},
	{"id": "crypt_level_09", "kind": "elite", "elite_bonus": 3, "biome": "CRYPT", "route": "level_09", "name": "Regent's Stair", "subtitle": "The crypt's last ward seals the descent below.", "hero": 40, "units": [23, 24, 22, 25, 24, 26, 25, 27], "enemy_hero": "Regent's Stair Keeper", "enemy_prefix": "Gravebound Keeper", "hero_element": "poison", "rarity": "legendary", "enemy_elements": {2: "poison", 5: "frost", 6: "fire"}},
	{"id": "crypt_boss", "kind": "boss", "biome": "CRYPT", "route": "boss", "name": "The Crypt Regent", "subtitle": "The crypt regent waits beyond the final door.", "hero": 42, "units": [25, 26, 24, 27, 26, 28, 27, 29], "enemy_hero": "The Crypt Regent", "enemy_prefix": "Gravebound", "hero_element": "poison", "rarity": "legendary", "enemy_elements": {2: "poison", 5: "frost", 6: "fire"}},
	{"id": "island_entry", "kind": "battle", "biome": "ISLAND", "route": "entry", "name": "Blacktide Shoals", "subtitle": "Black surf breaks over the first shoal.", "hero": 34, "units": [16, 17, 15, 18, 17, 19, 18, 20], "enemy_hero": "Shoal Reaver", "enemy_prefix": "Shoal Reaver", "hero_element": "frost", "rarity": "legendary", "enemy_elements": {2: "frost", 5: "lightning", 6: "poison"}},
	{"id": "island_north", "kind": "battle", "biome": "ISLAND", "route": "north", "name": "Coral Crown", "subtitle": "A coral crown marks the northern reef.", "hero": 36, "units": [18, 19, 17, 20, 19, 21, 20, 22], "enemy_hero": "Coral Sentinel", "enemy_prefix": "Coral Guard", "hero_element": "frost", "rarity": "legendary", "enemy_elements": {2: "frost", 5: "lightning", 6: "poison"}},
	{"id": "island_south", "kind": "event", "biome": "ISLAND", "route": "south", "name": "The Drowned Causeway", "subtitle": "The southern causeway sinks with the tide.", "hero": 36, "units": [18, 19, 17, 20, 19, 21, 20, 22], "enemy_hero": "Tideway Corsair", "enemy_prefix": "Tideway Corsair", "hero_element": "frost", "rarity": "legendary", "enemy_elements": {2: "frost", 5: "lightning", 6: "poison"}},
	{"id": "island_level_04", "kind": "battle", "biome": "ISLAND", "route": "level_04", "name": "Saltwake Reef", "subtitle": "Salt spray breaks across the next reef crossing.", "hero": 37, "units": [21, 22, 20, 23, 22, 24, 23, 25], "enemy_hero": "Saltwake Reef Keeper", "enemy_prefix": "Blacktide Marauder", "hero_element": "frost", "rarity": "legendary", "enemy_elements": {2: "frost", 5: "lightning", 6: "poison"}},
	{"id": "island_level_05", "kind": "battle", "biome": "ISLAND", "route": "level_05", "name": "The Broken Fleet", "subtitle": "A wrecked fleet still shelters Blacktide raiders.", "hero": 38, "units": [21, 22, 20, 23, 22, 24, 23, 25], "enemy_hero": "The Broken Fleet Keeper", "enemy_prefix": "Blacktide Marauder", "hero_element": "frost", "rarity": "legendary", "enemy_elements": {2: "frost", 5: "lightning", 6: "poison"}},
	{"id": "island_level_06", "kind": "elite", "elite_bonus": 3, "biome": "ISLAND", "route": "level_06", "name": "Stormglass Shoal", "subtitle": "The elite tideguard watches the stormglass shoal.", "hero": 39, "units": [21, 22, 20, 23, 22, 24, 23, 25], "enemy_hero": "Stormglass Shoal Keeper", "enemy_prefix": "Blacktide Marauder", "hero_element": "frost", "rarity": "legendary", "enemy_elements": {2: "frost", 5: "lightning", 6: "poison"}},
	{"id": "island_level_07", "kind": "event", "biome": "ISLAND", "route": "level_07", "name": "Tidebound Anchorage", "subtitle": "A stranded crew asks for help at the anchorage.", "hero": 40, "units": [22, 23, 21, 24, 23, 25, 24, 26], "enemy_hero": "Tidebound Anchorage Keeper", "enemy_prefix": "Blacktide Marauder", "hero_element": "frost", "rarity": "legendary", "enemy_elements": {2: "frost", 5: "lightning", 6: "poison"}},
	{"id": "island_level_08", "kind": "battle", "biome": "ISLAND", "route": "level_08", "name": "Blacktide Gate", "subtitle": "Blacktide sentries gather at the reef gate.", "hero": 41, "units": [23, 24, 22, 25, 24, 26, 25, 27], "enemy_hero": "Blacktide Gate Keeper", "enemy_prefix": "Blacktide Marauder", "hero_element": "frost", "rarity": "legendary", "enemy_elements": {2: "frost", 5: "lightning", 6: "poison"}},
	{"id": "island_level_09", "kind": "elite", "elite_bonus": 3, "biome": "ISLAND", "route": "level_09", "name": "Reef King's Road", "subtitle": "The Tide King's vanguard blocks the final road.", "hero": 42, "units": [24, 25, 23, 26, 25, 27, 26, 28], "enemy_hero": "Reef King's Road Keeper", "enemy_prefix": "Blacktide Marauder", "hero_element": "frost", "rarity": "legendary", "enemy_elements": {2: "frost", 5: "lightning", 6: "poison"}},
	{"id": "island_boss", "kind": "boss", "biome": "ISLAND", "route": "boss", "name": "The Tide King", "subtitle": "The tide king commands the storm-lit deep.", "hero": 44, "units": [26, 27, 25, 28, 27, 29, 28, 30], "enemy_hero": "The Tide King", "enemy_prefix": "Blacktide", "hero_element": "frost", "rarity": "legendary", "enemy_elements": {2: "frost", 5: "lightning", 6: "poison"}},
	{"id": "abyss_entry", "kind": "battle", "biome": "ABYSS", "route": "entry", "name": "The Last Lantern", "subtitle": "One lantern burns at the world's edge.", "hero": 36, "units": [17, 18, 16, 19, 18, 20, 19, 21], "enemy_hero": "Gloam Watcher", "enemy_prefix": "Gloam-Touched", "hero_element": "fire", "rarity": "legendary", "enemy_elements": {2: "fire", 5: "frost", 6: "poison"}},
	{"id": "abyss_north", "kind": "treasure", "biome": "ABYSS", "route": "north", "name": "Shattered Spire", "subtitle": "The shattered spire pierces a colorless sky.", "hero": 38, "units": [19, 20, 18, 21, 20, 22, 21, 23], "enemy_hero": "Spire Revenant", "enemy_prefix": "Spire Revenant", "hero_element": "fire", "rarity": "legendary", "enemy_elements": {2: "fire", 5: "frost", 6: "poison"}},
	{"id": "abyss_south", "kind": "elite", "elite_bonus": 3, "biome": "ABYSS", "route": "south", "name": "The Unmoored Gate", "subtitle": "The last gate drifts above the void.", "hero": 38, "units": [19, 20, 18, 21, 20, 22, 21, 23], "enemy_hero": "Unmoored Knight", "enemy_prefix": "Unmoored Knight", "hero_element": "fire", "rarity": "legendary", "enemy_elements": {2: "fire", 5: "frost", 6: "poison"}},
	{"id": "abyss_level_04", "kind": "battle", "biome": "ABYSS", "route": "level_04", "name": "Gloam Crossing", "subtitle": "The Gloam road continues beyond the last known lantern.", "hero": 39, "units": [22, 23, 21, 24, 23, 25, 24, 26], "enemy_hero": "Gloam Crossing Keeper", "enemy_prefix": "Gloam-Touched", "hero_element": "fire", "rarity": "legendary", "enemy_elements": {2: "fire", 5: "frost", 6: "poison"}},
	{"id": "abyss_level_05", "kind": "battle", "biome": "ABYSS", "route": "level_05", "name": "The Hollow Stair", "subtitle": "Hollow steps descend through the colorless stone.", "hero": 40, "units": [22, 23, 21, 24, 23, 25, 24, 26], "enemy_hero": "The Hollow Stair Keeper", "enemy_prefix": "Gloam-Touched", "hero_element": "fire", "rarity": "legendary", "enemy_elements": {2: "fire", 5: "frost", 6: "poison"}},
	{"id": "abyss_level_06", "kind": "elite", "elite_bonus": 3, "biome": "ABYSS", "route": "level_06", "name": "Unmoored Reach", "subtitle": "An unmoored guard drifts across the reach.", "hero": 41, "units": [22, 23, 21, 24, 23, 25, 24, 26], "enemy_hero": "Unmoored Reach Keeper", "enemy_prefix": "Gloam-Touched", "hero_element": "fire", "rarity": "legendary", "enemy_elements": {2: "fire", 5: "frost", 6: "poison"}},
	{"id": "abyss_level_07", "kind": "treasure", "biome": "ABYSS", "route": "level_07", "name": "The Last Anchorage", "subtitle": "A lost waystation glows above the void.", "hero": 42, "units": [23, 24, 22, 25, 24, 26, 25, 27], "enemy_hero": "The Last Anchorage Keeper", "enemy_prefix": "Gloam-Touched", "hero_element": "fire", "rarity": "legendary", "enemy_elements": {2: "fire", 5: "frost", 6: "poison"}},
	{"id": "abyss_level_08", "kind": "battle", "biome": "ABYSS", "route": "level_08", "name": "Nightwell Ring", "subtitle": "Nightwell echoes gather around the ring.", "hero": 43, "units": [24, 25, 23, 26, 25, 27, 26, 28], "enemy_hero": "Nightwell Ring Keeper", "enemy_prefix": "Gloam-Touched", "hero_element": "fire", "rarity": "legendary", "enemy_elements": {2: "fire", 5: "frost", 6: "poison"}},
	{"id": "abyss_level_09", "kind": "elite", "elite_bonus": 3, "biome": "ABYSS", "route": "level_09", "name": "Heartward Passage", "subtitle": "The Heart's last shield guards the descent.", "hero": 44, "units": [25, 26, 24, 27, 26, 28, 27, 29], "enemy_hero": "Heartward Passage Keeper", "enemy_prefix": "Gloam-Touched", "hero_element": "fire", "rarity": "legendary", "enemy_elements": {2: "fire", 5: "frost", 6: "poison"}},
	{"id": "abyss_boss", "kind": "boss", "biome": "ABYSS", "route": "boss", "name": "Heart of the Gloam", "subtitle": "The heart of the Gloam waits below.", "hero": 46, "units": [27, 28, 26, 29, 28, 30, 29, 31], "enemy_hero": "The Gloam Heart", "enemy_prefix": "Abyssal Echo", "hero_element": "fire", "rarity": "legendary", "enemy_elements": {2: "fire", 5: "frost", 6: "poison"}},
]

# The Ashen Circuit: three fixed exhibition bouts with fixed purses.
# Bouts never touch stage progress or stars; they only pay coins.
const ARENA_BOUTS = [
	{"id": "scrappy", "name": "SCAFFOLD SCRAPPY", "purse": 30, "modifier": 0, "hero": "Scrapyard Lead"},
	{"id": "iron", "name": "IRON CIRCUIT", "purse": 60, "modifier": 2, "hero": "Iron Marshal"},
	{"id": "champion", "name": "CHAMPION'S ROUND", "purse": 100, "modifier": 4, "hero": "The Uncrowned"},
]

# First playable dungeon slice: four elemental wings, each with three fixed rooms.
# These battles reuse campaign combat; no energy timer or new combat rule is added.
const DUNGEON_WINGS = [
	{
		"id": "fire", "name": "SUNFORGED DEPTHS", "element": "fire",
		"subtitle": "A furnace buried beneath the old road.", "foes": "Cinderbound",
		"guardian": "Cinder Warden", "elite": "Ash Castellan", "boss": "The Pyre Regent",
		"artifact_set": "sunforged",
	},
	{
		"id": "frost", "name": "RIME-SUNKEN CRYPT", "element": "frost",
		"subtitle": "A winter sealed below black water.", "foes": "Rimebound",
		"guardian": "Rime Sentinel", "elite": "Pale Marshal", "boss": "The Winter Matriarch",
		"artifact_set": "glacial",
	},
	{
		"id": "poison", "name": "THE MIRED SEPULCHRE", "element": "poison",
		"subtitle": "The marsh keeps what the dead forget.", "foes": "Mirebound",
		"guardian": "Mire Watcher", "elite": "Venom Speaker", "boss": "The Mire Sovereign",
		"artifact_set": "nightfall",
	},
	{
		"id": "lightning", "name": "STORMGLASS ARCHIVE", "element": "lightning",
		"subtitle": "Old thunder still turns its pages.", "foes": "Stormbound",
		"guardian": "Storm Keeper", "elite": "Arc Judge", "boss": "The Thunder Witness",
		"artifact_set": "stormcall",
	},
]
const DUNGEON_ROOMS = [
	{
		"name": "OUTER SEAL", "subtitle": "A guarded threshold", "hero": 12,
		"units": [6, 7, 6, 8, 7, 7, 8, 9], "rarity": "uncommon",
		"first_clear_coins": 45,
	},
	{
		"name": "INNER VAULT", "subtitle": "The keepers draw near", "hero": 16,
		"units": [8, 9, 8, 10, 9, 10, 9, 11], "rarity": "rare",
		"first_clear_coins": 65,
	},
	{
		"name": "HEART CHAMBER", "subtitle": "The wing's final guardian", "hero": 21,
		"units": [10, 11, 10, 12, 11, 12, 13, 14], "rarity": "epic",
		"first_clear_coins": 85,
	},
]
const DUNGEON_REPLAY_REWARD := 25
const DUNGEON_BOSS_FALLBACK_COINS := 100
const DUNGEON_BOSS_GEM_REWARD := 5

# Starter artifacts have price 0 (always owned); relics with a price are sold in the Market.
# Equipment carries a rarity (shown as stars), a named ability and a set.
# Wearing 2 / 3 / 4 pieces of one set on a card grants +5% / +10% / +15%
# Strength on top of the individual piece bonuses (pass-10 E).
const ARTIFACTS = [
	{"id": "ash_blade", "name": "Ashen Blade", "flat": 2, "percent": 0, "price": 0, "rarity": "common",
		"set": "standard", "ability": "Ember Edge"},
	{"id": "ward_plate", "name": "Warden Plate", "flat": 3, "percent": 0, "price": 0, "rarity": "common",
		"set": "standard", "ability": "Bulwark"},
	{"id": "rune_seal", "name": "Rune Seal", "flat": 0, "percent": 10, "price": 0, "rarity": "common",
		"set": "standard", "ability": "Ward Rune"},
	{"id": "ember_idol", "name": "Ember Idol", "flat": 2, "percent": 0, "price": 180, "rarity": "uncommon",
		"set": "ashen_circle", "ability": "Cinder Heart"},
	{"id": "tide_charm", "name": "Tide Charm", "flat": 0, "percent": 8, "price": 320, "rarity": "rare",
		"set": "ashen_circle", "ability": "Undertow"},
	{"id": "grave_bell", "name": "Grave Bell", "flat": 4, "percent": 0, "price": 480, "rarity": "epic",
		"set": "ashen_circle", "ability": "Toll of the Grave"},
	# STORMCALL (lightning set)
	{"id": "volt_scepter", "name": "Volt Scepter", "flat": 0, "percent": 8, "price": 320, "rarity": "rare",
		"set": "stormcall", "ability": "Thunder Lash"},
	{"id": "thunder_wrap", "name": "Thunder Wrap", "flat": 2, "percent": 0, "price": 180, "rarity": "uncommon",
		"set": "stormcall", "ability": "Charge Coil"},
	{"id": "tempest_crown", "name": "Tempest Crown", "flat": 4, "percent": 0, "price": 480, "rarity": "epic",
		"set": "stormcall", "ability": "Eye of the Storm"},
	# NIGHTFALL (poison set)
	{"id": "venom_fang", "name": "Venom Fang", "flat": 3, "percent": 0, "price": 320, "rarity": "rare",
		"set": "nightfall", "ability": "Toxin Bite"},
	{"id": "mire_cloak", "name": "Mire Cloak", "flat": 0, "percent": 6, "price": 180, "rarity": "uncommon",
		"set": "nightfall", "ability": "Bog Shroud"},
	{"id": "miasma_urn", "name": "Miasma Urn", "flat": 4, "percent": 0, "price": 480, "rarity": "epic",
		"set": "nightfall", "ability": "Pestilence"},
	# SUNFORGED (fire set — four pieces, the only set that can reach +15%)
	{"id": "ember_gauntlet", "name": "Ember Gauntlet", "flat": 2, "percent": 0, "price": 120, "rarity": "common",
		"set": "sunforged", "ability": "Cinder Grip"},
	{"id": "solar_amulet", "name": "Solar Amulet", "flat": 0, "percent": 6, "price": 180, "rarity": "uncommon",
		"set": "sunforged", "ability": "Sun Ward"},
	{"id": "dawn_edge", "name": "Dawn Edge", "flat": 3, "percent": 0, "price": 320, "rarity": "rare",
		"set": "sunforged", "ability": "First Light"},
	{"id": "pyre_crown", "name": "Pyre Crown", "flat": 4, "percent": 0, "price": 480, "rarity": "epic",
		"set": "sunforged", "ability": "Crown of Pyres"},
	# GUARDIAN (defense set - four pieces, BDe-style battle effects)
	{"id": "aegis_plate", "name": "Aegis Plate", "flat": 0, "percent": 0, "price": 120, "rarity": "common",
		"set": "guardian", "ability": "Guard", "fx": {"shield": 8}},
	{"id": "bastion_charm", "name": "Bastion Charm", "flat": 0, "percent": 0, "price": 180, "rarity": "uncommon",
		"set": "guardian", "ability": "Sanctum", "fx": {"protect": 8}},
	{"id": "mirror_shield", "name": "Mirror Shield", "flat": 0, "percent": 0, "price": 320, "rarity": "rare",
		"set": "guardian", "ability": "Riposte", "fx": {"thorns": 6}},
	{"id": "warden_oath", "name": "Warden Oath", "flat": 0, "percent": 0, "price": 480, "rarity": "epic",
		"set": "guardian", "ability": "Aegis Vow", "fx": {"shield": 14}},
	# DIVINE (light set)
	{"id": "dawn_talisman", "name": "Dawn Talisman", "flat": 0, "percent": 0, "price": 180, "rarity": "uncommon",
		"set": "divine", "ability": "Solace", "fx": {"regen": 5}},
	{"id": "judgment_eye", "name": "Judgment Eye", "flat": 0, "percent": 0, "price": 320, "rarity": "rare",
		"set": "divine", "ability": "Smite", "fx": {"crit": 10}},
	{"id": "martyr_sigil", "name": "Martyr Sigil", "flat": 0, "percent": 0, "price": 480, "rarity": "epic",
		"set": "divine", "ability": "Martyr", "fx": {"lifesteal": 12}},
	# REVENANT (death set)
	{"id": "bone_idol", "name": "Bone Idol", "flat": 0, "percent": 0, "price": 120, "rarity": "common",
		"set": "revenant", "ability": "Grudge", "fx": {"thorns": 4}},
	{"id": "reaver_claw", "name": "Reaver Claw", "flat": 0, "percent": 0, "price": 320, "rarity": "rare",
		"set": "revenant", "ability": "Reap", "fx": {"lifesteal": 10}},
	{"id": "soulchain", "name": "Soulchain", "flat": 0, "percent": 0, "price": 480, "rarity": "epic",
		"set": "revenant", "ability": "Phase", "fx": {"evade": 15}},
	# GLACIAL (frost set)
	{"id": "ice_wrap", "name": "Ice Wrap", "flat": 2, "percent": 0, "price": 120, "rarity": "common",
		"set": "glacial", "ability": "Permafrost"},
	{"id": "frostbite_edge", "name": "Frostbite Edge", "flat": 3, "percent": 0, "price": 320, "rarity": "rare",
		"set": "glacial", "ability": "Bite of Winter"},
	{"id": "glacier_crown", "name": "Glacier Crown", "flat": 4, "percent": 0, "price": 480, "rarity": "epic",
		"set": "glacial", "ability": "Heart of Ice"},
	# SHATTER (piercing set - strikes slip past protection)
	{"id": "splinter_dagger", "name": "Splinter Dagger", "flat": 2, "percent": 0, "price": 180, "rarity": "uncommon",
		"set": "shatter", "ability": "Sunder"},
	{"id": "crystal_lance", "name": "Crystal Lance", "flat": 0, "percent": 8, "price": 320, "rarity": "rare",
		"set": "shatter", "ability": "Shatterpoint"},
	{"id": "shatter_axe", "name": "Shatter Axe", "flat": 4, "percent": 0, "price": 480, "rarity": "epic",
		"set": "shatter", "ability": "Rending Blow"},
	# WARHUNT (savage set - frenzy below half strength)
	{"id": "rally_horn", "name": "Rally Horn", "flat": 2, "percent": 0, "price": 120, "rarity": "common",
		"set": "warhunt", "ability": "War Cry"},
	{"id": "frenzy_axe", "name": "Frenzy Axe", "flat": 3, "percent": 0, "price": 320, "rarity": "rare",
		"set": "warhunt", "ability": "Frenzy"},
	{"id": "blood_oath_ring", "name": "Blood Oath Ring", "flat": 4, "percent": 0, "price": 480, "rarity": "epic",
		"set": "warhunt", "ability": "Blood Oath"},
	# GHOSTWALK (stealth set)
	{"id": "shadow_boots", "name": "Shadow Boots", "flat": 2, "percent": 0, "price": 180, "rarity": "uncommon",
		"set": "ghostwalk", "ability": "Silent Step"},
	{"id": "night_veil", "name": "Night Veil", "flat": 0, "percent": 8, "price": 320, "rarity": "rare",
		"set": "ghostwalk", "ability": "Darkwind"},
	{"id": "wraith_shroud", "name": "Wraith Shroud", "flat": 4, "percent": 0, "price": 480, "rarity": "epic",
		"set": "ghostwalk", "ability": "Wraithform"},
	# BRAMBLE (thorns set)
	{"id": "thorn_gauntlets", "name": "Thorn Gauntlets", "flat": 2, "percent": 0, "price": 120, "rarity": "common",
		"set": "bramble", "ability": "Bramble Grip"},
	{"id": "briar_armor", "name": "Briar Armor", "flat": 3, "percent": 0, "price": 320, "rarity": "rare",
		"set": "bramble", "ability": "Thornmail"},
	{"id": "bramble_helm", "name": "Bramble Helm", "flat": 4, "percent": 0, "price": 480, "rarity": "epic",
		"set": "bramble", "ability": "Wild Crown"},
	# CHAINVOLT (chain-arc set)
	{"id": "storm_ring", "name": "Storm Ring", "flat": 0, "percent": 6, "price": 180, "rarity": "uncommon",
		"set": "chainvolt", "ability": "Arc Link"},
	{"id": "voltaic_orb", "name": "Voltaic Orb", "flat": 0, "percent": 8, "price": 320, "rarity": "rare",
		"set": "chainvolt", "ability": "Forked Bolt"},
	{"id": "stormcaller_idol", "name": "Stormcaller Idol", "flat": 4, "percent": 0, "price": 480, "rarity": "epic",
		"set": "chainvolt", "ability": "Tempest Call"},
	# SOULREAP (execute set - bonus damage vs weak foes)
	{"id": "soul_pendant", "name": "Soul Pendant", "flat": 0, "percent": 6, "price": 180, "rarity": "uncommon",
		"set": "soulreap", "ability": "Last Rites"},
	{"id": "soul_scythe", "name": "Soul Scythe", "flat": 3, "percent": 0, "price": 320, "rarity": "rare",
		"set": "soulreap", "ability": "Harvest"},
	{"id": "headsman_hood", "name": "Headsman Hood", "flat": 4, "percent": 0, "price": 480, "rarity": "epic",
		"set": "soulreap", "ability": "Final Verdict"},
	# PURGE (cleanse set - wards burn and poison each turn)
	{"id": "purge_censer", "name": "Purge Censer", "flat": 0, "percent": 6, "price": 180, "rarity": "uncommon",
		"set": "purge", "ability": "Incense"},
	{"id": "sanctified_flask", "name": "Sanctified Flask", "flat": 3, "percent": 0, "price": 320, "rarity": "rare",
		"set": "purge", "ability": "Ashwater"},
	{"id": "absolution_chalice", "name": "Absolution Chalice", "flat": 4, "percent": 0, "price": 480, "rarity": "epic",
		"set": "purge", "ability": "Absolution"},
	# SERENE (regeneration set)
	{"id": "prayer_beads", "name": "Prayer Beads", "flat": 2, "percent": 0, "price": 120, "rarity": "common",
		"set": "serene", "ability": "Still Mind"},
	{"id": "mending_robe", "name": "Mending Robe", "flat": 3, "percent": 0, "price": 320, "rarity": "rare",
		"set": "serene", "ability": "Knit Wounds"},
	{"id": "serenity_stone", "name": "Serenity Stone", "flat": 4, "percent": 0, "price": 480, "rarity": "epic",
		"set": "serene", "ability": "Perfect Calm"},
	# SECONDWIND (resurrection set)
	{"id": "everflame_heart", "name": "Everflame Heart", "flat": 2, "percent": 0, "price": 180, "rarity": "uncommon",
		"set": "secondwind", "ability": "Undying Ember"},
	{"id": "ankh_relic", "name": "Ankh Relic", "flat": 3, "percent": 0, "price": 320, "rarity": "rare",
		"set": "secondwind", "ability": "Return"},
	# ONSLAUGHT (trample set)
	{"id": "ruin_maul", "name": "Ruin Maul", "flat": 2, "percent": 0, "price": 120, "rarity": "common",
		"set": "onslaught", "ability": "Overrun"},
	{"id": "reckless_blade", "name": "Reckless Blade", "flat": 3, "percent": 0, "price": 320, "rarity": "rare",
		"set": "onslaught", "ability": "Reckless Charge"},
	# CHALLENGE (taunt set)
	{"id": "war_banner", "name": "War Banner", "flat": 0, "percent": 6, "price": 180, "rarity": "uncommon",
		"set": "challenge", "ability": "Hold Fast"},
	{"id": "champion_greaves", "name": "Champion Greaves", "flat": 3, "percent": 0, "price": 320, "rarity": "rare",
		"set": "challenge", "ability": "Unbreakable Line"},
	# WARHOST (summoning set)
	{"id": "bone_flute", "name": "Bone Flute", "flat": 2, "percent": 0, "price": 120, "rarity": "common",
		"set": "warhost", "ability": "March of Bones"},
	{"id": "war_drum", "name": "War Drum", "flat": 3, "percent": 0, "price": 320, "rarity": "rare",
		"set": "warhost", "ability": "Drum of the Dead"},
	# NULLIFY (dispel-vs-enemy set)
	{"id": "sealing_knife", "name": "Sealing Knife", "flat": 0, "percent": 6, "price": 180, "rarity": "uncommon",
		"set": "nullify", "ability": "Sever"},
	{"id": "dispel_glyph", "name": "Dispelling Glyph", "flat": 3, "percent": 0, "price": 320, "rarity": "rare",
		"set": "nullify", "ability": "Unmake"},
	# SECONDWIND grows to4: bracelet + staff shapes
	{"id": "rebirth_bracelet", "name": "Rebirth Bracelet", "flat": 0, "percent": 6, "price": 180, "rarity": "uncommon",
		"set": "secondwind", "ability": "Circlet of Return"},
	{"id": "pilgrim_staff", "name": "Pilgrim Staff", "flat": 3, "percent": 0, "price": 320, "rarity": "rare",
		"set": "secondwind", "ability": "Kindled Path"},
	# ONSLAUGHT grows to4: boots + pauldron shapes
	{"id": "charge_boots", "name": "Charge Boots", "flat": 3, "percent": 0, "price": 320, "rarity": "rare",
		"set": "onslaught", "ability": "Stampede"},
	{"id": "siege_pauldron", "name": "Siege Pauldron", "flat": 2, "percent": 0, "price": 180, "rarity": "uncommon",
		"set": "onslaught", "ability": "Battering Shoulder"},
	# CHALLENGE grows to4: bracelet + second banner
	{"id": "duelist_bracelet", "name": "Duelist Bracelet", "flat": 0, "percent": 6, "price": 180, "rarity": "uncommon",
		"set": "challenge", "ability": "Dare"},
	{"id": "deathless_banner", "name": "Deathless Banner", "flat": 3, "percent": 0, "price": 320, "rarity": "rare",
		"set": "challenge", "ability": "No Retreat"},
	# WARHOST grows to4: mask + tome shapes
	{"id": "death_mask", "name": "Death Mask", "flat": 2, "percent": 0, "price": 180, "rarity": "uncommon",
		"set": "warhost", "ability": "March Mask"},
	{"id": "legion_tome", "name": "Legion Tome", "flat": 3, "percent": 0, "price": 320, "rarity": "rare",
		"set": "warhost", "ability": "Legion Codex"},
	# NULLIFY grows to4: belt + scroll shapes
	{"id": "severing_belt", "name": "Severing Belt", "flat": 0, "percent": 6, "price": 180, "rarity": "uncommon",
		"set": "nullify", "ability": "Sever"},
	{"id": "dispel_scroll", "name": "Dispel Scroll", "flat": 3, "percent": 0, "price": 320, "rarity": "rare",
		"set": "nullify", "ability": "Banishing Script"},
]
const SET_NAMES := {"standard": "STANDARD ISSUE", "ashen_circle": "ASHEN CIRCLE",
	"stormcall": "STORMCALL", "nightfall": "NIGHTFALL", "sunforged": "SUNFORGED",
	"guardian": "GUARDIAN", "divine": "DIVINE", "revenant": "REVENANT",
	"glacial": "GLACIAL", "shatter": "SHATTER", "warhunt": "WARHUNT",
	"ghostwalk": "GHOSTWALK", "bramble": "BRAMBLE", "chainvolt": "CHAINVOLT",
	"soulreap": "SOULREAP", "purge": "PURGE", "serene": "SERENE",
	"secondwind": "SECONDWIND", "onslaught": "ONSLAUGHT", "challenge": "CHALLENGE",
	"warhost": "WARHOST", "nullify": "NULLIFY"}
const SET_BONUS_BY_PIECES := {2: 5, 3: 10, 4: 15}   # percent Strength
# Set ABILITY (BDe Set_* model): at 2 pieces the set also grants its
# ability alongside the STR% - elements ride the card's strikes, pools
# merge with piece fx. Tiers index [2 pieces, 3 pieces, 4 pieces].
const SET_ABILITIES := {
	"ashen_circle": {"element": "fire"},
	"stormcall": {"element": "lightning"},
	"nightfall": {"element": "poison"},
	"sunforged": {"element": "fire"},
	"guardian": {"shield": [6, 10, 14]},
	"divine": {"protect": [5, 8, 12]},
	"revenant": {"lifesteal": [6, 10, 14]},
	"glacial": {"element": "frost"},
	"shatter": {"piercing": true},
	"warhunt": {"savage": [40, 60, 80]},
	"ghostwalk": {"stealth": true},
	"bramble": {"thorns": [4, 8, 12]},
	"chainvolt": {"chain": [40, 60, 80]},
	"soulreap": {"reaper": [50, 75, 100]},
	"purge": {"cleanse": true},
	"serene": {"regen": [2, 3, 4]},
	"secondwind": {"resurrect": [30, 45, 60]},
	"onslaught": {"trample": [50, 75, 100]},
	"challenge": {"taunt": true},
	"warhost": {"summon": [6, 9, 12]},
	"nullify": {"dispel": true},
}
# Pass-10 (G): the Town Hall binds factions. Each level gives every unit of
# that element +2% Strength (capped at level 10 = +20%).
const FACTIONS := ["fire", "frost", "lightning", "poison"]
const FACTION_NAMES := {"fire": "EMBER", "frost": "FROST", "lightning": "VOLT", "poison": "VENOM"}
const FACTION_MAX_LEVEL := 10
const FACTION_GAIN := 2
# Pass-10 (H): card skills follow the Black Deck ability model (read-only
# reference) as documented in rules/CARD_ABILITIES_AND_EFFECTS.md — each
# element carries one innate skill that battle.gd already resolves, and
# rarity opens more passive slots.
const ELEMENT_SKILLS := {
	"fire": {"name": "SCORCH", "text": "Hits scorch the foe for 2 turns."},
	"frost": {"name": "DEEP CHILL", "text": "A chill can freeze the struck foe."},
	"poison": {"name": "VENOM", "text": "Struck foes suffer poison for 2 turns."},
	"lightning": {"name": "SURGE", "text": "Shocks silence passives for 2 turns."},
}
const RARITY_PASSIVE_SLOTS := {"common": 1, "uncommon": 1, "rare": 2, "epic": 2, "legendary": 3}
# Pass-10 (D): the Market sells summon tokens by the crate; the Shop runs a
# free daily, a weekly bundle and repeatable supply crates. No cards, ever.
const TOKEN_PACKS := [
	{"id": "crate_small", "name": "TOKEN POUCH", "tokens": 30, "price": 250},
	{"id": "crate_large", "name": "TOKEN CHEST", "tokens": 150, "price": 1000},
]
const SUPPLY_PACKS := [
	{"id": "supply_10", "name": "ROAD CRATE", "tokens": 10, "price": 110},
	{"id": "supply_50", "name": "CARAVAN CRATE", "tokens": 50, "price": 500},
	{"id": "supply_120", "name": "ARMORY CRATE", "tokens": 120, "price": 1100},
]
const DAILY_VARIANTS := [
	{"tokens": 5, "coins": 50},
	{"tokens": 8, "coins": 30},
	{"tokens": 3, "coins": 80},
]
const WEEKLY_GRANT := {"tokens": 100, "relic": true, "price": 750}
# Pass-10 (F): the Sparring Pit. Six slots, one open at the start; each
# unlock costs more, each drill runs on a timer and finishes with a manual
# LEVEL UP that permanently raises the unit's Strength by 2.
const SPARRING_SLOT_COSTS := [0, 500, 1200, 2500, 5000, 9000]
const SPARRING_DURATION := 120.0
const LEVEL_UP_GAIN := 2
# Summon-only original units. Every rarity needs at least one pool member.
const SUMMON_UNITS = [
	{"id": "clockwork_sentry", "category": "TEMPLE", "name": "Clockwork Sentry", "strength": 9, "type": "ranged", "element": "lightning", "rarity": "uncommon"},
	{"id": "thorn_beast", "category": "FOREST", "name": "Thorn Beast", "strength": 12, "type": "melee", "element": "poison", "rarity": "uncommon"},
	{"id": "tide_wraith", "category": "ISLAND", "name": "Tide Wraith", "strength": 11, "type": "ranged", "element": "frost", "rarity": "rare"},
	{"id": "grave_choir", "category": "CRYPT", "name": "Grave Choir", "strength": 16, "type": "ranged", "element": "poison", "rarity": "legendary"},
	{"id": "ash_colossus", "category": "WASTELAND", "name": "Ash Colossus", "strength": 19, "type": "melee", "element": "fire", "rarity": "legendary"},
	# Roster expansion toward 50 units (batch 4): unique silhouettes, none
	# copied from Black Deck's roster — checked against game-ref subjects
	# (mimic, siren, rat king, golem, skeletons, pegasus, werewolf...).
	{"id": "mire_toad", "category": "SWAMP", "name": "Mire Toad", "strength": 9, "type": "melee", "element": "poison", "rarity": "common"},
	{"id": "spark_sprite", "category": "MOUNTAIN", "name": "Spark Sprite", "strength": 6, "type": "ranged", "element": "lightning", "rarity": "common"},
	{"id": "ember_fox", "category": "FOREST", "name": "Ember Fox", "strength": 9, "type": "ranged", "element": "fire", "rarity": "uncommon"},
	{"id": "iron_scarecrow", "category": "CITY", "name": "Iron Scarecrow", "strength": 11, "type": "melee", "element": "poison", "rarity": "uncommon"},
	{"id": "frost_finback", "category": "ISLAND", "name": "Frost Finback", "strength": 13, "type": "melee", "element": "frost", "rarity": "rare"},
	{"id": "glacier_rhino", "category": "MOUNTAIN", "name": "Glacier Rhino", "strength": 14, "type": "melee", "element": "frost", "rarity": "rare"},
	{"id": "sandwyrm", "category": "DESERT", "name": "Sandwyrm", "strength": 13, "type": "melee", "element": "poison", "rarity": "rare"},
	{"id": "grimoire_wisp", "category": "TEMPLE", "name": "Grimoire Wisp", "strength": 15, "type": "ranged", "element": "lightning", "rarity": "epic"},
	{"id": "obsidian_panther", "category": "WASTELAND", "name": "Obsidian Panther", "strength": 16, "type": "melee", "element": "fire", "rarity": "epic"},
	{"id": "ember_crab", "category": "ISLAND", "name": "Ember Crab", "strength": 8, "type": "melee", "element": "fire", "rarity": "common"},
	# Replacements for subjects that collided with Black Deck's roster
	# (scorpion, ladybug/scarab, harpy, imp, fungus, beholder-eye).
	{"id": "mire_hog", "category": "SWAMP", "name": "Mire Hog", "strength": 11, "type": "melee", "element": "poison", "rarity": "uncommon"},
	{"id": "iron_pangolin", "category": "MOUNTAIN", "name": "Iron Pangolin", "strength": 10, "type": "melee", "element": "lightning", "rarity": "uncommon"},
	{"id": "murk_octopus", "category": "SWAMP", "name": "Murk Octopus", "strength": 15, "type": "ranged", "element": "poison", "rarity": "epic"},
	{"id": "flame_moth", "category": "TEMPLE", "name": "Flame Moth", "strength": 9, "type": "ranged", "element": "fire", "rarity": "uncommon"},
	{"id": "volt_jelly", "category": "ISLAND", "name": "Volt Jelly", "strength": 10, "type": "ranged", "element": "lightning", "rarity": "uncommon"},
	{"id": "pyre_phoenix", "category": "TEMPLE", "name": "Pyre Phoenix", "strength": 15, "type": "melee", "element": "fire", "rarity": "epic"},
	# Three more unique units; gloom_mole is an element-less NORMAL card
	# (no element key — equipment may grant themes later, art never changes).
	{"id": "gloom_mole", "category": "ABYSS", "name": "Gloom Mole", "strength": 8, "type": "melee", "rarity": "common"},
	{"id": "aurora_owl", "category": "MOUNTAIN", "name": "Aurora Owl", "strength": 12, "type": "ranged", "element": "frost", "rarity": "rare"},
	{"id": "cactus_brute", "category": "DESERT", "name": "Cactus Brute", "strength": 11, "type": "melee", "element": "poison", "rarity": "uncommon"},
	# Mythical/legendary creatures (user request): bigfoot, samurai,
	# giant devil and other legends — our names, their concepts.
	{"id": "mossback", "category": "FOREST", "name": "Mossback", "strength": 14, "type": "melee", "rarity": "rare"},
	{"id": "crimson_shogun", "category": "TEMPLE", "name": "Crimson Shogun", "strength": 16, "type": "melee", "element": "fire", "rarity": "epic"},
	{"id": "cinder_tyrant", "category": "ABYSS", "name": "Cinder Tyrant", "strength": 19, "type": "melee", "element": "fire", "rarity": "legendary"},
	{"id": "gorehorn", "category": "CRYPT", "name": "Gorehorn", "strength": 13, "type": "melee", "rarity": "rare"},
	{"id": "stonegaze", "category": "SWAMP", "name": "Stonegaze", "strength": 15, "type": "ranged", "element": "poison", "rarity": "epic"},
	{"id": "omen_hound", "category": "CRYPT", "name": "Omen Hound", "strength": 13, "type": "melee", "element": "fire", "rarity": "rare"},
	{"id": "dust_sultan", "category": "DESERT", "name": "Dust Sultan", "strength": 16, "type": "ranged", "element": "lightning", "rarity": "epic"},
	{"id": "howl_spectre", "category": "CRYPT", "name": "Howl Spectre", "strength": 12, "type": "ranged", "element": "frost", "rarity": "rare"},
	{"id": "antler_wraith", "category": "FOREST", "name": "Antler Wraith", "strength": 11, "type": "melee", "element": "poison", "rarity": "uncommon"},
	{"id": "storm_talon", "category": "MOUNTAIN", "name": "Storm Talon", "strength": 12, "type": "ranged", "element": "lightning", "rarity": "rare"},
	{"id": "oculus_titan", "category": "MOUNTAIN", "name": "Oculus Titan", "strength": 14, "type": "melee", "rarity": "rare"},
	{"id": "primordial_ooze", "category": "SWAMP", "name": "Primordial Ooze", "strength": 12, "type": "melee", "element": "poison", "rarity": "rare"},
	{"id": "grave_jackal", "category": "CRYPT", "name": "Grave Jackal", "strength": 11, "type": "melee", "element": "frost", "rarity": "rare"},
	{"id": "shade_stalker", "category": "ABYSS", "name": "Shade Stalker", "strength": 9, "type": "melee", "rarity": "uncommon"},
	{"id": "graveforged", "category": "CRYPT", "name": "Graveforged", "strength": 16, "type": "melee", "element": "lightning", "rarity": "epic"},
	{"id": "glimmerfae", "category": "FOREST", "name": "Glimmerfae", "strength": 10, "type": "ranged", "element": "frost", "rarity": "uncommon"},
	{"id": "sunwing_gryphon", "category": "MOUNTAIN", "name": "Sunwing Gryphon", "strength": 13, "type": "melee", "element": "fire", "rarity": "rare"},
	{"id": "dawnwing_seraph", "category": "TEMPLE", "name": "Dawnwing Seraph", "strength": 15, "type": "ranged", "element": "lightning", "rarity": "epic"},
	{"id": "piper_satyr", "category": "FOREST", "name": "Piper Satyr", "strength": 9, "type": "ranged", "element": "poison", "rarity": "uncommon"},
	{"id": "thunderhead", "category": "WASTELAND", "name": "Thunderhead", "strength": 12, "type": "ranged", "element": "lightning", "rarity": "rare"},
	# International mythology batch (checked vs BDe roster): myths from
	# Assyria, India, Egypt, Japan, Australia, China, Slavia, Mesopotamia,
	# Africa — plus the user's signature card: a nightmare djinn of the
	# crypt, legendary BARROW, designed to be insanely scary.
	{"id": "crypt_djinn", "category": "CRYPT", "name": "Crypt Djinn", "strength": 17, "type": "ranged", "element": "poison", "rarity": "legendary"},
	{"id": "pazuzu", "category": "ABYSS", "name": "Pazuzu", "strength": 15, "type": "ranged", "element": "lightning", "rarity": "epic"},
	{"id": "rakshasa", "category": "TEMPLE", "name": "Rakshasa", "strength": 16, "type": "melee", "element": "fire", "rarity": "epic"},
	{"id": "ammit", "category": "CRYPT", "name": "Ammit", "strength": 14, "type": "melee", "element": "poison", "rarity": "rare"},
	{"id": "bunyip", "category": "ISLAND", "name": "Bunyip", "strength": 13, "type": "melee", "element": "frost", "rarity": "rare"},
	{"id": "taotie", "category": "TEMPLE", "name": "Taotie", "strength": 12, "type": "melee", "rarity": "rare"},
	{"id": "kikimora", "category": "SWAMP", "name": "Kikimora", "strength": 10, "type": "ranged", "element": "poison", "rarity": "uncommon"},
	{"id": "lamassu", "category": "CITY", "name": "Lamassu", "strength": 13, "type": "melee", "element": "lightning", "rarity": "rare"},
	{"id": "popobawa", "category": "ABYSS", "name": "Popobawa", "strength": 12, "type": "ranged", "element": "poison", "rarity": "rare"},
	# Balance batch: user-requested dragons + legendary monkey + Japanese
	# head-with-two-arms horror, weighted to the light categories.
	{"id": "crimson_dragon", "category": "WASTELAND", "name": "Crimson Dragon", "strength": 18, "type": "melee", "element": "fire", "rarity": "legendary"},
	{"id": "celestial_loong", "category": "ISLAND", "name": "Celestial Loong", "strength": 18, "type": "melee", "element": "lightning", "rarity": "legendary"},
	{"id": "monkey_king", "category": "MOUNTAIN", "name": "Monkey King", "strength": 18, "type": "melee", "element": "lightning", "rarity": "legendary"},
	{"id": "yurei", "category": "ABYSS", "name": "Yurei", "strength": 13, "type": "ranged", "element": "frost", "rarity": "epic"},
	{"id": "leviathan", "category": "ISLAND", "name": "Leviathan", "strength": 14, "type": "melee", "element": "frost", "rarity": "rare"},
	{"id": "trench_stalker", "category": "ISLAND", "name": "Trench Stalker", "strength": 10, "type": "melee", "element": "poison", "rarity": "uncommon"},
	{"id": "gargoyle", "category": "CITY", "name": "Gargoyle", "strength": 10, "type": "melee", "rarity": "uncommon"},
	{"id": "springheeled", "category": "CITY", "name": "Springheeled", "strength": 12, "type": "ranged", "element": "lightning", "rarity": "rare"},
	{"id": "drowned_prophet", "category": "ABYSS", "name": "Drowned Prophet", "strength": 14, "type": "ranged", "element": "poison", "rarity": "rare"},
	{"id": "dune_wight", "category": "DESERT", "name": "Dune Wight", "strength": 11, "type": "melee", "element": "fire", "rarity": "uncommon"},
	# Human portraits batch: varied human looks (masked archers, samurai,
	# kung fu, masked warriors) + the four Shaolin brothers — same look
	# (bald, forehead ordination dots, no beards), one element each.
	{"id": "ember_shaolin", "category": "TEMPLE", "family": "shaolin", "name": "Ember Shaolin", "strength": 13, "type": "melee", "element": "fire", "rarity": "rare"},
	{"id": "frost_shaolin", "category": "TEMPLE", "family": "shaolin", "name": "Frost Shaolin", "strength": 13, "type": "melee", "element": "frost", "rarity": "rare"},
	{"id": "venom_shaolin", "category": "TEMPLE", "family": "shaolin", "name": "Venom Shaolin", "strength": 13, "type": "melee", "element": "poison", "rarity": "rare"},
	{"id": "storm_shaolin", "category": "TEMPLE", "family": "shaolin", "name": "Storm Shaolin", "strength": 13, "type": "melee", "element": "lightning", "rarity": "rare"},
	{"id": "veiled_fist", "category": "CITY", "name": "Veiled Fist", "strength": 11, "type": "melee", "rarity": "uncommon"},
	{"id": "night_arrow", "category": "WASTELAND", "name": "Night Arrow", "strength": 10, "type": "ranged", "rarity": "uncommon"},
	{"id": "noh_mask", "category": "CITY", "name": "Noh Mask", "strength": 12, "type": "melee", "rarity": "rare"},
	{"id": "veiled_lance", "category": "SWAMP", "name": "Veiled Lance", "strength": 12, "type": "melee", "rarity": "rare"},
	{"id": "crown_bannerman", "category": "CITY", "name": "Crown Bannerman", "strength": 10, "type": "melee", "rarity": "uncommon"},
	{"id": "crossbow_captain", "category": "WASTELAND", "name": "Crossbow Captain", "strength": 11, "type": "ranged", "rarity": "rare"},
	# User-requested characters (phase 1).
	{"id": "yellow_mustache", "category": "MOUNTAIN", "name": "Yellow Mustache", "strength": 14, "type": "melee", "rarity": "rare"},
	{"id": "sightless_sage", "category": "TEMPLE", "name": "Sightless Sage", "strength": 15, "type": "ranged", "element": "lightning", "rarity": "epic"},
	{"id": "salt_reaver", "category": "ISLAND", "name": "Salt Reaver", "strength": 11, "type": "melee", "rarity": "uncommon"},
	{"id": "mirage_blade", "category": "DESERT", "name": "Mirage Blade", "strength": 12, "type": "melee", "element": "fire", "rarity": "rare"},
	# Phase 2: one unit for each least-populated category.
	{"id": "coral_revenant", "category": "ISLAND", "name": "Coral Revenant", "strength": 10, "type": "melee", "element": "frost", "rarity": "uncommon"},
	{"id": "umbral_devourer", "category": "ABYSS", "name": "Umbral Devourer", "strength": 13, "type": "melee", "element": "poison", "rarity": "rare"},
	{"id": "fen_knight", "category": "SWAMP", "name": "Fen Knight", "strength": 10, "type": "melee", "element": "poison", "rarity": "uncommon"},
	{"id": "dune_bandit", "category": "DESERT", "name": "Dune Bandit", "strength": 10, "type": "melee", "rarity": "uncommon"},
	# Balance batch: two each to DEEP/DUNE/FEN/REEF, one to BADLANDS.
	{"id": "hadal_eel", "category": "ABYSS", "name": "Hadal Eel", "strength": 12, "type": "melee", "element": "frost", "rarity": "rare"},
	{"id": "drowned_colossus", "category": "ABYSS", "name": "Drowned Colossus", "strength": 16, "type": "melee", "element": "poison", "rarity": "epic"},
	{"id": "carrion_baron", "category": "DESERT", "name": "Carrion Baron", "strength": 10, "type": "melee", "rarity": "uncommon"},
	{"id": "fossil_knight", "category": "DESERT", "name": "Fossil Knight", "strength": 12, "type": "melee", "element": "fire", "rarity": "rare"},
	{"id": "bog_body", "category": "SWAMP", "name": "Bog Body", "strength": 9, "type": "melee", "element": "poison", "rarity": "uncommon"},
	{"id": "leech_mother", "category": "SWAMP", "name": "Leech Mother", "strength": 11, "type": "melee", "element": "poison", "rarity": "rare"},
	{"id": "moray_titan", "category": "ISLAND", "name": "Moray Titan", "strength": 13, "type": "melee", "element": "frost", "rarity": "rare"},
	{"id": "hull_horror", "category": "ISLAND", "name": "Hull Horror", "strength": 15, "type": "melee", "rarity": "epic"},
	{"id": "sulfur_fiend", "category": "WASTELAND", "name": "Sulfur Fiend", "strength": 11, "type": "melee", "element": "fire", "rarity": "uncommon"},
	{"id": "pumpkin_brute", "category": "CITY", "name": "Pumpkin Brute", "strength": 11, "type": "melee", "element": "poison", "rarity": "uncommon"},
	{"id": "storm_ram", "category": "MOUNTAIN", "name": "Storm Ram", "strength": 13, "type": "melee", "element": "lightning", "rarity": "rare"},
	{"id": "frost_mammoth", "category": "MOUNTAIN", "name": "Frost Mammoth", "strength": 14, "type": "melee", "element": "frost", "rarity": "rare"},
	{"id": "ember_stag", "category": "FOREST", "name": "Ember Stag", "strength": 12, "type": "melee", "element": "fire", "rarity": "rare"},
	{"id": "crystal_archon", "category": "TEMPLE", "name": "Crystal Archon", "strength": 15, "type": "ranged", "element": "lightning", "rarity": "epic"},
	# Elemental families (user rule): the same card archetype wearing a
	# different element theme — each variant carries its element's skill.
	{"id": "ember_scout", "category": "WASTELAND", "name": "Ember Scout", "strength": 9, "type": "ranged", "element": "fire", "rarity": "uncommon", "family": "scout"},
	{"id": "frost_archer", "category": "FOREST", "name": "Frost Archer", "strength": 9, "type": "ranged", "element": "frost", "rarity": "uncommon", "family": "archer"},
	{"id": "storm_slinger", "category": "DESERT", "name": "Storm Slinger", "strength": 10, "type": "ranged", "element": "lightning", "rarity": "rare", "family": "slinger"},
	{"id": "grave_lancer", "category": "CRYPT", "name": "Grave Lancer", "strength": 12, "type": "melee", "element": "poison", "rarity": "rare", "family": "lancer"},
	# Full element spread per family: every archetype ships in all four
	# themes (fire / frost / lightning / poison), each carrying its
	# element's skill. Rarity scales the spectacle.
	{"id": "storm_archer", "category": "FOREST", "name": "Storm Archer", "strength": 9, "type": "ranged", "element": "lightning", "rarity": "rare", "family": "archer"},
	{"id": "venom_archer", "category": "FOREST", "name": "Venom Archer", "strength": 9, "type": "ranged", "element": "poison", "rarity": "rare", "family": "archer"},
	{"id": "storm_scout", "category": "WASTELAND", "name": "Storm Scout", "strength": 10, "type": "ranged", "element": "lightning", "rarity": "rare", "family": "scout"},
	{"id": "venom_scout", "category": "WASTELAND", "name": "Venom Scout", "strength": 10, "type": "ranged", "element": "poison", "rarity": "rare", "family": "scout"},
	{"id": "cinder_slinger", "category": "DESERT", "name": "Cinder Slinger", "strength": 9, "type": "ranged", "element": "fire", "rarity": "uncommon", "family": "slinger"},
	{"id": "frost_slinger", "category": "DESERT", "name": "Frost Slinger", "strength": 9, "type": "ranged", "element": "frost", "rarity": "uncommon", "family": "slinger"},
	{"id": "ember_lancer", "category": "CRYPT", "name": "Ember Lancer", "strength": 12, "type": "melee", "element": "fire", "rarity": "uncommon", "family": "lancer"},
	{"id": "storm_lancer", "category": "CRYPT", "name": "Storm Lancer", "strength": 13, "type": "melee", "element": "lightning", "rarity": "rare", "family": "lancer"},
	{"id": "ash_hyena", "category": "WASTELAND", "name": "Ash Hyena", "strength": 10, "type": "melee", "rarity": "uncommon"},
	{"id": "plague_beak", "category": "CITY", "name": "Plague Beak", "strength": 8, "type": "melee", "element": "poison", "rarity": "common"},
	{"id": "totem_warden", "category": "ISLAND", "name": "Totem Warden", "strength": 12, "type": "melee", "element": "lightning", "rarity": "rare"},
	{"id": "sand_vulture", "category": "DESERT", "name": "Sand Vulture", "strength": 10, "type": "ranged", "element": "poison", "rarity": "uncommon"},
	{"id": "spore_hag", "category": "FOREST", "name": "Spore Hag", "strength": 8, "type": "ranged", "element": "poison", "rarity": "common"},
	{"id": "grave_duelist", "category": "CRYPT", "name": "Grave Duelist", "strength": 12, "type": "melee", "element": "fire", "rarity": "rare"},
	{"id": "dock_brawler", "category": "CITY", "name": "Dock Brawler", "strength": 9, "type": "melee", "rarity": "uncommon"},
	{"id": "peak_raider", "category": "MOUNTAIN", "name": "Peak Raider", "strength": 11, "type": "ranged", "element": "lightning", "rarity": "rare"},
]
# Original provisional summon values; disclosed in the UI and GAME_RULES.md.
const SAVE_VERSION := 7
const CARD_RANK_MAX := 5
const CARD_RANK_STRENGTH_GAIN := 1
const CARD_RANK_UPGRADE_BASE_COST := 100
const CARD_SKILL_MAX_LEVEL := 3
const CARD_SKILL_UPGRADE_BASE_COST := 200
const CARD_SKILL_DOT_DAMAGE_PER_LEVEL := 1
const CARD_SKILL_BASE_DOT_DAMAGE := 2
const CARD_SKILL_BASE_DOT_TURNS := 2
const CARD_SKILL_BASE_FROST_TURNS := 1
const CARD_SKILL_BASE_LIGHTNING_TURNS := 2
const CARD_SKILL_BASE_REGEN := 1
const SUMMON_COST_ONE := 100
const SUMMON_COST_TEN := 900
# Pass-10 (C): four sigil banners, each with its own featured tier, its own
# pity counter (pulls since the last featured-or-better hit) and its own
# token price. Pools always contain EVERY tier — the featured tier just
# gets the weight and the guarantee.
const SUMMON_BANNERS := [
	{"id": "verdant", "name": "VERDANT SIGIL", "tint": "78ce9b",
		"featured": "uncommon", "pity": 20, "guarantee": "rare", "cost": 10},
	{"id": "azure", "name": "AZURE SIGIL", "tint": "66c9e8",
		"featured": "rare", "pity": 50, "guarantee": "epic", "cost": 25},
	{"id": "violet", "name": "VIOLET SIGIL", "tint": "c28fea",
		"featured": "epic", "pity": 60, "guarantee": "legendary", "cost": 60},
	{"id": "rainbow", "name": "RAINBOW SIGIL", "tint": "f2c775",
		"featured": "legendary", "pity": 80, "guarantee": "legendary", "cost": 120},
]
const BANNER_RATES := {
	"verdant": {"common": 40, "uncommon": 35, "rare": 18, "epic": 5, "legendary": 2},
	"azure": {"common": 30, "uncommon": 25, "rare": 30, "epic": 11, "legendary": 4},
	"violet": {"common": 20, "uncommon": 20, "rare": 30, "epic": 23, "legendary": 7},
	"rainbow": {"common": 10, "uncommon": 15, "rare": 30, "epic": 30, "legendary": 15},
}
const SUMMON_DUPE_REFUND := 25
const SUMMON_RATES := {"common": 55, "uncommon": 27, "rare": 12, "epic": 4, "legendary": 2}
const RARITY_ORDER := ["common", "uncommon", "rare", "epic", "legendary"]
const SUMMON_HISTORY_LIMIT := 12
const MAX_ARTIFACTS_PER_CARD = 6
const MAX_UPGRADE = 3
const CAMPAIGN_BATTLE_FIRST_CLEAR_BASE := 60
const CAMPAIGN_BATTLE_BIOME_BONUS := 40
const CAMPAIGN_BATTLE_LEVEL_BONUS := 12
const CAMPAIGN_BATTLE_STAR_BONUS := 10
const REPLAY_REWARD = 20

var save_path: String = SAVE_PATH
var selected: Array = []
# Number of uniquely cleared campaign nodes (not a linear unlock index).
var completed: int = 0
var campaign_cleared: Dictionary = {}
var coins: int = 0
var gems: int = 0
var equipment: Dictionary = {}
var upgrades: Dictionary = {}
var owned: Array = []
# Current builds have one progression record per owned card definition; unlike
# rarity stars, campaign survivor stars and Sparring levels, these are card ranks.
var card_ranks: Dictionary = {}
var card_skill_levels: Dictionary = {}
var artifacts_owned: Array = []
var summon_count: int = 0
var summon_history: Array = []
var tokens: int = 20                                  # summon tokens (banner pulls)
var daily_claimed := ""                               # "YYYY-MM-DD" of the last free daily
var weekly_claimed := ""                              # week key of the last weekly bundle
var sparring_unlocked := 1                            # slots open for training
var sparring_slots: Array = []                        # 6 x {"unit": String, "ends_at": float}
var unit_levels := {}                                 # unit_id -> training levels
var faction_levels := {"fire": 0, "frost": 0, "lightning": 0, "poison": 0}
var banner_pity := {"verdant": 0, "azure": 0, "violet": 0, "rainbow": 0}
# Best survivor rating per stable campaign node ID -> 1..3; first-clear bonus pays once.
var stars: Dictionary = {}
# Dungeon progress is highest first-cleared room (wing id -> 0..2).
var dungeon_progress: Dictionary = {}
# Total successful runs ("wing:room" -> count), for the ledger and replay proof.
var dungeon_wins: Dictionary = {}
# Unique themed boss relics are awarded once per wing.
var dungeon_boss_claimed: Dictionary = {}
# Deterministic offline RNG; tests may set the seed. Not a security mechanism.
var rng := RandomNumberGenerator.new()
var last_save_ok := true
var reduced_motion := false
var opening_seen := false                         # first-run cinematic has been completed or skipped
# Do not overwrite a corrupt or newer-format save without explicit recovery.
var save_blocked := false
var load_error := ""

func _init() -> void:
	rng.randomize()
	for i in range(8):
		selected.append(UNITS[i]["id"])
	for unit in UNITS:
		owned.append(unit["id"])
	for artifact in ARTIFACTS:
		if int(artifact.get("price", 0)) <= 0:
			artifacts_owned.append(artifact["id"])

func load_save() -> void:
	save_blocked = false
	load_error = ""
	opening_seen = false
	if not FileAccess.file_exists(save_path):
		return
	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		save_blocked = true
		load_error = "Save could not be read; saving is disabled."
		return
	var parser := JSON.new()
	var parse_error := parser.parse(file.get_as_text())
	file.close()
	var data = parser.data if parse_error == OK else null
	if not data is Dictionary:
		save_blocked = true
		load_error = "Save is invalid; saving is disabled to protect it."
		return
	var version = data.get("version", 0)
	if not (version is int or version is float) or float(version) > float(SAVE_VERSION):
		save_blocked = true
		load_error = "Unsupported save version; saving is disabled."
		return
	equipment.clear()
	upgrades.clear()
	if data.get("selected") is Array:
		var valid: Array = []
		for id in data["selected"]:
			if id is String and unit_by_id(id) != {} and not valid.has(id) and valid.size() < 8:
				valid.append(id)
		selected = valid
	# v3 saves carry none of these fields; _init defaults (starter collection) remain.
	if data.get("owned") is Array:
		var valid_owned: Array = []
		for id in data["owned"]:
			if id is String and not valid_owned.has(id) and not unit_by_id(id).is_empty():
				valid_owned.append(id)
		owned = valid_owned if not valid_owned.is_empty() else _starter_owned()
	else:
		owned = _starter_owned()
	if data.get("artifacts_owned") is Array:
		var valid_relics: Array = []
		for id in data["artifacts_owned"]:
			if id is String and not valid_relics.has(id) and not artifact_by_id(id).is_empty():
				valid_relics.append(id)
		artifacts_owned = valid_relics if not valid_relics.is_empty() else _starter_artifacts()
	else:
		artifacts_owned = _starter_artifacts()
	for id in selected.duplicate():
		if not owned.has(id):
			selected.erase(id)
	card_ranks = {}
	if data.get("card_ranks") is Dictionary:
		for id in data["card_ranks"]:
			var value = data["card_ranks"][id]
			if id is String and _card_progression_owned(str(id)) and (value is int or value is float):
				card_ranks[str(id)] = clampi(int(value), 1, CARD_RANK_MAX)
	card_skill_levels = {}
	if data.get("card_skill_levels") is Dictionary:
		for id in data["card_skill_levels"]:
			var value = data["card_skill_levels"][id]
			if id is String and _card_progression_owned(str(id)) and (value is int or value is float) \
					and card_has_innate_skill(str(id)):
				card_skill_levels[str(id)] = clampi(int(value), 0, CARD_SKILL_MAX_LEVEL)
	if data.get("summon_count") is float or data.get("summon_count") is int:
		summon_count = clampi(int(data["summon_count"]), 0, 999999999)
	stars = {}
	if data.get("stars") is Dictionary:
		for key in data["stars"]:
			var value = data["stars"][key]
			if not (key is String or key is int) or not (value is int or value is float) \
					or int(value) < 1 or int(value) > 3:
				continue
			var stable_id := str(key) if campaign_stage_index(str(key)) >= 0 else ""
			if stable_id == "" and str(key).is_valid_int():
				var legacy_index := int(str(key))
				if legacy_index >= 0 and legacy_index < LEGACY_CAMPAIGN_STAGE_IDS.size():
					stable_id = str(LEGACY_CAMPAIGN_STAGE_IDS[legacy_index])
			if stable_id != "":
				stars[stable_id] = maxi(int(stars.get(stable_id, 0)), int(value))
	dungeon_progress = {}
	if data.get("dungeon_progress") is Dictionary:
		for id in data["dungeon_progress"]:
			var value = data["dungeon_progress"][id]
			if (value is int or value is float) and not _dungeon_by_id(str(id)).is_empty():
				var cleared := int(value)
				if cleared >= 0 and cleared < DUNGEON_ROOMS.size():
					dungeon_progress[str(id)] = cleared
	dungeon_wins = {}
	if data.get("dungeon_wins") is Dictionary:
		for key in data["dungeon_wins"]:
			var value = data["dungeon_wins"][key]
			if not (key is String) or not (value is int or value is float):
				continue
			var parts: PackedStringArray = str(key).split(":")
			if parts.size() == 2 and not _dungeon_by_id(parts[0]).is_empty() and parts[1].is_valid_int():
				var room_index := int(parts[1])
				if room_index >= 0 and room_index < DUNGEON_ROOMS.size() and int(value) >= 0:
					dungeon_wins[str(key)] = clampi(int(value), 0, 999999999)
	dungeon_boss_claimed = {}
	if data.get("dungeon_boss_claimed") is Dictionary:
		for id in data["dungeon_boss_claimed"]:
			if data["dungeon_boss_claimed"][id] is bool and not _dungeon_by_id(str(id)).is_empty():
				dungeon_boss_claimed[str(id)] = data["dungeon_boss_claimed"][id]
	if data.get("summon_history") is Array:
		summon_history = []
		for entry in data["summon_history"]:
			if entry is Dictionary and entry.get("results") is Array and summon_history.size() < SUMMON_HISTORY_LIMIT:
				summon_history.append(entry)
	if data.get("tokens") is float or data.get("tokens") is int:
		tokens = clampi(int(data["tokens"]), 0, 999999999)
	if data.get("banner_pity") is Dictionary:
		for key in banner_pity.keys():
			if data["banner_pity"].get(key) is float or data["banner_pity"].get(key) is int:
				banner_pity[key] = clampi(int(data["banner_pity"][key]), 0, 999999)
	if data.get("daily_claimed") is String:
		daily_claimed = str(data["daily_claimed"])
	if data.get("weekly_claimed") is String:
		weekly_claimed = str(data["weekly_claimed"])
	if data.get("sparring_unlocked") is float or data.get("sparring_unlocked") is int:
		sparring_unlocked = clampi(int(data["sparring_unlocked"]), 1, SPARRING_SLOT_COSTS.size())
	if data.get("sparring_slots") is Array:
		sparring_slots = []
		for slot in data["sparring_slots"]:
			if slot is Dictionary:
				sparring_slots.append({"unit": str(slot.get("unit", "")), "ends_at": float(slot.get("ends_at", 0.0))})
	if data.get("unit_levels") is Dictionary:
		unit_levels = {}
		for key in data["unit_levels"]:
			if data["unit_levels"][key] is float or data["unit_levels"][key] is int:
				unit_levels[str(key)] = clampi(int(data["unit_levels"][key]), 0, 9999)
	if data.get("faction_levels") is Dictionary:
		for key in FACTIONS:
			var value = data["faction_levels"].get(key, 0)
			if value is float or value is int:
				faction_levels[key] = clampi(int(value), 0, FACTION_MAX_LEVEL)
	if data.get("completed") is float or data.get("completed") is int:
		completed = clampi(int(data["completed"]), 0, LEGACY_CAMPAIGN_STAGE_IDS.size())
	campaign_cleared = {}
	if data.get("campaign_cleared") is Dictionary:
		for node_id in data["campaign_cleared"]:
			if data["campaign_cleared"][node_id] is bool and data["campaign_cleared"][node_id]:
				if campaign_stage_index(str(node_id)) >= 0:
					campaign_cleared[str(node_id)] = true
	# Version-3/4 saves held only a linear count; map it to the original stable
	# node sequence instead of the expanded 100-node ordering.
	if campaign_cleared.is_empty() and completed > 0:
		for index in range(mini(completed, LEGACY_CAMPAIGN_STAGE_IDS.size())):
			campaign_cleared[str(LEGACY_CAMPAIGN_STAGE_IDS[index])] = true
	completed = campaign_cleared.size()
	if data.get("reduced_motion") is bool:
		reduced_motion = data["reduced_motion"]
	if data.get("opening_seen") is bool:
		opening_seen = data["opening_seen"]
	if data.get("coins") is float or data.get("coins") is int:
		coins = clampi(int(data["coins"]), 0, 999999999)
	if data.get("gems") is float or data.get("gems") is int:
		gems = clampi(int(data["gems"]), 0, 999999999)
	if data.get("equipment") is Dictionary:
		for artifact in ARTIFACTS:
			var id: String = artifact["id"]
			var owner = data["equipment"].get(id, "")
			if artifacts_owned.has(id) and owner is String and not card_by_id(owner).is_empty() and equipped_count(owner) < MAX_ARTIFACTS_PER_CARD:
				equipment[id] = owner
	if data.get("upgrades") is Dictionary:
		for artifact in ARTIFACTS:
			var id: String = artifact["id"]
			var level = data["upgrades"].get(id, 0)
			if level is int or level is float:
				upgrades[id] = clampi(int(level), 0, MAX_UPGRADE)

func save() -> bool:
	if save_blocked:
		last_save_ok = false
		return false
	# A same-directory temporary file keeps the previous save intact until rename.
	# This is not a guarantee against power loss or concurrent writers.
	var temp_path := save_path + ".tmp"
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		last_save_ok = false
		return false
	file.store_string(JSON.stringify({
		"version": SAVE_VERSION,
		"reduced_motion": reduced_motion,
		"opening_seen": opening_seen,
		"selected": selected,
		"completed": completed,
		"campaign_cleared": campaign_cleared,
		"coins": coins,
		"gems": gems,
		"tokens": tokens,
		"equipment": equipment,
		"upgrades": upgrades,
		"owned": owned,
		"card_ranks": card_ranks,
		"card_skill_levels": card_skill_levels,
		"artifacts_owned": artifacts_owned,
		"summon_count": summon_count,
		"summon_history": summon_history,
		"banner_pity": banner_pity,
		"daily_claimed": daily_claimed,
		"weekly_claimed": weekly_claimed,
		"sparring_unlocked": sparring_unlocked,
		"sparring_slots": sparring_slots,
		"unit_levels": unit_levels,
		"faction_levels": faction_levels,
		"stars": stars,
		"dungeon_progress": dungeon_progress,
		"dungeon_wins": dungeon_wins,
		"dungeon_boss_claimed": dungeon_boss_claimed,
	}))
	file.flush()
	var write_ok := file.get_error() == OK
	file.close()
	if not write_ok:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp_path))
		last_save_ok = false
		return false
	var error := _replace_save_file(temp_path, save_path)
	if error != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp_path))
		last_save_ok = false
		return false
	last_save_ok = true
	return true

# Kept separate so failure handling can be tested without corrupting a real save.
func _replace_save_file(from_path: String, to_path: String) -> Error:
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(from_path), ProjectSettings.globalize_path(to_path))

func unit_by_id(id: String) -> Dictionary:
	for unit in UNITS:
		if unit["id"] == id:
			return _with_training_level(unit)
	for unit in SUMMON_UNITS:
		if unit["id"] == id:
			return _with_training_level(unit)
	return {}


func _with_training_level(unit: Dictionary) -> Dictionary:
	# Training levels (Sparring Pit) add LEVEL_UP_GAIN Strength each; an
	# untrained unit is returned untouched so existing balances hold.
	var level := int(unit_levels.get(str(unit["id"]), 0))
	if level <= 0:
		return unit
	var trained := unit.duplicate(true)
	trained["strength"] = int(unit["strength"]) + LEVEL_UP_GAIN * level
	return trained

func all_units() -> Array:
	return UNITS + SUMMON_UNITS

func _starter_owned() -> Array:
	var starters: Array = []
	for unit in UNITS:
		starters.append(unit["id"])
	return starters

func _starter_artifacts() -> Array:
	var starters: Array = []
	for artifact in ARTIFACTS:
		if int(artifact.get("price", 0)) <= 0:
			starters.append(artifact["id"])
	return starters

func toggle_unit(id: String) -> bool:
	last_save_ok = true
	if unit_by_id(id).is_empty() or not owned.has(id):
		return false
	var previous := selected.duplicate()
	if selected.has(id):
		selected.erase(id)
	elif selected.size() < 8:
		selected.append(id)
	else:
		return false
	if not save():
		selected = previous
		return false
	return true

func move_unit(id: String, direction: int) -> bool:
	last_save_ok = true
	var index := selected.find(id)
	var next := index + direction
	if index < 0 or direction not in [-1, 1] or next < 0 or next >= selected.size():
		return false
	selected[index] = selected[next]
	selected[next] = id
	if not save():
		selected[next] = selected[index]
		selected[index] = id
		return false
	return true

func set_reduced_motion(value: bool) -> bool:
	var previous := reduced_motion
	reduced_motion = value
	if not save():
		reduced_motion = previous
		return false
	return true

func mark_opening_seen() -> bool:
	if opening_seen:
		return true
	var previous := opening_seen
	opening_seen = true
	if not save():
		opening_seen = previous
		return false
	return true

func deck_ready() -> bool:
	return selected.size() == 8

# --- Summon transaction layer -------------------------------------------------
# Commit happens before any reveal: the UI only ever animates a saved receipt.

func summon_price(count: int) -> int:
	return SUMMON_COST_ONE if count == 1 else SUMMON_COST_TEN

func summon(count: int) -> Dictionary:
	if save_blocked:
		return {"ok": false, "error": "Saving is disabled; summons are unavailable."}
	if count not in [1, 10]:
		return {"ok": false, "error": "Only single or ten summons are available."}
	if not _pool_valid():
		return {"ok": false, "error": "The summon pool is invalid; summons are unavailable."}
	var price := summon_price(count)
	if coins < price:
		return {"ok": false, "error": "Not enough coins."}
	var ids := _roll_batch(count)
	return _commit_batch(count, price, ids)

func _pool_valid() -> bool:
	var total := 0
	for rarity in RARITY_ORDER:
		var weight := int(SUMMON_RATES.get(rarity, 0))
		if weight <= 0:
			return false
		total += weight
		if _pool_for_rarity(rarity).is_empty():
			return false
	return total > 0

func _pool_for_rarity(rarity: String) -> Array:
	var pool: Array = []
	for unit in all_units():
		if str(unit.get("rarity", "common")) == rarity:
			pool.append(unit["id"])
	return pool

func _roll_batch(count: int) -> Array:
	var ids: Array = []
	for i in range(count):
		ids.append(_pick_unit(_roll_rarity()))
	# Explicit per-batch guarantee: a ten-pull always contains a rare or better.
	if count == 10 and not _ids_have_rare_plus(ids):
		ids[9] = _pick_unit(_roll_rare_plus())
	return ids

func _roll_rarity() -> String:
	var total := 0
	for rarity in RARITY_ORDER:
		total += int(SUMMON_RATES[rarity])
	var roll := rng.randi_range(1, total)
	for rarity in RARITY_ORDER:
		roll -= int(SUMMON_RATES[rarity])
		if roll <= 0:
			return rarity
	return "common"

func _roll_rare_plus() -> String:
	var rarities := ["rare", "epic", "legendary"]
	var total := 0
	for rarity in rarities:
		total += int(SUMMON_RATES[rarity])
	var roll := rng.randi_range(1, total)
	for rarity in rarities:
		roll -= int(SUMMON_RATES[rarity])
		if roll <= 0:
			return rarity
	return "rare"

func _pick_unit(rarity: String) -> String:
	var pool := _pool_for_rarity(rarity)
	if pool.is_empty():
		return ""
	return str(pool[rng.randi_range(0, pool.size() - 1)])

func _ids_have_rare_plus(ids: Array) -> bool:
	var rare_rank := RARITY_ORDER.find("rare")
	for id in ids:
		if RARITY_ORDER.find(str(unit_by_id(id).get("rarity", "common"))) >= rare_rank:
			return true
	return false

func banner_by_id(banner_id: String) -> Dictionary:
	for banner in SUMMON_BANNERS:
		if str(banner["id"]) == banner_id:
			return banner
	return {}


# --- Sigil banners (pass-10 C) ----------------------------------------------

func summon_on_banner(banner_id: String, count: int) -> Dictionary:
	# A banner pull pays in TOKENS and rolls that banner's own weights with
	# its own pity counter. Pity: pulling the featured tier OR better resets
	# the counter to 0; reaching the cap guarantees the banner's guarantee
	# tier and resets.
	if save_blocked:
		return {"ok": false, "error": "Saving is disabled; summons are unavailable."}
	var banner := banner_by_id(banner_id)
	if banner.is_empty():
		return {"ok": false, "error": "Unknown summon banner."}
	if count not in [1, 10]:
		return {"ok": false, "error": "Only single or ten pulls are available."}
	if not _pool_valid():
		return {"ok": false, "error": "The summon pool is invalid; summons are unavailable."}
	var price := int(banner["cost"]) * count
	if tokens < price:
		return {"ok": false, "error": "Not enough summon tokens."}
	var ids := _roll_banner_batch(banner, count)
	return _commit_banner_batch(banner, count, price, ids)


func _roll_banner_batch(banner: Dictionary, count: int) -> Array:
	var bid := str(banner["id"])
	var rates: Dictionary = BANNER_RATES[bid]
	var featured_rank := RARITY_ORDER.find(str(banner["featured"]))
	var pity_cap := int(banner["pity"])
	var ids: Array = []
	for _i in range(count):
		var pity_now := int(banner_pity.get(bid, 0))
		var rarity := ""
		if pity_now + 1 >= pity_cap:
			# The counter is full: the guarantee drops, then it restarts.
			rarity = str(banner["guarantee"])
			banner_pity[bid] = 0
		else:
			rarity = _roll_with_rates(rates)
			if RARITY_ORDER.find(rarity) >= featured_rank:
				# Featured or better (an early epic on the azure banner, for
				# example) resets the counter to zero.
				banner_pity[bid] = 0
			else:
				banner_pity[bid] = pity_now + 1
		ids.append(_pick_unit(rarity))
	return ids


func _roll_with_rates(rates: Dictionary) -> String:
	var total := 0
	for rarity in RARITY_ORDER:
		total += int(rates.get(rarity, 0))
	if total <= 0:
		return "common"
	var roll := rng.randi_range(1, total)
	for rarity in RARITY_ORDER:
		roll -= int(rates.get(rarity, 0))
		if roll <= 0:
			return rarity
	return "common"


func _commit_banner_batch(banner: Dictionary, count: int, price: int, ids: Array) -> Dictionary:
	for id in ids:
		if unit_by_id(id).is_empty():
			return {"ok": false, "error": "The summon pool references an unknown unit."}
	var snapshot := _snapshot_progress()
	var refunds := 0
	var entries: Array = []
	for id in ids:
		var unit := unit_by_id(id)
		var dupe: bool = owned.has(id)
		if dupe:
			refunds += SUMMON_DUPE_REFUND
		else:
			owned.append(id)
		entries.append({"id": id, "rarity": str(unit.get("rarity", "common")), "dupe": dupe})
	tokens -= price
	coins += refunds
	summon_count += count
	var receipt := {"seq": summon_count, "count": count, "price": price, "refunds": refunds,
			"banner": str(banner["id"]), "pity": int(banner_pity.get(str(banner["id"]), 0)),
			"results": entries}
	summon_history.push_front(receipt)
	while summon_history.size() > SUMMON_HISTORY_LIMIT:
		summon_history.pop_back()
	if not save():
		_restore_progress(snapshot)
		return {"ok": false, "error": "Could not save; the pull was cancelled and tokens returned."}
	return {"ok": true, "receipt": receipt}


func _snapshot_progress() -> Dictionary:
	return {
		"coins": coins, "gems": gems,
		"owned": owned.duplicate(), "artifacts": artifacts_owned.duplicate(),
		"card_ranks": card_ranks.duplicate(true), "card_skill_levels": card_skill_levels.duplicate(true),
		"summon_count": summon_count, "history": summon_history.duplicate(true),
		"equipment": equipment.duplicate(), "upgrades": upgrades.duplicate(),
		"selected": selected.duplicate(), "completed": completed,
		"campaign_cleared": campaign_cleared.duplicate(), "stars": stars.duplicate(),
		"tokens": tokens, "banner_pity": banner_pity.duplicate(),
		"daily": daily_claimed, "weekly": weekly_claimed,
		"sparring_unlocked": sparring_unlocked, "sparring_slots": sparring_slots.duplicate(true),
		"unit_levels": unit_levels.duplicate(), "faction_levels": faction_levels.duplicate(),
		"dungeon_progress": dungeon_progress.duplicate(), "dungeon_wins": dungeon_wins.duplicate(),
		"dungeon_boss_claimed": dungeon_boss_claimed.duplicate(),
		"opening_seen": opening_seen,
	}

func _restore_progress(snapshot: Dictionary) -> void:
	coins = snapshot["coins"]
	gems = snapshot["gems"]
	owned = snapshot["owned"]
	artifacts_owned = snapshot["artifacts"]
	card_ranks = snapshot["card_ranks"]
	card_skill_levels = snapshot["card_skill_levels"]
	summon_count = snapshot["summon_count"]
	summon_history = snapshot["history"]
	equipment = snapshot["equipment"]
	upgrades = snapshot["upgrades"]
	selected = snapshot["selected"]
	completed = snapshot["completed"]
	campaign_cleared = snapshot["campaign_cleared"]
	stars = snapshot["stars"]
	tokens = snapshot["tokens"]
	banner_pity = snapshot["banner_pity"]
	daily_claimed = snapshot["daily"]
	weekly_claimed = snapshot["weekly"]
	sparring_unlocked = int(snapshot["sparring_unlocked"])
	sparring_slots = snapshot["sparring_slots"]
	unit_levels = snapshot["unit_levels"]
	faction_levels = snapshot["faction_levels"]
	dungeon_progress = snapshot["dungeon_progress"]
	dungeon_wins = snapshot["dungeon_wins"]
	dungeon_boss_claimed = snapshot["dungeon_boss_claimed"]
	opening_seen = bool(snapshot.get("opening_seen", opening_seen))

func _commit_batch(count: int, price: int, ids: Array) -> Dictionary:
	for id in ids:
		if unit_by_id(id).is_empty():
			return {"ok": false, "error": "The summon pool references an unknown unit."}
	var snapshot := _snapshot_progress()
	var refunds := 0
	var entries: Array = []
	for id in ids:
		var unit := unit_by_id(id)
		var dupe: bool = owned.has(id)
		if dupe:
			refunds += SUMMON_DUPE_REFUND
		else:
			owned.append(id)
		entries.append({"id": id, "rarity": str(unit.get("rarity", "common")), "dupe": dupe})
	coins = coins - price + refunds
	summon_count += count
	var receipt := {"seq": summon_count, "count": count, "price": price, "refunds": refunds, "results": entries}
	summon_history.push_front(receipt)
	while summon_history.size() > SUMMON_HISTORY_LIMIT:
		summon_history.pop_back()
	if not save():
		_restore_progress(snapshot)
		return {"ok": false, "error": "Could not save; the summon was cancelled and coins returned."}
	return {"ok": true, "receipt": receipt}

# --- Market transaction -------------------------------------------------------

func purchase_artifact(id: String) -> Dictionary:
	if save_blocked:
		return {"ok": false, "error": "Saving is disabled; purchases are unavailable."}
	var item := artifact_by_id(id)
	if item.is_empty() or int(item.get("price", 0)) <= 0:
		return {"ok": false, "error": "This relic is not sold in the market."}
	if artifacts_owned.has(id):
		return {"ok": false, "error": "You already own this relic."}
	var price := int(item["price"])
	if coins < price:
		return {"ok": false, "error": "Not enough coins."}
	var snapshot := _snapshot_progress()
	coins -= price
	artifacts_owned.append(id)
	if not save():
		_restore_progress(snapshot)
		return {"ok": false, "error": "Could not save; the purchase was cancelled."}
	return {"ok": true, "item": item}

func card_by_id(id: String) -> Dictionary:
	if id == HERO["id"]:
		return HERO
	return unit_by_id(id)

func equipment_fx(card_id: String) -> Dictionary:
	# Summed battle effects from every artifact equipped to this card.
	# BDe-style relic abilities: shield, crit, protect, thorns, evade,
	# lifesteal, regen. Pools grow +2 per upgrade level, percentages +1.
	var fx := {}
	for artifact in ARTIFACTS:
		var id: String = artifact["id"]
		if equipment.get(id, "") != card_id:
			continue
		var piece: Dictionary = artifact.get("fx", {})
		if piece.is_empty():
			continue
		var level := int(upgrades.get(id, 0))
		for key in piece:
			var value := int(piece[key])
			if key in ["shield", "thorns", "regen"]:
				value += 2 * level
			else:
				value += level
			fx[key] = int(fx.get(key, 0)) + value
	# Set abilities (BDe Set_* badges): 2+ pieces of one set on this card
	# grant the set's ability on top of the STR% combine bonus.
	var sets_worn := {}
	for artifact in ARTIFACTS:
		var aid: String = artifact["id"]
		if equipment.get(aid, "") != card_id:
			continue
		var set_name := str(artifact.get("set", ""))
		if set_name == "":
			continue
		sets_worn[set_name] = int(sets_worn.get(set_name, 0)) + 1
	for set_name in sets_worn:
		var pieces: int = int(sets_worn[set_name])
		if pieces < 2:
			continue
		var ability: Dictionary = SET_ABILITIES.get(set_name, {})
		if ability.is_empty():
			continue
		if ability.has("element"):
			var elements: Array = fx.get("strike_elements", [])
			var element := str(ability["element"])
			if not elements.has(element):
				elements.append(element)
			fx["strike_elements"] = elements
		for key in ["shield", "protect", "lifesteal", "savage", "thorns", "chain",
				"reaper", "regen", "resurrect", "trample", "summon"]:
			if ability.has(key):
				var tiers: Array = ability[key]
				fx[key] = int(fx.get(key, 0)) + int(tiers[mini(pieces, 4) - 2])
		for flag in ["piercing", "stealth", "cleanse", "taunt", "dispel"]:
			if ability.get(flag, false):
				fx[flag] = true
	return fx


func set_ability_label(set_name: String, pieces: int) -> String:
	if pieces < 2:
		return ""
	var ability: Dictionary = SET_ABILITIES.get(set_name, {})
	if ability.is_empty():
		return ""
	if ability.has("element"):
		return "STRIKES CARRY " + str(ability["element"]).to_upper()
	if ability.get("piercing", false):
		return "STRIKES IGNORE PROTECTION"
	if ability.get("stealth", false):
		return "SLIPS THE FIRST STRIKE"
	if ability.get("cleanse", false):
		return "CLEARS BURN AND POISON"
	if ability.get("taunt", false):
		return "ENEMIES MUST ANSWER"
	if ability.get("dispel", false):
		return "STRIKES SHATTER SHIELDS"
	for key in ["shield", "protect", "lifesteal", "savage", "thorns", "chain",
			"reaper", "regen", "resurrect", "trample", "summon"]:
		if ability.has(key):
			var tiers: Array = ability[key]
			var value := int(tiers[mini(pieces, 4) - 2])
			match key:
				"shield":
					return "+%d SHIELD AT START" % value
				"protect":
					return "-%d%% DAMAGE TAKEN" % value
				"lifesteal":
					return "+%d%% LIFESTEAL" % value
				"savage":
					return "+%d%% DAMAGE BELOW HALF" % value
				"thorns":
					return "+%d THORNS" % value
				"chain":
					return "+%d%% CHAIN ARC" % value
				"reaper":
					return "+%d%% VS WEAK FOES" % value
				"regen":
					return "+%d REGEN" % value
				"resurrect":
					return "REVIVES AT %d%% ONCE" % value
				"trample":
					return "+%d%% CRUSH ON KILL" % value
				"summon":
					return "SUMMONS A HOLLOW ALLY (%d)" % value
	return ""


func artifact_effect_label(artifact: Dictionary, level: int = 0) -> String:
	var fx: Dictionary = artifact.get("fx", {})
	if fx.is_empty():
		return ""
	for key in fx:
		var value := int(fx[key])
		if key in ["shield", "thorns", "regen"]:
			value += 2 * level
		else:
			value += level
		match key:
			"shield":
				return "+%d SHIELD" % value
			"crit":
				return "+%d%% CRIT CHANCE" % value
			"protect":
				return "+%d%% PROTECTION" % value
			"thorns":
				return "+%d THORNS" % value
			"evade":
				return "+%d%% EVADE" % value
			"lifesteal":
				return "+%d%% LIFESTEAL" % value
			"regen":
				return "+%d REGEN" % value
	return ""


func artifact_by_id(id: String) -> Dictionary:
	for artifact in ARTIFACTS:
		if artifact["id"] == id:
			return artifact
	return {}

func equipped_count(card_id: String) -> int:
	var count := 0
	for owner in equipment.values():
		if owner == card_id:
			count += 1
	return count

func toggle_artifact(id: String, card_id: String) -> bool:
	last_save_ok = true
	if artifact_by_id(id).is_empty() or card_by_id(card_id).is_empty():
		return false
	if not artifacts_owned.has(id):
		return false
	var previous := equipment.duplicate()
	if equipment.get(id, "") == card_id:
		equipment.erase(id)
	elif equipped_count(card_id) < MAX_ARTIFACTS_PER_CARD:
		equipment[id] = card_id
	else:
		return false
	if not save():
		equipment = previous
		return false
	return true

func upgrade_cost(id: String) -> int:
	if artifact_by_id(id).is_empty() or int(upgrades.get(id, 0)) >= MAX_UPGRADE:
		return -1
	return 25 * (int(upgrades.get(id, 0)) + 1)

func upgrade_artifact(id: String) -> bool:
	last_save_ok = true
	if not artifacts_owned.has(id):
		return false
	var cost := upgrade_cost(id)
	if cost < 0 or coins < cost:
		return false
	var previous_coins := coins
	var previous_upgrades := upgrades.duplicate()
	coins -= cost
	upgrades[id] = int(upgrades.get(id, 0)) + 1
	if not save():
		coins = previous_coins
		upgrades = previous_upgrades
		return false
	return true

# --- Shop and Market (pass-10 D) --------------------------------------------

func _day_key() -> String:
	var d: Dictionary = Time.get_date_dict_from_system()
	return "%04d-%02d-%02d" % [d.year, d.month, d.day]


func _week_key() -> String:
	var d: Dictionary = Time.get_date_dict_from_system()
	var day_of_year := 0
	for m in range(1, d.month):
		day_of_year += [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31][m - 1]
	day_of_year += d.day
	if d.month > 2 and (d.year % 4 == 0 and d.year % 100 != 0 or d.year % 400 == 0):
		day_of_year += 1
	return "%04d-W%02d" % [d.year, (day_of_year - 1) / 7 + 1]


func can_claim_daily() -> bool:
	return daily_claimed != _day_key()


func can_claim_weekly() -> bool:
	return weekly_claimed != _week_key()


func daily_variant() -> Dictionary:
	# The day's bundle rotates through the native OfferRng so every client
	# agrees without a server (pass-10 I).
	var idx := 0
	if ClassDB.class_exists("DeckOfferRng"):
		var epoch := int(Time.get_unix_time_from_system())
		idx = DeckOfferRng.day_variant(DeckOfferRng.day_index(epoch), DAILY_VARIANTS.size())
	return DAILY_VARIANTS[idx]


func claim_daily() -> Dictionary:
	if save_blocked:
		return {"ok": false, "error": "Saving is disabled."}
	if not can_claim_daily():
		return {"ok": false, "error": "Today's offer is already claimed."}
	var grant := daily_variant()
	var snapshot := _snapshot_progress()
	daily_claimed = _day_key()
	tokens += int(grant["tokens"])
	coins += int(grant["coins"])
	if not save():
		_restore_progress(snapshot)
		return {"ok": false, "error": "Could not save; the claim was rolled back."}
	return {"ok": true, "grant": grant}


func claim_weekly() -> Dictionary:
	if save_blocked:
		return {"ok": false, "error": "Saving is disabled."}
	if not can_claim_weekly():
		return {"ok": false, "error": "This week's bundle is already claimed."}
	var price := int(WEEKLY_GRANT["price"])
	if coins < price:
		return {"ok": false, "error": "Not enough coins."}
	var relic := _pick_unowned_relic()
	if relic.is_empty():
		return {"ok": false, "error": "Every relic is already owned."}
	var snapshot := _snapshot_progress()
	coins -= price
	tokens += int(WEEKLY_GRANT["tokens"])
	artifacts_owned.append(relic)
	weekly_claimed = _week_key()
	if not save():
		_restore_progress(snapshot)
		return {"ok": false, "error": "Could not save; the bundle was rolled back."}
	return {"ok": true, "tokens": int(WEEKLY_GRANT["tokens"]), "relic": relic}


func has_unowned_market_relic() -> bool:
	# Eligibility checks are also used while drawing the Shop. Keep this query
	# pure so redraw frequency can never advance the authoritative RNG stream.
	for artifact in ARTIFACTS:
		if int(artifact.get("price", 0)) > 0 and not artifacts_owned.has(str(artifact["id"])):
			return true
	return false


func _pick_unowned_relic() -> String:
	var pool: Array = []
	for artifact in ARTIFACTS:
		if int(artifact.get("price", 0)) > 0 and not artifacts_owned.has(str(artifact["id"])):
			pool.append(str(artifact["id"]))
	if pool.is_empty():
		return ""
	return str(pool[rng.randi_range(0, pool.size() - 1)])


func buy_supply(supply_id: String) -> Dictionary:
	if save_blocked:
		return {"ok": false, "error": "Saving is disabled."}
	var pack := {}
	for candidate in SUPPLY_PACKS:
		if str(candidate["id"]) == supply_id:
			pack = candidate
	if pack.is_empty():
		return {"ok": false, "error": "Unknown supply."}
	var price := int(pack["price"])
	if coins < price:
		return {"ok": false, "error": "Not enough coins."}
	var snapshot := _snapshot_progress()
	coins -= price
	tokens += int(pack["tokens"])
	if not save():
		_restore_progress(snapshot)
		return {"ok": false, "error": "Could not save; the purchase was rolled back."}
	return {"ok": true, "pack": pack}


func buy_token_pack(pack_id: String) -> Dictionary:
	if save_blocked:
		return {"ok": false, "error": "Saving is disabled."}
	var pack := {}
	for candidate in TOKEN_PACKS:
		if str(candidate["id"]) == pack_id:
			pack = candidate
	if pack.is_empty():
		return {"ok": false, "error": "Unknown token pack."}
	var price := int(pack["price"])
	if coins < price:
		return {"ok": false, "error": "Not enough coins."}
	var snapshot := _snapshot_progress()
	coins -= price
	tokens += int(pack["tokens"])
	if not save():
		_restore_progress(snapshot)
		return {"ok": false, "error": "Could not save; the purchase was rolled back."}
	return {"ok": true, "pack": pack}


# --- Sparring Pit (pass-10 F) ----------------------------------------------

func _ensure_sparring() -> void:
	while sparring_slots.size() < SPARRING_SLOT_COSTS.size():
		sparring_slots.append({"unit": "", "ends_at": 0.0})


func sparring_unlock_cost(index: int) -> int:
	# -1 when the slot is open or out of reach; only the next slot unlocks.
	if index < 0 or index >= SPARRING_SLOT_COSTS.size() or index < sparring_unlocked:
		return -1
	if index != sparring_unlocked:
		return -2
	return int(SPARRING_SLOT_COSTS[index])


func unlock_sparring(index: int) -> Dictionary:
	if save_blocked:
		return {"ok": false, "error": "Saving is disabled."}
	_ensure_sparring()
	var cost := sparring_unlock_cost(index)
	if cost == -1:
		return {"ok": false, "error": "That slot is already open."}
	if cost == -2:
		return {"ok": false, "error": "Open the previous slot first."}
	if coins < cost:
		return {"ok": false, "error": "Not enough coins."}
	var snapshot := _snapshot_progress()
	coins -= cost
	sparring_unlocked = index + 1
	if not save():
		_restore_progress(snapshot)
		return {"ok": false, "error": "Could not save; the unlock was rolled back."}
	return {"ok": true, "cost": cost}


func start_training(index: int, unit_id: String) -> Dictionary:
	if save_blocked:
		return {"ok": false, "error": "Saving is disabled."}
	_ensure_sparring()
	if index < 0 or index >= sparring_unlocked:
		return {"ok": false, "error": "That slot is locked."}
	if unit_by_id(unit_id).is_empty():
		return {"ok": false, "error": "Unknown unit."}
	if not owned.has(unit_id):
		return {"ok": false, "error": "You have not recruited that unit."}
	for slot in sparring_slots:
		if str(slot.get("unit", "")) == unit_id:
			return {"ok": false, "error": "That unit is already training."}
	if str(sparring_slots[index].get("unit", "")) != "":
		return {"ok": false, "error": "That slot is occupied."}
	var snapshot := _snapshot_progress()
	sparring_slots[index] = {"unit": unit_id, "ends_at": Time.get_unix_time_from_system() + SPARRING_DURATION}
	if not save():
		_restore_progress(snapshot)
		return {"ok": false, "error": "Could not save; the drill was cancelled."}
	return {"ok": true}


func sparring_time_left(index: int) -> float:
	_ensure_sparring()
	if index < 0 or index >= sparring_slots.size():
		return 0.0
	return maxf(0.0, float(sparring_slots[index].get("ends_at", 0.0)) - Time.get_unix_time_from_system())


func sparring_ready(index: int) -> bool:
	_ensure_sparring()
	if index < 0 or index >= sparring_slots.size():
		return false
	return str(sparring_slots[index].get("unit", "")) != "" and sparring_time_left(index) <= 0.0


func claim_training(index: int) -> Dictionary:
	if save_blocked:
		return {"ok": false, "error": "Saving is disabled."}
	_ensure_sparring()
	if not sparring_ready(index):
		return {"ok": false, "error": "The drill is still running."}
	var unit_id := str(sparring_slots[index]["unit"])
	var snapshot := _snapshot_progress()
	unit_levels[unit_id] = int(unit_levels.get(unit_id, 0)) + 1
	sparring_slots[index] = {"unit": "", "ends_at": 0.0}
	if not save():
		_restore_progress(snapshot)
		return {"ok": false, "error": "Could not save; the level-up was rolled back."}
	return {"ok": true, "unit": unit_id, "level": int(unit_levels[unit_id])}


func unit_level(unit_id: String) -> int:
	return int(unit_levels.get(unit_id, 0))


# --- Card skills (pass-10 H) ------------------------------------------------

func skill_for(unit: Dictionary) -> Dictionary:
	# The innate skill: an element skill first, then an explicit passive.
	var element := str(unit.get("element", ""))
	if ELEMENT_SKILLS.has(element):
		var skill: Dictionary = ELEMENT_SKILLS[element].duplicate()
		skill["element"] = element
		return skill
	if str(unit.get("passive", "")) == "regenerate":
		return {"name": "REGENERATE", "text": "Restores 1 Strength each turn.", "element": ""}
	return {"name": "NONE", "text": "No innate skill; equipment fills the slots.", "element": ""}


func passive_slots(rarity: String) -> int:
	return int(RARITY_PASSIVE_SLOTS.get(rarity, 1))


func family_units(family: String) -> Array:
	# Every card of one archetype — the base card plus its elemental themes.
	var out: Array = []
	for unit in all_units():
		if str(unit.get("family", unit["id"])) == family:
			out.append(unit)
	return out


# --- Town Hall factions (pass-10 G) ----------------------------------------

func faction_level(element: String) -> int:
	return int(faction_levels.get(element, 0))


func faction_boost(element: String) -> int:
	# Percent Strength granted to every unit of this element.
	return mini(faction_level(element), FACTION_MAX_LEVEL) * FACTION_GAIN


func faction_cost(element: String) -> int:
	if not FACTIONS.has(element) or faction_level(element) >= FACTION_MAX_LEVEL:
		return -1
	return 250 * (faction_level(element) + 1)


func level_faction(element: String) -> Dictionary:
	if save_blocked:
		return {"ok": false, "error": "Saving is disabled."}
	var cost := faction_cost(element)
	if cost == -1:
		return {"ok": false, "error": "That binding is already at maximum."}
	if coins < cost:
		return {"ok": false, "error": "Not enough coins."}
	var snapshot := _snapshot_progress()
	coins -= cost
	faction_levels[element] = faction_level(element) + 1
	if not save():
		_restore_progress(snapshot)
		return {"ok": false, "error": "Could not save; the binding was rolled back."}
	return {"ok": true, "level": faction_level(element), "boost": faction_boost(element)}


func _card_progression_owned(card_id: String) -> bool:
	return not unit_by_id(card_id).is_empty() and owned.has(card_id)


func card_has_innate_skill(card_id: String) -> bool:
	var unit := unit_by_id(card_id)
	return not unit.is_empty() and str(skill_for(unit).get("name", "NONE")) != "NONE"


func card_rank(card_id: String) -> int:
	if not _card_progression_owned(card_id):
		return 0
	return clampi(int(card_ranks.get(card_id, 1)), 1, CARD_RANK_MAX)


func card_skill_level(card_id: String) -> int:
	if not _card_progression_owned(card_id) or not card_has_innate_skill(card_id):
		return 0
	return clampi(int(card_skill_levels.get(card_id, 0)), 0, CARD_SKILL_MAX_LEVEL)


func card_skill_effect_summary(card_id: String) -> String:
	var unit := unit_by_id(card_id)
	if unit.is_empty() or not card_has_innate_skill(card_id):
		return "No upgradeable innate skill."
	var level := card_skill_level(card_id)
	var element := str(unit.get("element", ""))
	if element in ["fire", "poison"]:
		return "%d damage per turn-start tick for %d turns." % [
				CARD_SKILL_BASE_DOT_DAMAGE + level * CARD_SKILL_DOT_DAMAGE_PER_LEVEL,
				CARD_SKILL_BASE_DOT_TURNS]
	if element == "frost":
		var frost_turns := CARD_SKILL_BASE_FROST_TURNS + level
		return "Freezes a struck foe for %d turn%s." % [frost_turns, "" if frost_turns == 1 else "s"]
	if element == "lightning":
		var silence_turns := CARD_SKILL_BASE_LIGHTNING_TURNS + level
		return "Silences passives for %d turns." % silence_turns
	if str(unit.get("passive", "")) == "regenerate":
		return "Restores %d Strength on its turn." % (CARD_SKILL_BASE_REGEN + level)
	return str(skill_for(unit).get("text", "No skill description."))


func card_rank_upgrade_cost(card_id: String) -> int:
	var rank := card_rank(card_id)
	if rank <= 0 or rank >= CARD_RANK_MAX:
		return -1
	return CARD_RANK_UPGRADE_BASE_COST * rank


func card_skill_upgrade_cost(card_id: String) -> int:
	var level := card_skill_level(card_id)
	if level < 0 or not _card_progression_owned(card_id) or not card_has_innate_skill(card_id) \
			or level >= CARD_SKILL_MAX_LEVEL:
		return -1
	return CARD_SKILL_UPGRADE_BASE_COST * (level + 1)


func upgrade_card_rank(card_id: String) -> Dictionary:
	last_save_ok = true
	if save_blocked:
		return {"ok": false, "error": "Saving is disabled."}
	var cost := card_rank_upgrade_cost(card_id)
	if cost < 0:
		return {"ok": false, "error": "This card is not owned or is already at maximum rank."}
	if coins < cost:
		return {"ok": false, "error": "Not enough coins."}
	var snapshot := _snapshot_progress()
	coins -= cost
	card_ranks[card_id] = card_rank(card_id) + 1
	if not save():
		_restore_progress(snapshot)
		return {"ok": false, "error": "Could not save; the rank upgrade was rolled back."}
	return {"ok": true, "rank": card_rank(card_id), "cost": cost}


func upgrade_card_skill(card_id: String) -> Dictionary:
	last_save_ok = true
	if save_blocked:
		return {"ok": false, "error": "Saving is disabled."}
	var cost := card_skill_upgrade_cost(card_id)
	if cost < 0:
		return {"ok": false, "error": "This card has no upgradeable innate skill or is already at maximum."}
	if coins < cost:
		return {"ok": false, "error": "Not enough coins."}
	var snapshot := _snapshot_progress()
	coins -= cost
	card_skill_levels[card_id] = card_skill_level(card_id) + 1
	if not save():
		_restore_progress(snapshot)
		return {"ok": false, "error": "Could not save; the skill upgrade was rolled back."}
	return {"ok": true, "level": card_skill_level(card_id), "cost": cost}


func modified_card(source: Dictionary) -> Dictionary:
	var card := source.duplicate(true)
	var card_id := str(card.get("id", ""))
	var rank := card_rank(card_id)
	var skill_level := card_skill_level(card_id)
	var base := int(card["strength"])
	var flat := 0
	var percent := 0
	for artifact in ARTIFACTS:
		var id: String = artifact["id"]
		if equipment.get(id, "") != card.get("id", ""):
			continue
		var level := int(upgrades.get(id, 0))
		if int(artifact["flat"]) > 0:
			flat += int(artifact["flat"]) + level
		elif int(artifact["percent"]) > 0:
			percent += int(artifact["percent"]) + 5 * level
	# Set bonuses (pass-10 E): count same-set pieces worn by this card.
	var sets_worn := {}
	for artifact in ARTIFACTS:
		var aid: String = artifact["id"]
		if equipment.get(aid, "") != card.get("id", ""):
			continue
		var set_name := str(artifact.get("set", ""))
		if set_name == "":
			continue
		sets_worn[set_name] = int(sets_worn.get(set_name, 0)) + 1
	for set_name in sets_worn:
		var pieces: int = int(sets_worn[set_name])
		if pieces >= 2:
			percent += int(SET_BONUS_BY_PIECES.get(mini(pieces, 4), 0))
	# Town Hall faction bindings (pass-10 G): % for the card's element.
	var faction := str(card.get("element", ""))
	if faction != "":
		percent += faction_boost(faction)
	# Bonuses are additive; the percentage is applied to base Strength.
	# Card rank is separate from rarity, survivor stars and Sparring levels.
	card["strength"] = base + flat + int(floor(float(base * percent) / 100.0)) \
			+ maxi(0, rank - 1) * CARD_RANK_STRENGTH_GAIN
	card["card_rank"] = rank
	card["skill_level"] = skill_level
	return card

func set_progress(card_id: String) -> Dictionary:
	# {"standard": {"pieces": 2, "bonus": 5}, ...} for one card's loadout.
	var counts := {}
	for artifact in ARTIFACTS:
		var aid: String = artifact["id"]
		if equipment.get(aid, "") != card_id:
			continue
		var set_name := str(artifact.get("set", ""))
		if set_name == "":
			continue
		counts[set_name] = int(counts.get(set_name, 0)) + 1
	var progress := {}
	for set_name in counts:
		var pieces: int = int(counts[set_name])
		progress[set_name] = {"pieces": pieces,
				"bonus": int(SET_BONUS_BY_PIECES.get(mini(pieces, 4), 0)) if pieces >= 2 else 0}
	return progress


func rarity_stars(rarity: String) -> String:
	var filled := clampi(RARITY_ORDER.find(rarity) + 1, 1, 5)
	return "\u2605".repeat(filled) + "\u2606".repeat(5 - filled)


func stars_for(units_remaining: int) -> int:
	# Original rating: how many of your eight units survived the victory.
	if units_remaining >= 6:
		return 3
	if units_remaining >= 3:
		return 2
	return 1

func campaign_stage_index(node_id: String) -> int:
	for index in range(STAGES.size()):
		if str(STAGES[index].get("id", "")) == node_id:
			return index
	return -1

func campaign_stage_cleared(index: int) -> bool:
	if index < 0 or index >= STAGES.size():
		return false
	return bool(campaign_cleared.get(str(STAGES[index]["id"]), false))

func campaign_stage_kind(index: int) -> String:
	if index < 0 or index >= STAGES.size():
		return ""
	return str(STAGES[index].get("kind", "battle"))

func campaign_stage_is_battle(index: int) -> bool:
	return campaign_stage_kind(index) in ["battle", "elite", "boss"]

func campaign_stage_is_optional_route(index: int) -> bool:
	if index < 0 or index >= STAGES.size() or campaign_stage_cleared(index):
		return false
	var route_slot := index % CAMPAIGN_NODES_PER_BIOME
	if route_slot not in [1, 2] and not (route_slot >= 3 and route_slot < CAMPAIGN_GUARDIAN_SLOT):
		return false
	var first := index - route_slot
	return campaign_stage_cleared(first + CAMPAIGN_GUARDIAN_SLOT)

func campaign_stage_requirements(index: int) -> Array:
	if index < 0 or index >= STAGES.size():
		return []
	var route_slot := index % CAMPAIGN_NODES_PER_BIOME
	if index == 0:
		return []
	if route_slot == 0:
		# The next biome's trailhead follows the previous guardian.
		return [index - 1]
	if route_slot in [1, 2]:
		# Both opening forks share a trailhead.
		return [index - route_slot]
	if route_slot == 3:
		# Either route opens the long road through the biome.
		var first := index - route_slot
		return [first + 1, first + 2]
	# The six middle stages and guardian form a connected chain.
	return [index - 1]

func campaign_stage_unlocked(index: int) -> bool:
	if index < 0 or index >= STAGES.size():
		return false
	if campaign_stage_cleared(index):
		return true
	var requirements := campaign_stage_requirements(index)
	if requirements.is_empty():
		return index == 0
	for requirement in requirements:
		if campaign_stage_cleared(int(requirement)):
			return true
	return false

func campaign_next_stage() -> int:
	# Follow the main road through one opening fork, six connected stages and
	# the guardian. Once the guardian is clear, expose all remaining content as
	# optional; this also lets legacy saves keep their already-open next biome.
	for biome_index in range(CAMPAIGN_BIOMES.size()):
		var first := biome_index * CAMPAIGN_NODES_PER_BIOME
		if not campaign_stage_cleared(first):
			return first if campaign_stage_unlocked(first) else -1
		var guardian := first + CAMPAIGN_GUARDIAN_SLOT
		if not campaign_stage_cleared(guardian):
			var first_route := first + 1
			var second_route := first + 2
			if not campaign_stage_cleared(first_route) and not campaign_stage_cleared(second_route):
				return first_route if campaign_stage_unlocked(first_route) else second_route
			for index in range(first + 3, guardian + 1):
				if not campaign_stage_cleared(index):
					return index if campaign_stage_unlocked(index) else -1
			return -1
		for index in [first + 1, first + 2]:
			if not campaign_stage_cleared(index):
				return index if campaign_stage_unlocked(index) else -1
		for index in range(first + 3, guardian):
			if not campaign_stage_cleared(index):
				return index if campaign_stage_unlocked(index) else -1
	return -1

func campaign_main_route_complete() -> bool:
	if STAGES.is_empty():
		return false
	return campaign_stage_cleared(STAGES.size() - 1)

func campaign_battle_first_clear_reward(index: int, earned_stars: int = 1) -> int:
	if not campaign_stage_is_battle(index):
		return 0
	var biome_index := int(index / CAMPAIGN_NODES_PER_BIOME)
	var level_index := index % CAMPAIGN_NODES_PER_BIOME
	var star_bonus := CAMPAIGN_BATTLE_STAR_BONUS * (clampi(earned_stars, 1, 3) - 1)
	return CAMPAIGN_BATTLE_FIRST_CLEAR_BASE + biome_index * CAMPAIGN_BATTLE_BIOME_BONUS \
			+ level_index * CAMPAIGN_BATTLE_LEVEL_BONUS + star_bonus

func _dungeon_by_id(id: String) -> Dictionary:
	for wing in DUNGEON_WINGS:
		if str(wing.get("id", "")) == id:
			return wing
	return {}

func can_enter_dungeon(id: String, room_index: int) -> bool:
	if _dungeon_by_id(id).is_empty() or room_index < 0 or room_index >= DUNGEON_ROOMS.size():
		return false
	return room_index <= int(dungeon_progress.get(id, -1)) + 1

func next_dungeon_relic(id: String) -> String:
	var wing := _dungeon_by_id(id)
	if wing.is_empty():
		return ""
	var target_set := str(wing.get("artifact_set", ""))
	for artifact in ARTIFACTS:
		var matching_set := str(artifact.get("set", "")) == target_set
		var purchasable := int(artifact.get("price", 0)) > 0
		if matching_set and purchasable and not artifacts_owned.has(str(artifact["id"])):
			return str(artifact["id"])
	return ""

func claim_dungeon_victory(id: String, room_index: int) -> Dictionary:
	last_save_ok = true
	if save_blocked:
		return {"ok": false, "error": "Saving is disabled; dungeon rewards are unavailable."}
	var wing := _dungeon_by_id(id)
	if wing.is_empty() or room_index < 0 or room_index >= DUNGEON_ROOMS.size():
		return {"ok": false, "error": "Unknown dungeon room."}
	if not can_enter_dungeon(id, room_index):
		return {"ok": false, "error": "Clear the previous room first."}
	var snapshot := _snapshot_progress()
	var best_cleared := int(dungeon_progress.get(id, -1))
	var first_clear := room_index > best_cleared
	var reward := DUNGEON_REPLAY_REWARD
	if first_clear:
		reward = int(DUNGEON_ROOMS[room_index]["first_clear_coins"])
	var relic_id := ""
	var gem_reward := 0
	var is_boss := room_index == DUNGEON_ROOMS.size() - 1
	if first_clear:
		dungeon_progress[id] = room_index
	if is_boss and not bool(dungeon_boss_claimed.get(id, false)):
		relic_id = next_dungeon_relic(id)
		gem_reward = DUNGEON_BOSS_GEM_REWARD
		dungeon_boss_claimed[id] = true
		if relic_id == "":
			reward += DUNGEON_BOSS_FALLBACK_COINS
	if relic_id != "":
		artifacts_owned.append(relic_id)
	var wins_key := "%s:%d" % [id, room_index]
	dungeon_wins[wins_key] = int(dungeon_wins.get(wins_key, 0)) + 1
	coins = mini(999999999, coins + reward)
	gems = mini(999999999, gems + gem_reward)
	if not save():
		_restore_progress(snapshot)
		return {"ok": false, "error": "Could not save; the dungeon reward was rolled back."}
	return {
		"ok": true, "coins": reward, "gems": gem_reward, "artifact": relic_id,
		"first_clear": first_clear, "boss_clear": is_boss,
	}

func resolve_campaign_node(index: int, choice: String = "") -> Dictionary:
	last_save_ok = true
	var unlocked := campaign_stage_unlocked(index)
	if save_blocked or not unlocked:
		var gate_error := "Saving is disabled; campaign actions are unavailable." if save_blocked else "That campaign node is still sealed."
		return {"ok": false, "error": gate_error}
	var kind := campaign_stage_kind(index)
	if campaign_stage_is_battle(index):
		return {"ok": false, "error": "This node must be cleared in battle."}
	if campaign_stage_cleared(index):
		return {"ok": true, "first_clear": false, "reward": 0, "kind": kind}
	var choice_required := kind == "event" and choice not in ["aid", "toll"]
	if kind not in ["event", "treasure", "rest"] or choice_required:
		var node_error := "Choose how to resolve this event." if choice_required else "Unknown campaign node type."
		return {"ok": false, "choice_required": choice_required, "error": node_error}
	var biome_index := int(index / CAMPAIGN_NODES_PER_BIOME)
	var reward := 0
	match kind:
		"treasure":
			reward = CAMPAIGN_TREASURE_BASE + biome_index * 10
		"rest":
			reward = CAMPAIGN_REST_BASE + biome_index * 5
		"event":
			reward = CAMPAIGN_EVENT_AID_BASE + biome_index * 5 if choice == "aid" else CAMPAIGN_EVENT_TOLL_BASE + biome_index * 10
	var snapshot := _snapshot_progress()
	campaign_cleared[str(STAGES[index]["id"])] = true
	completed = campaign_cleared.size()
	coins = mini(999999999, coins + reward)
	if not save():
		_restore_progress(snapshot)
		return {"ok": false, "error": "Could not save; the campaign action was rolled back."}
	return {"ok": true, "first_clear": true, "reward": reward, "kind": kind, "choice": choice}

func mark_stage_won(index: int, units_remaining: int = -1) -> int:
	last_save_ok = true
	if not campaign_stage_is_battle(index) or not campaign_stage_unlocked(index):
		return 0
	var snapshot := _snapshot_progress()
	var earned: int = stars_for(units_remaining)
	var first_clear := not campaign_stage_cleared(index)
	var reward := REPLAY_REWARD
	if first_clear:
		reward = campaign_battle_first_clear_reward(index, earned)
		campaign_cleared[str(STAGES[index]["id"])] = true
		completed = campaign_cleared.size()
	coins = mini(999999999, coins + reward)
	var key := str(STAGES[index]["id"])
	stars[key] = maxi(int(stars.get(key, 0)), earned)
	if not save():
		_restore_progress(snapshot)
		return 0
	return reward

# Exhibition purses are transactional: the save must succeed or the coins revert.
func award_coins(amount: int) -> bool:
	last_save_ok = true
	if amount <= 0:
		return false
	var old_coins := coins
	coins = mini(999999999, coins + amount)
	if not save():
		coins = old_coins
		return false
	return true
