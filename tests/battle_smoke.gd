extends SceneTree

var failures := 0

const GAME = preload("res://scripts/game_state.gd")
const BATTLE = preload("res://scripts/battle.gd")

# Run after importing: godot --headless --path . --script res://tests/battle_smoke.gd
# Pass-10 rules: six field cards + three reserves per side, HP-only melee
# trades, ranged free shots, frozen cards cannot counter, zero buttons.
func _initialize() -> void:
	var game = GAME.new()
	var battle = BATTLE.new()
	_check(game.deck_ready(), "starter deck has eight units")
	_check(battle.start(game, 0), "valid battle starts")
	var noncombat_stage := -1
	for stage_index in range(GAME.STAGES.size()):
		if str(GAME.STAGES[stage_index].get("kind", "battle")) not in ["battle", "elite", "boss"]:
			noncombat_stage = stage_index
			break
	_check(noncombat_stage >= 0 and not battle.start(game, noncombat_stage),
			"travel and event nodes are not entered as battles")
	_check(battle.player_field.size() == 6 and battle.player_reserve.size() == 3,
			"six cards on the field, three in reserve")
	_check(battle.enemy_field.size() == 6 and battle.enemy_reserve.size() == 3,
			"the enemy mirrors six plus three")
	_check(battle.player_roster.size() == 9 and battle.enemy_roster.size() == 9,
			"nine cards per side (hero + eight units)")
	_check(str(battle.player_field[3]["id"]) == str(GAME.HERO["id"]),
			"the hero anchors the back-left slot")
	var elite_preview: Array = battle.campaign_enemy_sources(2)
	_check(elite_preview.size() == 9, "pre-battle inspection lists the leader and all eight enemies")
	var preview_leader: Dictionary = elite_preview[0]
	_check(str(preview_leader["name"]) == "Court Revenant" and int(preview_leader["strength"]) == 20,
			"elite preview includes the named leader and Strength bonus")
	_check(battle.start(game, 2), "elite route node starts")
	_check(str(battle.enemy_roster[0]["name"]) == str(preview_leader["name"]),
			"the battle uses the same leader shown in its preview")
	_check(int(battle.enemy_roster[0]["strength"]) == 20, "elite route applies its declared +2 leader Strength")
	_check(int(battle.enemy_roster[1]["strength"]) == int(GAME.STAGES[2]["units"][0]) + 2,
			"elite bonus also strengthens the supporting lineup")
	_check(str(battle.enemy_roster[1]["name"]) == str(elite_preview[1]["name"])
			and int(battle.enemy_roster[1]["strength"]) == int(elite_preview[1]["strength"]),
			"enemy roster details match the pre-battle preview")
	var drowned_ford_index: int = game.campaign_stage_index("city_boss")
	_check(battle.start(game, drowned_ford_index), "Drowned Ford stage starts by its stable ID")
	_check(battle.enemy_roster[3].get("element") == "frost"
			and battle.enemy_roster[4].get("element") == "poison"
			and battle.enemy_roster[7].get("element") == "lightning",
			"Drowned Ford keeps its configured frost, poison, and lightning lineup")
	var ember_vault_index: int = game.campaign_stage_index("wasteland_entry")
	_check(battle.start(game, ember_vault_index), "Ember Vault stage starts by its stable ID")
	_check(battle.enemy_roster[3].get("element") == "fire"
			and battle.enemy_roster[4].get("element") == "fire"
			and battle.enemy_roster[6].get("element") == "frost"
			and battle.enemy_roster[7].get("element") == "poison",
			"Ember Vault retains its saved elemental lineup")
	var abyss_boss_index: int = game.campaign_stage_index("abyss_boss")
	_check(abyss_boss_index == GAME.STAGES.size() - 1 and battle.start(game, abyss_boss_index),
			"the final guardian starts by its stable campaign ID without rarity overflow")
	_check(battle.enemy_roster[3].get("element") == "fire"
			and battle.enemy_roster[6].get("element") == "frost"
			and battle.enemy_roster[7].get("element") == "poison",
			"the final guardian follows its configured elemental lineup")
	_check(battle.start(game, 0), "reset to opening stage")

	# --- the HP-only strike model ------------------------------------------
	var melee = {"name": "Melee", "type": "melee", "strength": 8}
	var target = {"name": "Target", "type": "melee", "strength": 5}
	battle._strike(melee, target, "player", 0, 0)
	_check(melee["strength"] == 3 and target["strength"] == 0,
			"melee trades: each side loses the opponent's pre-hit HP")
	var heavy = battle._make_card({"name": "Heavy", "type": "melee", "strength": 100})
	var light = battle._make_card({"name": "Light", "type": "melee", "strength": 50})
	battle._strike(heavy, light, "player", 0, 0)
	_check(light["strength"] == 0 and heavy["strength"] == 50,
			"100 vs 50 leaves the defender dead and the attacker at 50")
	var ranged = {"name": "Ranged", "type": "ranged", "strength": 8}
	target = {"name": "Target", "type": "melee", "strength": 5}
	battle._strike(ranged, target, "player", 0, 0)
	_check(ranged["strength"] == 8 and target["strength"] == 0,
			"ranged does not receive retaliation")
	var frozen_target = battle._make_card({"name": "Frozen", "type": "melee", "strength": 5})
	frozen_target["effects"]["frost"] = 1
	var puncher = battle._make_card({"name": "Puncher", "type": "melee", "strength": 8})
	battle._strike(puncher, frozen_target, "player", 0, 0)
	_check(frozen_target["strength"] == 0 and puncher["strength"] == 8,
			"a frozen card cannot counter a melee hit")

	# --- statuses and passives ----------------------------------------------
	var elemental = battle._make_card({"name": "Frost card", "type": "ranged", "strength": 12, "element": "frost"})
	battle._apply_element(elemental, "frost", "player", 0)
	_check(elemental["effects"].is_empty(), "matching element grants immunity")
	battle._apply_element(elemental, "fire", "player", 0)
	_check(elemental["effects"]["fire"] == 2, "fire applies for two turns")
	battle._tick_effects(elemental, "player", 0)
	_check(elemental["strength"] == 10 and elemental["effects"]["fire"] == 1, "fire deals HP damage")
	battle._tick_effects(elemental, "player", 0)
	_check(elemental["strength"] == 8 and not elemental["effects"].has("fire"), "fire expires")
	battle._apply_element(elemental, "poison", "player", 0)
	battle._apply_element(elemental, "poison", "player", 0)
	_check(elemental["effects"]["poison"] == 2, "reapplication refreshes without stacking")
	battle._apply_element(elemental, "lightning", "player", 0)
	_check(elemental["effects"]["lightning"] == 2, "lightning silence is tracked")
	var healer = battle._make_card({"name": "Healer", "type": "melee", "strength": 10, "passive": "regenerate"})
	healer["strength"] = 5
	battle._apply_passive(healer, true)
	_check(healer["strength"] == 5, "silence suppresses regeneration")
	battle._apply_passive(healer, false)
	_check(healer["strength"] == 6, "regeneration restores HP")
	healer["strength"] = 10
	battle._apply_passive(healer, false)
	_check(healer["strength"] == 10, "regeneration cannot exceed maximum")
	var frozen_card = battle._make_card({"name": "Frozen", "type": "melee", "strength": 9})
	battle._apply_element(frozen_card, "frost", "player", 0)
	_check(battle._tick_effects(frozen_card, "player", 0), "frost skips the next action")
	_check(not battle._tick_effects(frozen_card, "player", 0), "frost expires after one action")

	# --- the click flow: press a card, press an enemy card -------------------
	_check(battle.start(game, 0), "fresh battle for the click flow")
	_check(battle.selected == -1, "nothing is selected at battle start")
	_check(battle.select_player(0), "pressing a field card readies it")
	_check(battle.selected == 0, "the selection is remembered")
	var enemy_hp_before := _roster_hp(battle.enemy_roster)
	var hist: int = battle.history.size()
	_check(battle.attack_target(0), "pressing an enemy card commits the strike")
	_check(battle.selected == -1, "the selection clears after the exchange")
	_check(battle.history.size() > hist, "the exchange is logged into history")
	_check(_roster_hp(battle.enemy_roster) < enemy_hp_before, "the enemy side loses HP")
	_check(not battle.attack_target(1), "no selection means no strike")
	battle.player_field[0]["effects"]["frost"] = 1
	_check(not battle.select_player(0), "a frozen card cannot be readied")
	_check(str(battle.log_lines[0]).find("frozen") >= 0, "the frozen rejection is explained")
	battle.player_field[0]["effects"].erase("frost")
	_check(battle.select_player(0), "a thawed card can be readied again")
	battle.clear_selection()
	_check(battle.selected == -1, "clearing the selection empties the aim")

	# --- reserves: a random waiting card fills a fallen slot -----------------
	_check(battle.start(game, 0), "fresh battle for reserve fills")
	var waiting: Array = battle.player_reserve.duplicate(true)
	_check(waiting.size() == 3, "three cards wait in reserve")
	battle.player_field[0]["strength"] = 0
	battle._resolve_deaths()
	_check(not battle.player_field[0].is_empty(), "a reserve card fills the fallen slot")
	_check(battle.player_reserve.size() == 2, "the reserve spends exactly one card")
	var filled_name := str(battle.player_field[0]["name"])
	var came_from_reserve := false
	for card in waiting:
		if str(card["name"]) == filled_name:
			came_from_reserve = true
	_check(came_from_reserve, "the fill comes from the reserve pile")
	_check(battle.player_field[0]["strength"] > 0, "the filling card is alive")

	# --- defeat by wipe ------------------------------------------------------
	_check(battle.start(game, 0), "fresh battle for the wipe")
	for slot in range(6):
		if battle.player_field[slot] != null:
			battle.player_field[slot]["strength"] = 0
	for card in battle.player_reserve:
		card["strength"] = 0
	battle._resolve_deaths()
	_check(battle.result == "defeat", "a wiped side loses the battle")

	# --- the starter deck can still clear the opening stage ------------------
	_check(battle.start(game, 0), "battle restarts")
	var turns := 0
	while battle.result == "" and turns < 100:
		var p_slots: Array = battle.alive_player_slots()
		var e_slots: Array = battle.alive_enemy_slots()
		if p_slots.is_empty() or e_slots.is_empty():
			break
		battle.select_player(int(p_slots[0]))
		battle.attack_target(int(e_slots[0]))
		turns += 1
	_check(battle.result == "victory", "starter deck can clear the first stage")

	# --- presentation events -------------------------------------------------
	_check(battle.fx_events.size() > 0, "combat emits presentation events")
	var last: Dictionary = battle.fx_events[-1]
	_check(int(last["seq"]) >= 1, "fx events carry sequence stamps")
	_check(str(last["side"]) in ["player", "enemy"], "fx events name the struck side")
	var saw_slot := false
	for event in battle.fx_events:
		if str(event["kind"]) == "damage" and event.get("data", {}).has("slot"):
			saw_slot = true
	_check(saw_slot, "damage events carry the struck slot")

	game.selected.resize(7)
	_check(not battle.start(game, 0), "incomplete deck cannot start battle")
	if failures == 0:
		print("Battle smoke tests passed")
	quit(1 if failures > 0 else 0)


func _roster_hp(roster: Array) -> int:
	var total := 0
	for card in roster:
		total += int(card["strength"])
	return total


func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("Battle smoke test failed: " + message)
		failures += 1
