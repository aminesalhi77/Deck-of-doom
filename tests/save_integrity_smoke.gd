extends SceneTree

var failures := 0

const GAME = preload("res://scripts/game_state.gd")
const TEST_SAVE = "user://deck_of_doom_integrity_test.json"

class FailingReplace extends "res://scripts/game_state.gd":
	func _replace_save_file(_from_path: String, _to_path: String) -> Error:
		return ERR_CANT_CREATE

func _initialize() -> void:
	_cleanup()
	var original = GAME.new()
	original.save_path = TEST_SAVE
	original.coins = 42
	_check(original.save(), "initial save succeeds")
	var before := FileAccess.get_file_as_string(TEST_SAVE)
	var failing = FailingReplace.new()
	failing.save_path = TEST_SAVE
	failing.load_save()
	failing.coins = 99
	_check(not failing.save() and not failing.last_save_ok, "replacement failure is reported")
	_check(FileAccess.get_file_as_string(TEST_SAVE) == before, "previous save remains unchanged")
	_check(not FileAccess.file_exists(TEST_SAVE + ".tmp"), "failed temporary file is removed")
	var before_lineup: Array = failing.selected.duplicate()
	_check(not failing.toggle_unit("warden") and failing.selected == before_lineup, "failed lineup edit rolls back")
	_check(not failing.move_unit("scout", -1) and failing.selected == before_lineup, "failed reorder rolls back")
	_check(not failing.toggle_artifact("ash_blade", "warden") and failing.equipment.is_empty(), "failed equip rolls back")
	var before_upgrades: Dictionary = failing.upgrades.duplicate()
	_check(not failing.upgrade_artifact("ash_blade") and failing.coins == 99 and failing.upgrades == before_upgrades, "failed upgrade refunds coins and level")
	_check(not failing.set_reduced_motion(true) and not failing.reduced_motion, "failed settings save rolls back")
	_check(not failing.mark_opening_seen() and not failing.opening_seen, "failed opening-seen save rolls back")
	_check(failing.mark_stage_won(0) == 0 and failing.completed == 0 and failing.coins == 99, "failed victory save rolls back progress and reward")
	# Seed the event's prerequisite to isolate the one-time non-battle claim transaction.
	failing.campaign_cleared["forest_entry"] = true
	failing.completed = 1
	var failed_event: Dictionary = failing.resolve_campaign_node(9, "aid")
	_check(not bool(failed_event.get("ok", false)) and not failing.campaign_cleared.has("forest_north")
			and failing.completed == 1 and failing.coins == 99, "failed event save rolls back its clear and coin reward")
	var restored = GAME.new()
	restored.save_path = TEST_SAVE
	restored.load_save()
	_check(restored.coins == 42 and not restored.save_blocked, "previous save can be loaded")
	_check(restored.mark_opening_seen(), "opening completion saves successfully")
	var opening_reload = GAME.new()
	opening_reload.save_path = TEST_SAVE
	opening_reload.load_save()
	_check(opening_reload.opening_seen, "opening completion survives restart")
	var file := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	file.store_string("{broken json")
	file.close()
	var corrupt = GAME.new()
	corrupt.save_path = TEST_SAVE
	corrupt.load_save()
	_check(corrupt.save_blocked and corrupt.load_error != "", "invalid save blocks overwriting")
	_check(not corrupt.save() and FileAccess.get_file_as_string(TEST_SAVE) == "{broken json", "corrupt original remains available for recovery")
	file = FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	file.store_string('{"version":999,"coins":123}')
	file.close()
	var future = GAME.new()
	future.save_path = TEST_SAVE
	future.load_save()
	_check(future.save_blocked and not future.save(), "future save version is not overwritten")
	_check(FileAccess.get_file_as_string(TEST_SAVE) == '{"version":999,"coins":123}', "future save remains unchanged")
	_cleanup()
	if failures == 0:
		print("Save integrity smoke tests passed")
	quit(1 if failures > 0 else 0)

func _cleanup() -> void:
	for path in [TEST_SAVE, TEST_SAVE + ".tmp"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("Save integrity smoke test failed: " + message)
		failures += 1
