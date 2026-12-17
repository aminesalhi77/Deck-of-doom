extends SceneTree

const GAME = preload("res://scripts/game_state.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var desktop = load("res://scenes/desktop.tscn").instantiate()
	root.add_child(desktop)
	await process_frame
	# Test fresh state without writing to the player's regular save.
	desktop.game = GAME.new()
	desktop.game.save_path = "user://deck_of_doom_desktop_test.json"
	desktop.transitions_enabled = false
	_check(desktop.modal == "", "desktop starts in the world")
	desktop._desktop_click(Vector2(1050, 1000))
	_check(desktop.modal == "campaign", "campaign bottom button")
	desktop._desktop_click(Vector2(500, 500))
	_check(desktop.modal == "battle", "first stage starts battle")
	_check(desktop.battle.player_front()["id"] == "warden", "battle retains player portrait identity")
	_check(desktop.battle.enemy_front()["portrait"] == "hollow", "enemy portrait is assigned")
	desktop._desktop_click(Vector2(1000, 680))
	_check(desktop.battle.player_index > 0 or desktop.battle.enemy_index > 0, "battle attack resolves")
	_check(desktop.battle.history.size() > 1, "attack events are kept in history")
	desktop._desktop_click(Vector2(1750, 830))
	_check(desktop.history_open, "battle history opens")
	desktop._desktop_click(Vector2(1160, 840))
	_check(not desktop.history_open, "battle history closes")
	desktop._desktop_click(Vector2(1430, 1000))
	_check(desktop.confirm_retreat and desktop.modal == "battle", "navigation asks before retreating")
	desktop._desktop_click(Vector2(750, 580))
	_check(not desktop.confirm_retreat and desktop.modal == "battle", "cancel keeps battle")
	desktop._desktop_click(Vector2(1430, 1000))
	desktop._desktop_click(Vector2(1100, 580))
	_check(desktop.modal == "inventory" and not desktop.confirm_retreat, "confirmed retreat navigates")
	desktop._desktop_click(Vector2(670, 1000))
	_check(desktop.modal == "deck", "deck bottom button")
	# Exercise both halves of the transition without waiting on wall-clock time.
	desktop.transitions_enabled = true
	desktop._navigate("campaign")
	_check(desktop.transition_active and desktop.modal == "deck", "transition starts on the old screen")
	desktop._process(0.17)
	_check(desktop.modal == "campaign" and desktop.transition_active, "destination switches at midpoint")
	desktop._process(0.17)
	_check(not desktop.transition_active, "transition finishes")
	desktop._desktop_click(Vector2(1000, 45))
	_check(desktop.game.reduced_motion, "reduced motion can be enabled")
	desktop._navigate("deck")
	_check(desktop.modal == "deck" and not desktop.transition_active, "reduced motion changes screen immediately")
	var reloaded = GAME.new()
	reloaded.save_path = "user://deck_of_doom_desktop_test.json"
	reloaded.load_save()
	_check(reloaded.reduced_motion, "motion preference persists")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(reloaded.save_path))
	print("Desktop smoke tests passed")
	quit(0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("Desktop smoke test failed: " + message)
		quit(1)
		assert(condition, message)
