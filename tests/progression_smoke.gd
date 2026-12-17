extends SceneTree

const GAME = preload("res://scripts/game_state.gd")
const BATTLE = preload("res://scripts/battle.gd")
const TEST_SAVE = "user://deck_of_doom_progression_test.json"

# Uses its own test file and never modifies the player's normal save.
func _initialize() -> void:
	var state = GAME.new()
	state.save_path = TEST_SAVE
	state.coins = 100
	_check(state.toggle_artifact("ash_blade", "wayfarer"), "equip starter artifact")
	_check(state.modified_card(GAME.HERO)["strength"] == 20, "flat bonus applies to hero")
	_check(state.upgrade_artifact("ash_blade"), "upgrade costs coins")
	_check(state.coins == 75 and state.modified_card(GAME.HERO)["strength"] == 21, "upgrade applies and spends 25")
	_check(state.toggle_artifact("ash_blade", "warden"), "move item to another card")
	_check(state.modified_card(GAME.HERO)["strength"] == 18, "artifact cannot be on two cards")
	_check(state.toggle_artifact("rune_seal", "warden"), "equip percentage artifact")
	_check(state.modified_card(state.unit_by_id("warden"))["strength"] == 16, "flat and percentage bonus")
	var battle = BATTLE.new()
	_check(battle.start(state, 0), "start a battle with equipped cards")
	_check(battle.player_units[0]["strength"] == 16, "battle uses equipped strength")
	var restored = GAME.new()
	restored.save_path = TEST_SAVE
	restored.load_save()
	_check(restored.coins == 75 and restored.equipment.get("ash_blade") == "warden", "coins and equipment persist")
	_check(restored.upgrades.get("ash_blade") == 1, "upgrade persists")
	_check(restored.mark_stage_won(0) == 60, "first clear reward")
	_check(restored.mark_stage_won(0) == 20, "replay reward")
	_check(restored.mark_stage_won(2) == 0, "locked stage cannot award coins")
	_check(restored.completed == 1 and restored.coins == 155, "rewards and progression")
	var again = GAME.new()
	again.save_path = TEST_SAVE
	again.load_save()
	_check(again.completed == 1 and again.coins == 155, "reward and progression persist")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	print("Progression smoke tests passed")
	quit(0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("Progression smoke test failed: " + message)
		quit(1)
		assert(condition, message)
