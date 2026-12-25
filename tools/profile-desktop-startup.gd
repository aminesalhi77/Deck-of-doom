extends SceneTree
## Headless scene-load/ready timing probe. Run with:
## godot --headless --path . --script tools/profile-desktop-startup.gd
## Compare repeated runs on the same machine; this does not measure GPU frame time.

const MAIN_SCENE_PATH := "res://scenes/desktop.tscn"
const PROFILE_SAVE_PATH := "user://deck_of_doom_profile_no_save.json"
const FIRST_USE_PAGES := ["summon", "battle", "town", "arena", "shop"]
const MAX_TEXTURE_WAIT_FRAMES := 600
var probe_started_usec := 0


func _initialize() -> void:
	probe_started_usec = Time.get_ticks_usec()
	call_deferred("_run_profile")


func _run_profile() -> void:
	var scene_load_started := Time.get_ticks_usec()
	var packed_scene := ResourceLoader.load(MAIN_SCENE_PATH, "PackedScene") as PackedScene
	var scene_load_finished := Time.get_ticks_usec()
	if packed_scene == null:
		push_error("Could not load desktop scene for startup profile.")
		quit(1)
		return

	var instantiate_started := Time.get_ticks_usec()
	var desktop = packed_scene.instantiate()
	# Keep the probe isolated from a player's normal save file.
	desktop.game.save_path = PROFILE_SAVE_PATH
	var instantiate_finished := Time.get_ticks_usec()
	root.add_child(desktop)
	var ready_finished := Time.get_ticks_usec()
	await process_frame
	var first_process_frame_finished := Time.get_ticks_usec()

	var report := {
		"godot_version": str(Engine.get_version_info().get("string", "unknown")),
		"platform": OS.get_name(),
		"probe_mode": "headless",
		"scene_resource_load_ms": float(scene_load_finished - scene_load_started) / 1000.0,
		"scene_instantiate_ms": float(instantiate_finished - instantiate_started) / 1000.0,
		"ready_ms": float(ready_finished - instantiate_finished) / 1000.0,
		"first_process_frame_ms": float(first_process_frame_finished - probe_started_usec) / 1000.0,
		"async_texture_requests_during_boot": int(desktop._async_texture_request_count),
		"lazy_texture_cache_size_at_boot": int(desktop._async_texture_cache.size()),
		"page_viewports_created_at_boot": _page_viewport_count(desktop),
	}
	print("STARTUP_PROFILE " + JSON.stringify(report))

	var texture_samples := {}
	texture_samples["deck_backdrop"] = await _measure_texture_first_use(
		desktop, desktop.DECK_ARCHIVE_BACKDROP_PATH, desktop.WORLD_WILDS
	)
	texture_samples["unit_portrait"] = await _measure_texture_first_use(
		desktop, "res://assets/production/units/wayfarer.png", desktop.TEX_CARD_FACE
	)
	texture_samples["relic_icon"] = await _measure_texture_first_use(
		desktop, "res://assets/production/equipment/ash_blade.png", desktop.ICONS["forge"]
	)
	texture_samples["campaign_worldmap"] = await _measure_texture_first_use(
		desktop, desktop.CAMPAIGN_WORLDMAP_PATH, desktop.WORLD_WILDS
	)
	texture_samples["market_backdrop"] = await _measure_texture_first_use(
		desktop, desktop.MARKET_HALL_BG_PATH, desktop.WORLD_SETTLEMENT
	)
	texture_samples["battle_backdrop"] = await _measure_texture_first_use(
		desktop, desktop.BATTLE_BACKDROP_PATH, desktop.WORLD_SETTLEMENT
	)
	texture_samples["skill_icon_scorch"] = await _measure_texture_first_use(
		desktop, str(desktop.SKILL_ICON_PATHS["SCORCH"]), desktop.ICONS["forge"]
	)
	texture_samples["summon_verdant_integrated_world_plate"] = await _measure_texture_first_use(
		desktop, str(desktop.SUMMON_WORLD_PROFILES_BY_RARITY["uncommon"]["path"]), desktop.WORLD_WILDS
	)
	print("TEXTURE_FIRST_USE_PROFILE " + JSON.stringify(texture_samples))

	var first_use_profiles := {}
	for page in FIRST_USE_PAGES:
		first_use_profiles[page] = await _measure_page_first_use(desktop, page)
	print("PAGE_FIRST_USE_PROFILE " + JSON.stringify(first_use_profiles))

	desktop.queue_free()
	quit()


func _page_viewport_count(desktop) -> int:
	return (
		int(desktop.summon_viewport != null)
		+ int(desktop.battle_arena != null)
		+ int(desktop.town_viewport != null)
		+ int(desktop.arena_viewport != null)
		+ desktop.shop_showcases.size()
	)


func _measure_texture_first_use(desktop, path: String, fallback: Texture2D) -> Dictionary:
	var started_usec := Time.get_ticks_usec()
	var texture: Texture2D = desktop._lazy_texture(path, fallback)
	var request_returned_usec := Time.get_ticks_usec()
	var fallback_visible := texture == fallback
	var frames_waited := 0
	while not desktop._async_texture_cache.has(path) and frames_waited < MAX_TEXTURE_WAIT_FRAMES:
		desktop._poll_async_textures()
		if desktop._async_texture_cache.has(path):
			break
		await process_frame
		frames_waited += 1
	var ready_usec := Time.get_ticks_usec()
	return {
		"request_return_ms": float(request_returned_usec - started_usec) / 1000.0,
		"ready_ms":
		(
			float(ready_usec - started_usec) / 1000.0
			if desktop._async_texture_cache.has(path)
			else -1.0
		),
		"frames_waited": frames_waited,
		"fallback_returned": fallback_visible,
		"loaded": desktop._async_texture_cache.has(path),
	}


func _measure_page_first_use(desktop, page: String) -> Dictionary:
	if page == "town":
		desktop.town_tab = 1
	elif page == "shop":
		desktop.shop_tab = "relics"

	var started_usec := Time.get_ticks_usec()
	desktop._ensure_page_viewport(page)
	var constructed_usec := Time.get_ticks_usec()
	desktop.modal = page
	desktop._viewport_sync_key = ""
	desktop._sync_viewport_updates()
	await process_frame
	var next_frame_usec := Time.get_ticks_usec()
	return {
		"viewport_construction_ms": float(constructed_usec - started_usec) / 1000.0,
		"next_process_frame_ms": float(next_frame_usec - constructed_usec) / 1000.0,
		"page_viewport_count": _page_viewport_count(desktop),
	}
