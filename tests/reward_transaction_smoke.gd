extends SceneTree

var failures := 0

const SAVE = "user://deck_of_doom_reward_transaction_test.json"
const GAME = preload("res://scripts/game_state.gd")

class ControlledSave extends "res://scripts/game_state.gd":
	var fail_replace := true
	func _replace_save_file(from_path: String, to_path: String) -> Error:
		if fail_replace:
			return ERR_CANT_CREATE
		return super._replace_save_file(from_path, to_path)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	_cleanup()
	var desktop = load("res://scenes/desktop.tscn").instantiate()
	root.add_child(desktop)
	await process_frame
	var state = ControlledSave.new()
	state.save_path = SAVE
	desktop.game = state
	desktop.fx.game = state
	desktop.transitions_enabled = false
	# The scene may start its first-run intro before the isolated save fixture is
	# assigned; dismiss it so subsequent clicks exercise the battle overlays.
	desktop.opening_intro_active = false
	desktop.opening_intro_closing = false
	_check(desktop.battle.start(state, 0), "battle starts")
	desktop.modal = "battle"
	desktop.stage_index = 0
	desktop._reset_battle_reward()
	desktop.battle.result = "victory"
	_check(not desktop._claim_battle_reward(), "failed save leaves reward pending")
	_check(desktop.battle_reward_pending and not desktop.battle_reward_claimed, "pending state is visible")
	_check(state.coins == 0 and state.completed == 0, "failed reward rolls back")
	desktop._navigate("")
	_check(desktop.confirm_retreat and desktop.modal == "battle", "leaving unsaved reward asks for confirmation")
	desktop._desktop_click(Vector2(750, 580))
	_check(not desktop.confirm_retreat and desktop.battle_reward_pending, "cancel preserves pending reward")
	state.fail_replace = false
	desktop._desktop_battle_click(Vector2(980, 732))
	_check(not desktop.battle_reward_pending and desktop.battle_reward_claimed, "retry settles reward")
	var survivors: int = desktop.battle.player_alive_total()
	var expected: int = state.campaign_battle_first_clear_reward(0, state.stars_for(survivors))
	_check(state.coins == expected and state.completed == 1, "retry pays first-clear reward with star bonus")
	_check(desktop._claim_battle_reward() and state.coins == expected, "duplicate settlement is ignored")
	# Settled victory opens the results procession; Continue returns to the campaign.
	_check(desktop.results_open and desktop.results_victory, "settled victory opens the results procession")
	var results_t0: float = desktop.results_t
	desktop._process(0.3)
	_check(desktop.results_t > results_t0, "results timer advances")
	desktop._desktop_click(Vector2(960, 828))
	_check(desktop.modal == "campaign" and not desktop.results_open, "continue returns to the campaign")
	var hub = load("res://scenes/main.tscn").instantiate()
	root.add_child(hub)
	await process_frame
	hub.modal = "battle"
	hub.battle_reward_pending = true
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	hub._unhandled_key_input(escape)
	_check(hub.modal == "battle", "mobile escape cannot discard an unsaved reward")
	hub._game_click(Vector2(30, 40))
	_check(hub.modal == "battle", "mobile back cannot discard an unsaved reward")
	hub.modal = ""
	var reloaded = GAME.new()
	reloaded.save_path = SAVE
	reloaded.load_save()
	_check(reloaded.coins == expected and reloaded.completed == 1, "settled reward persists")
	_check(int(reloaded.stars.get("city_entry", 0)) == state.stars_for(survivors), "star rating persists by stable stage ID")
	_cleanup()
	if failures == 0:
		print("Reward transaction smoke tests passed")
	quit(1 if failures > 0 else 0)

func _cleanup() -> void:
	for path in [SAVE, SAVE + ".tmp"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("Reward transaction smoke test failed: " + message)
		failures += 1
