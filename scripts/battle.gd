extends RefCounted
## One active unit per side. Dead units are immediately replaced.
## Only the front card can be targeted, protecting the hero behind the units.

const DATA = preload("res://scripts/game_state.gd")
const ELEMENTS = ["fire", "poison", "frost", "lightning"]
const DOT_DAMAGE = 2
const DOT_TURNS = 2
const FROST_TURNS = 1
const LIGHTNING_TURNS = 2
# Original Deck of Doom rule: guard spends the action to halve the next enemy strike.
const GUARD_DIVISOR = 2
var player_units: Array = []
var enemy_units: Array = []
var player_hero: Dictionary = {}
var enemy_hero: Dictionary = {}
var player_index := 0
var enemy_index := 0
var result := ""
var guarding := false
var log_lines: Array = []
var history: Array = []
const MAX_HISTORY = 100
# Hero art: original player-side ability with an explicit cooldown.
const HERO_ART_CD := 4
const HERO_ART_STRENGTH := 3
var hero_art_cd := 0
# Presentation-only events (seq-stamped by the UI); never affect rules.
var fx_events: Array = []
var fx_seq := 0

func start(state, stage_index: int) -> bool:
	if not state.deck_ready() or stage_index < 0 or stage_index >= DATA.STAGES.size():
		return false
	player_units.clear()
	enemy_units.clear()
	player_index = 0
	enemy_index = 0
	result = ""
	guarding = false
	hero_art_cd = 0
	fx_events.clear()
	fx_seq = 0
	log_lines.clear()
	history.clear()
	for id in state.selected:
		player_units.append(_make_card(state.modified_card(state.unit_by_id(id))))
	var stage: Dictionary = DATA.STAGES[stage_index]
	for i in range(stage["units"].size()):
		var enemy_names := ["Road Hollow", "Keep Watcher", "Court Revenant", "Drowned Shade", "Vault Ashling", "Cinder Sentinel"]
		var enemy := {"portrait": "hollow", "name": enemy_names[stage_index] + " " + str(i + 1), "strength": stage["units"][i], "type": "ranged" if i % 3 == 1 else "melee"}
		enemy["rarity"] = ["common", "uncommon", "rare"][mini(stage_index, 2)]
		# Early opponents introduce elements gradually, with clear icons in battle.
		if stage_index >= 1 and i in [2, 5]:
			enemy["element"] = "fire" if i == 2 else "frost"
		if stage_index >= 2 and i in [3, 6]:
			enemy["element"] = "poison" if i == 3 else "lightning"
		if stage.has("enemy_elements"):
			enemy.erase("element")
			if stage["enemy_elements"].has(i):
				enemy["element"] = stage["enemy_elements"][i]
		enemy_units.append(_make_card(enemy))
	player_hero = _make_card(state.modified_card(DATA.HERO))
	enemy_hero = _make_card({"portrait": "hollow", "name": "Hollow Lord", "strength": stage["hero"], "type": "melee", "rarity": "rare"})
	log_lines = ["Your turn. Attack, guard, swap, or rally your front card."]
	history.append_array(log_lines)
	return true

func start_arena(state, tier: int) -> bool:
	# Exhibition bouts mirror start() but trade stage progression for a fixed purse.
	if not state.deck_ready() or tier < 0 or tier >= DATA.ARENA_BOUTS.size():
		return false
	player_units.clear()
	enemy_units.clear()
	player_index = 0
	enemy_index = 0
	result = ""
	guarding = false
	hero_art_cd = 0
	fx_events.clear()
	fx_seq = 0
	log_lines.clear()
	history.clear()
	for id in state.selected:
		player_units.append(_make_card(state.modified_card(state.unit_by_id(id))))
	var bout: Dictionary = DATA.ARENA_BOUTS[tier]
	var base_strength := [6, 5, 7, 5, 6, 4, 7, 5]
	for i in range(8):
		var enemy := {"portrait": "hollow", "name": "Circuit Fighter %d" % (i + 1), "strength": base_strength[i] + int(bout["modifier"]), "type": "ranged" if i % 3 == 1 else "melee"}
		enemy["rarity"] = ["common", "uncommon", "rare"][mini(tier, 2)]
		# Elements join the circuit as the tiers get harder.
		if tier >= 1 and i == 2:
			enemy["element"] = "fire"
		if tier >= 2 and i == 5:
			enemy["element"] = "frost"
		enemy_units.append(_make_card(enemy))
	player_hero = _make_card(state.modified_card(DATA.HERO))
	enemy_hero = _make_card({"portrait": "hollow", "name": str(bout["hero"]), "strength": 12 + tier * 4, "type": "melee", "rarity": "rare"})
	log_lines = ["The circuit bell rings. Exhibition rules: purse only, no stars."]
	history.append_array(log_lines)
	return true

func _make_card(source: Dictionary) -> Dictionary:
	var card := source.duplicate(true)
	card["max_strength"] = int(card["strength"])
	card["effects"] = {}
	return card

func player_front() -> Dictionary:
	return player_units[player_index] if player_index < player_units.size() else player_hero

func enemy_front() -> Dictionary:
	return enemy_units[enemy_index] if enemy_index < enemy_units.size() else enemy_hero

func player_attack() -> void:
	_player_action("attack")

func player_guard() -> void:
	_player_action("guard")

func hero_art_ready() -> bool:
	return result == "" and hero_art_cd == 0

func player_art() -> bool:
	# Invalid requests do not consume a turn or change state.
	if not hero_art_ready():
		return false
	_player_action("art")
	return true

func player_swap_offsets() -> Array:
	# Reserves within reach of the picker, nearest first (up to three).
	var offsets: Array = []
	if result != "":
		return offsets
	var reachable: int = player_units.size() - player_index - 1
	for offset in range(1, mini(3, reachable) + 1):
		offsets.append(offset)
	return offsets

func can_player_swap() -> bool:
	return result == "" and player_index + 1 < player_units.size()

func next_player_reserve() -> Dictionary:
	# Read-only snapshot for presentation; callers cannot change battle state.
	if not can_player_swap():
		return {}
	return player_units[player_index + 1].duplicate(true)

func player_swap() -> bool:
	return player_swap_with(1)

func player_swap_with(offset: int) -> bool:
	# Swap the front with any reachable reserve; the chosen unit takes the front.
	if result != "" or offset < 1 or player_index + offset >= player_units.size():
		return false
	_player_action("swap", offset)
	return true

func _player_action(action: String, swap_offset: int = 1) -> void:
	if result != "":
		return
	# Every committed player turn ticks the rally cooldown except the rally itself.
	if action != "art" and hero_art_cd > 0:
		hero_art_cd -= 1
	log_lines.clear()
	guarding = false
	_take_turn(true, action, swap_offset)
	if result == "":
		_take_turn(false)
	# Guard protects only this enemy turn, even if the enemy could not attack.
	guarding = false
	if result != "":
		log_lines.append("Victory." if result == "victory" else "Defeat.")
	history.append_array(log_lines)
	while history.size() > MAX_HISTORY:
		history.pop_front()

func _take_turn(is_player: bool, action: String = "attack", swap_offset: int = 1) -> void:
	var attacker := player_front() if is_player else enemy_front()
	var attacker_side := "player" if is_player else "enemy"
	var silenced := int(attacker["effects"].get("lightning", 0)) > 0
	var frozen := _tick_effects(attacker, attacker_side)
	_resolve_deaths()
	if result != "":
		return
	# A unit defeated by its own effects is replaced, but its action is lost.
	if int(attacker["strength"]) <= 0:
		return
	_apply_passive(attacker, silenced)
	if frozen:
		log_lines.append("%s is frozen and misses a turn." % attacker["name"])
		return
	if is_player and action == "guard":
		guarding = true
		log_lines.append("%s guards against the next enemy strike." % attacker["name"])
		_emit_fx("player", "guard", 0, "")
		return
	if is_player and action == "art":
		hero_art_cd = HERO_ART_CD
		attacker["strength"] = int(attacker["strength"]) + HERO_ART_STRENGTH
		log_lines.append("%s raises the rally banner: +%d Strength." % [attacker["name"], HERO_ART_STRENGTH])
		_emit_fx("player", "buff", HERO_ART_STRENGTH, "")
		return
	if is_player and action == "swap":
		var swap_index := player_index + swap_offset
		if swap_index >= player_units.size():
			return
		var next_card: Dictionary = player_units[swap_index]
		player_units[player_index] = next_card
		player_units[swap_index] = attacker
		log_lines.append("%s withdraws. %s takes the front." % [attacker["name"], next_card["name"]])
		return
	var defender := enemy_front() if is_player else player_front()
	_strike(attacker, defender, is_player)
	_resolve_deaths()

func _tick_effects(card: Dictionary, side: String) -> bool:
	var effects: Dictionary = card["effects"]
	for element in ["fire", "poison"]:
		if int(effects.get(element, 0)) > 0:
			card["strength"] = maxi(0, int(card["strength"]) - DOT_DAMAGE)
			log_lines.append("%s takes %d %s damage." % [card["name"], DOT_DAMAGE, element])
			_emit_fx(side, "damage", DOT_DAMAGE, element)
			var remaining := _decrement_effect(effects, element)
			_emit_fx(side, "decay", remaining, element)
			if remaining <= 0:
				_emit_fx(side, "break", 0, element)
	var frozen := int(effects.get("frost", 0)) > 0
	if frozen:
		var frost_left := _decrement_effect(effects, "frost")
		_emit_fx(side, "decay", frost_left, "frost")
		if frost_left <= 0:
			_emit_fx(side, "break", 0, "frost")
	# Capture silence before ticking, so its last turn still suppresses passives.
	if int(effects.get("lightning", 0)) > 0:
		var spark_left := _decrement_effect(effects, "lightning")
		_emit_fx(side, "decay", spark_left, "lightning")
		if spark_left <= 0:
			_emit_fx(side, "break", 0, "lightning")
	return frozen

func _apply_passive(card: Dictionary, silenced: bool) -> void:
	if silenced:
		if card.has("passive"):
			log_lines.append("%s is silenced." % card["name"])
		return
	if card.get("passive", "") == "regenerate":
		var old_strength := int(card["strength"])
		card["strength"] = mini(int(card["max_strength"]), old_strength + 1)
		if int(card["strength"]) > old_strength:
			log_lines.append("%s restores 1 Strength." % card["name"])

func _decrement_effect(effects: Dictionary, element: String) -> int:
	var remaining := int(effects.get(element, 0)) - 1
	if remaining <= 0:
		effects.erase(element)
		return 0
	effects[element] = remaining
	return remaining

func _strike(attacker: Dictionary, defender: Dictionary, is_player: bool) -> void:
	var attack := int(attacker["strength"])
	if not is_player and guarding:
		attack = ceili(float(attack) / GUARD_DIVISOR)
		log_lines.append("Guard reduces the incoming strike to %d." % attack)
	var retaliation := int(defender["strength"]) if attacker["type"] == "melee" else 0
	defender["strength"] = maxi(0, int(defender["strength"]) - attack)
	attacker["strength"] = maxi(0, int(attacker["strength"]) - retaliation)
	var side := "Your" if is_player else "Enemy"
	var suffix := " · %d retaliation" % retaliation if retaliation > 0 else " · no retaliation"
	log_lines.append("%s %s deals %d%s" % [side, attacker["name"], attack, suffix])
	var strike_meta := {"ranged": str(attacker.get("type", "")) == "ranged",
			"element": str(attacker.get("element", "")),
			"reduced": bool(not is_player and guarding)}
	_emit_fx("enemy" if is_player else "player", "damage", attack, "", strike_meta)
	if retaliation > 0:
		_emit_fx("player" if is_player else "enemy", "damage", retaliation, "",
				{"ranged": false, "element": ""})
	# An attack carries its element even if its attacker died to retaliation.
	if int(defender["strength"]) > 0:
		_apply_element(defender, str(attacker.get("element", "")), "enemy" if is_player else "player")

func _apply_element(defender: Dictionary, element: String, side: String) -> void:
	if not ELEMENTS.has(element):
		return
	if defender.get("element", "") == element:
		log_lines.append("%s is immune to %s." % [defender["name"], element])
		return
	var duration := DOT_TURNS
	if element == "frost":
		duration = FROST_TURNS
	elif element == "lightning":
		duration = LIGHTNING_TURNS
	var effects: Dictionary = defender["effects"]
	# Reapplication refreshes rather than stacks.
	effects[element] = duration
	log_lines.append("%s suffers %s." % [defender["name"], element])
	_emit_fx(side, "status", duration, element)

func _emit_fx(side: String, kind: String, amount: int, element: String, data: Dictionary = {}) -> void:
	fx_seq += 1
	var event := {"seq": fx_seq, "side": side, "kind": kind, "amount": amount, "element": element}
	if not data.is_empty():
		event["data"] = data
	fx_events.append(event)
	while fx_events.size() > 12:
		fx_events.pop_front()

func _resolve_deaths() -> void:
	if player_index < player_units.size() and int(player_units[player_index]["strength"]) <= 0:
		var defeated: String = player_units[player_index]["name"]
		_emit_fx("player", "fall", 0, "", {"rarity": str(player_units[player_index].get("rarity", "common"))})
		player_index += 1
		log_lines.append("%s falls. %s enters." % [defeated, player_front()["name"]])
	if enemy_index < enemy_units.size() and int(enemy_units[enemy_index]["strength"]) <= 0:
		var defeated: String = enemy_units[enemy_index]["name"]
		_emit_fx("enemy", "fall", 0, "", {"rarity": str(enemy_units[enemy_index].get("rarity", "common"))})
		enemy_index += 1
		log_lines.append("%s falls. %s enters." % [defeated, enemy_front()["name"]])
	var player_dead := int(player_hero["strength"]) <= 0
	var enemy_dead := int(enemy_hero["strength"]) <= 0
	if player_dead:
		result = "defeat"
	elif enemy_dead:
		result = "victory"
