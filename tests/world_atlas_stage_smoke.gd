extends SceneTree

const GAME = preload("res://scripts/game_state.gd")

var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	if condition:
		print("PASS: ", message)
	else:
		failures += 1
		push_error("FAIL: " + message)


func _run() -> void:
	var fixture = GAME.new()
	fixture.save_path = "user://world_atlas_stage_smoke.json"
	fixture.opening_seen = true
	var desktop = load("res://scenes/desktop.tscn").instantiate()
	desktop.game = fixture
	root.add_child(desktop)
	await process_frame
	desktop.opening_intro_active = false
	desktop.modal = ""
	desktop._ensure_page_viewport("")
	desktop._sync_viewport_updates()
	await process_frame

	var viewport: SubViewport = desktop.world_atlas_viewport
	var stage: Node = desktop.world_atlas_stage
	_check(viewport != null and viewport.size == Vector2i(1600, 694)
			and viewport.own_world_3d,
			"World builds an isolated, bounded 3D SubViewport at the correct widescreen aspect")
	var camera: Camera3D = null
	if stage != null:
		camera = stage.get_node_or_null("World atlas orthographic camera") as Camera3D
	_check(stage != null and stage is Node3D and camera != null,
			"the World viewport contains a live 3D relief scene and orthographic camera")
	_check(viewport != null and viewport.render_target_update_mode == SubViewport.UPDATE_ALWAYS,
			"the World viewport renders continuously while ambient motion is enabled")
	if stage != null:
		var children := stage.get_child_count()
		var fires: Array = stage.get("_fires")
		var glints: Array = stage.get("_water_glints")
		_check(children > 50 and fires.size() >= 8 and glints.size() >= 10,
				"the 3D map contains relief, landmarks, live fire, and moving water details")
		desktop.world_offset = 720.0
		desktop._world_atlas_last_scroll = 0.0
		desktop._update_world_atlas_motion()
		_check(is_equal_approx(camera.position.x, 20.0 * 1920.0 / 832.0),
				"the desktop pan drives the camera across the same two-page atlas as the 2D controls")
		var first_fire: Dictionary = fires[0]
		var outer: MeshInstance3D = first_fire["outer"]
		var scale_before: Vector3 = outer.scale
		stage.call("_process", 0.5)
		_check(not outer.scale.is_equal_approx(scale_before),
				"fire geometry flickers in normal motion")
		stage.call("set_reduced_motion", true)
		var reduced_scale: Vector3 = outer.scale
		stage.call("_process", 2.0)
		_check(outer.scale.is_equal_approx(reduced_scale),
				"reduced motion parks fire animation at a stable pose")

	desktop.modal = "campaign"
	desktop._viewport_sync_key = ""
	desktop._sync_viewport_updates()
	_check(viewport.render_target_update_mode == SubViewport.UPDATE_DISABLED
			and not bool(stage.get("active")),
			"the 3D World background parks completely on other screens")
	desktop.modal = ""
	desktop._viewport_sync_key = ""
	desktop._sync_viewport_updates()
	_check(viewport.render_target_update_mode == SubViewport.UPDATE_ALWAYS
			and bool(stage.get("active")),
			"returning to World reactivates its animated scene")

	fixture.reduced_motion = true
	desktop._viewport_sync_key = ""
	desktop._sync_viewport_updates()
	_check(viewport != null and viewport.render_target_update_mode == SubViewport.UPDATE_ONCE,
			"reduced motion keeps the World atlas to a single still render")
	fixture.reduced_motion = false
	desktop._viewport_sync_key = ""
	desktop._sync_viewport_updates()
	_check(viewport != null and viewport.render_target_update_mode == SubViewport.UPDATE_ALWAYS,
			"normal motion re-arms the live World viewport")

	if FileAccess.file_exists("user://world_atlas_stage_smoke.json"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://world_atlas_stage_smoke.json"))
	desktop.queue_free()
	print("WORLD_ATLAS_SMOKE failures=%d" % failures)
	quit(1 if failures > 0 else 0)
