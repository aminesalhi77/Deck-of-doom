extends SceneTree

const GAME = preload("res://scripts/game_state.gd")
const SAVE = "user://deck_of_doom_shop_txn_test.json"
var failures := 0

class FailingSave extends "res://scripts/game_state.gd":
	func _replace_save_file(_from_path: String, _to_path: String) -> Error:
		return ERR_CANT_CREATE

func _initialize() -> void:
	_cleanup()
	var state = GAME.new()
	state.save_path = SAVE
	_check(not state.purchase_artifact("ash_blade")["ok"], "starter relics are never sold")
	_check(not state.purchase_artifact("ember_idol")["ok"] and state.coins == 0, "purchase without funds is rejected")
	state.coins = 180
	var bought: Dictionary = state.purchase_artifact("ember_idol")
	_check(bought["ok"], "purchase commits with exact funds")
	_check(state.coins == 0 and state.artifacts_owned.has("ember_idol"), "purchase debits and grants together")
	_check(not state.purchase_artifact("ember_idol")["ok"], "duplicate purchase rejected")
	_check(state.toggle_artifact("ember_idol", "warden"), "owned relic can be equipped")
	_check(not state.toggle_artifact("tide_charm", "warden"), "unowned relic cannot be equipped")
	_check(not state.upgrade_artifact("tide_charm"), "unowned relic cannot be upgraded")
	var restored = GAME.new()
	restored.save_path = SAVE
	restored.load_save()
	_check(restored.artifacts_owned.has("ember_idol") and restored.equipment.get("ember_idol") == "warden", "purchase and equipment persist")
	_check(restored.coins == 0, "balance persists")
	# Save failure rolls the purchase back.
	var failing = FailingSave.new()
	failing.save_path = SAVE + ".failing"
	failing.coins = 500
	var failed: Dictionary = failing.purchase_artifact("grave_bell")
	_check(not failed["ok"] and "cancelled" in str(failed["error"]), "save failure reports cancellation")
	_check(failing.coins == 500 and not failing.artifacts_owned.has("grave_bell"), "save failure restores coins and collection")
	_cleanup()
	if failures == 0:
		print("Shop transaction smoke tests passed")
	quit(1 if failures > 0 else 0)

func _cleanup() -> void:
	for path in [SAVE, SAVE + ".tmp", SAVE + ".failing", SAVE + ".failing.tmp"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("Shop transaction smoke test failed: " + message)
		failures += 1
