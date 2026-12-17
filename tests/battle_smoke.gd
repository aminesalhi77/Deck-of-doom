extends SceneTree

const GAME = preload("res://scripts/game_state.gd")
const BATTLE = preload("res://scripts/battle.gd")

# Run after importing: godot --headless --path . --script res://tests/battle_smoke.gd
func _initialize() -> void:
	var game = GAME.new()
	var battle = BATTLE.new()
	_check(game.deck_ready(), "starter deck has eight units")
	_check(battle.start(game, 0), "valid battle starts")
	_check(battle.player_units.size() == 8 and battle.enemy_units.size() == 8, "both sides have eight units")
	var melee = {"name": "Melee", "type": "melee", "strength": 8}
	var target = {"name": "Target", "type": "melee", "strength": 5}
	battle._strike(melee, target, true)
	_check(melee["strength"] == 3 and target["strength"] == 0, "melee receives simultaneous retaliation")
	var ranged = {"name": "Ranged", "type": "ranged", "strength": 8}
	target = {"name": "Target", "type": "melee", "strength": 5}
	battle._strike(ranged, target, true)
	_check(ranged["strength"] == 8 and target["strength"] == 0, "ranged does not receive retaliation")
	var elemental = battle._make_card({"name": "Frost card", "type": "ranged", "strength": 12, "element": "frost"})
	battle._apply_element(elemental, "frost")
	_check(elemental["effects"].is_empty(), "matching element grants immunity")
	battle._apply_element(elemental, "fire")
	_check(elemental["effects"]["fire"] == 2, "fire applies for two turns")
	battle._tick_effects(elemental)
	_check(elemental["strength"] == 10 and elemental["effects"]["fire"] == 1, "fire deals strength damage")
	battle._tick_effects(elemental)
	_check(elemental["strength"] == 8 and not elemental["effects"].has("fire"), "fire expires")
	battle._apply_element(elemental, "poison")
	battle._apply_element(elemental, "poison")
	_check(elemental["effects"]["poison"] == 2, "reapplication refreshes without stacking")
	battle._apply_element(elemental, "lightning")
	_check(elemental["effects"]["lightning"] == 2, "lightning silence is tracked")
	var healer = battle._make_card({"name": "Healer", "type": "melee", "strength": 10, "passive": "regenerate"})
	healer["strength"] = 5
	battle._apply_passive(healer, true)
	_check(healer["strength"] == 5, "silence suppresses regeneration")
	battle._apply_passive(healer, false)
	_check(healer["strength"] == 6, "regeneration restores strength")
	healer["strength"] = 10
	battle._apply_passive(healer, false)
	_check(healer["strength"] == 10, "regeneration cannot exceed maximum")
	var frozen_card = battle._make_card({"name": "Frozen", "type": "melee", "strength": 9})
	battle._apply_element(frozen_card, "frost")
	_check(battle._tick_effects(frozen_card), "frost skips the next action")
	_check(not battle._tick_effects(frozen_card), "frost expires after one action")
	battle.player_units[0]["strength"] = 0
	battle.enemy_units[0]["strength"] = 0
	battle._resolve_deaths()
	_check(battle.player_index == 1 and battle.enemy_index == 1, "both dead units replace immediately")
	_check(battle.enemy_front() == battle.enemy_units[1], "enemy hero remains protected")
	_check(battle.start(game, 0), "battle restarts")
	var turns := 0
	while battle.result == "" and turns < 100:
		battle.player_attack()
		turns += 1
	_check(battle.result == "victory", "starter deck can clear the first stage")
	battle.start(game, 0)
	battle.player_hero["strength"] = 0
	battle.enemy_hero["strength"] = 0
	battle._resolve_deaths()
	_check(battle.result == "defeat", "simultaneous hero death is PvE defeat")
	game.selected.resize(7)
	_check(not battle.start(game, 0), "incomplete deck cannot start battle")
	print("Battle smoke tests passed")
	quit(0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("Battle smoke test failed: " + message)
		quit(1)
		assert(condition, message)
