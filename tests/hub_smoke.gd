extends SceneTree

var failures := 0

# Run after importing: godot --headless --path . --script res://tests/hub_smoke.gd
func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var hub = load("res://scenes/main.tscn").instantiate()
	root.add_child(hub)
	await process_frame
	_check(hub.world_offset == 0.0, "starts on the wilds")
	hub._pointer_down(Vector2(355, 584))
	hub._pointer_up(Vector2(355, 584))
	_check(hub.modal == "campaign", "campaign marker opens campaign")
	hub._game_click(Vector2(550, 910))
	_check(hub.campaign_page == 1, "phone campaign can view the second page")
	hub._game_click(Vector2(100, 350))
	_check(hub.modal == "campaign" and hub.notice != "", "phone locks later stages")
	hub._game_click(Vector2(100, 910))
	_check(hub.campaign_page == 0, "phone campaign can return to the first page")
	hub._pointer_down(Vector2(30, 40))
	hub._pointer_up(Vector2(30, 40))
	_check(hub.modal == "", "back returns to world")
	hub._pointer_down(Vector2(600, 700))
	hub._pointer_move(Vector2(180, 700))
	hub._pointer_up(Vector2(180, 700))
	_check(hub.target_offset == 720.0, "left swipe targets town")
	hub.world_offset = 720.0
	hub._pointer_down(Vector2(173, 315))
	hub._pointer_up(Vector2(173, 315))
	_check(hub.modal == "town", "town marker opens on second panel")
	hub.modal = ""
	hub._pointer_down(Vector2(200, 1180))
	hub._pointer_up(Vector2(200, 1180))
	_check(hub.modal == "deck", "fixed deck navigation opens deck")
	hub.modal = ""
	hub._pointer_down(Vector2(650, 1180))
	hub._pointer_up(Vector2(650, 1180))
	_check(hub.modal == "inventory", "fixed items navigation opens artifacts")
	# Living-world atmosphere on the phone screen.
	_check(hub.native_atmosphere != null, "phone hub loads the native atmosphere")
	var mist_a: Vector3 = hub._atmosphere_state()
	hub.elapsed += 5.0
	var mist_b: Vector3 = hub._atmosphere_state()
	_check(mist_a != mist_b, "phone mist and moonlight animate with time")
	_check(hub.native_atmosphere.sample_lantern(0, 1.0, false) != hub.native_atmosphere.sample_lantern(4, 1.0, false), "place glows flicker independently")
	hub.game.reduced_motion = true
	var calm: Vector3 = hub._atmosphere_state()
	_check(calm.x == 0.0 and calm.y == 0.0, "reduced motion keeps phone mist still")
	_check(is_equal_approx(hub.native_atmosphere.sample_lantern(2, 0.0, true), hub.native_atmosphere.sample_lantern(2, 90.0, true)), "reduced-motion place glows stay still")
	hub.game.reduced_motion = false
	if failures == 0:
		print("Hub smoke tests passed")
	quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("Hub smoke test failed: " + message)
		failures += 1
