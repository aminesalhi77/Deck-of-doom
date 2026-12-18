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
	{"name": "The Drowned Ford", "subtitle": "A crossing under mist", "enemy_elements": {2: "frost", 3: "poison", 6: "lightning"}, "hero": 19, "units": [9, 10, 9, 11, 10, 11, 10, 12]},
	{"name": "The Ember Vault", "subtitle": "Ash beneath the stone", "enemy_elements": {2: "fire", 3: "fire", 5: "frost", 6: "poison"}, "hero": 20, "units": [10, 10, 11, 10, 11, 12, 11, 13]},
	{"name": "Throne of Cinders", "subtitle": "The road's last sentinel", "enemy_elements": {2: "fire", 3: "poison", 5: "frost", 6: "lightning"}, "hero": 22, "units": [10, 11, 11, 12, 11, 12, 12, 14]},
]

# The Ashen Circuit: three fixed exhibition bouts with fixed purses.
# Bouts never touch stage progress or stars; they only pay coins.
const ARENA_BOUTS = [
	{"id": "scrappy", "name": "SCAFFOLD SCRAPPY", "purse": 30, "modifier": 0, "hero": "Scrapyard Lead"},
	{"id": "iron", "name": "IRON CIRCUIT", "purse": 60, "modifier": 2, "hero": "Iron Marshal"},
	{"id": "champion", "name": "CHAMPION'S ROUND", "purse": 100, "modifier": 4, "hero": "The Uncrowned"},
]

# Starter artifacts have price 0 (always owned); relics with a price are sold in the Market.
const ARTIFACTS = [
	{"id": "ash_blade", "name": "Ashen Blade", "flat": 2, "percent": 0, "price": 0},
	{"id": "ward_plate", "name": "Warden Plate", "flat": 3, "percent": 0, "price": 0},
	{"id": "rune_seal", "name": "Rune Seal", "flat": 0, "percent": 10, "price": 0},
	{"id": "ember_idol", "name": "Ember Idol", "flat": 2, "percent": 0, "price": 180},
	{"id": "tide_charm", "name": "Tide Charm", "flat": 0, "percent": 8, "price": 320},
	{"id": "grave_bell", "name": "Grave Bell", "flat": 4, "percent": 0, "price": 480},
]
# Summon-only original units. Every rarity needs at least one pool member.
const SUMMON_UNITS = [
	{"id": "clockwork_sentry", "name": "Clockwork Sentry", "strength": 9, "type": "ranged", "element": "lightning", "rarity": "uncommon"},
	{"id": "thorn_beast", "name": "Thorn Beast", "strength": 12, "type": "melee", "element": "poison", "rarity": "uncommon"},
	{"id": "tide_wraith", "name": "Tide Wraith", "strength": 11, "type": "ranged", "element": "frost", "rarity": "rare"},
	{"id": "cinder_imp", "name": "Cinder Imp", "strength": 15, "type": "melee", "element": "fire", "rarity": "epic"},
	{"id": "grave_choir", "name": "Grave Choir", "strength": 16, "type": "ranged", "element": "poison", "rarity": "legendary"},
	{"id": "ash_colossus", "name": "Ash Colossus", "strength": 19, "type": "melee", "element": "fire", "rarity": "legendary"},
]
# Original provisional summon values; disclosed in the UI and GAME_RULES.md.
const SAVE_VERSION := 4
const SUMMON_COST_ONE := 100
const SUMMON_COST_TEN := 900
const SUMMON_DUPE_REFUND := 25
const SUMMON_RATES := {"common": 55, "uncommon": 27, "rare": 12, "epic": 4, "legendary": 2}
const RARITY_ORDER := ["common", "uncommon", "rare", "epic", "legendary"]
const SUMMON_HISTORY_LIMIT := 12
const MAX_ARTIFACTS_PER_CARD = 6
const MAX_UPGRADE = 3
const REPLAY_REWARD = 20

var save_path: String = SAVE_PATH
var selected: Array = []
var completed: int = 0
var coins: int = 0
var equipment: Dictionary = {}
var upgrades: Dictionary = {}
var owned: Array = []
var artifacts_owned: Array = []
var summon_count: int = 0
var summon_history: Array = []
# Best star rating per stage (string index -> 1..3); first-clear bonus pays once.
var stars: Dictionary = {}
# Deterministic offline RNG; tests may set the seed. Not a security mechanism.
var rng := RandomNumberGenerator.new()
var last_save_ok := true
var reduced_motion := false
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
	if data.get("summon_count") is float or data.get("summon_count") is int:
		summon_count = clampi(int(data["summon_count"]), 0, 999999999)
	stars = {}
	if data.get("stars") is Dictionary:
		for key in data["stars"]:
			var value = data["stars"][key]
			if (key is String or key is int) and (value is int or value is float) and int(str(key)) >= 0 and int(str(key)) < STAGES.size() and int(value) >= 1 and int(value) <= 3:
				stars[str(key)] = int(value)
	if data.get("summon_history") is Array:
		summon_history = []
		for entry in data["summon_history"]:
			if entry is Dictionary and entry.get("results") is Array and summon_history.size() < SUMMON_HISTORY_LIMIT:
				summon_history.append(entry)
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
	file.store_string(JSON.stringify({"version": SAVE_VERSION, "reduced_motion": reduced_motion, "selected": selected, "completed": completed, "coins": coins, "equipment": equipment, "upgrades": upgrades, "owned": owned, "artifacts_owned": artifacts_owned, "summon_count": summon_count, "summon_history": summon_history, "stars": stars}))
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
			return unit
	for unit in SUMMON_UNITS:
		if unit["id"] == id:
			return unit
	return {}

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

func _snapshot_progress() -> Dictionary:
	return {
		"coins": coins, "owned": owned.duplicate(), "artifacts": artifacts_owned.duplicate(),
		"summon_count": summon_count, "history": summon_history.duplicate(true),
		"equipment": equipment.duplicate(), "upgrades": upgrades.duplicate(),
		"selected": selected.duplicate(), "completed": completed, "stars": stars.duplicate(),
	}

func _restore_progress(snapshot: Dictionary) -> void:
	coins = snapshot["coins"]
	owned = snapshot["owned"]
	artifacts_owned = snapshot["artifacts"]
	summon_count = snapshot["summon_count"]
	summon_history = snapshot["history"]
	equipment = snapshot["equipment"]
	upgrades = snapshot["upgrades"]
	selected = snapshot["selected"]
	completed = snapshot["completed"]
	stars = snapshot["stars"]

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

func stars_for(units_remaining: int) -> int:
	# Original rating: how many of your eight units survived the victory.
	if units_remaining >= 6:
		return 3
	if units_remaining >= 3:
		return 2
	return 1

func mark_stage_won(index: int, units_remaining: int = -1) -> int:
	last_save_ok = true
	if index < 0 or index >= STAGES.size() or index > completed:
		return 0
	var old_completed := completed
	var old_coins := coins
	var old_stars := stars.duplicate()
	var earned: int = stars_for(units_remaining)
	var first_clear := index == completed
	var reward := REPLAY_REWARD
	if first_clear:
		# First clear pays base plus 10 per star above the first.
		reward = 60 + index * 30 + 10 * (earned - 1)
		completed += 1
	coins = mini(999999999, coins + reward)
	var key := str(index)
	stars[key] = maxi(int(stars.get(key, 0)), earned)
	if not save():
		completed = old_completed
		coins = old_coins
		stars = old_stars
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
