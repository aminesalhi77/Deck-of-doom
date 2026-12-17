extends SceneTree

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
	print("Hub smoke tests passed")
	quit(0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("Hub smoke test failed: " + message)
		quit(1)
		assert(condition, message)
