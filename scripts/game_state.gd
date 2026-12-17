extends RefCounted
## Persistent collection and campaign progress. Combat has no save side effects.

const SAVE_PATH = "user://deck_of_doom_save.json"
const HERO = {"id": "wayfarer", "name": "The Wayfarer", "strength": 18, "type": "melee", "rarity": "rare"}
const UNITS = [
	{"id": "warden", "name": "Ash Warden", "strength": 12, "type": "melee", "rarity": "common"},
	{"id": "scout", "name": "Ruin Scout", "strength": 8, "type": "ranged", "element": "frost", "rarity": "uncommon"},
	{"id": "guard", "name": "Iron Guard", "strength": 14, "type": "melee", "rarity": "common"},
	{"id": "archer", "name": "Vale Archer", "strength": 7, "type": "ranged", "element": "fire", "rarity": "uncommon"},
	{"id": "lancer", "name": "Hollow Lancer", "strength": 11, "type": "melee", "rarity": "common"},
	{"id": "slinger", "name": "Stone Slinger", "strength": 8, "type": "ranged", "element": "poison", "rarity": "uncommon"},
	{"id": "veteran", "name": "Gate Veteran", "strength": 13, "type": "melee", "passive": "regenerate", "rarity": "rare"},
	{"id": "bowyer", "name": "Dusk Bowyer", "strength": 7, "type": "ranged", "element": "lightning", "rarity": "rare"},
	{"id": "sentinel", "name": "Mist Sentinel", "strength": 10, "type": "melee", "rarity": "common"},
	{"id": "hunter", "name": "Marsh Hunter", "strength": 9, "type": "ranged", "element": "fire", "rarity": "rare"},
]
const STAGES = [
	{"name": "The Broken Road", "subtitle": "The first crossing", "hero": 10, "units": [5, 6, 5, 7, 6, 6, 7, 8]},
	{"name": "Lantern Keep", "subtitle": "Through the old gates", "hero": 14, "units": [7, 8, 7, 9, 8, 8, 9, 10]},
	{"name": "The Hollow Court", "subtitle": "The guardian awaits", "hero": 18, "units": [9, 9, 10, 9, 10, 11, 10, 12]},
]

# Three unique starter artifacts; the six-slot limit leaves room for more loot later.
const ARTIFACTS = [
	{"id": "ash_blade", "name": "Ashen Blade", "flat": 2, "percent": 0},
	{"id": "ward_plate", "name": "Warden Plate", "flat": 3, "percent": 0},
	{"id": "rune_seal", "name": "Rune Seal", "flat": 0, "percent": 10},
]
const MAX_ARTIFACTS_PER_CARD = 6
const MAX_UPGRADE = 3
const REPLAY_REWARD = 20

var save_path: String = SAVE_PATH
var selected: Array = []
var completed: int = 0
var coins: int = 0
var equipment: Dictionary = {}
var upgrades: Dictionary = {}
var last_save_ok := true
var reduced_motion := false

func _init() -> void:
	for i in range(8):
		selected.append(UNITS[i]["id"])

func load_save() -> void:
	equipment.clear()
	upgrades.clear()
	if not FileAccess.file_exists(save_path):
		return
	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		return
	var data = JSON.parse_string(file.get_as_text())
	if not data is Dictionary:
		return
	if data.get("selected") is Array:
		var valid: Array = []
		for id in data["selected"]:
			if id is String and unit_by_id(id) != {} and not valid.has(id) and valid.size() < 8:
				valid.append(id)
		selected = valid
	if data.get("completed") is float or data.get("completed") is int:
		completed = clampi(int(data["completed"]), 0, STAGES.size())
	if data.get("reduced_motion") is bool:
		reduced_motion = data["reduced_motion"]
	if data.get("coins") is float or data.get("coins") is int:
		coins = clampi(int(data["coins"]), 0, 999999999)
	if data.get("equipment") is Dictionary:
		for artifact in ARTIFACTS:
			var id: String = artifact["id"]
			var owner = data["equipment"].get(id, "")
			if owner is String and not card_by_id(owner).is_empty() and equipped_count(owner) < MAX_ARTIFACTS_PER_CARD:
				equipment[id] = owner
	if data.get("upgrades") is Dictionary:
		for artifact in ARTIFACTS:
			var id: String = artifact["id"]
			var level = data["upgrades"].get(id, 0)
			if level is int or level is float:
				upgrades[id] = clampi(int(level), 0, MAX_UPGRADE)

func save() -> bool:
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file == null:
		last_save_ok = false
		return false
	file.store_string(JSON.stringify({"version": 3, "reduced_motion": reduced_motion, "selected": selected, "completed": completed, "coins": coins, "equipment": equipment, "upgrades": upgrades}))
	file.flush()
	last_save_ok = file.get_error() == OK
	return last_save_ok

func unit_by_id(id: String) -> Dictionary:
	for unit in UNITS:
		if unit["id"] == id:
			return unit
	return {}

func toggle_unit(id: String) -> bool:
	if unit_by_id(id).is_empty():
		return false
	if selected.has(id):
		selected.erase(id)
	elif selected.size() < 8:
		selected.append(id)
	else:
		return false
	save()
	return true

func deck_ready() -> bool:
	return selected.size() == 8

func card_by_id(id: String) -> Dictionary:
	if id == HERO["id"]:
		return HERO
	return unit_by_id(id)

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
	if artifact_by_id(id).is_empty() or card_by_id(card_id).is_empty():
		return false
	if equipment.get(id, "") == card_id:
		equipment.erase(id)
	elif equipped_count(card_id) < MAX_ARTIFACTS_PER_CARD:
		equipment[id] = card_id
	else:
		return false
	save()
	return true

func upgrade_cost(id: String) -> int:
	if artifact_by_id(id).is_empty() or int(upgrades.get(id, 0)) >= MAX_UPGRADE:
		return -1
	return 25 * (int(upgrades.get(id, 0)) + 1)

func upgrade_artifact(id: String) -> bool:
	var cost := upgrade_cost(id)
	if cost < 0 or coins < cost:
		return false
	coins -= cost
	upgrades[id] = int(upgrades.get(id, 0)) + 1
	save()
	return true

func modified_card(source: Dictionary) -> Dictionary:
	var card := source.duplicate(true)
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
		else:
			percent += int(artifact["percent"]) + 5 * level
	# Bonuses are additive; the percentage is applied to base Strength.
	card["strength"] = base + flat + int(floor(float(base * percent) / 100.0))
	return card

func mark_stage_won(index: int) -> int:
	if index < 0 or index >= STAGES.size() or index > completed:
		return 0
	var reward := REPLAY_REWARD
	if index == completed:
		reward = 60 + index * 30
		completed += 1
	coins = mini(999999999, coins + reward)
	save()
	return reward
