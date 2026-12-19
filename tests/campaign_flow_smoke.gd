extends SceneTree

const GAME = preload("res://scripts/game_state.gd")
const BATTLE = preload("res://scripts/battle.gd")
const SAVE = "user://deck_of_doom_campaign_flow_test.json"
var failures := 0

func _initialize() -> void:
	_cleanup()
	var state = GAME.new()
	state.save_path = SAVE
	state.rng.seed = 97531          # deterministic autoplay across runs
	_check(_win(state, 0), "starter lineup can win the opening stage")
	_check(state.mark_stage_won(0) == 60, "first stage rewards and unlocks")
	# Replays fund upgrades without injecting currency or progression.
	for replay in range(12):
		_check(_win(state, 0), "opening stage replay %d" % replay)
		_check(state.mark_stage_won(0) == GAME.REPLAY_REWARD, "replay reward")
	_check(state.toggle_unit("lancer") and state.toggle_unit("hunter"), "replace lancer with hunter")
	var desired := ["scout", "bowyer", "hunter", "archer", "slinger", "warden", "guard", "veteran"]
	for target in range(desired.size()):
		while state.selected.find(desired[target]) > target:
			if not state.move_unit(desired[target], -1):
				_check(false, "lineup move saves")
				break
	_check(state.selected == desired, "lineup is reordered")
	_check(state.toggle_artifact("ash_blade", "scout"), "equip blade")
	_check(state.toggle_artifact("ward_plate", "bowyer"), "equip plate")
	_check(state.toggle_artifact("rune_seal", "scout"), "equip seal")
	for artifact in ["ash_blade", "ward_plate"]:
		for level in range(3):
			_check(state.upgrade_artifact(artifact), "earned coins pay for upgrade")
	for stage in range(1, GAME.STAGES.size()):
		_check(_win(state, stage), "stage %d is beatable with the upgraded lineup" % (stage + 1))
		_check(state.mark_stage_won(stage) == 60 + stage * 30, "stage %d first clear reward" % (stage + 1))
	_check(state.completed == GAME.STAGES.size(), "all stages clear")
	var restored = GAME.new()
	restored.save_path = SAVE
	restored.load_save()
	_check(restored.completed == GAME.STAGES.size() and restored.selected == state.selected, "campaign and lineup persist after reload")
	_check(restored.coins == state.coins and int(restored.upgrades.get("ash_blade", 0)) == 3 and int(restored.upgrades.get("ward_plate", 0)) == 3, "currency and upgrades persist after reload")
	_cleanup()
	if failures == 0:
		print("Campaign flow smoke tests passed")
	quit(1 if failures > 0 else 0)

func _win(state, index: int) -> bool:
	var battle = BATTLE.new()
	if not battle.start(state, index):
		return false
	var turns := 0
	while battle.result == "" and turns < 100:
		var p_slots: Array = battle.alive_player_slots()
		var e_slots: Array = battle.alive_enemy_slots()
		if p_slots.is_empty() or e_slots.is_empty():
			break
		battle.select_player(int(p_slots[0]))
		battle.attack_target(int(e_slots[0]))
		turns += 1
	return battle.result == "victory"

func _cleanup() -> void:
	for path in [SAVE, SAVE + ".tmp"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("Campaign flow smoke test failed: " + message)
		failures += 1
