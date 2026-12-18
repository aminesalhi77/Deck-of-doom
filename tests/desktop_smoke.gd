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
	var campaign_marker: Vector2 = desktop._world_marker_position(desktop.WORLD_PLACES[2])
	_check(desktop.WORLD_VIEW.has_point(campaign_marker), "campaign marker is within widened world")
	desktop._desktop_click(campaign_marker)
	_check(desktop.modal == "campaign", "world campaign marker routes to campaign")
	desktop._desktop_click(Vector2(180, 1010))
	_check(desktop.modal == "", "bottom world button returns to world")
	desktop._desktop_click(Vector2(500, 1010))
	_check(desktop.modal == "campaign", "campaign bottom button")
	_check(desktop._is_interactive(Vector2(200, 500)), "centered campaign card is interactive")
	desktop._desktop_click(Vector2(200, 500))
	_check(desktop.modal == "battle", "first stage starts battle")
	_check(desktop.battle.player_front()["id"] == "warden", "battle retains player identity")
	_check(desktop.battle.enemy_front()["portrait"] == "hollow", "enemy identity remains available in data")
	desktop._desktop_click(Vector2(800, 680))
	_check(desktop.battle.player_index > 0 or desktop.battle.enemy_index > 0, "battle attack resolves")
	_check(desktop.battle.history.size() > 1, "attack events are kept in history")
	if ClassDB.class_exists("DeckImpactEffect"):
		_check(desktop.native_impact != null and desktop.native_impact.is_active(), "attack starts native visual effect")
	var history_before_guard: int = desktop.battle.history.size()
	desktop._desktop_click(Vector2(910, 680))
	_check(desktop.battle.history.size() > history_before_guard, "guard button advances battle")
	var previous_id: String = desktop.battle.player_front()["id"]
	desktop._desktop_click(Vector2(1020, 680))
	_check(desktop.battle.player_front()["id"] != previous_id, "swap button deploys the next reserve")
	desktop._desktop_click(Vector2(1620, 830))
	_check(desktop.history_open, "battle history opens")
	desktop._desktop_click(Vector2(1160, 840))
	_check(not desktop.history_open, "battle history closes")
	desktop._desktop_click(Vector2(1200, 1010))
	_check(desktop.confirm_retreat and desktop.modal == "battle", "navigation asks before retreating")
	desktop._desktop_click(Vector2(750, 580))
	_check(not desktop.confirm_retreat and desktop.modal == "battle", "cancel keeps battle")
	desktop._desktop_click(Vector2(1200, 1010))
	desktop._desktop_click(Vector2(1100, 580))
	_check(desktop.modal == "inventory" and not desktop.confirm_retreat, "confirmed retreat navigates")
	if desktop.native_impact != null:
		_check(not desktop.native_impact.is_active(), "leaving battle clears native effect")
	desktop._desktop_click(Vector2(850, 1010))
	_check(desktop.modal == "deck", "deck bottom button")
	_check(desktop._is_interactive(Vector2(200, 450)), "centered deck card is interactive")
	# Exercise both halves of the transition without waiting on wall-clock time.
	desktop.transitions_enabled = true
	desktop._navigate("campaign")
	_check(desktop.transition_active and desktop.modal == "deck", "transition starts on the old screen")
	desktop._process(0.17)
	_check(desktop.modal == "campaign" and desktop.transition_active, "destination switches at midpoint")
	desktop._process(0.17)
	_check(not desktop.transition_active, "transition finishes")
	desktop._desktop_click(Vector2(1700, 1010))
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
