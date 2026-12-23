extends RefCounted
## Pass-10 unified battle: SIX field cards and THREE reserves per side
## (hero + eight units = nine cards). HP-only rules with ZERO action buttons —
## the player selects one of their field cards, then an enemy field card.
##
## Damage model (locked with the player): a MELEE strike is physical contact,
## so each side loses the opponent's PRE-hit HP (100 vs 50 leaves the attacker
## at 50 and the defender dead). RANGED strikes never self-damage. A FROZEN
## defender cannot counter. Fire/poison tick on the acting card's turn, frost
## freezes, lightning silences passives.

const DATA = preload("res://scripts/game_state.gd")
const ELEMENTS = ["fire", "poison", "frost", "lightning"]
const DOT_DAMAGE = DATA.CARD_SKILL_BASE_DOT_DAMAGE
const DOT_TURNS = DATA.CARD_SKILL_BASE_DOT_TURNS
const FROST_TURNS = DATA.CARD_SKILL_BASE_FROST_TURNS
const LIGHTNING_TURNS = DATA.CARD_SKILL_BASE_LIGHTNING_TURNS
const FIELD_SIZE := 6
const RESERVE_SIZE := 3
const MAX_HISTORY = 100
const MAX_FX_EVENTS := 48

var player_field: Array = []  # fixed slots 0..5 (Dictionary or null)
var enemy_field: Array = []  # fixed slots 0..5 (Dictionary or null)
var player_reserve: Array = []  # up to 3 waiting cards
var enemy_reserve: Array = []
var player_roster: Array = []  # all nine player cards, creation order
var enemy_roster: Array = []  # all nine enemy cards, creation order
var player_hero: Dictionary = {}
var enemy_hero: Dictionary = {}
var selected := -1  # chosen player field slot; -1 = none
var result := ""
var log_lines: Array = []
var history: Array = []
# Presentation-only events (seq-stamped by the UI); never affect rules.
var fx_events: Array = []
var fx_seq := 0
var rng := RandomNumberGenerator.new()
var game_state = null  # set by start(): equipment fx source


func start(state, stage_index: int) -> bool:
	if not state.deck_ready() or stage_index < 0 or stage_index >= DATA.STAGES.size():
		return false
	var stage: Dictionary = DATA.STAGES[stage_index]
	if str(stage.get("kind", "battle")) not in ["battle", "elite", "boss"]:
		return false
	var enemy_sources: Array = campaign_enemy_sources(stage_index)
	if enemy_sources.size() != 9:
		return false
	rng = state.rng
	game_state = state
	# Player roster: hero leads the field, the last three units wait behind.
	player_hero = _make_card(state.modified_card(DATA.HERO))
	player_roster = [player_hero]
	for id in state.selected:
		player_roster.append(_make_card(state.modified_card(state.unit_by_id(id))))
	# Pre-battle inspection and the playable encounter share this exact roster.
	enemy_roster = []
	for source in enemy_sources:
		var enemy_source: Dictionary = source
		enemy_roster.append(_make_card(enemy_source))
	enemy_hero = enemy_roster[0]
	_deploy(player_roster, enemy_roster)
	log_lines = ["Your move: press one of your cards, then an enemy card."]
	history.append_array(log_lines)
	return true


func campaign_enemy_sources(stage_index: int) -> Array:
	if stage_index < 0 or stage_index >= DATA.STAGES.size():
		return []
	var stage: Dictionary = DATA.STAGES[stage_index]
	if str(stage.get("kind", "battle")) not in ["battle", "elite", "boss"]:
		return []
	var legacy_enemy_names: Array[String] = [
		"Road Hollow",
		"Keep Watcher",
		"Court Revenant",
		"Drowned Shade",
		"Vault Ashling",
		"Cinder Sentinel"
	]
	var fallback_name: String = legacy_enemy_names[mini(stage_index, legacy_enemy_names.size() - 1)]
	var enemy_prefix := str(stage.get("enemy_prefix", fallback_name))
	var elite_bonus := int(stage.get("elite_bonus", 0))
	var enemy_elements: Dictionary = stage.get("enemy_elements", {})
	var leader := {
		"portrait": "hollow",
		"name": str(stage.get("enemy_hero", "Hollow Lord")),
		"strength": int(stage["hero"]) + elite_bonus,
		"type": "melee",
		"rarity": str(stage.get("rarity", "rare"))
	}
	var hero_element := str(stage.get("hero_element", ""))
	if hero_element != "":
		leader["element"] = hero_element
	if stage.has("biome"):
		leader["category"] = str(stage["biome"])
	var enemies: Array = [leader]
	for i in range(8):
		var enemy := {
			"portrait": "hollow",
			"name": "%s %d" % [enemy_prefix, i + 1],
			"strength": int(stage["units"][i % stage["units"].size()]) + elite_bonus,
			"type": "ranged" if i % 3 == 1 else "melee"
		}
		enemy["rarity"] = str(
			stage.get("rarity", ["common", "uncommon", "rare"][mini(stage_index, 2)])
		)
		# Original elemental previews mirror the active campaign battle roster.
		if stage_index >= 1 and i in [2, 5]:
			enemy["element"] = "fire" if i == 2 else "frost"
		if stage_index >= 2 and i in [3, 6]:
			enemy["element"] = "poison" if i == 3 else "lightning"
		if stage.has("enemy_elements"):
			enemy.erase("element")
			if enemy_elements.has(i):
				enemy["element"] = enemy_elements[i]
		if stage.has("biome"):
			enemy["category"] = str(stage["biome"])
		enemies.append(enemy)
	return enemies


func start_arena(state, tier: int) -> bool:
	# Exhibition bouts mirror start() but trade stage progression for a purse.
	if not state.deck_ready() or tier < 0 or tier >= DATA.ARENA_BOUTS.size():
		return false
	rng = state.rng
	game_state = state
	player_hero = _make_card(state.modified_card(DATA.HERO))
	player_roster = [player_hero]
	for id in state.selected:
		player_roster.append(_make_card(state.modified_card(state.unit_by_id(id))))
	var bout: Dictionary = DATA.ARENA_BOUTS[tier]
	var base_strength := [6, 5, 7, 5, 6, 4, 7, 5]
	enemy_hero = _make_card(
		{
			"portrait": "hollow",
			"name": str(bout["hero"]),
			"strength": 12 + tier * 4,
			"type": "melee",
			"rarity": "rare"
		}
	)
	enemy_roster = [enemy_hero]
	for i in range(8):
		var enemy := {
			"portrait": "hollow",
			"name": "Circuit Fighter %d" % (i + 1),
			"strength": base_strength[i] + int(bout["modifier"]),
			"type": "ranged" if i % 3 == 1 else "melee"
		}
		enemy["rarity"] = ["common", "uncommon", "rare"][mini(tier, 2)]
		# Elements join the circuit as the tiers get harder.
		if tier >= 1 and i == 2:
			enemy["element"] = "fire"
		if tier >= 2 and i == 5:
			enemy["element"] = "frost"
		enemy_roster.append(_make_card(enemy))
	_deploy(player_roster, enemy_roster)
	log_lines = ["The circuit bell rings. Six on six, three in reserve."]
	history.append_array(log_lines)
	return true


func start_dungeon(state, dungeon_id: String, room_index: int) -> bool:
	if not state.deck_ready() or not state.can_enter_dungeon(dungeon_id, room_index):
		return false
	var wing: Dictionary = {}
	for candidate in DATA.DUNGEON_WINGS:
		if str(candidate.get("id", "")) == dungeon_id:
			wing = candidate
			break
	if wing.is_empty() or room_index < 0 or room_index >= DATA.DUNGEON_ROOMS.size():
		return false
	var room: Dictionary = DATA.DUNGEON_ROOMS[room_index]
	rng = state.rng
	game_state = state
	player_hero = _make_card(state.modified_card(DATA.HERO))
	player_roster = [player_hero]
	for id in state.selected:
		player_roster.append(_make_card(state.modified_card(state.unit_by_id(id))))
	var hero_name := str(wing["boss"])
	if room_index == 0:
		hero_name = str(wing["guardian"])
	elif room_index == 1:
		hero_name = str(wing["elite"])
	enemy_hero = _make_card(
		{
			"portrait": "hollow",
			"name": hero_name,
			"strength": int(room["hero"]),
			"type": "melee",
			"element": str(wing["element"]),
			"rarity": str(room["rarity"])
		}
	)
	enemy_roster = [enemy_hero]
	var rarity_by_room := ["common", "uncommon", "rare"]
	var enemy_strengths: Array = room["units"]
	for i in range(8):
		var enemy := {
			"portrait": "hollow",
			"name": "%s %d" % [str(wing["foes"]), i + 1],
			"strength": int(enemy_strengths[i % enemy_strengths.size()]),
			"type": "ranged" if i % 3 == 1 else "melee",
			"element": str(wing["element"]),
			"rarity": rarity_by_room[room_index]
		}
		enemy_roster.append(_make_card(enemy))
	_deploy(player_roster, enemy_roster)
	var entry_log := (
		"%s · %s opens. Clear the previous room to descend."
		% [str(wing["name"]), str(room["name"])]
	)
	log_lines = [entry_log]
	history.append_array(log_lines)
	return true


func _deploy(player: Array, enemy: Array) -> void:
	# Six cards take the field; the hero ANCHORS the back-left slot (slot 3)
	# and the last three units wait in reserve. Rosters are [hero, u0..u7].
	player_field = [player[1], player[2], player[3], player[0], player[4], player[5]]
	player_reserve = [player[6], player[7], player[8]]
	enemy_field = [enemy[1], enemy[2], enemy[3], enemy[0], enemy[4], enemy[5]]
	enemy_reserve = [enemy[6], enemy[7], enemy[8]]
	result = ""
	selected = -1
	fx_events.clear()
	fx_seq = 0
	log_lines.clear()
	history.clear()


func _make_card(source: Dictionary) -> Dictionary:
	var card := source.duplicate(true)
	card["max_strength"] = int(card["strength"])
	card["effects"] = {}
	card["effect_power"] = {}
	card["skill_level"] = clampi(int(card.get("skill_level", 0)), 0, DATA.CARD_SKILL_MAX_LEVEL)
	# Merge source-carried fx with the equipment fx granted to this card.
	var fx := {}
	if source.get("fx") is Dictionary:
		for key in source["fx"]:
			fx[key] = source["fx"][key]
	if game_state != null and source.has("id"):
		var granted: Dictionary = game_state.equipment_fx(str(source["id"]))
		for key in granted:
			if granted[key] is Array:
				var merged: Array = []
				if fx.get(key) is Array:
					merged = (fx[key] as Array).duplicate()
				for entry in granted[key]:
					if not merged.has(entry):
						merged.append(entry)
				fx[key] = merged
			else:
				fx[key] = int(fx.get(key, 0)) + int(granted[key])
	card["fx"] = fx
	card["shield"] = int(fx.get("shield", 0))
	return card


func _hurt(
	target: Dictionary, amount: int, ignore_protect: bool = false, triggered_abilities: Array = []
) -> int:
	# Applies equipment PROTECTION and the SHIELD pool, then HP damage.
	# Returns the total damage consumed (shield absorbed + HP lost).
	# The optional keys describe defenses that changed this committed hit;
	# collecting them never affects the combat calculation.
	if amount <= 0:
		return 0
	var raw_amount := amount
	var protect := int(target.get("fx", {}).get("protect", 0))
	if protect > 0 and ignore_protect:
		if not triggered_abilities.has("piercing"):
			triggered_abilities.append("piercing")
	elif protect > 0:
		amount = int(floor(float(amount) * (100.0 - float(mini(protect, 100))) / 100.0))
		if amount < raw_amount and not triggered_abilities.has("protect"):
			triggered_abilities.append("protect")
		if amount <= 0:
			return 0
	var absorbed := 0
	var shield := int(target.get("shield", 0))
	if shield > 0:
		absorbed = mini(shield, amount)
		target["shield"] = shield - absorbed
		amount -= absorbed
		if absorbed > 0 and not triggered_abilities.has("shield"):
			triggered_abilities.append("shield")
	var hp := int(target.get("strength", 0))
	var lost := mini(hp, amount)
	target["strength"] = maxi(0, hp - amount)
	return absorbed + lost


# --- introspection -----------------------------------------------------------


func player_card(slot: int) -> Dictionary:
	if slot < 0 or slot >= FIELD_SIZE or player_field[slot] == null:
		return {}
	return player_field[slot]


func enemy_card(slot: int) -> Dictionary:
	if slot < 0 or slot >= FIELD_SIZE or enemy_field[slot] == null:
		return {}
	return enemy_field[slot]


func alive_player_slots() -> Array:
	var out: Array = []
	for slot in range(FIELD_SIZE):
		if player_field[slot] != null and int(player_field[slot]["strength"]) > 0:
			out.append(slot)
	return out


func alive_enemy_slots() -> Array:
	var out: Array = []
	for slot in range(FIELD_SIZE):
		if enemy_field[slot] != null and int(enemy_field[slot]["strength"]) > 0:
			out.append(slot)
	return out


func player_alive_total() -> int:
	return alive_player_slots().size() + player_reserve.size()


func enemy_alive_total() -> int:
	return alive_enemy_slots().size() + enemy_reserve.size()


func is_frozen(card: Dictionary) -> bool:
	return not card.is_empty() and int(card.get("effects", {}).get("frost", 0)) > 0


func first_alive(side: String) -> Dictionary:
	# First living field card in slot order (presentation helper).
	var field: Array = player_field if side == "player" else enemy_field
	for card in field:
		if card != null and int(card["strength"]) > 0:
			return card
	return {}


# --- player actions (no buttons: card press -> enemy card press) -------------


func select_player(slot: int) -> bool:
	# Pressing your own field card readies it as the attacker.
	if result != "" or slot < 0 or slot >= FIELD_SIZE:
		return false
	var card := player_card(slot)
	if card.is_empty():
		return false
	if is_frozen(card):
		log_lines.clear()
		log_lines.append("%s is frozen solid and cannot act." % str(card["name"]))
		history.append_array(log_lines)
		return false
	selected = slot
	log_lines.clear()
	log_lines.append("%s readies. Pick an enemy card." % str(card["name"]))
	return true


func clear_selection() -> void:
	selected = -1


func attack_target(slot: int) -> bool:
	# Pressing an enemy field card commits the exchange, then the enemy acts.
	if result != "" or selected < 0 or slot < 0 or slot >= FIELD_SIZE:
		return false
	var attacker := player_card(selected)
	var defender := enemy_card(slot)
	if attacker.is_empty() or defender.is_empty():
		return false
	var attacker_slot := selected
	selected = -1
	log_lines.clear()
	if not _take_action(attacker, "player", attacker_slot):
		_finish_turn()
		return true
	_strike(attacker, defender, "player", attacker_slot, slot)
	_resolve_deaths()
	_finish_turn()
	return true


func _finish_turn() -> void:
	if result == "":
		_enemy_turn()
	if result != "":
		log_lines.append("Victory." if result == "victory" else "Defeat.")
	history.append_array(log_lines)
	while history.size() > MAX_HISTORY:
		history.pop_front()


# --- enemy turn --------------------------------------------------------------


func _enemy_turn() -> void:
	var e_slots := alive_enemy_slots()
	if e_slots.is_empty():
		return
	var attacker_slot := int(e_slots[rng.randi_range(0, e_slots.size() - 1)])
	var attacker: Dictionary = enemy_field[attacker_slot]
	if not _take_action(attacker, "enemy", attacker_slot):
		return
	var p_slots := alive_player_slots()
	if p_slots.is_empty():
		return
	# Equipment (CHALLENGE set): TAUNT cards force the enemy's answer.
	var taunters: Array = []
	for p_slot in p_slots:
		if int(player_card(p_slot).get("fx", {}).get("taunt", 0)) > 0:
			taunters.append(p_slot)
	var target_pool: Array = taunters if taunters.size() > 0 else p_slots
	var target_slot := int(target_pool[rng.randi_range(0, target_pool.size() - 1)])
	if not taunters.is_empty():
		_emit_ability_fx("taunt", "player", target_slot, 0, "enemy", attacker_slot)
	_strike(attacker, player_card(target_slot), "enemy", attacker_slot, target_slot)
	_resolve_deaths()


# --- shared action machinery -------------------------------------------------


func _take_action(actor: Dictionary, side: String, slot: int) -> bool:
	# Ticks the acting card's statuses/passives. False = it cannot act
	# (it died to its own effects, or it is frozen).
	var silenced := int(actor.get("effects", {}).get("lightning", 0)) > 0
	var frozen := _tick_effects(actor, side, slot)
	_resolve_deaths()
	if result != "":
		return false
	if int(actor["strength"]) <= 0:
		return false
	_apply_passive(actor, silenced, side, slot)
	if frozen:
		log_lines.append("%s is frozen and misses the turn." % str(actor["name"]))
		return false
	return true


func _tick_effects(card: Dictionary, side: String, slot: int) -> bool:
	var effects: Dictionary = card["effects"]
	var fx: Dictionary = card.get("fx", {})
	var effect_power: Dictionary = card.get("effect_power", {})
	# Equipment (PURGE set): CLEANSE purges burn and poison at turn start.
	if bool(fx.get("cleanse", false)):
		var cleanse_cued := false
		for cleanse_element in ["fire", "poison"]:
			if int(effects.get(cleanse_element, 0)) > 0:
				effects.erase(cleanse_element)
				effect_power.erase(cleanse_element)
				log_lines.append("%s's ward purges the %s." % [str(card["name"]), cleanse_element])
				var cleanse_data := {"slot": slot, "suppress_generic": true}
				if not cleanse_cued:
					cleanse_data["ability"] = "cleanse"
					cleanse_cued = true
				_emit_fx(side, "break", 0, cleanse_element, cleanse_data)
	for element in ["fire", "poison"]:
		if int(effects.get(element, 0)) > 0:
			var dot_damage := (
				DOT_DAMAGE
				+ int(effect_power.get(element, 0)) * DATA.CARD_SKILL_DOT_DAMAGE_PER_LEVEL
			)
			card["strength"] = maxi(0, int(card["strength"]) - dot_damage)
			log_lines.append("%s takes %d %s damage." % [card["name"], dot_damage, element])
			_emit_fx(
				side,
				"damage",
				dot_damage,
				element,
				{"slot": slot, "ability": _element_ability(element)}
			)
			var remaining := _decrement_effect(effects, element)
			_emit_fx(side, "decay", remaining, element, {"slot": slot})
			if remaining <= 0:
				effect_power.erase(element)
				_emit_fx(side, "break", 0, element, {"slot": slot})
	var frozen := int(effects.get("frost", 0)) > 0
	if frozen:
		var frost_left := _decrement_effect(effects, "frost")
		_emit_fx(side, "decay", frost_left, "frost", {"slot": slot})
		if frost_left <= 0:
			effect_power.erase("frost")
			_emit_fx(side, "break", 0, "frost", {"slot": slot})
	# Capture silence before ticking, so its last turn still suppresses passives.
	if int(effects.get("lightning", 0)) > 0:
		var spark_left := _decrement_effect(effects, "lightning")
		_emit_fx(side, "decay", spark_left, "lightning", {"slot": slot})
		if spark_left <= 0:
			effect_power.erase("lightning")
			_emit_fx(side, "break", 0, "lightning", {"slot": slot})
	# Equipment: REGEN restores Strength at the start of the card's turn.
	var regen := int(fx.get("regen", 0))
	if regen > 0 and int(card["strength"]) > 0:
		var before := int(card["strength"])
		var cap := int(card.get("max_strength", card["strength"]))
		card["strength"] = mini(cap, before + regen)
		if int(card["strength"]) > before:
			var gained := int(card["strength"]) - before
			log_lines.append("%s regenerates %d Strength." % [str(card["name"]), gained])
			_emit_fx(side, "heal", gained, "", {"slot": slot, "ability": "regen"})
	return frozen


func _apply_passive(card: Dictionary, silenced: bool, side: String = "", slot: int = -1) -> void:
	if silenced:
		if card.has("passive"):
			log_lines.append("%s is silenced." % card["name"])
		return
	if card.get("passive", "") == "regenerate":
		var regen_amount := DATA.CARD_SKILL_BASE_REGEN + int(card.get("skill_level", 0))
		var old_strength := int(card["strength"])
		card["strength"] = mini(int(card["max_strength"]), old_strength + regen_amount)
		if int(card["strength"]) > old_strength:
			var gained := int(card["strength"]) - old_strength
			log_lines.append("%s restores %d Strength." % [card["name"], gained])
			if side in ["player", "enemy"] and slot >= 0 and slot < FIELD_SIZE:
				_emit_fx(side, "heal", gained, "", {"slot": slot, "ability": "regenerate"})


func _decrement_effect(effects: Dictionary, element: String) -> int:
	var remaining := int(effects.get(element, 0)) - 1
	if remaining <= 0:
		effects.erase(element)
		return 0
	effects[element] = remaining
	return remaining


# --- the strike (HP-only melee trade) ---------------------------------------


func _strike_another(
	defender_side: String,
	defender_slot: int,
	damage: int,
	shout: String,
	element: String,
	pierce: bool,
	source_slot: int,
	ability: String
) -> bool:
	# Arc/crush damage to a random other living foe on the defender's side.
	if damage <= 0:
		return false
	var side_field: Array = enemy_field if defender_side == "enemy" else player_field
	var victims: Array = []
	for other_slot in range(FIELD_SIZE):
		if other_slot == defender_slot or other_slot >= side_field.size():
			continue
		var other = side_field[other_slot]
		if other is Dictionary and int(other.get("strength", 0)) > 0:
			victims.append(other_slot)
	if victims.is_empty():
		return false
	var victim_slot: int = victims[rng.randi() % victims.size()]
	var victim: Dictionary = side_field[victim_slot]
	var triggered_abilities: Array = []
	_hurt(victim, damage, pierce, triggered_abilities)
	log_lines.append("%s %s for %d." % [shout, str(victim["name"]), damage])
	var event_data := {
		"slot": victim_slot,
		"attacker_slot": source_slot,
		"ranged": ability == "chain",
		"element": element,
		"ability": ability
	}
	_emit_fx(defender_side, "damage", damage, element, event_data)
	var source_side := "player" if defender_side == "enemy" else "enemy"
	for triggered in triggered_abilities:
		_emit_ability_fx(
			str(triggered), defender_side, victim_slot, damage, source_side, source_slot
		)
	return true


func _strike(
	attacker: Dictionary,
	defender: Dictionary,
	attacker_side: String,
	attacker_slot: int,
	defender_slot: int
) -> void:
	var defender_side := "enemy" if attacker_side == "player" else "player"
	var a_fx: Dictionary = attacker.get("fx", {})
	var d_fx: Dictionary = defender.get("fx", {})
	# Equipment (GHOSTWALK set): STEALTH slips the card's first strike once.
	if not bool(defender.get("stealth_spent", false)) and int(d_fx.get("stealth", 0)) > 0:
		defender["stealth_spent"] = true
		log_lines.append(
			"%s slips into shadow — the strike passes through." % str(defender["name"])
		)
		_emit_fx(
			defender_side,
			"evade",
			0,
			"",
			{"slot": defender_slot, "attacker_slot": attacker_slot, "ability": "stealth"}
		)
		return
	var attack := int(attacker["strength"])
	var attacker_abilities: Array = []
	var defender_abilities: Array = []
	# Equipment (BDe-style): CRIT chance doubles the blow.
	var crit := int(a_fx.get("crit", 0))
	if crit > 0 and rng.randf() * 100.0 < float(crit):
		attack *= 2
		attacker_abilities.append("crit")
		log_lines.append("%s lands a CRITICAL blow." % str(attacker["name"]))
	# Equipment (WARHUNT set): SAVAGE frenzy adds damage below half Strength.
	var savage := int(a_fx.get("savage", 0))
	if savage > 0:
		var savage_cap := int(attacker.get("max_strength", attacker["strength"]))
		if savage_cap > 0 and int(attacker["strength"]) * 2 < savage_cap:
			attack += int(floor(float(attack) * float(savage) / 100.0))
			attacker_abilities.append("savage")
			log_lines.append("%s flies into a FRENZY." % str(attacker["name"]))
	# Equipment (SOULREAP set): REAPER adds damage against weak foes.
	var reaper := int(a_fx.get("reaper", 0))
	if reaper > 0:
		var reaper_max := int(defender.get("max_strength", defender["strength"]))
		if reaper_max > 0 and int(defender["strength"]) * 10 <= reaper_max * 3:
			attack += int(floor(float(attack) * float(reaper) / 100.0))
			attacker_abilities.append("reaper")
			log_lines.append("%s reads the killing wound." % str(attacker["name"]))
	var contact := str(attacker.get("type", "")) == "melee"
	# Equipment: EVADE sidesteps the strike entirely — no damage, no counter.
	var evade := int(d_fx.get("evade", 0))
	if evade > 0 and rng.randf() * 100.0 < float(evade):
		log_lines.append("%s evades the strike." % str(defender["name"]))
		_emit_fx(
			defender_side,
			"evade",
			0,
			"",
			{"slot": defender_slot, "attacker_slot": attacker_slot, "ability": "evade"}
		)
		return
	# Equipment (NULLIFY set): DISPEL shatters the defender's shield first.
	if bool(a_fx.get("dispel", false)) and int(defender.get("shield", 0)) > 0:
		log_lines.append("%s's ward is unmade." % str(defender["name"]))
		defender["shield"] = 0
		defender_abilities.append("dispel")
	var pre_defender := int(defender["strength"])
	var hit_abilities: Array = []
	var hit := _hurt(defender, attack, bool(a_fx.get("piercing", false)), hit_abilities)
	# Melee contact: the defender strikes back with its PRE-hit HP even as it
	# falls — only a FROZEN card cannot counter.
	var counter := 0
	var counter_abilities: Array = []
	if contact and not is_frozen(defender):
		counter = pre_defender
		_hurt(attacker, counter, false, counter_abilities)
	var side_word := "Your" if attacker_side == "player" else "Enemy"
	var suffix := " · %d counter" % counter if counter > 0 else ""
	log_lines.append(
		"%s %s hits %s for %d%s" % [side_word, attacker["name"], defender["name"], attack, suffix]
	)
	_emit_fx(
		defender_side,
		"damage",
		attack,
		"",
		{
			"slot": defender_slot,
			"attacker_slot": attacker_slot,
			"ranged": not contact,
			"element": str(attacker.get("element", ""))
		}
	)
	if counter > 0:
		_emit_fx(
			attacker_side,
			"damage",
			counter,
			"",
			{"slot": attacker_slot, "attacker_slot": defender_slot, "ranged": false, "element": ""}
		)
	for ability in attacker_abilities:
		_emit_ability_fx(
			str(ability), attacker_side, attacker_slot, attack, defender_side, defender_slot
		)
	for ability in defender_abilities + hit_abilities:
		_emit_ability_fx(
			str(ability), defender_side, defender_slot, attack, attacker_side, attacker_slot
		)
	for ability in counter_abilities:
		_emit_ability_fx(
			str(ability), attacker_side, attacker_slot, counter, defender_side, defender_slot
		)
	# Equipment: THORNS bite back when the defender is struck.
	var thorns := int(d_fx.get("thorns", 0))
	if thorns > 0 and attack > 0:
		var thorn_abilities: Array = []
		_hurt(attacker, thorns, false, thorn_abilities)
		log_lines.append(
			"%s's thorns wound %s for %d." % [str(defender["name"]), str(attacker["name"]), thorns]
		)
		_emit_ability_fx(
			"thorns", attacker_side, attacker_slot, thorns, defender_side, defender_slot
		)
		for ability in thorn_abilities:
			_emit_ability_fx(
				str(ability), attacker_side, attacker_slot, thorns, defender_side, defender_slot
			)
	# Equipment: LIFESTEAL returns part of the blow as Strength.
	var lifesteal := int(a_fx.get("lifesteal", 0))
	if lifesteal > 0 and hit > 0:
		var heal := int(floor(float(hit) * float(lifesteal) / 100.0))
		if heal > 0:
			var before := int(attacker["strength"])
			var cap := int(attacker.get("max_strength", attacker["strength"]))
			attacker["strength"] = mini(cap, before + heal)
			if int(attacker["strength"]) > before:
				var gained := int(attacker["strength"]) - before
				log_lines.append("%s siphons %d Strength." % [str(attacker["name"]), gained])
				_emit_fx(
					attacker_side,
					"heal",
					gained,
					"",
					{"slot": attacker_slot, "ability": "lifesteal"}
				)
	# Equipment (CHAINVOLT set): CHAIN arcs a portion of the blow to
	# another living foe on the defender's side.
	var chain := int(a_fx.get("chain", 0))
	if chain > 0 and attack > 0:
		_strike_another(
			defender_side,
			defender_slot,
			int(floor(float(attack) * float(chain) / 100.0)),
			"Lightning arcs to",
			"lightning",
			bool(a_fx.get("piercing", false)),
			attacker_slot,
			"chain"
		)
	# Equipment (ONSLAUGHT set): TRAMPLE carries the killing excess onward.
	var trample := int(a_fx.get("trample", 0))
	if trample > 0 and int(defender["strength"]) <= 0 and attack > pre_defender:
		var crush := int(floor(float(attack - pre_defender) * float(trample) / 100.0))
		_strike_another(
			defender_side,
			defender_slot,
			crush,
			"The charge crushes",
			"",
			bool(a_fx.get("piercing", false)),
			attacker_slot,
			"trample"
		)
	# An attack carries its element even if its attacker died to the counter.
	if int(defender["strength"]) > 0:
		_apply_element(
			defender,
			str(attacker.get("element", "")),
			defender_side,
			defender_slot,
			int(attacker.get("skill_level", 0))
		)
		# Set abilities: equipped sets may also carry their own element
		# (BDe Set_Fire / Set_Toxic / Set_Shock badges) on every strike.
		for set_element in a_fx.get("strike_elements", []):
			if str(set_element) != str(attacker.get("element", "")):
				_apply_element(defender, str(set_element), defender_side, defender_slot)


func _element_ability(element: String) -> String:
	match element:
		"fire":
			return "scorch"
		"frost":
			return "deep_chill"
		"poison":
			return "venom"
		"lightning":
			return "surge"
	return ""


func _apply_element(
	defender: Dictionary, element: String, side: String, slot: int, skill_level: int = 0
) -> void:
	if not ELEMENTS.has(element):
		return
	if defender.get("element", "") == element:
		log_lines.append("%s is immune to %s." % [defender["name"], element])
		return
	var rank := clampi(skill_level, 0, DATA.CARD_SKILL_MAX_LEVEL)
	var duration := DOT_TURNS
	if element == "frost":
		duration = FROST_TURNS + rank
	elif element == "lightning":
		duration = LIGHTNING_TURNS + rank
	var effects: Dictionary = defender["effects"]
	var effect_power: Dictionary = defender.get("effect_power", {})
	# Reapplication refreshes rather than stacks; the latest hit sets the
	# skill strength carried by its ongoing status.
	effects[element] = duration
	effect_power[element] = rank
	log_lines.append(
		(
			"%s suffers %s for %d turn%s."
			% [defender["name"], element, duration, "" if duration == 1 else "s"]
		)
	)
	_emit_fx(
		side, "status", duration, element, {"slot": slot, "ability": _element_ability(element)}
	)


func _emit_fx(
	side: String, kind: String, amount: int, element: String, data: Dictionary = {}
) -> void:
	fx_seq += 1
	var event := {"seq": fx_seq, "side": side, "kind": kind, "amount": amount, "element": element}
	if not data.is_empty():
		event["data"] = data
	fx_events.append(event)
	while fx_events.size() > MAX_FX_EVENTS:
		fx_events.pop_front()


func _emit_ability_fx(
	ability: String,
	side: String,
	slot: int,
	amount: int = 0,
	source_side: String = "",
	source_slot: int = -1
) -> void:
	# Abilities emit a separate committed cue so several procs on one hit stay
	# distinct and can each be anchored to the card they affect.
	var data := {"slot": slot, "ability": ability}
	if source_side != "":
		data["source_side"] = source_side
	if source_slot >= 0:
		data["source_slot"] = source_slot
	_emit_fx(side, "ability", amount, "", data)


# --- deaths, reserves, result ------------------------------------------------


func _resolve_deaths() -> void:
	_try_revive("player")
	_try_revive("enemy")
	_fill_side("player")
	_fill_side("enemy")
	if result == "":
		if alive_player_slots().size() + player_reserve.size() == 0:
			result = "defeat"
		elif alive_enemy_slots().size() + enemy_reserve.size() == 0:
			result = "victory"


func _try_revive(side: String) -> void:
	# Equipment (SECONDWIND set): RESURRECT lifts the fallen once per
	# battle, at the set's percentage of max Strength, before reserves fill.
	var field: Array = player_field if side == "player" else enemy_field
	for slot in range(FIELD_SIZE):
		var card = field[slot]
		if card == null or int(card.get("strength", 0)) > 0:
			continue
		var fx: Dictionary = card.get("fx", {})
		var resurrect := int(fx.get("resurrect", 0))
		if resurrect <= 0 or bool(card.get("resurrect_spent", false)):
			continue
		card["resurrect_spent"] = true
		var cap := int(card.get("max_strength", card.get("strength", 1)))
		card["strength"] = maxi(1, int(floor(float(cap) * float(resurrect) / 100.0)))
		log_lines.append(
			(
				"%s refuses to stay down — %d Strength restored."
				% [str(card["name"]), int(card["strength"])]
			)
		)
		_emit_fx(side, "heal", int(card["strength"]), "", {"slot": slot, "ability": "resurrect"})


func _fill_side(side: String) -> void:
	var field: Array = player_field if side == "player" else enemy_field
	var reserve: Array = player_reserve if side == "player" else enemy_reserve
	# Up to RESERVE_SIZE+1 passes: a spent (0 HP) reserve card that fills a
	# gap is itself dead and must keep cascading until the side is stable.
	for _pass in range(RESERVE_SIZE + 1):
		var changed := false
		for slot in range(FIELD_SIZE):
			var card = field[slot]
			if card == null or int(card["strength"]) > 0:
				continue
			changed = true
			_emit_fx(
				side, "fall", 0, "", {"slot": slot, "rarity": str(card.get("rarity", "common"))}
			)
			field[slot] = null
			if reserve.is_empty():
				# Equipment (WARHOST set): SUMMON raises a hollow ally once
				# per summoner when the line would otherwise break.
				var summoned := false
				for ally in field:
					if (
						ally is Dictionary
						and int(ally.get("strength", 0)) > 0
						and not bool(ally.get("summon_spent", false))
						and int(ally.get("fx", {}).get("summon", 0)) > 0
					):
						ally["summon_spent"] = true
						var token_strength := int(ally["fx"]["summon"])
						field[slot] = {
							"name": "Hollow Sentinel",
							"type": "melee",
							"strength": token_strength,
							"max_strength": token_strength,
							"rarity": "common",
							"effects": {},
							"fx": {}
						}
						log_lines.append(
							"%s beats the war drum — a Hollow Sentinel rises." % [str(ally["name"])]
						)
						_emit_fx(
							side, "summon", token_strength, "", {"slot": slot, "ability": "summon"}
						)
						summoned = true
						break
				if summoned:
					continue
				log_lines.append("%s falls." % str(card["name"]))
				continue
			# The reserve answer is RANDOM: any waiting card may take the gap.
			var pick := rng.randi_range(0, reserve.size() - 1)
			var next_card: Dictionary = reserve.pop_at(pick)
			field[slot] = next_card
			log_lines.append("%s falls. %s fills in." % [str(card["name"]), str(next_card["name"])])
		if not changed:
			break
