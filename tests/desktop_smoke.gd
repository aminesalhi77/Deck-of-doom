extends SceneTree

var failures := 0

const GAME = preload("res://scripts/game_state.gd")

func _initialize() -> void:
	call_deferred("_run")

func _send_key(desktop, keycode: Key, shift_pressed: bool = false) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.pressed = true
	event.shift_pressed = shift_pressed
	desktop._unhandled_key_input(event)


func _send_controller_button(desktop, button_index: int, pressed: bool = true) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button_index
	event.pressed = pressed
	desktop._unhandled_input(event)


func _send_controller_axis(desktop, axis: int, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	desktop._unhandled_input(event)


func _deck_focus_to_key(desktop, target_key: String) -> bool:
	var targets: Array[Dictionary] = desktop._deck_keyboard_focus_targets()
	if targets.is_empty() or not desktop.deck_keyboard_focus:
		return false
	var target_index := -1
	for index in range(targets.size()):
		if str(targets[index].get("key", "")) == target_key:
			target_index = index
			break
	if target_index < 0:
		return false
	var current_index := clampi(desktop.deck_focus_index, 0, targets.size() - 1)
	var forward_steps := posmod(target_index - current_index, targets.size())
	for _step in range(forward_steps):
		_send_key(desktop, KEY_TAB)
	return desktop.deck_keyboard_focus and desktop.deck_focus_index == target_index


func _run() -> void:
	var desktop = load("res://scenes/desktop.tscn").instantiate()
	root.add_child(desktop)
	await process_frame
	var logical_canvas_matches := (
		int(ProjectSettings.get_setting("display/window/size/viewport_width", 0)) == 1920
		and int(ProjectSettings.get_setting("display/window/size/viewport_height", 0)) == 1080
		and int(ProjectSettings.get_setting("display/window/size/window_width_override", 0)) == 1600
		and int(ProjectSettings.get_setting("display/window/size/window_height_override", 0)) == 900
		and str(ProjectSettings.get_setting("display/window/stretch/mode", "")) == "canvas_items"
		and str(ProjectSettings.get_setting("display/window/stretch/aspect", "")) == "keep"
	)
	_check(logical_canvas_matches,
			"1600x900 output retains the 1920x1080 logical layout used by drawing and hit tests")
	_check(desktop.ui_design_system != null,
			"the reusable modern desktop design system is available to every page")
	var modern_surface_cache: Dictionary = desktop.ui_design_system._surface_cache
	_check(not modern_surface_cache.is_empty(),
			"shared shell surfaces are cached rather than rebuilt on every redraw")
	var reference_led_shared_assets: Array = [
		desktop.WORLD_WILDS,
		desktop.WORLD_SETTLEMENT,
		desktop.SPARRING_TRAINING_STAND,
		desktop.TEX_RESOURCE_CHIP,
		desktop.TEX_ORNATE_PANEL,
		desktop.BUTTON_PRIMARY_ORNATE,
		desktop.BUTTON_SECONDARY_ORNATE,
		desktop.WORLD_NAV_FRAME,
	]
	var reference_led_shared_assets_loaded := true
	for reference_asset in reference_led_shared_assets:
		reference_led_shared_assets_loaded = reference_led_shared_assets_loaded and reference_asset != null
	var deferred_page_asset_paths: Array[String] = [
		desktop.BATTLE_BACKDROP_PATH,
		desktop.TOWN_HALL_PATH,
		desktop.VAULT_BG_PATH,
		desktop.ARTIFACT_ARCHIVE_BG_PATH,
		desktop.CAMPAIGN_WORLDMAP_PATH,
		desktop.ARENA_BG_PATH,
		desktop.MARKET_HALL_BG_PATH,
		desktop.SPARRING_YARD_PATH,
		desktop.STORE_FRONT_PATH,
	]
	for summon_world_profile_value in desktop.SUMMON_WORLD_PROFILES_BY_RARITY.values():
		var summon_world_profile: Dictionary = summon_world_profile_value
		deferred_page_asset_paths.append(str(summon_world_profile.get("path", "")))
	for skill_icon_path_value in desktop.SKILL_ICON_PATHS.values():
		deferred_page_asset_paths.append(str(skill_icon_path_value))
	var deferred_paths_resolve := true
	var deferred_assets_stay_lazy := true
	for deferred_path in deferred_page_asset_paths:
		if not FileAccess.file_exists(deferred_path) or not ResourceLoader.exists(deferred_path):
			deferred_paths_resolve = false
		if desktop._async_texture_cache.has(deferred_path) or desktop._async_texture_pending.has(deferred_path):
			deferred_assets_stay_lazy = false
	_check(reference_led_shared_assets_loaded and deferred_paths_resolve and deferred_assets_stay_lazy,
			"shared UI assets stay ready while large reference-led page backdrops and skill art remain valid but unloaded until first use")
	# Test fresh state without writing to the player's regular save.
	desktop.game = GAME.new()
	desktop.game.save_path = "user://deck_of_doom_desktop_test.json"
	desktop.fx.game = desktop.game
	var market_offer_count: int = desktop._shop_sale_items().size()
	var zero_price_starter_count := 0
	for artifact_value in GAME.ARTIFACTS:
		var artifact: Dictionary = artifact_value
		if int(artifact.get("price", 0)) == 0:
			zero_price_starter_count += 1
	_check(GAME.ARTIFACTS.size() == 73 and market_offer_count == 70
			and zero_price_starter_count == 3
			and GAME.ARTIFACTS.size() == market_offer_count + zero_price_starter_count
			and desktop.MARKET_CATALOG_TITLE == "RELICS FOR SALE"
			and desktop.MARKET_STOCK_TITLE == "MARKET STOCK",
			"Market's 70 priced offers and three starters reconcile to the 73-item collection with distinct stock copy")
	var world_frontier: Dictionary = desktop._world_next_expedition()
	var world_frontier_stage: Dictionary = world_frontier.get("stage", {})
	_check(int(world_frontier.get("index", -1)) == 0
			and str(world_frontier_stage.get("name", "")) == "The Broken Road"
			and str(world_frontier.get("route", "")) == "TRAILHEAD",
			"World briefing derives its next node, biome route and stage name from campaign state")
	_check(desktop._world_expedition_destination() == "campaign"
			and desktop.WORLD_EXPEDITION_PANEL.encloses(desktop.WORLD_EXPEDITION_BUTTON),
			"ready formation gets an in-panel campaign action with a contained hit target")
	var saved_world_selection: Array = desktop.game.selected.duplicate()
	desktop.game.selected = saved_world_selection.slice(0, 7)
	_check(desktop._world_expedition_destination() == "deck",
			"World briefing routes an incomplete formation to the deck builder first")
	desktop.game.selected = saved_world_selection
	_check(not desktop._world_destination_is_live("treasure")
			and not desktop._world_destination_is_live("guild")
			and desktop._world_destination_is_live("campaign"),
			"world map distinguishes unavailable destinations from implemented routes")
	var saved_world_modal := str(desktop.modal)
	desktop.modal = "deck"
	var deck_header_context: Dictionary = desktop._shell_header_context()
	_check(str(deck_header_context["label"]) == "FORMATION READINESS"
			and str(deck_header_context["value"]) == "8 / 8 UNITS",
			"shared header switches to the active screen's actual formation state")
	desktop.modal = saved_world_modal
	var saved_world_intro: bool = desktop.opening_intro_active
	var saved_world_transitions: bool = desktop.transitions_enabled
	desktop.opening_intro_active = false
	desktop.transitions_enabled = false
	desktop._desktop_world_click(desktop.WORLD_EXPEDITION_BUTTON.get_center())
	_check(desktop.modal == "campaign",
			"clicking the World briefing action opens the real Campaign screen")
	desktop.modal = ""
	var saved_world_offset: float = desktop.world_offset
	var saved_world_target_offset: float = desktop.target_offset
	var sparring_place: Dictionary = {}
	for place in desktop.WORLD_PLACES:
		if str(place.get("id", "")) == "sparring":
			sparring_place = place
	desktop.world_offset = 720.0
	desktop.target_offset = 720.0
	var sparring_marker: Vector2 = desktop._world_marker_position(sparring_place)
	_check(not desktop._world_expedition_visible()
			and desktop._shell_focus_count_for_context() == desktop.SHELL_FOCUS_COUNT
			and desktop._shell_focus_rect(desktop.SHELL_FOCUS_WORLD) == Rect2(),
			"the first-page expedition card leaves second-page navigation and focus unobstructed")
	desktop._desktop_click(sparring_marker)
	_check(desktop.modal == "sparring",
			"clicking the second-page Sparring marker is not intercepted by the first-page briefing")
	desktop.modal = ""
	desktop.world_offset = saved_world_offset
	desktop.target_offset = saved_world_target_offset
	desktop.opening_intro_active = saved_world_intro
	desktop.transitions_enabled = saved_world_transitions
	var balance_text := "999999999"
	var balance_font_size: int = desktop._fit_font_size(
		desktop.SERIF_BOLD, balance_text, 116.0, 17, 12
	)
	var balance_width: float = desktop.SERIF_BOLD.get_string_size(
		balance_text, HORIZONTAL_ALIGNMENT_LEFT, -1, balance_font_size
	).x
	_check(balance_width <= 116.0,
			"large live currency values fit the shared resource-chip text well")
	var purchase_label := "PULL X10  ·  999999999 TOK"
	var purchase_font_size: int = desktop._fit_font_size(
		desktop.SERIF_BOLD, purchase_label, 180.0, 15, 9
	)
	var purchase_width: float = desktop.SERIF_BOLD.get_string_size(
		purchase_label, HORIZONTAL_ALIGNMENT_LEFT, -1, purchase_font_size
	).x
	_check(purchase_width <= 180.0 and purchase_font_size <= 15,
			"long dynamic action labels shrink to stay inside their hit rectangle")
	var wrap_layout: Dictionary = desktop._wrap_text_layout(
		desktop.SANS, "UNBROKENIDENTIFIERWITHNOSPACESANDMORECHARACTERS", 72.0, 12, 2
	)
	var wrapped_lines: Array = wrap_layout["lines"]
	var wrapped_widths_fit := not wrapped_lines.is_empty()
	for wrapped_line in wrapped_lines:
		var line_width: float = desktop.SANS.get_string_size(
			str(wrapped_line), HORIZONTAL_ALIGNMENT_LEFT, -1, 12
		).x
		wrapped_widths_fit = wrapped_widths_fit and line_width <= 72.0
	_check(wrapped_lines.size() == 2 and bool(wrap_layout["truncated"]) and wrapped_widths_fit,
			"shared text wrapping splits long tokens and reports capped copy without horizontal overflow")
	var route_paths: Dictionary = desktop.CAMPAIGN_ROUTE_BACKDROP_PATHS
	var campaign_routes_ok: bool = route_paths.size() == desktop.GAME_STATE.CAMPAIGN_BIOMES.size()
	for biome in desktop.GAME_STATE.CAMPAIGN_BIOMES:
		var biome_id := str(biome.get("id", ""))
		var route_path := str(route_paths.get(biome_id, ""))
		campaign_routes_ok = campaign_routes_ok and route_path != "" and FileAccess.file_exists(route_path)
	_check(campaign_routes_ok, "every live campaign biome has a matching selected-route backdrop")
	_check(desktop._async_texture_request_count == 0,
			"the world boot path leaves full-roster portraits and deferred page art unloaded")
	var campaign_map_fallback: Texture2D = desktop._lazy_texture(
		desktop.CAMPAIGN_WORLDMAP_PATH, desktop.WORLD_WILDS
	)
	_check(campaign_map_fallback == desktop.WORLD_WILDS
			and desktop._async_texture_pending.has(desktop.CAMPAIGN_WORLDMAP_PATH),
			"first Campaign map use shows the world fallback while requesting its map art")
	for _campaign_map_wait in range(600):
		desktop._poll_async_textures()
		if desktop._async_texture_cache.has(desktop.CAMPAIGN_WORLDMAP_PATH):
			break
		await process_frame
	var campaign_worldmap_texture: Texture2D = desktop._async_texture_cache.get(
		desktop.CAMPAIGN_WORLDMAP_PATH, desktop.WORLD_WILDS
	) as Texture2D
	_check(campaign_worldmap_texture != null,
			"Campaign overview art enters the lazy texture cache after its first-use request")
	var wayfarer_path: String = desktop.UNIT_PORTRAIT_DIR + "wayfarer.png"
	var portrait_placeholder: Texture2D = desktop._unit_portrait("wayfarer")
	_check(
		portrait_placeholder == desktop.TEX_CARD_FACE
		and desktop._async_texture_pending.has(wayfarer_path),
		"unit portraits first show the neutral face while loading asynchronously"
	)
	for _wait_frame in range(120):
		desktop._poll_async_textures()
		if desktop._async_texture_cache.has(wayfarer_path):
			break
		await process_frame
	_check(desktop._async_texture_cache.has(wayfarer_path),
			"requested unit portrait enters the lazy texture cache")
	var deck_backdrop_path: String = desktop.DECK_ARCHIVE_BACKDROP_PATH
	_check(
		not desktop._async_texture_pending.has(deck_backdrop_path)
		and not desktop._async_texture_cache.has(deck_backdrop_path),
		"the deck-only illustration is not requested on the world boot path"
	)
	var deck_backdrop_fallback: Texture2D = desktop._lazy_texture(
		deck_backdrop_path, desktop.WORLD_WILDS
	)
	_check(
		deck_backdrop_fallback == desktop.WORLD_WILDS
		and desktop._async_texture_pending.has(deck_backdrop_path),
		"first deck art request keeps the world texture visible while it loads"
	)
	for _deck_wait_frame in range(120):
		desktop._poll_async_textures()
		if desktop._async_texture_cache.has(deck_backdrop_path):
			break
		await process_frame
	_check(
		desktop._async_texture_cache.has(deck_backdrop_path),
		"deck illustration enters the lazy cache after the request completes"
	)
	var market_backdrop_fallback: Texture2D = desktop._lazy_texture(
		desktop.MARKET_HALL_BG_PATH, desktop.WORLD_SETTLEMENT
	)
	_check(market_backdrop_fallback == desktop.WORLD_SETTLEMENT
			and desktop._async_texture_pending.has(desktop.MARKET_HALL_BG_PATH),
			"first Market visit keeps a matching settlement fallback while its backdrop loads")
	for _market_backdrop_wait in range(600):
		desktop._poll_async_textures()
		if desktop._async_texture_cache.has(desktop.MARKET_HALL_BG_PATH):
			break
		await process_frame
	_check(desktop._async_texture_cache.has(desktop.MARKET_HALL_BG_PATH),
			"Market backdrop enters the lazy cache on first use")
	var skill_icon_load_requests_ok := true
	var skill_icon_paths: Array[String] = []
	for skill_icon_path_value in desktop.SKILL_ICON_PATHS.values():
		var skill_icon_path: String = str(skill_icon_path_value)
		skill_icon_paths.append(skill_icon_path)
		var skill_icon_fallback: Texture2D = desktop._lazy_texture(skill_icon_path, desktop.ICONS["forge"])
		if skill_icon_fallback != desktop.ICONS["forge"] or not desktop._async_texture_pending.has(skill_icon_path):
			skill_icon_load_requests_ok = false
	var all_skill_icons_loaded := false
	for _skill_icon_wait in range(600):
		desktop._poll_async_textures()
		all_skill_icons_loaded = not skill_icon_paths.is_empty()
		for skill_icon_path in skill_icon_paths:
			if not desktop._async_texture_cache.has(skill_icon_path):
				all_skill_icons_loaded = false
		if all_skill_icons_loaded:
			break
		await process_frame
	_check(skill_icon_load_requests_ok and all_skill_icons_loaded,
			"large skill illustrations request lazily and resolve on first Card Info use")
	var every_relic_icon_path_exists := not GAME.ARTIFACTS.is_empty()
	for artifact_value in GAME.ARTIFACTS:
		var artifact: Dictionary = artifact_value
		var relic_icon_path: String = desktop.RELIC_ICON_DIR + str(artifact.get("id", "")) + ".png"
		every_relic_icon_path_exists = every_relic_icon_path_exists \
				and str(artifact.get("id", "")) != "" and FileAccess.file_exists(relic_icon_path)
	var first_market_icon_ids: Array[String] = []
	for market_item_value in desktop._shop_page_items():
		var market_item: Dictionary = market_item_value
		var market_icon_id := str(market_item.get("id", ""))
		if market_icon_id == "":
			continue
		first_market_icon_ids.append(market_icon_id)
		desktop._relic_icon(market_icon_id, desktop.ICONS["shop"])
	var first_market_icons_loaded := false
	for _market_icon_wait in range(600):
		desktop._poll_async_textures()
		var all_market_icons_loaded := not first_market_icon_ids.is_empty()
		for market_icon_id in first_market_icon_ids:
			var market_icon_path: String = desktop.RELIC_ICON_DIR + market_icon_id + ".png"
			all_market_icons_loaded = all_market_icons_loaded \
					and desktop._async_texture_cache.has(market_icon_path)
		first_market_icons_loaded = all_market_icons_loaded
		if first_market_icons_loaded:
			break
		await process_frame
	var first_market_icons_are_individual := first_market_icons_loaded
	var first_market_texture_ids := {}
	for market_icon_id in first_market_icon_ids:
		var icon_texture: Texture2D = desktop._relic_icon(market_icon_id, desktop.ICONS["shop"])
		var texture_id := icon_texture.get_instance_id() if icon_texture != null else 0
		first_market_icons_are_individual = first_market_icons_are_individual \
				and icon_texture != desktop.ICONS["shop"] and icon_texture.get_width() > 0 \
				and not first_market_texture_ids.has(texture_id)
		first_market_texture_ids[texture_id] = true
	_check(every_relic_icon_path_exists and first_market_icons_loaded and first_market_icons_are_individual,
			"all owned relic definitions and settled first-page Market offers resolve to distinct production icons, not the shared fallback")
	var saved_market_cache: Dictionary = desktop._async_texture_cache.duplicate()
	var saved_market_usage: Dictionary = desktop._async_texture_last_use.duplicate()
	var saved_market_pending: Dictionary = desktop._async_texture_pending.duplicate()
	var saved_market_failed: Dictionary = desktop._async_texture_failed.duplicate()
	var saved_market_request_count: int = desktop._async_texture_request_count
	var saved_market_ready_count: int = desktop._async_texture_ready_count
	var saved_market_clock: int = desktop._async_texture_clock
	var saved_market_modal := str(desktop.modal)
	var saved_market_tab := str(desktop.shop_tab)
	var saved_reduced_motion: bool = desktop.game.reduced_motion
	var first_showcase_ids: Array[String] = first_market_icon_ids.slice(
		0, mini(3, first_market_icon_ids.size())
	)
	for market_icon_id in first_showcase_ids:
		var market_icon_path: String = desktop.RELIC_ICON_DIR + market_icon_id + ".png"
		desktop._async_texture_cache.erase(market_icon_path)
		desktop._async_texture_last_use.erase(market_icon_path)
		desktop._async_texture_pending.erase(market_icon_path)
		desktop._async_texture_failed.erase(market_icon_path)
	desktop.modal = "shop"
	desktop.shop_tab = "relics"
	desktop.game.reduced_motion = true
	desktop._viewport_sync_key = ""
	desktop._build_shop_showcases()
	desktop._sync_viewport_updates()
	var showcase_materials_start_on_fallback: bool = not desktop.shop_showcases.is_empty()
	var showcase_pedestals_materialized: bool = not desktop.shop_showcases.is_empty()
	var showcase_pedestals_stay_dark: bool = not desktop.shop_showcases.is_empty()
	var showcase_lights_are_bounded: bool = not desktop.shop_showcases.is_empty()
	for showcase_value in desktop.shop_showcases:
		var showcase: Dictionary = showcase_value
		var icon_material := showcase.get("icon_material") as StandardMaterial3D
		showcase_materials_start_on_fallback = showcase_materials_start_on_fallback \
				and icon_material != null and icon_material.albedo_texture == desktop.ICONS["shop"]
		var pedestal_root := showcase.get("pedestal_root") as Node3D
		var pedestal_material := showcase.get("pedestal_material") as StandardMaterial3D
		var pedestal_mesh_count := 0
		var pedestal_overrides_match := pedestal_root != null and pedestal_material != null
		if pedestal_root is MeshInstance3D and pedestal_material != null:
			pedestal_mesh_count += 1
			pedestal_overrides_match = (pedestal_root as MeshInstance3D).material_override == pedestal_material
		if pedestal_root != null and pedestal_material != null:
			for mesh_value in pedestal_root.find_children("*", "MeshInstance3D", true, false):
				var mesh_node := mesh_value as MeshInstance3D
				if mesh_node != null:
					pedestal_mesh_count += 1
					pedestal_overrides_match = pedestal_overrides_match \
							and mesh_node.material_override == pedestal_material
		var pedestal_color := pedestal_material.albedo_color if pedestal_material != null else Color.WHITE
		showcase_pedestals_materialized = showcase_pedestals_materialized \
				and pedestal_mesh_count > 0 and pedestal_overrides_match
		showcase_pedestals_stay_dark = showcase_pedestals_stay_dark \
				and pedestal_color.r < 0.35 and pedestal_color.g < 0.4 and pedestal_color.b < 0.45
		var warm_light := showcase.get("warm_light") as OmniLight3D
		var cool_light := showcase.get("cool_light") as OmniLight3D
		showcase_lights_are_bounded = showcase_lights_are_bounded \
				and warm_light != null and cool_light != null \
				and warm_light.light_energy <= 1.35 and cool_light.light_energy <= 0.95
	_check(showcase_pedestals_materialized and showcase_pedestals_stay_dark
			and showcase_lights_are_bounded,
			"Market pedestal GLBs receive a dark-stone override and restrained warm/cool lights instead of washing to pale material")
	var showcase_icons_refreshed := false
	for _showcase_icon_wait in range(600):
		desktop._poll_async_textures()
		var all_showcase_icons_refreshed := not first_showcase_ids.is_empty()
		for showcase_value in desktop.shop_showcases:
			var showcase: Dictionary = showcase_value
			var icon_id := str(showcase.get("icon_id", ""))
			var icon_path: String = desktop.RELIC_ICON_DIR + icon_id + ".png"
			var icon_material := showcase.get("icon_material") as StandardMaterial3D
			var loaded_icon := desktop._async_texture_cache.get(icon_path) as Texture2D
			all_showcase_icons_refreshed = all_showcase_icons_refreshed \
					and icon_material != null and loaded_icon != null \
					and icon_material.albedo_texture == loaded_icon
		showcase_icons_refreshed = all_showcase_icons_refreshed
		if showcase_icons_refreshed:
			break
		await process_frame
	var reduced_showcase_viewports_rearmed := true
	var showcase_worlds_isolated: bool = not desktop.shop_showcases.is_empty()
	for showcase_value in desktop.shop_showcases:
		var showcase: Dictionary = showcase_value
		var showcase_view := showcase.get("view") as SubViewport
		reduced_showcase_viewports_rearmed = reduced_showcase_viewports_rearmed \
				and showcase_view != null \
				and showcase_view.render_target_update_mode == SubViewport.UPDATE_ONCE
		showcase_worlds_isolated = showcase_worlds_isolated \
				and showcase_view != null and showcase_view.own_world_3d
	var showcase_view_images_distinct := false
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		showcase_view_images_distinct = not desktop.shop_showcases.is_empty()
		var showcase_image_signatures := {}
		for showcase_value in desktop.shop_showcases:
			var showcase: Dictionary = showcase_value
			var showcase_view := showcase.get("view") as SubViewport
			var view_texture := showcase_view.get_texture() as Texture2D if showcase_view != null else null
			var view_image: Image = view_texture.get_image() if view_texture != null else null
			var image_signature := view_image.get_data().hex_encode() if view_image != null else ""
			showcase_view_images_distinct = showcase_view_images_distinct \
					and not image_signature.is_empty() \
					and not showcase_image_signatures.has(image_signature)
			showcase_image_signatures[image_signature] = true
		_check(showcase_view_images_distinct,
				"Market showcase viewports render distinct relic images")
	else:
		print("Skipping Market viewport pixel-signature assertion: headless mode does not draw frame_post_draw")
	_check(showcase_materials_start_on_fallback and showcase_icons_refreshed
			and reduced_showcase_viewports_rearmed and showcase_worlds_isolated,
			"Market 3D showcases replace the lazy fallback and isolate each relic world in reduced motion")
	for showcase_value in desktop.shop_showcases:
		var showcase: Dictionary = showcase_value
		var showcase_view := showcase.get("view") as SubViewport
		if showcase_view != null:
			showcase_view.queue_free()
	desktop.shop_showcases.clear()
	await process_frame
	desktop._async_texture_cache = saved_market_cache
	desktop._async_texture_last_use = saved_market_usage
	desktop._async_texture_pending = saved_market_pending
	desktop._async_texture_failed = saved_market_failed
	desktop._async_texture_request_count = saved_market_request_count
	desktop._async_texture_ready_count = saved_market_ready_count
	desktop._async_texture_clock = saved_market_clock
	desktop.modal = saved_market_modal
	desktop.shop_tab = saved_market_tab
	desktop.game.reduced_motion = saved_reduced_motion
	desktop._viewport_sync_key = ""
	desktop._sync_viewport_updates()
	var saved_texture_cache: Dictionary = desktop._async_texture_cache.duplicate()
	var saved_texture_usage: Dictionary = desktop._async_texture_last_use.duplicate()
	desktop._async_texture_cache.clear()
	desktop._async_texture_last_use.clear()
	for cache_index in range(desktop.LAZY_TEXTURE_CACHE_LIMIT + 1):
		var cache_path := "res://test-cache/%d.png" % cache_index
		desktop._async_texture_cache[cache_path] = desktop.TEX_CARD_FACE
		desktop._async_texture_last_use[cache_path] = cache_index
	desktop._trim_lazy_texture_cache()
	var oldest_test_path := "res://test-cache/0.png"
	var newest_test_path := "res://test-cache/%d.png" % desktop.LAZY_TEXTURE_CACHE_LIMIT
	_check(desktop._async_texture_cache.size() == desktop.LAZY_TEXTURE_CACHE_LIMIT
			and not desktop._async_texture_cache.has(oldest_test_path)
			and desktop._async_texture_cache.has(newest_test_path),
			"lazy texture cache evicts the least recently used entries at its cap")
	desktop._async_texture_cache = saved_texture_cache
	desktop._async_texture_last_use = saved_texture_usage
	desktop.fx.ping(Vector2(512, 512), Color("78c6c6"), 104.0)
	_check(desktop.fx._ping_life.size() == 1, "pooled UI ping starts a bounded confirmation echo")
	desktop.fx._update_pings(1.0)
	_check(desktop.fx._ping_life.is_empty(), "pooled UI ping expires and releases its slot")
	for i in range(desktop.fx.POOL_PINGS + 4):
		desktop.fx.ping(Vector2(512, 512), Color("78c6c6"), 104.0)
	_check(desktop.fx._ping_life.size() == desktop.fx.POOL_PINGS,
			"rapid confirmations cannot grow beyond the fixed ping pool")
	desktop.fx._update_pings(1.0)
	desktop.fx.ping(Vector2(512, 512), Color("78c6c6"), 104.0)
	_check(desktop.fx._ping_life.size() == 1, "a live ping exists before reduced motion is enabled")
	desktop.game.reduced_motion = true
	desktop.fx._update_pings(0.01)
	_check(desktop.fx._ping_life.is_empty(), "enabling reduced motion clears live UI pings")
	desktop.fx.ping(Vector2(512, 512), Color("78c6c6"), 104.0)
	_check(desktop.fx._ping_life.is_empty(), "reduced motion suppresses new travelling UI pings")
	var picker_one_page: bool = desktop._sparring_picker_page_count(10) == 1
	var picker_two_pages: bool = desktop._sparring_picker_page_count(11) == 2
	_check(picker_one_page and picker_two_pages,
			"sparring picker paginates owned units beyond one visible list")
	var picker_owned_before: Array = desktop.game.owned.duplicate()
	desktop.game.owned.clear()
	for picker_unit in desktop.game.all_units():
		desktop.game.owned.append(str(picker_unit["id"]))
	desktop.game._ensure_sparring()
	var busy_picker_unit_id := str(desktop.game.all_units()[0]["id"])
	desktop.game.sparring_slots[0] = {"unit": busy_picker_unit_id, "ends_at": 0.0}
	_check(desktop._sparring_picker_units().size() == desktop.game.all_units().size(),
			"sparring picker retains every owned unit instead of truncating the roster")
	desktop.sparring_pick = 0
	desktop.sparring_picker_page = 0
	desktop._desktop_sparring_click(desktop.SPARRING_PICKER_PAGE_NEXT.get_center())
	_check(desktop.sparring_picker_page == 1, "sparring picker next page exposes later owned units")
	desktop._desktop_sparring_click(desktop.SPARRING_PICKER_PAGE_BACK.get_center())
	_check(desktop.sparring_picker_page == 0, "sparring picker returns to the first unit page")
	var picker_hint: Rect2 = desktop.SPARRING_PICKER_KEYBOARD_HINT_RECT
	_check(desktop.SPARRING_PICKER_RECT.encloses(picker_hint)
			and not picker_hint.intersects(desktop._sparring_picker_rect(0).grow(3.0))
			and not picker_hint.intersects(desktop.SPARRING_PICKER_CLOSE.grow(3.0))
			and desktop.SPARRING_PICKER_RECT.encloses(desktop._sparring_picker_rect(9)),
			"sparring picker keyboard guidance stays clear of the dense roster and actions")
	desktop.opening_intro_active = false
	desktop.modal = "sparring"
	desktop._desktop_click(desktop._nav_rect(1).get_center())
	_check(desktop.sparring_pick == 0 and desktop.modal == "sparring",
			"a picker veil consumes footer clicks instead of opening the hidden Deck page")
	_check(desktop._is_interactive(desktop.SPARRING_PICKER_PAGE_NEXT.get_center() + desktop.PAGE_CENTER_OFFSET)
			and desktop._is_interactive(desktop.SPARRING_PICKER_CLOSE.get_center() + desktop.PAGE_CENTER_OFFSET)
			and not desktop._is_interactive(desktop._sparring_picker_rect(0).get_center()
				+ desktop.PAGE_CENTER_OFFSET)
			and not desktop._is_interactive(desktop.SPARRING_PICKER_RECT.position
				+ Vector2(20, 40) + desktop.PAGE_CENTER_OFFSET)
			and not desktop._is_interactive(desktop._nav_rect(1).get_center()),
			"picker hit-testing admits only enabled controls and excludes the hidden footer")
	desktop.sparring_picker_keyboard_focus = false
	desktop.sparring_picker_focus_index = 0
	var picker_keyboard_tab := InputEventKey.new()
	picker_keyboard_tab.keycode = KEY_TAB
	picker_keyboard_tab.pressed = true
	desktop._unhandled_key_input(picker_keyboard_tab)
	var picker_keyboard_targets: Array = desktop._sparring_picker_focus_targets()
	var first_picker_unit_focus := -1
	var first_picker_focus_row := -1
	var picker_next_focus := -1
	for target_index in range(picker_keyboard_targets.size()):
		var focus_target: Dictionary = picker_keyboard_targets[target_index]
		if str(focus_target.get("kind", "")) == "unit" and first_picker_unit_focus < 0:
			first_picker_unit_focus = target_index
			first_picker_focus_row = int(focus_target.get("row", -1))
		if str(focus_target.get("kind", "")) == "page_next":
			picker_next_focus = target_index
	var first_picker_focus_available := false
	if first_picker_focus_row >= 0:
		var first_picker_focus_unit: Dictionary = desktop._sparring_picker_units()[first_picker_focus_row]
		first_picker_focus_available = not desktop._sparring_unit_busy(str(first_picker_focus_unit["id"]))
	_check(desktop.sparring_picker_keyboard_focus
			and desktop.sparring_picker_focus_index == first_picker_unit_focus
			and first_picker_unit_focus >= 0
			and first_picker_focus_row == 1
			and first_picker_focus_available
			and desktop._sparring_picker_focus_rect() == picker_keyboard_targets[first_picker_unit_focus]["rect"],
			"Tab skips a busy recruit and visibly focuses the first available unit")
	for step in range(maxi(0, picker_next_focus - desktop.sparring_picker_focus_index)):
		desktop._unhandled_key_input(picker_keyboard_tab)
	_check(picker_next_focus >= 0 and desktop.sparring_picker_focus_index == picker_next_focus
			and desktop._sparring_picker_focus_rect() == desktop.SPARRING_PICKER_PAGE_NEXT,
			"keyboard traversal reaches the picker next-page control")
	var picker_keyboard_enter := InputEventKey.new()
	picker_keyboard_enter.keycode = KEY_ENTER
	picker_keyboard_enter.pressed = true
	desktop._unhandled_key_input(picker_keyboard_enter)
	var picker_page_one_targets: Array = desktop._sparring_picker_focus_targets()
	var page_one_first_unit_focus := -1
	for target_index in range(picker_page_one_targets.size()):
		if str(picker_page_one_targets[target_index].get("kind", "")) == "unit":
			page_one_first_unit_focus = target_index
			break
	_check(desktop.sparring_picker_page == 1 and desktop.sparring_picker_keyboard_focus
			and desktop.sparring_picker_focus_index == page_one_first_unit_focus
			and page_one_first_unit_focus >= 0,
			"Enter advances picker pages and returns keyboard focus to the first available unit")
	var picker_keyboard_left := InputEventKey.new()
	picker_keyboard_left.keycode = KEY_LEFT
	picker_keyboard_left.pressed = true
	desktop._unhandled_key_input(picker_keyboard_left)
	_check(desktop._sparring_picker_focus_rect() == desktop.SPARRING_PICKER_PAGE_BACK,
			"left navigation reaches the previous-page control")
	desktop._unhandled_key_input(picker_keyboard_enter)
	_check(desktop.sparring_picker_page == 0 and desktop.sparring_picker_keyboard_focus,
			"Enter returns to the previous picker page without dropping keyboard focus")
	var picker_page_zero_targets: Array = desktop._sparring_picker_focus_targets()
	var picker_close_focus: int = picker_page_zero_targets.size() - 1
	for step in range(picker_page_zero_targets.size()):
		if desktop.sparring_picker_focus_index == picker_close_focus:
			break
		desktop._unhandled_key_input(picker_keyboard_tab)
	_check(desktop._sparring_picker_focus_rect() == desktop.SPARRING_PICKER_CLOSE,
			"keyboard traversal reaches the visible picker Close action")
	desktop._unhandled_key_input(picker_keyboard_enter)
	_check(desktop.sparring_pick == -1 and not desktop.sparring_picker_keyboard_focus,
			"Enter activates the focused Close action without assigning a unit")
	desktop.sparring_pick = 0
	desktop.sparring_picker_keyboard_focus = true
	desktop.sparring_picker_focus_index = 1
	var picker_escape := InputEventKey.new()
	picker_escape.keycode = KEY_ESCAPE
	picker_escape.pressed = true
	desktop._unhandled_key_input(picker_escape)
	_check(desktop.sparring_pick == -1 and desktop.sparring_picker_page == 0
			and not desktop.sparring_picker_keyboard_focus,
			"Escape closes the picker and clears its keyboard focus state")
	desktop.sparring_info = 0
	desktop._desktop_click(desktop._nav_rect(1).get_center())
	_check(desktop.sparring_info == -1 and desktop.modal == "sparring",
			"an outside click dismisses sparring details without routing through the footer")
	desktop.modal = ""
	desktop.sparring_picker_page = 0
	desktop.game.owned = picker_owned_before
	desktop.game._ensure_sparring()
	desktop.game.sparring_slots[0] = {"unit": "warden", "ends_at": 0.0}
	desktop.sparring_ready_seen[0] = false
	desktop.modal = "sparring"
	desktop._update_sparring_ready_fx()
	var ready_text_static := false
	for label in desktop.fx._texts:
		if label.visible and label.text == "DRILL READY" and label.rise == 0.0 and not label.pop:
			ready_text_static = true
	_check(ready_text_static, "reduced motion retains a still drill-ready confirmation")
	desktop.sparring_info = 0
	var sparring_info_tab := InputEventKey.new()
	sparring_info_tab.keycode = KEY_TAB
	sparring_info_tab.pressed = true
	desktop._unhandled_key_input(sparring_info_tab)
	_check(desktop.sparring_info_keyboard_focus
			and desktop.sparring_info_focus_index == desktop.SPARRING_INFO_FOCUS_ACTION,
			"sparring slot details focus the primary action from the keyboard")
	var sparring_info_down := InputEventKey.new()
	sparring_info_down.keycode = KEY_DOWN
	sparring_info_down.pressed = true
	desktop._unhandled_key_input(sparring_info_down)
	var sparring_info_enter := InputEventKey.new()
	sparring_info_enter.keycode = KEY_ENTER
	sparring_info_enter.pressed = true
	desktop._unhandled_key_input(sparring_info_enter)
	_check(desktop.sparring_info == -1 and desktop.modal == "sparring",
			"keyboard can move to and activate Close without changing the sparring page")
	desktop.sparring_info = 0
	var sparring_info_escape := InputEventKey.new()
	sparring_info_escape.keycode = KEY_ESCAPE
	sparring_info_escape.pressed = true
	desktop._unhandled_key_input(sparring_info_escape)
	_check(desktop.sparring_info == -1 and not desktop.sparring_info_keyboard_focus,
			"Escape dismisses sparring details and clears its focus")
	desktop.modal = ""
	desktop.game.reduced_motion = false
	# Result rewards reveal once at the chest boundary, then settle to one still pose
	# under reduced motion.
	desktop.fx.clear_all()
	desktop.battle_reward = 60
	desktop.battle_dungeon_artifact = ""
	desktop._open_results(true)
	_check(desktop.results_t == 0.0 and not desktop.results_reward_audio_played
			and desktop.results_keyboard_focus,
			"ordinary victory begins with its reward reveal and a visible Return focus")
	desktop._update_results(0.9)
	_check(not desktop.results_reward_audio_played, "reward audio waits until the chest reveal")
	desktop._update_results(0.11)
	_check(desktop.results_t >= 1.0 and desktop.results_reward_audio_played,
			"crossing the chest reveal plays reward audio once")
	desktop._update_results(0.1)
	_check(desktop.results_reward_audio_played, "later result frames do not replay reward audio")
	desktop.fx.clear_all()
	desktop.game.reduced_motion = true
	desktop._open_results(true)
	_check(desktop.results_t == 1.0 and desktop.results_reduced_settled
			and desktop._results_time_for_presentation() == 1.0,
			"reduced-motion victory opens fully settled")
	_check(desktop.results_reward_audio_played and desktop.fx._flights.is_empty()
			and desktop.fx._glow_life.is_empty(),
			"reduced-motion result keeps its success sound without reward travel or glow")
	desktop._update_results(0.5)
	_check(desktop.results_t == 1.0 and desktop.results_reward_audio_played,
			"reduced-motion result remains static and does not retrigger audio")
	desktop.fx.clear_all()
	desktop.game.reduced_motion = false
	desktop._open_results(true)
	desktop._update_results(0.4)
	desktop.game.reduced_motion = true
	desktop._update_results(0.016)
	_check(desktop.results_t == 1.0 and desktop.results_reduced_settled
			and desktop.results_reward_audio_played and desktop.fx._flights.is_empty(),
			"enabling reduced motion mid-result settles visuals and preserves one success cue")
	desktop._open_results(false)
	_check(not desktop.results_reward_audio_played, "defeat does not play victory reward audio")
	desktop.results_open = false
	desktop.game.reduced_motion = false
	desktop.transitions_enabled = false
	# First-run intro is skippable without letting the underlying world react.
	desktop.opening_intro_active = false
	desktop.opening_intro_closing = false
	desktop.game.reduced_motion = false
	desktop.game.opening_seen = false
	desktop._start_opening_intro()
	_check(desktop.opening_intro_active, "first-run opening starts")
	_check(not desktop._is_interactive(Vector2(180, 1010)), "intro blocks bottom navigation")
	desktop._desktop_click(Vector2(180, 1010))
	_check(desktop.opening_intro_active and desktop.modal == "", "world click cannot pass through the intro")
	_check(desktop._is_interactive(desktop.OPENING_SKIP_RECT.get_center()), "intro skip control is interactive")
	desktop._desktop_click(desktop.OPENING_SKIP_RECT.get_center())
	_check(desktop.opening_intro_closing and desktop.game.opening_seen, "skip records the opening and starts its exit")
	desktop._desktop_click(Vector2(500, 1010))
	_check(desktop.modal == "", "normal navigation stays blocked during the intro fade")
	desktop._process_opening_intro(desktop.OPENING_EXIT_TIME)
	_check(not desktop.opening_intro_active, "intro exit returns to the world")
	# Reduced motion presents a static begin prompt and a click dismisses it.
	desktop.game.opening_seen = false
	desktop.game.reduced_motion = true
	desktop._start_opening_intro()
	_check(desktop.opening_intro_time >= desktop.OPENING_BEGIN_START, "reduced motion opens on the static begin card")
	_check(desktop._is_interactive(desktop.OPENING_BEGIN_RECT.get_center()), "static begin control is interactive")
	desktop._desktop_click(desktop.OPENING_BEGIN_RECT.get_center())
	_check(not desktop.opening_intro_active and desktop.game.opening_seen, "begin dismisses and persists the reduced-motion intro")
	desktop.game.reduced_motion = false
	desktop.game.opening_seen = false
	desktop._start_opening_intro()
	var intro_enter := InputEventKey.new()
	intro_enter.pressed = true
	intro_enter.keycode = KEY_ENTER
	desktop._unhandled_key_input(intro_enter)
	_check(desktop.opening_intro_closing and desktop.game.opening_seen, "Enter dismisses and persists the opening")
	desktop._process_opening_intro(desktop.OPENING_EXIT_TIME)
	_check(not desktop.opening_intro_active, "keyboard dismissal finishes the intro fade")
	_check(desktop.modal == "", "desktop starts in the world")
	desktop.modal = "sparring"
	desktop.sparring_pick = 0
	desktop.sparring_picker_page = 1
	var deck_picker_escape := InputEventKey.new()
	deck_picker_escape.keycode = KEY_ESCAPE
	deck_picker_escape.pressed = true
	desktop._unhandled_key_input(deck_picker_escape)
	_check(
		desktop.sparring_pick == -1 and desktop.sparring_picker_page == 0,
		"Escape closes the sparring picker and resets its page"
	)
	desktop.modal = ""
	desktop.world_offset = 0.0
	desktop.target_offset = 0.0
	_check(desktop.WORLD_VIEW == Rect2(0, 126, 1920, 832),
			"World artwork fills the reference map field between the shared shell rails")
	var tower_marker: Vector2 = desktop._world_marker_position(desktop.WORLD_PLACES[0])
	var reference_campaign_marker: Vector2 = desktop._world_marker_position(desktop.WORLD_PLACES[2])
	var dungeon_marker: Vector2 = desktop._world_marker_position(desktop.WORLD_PLACES[1])
	_check(tower_marker.x < reference_campaign_marker.x and reference_campaign_marker.x < dungeon_marker.x
			and absf(reference_campaign_marker.x - desktop.WORLD_VIEW.get_center().x) < 1.0,
			"the Campaign medallion remains centered between the first-page destinations")
	_check(desktop._world_visible_places().size() == 5,
			"the first World page exposes all five labeled destinations")
	var marker_corner_gap := tower_marker + Vector2(100.0, -50.0)
	var tower_label_point := tower_marker + Vector2(0.0, 75.0)
	_check(desktop._world_marker_contains_point(tower_marker, tower_marker)
			and desktop._world_marker_contains_point(tower_marker, tower_label_point)
			and desktop._is_interactive(tower_marker)
			and desktop._is_interactive(tower_label_point)
			and not desktop._world_marker_contains_point(tower_marker, marker_corner_gap)
			and not desktop._is_interactive(marker_corner_gap),
			"world marker hit testing follows the circle and label envelope, excluding decorative corners")
	_check(desktop.WORLD_PAGE_BACK == Rect2(1505, 510, 160, 60)
			and desktop.WORLD_PAGE_NEXT == Rect2(1680, 510, 172, 60),
			"World page navigation retains its established smoke-test click bounds")
	_check(desktop._is_interactive(desktop.WORLD_PAGE_NEXT.get_center()),
			"the visible Settlement page control is interactive")
	desktop._desktop_click(desktop.WORLD_PAGE_NEXT.get_center())
	_check(desktop.target_offset == 720.0, "World page control advances to the Settlement map")
	desktop.world_offset = 720.0
	desktop.target_offset = 720.0
	_check(desktop._world_visible_places().size() == 6,
			"the Settlement page exposes all six secondary destinations")
	desktop._desktop_click(desktop.WORLD_PAGE_BACK.get_center())
	_check(desktop.target_offset == 0.0, "World page control returns to the Wilds map")
	desktop.world_offset = 0.0
	desktop.target_offset = 0.0
	var water_start: Vector2 = desktop._world_art_position(desktop.WORLD_WILDS, 0, desktop.WATER_GLINTS[0][3])
	_check(desktop._world_panel_rect(0).has_point(water_start), "water anchor maps inside its image")
	desktop.world_offset = 360.0
	var water_mid: Vector2 = desktop._world_art_position(desktop.WORLD_WILDS, 0, desktop.WATER_GLINTS[0][3])
	_check(is_equal_approx(water_mid.x - water_start.x, -desktop.WORLD_VIEW.size.x / 2.0), "water anchor follows the page during swiping")
	desktop.world_offset = 720.0
	var lamp: Dictionary = desktop.WORLD_LANTERNS[1]
	var lamp_at_end: Vector2 = desktop._world_art_position(desktop.WORLD_SETTLEMENT, 1, lamp["point"])
	_check(desktop.WORLD_VIEW.has_point(lamp_at_end), "settlement light is positioned inside the second page")
	desktop.world_offset = 360.0
	var lamp_mid: Vector2 = desktop._world_art_position(desktop.WORLD_SETTLEMENT, 1, lamp["point"])
	_check(is_equal_approx(lamp_mid.x - lamp_at_end.x, desktop.WORLD_VIEW.size.x / 2.0), "settlement light follows its artwork during swiping")
	for step in range(21):
		desktop.world_offset = float(step) * 36.0
		var panel_a: Rect2 = desktop._world_panel_rect(0)
		var panel_b: Rect2 = desktop._world_panel_rect(1)
		_check(panel_a.position.x <= desktop.WORLD_VIEW.position.x and panel_b.end.x >= desktop.WORLD_VIEW.end.x and panel_a.end.x >= panel_b.position.x, "world has no geometric gap at swipe step %d" % step)
	desktop.world_offset = 0.0
	desktop._desktop_down(Vector2(1000, 650))
	desktop._desktop_move(Vector2(350, 650))
	desktop._desktop_up(Vector2(350, 650))
	_check(desktop.target_offset == 720.0, "dragging left selects the second world page")
	desktop.world_offset = 720.0
	desktop._desktop_down(Vector2(350, 650))
	desktop._desktop_move(Vector2(1000, 650))
	desktop._desktop_up(Vector2(1000, 650))
	_check(desktop.target_offset == 0.0, "dragging right returns to the first world page")
	desktop.world_offset = 360.0
	var left_panel: Rect2 = desktop._world_panel_rect(0)
	var right_panel: Rect2 = desktop._world_panel_rect(1)
	_check(is_equal_approx(left_panel.end.x - right_panel.position.x, desktop.WORLD_OVERLAP), "world panels overlap at the join")
	_check(left_panel.has_point(Vector2(desktop.WORLD_VIEW.position.x, 200)) and right_panel.has_point(Vector2(desktop.WORLD_VIEW.end.x - 1, 200)), "both panels cover the viewport during a swipe")
	desktop.game.reduced_motion = false
	desktop.elapsed = 0.0
	desktop._atmos_t = 0.0
	var native_atmosphere: Object = desktop.native_atmosphere
	desktop.native_atmosphere = null
	var atmosphere_a: Vector3 = desktop._world_atmosphere_state()
	var lantern_a: float = desktop._world_lantern_intensity(0)
	var water_a: Vector3 = desktop._world_water_glint_state(0, 0)
	var ember_a: Vector3 = desktop._world_ember_state(0)
	desktop.elapsed = 5.0
	desktop._atmos_t = 5.0
	_check(desktop._world_atmosphere_state() != atmosphere_a, "cloud and ray motion works without native effects")
	_check(not is_equal_approx(desktop._world_lantern_intensity(0), lantern_a), "settlement lights flicker over time")
	_check(desktop._world_water_glint_state(0, 0) != water_a, "water glints travel across the painted world")
	_check(desktop._world_ember_state(0) != ember_a, "world embers drift without native effects")
	desktop.game.reduced_motion = true
	var still: Vector3 = desktop._world_atmosphere_state()
	var still_lantern: float = desktop._world_lantern_intensity(0)
	var still_water: Vector3 = desktop._world_water_glint_state(0, 0)
	desktop.elapsed = 30.0
	desktop._atmos_t = 30.0
	_check(desktop._world_atmosphere_state() == still, "reduced-motion atmosphere stays still")
	_check(desktop._world_lantern_intensity(0) == still_lantern, "reduced motion freezes village lights")
	_check(desktop._world_water_glint_state(0, 0) == still_water, "reduced motion parks water glints")
	_check(desktop._world_ember_state(0) == Vector3.ZERO, "reduced motion removes drifting embers")
	desktop.native_atmosphere = native_atmosphere
	desktop.game.reduced_motion = false
	desktop.elapsed = 0.0
	desktop._atmos_t = 0.0
	desktop.world_offset = 720.0
	var town_marker: Vector2 = desktop._world_marker_position(desktop.WORLD_PLACES[5])
	desktop._desktop_click(town_marker)
	_check(desktop.modal == "town", "second-page marker remains clickable")
	_check(desktop.town_viewport == null, "town trophy viewport stays deferred on the services tab")
	var town_service_routes := ["campaign", "inventory", "shop", "summon"]
	var town_services: Array = desktop._town_services()
	var town_service_map_ok := town_services.size() == town_service_routes.size()
	for service_index in range(town_services.size()):
		var service_rect: Rect2 = town_services[service_index][0]
		town_service_map_ok = town_service_map_ok and str(town_services[service_index][1]) == town_service_routes[service_index] \
				and Rect2(0, 0, 1920, 1080).encloses(service_rect) \
				and desktop._is_interactive(service_rect.get_center() + desktop.PAGE_CENTER_OFFSET)
	_check(town_service_map_ok, "Town service cards keep their expected destination routes and exact visible hit areas")
	var town_services_tab_screen: Vector2 = desktop._town_tab_rect(0).get_center() + desktop.PAGE_CENTER_OFFSET
	var town_records_tab_screen: Vector2 = desktop._town_tab_rect(1).get_center() + desktop.PAGE_CENTER_OFFSET
	var town_factions_tab_screen: Vector2 = desktop._town_tab_rect(2).get_center() + desktop.PAGE_CENTER_OFFSET
	var town_tab_gap_screen: Vector2 = Vector2(483, 318) + desktop.PAGE_CENTER_OFFSET
	_check(desktop._is_interactive(town_services_tab_screen) and desktop._is_interactive(town_records_tab_screen)
			and desktop._is_interactive(town_factions_tab_screen)
			and not desktop._is_interactive(town_tab_gap_screen),
			"all Town tab hitboxes match their visible faces without filling the gaps")
	_check(desktop._is_interactive(desktop._nav_rect(0).get_center()),
			"persistent World navigation remains available above the Town page")
	desktop._desktop_click(town_records_tab_screen)
	_check(desktop.town_viewport != null and desktop.town_viewport.get_camera_3d() != null
			and desktop.town_viewport.size == Vector2i(430, 250)
			and desktop.town_viewport.render_target_update_mode == SubViewport.UPDATE_ALWAYS,
			"opening Records lazily creates a bounded, active trophy viewport")
	var town_rotation_before_static: float = desktop.town_medallion_spin.rotation.y
	desktop.game.reduced_motion = true
	desktop._sync_viewport_updates()
	var town_view_is_parked: bool = desktop.town_viewport.render_target_update_mode == SubViewport.UPDATE_ONCE
	desktop._update_town(2.0)
	_check(town_view_is_parked and desktop.town_medallion_spin.rotation.y == town_rotation_before_static,
			"reduced motion parks the Records viewport and freezes its medallion")
	desktop._desktop_click(town_services_tab_screen)
	_check(desktop.town_tab == 0 and desktop.town_viewport.render_target_update_mode == SubViewport.UPDATE_DISABLED,
			"leaving Records disables its inactive viewport")
	desktop.game.reduced_motion = false
	desktop._sync_viewport_updates()
	_send_key(desktop, KEY_TAB)
	_check(desktop.town_keyboard_focus and desktop.town_focus_index == 0
			and desktop._town_tab_focus_rect() == desktop._town_tab_rect(0),
			"Tab visibly focuses the currently selected Town tab")
	_send_key(desktop, KEY_RIGHT)
	_check(desktop.town_focus_index == 1 and desktop.town_tab == 0
			and desktop._town_tab_focus_rect() == desktop._town_tab_rect(1),
			"arrow keys move the visible Town tab focus without silently changing pages")
	_send_key(desktop, KEY_ENTER)
	_check(desktop.town_tab == 1 and desktop.town_keyboard_focus
			and desktop.town_viewport.render_target_update_mode == SubViewport.UPDATE_ALWAYS,
			"Enter activates the focused Records tab and its viewport")
	_send_key(desktop, KEY_LEFT)
	_send_key(desktop, KEY_ENTER)
	_check(desktop.town_tab == 0 and desktop.town_viewport.render_target_update_mode == SubViewport.UPDATE_DISABLED,
			"keyboard focus can return to Services and park the Records viewport")
	_send_key(desktop, KEY_TAB, true)
	_check(desktop.town_focus_index == 2 and desktop._town_tab_focus_rect() == desktop._town_tab_rect(2),
			"Shift-Tab wraps Town tab focus to Factions")
	_send_key(desktop, KEY_ENTER)
	_check(desktop.town_tab == 2, "Enter activates the focused Factions tab")
	desktop._desktop_click(town_factions_tab_screen)
	_check(not desktop.town_keyboard_focus and desktop.town_tab == 2,
			"pointer selects the Factions tab and hands off from Town keyboard focus")
	desktop._desktop_click(town_services_tab_screen)
	_check(desktop.town_tab == 0, "pointer reselects the Services tab")
	var stats: Dictionary = desktop._town_stats()
	_check(stats.has("stars") and stats.has("rites") and stats.has("relics"), "records expose expedition stats")
	var world_nav_center: Vector2 = desktop._nav_rect(0).get_center()
	var forge_service_center: Vector2 = (town_services[1][0] as Rect2).get_center() + desktop.PAGE_CENTER_OFFSET
	desktop._desktop_click(forge_service_center)
	_check(desktop.modal == "inventory", "Town Forge routes to the existing Artifacts inventory")
	desktop._desktop_click(world_nav_center)
	_check(desktop.modal == "", "Artifacts route retains a direct return to World")
	var world_forge_marker: Vector2 = desktop._world_marker_position(desktop.WORLD_PLACES[7])
	desktop._desktop_click(world_forge_marker)
	_check(desktop.modal == "inventory", "Town Forge and the World Forge marker open the same Artifacts page")
	desktop._desktop_click(world_nav_center)
	desktop._desktop_click(town_marker)
	_check(desktop.modal == "town", "Town can be reopened after leaving its Forge route")
	var market_service_center: Vector2 = (town_services[2][0] as Rect2).get_center() + desktop.PAGE_CENTER_OFFSET
	desktop._desktop_click(market_service_center)
	_check(desktop.modal == "shop", "Town Quartermaster routes to the existing Market")
	desktop._desktop_click(world_nav_center)
	var world_market_marker: Vector2 = desktop._world_marker_position(desktop.WORLD_PLACES[10])
	desktop._desktop_click(world_market_marker)
	_check(desktop.modal == "shop", "Town Quartermaster and the World Market marker open the same page")
	desktop._desktop_click(world_nav_center)
	desktop._desktop_click(town_marker)
	var summon_service_center: Vector2 = (town_services[3][0] as Rect2).get_center() + desktop.PAGE_CENTER_OFFSET
	desktop._desktop_click(summon_service_center)
	_check(desktop.modal == "summon", "Town Sigil Summons routes to the existing rite")
	desktop._desktop_click(world_nav_center)
	_check(desktop.modal == "", "Summon retains a direct return to World")
	desktop._desktop_click(town_marker)
	_check(desktop._is_interactive(Vector2(900, 400)), "war table card is interactive")
	desktop._desktop_click(Vector2(900, 400))
	_check(desktop.modal == "campaign", "war table routes to the campaign")
	desktop._desktop_click(Vector2(180, 1010))
	_check(desktop.modal == "", "second-page route can return to the world")
	desktop.world_offset = 0.0
	var campaign_marker: Vector2 = desktop._world_marker_position(desktop.WORLD_PLACES[2])
	_check(desktop.WORLD_VIEW.has_point(campaign_marker), "campaign marker is within widened world")
	desktop._desktop_click(campaign_marker)
	_check(desktop.modal == "campaign", "world campaign marker routes to campaign")
	desktop._desktop_click(Vector2(180, 1010))
	_check(desktop.modal == "", "bottom world button returns to world")
	var campaign_in_nav := false
	for nav_item in desktop.NAV_ITEMS:
		campaign_in_nav = campaign_in_nav or str(nav_item["id"]) == "campaign"
	_check(desktop.NAV_ITEMS.size() == 5 and not campaign_in_nav,
			"campaign is removed from the persistent bottom navigation")
	var nav_modal_cases := {
		"": 0, "campaign": 0, "town": 0, "arena": 0, "sparring": 0,
		"dungeon": 0, "codex": 0, "battle": 0, "deck": 1, "summon": 2,
		"shop": 3, "store": 3, "inventory": 4,
	}
	var saved_nav_modal := str(desktop.modal)
	var parent_tab_mapping_ok := true
	for nav_modal in nav_modal_cases:
		desktop.modal = str(nav_modal)
		parent_tab_mapping_ok = parent_tab_mapping_ok \
				and desktop._shell_current_navigation_index() == int(nav_modal_cases[nav_modal])
	desktop.modal = saved_nav_modal
	_check(parent_tab_mapping_ok,
			"the shared dock keeps the correct parent tab selected on secondary destinations")
	desktop._desktop_click(desktop._nav_rect(1).get_center())
	_check(desktop.modal == "deck", "deck remains reachable in the bottom navigation")
	desktop._desktop_click(desktop._nav_rect(0).get_center())
	_check(desktop.modal == "", "world button returns to the world map")
	desktop._desktop_click(campaign_marker)
	_check(desktop.modal == "campaign", "campaign opens from its world-map landmark")
	_check(desktop.campaign_selected_stage == 0 and not desktop.campaign_biome_open,
			"campaign opens on the frontier-biome overview")
	var campaign_visual_edges: Array = desktop._campaign_edges()
	_check(GAME.STAGES.size() == 100 and campaign_visual_edges.size() == 109
			and campaign_visual_edges.has([0, 1]) and campaign_visual_edges.has([0, 2])
			and campaign_visual_edges.has([1, 3]) and campaign_visual_edges.has([2, 3]),
			"desktop world map preserves the connected 100-node graph and its opening route fork")
	_check(
		campaign_worldmap_texture.get_width() == 1376
		and campaign_worldmap_texture.get_height() == 768,
		"the lazily loaded illustrated world map fills the biome atlas view"
	)
	_check(desktop.CAMPAIGN_WORLD_ROUTE_BENDS.size() == GAME.CAMPAIGN_BIOMES.size() - 1,
			"the overview road links each consecutive biome without changing progression data")
	var route_curve: PackedVector2Array = desktop._campaign_route_curve(Vector2(10, 20), Vector2(110, 20), 20.0)
	_check(route_curve.size() == 25 and route_curve[0] == Vector2(10, 20)
			and route_curve[24] == Vector2(110, 20)
			and absf(route_curve[12].y - 30.0) < 0.01,
			"Campaign road curves preserve endpoints and remain deterministic for hit-aligned nodes")
	_check(desktop.CAMPAIGN_BIOME_POLYGONS.size() == GAME.CAMPAIGN_BIOMES.size(),
			"each campaign biome has its own interactive map region")
	for biome_index in range(GAME.CAMPAIGN_BIOMES.size()):
		var biome_screen_point: Vector2 = desktop._campaign_biome_screen_point(biome_index)
		_check(desktop._campaign_biome_at(biome_screen_point - desktop.PAGE_CENTER_OFFSET) == biome_index
				and desktop._is_interactive(biome_screen_point),
				"biome %02d has an accurate clickable map hotspot" % (biome_index + 1))
	_check(desktop._campaign_biome_at(desktop.CAMPAIGN_OVERVIEW_HUD_RECT.get_center()) == -1,
			"map title card does not intercept a biome hotspot")
	var city_map_point: Vector2 = desktop._campaign_biome_screen_point(0)
	desktop._campaign_update_hover(city_map_point - desktop.PAGE_CENTER_OFFSET)
	_check(desktop.campaign_hover_biome == 0, "hovering a biome selects its glowing outline")
	_check(desktop._campaign_stage_center(0) != desktop._campaign_stage_center(9)
			and desktop.CAMPAIGN_MAP_VIEW.has_point(desktop._campaign_stage_center(9)),
			"each zoomed biome exposes its full level route without a scroll road")
	_check(desktop._campaign_node_rect(0) == Rect2(234, 662, 232, 130)
			and desktop._campaign_node_rect(9) == Rect2(1204, 300, 232, 137),
			"Campaign node hit rectangles remain fixed while their medallion artwork is restyled")
	var detail_panel: Rect2 = desktop.CAMPAIGN_DETAIL_PANEL
	var campaign_actions_fit: bool = detail_panel.encloses(desktop.CAMPAIGN_ENTER_RECT) \
			and detail_panel.encloses(desktop.CAMPAIGN_FRONTIER_RECT) \
			and detail_panel.encloses(desktop.CAMPAIGN_EDIT_DECK_RECT) \
			and detail_panel.encloses(desktop.CAMPAIGN_FORMATION_STATUS_RECT) \
			and detail_panel.encloses(desktop.CAMPAIGN_EVENT_AID_RECT) \
			and detail_panel.encloses(desktop.CAMPAIGN_EVENT_TOLL_RECT) \
			and not desktop.CAMPAIGN_EVENT_AID_RECT.intersects(desktop.CAMPAIGN_EVENT_TOLL_RECT)
	var campaign_map_screen_rect := Rect2(
			desktop.CAMPAIGN_MAP_VIEW.position + desktop.PAGE_CENTER_OFFSET,
			desktop.CAMPAIGN_MAP_VIEW.size)
	_check(campaign_map_screen_rect == desktop.WORLD_VIEW,
			"Campaign overview hit bounds align with the visible World field and stop at the navigation rail")
	_check(desktop.CAMPAIGN_MAP_VIEW.position.y == 126.0
			and detail_panel == Rect2(1534, 150, 436, 786)
			and campaign_actions_fit,
			"Campaign route uses the shared header rail and keeps every relocated visible action inside its hit panel")
	var campaign_formation_status_layout: bool = detail_panel.encloses(
		desktop.CAMPAIGN_FORMATION_STATUS_RECT)
	for roster_top_y in [448.0, 466.0]:
		var final_roster_tile: Rect2 = desktop._campaign_enemy_preview_tile_rect(8, roster_top_y)
		campaign_formation_status_layout = campaign_formation_status_layout \
				and not desktop.CAMPAIGN_FORMATION_STATUS_RECT.intersects(final_roster_tile)
	_check(campaign_formation_status_layout
			and desktop.CAMPAIGN_FORMATION_STATUS_RECT.end.y < 658.0
			and desktop._campaign_formation_status_text() == "8 / 8 UNITS  ·  FORMATION READY"
			and desktop._campaign_battle_action_label(0) == "ENTER BATTLE",
			"Campaign's live formation status stays clear of the nine-card roster and first-clear reward")
	_check(desktop._campaign_kind_label(21) == "TRAVEL EVENT" and desktop._campaign_kind_label(5) == "ELITE BATTLE"
			and desktop._campaign_kind_label(9) == "BIOME GUARDIAN",
			"map nodes distinguish events, elites and guardians")
	var campaign_map_copy_fit := true
	var plaque_copy_width := 230.0
	for map_biome_index in range(GAME.CAMPAIGN_BIOMES.size()):
		var map_biome: Dictionary = GAME.CAMPAIGN_BIOMES[map_biome_index]
		var biome_title_width: float = desktop.SERIF_BOLD.get_string_size(
				str(map_biome.get("name", "")), HORIZONTAL_ALIGNMENT_LEFT, -1,
				desktop.CAMPAIGN_MAP_BIOME_NAME_FONT_SIZE).x
		campaign_map_copy_fit = campaign_map_copy_fit and biome_title_width <= plaque_copy_width
		for state_label in ["SEALED", "OPEN", "CURRENT ROUTE", "CLEARED"]:
			var biome_state_copy := "BIOME %02d  ·  %s" % [map_biome_index + 1, state_label]
			var biome_state_width: float = desktop.SANS.get_string_size(
					biome_state_copy, HORIZONTAL_ALIGNMENT_LEFT, -1,
					desktop.CAMPAIGN_MAP_META_FONT_SIZE).x
			campaign_map_copy_fit = campaign_map_copy_fit and biome_state_width <= plaque_copy_width
		var completion_copy := "%d / %d LEVELS CLEARED" % [
				GAME.CAMPAIGN_NODES_PER_BIOME, GAME.CAMPAIGN_NODES_PER_BIOME]
		var completion_width: float = desktop.SANS.get_string_size(
				completion_copy, HORIZONTAL_ALIGNMENT_LEFT, -1,
				desktop.CAMPAIGN_MAP_META_FONT_SIZE).x
		campaign_map_copy_fit = campaign_map_copy_fit and completion_width <= plaque_copy_width
	for map_stage_index in range(GAME.STAGES.size()):
		var map_stage: Dictionary = GAME.STAGES[map_stage_index]
		var node_name_width: float = desktop.SERIF_BOLD.get_string_size(
				str(map_stage.get("name", "")), HORIZONTAL_ALIGNMENT_LEFT, -1,
				desktop.CAMPAIGN_MAP_NODE_NAME_FONT_SIZE).x
		var route_slot := map_stage_index % GAME.CAMPAIGN_NODES_PER_BIOME
		var route_copy := "%s  ·  %s" % [
				GAME.CAMPAIGN_ROUTE_LABELS[route_slot], desktop._campaign_kind_label(map_stage_index)]
		var route_copy_width: float = desktop.SANS.get_string_size(
				route_copy, HORIZONTAL_ALIGNMENT_LEFT, -1, desktop.CAMPAIGN_MAP_META_FONT_SIZE).x
		campaign_map_copy_fit = campaign_map_copy_fit and node_name_width <= 190.0 \
					and route_copy_width <= 190.0
	_check(campaign_map_copy_fit,
			"the 100-node Campaign map and all biome plaques fit their enlarged label sizes")
	var all_campaign_enemy_names_fit := true
	for source_stage_index in range(GAME.STAGES.size()):
		var source_roster: Array = desktop.battle.campaign_enemy_sources(source_stage_index)
		for source_enemy_value in source_roster:
			var source_enemy: Dictionary = source_enemy_value
			var preview_name: String = desktop._campaign_enemy_preview_display_name(
					str(source_enemy.get("name", "Enemy")))
			var preview_name_layout: Dictionary = desktop._wrap_text_layout(
					desktop.SANS, preview_name,
					desktop.CAMPAIGN_ENEMY_PREVIEW_TILE_SIZE.x - 45.0,
					desktop.CAMPAIGN_ENEMY_PREVIEW_NAME_FONT_SIZE, 2)
			all_campaign_enemy_names_fit = all_campaign_enemy_names_fit \
					and not bool(preview_name_layout.get("truncated", true))
			for preview_name_line_value in preview_name_layout.get("lines", []):
				var preview_name_line_width: float = desktop.SANS.get_string_size(
						str(preview_name_line_value), HORIZONTAL_ALIGNMENT_LEFT, -1,
						desktop.CAMPAIGN_ENEMY_PREVIEW_NAME_FONT_SIZE).x
				all_campaign_enemy_names_fit = all_campaign_enemy_names_fit \
						and preview_name_line_width <= desktop.CAMPAIGN_ENEMY_PREVIEW_TILE_SIZE.x - 45.0
	_check(all_campaign_enemy_names_fit,
			"every live campaign battle roster name stays complete and readable in the two-line preview well")
	desktop.transitions_enabled = true
	desktop._desktop_click(desktop._campaign_biome_screen_point(2))
	_check(
		desktop.campaign_biome_open
		and desktop.campaign_zoom_active
		and desktop.campaign_selected_biome == 2,
		"clicking a biome begins the camera zoom into its levels"
	)
	desktop._process(desktop.CAMPAIGN_ZOOM_DURATION * 0.5)
	_check(
		desktop._campaign_map_zoom() > 1.0
		and desktop._campaign_map_zoom() < desktop.CAMPAIGN_DETAIL_ZOOM,
		"biome camera advances smoothly through the zoom transition"
	)
	desktop._process(desktop.CAMPAIGN_ZOOM_DURATION)
	_check(
		not desktop.campaign_zoom_active
		and is_equal_approx(desktop._campaign_map_zoom(), desktop.CAMPAIGN_DETAIL_ZOOM),
		"zoom completion reveals the selected biome's level view"
	)
	var campaign_back_screen: Vector2 = (
		desktop.CAMPAIGN_BACK_RECT.get_center() + desktop.PAGE_CENTER_OFFSET
	)
	_check(
		desktop._is_interactive(campaign_back_screen),
		"zoomed biome view offers a return-to-map control"
	)
	desktop._desktop_click(campaign_back_screen)
	_check(desktop.campaign_zoom_active and not desktop.campaign_zooming_in,
			"the world-map control reverses the biome zoom")
	desktop._process(desktop.CAMPAIGN_ZOOM_DURATION)
	_check(not desktop.campaign_biome_open and is_equal_approx(desktop._campaign_map_zoom(), 1.0),
			"the reverse transition returns to the full illustrated map")
	desktop.transitions_enabled = false
	desktop._desktop_click(city_map_point)
	_check(desktop.campaign_biome_open and desktop.campaign_selected_biome == 0,
			"the frontier biome opens directly when reduced transitions are disabled")
	var campaign_preview_profiles_valid := true
	var campaign_preview_names_fit := true
	var campaign_preview_stats_fit := true
	var minimum_preview_name_size: int = desktop.CAMPAIGN_ENEMY_PREVIEW_NAME_FONT_SIZE
	var minimum_preview_stat_size: int = desktop.CAMPAIGN_ENEMY_PREVIEW_STAT_FONT_SIZE
	for preview_biome_index in range(GAME.CAMPAIGN_BIOMES.size()):
		var preview_stage_index := -1
		var preview_stage_start := preview_biome_index * GAME.CAMPAIGN_NODES_PER_BIOME
		for stage_offset in range(GAME.CAMPAIGN_NODES_PER_BIOME):
			var candidate_stage := preview_stage_start + stage_offset
			if desktop.game.campaign_stage_is_battle(candidate_stage):
				preview_stage_index = candidate_stage
				break
		if preview_stage_index < 0:
			campaign_preview_profiles_valid = false
			continue
		var preview_roster: Array = desktop._campaign_enemy_preview_roster(preview_stage_index)
		var preview_portrait_ids: Array[String] = desktop._campaign_enemy_preview_portrait_ids
		if preview_roster.size() != 9 or preview_portrait_ids.size() != 9:
			campaign_preview_profiles_valid = false
			continue
		var unique_preview_portraits := {}
		for enemy_index in range(preview_portrait_ids.size()):
			var portrait_id := str(preview_portrait_ids[enemy_index])
			if enemy_index == 0:
				if portrait_id != "hollow":
					campaign_preview_profiles_valid = false
			else:
				if portrait_id == "hollow" or not ResourceLoader.exists(
						desktop.UNIT_PORTRAIT_DIR + portrait_id + ".png"):
					campaign_preview_profiles_valid = false
				unique_preview_portraits[portrait_id] = true
			var enemy: Dictionary = preview_roster[enemy_index]
			var display_name: String = desktop._campaign_enemy_preview_display_name(
					str(enemy.get("name", "Enemy")))
			var name_width_limit: float = desktop.CAMPAIGN_ENEMY_PREVIEW_TILE_SIZE.x - 45.0
			var name_layout: Dictionary = desktop._wrap_text_layout(
					desktop.SANS, display_name, name_width_limit,
					desktop.CAMPAIGN_ENEMY_PREVIEW_NAME_FONT_SIZE, 2)
			var name_lines: Array = name_layout.get("lines", [])
			minimum_preview_name_size = mini(
					minimum_preview_name_size, desktop.CAMPAIGN_ENEMY_PREVIEW_NAME_FONT_SIZE)
			campaign_preview_names_fit = campaign_preview_names_fit \
					and not bool(name_layout.get("truncated", true)) \
					and name_lines.size() <= 2
			for name_line_value in name_lines:
				var name_line := str(name_line_value)
				var name_line_width: float = desktop.SANS.get_string_size(
						name_line, HORIZONTAL_ALIGNMENT_LEFT, -1,
						desktop.CAMPAIGN_ENEMY_PREVIEW_NAME_FONT_SIZE).x
				campaign_preview_names_fit = campaign_preview_names_fit \
						and name_line_width <= name_width_limit
			var role := "ranged" if str(enemy.get("type", "melee")) == "ranged" else "melee"
			var role_icon: Texture2D = desktop._campaign_enemy_preview_role_icon(enemy)
			var expected_role_icon: Texture2D = desktop.ICONS[role]
			campaign_preview_profiles_valid = campaign_preview_profiles_valid and role_icon == expected_role_icon
			var stat_line := "%d STR" % int(enemy.get("strength", 0))
			var stat_width_limit := name_width_limit - 17.0
			var stat_font_size: int = desktop._fit_font_size(
					desktop.SANS, stat_line, stat_width_limit,
					desktop.CAMPAIGN_ENEMY_PREVIEW_STAT_FONT_SIZE,
					desktop.CAMPAIGN_ENEMY_PREVIEW_STAT_FONT_SIZE)
			var stat_width: float = desktop.SANS.get_string_size(
					stat_line, HORIZONTAL_ALIGNMENT_LEFT, -1, stat_font_size).x
			minimum_preview_stat_size = mini(minimum_preview_stat_size, stat_font_size)
			campaign_preview_stats_fit = campaign_preview_stats_fit \
					and stat_font_size >= desktop.CAMPAIGN_ENEMY_PREVIEW_STAT_FONT_SIZE \
					and stat_width <= stat_width_limit
		if unique_preview_portraits.size() != 8:
			campaign_preview_profiles_valid = false
	_check(campaign_preview_profiles_valid,
			"all ten biome squad previews use eight distinct existing themed portraits and retain the leader portrait")
	var preview_tiles_fit_both_sizes := true
	var preview_design_canvas := Rect2(0.0, 0.0, 1920.0, 1080.0)
	var preview_window_scale: float = float(ProjectSettings.get_setting(
			"display/window/size/window_width_override", 1600)) / float(ProjectSettings.get_setting(
			"display/window/size/viewport_width", 1920))
	var preview_window_canvas := Rect2(0.0, 0.0, 1600.0, 900.0)
	var preview_window_nav_top: float = desktop._nav_rect(0).position.y * preview_window_scale
	for preview_top_y in [448.0, 466.0]:
		var prior_preview_tiles: Array[Rect2] = []
		for enemy_index in range(9):
			var tile_rect: Rect2 = desktop._campaign_enemy_preview_tile_rect(enemy_index, preview_top_y)
			var page_rect := Rect2(tile_rect.position + desktop.PAGE_CENTER_OFFSET, tile_rect.size)
			var window_rect := Rect2(
					page_rect.position * preview_window_scale,
					page_rect.size * preview_window_scale)
			preview_tiles_fit_both_sizes = preview_tiles_fit_both_sizes \
					and desktop.CAMPAIGN_DETAIL_PANEL.encloses(tile_rect) \
					and tile_rect.end.y <= 658.0 \
					and preview_design_canvas.encloses(page_rect) \
					and page_rect.end.y < desktop._nav_rect(0).position.y \
					and preview_window_canvas.encloses(window_rect) \
					and window_rect.end.y < preview_window_nav_top
			for prior_tile in prior_preview_tiles:
				if tile_rect.intersects(prior_tile):
					preview_tiles_fit_both_sizes = false
			prior_preview_tiles.append(tile_rect)
	_check(preview_tiles_fit_both_sizes,
			"all nine three-column Campaign portrait tiles stay within the detail panel and above the footer at 1920x1080 and projected 1600x900")
	_check(campaign_preview_names_fit and campaign_preview_stats_fit
			and minimum_preview_name_size >= 11 and minimum_preview_stat_size >= 11,
			"all Campaign portrait-tile names wrap cleanly and strength/role lines retain an 11px design-size floor")
	var enemy_preview: Array = desktop._campaign_enemy_preview_roster(0)
	var enemy_source_unchanged := enemy_preview.size() == 9
	for enemy in enemy_preview:
		if str(enemy.get("portrait", "")) != "hollow" or enemy.has("preview_portrait"):
			enemy_source_unchanged = false
	_check(enemy_source_unchanged and str(enemy_preview[0]["name"]) == "Road Hollow",
			"preview portrait styling leaves the complete authoritative enemy source roster untouched")
	var opening_node: Vector2 = desktop._campaign_stage_center(0)
	var opening_screen: Vector2 = opening_node + desktop.PAGE_CENTER_OFFSET
	_check(desktop._is_interactive(opening_screen), "opening map node is interactive")
	desktop._campaign_focus_stage(0)
	var sealed_guardian: Vector2 = desktop._campaign_stage_center(9) + desktop.PAGE_CENTER_OFFSET
	desktop._desktop_click(sealed_guardian)
	_check(desktop.campaign_selected_stage == 9, "sealed map nodes can be inspected")
	_check(not desktop._is_interactive(desktop.CAMPAIGN_ENTER_RECT.get_center() + desktop.PAGE_CENTER_OFFSET), "sealed guardian keeps its action disabled")
	desktop.fx.clear_all()
	desktop._desktop_click(desktop.CAMPAIGN_ENTER_RECT.get_center() + desktop.PAGE_CENTER_OFFSET)
	_check(desktop.modal == "campaign" and desktop.notice != "", "locked guardian cannot start")
	_check(desktop.fx._ping_life.is_empty(), "locked campaign entry emits no battle confirmation")
	desktop._desktop_click(opening_screen)
	var saved_campaign_selection: Array = desktop.game.selected.duplicate()
	desktop.game.selected = saved_campaign_selection.slice(0, 7)
	_check(desktop._campaign_formation_status_text() == "7 / 8 UNITS  ·  FORMATION INCOMPLETE"
			and desktop._campaign_battle_action_label(0) == "BUILD YOUR FORMATION",
			"Campaign identifies an incomplete deck before a battle can begin")
	desktop._desktop_click(desktop.CAMPAIGN_ENTER_RECT.get_center() + desktop.PAGE_CENTER_OFFSET)
	_check(desktop.modal == "deck",
			"Campaign's primary action routes an incomplete formation to the deck editor")
	desktop.modal = "campaign"
	desktop.game.selected = saved_campaign_selection
	desktop._desktop_click(desktop.CAMPAIGN_ENTER_RECT.get_center() + desktop.PAGE_CENTER_OFFSET)
	_check(desktop.modal == "battle", "opening map encounter starts battle")
	_check(desktop.fx._ping_life.size() == 1, "successful campaign entry echoes onto the battle field")
	_check(desktop.battle.player_card(0)["id"] == "warden", "battle retains player identity")
	_check(desktop.battle.enemy_card(0)["portrait"] == "hollow", "enemy identity remains available in data")
	var battle_portrait_projection_ok: bool = desktop.battle.enemy_roster.size() == 9
	var battle_enemy_portrait_ids := {}
	var battle_enemy_sources_unchanged := true
	for enemy_index in range(desktop.battle.enemy_roster.size()):
		var enemy_source: Dictionary = desktop.battle.enemy_roster[enemy_index]
		battle_enemy_sources_unchanged = battle_enemy_sources_unchanged \
				and str(enemy_source.get("portrait", "")) == "hollow"
		var battle_portrait_id: String = desktop._battle_enemy_portrait_id(enemy_source)
		if enemy_index == 0:
			battle_portrait_projection_ok = battle_portrait_projection_ok and battle_portrait_id == "hollow"
		else:
			battle_portrait_projection_ok = battle_portrait_projection_ok \
					and battle_portrait_id != "hollow" \
					and ResourceLoader.exists(desktop.UNIT_PORTRAIT_DIR + battle_portrait_id + ".png")
			battle_enemy_portrait_ids[battle_portrait_id] = true
	_check(battle_portrait_projection_ok and battle_enemy_portrait_ids.size() == 8
			and battle_enemy_sources_unchanged,
			"campaign battle shows eight distinct biome portraits without rewriting enemy data")
	_check(desktop.battle.player_field.size() == 6 and desktop.battle.player_reserve.size() == 3,
			"battle deploys six field cards plus three reserves")
	var battle_field_hitboxes_match := true
	for battle_slot in range(6):
		battle_field_hitboxes_match = battle_field_hitboxes_match \
				and desktop._is_interactive(desktop._battle_slot_rect("player", battle_slot).get_center()
					+ desktop.PAGE_CENTER_OFFSET) \
				and desktop._is_interactive(desktop._battle_slot_rect("enemy", battle_slot).get_center()
					+ desktop.PAGE_CENTER_OFFSET)
	var battle_reserve_clearance_ok := true
	for side in ["player", "enemy"]:
		var lower_card_rect: Rect2 = desktop._battle_slot_rect(side, 3)
		var reserve_count_rect: Rect2 = desktop._battle_reserve_count_rect(side)
		battle_reserve_clearance_ok = battle_reserve_clearance_ok \
				and lower_card_rect.end.y <= reserve_count_rect.position.y
		for reserve_index in range(3):
			var reserve_icon_rect: Rect2 = desktop._battle_reserve_icon_rect(side, reserve_index)
			battle_reserve_clearance_ok = battle_reserve_clearance_ok \
					and reserve_count_rect.end.y <= reserve_icon_rect.position.y \
					and reserve_icon_rect.end.y <= desktop._nav_rect(0).position.y
	var player_reserve_center: Vector2 = desktop._battle_reserve_icon_rect("player", 0).get_center() \
			+ desktop.PAGE_CENTER_OFFSET
	var enemy_reserve_center: Vector2 = desktop._battle_reserve_icon_rect("enemy", 0).get_center() \
			+ desktop.PAGE_CENTER_OFFSET
	var battle_hint_copy: Dictionary = desktop._battle_keyboard_hint_copy()
	var battle_hint_first_width: float = desktop.SANS.get_string_size(
		str(battle_hint_copy.get("first", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
	var battle_hint_second_width: float = desktop.SANS.get_string_size(
		str(battle_hint_copy.get("second", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
	var battle_keyboard_hint_fit: bool = (
			desktop.BATTLE_KEYBOARD_HINT_RECT.end.y <= desktop.BATTLE_SECOND_ROW_Y
			and desktop.BATTLE_KEYBOARD_HINT_RECT.position.x
				> desktop._battle_slot_rect("player", 2).end.x
			and desktop.BATTLE_KEYBOARD_HINT_RECT.end.x
				< desktop._battle_slot_rect("enemy", 0).position.x
			and battle_hint_first_width <= desktop.BATTLE_KEYBOARD_HINT_RECT.size.x
			and battle_hint_second_width <= desktop.BATTLE_KEYBOARD_HINT_RECT.size.x
			and str(battle_hint_copy.get("first", "")).contains("MOUSE")
			and str(battle_hint_copy.get("second", "")).contains("B / Y FOCUS")
	)
	_check(battle_field_hitboxes_match and battle_reserve_clearance_ok and battle_keyboard_hint_fit
			and not desktop._is_interactive(player_reserve_center)
			and not desktop._is_interactive(enemy_reserve_center),
			"field hitboxes align and reserve guidance stays centered between live cards above the footer")
	desktop._desktop_click(Vector2(900, 723))
	_check(desktop.battle_guide_open, "field guide opens")
	var guide_history: int = desktop.battle.history.size()
	desktop._desktop_click(Vector2(800, 680))
	_check(desktop.battle.history.size() == guide_history, "guide blocks battle actions behind it")
	_check(desktop.battle.selected == -1, "guide blocks card selection behind it")
	desktop._desktop_click(Vector2(950, 850))
	_check(not desktop.battle_guide_open, "field guide closes")
	# Zero-button flow: press your card, then press an enemy card.
	desktop.fx.clear_all()
	var unselected_battle_history: int = desktop.battle.history.size()
	var unselected_battle_rng: int = desktop.battle.rng.state
	var unselected_target_hp: int = int(desktop.battle.enemy_card(0)["strength"])
	desktop._desktop_click(Vector2(1240, 340))
	_check(desktop.battle.selected == -1
			and desktop.notice == "Press one of your cards first."
			and desktop.battle.history.size() == unselected_battle_history
			and desktop.battle.rng.state == unselected_battle_rng
			and int(desktop.battle.enemy_card(0)["strength"]) == unselected_target_hp,
			"an enemy click without a selected attacker is rejected without consuming a turn")
	desktop._desktop_click(Vector2(160, 340))
	_check(desktop.battle.selected == 0, "pressing a field card readies it")
	_check(desktop.fx._ping_life.size() == 1, "successful card selection gets a rarity-tinted echo")
	var empty_target_card: Variant = desktop.battle.enemy_field[1]
	var empty_target_history: int = desktop.battle.history.size()
	var empty_target_rng: int = desktop.battle.rng.state
	var selected_attacker_hp: int = int(desktop.battle.player_card(0)["strength"])
	desktop.battle.enemy_field[1] = null
	var empty_target_not_interactive: bool = not desktop._is_interactive(Vector2(1500, 340))
	_check(desktop._battle_target_is_legal(0) and not desktop._battle_target_is_legal(1),
			"a readied attacker has explicit legal-target state only on a living enemy")
	desktop._desktop_click(Vector2(1500, 340))
	_check(empty_target_not_interactive and desktop.battle.selected == 0
			and desktop.notice == "There is no card there."
			and desktop.battle.history.size() == empty_target_history
			and desktop.battle.rng.state == empty_target_rng
			and int(desktop.battle.player_card(0)["strength"]) == selected_attacker_hp,
			"an empty enemy slot cannot consume the selected card's turn")
	desktop.battle.enemy_field[1] = empty_target_card
	desktop._desktop_click(Vector2(1240, 340))
	_check(desktop.battle.selected == -1, "the legal strike clears the selection")
	_check(desktop.battle.history.size() > guide_history, "attack events are kept in history")
	var pointer_battle_model = desktop.battle
	var keyboard_rng_state: int = desktop.game.rng.state
	var keyboard_battle_model = load("res://scripts/battle.gd").new()
	_check(keyboard_battle_model.start(desktop.game, 0), "isolated keyboard battle fixture starts")
	desktop.battle = keyboard_battle_model
	desktop.stage_index = 0
	desktop.battle_keyboard_focus = false
	desktop.battle_keyboard_focus_slot = -1
	desktop.shell_keyboard_focus = false
	_send_key(desktop, KEY_TAB)
	_check(desktop.shell_keyboard_focus and not desktop.battle_keyboard_focus,
			"Tab still reaches persistent navigation before battlefield focus is requested")
	_send_key(desktop, KEY_B)
	_check(desktop.battle_keyboard_focus and not desktop.shell_keyboard_focus
			and desktop.battle_keyboard_focus_side == "player"
			and desktop.battle_keyboard_focus_slot == 0,
			"B enters the field at the first live player card with a visible focus target")
	_send_key(desktop, KEY_RIGHT)
	_check(desktop.battle_keyboard_focus_slot == 1,
			"arrow navigation follows the player-card row")
	var keyboard_history_before: int = desktop.battle.history.size()
	var keyboard_target_card: Dictionary = desktop.battle.enemy_card(1)
	var keyboard_enemy_before: int = int(keyboard_target_card.get("strength", 0))
	_send_key(desktop, KEY_ENTER)
	_check(desktop.battle.selected == 1 and desktop.battle_keyboard_focus_side == "enemy"
			and desktop.battle_keyboard_focus_slot == 0
			and desktop._battle_target_is_legal(0),
			"Enter readies the focused attacker and moves focus to a legal enemy")
	_send_key(desktop, KEY_TAB)
	_check(desktop.battle_keyboard_focus_slot == 1,
			"Tab cycles through living legal enemy targets while battlefield focus is active")
	_send_key(desktop, KEY_ENTER)
	_check(desktop.battle.selected == -1 and desktop.battle.history.size() > keyboard_history_before
			and int(keyboard_target_card.get("strength", 0)) < keyboard_enemy_before
			and desktop.battle_keyboard_focus_side == "player",
			"Enter commits the focused legal strike and returns focus to the next attacker step")
	_send_key(desktop, KEY_ENTER)
	_check(desktop.battle.selected == 1 and desktop.battle_keyboard_focus_side == "enemy",
			"keyboard flow can ready another live attacker without a pointer")
	_send_key(desktop, KEY_BACKSPACE)
	_check(desktop.battle.selected == -1 and desktop.battle_keyboard_focus_side == "player"
			and desktop.battle_keyboard_focus_slot == 1,
			"Backspace cancels target selection and returns to the previous attacker")
	_send_key(desktop, KEY_B)
	_check(not desktop.battle_keyboard_focus,
			"B exits battlefield focus without changing combat state")
	desktop.battle = pointer_battle_model
	desktop.game.rng.state = keyboard_rng_state
	desktop.battle_keyboard_focus = false
	desktop.battle_keyboard_focus_slot = -1
	desktop.shell_keyboard_focus = false
	desktop.fx.clear_all()
	desktop._desktop_click(Vector2(1020, 723))
	_check(desktop.history_open, "battle history opens")
	desktop._desktop_click(Vector2(1160, 840))
	_check(not desktop.history_open, "battle history closes")
	desktop._desktop_click(Vector2(1450, 1010))
	_check(desktop.confirm_retreat and desktop.modal == "battle"
			and desktop.retreat_keyboard_focus
			and desktop.retreat_focus_index == desktop.RETREAT_FOCUS_STAY,
			"navigation opens retreat confirmation with safe Stay as the visible keyboard focus")
	var retreat_escape := InputEventKey.new()
	retreat_escape.keycode = KEY_ESCAPE
	retreat_escape.pressed = true
	desktop._unhandled_key_input(retreat_escape)
	_check(not desktop.confirm_retreat and desktop.modal == "battle",
			"Escape cancels retreat confirmation without leaving the active battle")
	desktop._desktop_click(Vector2(1450, 1010))
	desktop._desktop_click(desktop.RETREAT_STAY_BUTTON.get_center())
	_check(not desktop.confirm_retreat and desktop.modal == "battle", "Stay keeps battle active")
	desktop._desktop_click(Vector2(1450, 1010))
	desktop._desktop_click(desktop.RETREAT_LEAVE_BUTTON.get_center())
	_check(desktop.modal == "inventory" and not desktop.confirm_retreat, "confirmed retreat navigates")
	if desktop.native_impact != null:
		_check(not desktop.native_impact.is_active(), "leaving battle clears native effect")
	# The shared battle-entry stamp follows each route's successful start, not
	# the button press. A locked room and an unready arena deck stay quiet.
	desktop._navigate("dungeon")
	desktop.fx.clear_all()
	desktop._desktop_dungeon_click(desktop._dungeon_enter_rect(1).get_center())
	_check(desktop.modal == "dungeon" and desktop.fx._ping_life.is_empty(),
			"locked dungeon room emits no battle-entry confirmation")
	desktop._desktop_dungeon_click(desktop._dungeon_enter_rect(0).get_center())
	_check(desktop.modal == "battle" and desktop.battle_dungeon_id == "fire",
			"first dungeon room starts from its unlocked entry")
	_check(desktop.fx._ping_life.size() == 1, "successful dungeon entry stamps the new field")
	desktop._transition_to("arena")
	var ready_lineup: Array = desktop.game.selected.duplicate()
	desktop.game.selected.clear()
	desktop.fx.clear_all()
	desktop._desktop_arena_click(Vector2(1715, 444))
	_check(desktop.modal == "arena" and desktop.fx._ping_life.is_empty(),
			"unready arena deck emits no battle-entry confirmation")
	desktop.game.selected = ready_lineup
	desktop._desktop_arena_click(Vector2(1715, 444))
	_check(desktop.modal == "battle" and desktop.battle_arena_tier == 0,
			"first arena bout starts after deck readiness")
	_check(desktop.fx._ping_life.size() == 1, "successful arena entry stamps the new field")
	var arena_panels: Array = desktop._arena_bout_rects()
	var arena_title_wells_valid: bool = arena_panels.size() == desktop.GAME_STATE.ARENA_BOUTS.size()
	for bout_index in range(mini(arena_panels.size(), desktop.GAME_STATE.ARENA_BOUTS.size())):
		var arena_panel: Rect2 = arena_panels[bout_index]
		var arena_bout: Dictionary = desktop.GAME_STATE.ARENA_BOUTS[bout_index]
		var arena_title_plate: Rect2 = desktop._panel_heading_plate_rect(
			arena_panel, str(arena_bout["name"]), 23, HORIZONTAL_ALIGNMENT_LEFT, 132.0
		)
		var rival_line := Rect2(arena_panel.position.x + 144.0, arena_panel.position.y + 56.0, 800.0, 22.0)
		var rival_portrait := Rect2(arena_panel.position.x + 17.0, arena_panel.position.y + 7.0, 106.0, 142.0)
		var bout_action := Rect2(1600.0, arena_panel.position.y + 53.0, 230.0, 50.0)
		arena_title_wells_valid = arena_title_wells_valid and arena_panel.encloses(arena_title_plate) \
				and arena_title_plate.end.y <= arena_panel.position.y + 50.0 \
				and not arena_title_plate.intersects(rival_line) \
				and not arena_title_plate.intersects(rival_portrait) \
				and not arena_title_plate.intersects(bout_action)
	var totem_panel := Rect2(305.0, 300.0, 470.0, 550.0)
	var records_panel := Rect2(505.0, 360.0, 920.0, 460.0)
	var totem_plate: Rect2 = desktop._panel_heading_plate_rect(
		totem_panel, "CIRCUIT TOTEM", 20, HORIZONTAL_ALIGNMENT_CENTER
	)
	var records_plate: Rect2 = desktop._panel_heading_plate_rect(
		records_panel, "RECORDS OF THE ROAD", 22, HORIZONTAL_ALIGNMENT_CENTER
	)
	var title_content_clear := totem_panel.encloses(totem_plate) and records_panel.encloses(records_plate) \
			and totem_plate.end.y < 356.0 \
			and not records_plate.intersects(Rect2(545.0, 444.0, 380.0, 300.0))
	_check(arena_title_wells_valid and title_content_clear,
			"Arena and Town title wells clear the ornate rail without covering controls or content")
	desktop._transition_to("inventory")
	var inventory_selector_rect := Rect2(205.0, 245.0, 1775.0, 100.0)
	var inventory_portrait_rect: Rect2 = desktop.INVENTORY_SELECTED_PORTRAIT_RECT
	_check(inventory_selector_rect.encloses(inventory_portrait_rect)
			and not inventory_portrait_rect.intersects(desktop.INVENTORY_CARD_SELECT_PREVIOUS)
			and not inventory_portrait_rect.intersects(desktop.INVENTORY_CARD_SELECT_NEXT)
			and ResourceLoader.exists(desktop.UNIT_PORTRAIT_DIR + "warden.png"),
			"inventory selected-card portrait fits the banner and the Warden source art is present")
	var inventory_relics: Array = desktop._inventory_relics()
	var inventory_rarity_counts: Dictionary = desktop._inventory_rarity_counts(inventory_relics)
	_check(inventory_relics.size() == 3 and int(inventory_rarity_counts.get("common", 0)) == 3,
			"starter inventory reports owned relics in its rarity ledger")
	_check(desktop._inventory_rarity_star_count("common") == 1
			and desktop._inventory_rarity_star_count("uncommon") == 2
			and desktop._inventory_rarity_star_count("rare") == 3
			and desktop._inventory_rarity_star_count("epic") == 4
			and desktop._inventory_rarity_star_count("legendary") == 5
			and desktop._rarity_star_points(Vector2.ZERO, 10.0).size() == 10,
			"inventory and Card Info use the correct filled-star count and ten-point rarity glyphs")
	_check(
		desktop._inventory_set_size("standard") == 3 and desktop._inventory_set_size("guardian") == 4,
		"set progress uses each set's actual collection size"
	)
	_check(desktop._inventory_next_set_milestone(0, 3) == 2
			and desktop._inventory_next_set_milestone(2, 3) == 3
			and desktop._inventory_next_set_milestone(3, 3) == 0
			and desktop._inventory_next_set_milestone(3, 4) == 4
			and desktop._inventory_next_set_milestone(4, 4) == 0,
			"set ledger milestones follow each live two-, three-, and four-piece bonus tier")
	_check(desktop.INVENTORY_PAGE_SIZE == 12 and desktop.INVENTORY_GRID_COLUMNS == 3
			and desktop._inventory_page_count(0) == 1
			and desktop._inventory_page_count(1) == 1
			and desktop._inventory_page_count(3) == 1
			and desktop._inventory_page_count(12) == 1
			and desktop._inventory_page_count(13) == 2
			and desktop._inventory_page_count(24) == 2
			and desktop._inventory_page_count(25) == 3
			and desktop._inventory_page_count(70) == 6
			and desktop._inventory_page_count(73) == 7,
			"inventory paging keeps a stable empty page and shows a 3-by-4 relic grid")
	var equip_screen_center: Vector2 = (
		desktop._inventory_equip_rect(0).get_center() + desktop.PAGE_CENTER_OFFSET
	)
	var card_screen_center: Vector2 = (
		desktop._inventory_card_rect(0).get_center() + desktop.PAGE_CENTER_OFFSET
	)
	var inventory_action_is_exact: bool = (
		desktop._is_interactive(equip_screen_center) and not desktop._is_interactive(card_screen_center)
	)
	_check(
		inventory_action_is_exact,
		"inventory input follows the visible equip action instead of inert card space"
	)
	var ledger_screen_center: Vector2 = (
		desktop.INVENTORY_LEDGER_RECT.get_center() + desktop.PAGE_CENTER_OFFSET
	)
	_check(not desktop._is_interactive(ledger_screen_center),
			"collection ledger is informational, not a misleading click target")
	var inventory_ledger_rows_ok := true
	for ledger_row_index in range(4):
		var ledger_row_layout: Dictionary = desktop._inventory_ledger_row_layout(ledger_row_index)
		var ledger_icon_rect: Rect2 = ledger_row_layout["icon"]
		var ledger_label_rect: Rect2 = ledger_row_layout["label"]
		var ledger_value_rect: Rect2 = ledger_row_layout["value"]
		inventory_ledger_rows_ok = inventory_ledger_rows_ok \
				and desktop.INVENTORY_LEDGER_RECT.encloses(ledger_icon_rect) \
				and desktop.INVENTORY_LEDGER_RECT.encloses(ledger_label_rect) \
				and desktop.INVENTORY_LEDGER_RECT.encloses(ledger_value_rect) \
				and not ledger_icon_rect.intersects(ledger_label_rect) \
				and not ledger_label_rect.intersects(ledger_value_rect)
	_check(inventory_ledger_rows_ok,
			"inventory ledger icon, label, and value columns fit without overlap")
	var inventory_columns: int = desktop.INVENTORY_GRID_COLUMNS
	var inventory_rows := ceili(float(desktop.INVENTORY_PAGE_SIZE) / float(inventory_columns))
	var inventory_grid_rect := Rect2(
			desktop.INVENTORY_CARD_ORIGIN,
			Vector2(
					float(inventory_columns - 1) * desktop.INVENTORY_CARD_STEP + desktop.INVENTORY_CARD_SIZE.x,
					float(inventory_rows - 1) * desktop.INVENTORY_CARD_ROW_STEP + desktop.INVENTORY_CARD_SIZE.y
			)
	)
	var inventory_geometry_ok: bool = inventory_columns == 3 and inventory_rows == 4 \
			and inventory_grid_rect.end.x < desktop.INVENTORY_LEDGER_RECT.position.x
	for inventory_slot in range(desktop.INVENTORY_PAGE_SIZE):
		var inventory_card_rect: Rect2 = desktop._inventory_card_rect(inventory_slot)
		var inventory_screen_rect := Rect2(
				inventory_card_rect.position + desktop.PAGE_CENTER_OFFSET,
				inventory_card_rect.size
		)
		var inventory_title_rect: Rect2 = desktop._inventory_card_content_rect(
				inventory_slot, desktop.INVENTORY_CARD_TITLE_OFFSET, desktop.INVENTORY_CARD_TITLE_SIZE)
		var inventory_star_size: float = float(desktop.INVENTORY_CARD_STAR_SIZE)
		var inventory_star_gap: float = float(desktop.INVENTORY_CARD_STAR_GAP)
		var inventory_star_row_width := inventory_star_size * float(GAME.RARITY_ORDER.size()) \
				+ inventory_star_gap * float(GAME.RARITY_ORDER.size() - 1)
		var inventory_star_center: Vector2 = desktop.INVENTORY_CARD_STAR_CENTER_OFFSET
		var inventory_star_rect := Rect2(
				inventory_card_rect.position + Vector2(
						inventory_star_center.x - inventory_star_row_width * 0.5 - 1.0,
						inventory_star_center.y - inventory_star_size * 0.5 - 1.0),
				Vector2(inventory_star_row_width + 2.0, inventory_star_size + 2.0))
		var inventory_icon_rect: Rect2 = desktop._inventory_card_content_rect(
				inventory_slot, desktop.INVENTORY_CARD_ICON_OFFSET, desktop.INVENTORY_CARD_ICON_SIZE)
		var inventory_ability_rect: Rect2 = desktop._inventory_card_content_rect(
				inventory_slot, desktop.INVENTORY_CARD_ABILITY_OFFSET, desktop.INVENTORY_CARD_INFO_SIZE)
		var inventory_bonus_rect: Rect2 = desktop._inventory_card_content_rect(
				inventory_slot, desktop.INVENTORY_CARD_BONUS_OFFSET, desktop.INVENTORY_CARD_INFO_SIZE)
		var inventory_owner_rect: Rect2 = desktop._inventory_card_content_rect(
				inventory_slot, desktop.INVENTORY_CARD_OWNER_OFFSET, desktop.INVENTORY_CARD_OWNER_SIZE)
		var inventory_owner_text_rect: Rect2 = desktop._inventory_card_content_rect(
				inventory_slot, desktop.INVENTORY_CARD_OWNER_TEXT_OFFSET, desktop.INVENTORY_CARD_OWNER_TEXT_SIZE)
		var inventory_set_rect: Rect2 = desktop._inventory_card_content_rect(
				inventory_slot, desktop.INVENTORY_CARD_SET_OFFSET, desktop.INVENTORY_CARD_SET_SIZE)
		var inventory_equip_rect: Rect2 = desktop._inventory_equip_rect(inventory_slot)
		var inventory_upgrade_rect: Rect2 = desktop._inventory_upgrade_rect(inventory_slot)
		inventory_geometry_ok = inventory_geometry_ok and inventory_grid_rect.encloses(inventory_card_rect) \
				and inventory_screen_rect.position.x >= 0.0 and inventory_screen_rect.end.x <= 1920.0 \
				and inventory_card_rect.end.y < desktop._nav_rect(0).position.y \
				and not inventory_card_rect.intersects(desktop.INVENTORY_LEDGER_RECT) \
				and inventory_card_rect.encloses(inventory_title_rect) \
				and inventory_card_rect.encloses(inventory_star_rect) \
				and inventory_card_rect.encloses(inventory_icon_rect) \
				and inventory_card_rect.encloses(inventory_ability_rect) \
				and inventory_card_rect.encloses(inventory_bonus_rect) \
				and inventory_card_rect.encloses(inventory_owner_rect) \
				and inventory_owner_rect.encloses(inventory_owner_text_rect) \
				and inventory_card_rect.encloses(inventory_set_rect) \
				and inventory_card_rect.encloses(inventory_equip_rect) \
				and inventory_card_rect.encloses(inventory_upgrade_rect) \
				and not inventory_star_rect.intersects(inventory_title_rect) \
				and not inventory_icon_rect.intersects(inventory_ability_rect) \
				and not inventory_ability_rect.intersects(inventory_bonus_rect) \
				and not inventory_bonus_rect.intersects(inventory_owner_rect) \
				and not inventory_owner_rect.intersects(inventory_set_rect) \
				and not inventory_set_rect.intersects(inventory_equip_rect) \
				and not inventory_equip_rect.intersects(inventory_upgrade_rect)
		for previous_slot in range(inventory_slot):
			var previous_inventory_card: Rect2 = desktop._inventory_card_rect(previous_slot)
			inventory_geometry_ok = inventory_geometry_ok and not previous_inventory_card.intersects(inventory_card_rect)
	_check(inventory_geometry_ok,
			"12 compact relic cards, their labels and actions fit a four-row grid beside the ledger and above navigation")
	var inventory_set_copy_ok: bool = desktop.INVENTORY_CARD_SET_FONT_SIZE >= 10 \
			and desktop.INVENTORY_CARD_SET_MIN_FONT_SIZE >= 9
	for set_name_value in GAME.SET_NAMES.keys():
		var set_name := str(set_name_value)
		var set_size: int = desktop._inventory_set_size(set_name)
		for pieces in range(set_size + 1):
			var bonus_pct := 0
			for milestone in [2, 3, 4]:
				if int(milestone) <= pieces and int(milestone) <= set_size:
					bonus_pct = int(GAME.SET_BONUS_BY_PIECES.get(int(milestone), 0))
			var set_label: String = desktop._inventory_card_set_label(set_name, pieces, bonus_pct)
			var label_width: float = desktop.SANS.get_string_size(
					set_label, HORIZONTAL_ALIGNMENT_LEFT, -1,
					desktop.INVENTORY_CARD_SET_MIN_FONT_SIZE).x
			inventory_set_copy_ok = inventory_set_copy_ok \
					and label_width <= desktop.INVENTORY_CARD_SET_SIZE.x
	_check(inventory_set_copy_ok,
			"all live set-progress labels fit the compact card at the 9-pixel design-size floor")
	var inventory_cost_label := "UPGRADE  ·  1250 COINS"
	var inventory_cost_button: Rect2 = desktop._inventory_upgrade_rect(0)
	var inventory_cost_font_size: int = desktop._fit_font_size(
			desktop.SANS, inventory_cost_label, inventory_cost_button.size.x - 16.0, 12, 9
	)
	var inventory_cost_label_width: float = desktop.SANS.get_string_size(
			inventory_cost_label, HORIZONTAL_ALIGNMENT_LEFT, -1, inventory_cost_font_size
	).x
	_check(inventory_cost_font_size >= 9
			and inventory_cost_label_width <= inventory_cost_button.size.x - 16.0,
			"dense inventory keeps the complete live coin price inside each upgrade action")
	var inventory_cards_before: Array = desktop._inventory_cards()
	var inventory_saved_artifacts: Array = desktop.game.artifacts_owned.duplicate()
	var inventory_saved_equipment: Dictionary = desktop.game.equipment.duplicate(true)
	var inventory_saved_upgrades: Dictionary = desktop.game.upgrades.duplicate(true)
	var inventory_saved_coins: int = desktop.game.coins
	var selector_left: Vector2 = desktop.INVENTORY_CARD_SELECT_PREVIOUS.get_center() \
			+ desktop.PAGE_CENTER_OFFSET
	var selector_right: Vector2 = desktop.INVENTORY_CARD_SELECT_NEXT.get_center() \
			+ desktop.PAGE_CENTER_OFFSET
	_check(desktop._is_interactive(selector_left) and desktop._is_interactive(selector_right),
			"inventory card-selector arrows own their visible hit targets")
	desktop.inventory_card_index = 0
	desktop._desktop_inventory_click(desktop.INVENTORY_CARD_SELECT_PREVIOUS.get_center())
	_check(desktop.inventory_card_index == inventory_cards_before.size() - 1,
			"inventory card selector wraps backward to the final owned card")
	desktop._desktop_inventory_click(desktop.INVENTORY_CARD_SELECT_NEXT.get_center())
	_check(desktop.inventory_card_index == 0,
			"inventory card selector wraps forward to the leader")
	var inventory_rarity_total: int = 0
	for inventory_rarity in GAME.RARITY_ORDER:
		inventory_rarity_total += int(inventory_rarity_counts.get(str(inventory_rarity), 0))
	_check(inventory_rarity_total == inventory_relics.size(),
			"inventory rarity ledger partitions every currently owned relic")
	var first_inventory_relic_id: String = str(inventory_relics[0].get("id", ""))
	var inventory_selected_card_id: String = str(inventory_cards_before[0].get("id", ""))
	desktop.game.equipment.erase(first_inventory_relic_id)
	desktop.inventory_card_index = 0
	var inventory_equip_target: Vector2 = desktop._inventory_equip_rect(0).get_center()
	desktop._desktop_inventory_click(inventory_equip_target)
	_check(str(desktop.game.equipment.get(first_inventory_relic_id, "")) == inventory_selected_card_id,
			"inventory visible Equip action assigns its relic to the selected card")
	var first_relic_set: String = str(inventory_relics[0].get("set", ""))
	var equipped_set_progress: Dictionary = desktop.game.set_progress(inventory_selected_card_id)
	_check(int(equipped_set_progress.get(first_relic_set, {}).get("pieces", 0)) >= 1
			and desktop._inventory_card_set(inventory_selected_card_id, inventory_relics) == first_relic_set,
			"inventory set tracker follows the selected card's live equipped set")
	desktop._desktop_inventory_click(inventory_equip_target)
	_check(not desktop.game.equipment.has(first_inventory_relic_id),
			"inventory visible Unequip action clears the assignment")
	desktop.game.equipment.clear()
	for inventory_filled_slot in range(1, GAME.MAX_ARTIFACTS_PER_CARD + 1):
		var equipped_inventory_id: String = str(GAME.ARTIFACTS[inventory_filled_slot].get("id", ""))
		desktop.game.equipment[equipped_inventory_id] = inventory_selected_card_id
	var unavailable_equip_screen: Vector2 = inventory_equip_target + desktop.PAGE_CENTER_OFFSET
	_check(not desktop._inventory_equip_available(first_inventory_relic_id, inventory_selected_card_id)
			and not desktop._is_interactive(unavailable_equip_screen),
			"inventory disables Equip when the selected card has filled all relic slots")
	desktop._desktop_inventory_click(inventory_equip_target)
	_check(not desktop.game.equipment.has(first_inventory_relic_id)
			and "no free artifact slots" in desktop.notice,
			"a full-slot Equip attempt is rejected with an explanation")
	desktop.game.equipment = inventory_saved_equipment.duplicate(true)
	desktop.game.upgrades[first_inventory_relic_id] = 0
	desktop.game.coins = maxi(inventory_saved_coins, 25)
	var inventory_upgrade_cost: int = desktop.game.upgrade_cost(first_inventory_relic_id)
	var coins_before_inventory_upgrade: int = desktop.game.coins
	desktop._desktop_inventory_click(desktop._inventory_upgrade_rect(0).get_center())
	_check(int(desktop.game.upgrades.get(first_inventory_relic_id, 0)) == 1
			and desktop.game.coins == coins_before_inventory_upgrade - inventory_upgrade_cost,
			"inventory visible Upgrade action applies its live level and price")
	desktop.game.upgrades[first_inventory_relic_id] = GAME.MAX_UPGRADE
	var coins_before_max_level_click: int = desktop.game.coins
	desktop._desktop_inventory_click(desktop._inventory_upgrade_rect(0).get_center())
	_check(desktop.game.upgrade_cost(first_inventory_relic_id) == -1
			and desktop.game.coins == coins_before_max_level_click
			and "maximum level" in desktop.notice,
			"max-level relic explains its disabled upgrade without spending coins")
	desktop.game.upgrades[first_inventory_relic_id] = 0
	desktop.game.coins = 0
	var unaffordable_upgrade_center: Vector2 = desktop._inventory_upgrade_rect(0).get_center()
	_check(not desktop._is_interactive(unaffordable_upgrade_center + desktop.PAGE_CENTER_OFFSET),
			"inventory disables Upgrade when the live purse cannot cover its price")
	desktop._desktop_inventory_click(unaffordable_upgrade_center)
	_check(desktop.game.coins == 0 and int(desktop.game.upgrades.get(first_inventory_relic_id, 0)) == 0
			and "not enough coins" in desktop.notice.to_lower(),
			"an unaffordable upgrade is rejected with a live-cost explanation")
	var inventory_page_next: Rect2 = desktop.INVENTORY_PAGE_NEXT
	var inventory_page_back: Rect2 = desktop.INVENTORY_PAGE_BACK
	desktop.game.artifacts_owned.clear()
	desktop.game.artifacts_owned.append(first_inventory_relic_id)
	var one_relic_inventory: Array = desktop._inventory_relics()
	var one_relic_rarity_counts: Dictionary = desktop._inventory_rarity_counts(one_relic_inventory)
	_check(one_relic_inventory.size() == 1 and desktop._inventory_page_count(one_relic_inventory.size()) == 1
			and int(one_relic_rarity_counts.get("common", 0)) == 1
			and not desktop._is_interactive(inventory_page_back.get_center() + desktop.PAGE_CENTER_OFFSET)
			and not desktop._is_interactive(inventory_page_next.get_center() + desktop.PAGE_CENTER_OFFSET),
			"single-relic inventory keeps accurate rarity totals with both pager directions disabled")
	desktop.game.artifacts_owned.clear()
	_check(desktop._inventory_relics().is_empty() and desktop._inventory_page_count(0) == 1
			and not desktop._is_interactive(inventory_page_back.get_center() + desktop.PAGE_CENTER_OFFSET)
			and not desktop._is_interactive(inventory_page_next.get_center() + desktop.PAGE_CENTER_OFFSET),
			"empty inventory retains a stable first page without dead pager actions")
	for inventory_artifact in GAME.ARTIFACTS:
		var owned_inventory_id: String = str(inventory_artifact.get("id", ""))
		if not desktop.game.artifacts_owned.has(owned_inventory_id):
			desktop.game.artifacts_owned.append(owned_inventory_id)
	var full_inventory_relics: Array = desktop._inventory_relics()
	var full_inventory_page_count: int = desktop._inventory_page_count(full_inventory_relics.size())
	desktop.inventory_relic_page = 0
	_check(full_inventory_relics.size() == GAME.ARTIFACTS.size() and full_inventory_page_count == 7
			and desktop._inventory_page_count(70) == 6
			and desktop._is_interactive(inventory_page_next.get_center() + desktop.PAGE_CENTER_OFFSET),
			"full inventory keeps all 73 relics while 70 catalog relics paginate across six grid pages")
	var saved_equipment_before_last_slot: Dictionary = desktop.game.equipment.duplicate(true)
	var last_grid_relic_id: String = str(
			full_inventory_relics[desktop.INVENTORY_PAGE_SIZE - 1].get("id", ""))
	desktop.game.equipment.clear()
	var last_grid_action_center: Vector2 = desktop._inventory_equip_rect(
			desktop.INVENTORY_PAGE_SIZE - 1).get_center()
	_check(desktop._is_interactive(last_grid_action_center + desktop.PAGE_CENTER_OFFSET),
			"bottom-right card action remains a live hit target in the 12-item page")
	desktop._desktop_inventory_click(last_grid_action_center)
	_check(str(desktop.game.equipment.get(last_grid_relic_id, "")) == inventory_selected_card_id,
			"bottom-right grid Equip targets the twelfth relic instead of a neighboring item")
	desktop.game.equipment = saved_equipment_before_last_slot.duplicate(true)
	for inventory_page_step in range(full_inventory_page_count - 1):
		desktop._desktop_inventory_click(inventory_page_next.get_center())
	var last_inventory_page_items: int = full_inventory_relics.size() \
			- (full_inventory_page_count - 1) * desktop.INVENTORY_PAGE_SIZE
	_check(desktop.inventory_relic_page == full_inventory_page_count - 1
			and last_inventory_page_items == 1
			and not desktop._is_interactive(inventory_page_next.get_center() + desktop.PAGE_CENTER_OFFSET)
			and desktop._is_interactive(inventory_page_back.get_center() + desktop.PAGE_CENTER_OFFSET),
			"the seventh inventory page exposes Back, hides Next, and retains the final relic")
	desktop._desktop_inventory_click(inventory_page_back.get_center())
	_check(desktop.inventory_relic_page == full_inventory_page_count - 2,
			"inventory Back returns to the preceding live-data page")
	desktop.game.artifacts_owned = inventory_saved_artifacts.duplicate()
	desktop.game.equipment = inventory_saved_equipment.duplicate(true)
	desktop.game.upgrades = inventory_saved_upgrades.duplicate(true)
	desktop.game.coins = inventory_saved_coins
	desktop.game.save()
	desktop.inventory_relic_page = 0
	desktop.inventory_card_index = 0
	desktop.notice = ""
	desktop.fx.clear_all()
	var inventory_modal_before_town: String = desktop.modal
	var town_tab_before_inventory: int = desktop.town_tab
	desktop.modal = "town"
	desktop.town_tab = 2
	var faction_button_center: Vector2 = (
		desktop._faction_upgrade_rect(0).get_center() + desktop.PAGE_CENTER_OFFSET
	)
	var faction_panel_center: Vector2 = (
		desktop._faction_rect(0).get_center() + desktop.PAGE_CENTER_OFFSET
	)
	var faction_action_is_exact: bool = (
		desktop._is_interactive(faction_button_center)
		and not desktop._is_interactive(faction_panel_center)
	)
	_check(faction_action_is_exact, "town faction purchase target matches its upgrade button")
	var faction_canvas := Rect2(0, 0, 1920, 1080)
	var faction_controls_fit := true
	for faction_index in range(desktop.GAME_STATE.FACTIONS.size()):
		var faction_card: Rect2 = desktop._faction_rect(faction_index)
		var faction_button: Rect2 = desktop._faction_upgrade_rect(faction_index)
		faction_controls_fit = faction_controls_fit and faction_canvas.encloses(faction_card) \
				and faction_card.encloses(faction_button)
	_check(faction_controls_fit and desktop.TOWN_NOTICE_RECT.end.y < 958.0,
			"faction actions and Town feedback fit above the persistent navigation rail")
	var saved_faction_levels: Dictionary = desktop.game.faction_levels.duplicate(true)
	var saved_faction_coins: int = desktop.game.coins
	var saved_town_notice: String = desktop.notice
	var faction_element: String = str(desktop.GAME_STATE.FACTIONS[0])
	desktop.game.faction_levels[faction_element] = 0
	var faction_zero_cost: int = desktop.game.faction_cost(faction_element)
	var faction_zero_boost: int = desktop.game.faction_boost(faction_element)
	desktop.game.faction_levels[faction_element] = 3
	var faction_three_cost: int = desktop.game.faction_cost(faction_element)
	var faction_three_boost: int = desktop.game.faction_boost(faction_element)
	desktop.game.faction_levels[faction_element] = desktop.GAME_STATE.FACTION_MAX_LEVEL
	var faction_max_is_gated: bool = desktop.game.faction_cost(faction_element) == -1 \
			and not desktop._is_interactive(faction_button_center)
	_check(faction_zero_cost == 250 and faction_zero_boost == 0
			and faction_three_cost == 1000 and faction_three_boost == 6 and faction_max_is_gated,
			"faction level, next cost, element boost, and max-level disabled state remain live")
	desktop.game.faction_levels[faction_element] = 0
	desktop.game.coins = faction_zero_cost * 2
	desktop.notice = ""
	desktop._desktop_town_click(desktop._faction_upgrade_rect(0).get_center())
	var faction_success_message: bool = str(desktop.GAME_STATE.FACTION_NAMES[faction_element]) in desktop.notice \
			and "+2% Strength" in desktop.notice
	_check(desktop.game.last_save_ok and desktop.game.faction_level(faction_element) == 1
			and desktop.game.faction_boost(faction_element) == 2
			and desktop.game.coins == faction_zero_cost
			and faction_success_message,
			"affordable faction CTA saves its live cost, level, element boost, and success feedback")
	desktop.game.faction_levels = saved_faction_levels.duplicate(true)
	desktop.game.coins = saved_faction_coins
	desktop.game.save()
	desktop.game.faction_levels[faction_element] = 0
	desktop.game.coins = 0
	desktop.notice = ""
	desktop._desktop_town_click(desktop._faction_upgrade_rect(0).get_center())
	_check(desktop.notice == "Not enough coins." and desktop.game.faction_level(faction_element) == 0
			and desktop.game.coins == 0,
			"unaffordable faction CTA gives an explicit failure without changing the purse or level")
	desktop.game.faction_levels = saved_faction_levels
	desktop.game.coins = saved_faction_coins
	desktop.game.save()
	desktop.notice = saved_town_notice
	desktop.modal = inventory_modal_before_town
	desktop.town_tab = town_tab_before_inventory
	_test_market_workstream(desktop)
	_check(
		desktop.NAV_ITEMS.size() == 5,
		"bottom navigation has five destinations after removing campaign"
	)
	desktop._desktop_click(desktop._nav_rect(1).get_center())
	_check(desktop.modal == "deck", "deck bottom button")
	var lineup_first_rect: Rect2 = desktop._deck_grid_rect(0)
	var lineup_scout_rect: Rect2 = desktop._deck_grid_rect(1)
	_check(desktop._is_interactive(lineup_first_rect.get_center() + desktop.PAGE_CENTER_OFFSET),
			"visible lineup card is interactive")
	_check(desktop._is_interactive(desktop._deck_grid_earlier_rect(lineup_scout_rect).get_center()
			+ desktop.PAGE_CENTER_OFFSET), "lineup reorder arrow shares its visible hit rectangle")
	_check(desktop._is_interactive(desktop.DECK_VIEW_ARTIFACTS_RECT.get_center()
			+ desktop.PAGE_CENTER_OFFSET), "Deck relic-preparation route matches its visible button")
	_check(desktop._is_interactive(desktop.DECK_VIEW_CAMPAIGN_RECT.get_center()
			+ desktop.PAGE_CENTER_OFFSET), "Deck campaign route matches its visible button")
	var hero_portrait_point: Vector2 = desktop.HERO_PANEL.position \
			+ Vector2(desktop.HERO_PANEL.size.x * 0.5, 180.0) + desktop.PAGE_CENTER_OFFSET
	_check(not desktop._is_interactive(hero_portrait_point),
			"decorative hero portrait does not advertise an action it cannot perform")
	var collection_layout_ok := true
	var collection_design_canvas := Rect2(0.0, 0.0, 1920.0, 1080.0)
	var collection_window_scale: float = float(ProjectSettings.get_setting(
			"display/window/size/window_width_override", 1600)) / float(ProjectSettings.get_setting(
			"display/window/size/viewport_width", 1920))
	var collection_window_canvas := Rect2(0.0, 0.0, 1600.0, 900.0)
	var collection_window_nav_top: float = desktop._nav_rect(0).position.y * collection_window_scale
	for collection_slot in range(desktop.COLL_PAGE):
		var collection_rect: Rect2 = desktop._deck_coll_rect(collection_slot)
		var design_screen_rect := Rect2(
				collection_rect.position + desktop.PAGE_CENTER_OFFSET, collection_rect.size)
		var window_screen_rect := Rect2(
				design_screen_rect.position * collection_window_scale,
				design_screen_rect.size * collection_window_scale)
		collection_layout_ok = collection_layout_ok \
				and collection_design_canvas.encloses(design_screen_rect) \
				and design_screen_rect.end.y < desktop._nav_rect(0).position.y \
				and collection_window_canvas.encloses(window_screen_rect) \
				and window_screen_rect.end.y < collection_window_nav_top
	_check(collection_layout_ok,
			"all twelve Deck collection cards fit above navigation at 1920x1080 and projected 1600x900")
	var deck_layout_fit: bool = collection_design_canvas.encloses(Rect2(
					desktop.DECK_COLLECTION_PANEL.position + desktop.PAGE_CENTER_OFFSET,
					desktop.DECK_COLLECTION_PANEL.size)) \
			and collection_design_canvas.encloses(Rect2(
					desktop.DECK_LINEUP_PANEL.position + desktop.PAGE_CENTER_OFFSET,
					desktop.DECK_LINEUP_PANEL.size)) \
			and collection_design_canvas.encloses(Rect2(
					desktop.HERO_PANEL.position + desktop.PAGE_CENTER_OFFSET,
					desktop.HERO_PANEL.size)) \
			and desktop.DECK_COLLECTION_PANEL.encloses(desktop.DECK_COLLECTION_HEADER) \
			and desktop.DECK_COLLECTION_PANEL.encloses(desktop.DECK_KIND_ROW) \
			and desktop.DECK_COLLECTION_PANEL.encloses(desktop.DECK_ATTACK_ROW) \
			and desktop.DECK_COLLECTION_HEADER.encloses(desktop.DECK_COLL_PAGE_BACK_RECT) \
			and desktop.DECK_COLLECTION_HEADER.encloses(desktop.DECK_COLL_PAGE_NEXT_RECT) \
			and desktop.DECK_LINEUP_PANEL.encloses(desktop.DECK_LINEUP_HEADER) \
			and desktop.DECK_LINEUP_HEADER.encloses(desktop.DECK_VIEW_ARTIFACTS_RECT) \
			and desktop.DECK_LINEUP_HEADER.encloses(desktop.DECK_VIEW_CAMPAIGN_RECT) \
			and not desktop.DECK_VIEW_ARTIFACTS_RECT.intersects(desktop.DECK_VIEW_CAMPAIGN_RECT) \
			and desktop.DECK_COLLECTION_PANEL.end.x + 20.0 <= desktop.HERO_PANEL.position.x
	for lineup_slot in range(8):
		var lineup_rect: Rect2 = desktop._deck_grid_rect(lineup_slot)
		deck_layout_fit = deck_layout_fit \
				and desktop.DECK_LINEUP_PANEL.encloses(lineup_rect) \
				and lineup_rect.encloses(desktop._deck_grid_earlier_rect(lineup_rect)) \
				and lineup_rect.encloses(desktop._deck_grid_later_rect(lineup_rect))
	for filter_index in range(3):
		deck_layout_fit = deck_layout_fit \
				and desktop.DECK_KIND_ROW.encloses(desktop._deck_kind_filter_rect(filter_index)) \
				and desktop.DECK_ATTACK_ROW.encloses(desktop._deck_attack_filter_rect(filter_index))
	_check(deck_layout_fit,
			"Deck reference layout keeps collection, leader rail, formation, and all visible controls inside their matching surfaces")
	var deck_filter_hit_targets_ok := true
	for filter_index in range(3):
		deck_filter_hit_targets_ok = deck_filter_hit_targets_ok \
				and desktop._is_interactive(desktop._deck_kind_filter_rect(filter_index).get_center()
						+ desktop.PAGE_CENTER_OFFSET) \
				and desktop._is_interactive(desktop._deck_attack_filter_rect(filter_index).get_center()
						+ desktop.PAGE_CENTER_OFFSET)
	_check(deck_filter_hit_targets_ok,
			"all six visible Deck filters expose matching pointer hit targets")
	_check(desktop._is_interactive(desktop.DECK_COLL_PAGE_NEXT_RECT.get_center()
			+ desktop.PAGE_CENTER_OFFSET), "collection pager hit area matches its visible next button")
	# Reorder arrows remain attached to the selected lineup card, independent of focus.
	desktop._desktop_deck_click(desktop._deck_grid_earlier_rect(lineup_scout_rect).get_center())
	_check(desktop.game.selected[0] == "scout", "deck arrow moves selected unit earlier")
	# Scout now leads slot 0; its later arrow restores the original order.
	desktop._desktop_deck_click(desktop._deck_grid_later_rect(desktop._deck_grid_rect(0)).get_center())
	_check(desktop.game.selected[0] == "warden", "deck arrow moves selected unit later")
	# Lineup card bodies open the existing, fully actionable Card Info modal.
	desktop._desktop_deck_click(desktop._deck_grid_rect(0).get_center())
	_check(desktop.card_info_open and desktop.card_info_id == "warden",
			"lineup card opens its card-detail modal")
	_check(desktop._is_interactive(desktop._ci_lineup_earlier().get_center())
			and desktop._is_interactive(desktop._ci_lineup_later().get_center())
			and desktop._is_interactive(desktop._ci_lineup_remove().get_center()),
			"selected-card detail exposes reorder and remove actions")
	var deck_lineup_before_detail_actions: Array = desktop.game.selected.duplicate()
	desktop._desktop_card_info_click(desktop._ci_lineup_later().get_center())
	_check(desktop.game.selected[1] == "warden", "Card Info later action changes battle order")
	desktop._desktop_card_info_click(desktop._ci_lineup_earlier().get_center())
	_check(desktop.game.selected == deck_lineup_before_detail_actions,
			"Card Info earlier action restores the original battle order")
	desktop._desktop_card_info_click(desktop._ci_lineup_remove().get_center())
	_check(not desktop.game.selected.has("warden") and desktop.game.selected.size() == 7,
			"Card Info remove action frees one lineup slot")
	desktop._open_card_info("sentinel")
	_check(desktop._is_interactive(desktop._ci_lineup_add().get_center()),
			"owned, unselected Card Info exposes its Add action")
	desktop._desktop_card_info_click(desktop._ci_lineup_add().get_center())
	_check(desktop.game.selected.has("sentinel") and desktop.game.selected.size() == 8,
			"Card Info Add fills the newly freed lineup slot")
	desktop.game.selected = deck_lineup_before_detail_actions.duplicate()
	desktop.game.save()
	desktop._desktop_card_info_click(desktop._ci_close().get_center())
	_check(not desktop.card_info_open, "Deck card detail closes through its visible close target")

	# Deck's custom focus mode keeps the existing pointer actions reachable from
	# both keyboard and controller input, including nested detail return focus.
	var saved_deck_focus_kind: String = desktop.deck_kind
	var saved_deck_focus_attack: String = desktop.deck_filter
	var saved_deck_focus_page: int = desktop.deck_page
	var saved_deck_focus_notice: String = desktop.notice
	var saved_deck_focus_transitions: bool = desktop.transitions_enabled
	desktop.transitions_enabled = false
	desktop.deck_kind = "all"
	desktop.deck_filter = "all"
	desktop.deck_page = 0
	desktop.deck_keyboard_focus = false
	desktop.deck_focus_return_valid = false
	_send_key(desktop, KEY_F)
	var deck_focus_hint: String = desktop._deck_keyboard_hint_copy()
	var deck_focus_hint_width: float = desktop.SANS.get_string_size(
			deck_focus_hint, HORIZONTAL_ALIGNMENT_CENTER, -1, 10).x
	_check(desktop.deck_keyboard_focus and not desktop._shell_keyboard_available()
			and desktop.deck_focus_index == 0
			and desktop._deck_keyboard_focus_rect() == desktop._deck_grid_rect(0)
			and deck_focus_hint.contains("D-PAD / ARROWS / TAB MOVE")
			and deck_focus_hint.contains("A / ENTER SELECT")
			and deck_focus_hint.contains("X / F EXIT")
			and deck_focus_hint_width <= desktop.DECK_KEYBOARD_HINT_RECT.size.x,
			"F enters Deck focus on the first formation card with a visible outline and fitted keyboard/controller guidance")
	_send_key(desktop, KEY_TAB)
	_check(desktop.deck_focus_index == 1
			and desktop._deck_keyboard_focus_rect() == desktop._deck_grid_rect(1),
			"Tab advances Deck focus through the ordered formation")
	_send_key(desktop, KEY_TAB, true)
	_check(desktop.deck_focus_index == 0
			and desktop._deck_keyboard_focus_rect() == desktop._deck_grid_rect(0),
			"Shift-Tab reverses Deck focus without leaving the formation")
	_send_key(desktop, KEY_ENTER)
	_check(desktop.card_info_open and desktop.card_info_id == "warden"
			and not desktop.deck_keyboard_focus and desktop.deck_focus_return_valid,
			"Enter opens the focused formation card through the existing Card Info action")
	_send_key(desktop, KEY_ESCAPE)
	_check(not desktop.card_info_open and desktop.deck_keyboard_focus
			and desktop._deck_keyboard_focus_rect() == desktop._deck_grid_rect(0)
			and not desktop.deck_focus_return_valid,
			"closing Card Info with Escape restores Deck focus to the originating formation card")
	_send_key(desktop, KEY_ENTER)
	_send_key(desktop, KEY_TAB)
	_check(desktop.card_info_open and desktop.card_info_keyboard_focus
			and desktop._card_info_focus_rect() == desktop._ci_close(),
			"Deck Card Info exposes its close action to the keyboard focus loop")
	_send_key(desktop, KEY_ENTER)
	_check(not desktop.card_info_open and desktop.deck_keyboard_focus
			and desktop._deck_keyboard_focus_rect() == desktop._deck_grid_rect(0),
			"activating the Card Info close target also restores the originating Deck focus")

	# X toggles the Deck-specific focus mode; the D-pad and left stick then
	# route into the same bounded keyboard focus order and A/B actions.
	_send_key(desktop, KEY_F)
	_send_controller_button(desktop, JOY_BUTTON_X)
	_check(desktop.deck_keyboard_focus and desktop.deck_focus_index == 0,
			"controller X enters Deck focus through the existing F shortcut")
	_send_controller_button(desktop, JOY_BUTTON_DPAD_RIGHT)
	_check(desktop.deck_focus_index == 1 and desktop.controller_repeat_direction == KEY_RIGHT,
			"D-pad Right moves one Deck target immediately and arms held navigation")
	desktop._controller_update_repeat(0.35)
	_check(desktop.deck_focus_index == 2,
			"held D-pad navigation repeats at the configured initial delay")
	_send_controller_button(desktop, JOY_BUTTON_DPAD_RIGHT, false)
	_check(desktop.controller_repeat_direction == KEY_NONE,
			"releasing the D-pad stops its navigation repeat")
	_send_controller_axis(desktop, JOY_AXIS_LEFT_Y, 0.2)
	_check(desktop.deck_focus_index == 2 and desktop.controller_axis_direction == KEY_NONE,
			"left-stick input below the deadzone does not move Deck focus")
	_send_controller_axis(desktop, JOY_AXIS_LEFT_Y, 0.75)
	_check(desktop.deck_focus_index == 3 and desktop.controller_axis_direction == KEY_DOWN,
			"left-stick Down maps to the next Deck focus target")
	_send_controller_axis(desktop, JOY_AXIS_LEFT_Y, 0.0)
	for _reverse_step in range(3):
		_send_controller_button(desktop, JOY_BUTTON_LEFT_SHOULDER)
	_check(desktop.deck_focus_index == 0,
			"left shoulder uses reverse Tab navigation to return to the first Deck target")
	_send_controller_button(desktop, JOY_BUTTON_A)
	_check(desktop.card_info_open and desktop.card_info_id == "warden"
			and not desktop.deck_keyboard_focus,
			"controller A activates the focused formation card")
	_send_controller_button(desktop, JOY_BUTTON_B)
	_check(not desktop.card_info_open and desktop.deck_keyboard_focus
			and desktop._deck_keyboard_focus_rect() == desktop._deck_grid_rect(0),
			"controller B closes Card Info and restores the originating Deck focus")
	_send_controller_button(desktop, JOY_BUTTON_X)
	_check(not desktop.deck_keyboard_focus and desktop._shell_keyboard_available(),
			"controller X exits Deck focus and returns navigation to the shell")
	_send_controller_button(desktop, JOY_BUTTON_Y)
	_check(desktop.shell_keyboard_focus,
			"controller Y routes to the existing shell Tab navigation")
	_send_key(desktop, KEY_F)
	_check(desktop.deck_keyboard_focus and not desktop.shell_keyboard_focus,
			"starting Deck focus transfers input ownership from the shell")
	var deck_collection_focus_key := ""
	var deck_collection_focus_id := ""
	for deck_focus_target in desktop._deck_keyboard_focus_targets():
		if str(deck_focus_target.get("kind", "")) == "collection_card" \
				and str(deck_focus_target.get("id", "")) != str(GAME.HERO.get("id", "")):
			deck_collection_focus_key = str(deck_focus_target.get("key", ""))
			deck_collection_focus_id = str(deck_focus_target.get("id", ""))
			break
	var deck_collection_return_ok := deck_collection_focus_key != "" \
			and _deck_focus_to_key(desktop, deck_collection_focus_key)
	if deck_collection_return_ok:
		_send_key(desktop, KEY_ENTER)
		deck_collection_return_ok = desktop.card_info_open \
				and desktop.card_info_id == deck_collection_focus_id
	if deck_collection_return_ok:
		_send_key(desktop, KEY_ESCAPE)
		var restored_deck_target: Dictionary = desktop._deck_keyboard_focus_targets()[desktop.deck_focus_index]
		deck_collection_return_ok = not desktop.card_info_open and desktop.deck_keyboard_focus \
				and str(restored_deck_target.get("key", "")) == deck_collection_focus_key
	_check(deck_collection_return_ok,
			"closing collection-card details with Escape restores focus to that exact collection card")

	var deck_keyboard_kind_found := _deck_focus_to_key(desktop, "kind:1")
	_check(deck_keyboard_kind_found and desktop._deck_keyboard_focus_rect() == desktop._deck_kind_filter_rect(1),
			"Tab focus includes the visible Deck kind filters")
	_send_key(desktop, KEY_ENTER)
	_check(desktop.deck_kind == "hero" and desktop.deck_page == 0
			and desktop._deck_keyboard_focus_rect() == desktop._deck_kind_filter_rect(1),
			"Enter selects the focused kind filter and keeps focus on that filter")
	var deck_keyboard_kind_reset_found := _deck_focus_to_key(desktop, "kind:0")
	_send_key(desktop, KEY_ENTER)
	var deck_keyboard_attack_found := _deck_focus_to_key(desktop, "attack:1")
	_check(deck_keyboard_kind_reset_found and deck_keyboard_attack_found
			and desktop._deck_keyboard_focus_rect() == desktop._deck_attack_filter_rect(1),
			"Deck focus remains keyed to visible filter controls as the collection changes")
	_send_key(desktop, KEY_ENTER)
	_check(desktop.deck_filter == "melee" and desktop.deck_page == 0
			and desktop._deck_keyboard_focus_rect() == desktop._deck_attack_filter_rect(1),
			"Enter applies the focused attack filter through Deck's existing filter action")
	var deck_keyboard_attack_reset_found := _deck_focus_to_key(desktop, "attack:0")
	_send_key(desktop, KEY_ENTER)
	_check(deck_keyboard_attack_reset_found and desktop.deck_filter == "all",
			"keyboard selection restores the all-attacks collection filter")

	var deck_keyboard_paging_ok: bool = desktop._deck_page_count(desktop._deck_filtered_units()) > 1
	if deck_keyboard_paging_ok:
		deck_keyboard_paging_ok = _deck_focus_to_key(desktop, "page:next")
		if deck_keyboard_paging_ok:
			_send_key(desktop, KEY_ENTER)
			deck_keyboard_paging_ok = desktop.deck_page == 1 \
					and desktop._deck_keyboard_focus_rect() == desktop.DECK_COLL_PAGE_NEXT_RECT
		if deck_keyboard_paging_ok:
			deck_keyboard_paging_ok = _deck_focus_to_key(desktop, "page:previous")
		if deck_keyboard_paging_ok:
			_send_key(desktop, KEY_ENTER)
			deck_keyboard_paging_ok = desktop.deck_page == 0 \
					and desktop._deck_keyboard_focus_rect() == desktop.DECK_COLL_PAGE_NEXT_RECT
	_check(deck_keyboard_paging_ok,
			"keyboard focus can page the collection forward and back while following the available pager action")

	var deck_keyboard_artifacts_route_ok := _deck_focus_to_key(desktop, "view:artifacts")
	if deck_keyboard_artifacts_route_ok:
		_send_key(desktop, KEY_ENTER)
		deck_keyboard_artifacts_route_ok = desktop.modal == "inventory" and not desktop.deck_keyboard_focus
	desktop._navigate("deck")
	_send_key(desktop, KEY_F)
	var deck_keyboard_campaign_route_ok := _deck_focus_to_key(desktop, "view:campaign")
	if deck_keyboard_campaign_route_ok:
		_send_key(desktop, KEY_ENTER)
		deck_keyboard_campaign_route_ok = desktop.modal == "campaign" and not desktop.deck_keyboard_focus
	_check(deck_keyboard_artifacts_route_ok and deck_keyboard_campaign_route_ok,
			"keyboard selection activates both Deck view routes without bypassing their existing destinations")
	desktop._navigate("deck")
	desktop.deck_kind = saved_deck_focus_kind
	desktop.deck_filter = saved_deck_focus_attack
	desktop.deck_page = saved_deck_focus_page
	desktop.deck_keyboard_focus = false
	desktop.deck_focus_index = 0
	desktop.deck_focus_return_valid = false
	desktop.deck_focus_return_key = ""
	desktop.notice = saved_deck_focus_notice
	desktop.transitions_enabled = saved_deck_focus_transitions

	# Empty decorative space remains inert; all meaningful lineup changes are explicit.
	var hero_rail_gap_point: Vector2 = desktop.HERO_PANEL.position \
			+ Vector2(desktop.HERO_PANEL.size.x * 0.5, desktop.HERO_PANEL.size.y * 0.89) \
			+ desktop.PAGE_CENTER_OFFSET
	_check(not desktop._is_interactive(hero_rail_gap_point),
			"decorative leader-rail gap does not intercept input")
	# Kind filter row (CardType) beneath the lineup: all / hero / units.
	desktop._desktop_deck_click(desktop._deck_kind_filter_rect(2).get_center())
	_check(desktop.deck_kind == "units", "kind chip switches to units")
	_check(desktop._deck_filtered_units().size() == desktop.game.all_units().size(),
			"units kind shows every unit")
	desktop._desktop_deck_click(desktop._deck_kind_filter_rect(1).get_center())
	_check(desktop.deck_kind == "hero", "kind chip switches to hero")
	_check(desktop._deck_filtered_units().size() == 1, "hero kind shows only the hero")
	desktop._desktop_deck_click(desktop._deck_kind_filter_rect(0).get_center())
	_check(desktop.deck_kind == "all", "kind chip resets to all")
	# Attack filter row (AttackType): all / melee / ranged.
	desktop._desktop_deck_click(desktop._deck_attack_filter_rect(1).get_center())
	_check(desktop.deck_filter == "melee", "deck filter chip switches to melee")
	for u in desktop._deck_filtered_units():
		_check(u["type"] == "melee", "melee filter shows only melee units")
	desktop._desktop_deck_click(desktop._deck_attack_filter_rect(2).get_center())
	_check(desktop.deck_filter == "ranged", "deck filter chip switches to ranged")
	desktop._desktop_deck_click(desktop._deck_attack_filter_rect(0).get_center())
	_check(desktop.deck_filter == "all", "deck filter chip resets to all")
	# Find the sealed Clockwork Sentry in the paginated, two-row collection.
	var deck_collection: Array = desktop._deck_filtered_units()
	var clockwork_index := -1
	for index in range(deck_collection.size()):
		if str(deck_collection[index].get("id", "")) == "clockwork_sentry":
			clockwork_index = index
			break
	_check(clockwork_index >= 0, "Clockwork Sentry appears in the all-cards collection")
	var clockwork_page := int(clockwork_index / desktop.COLL_PAGE)
	for page_step in range(clockwork_page):
		desktop._desktop_deck_click(desktop.DECK_COLL_PAGE_NEXT_RECT.get_center())
	_check(desktop.deck_page == clockwork_page, "collection pager reaches the selected card page")
	var clockwork_slot: int = clockwork_index % desktop.COLL_PAGE
	desktop._desktop_deck_click(desktop._deck_coll_rect(clockwork_slot).get_center())
	_check(desktop.card_info_open and desktop.card_info_id == "clockwork_sentry",
			"collection card opens Card Info before routing to Summon")
	desktop._desktop_card_info_click(desktop._ci_lineup_summon().get_center())
	_check(desktop.modal == "summon" and not desktop.card_info_open,
			"sealed Card Info action opens the Summon rite")
	# Return to the deck (transitions still disabled) before the transition exercise.
	desktop._navigate("deck")
	_check(desktop.modal == "deck", "deck reopens immediately with transitions disabled")
	var first_formation_unit_id: String = str(desktop.game.selected[0])
	desktop._desktop_deck_click(desktop.DECK_VIEW_ARTIFACTS_RECT.get_center())
	var prepared_cards: Array = desktop._inventory_cards()
	var prepared_card_id: String = str(
			prepared_cards[desktop.inventory_card_index].get("id", "")
	)
	_check(desktop.modal == "inventory" and prepared_card_id == first_formation_unit_id
			and desktop._inventory_card_context_label(prepared_card_id) == "FORMATION MEMBER 1 / 8",
			"Deck's Equip Relics action opens Artifacts on the first formation member")
	var formation_for_context: Array = desktop.game.selected.duplicate()
	desktop.game.selected.erase(first_formation_unit_id)
	_check(
		desktop._inventory_card_context_label(first_formation_unit_id) == "OWNED · NOT IN FORMATION"
			and desktop._inventory_card_context_label(str(GAME.HERO.get("id", ""))) == "FIXED LEADER",
		"Artifacts distinguishes bench-owned units from the fixed hero leader"
	)
	desktop.game.selected = formation_for_context
	desktop._navigate("deck")
	_send_key(desktop, KEY_E)
	var keyboard_prepared_cards: Array = desktop._inventory_cards()
	var keyboard_prepared_id: String = str(
			keyboard_prepared_cards[desktop.inventory_card_index].get("id", "")
	)
	_check(desktop.modal == "inventory" and keyboard_prepared_id == first_formation_unit_id,
			"visible Deck relic-preparation shortcut also works by keyboard")
	var inventory_focus_hint: String = desktop._inventory_keyboard_hint_copy()
	var inventory_focus_hint_width: float = desktop.SANS.get_string_size(
			inventory_focus_hint, HORIZONTAL_ALIGNMENT_CENTER, -1,
			desktop.INVENTORY_KEYBOARD_HINT_FONT_SIZE).x
	var inventory_hint_coin_rect := Rect2(276.0, 906.0, 280.0, 26.0)
	var inventory_hint_summary_rect := Rect2(1210.0, 908.0, 480.0, 22.0)
	_check(inventory_focus_hint.contains("F / X: FOCUS LOADOUT")
			and inventory_focus_hint_width <= desktop.INVENTORY_KEYBOARD_HINT_RECT.size.x
			and desktop.INVENTORY_FOOTER.encloses(desktop.INVENTORY_KEYBOARD_HINT_RECT)
			and not desktop.INVENTORY_KEYBOARD_HINT_RECT.intersects(inventory_hint_coin_rect)
			and not desktop.INVENTORY_KEYBOARD_HINT_RECT.intersects(inventory_hint_summary_rect),
			"Artifacts shows concise loadout-focus guidance within the footer without covering purse or ledger")
	var loadout_equipment_before_keyboard: Dictionary = desktop.game.equipment.duplicate(true)
	var loadout_upgrades_before_keyboard: Dictionary = desktop.game.upgrades.duplicate(true)
	var loadout_coins_before_keyboard: int = desktop.game.coins
	var loadout_owned_before_keyboard: Array = desktop.game.owned.duplicate()
	var loadout_selected_before_keyboard: Array = desktop.game.selected.duplicate()
	var loadout_artifacts_before_keyboard: Array = desktop.game.artifacts_owned.duplicate()
	var loadout_start_index: int = desktop.inventory_card_index
	var keyboard_relics: Array = desktop._inventory_relics()
	var keyboard_relic_id: String = str(keyboard_relics[0].get("id", ""))
	var keyboard_relic_cost: int = desktop.game.upgrade_cost(keyboard_relic_id)
	desktop.game.equipment.erase(keyboard_relic_id)
	desktop.game.upgrades[keyboard_relic_id] = 0
	desktop.game.coins = maxi(desktop.game.coins, keyboard_relic_cost)
	_send_key(desktop, KEY_F)
	var focused_inventory_hint: String = desktop._inventory_keyboard_hint_copy()
	_check(desktop.inventory_keyboard_focus and not desktop._shell_keyboard_available()
			and desktop._inventory_keyboard_focus_rect() == desktop.INVENTORY_CARD_SELECT_PREVIOUS
			and focused_inventory_hint.contains("A / ENTER SELECT")
			and focused_inventory_hint.contains("X / F EXIT"),
			"F focuses the loadout selector with a visible action outline and activation guidance")
	_send_key(desktop, KEY_RIGHT)
	_check(desktop._inventory_keyboard_focus_rect() == desktop.INVENTORY_CARD_SELECT_NEXT,
			"arrow navigation focuses the next owned-card selector")
	var second_formation_unit_id: String = str(desktop.game.selected[1])
	var second_formation_card_index := -1
	for loadout_card_index in range(keyboard_prepared_cards.size()):
		if str(keyboard_prepared_cards[loadout_card_index].get("id", "")) == second_formation_unit_id:
			second_formation_card_index = loadout_card_index
			break
	var loadout_card_steps := 0
	while str(desktop._inventory_cards()[desktop.inventory_card_index].get("id", "")) \
			!= second_formation_unit_id and loadout_card_steps < keyboard_prepared_cards.size():
		_send_key(desktop, KEY_ENTER)
		loadout_card_steps += 1
	var selected_loadout_card_id: String = str(
			desktop._inventory_cards()[desktop.inventory_card_index].get("id", "")
	)
	_check(second_formation_card_index >= 0 and selected_loadout_card_id == second_formation_unit_id
			and desktop._inventory_card_context_label(selected_loadout_card_id) == "FORMATION MEMBER 2 / 8",
			"keyboard card selection traverses from the first to the second formation member with live context")
	_send_key(desktop, KEY_TAB)
	_check(desktop._inventory_keyboard_focus_rect() == desktop._inventory_equip_rect(0),
			"Tab moves from card selection to the first available relic Equip action")
	_send_key(desktop, KEY_ENTER)
	_check(str(desktop.game.equipment.get(keyboard_relic_id, "")) == selected_loadout_card_id,
			"keyboard Equip assigns the live relic to the focused formation member")
	_send_key(desktop, KEY_TAB)
	var keyboard_coins_before_upgrade: int = desktop.game.coins
	var keyboard_upgrade_cost: int = desktop.game.upgrade_cost(keyboard_relic_id)
	_send_key(desktop, KEY_ENTER)
	_check(int(desktop.game.upgrades.get(keyboard_relic_id, 0)) == 1
			and desktop.game.coins == keyboard_coins_before_upgrade - keyboard_upgrade_cost,
			"keyboard Upgrade uses the existing save-backed relic price and level")
	for artifact_value in GAME.ARTIFACTS:
		if desktop.game.artifacts_owned.size() > desktop.INVENTORY_PAGE_SIZE:
			break
		var additional_relic_id := str(artifact_value.get("id", ""))
		if not desktop.game.artifacts_owned.has(additional_relic_id):
			desktop.game.artifacts_owned.append(additional_relic_id)
	var page_focus_targets: Array[Dictionary] = desktop._inventory_keyboard_focus_targets()
	var page_next_focus_index := -1
	for focus_target_index in range(page_focus_targets.size()):
		if str(page_focus_targets[focus_target_index].get("id", "")) == "page_next":
			page_next_focus_index = focus_target_index
			break
	var inventory_keyboard_paging_ok := page_next_focus_index >= 0
	if inventory_keyboard_paging_ok:
		var tabs_to_page_next := posmod(page_next_focus_index - desktop.inventory_focus_index,
				page_focus_targets.size())
		for _tab_step in range(tabs_to_page_next):
			_send_key(desktop, KEY_TAB)
		inventory_keyboard_paging_ok = desktop._inventory_keyboard_focus_rect() == desktop.INVENTORY_PAGE_NEXT
		_send_key(desktop, KEY_ENTER)
		inventory_keyboard_paging_ok = inventory_keyboard_paging_ok \
				and desktop.inventory_relic_page == 1 \
				and desktop._inventory_keyboard_focus_rect() == desktop.INVENTORY_PAGE_BACK
		_send_key(desktop, KEY_ENTER)
		inventory_keyboard_paging_ok = inventory_keyboard_paging_ok \
				and desktop.inventory_relic_page == 0
	_check(inventory_keyboard_paging_ok,
			"keyboard Tab/Enter pages forward and back while keeping the visible focus target on the available action")
	_send_key(desktop, KEY_F)
	desktop.game.equipment = loadout_equipment_before_keyboard.duplicate(true)
	desktop.game.upgrades = loadout_upgrades_before_keyboard.duplicate(true)
	desktop.game.coins = loadout_coins_before_keyboard
	desktop.game.owned = loadout_owned_before_keyboard.duplicate()
	desktop.game.selected = loadout_selected_before_keyboard.duplicate()
	desktop.game.artifacts_owned = loadout_artifacts_before_keyboard.duplicate()
	desktop.game.save()
	desktop.inventory_card_index = loadout_start_index
	desktop.inventory_relic_page = 0
	desktop.notice = ""
	_check(not desktop.inventory_keyboard_focus and desktop._shell_keyboard_available()
			and desktop.game.equipment == loadout_equipment_before_keyboard
			and desktop.game.upgrades == loadout_upgrades_before_keyboard
			and desktop.game.coins == loadout_coins_before_keyboard
			and desktop.game.owned == loadout_owned_before_keyboard
			and desktop.game.selected == loadout_selected_before_keyboard
			and desktop.game.artifacts_owned == loadout_artifacts_before_keyboard,
			"loadout keyboard review restores all saved ownership, formation, equipment, upgrade, and currency state")
	desktop._navigate("deck")
	desktop._desktop_deck_click(desktop.DECK_VIEW_CAMPAIGN_RECT.get_center())
	_check(desktop.modal == "campaign", "Deck's visible campaign button routes directly to Campaign")
	desktop._navigate("deck")
	_check(desktop.modal == "deck", "Deck reopens after its campaign shortcut")
	# Exercise both halves of the transition without waiting on wall-clock time.
	desktop.transitions_enabled = true
	desktop._navigate("campaign")
	_check(desktop.transition_active and desktop.modal == "deck", "transition starts on the old screen")
	desktop._desktop_click(desktop._nav_rect(0).get_center())
	_check(desktop.transition_active and desktop.modal == "deck",
			"footer navigation is consumed while the transition veil owns pointer input")
	var transition_hotkey := InputEventKey.new()
	transition_hotkey.keycode = KEY_2
	transition_hotkey.pressed = true
	desktop._unhandled_key_input(transition_hotkey)
	_check(desktop.transition_active and desktop.modal == "deck",
			"page shortcuts are consumed while the transition veil owns input")
	desktop._process(0.17)
	_check(desktop.modal == "campaign" and desktop.transition_active, "destination switches at midpoint")
	desktop._process(0.17)
	_check(not desktop.transition_active, "transition finishes")
	desktop.transitions_enabled = false
	# The overflow menu reuses existing destinations rather than duplicating them.
	desktop._navigate("deck")
	desktop.shell_keyboard_focus = false
	desktop.shell_focus_return_valid = false
	_send_key(desktop, KEY_TAB)
	_check(desktop.shell_keyboard_focus and desktop.shell_focus_index == 1,
			"Tab enters the shell on the current primary destination")
	_send_key(desktop, KEY_ESCAPE)
	_check(desktop.modal == "" and desktop.shell_keyboard_focus and desktop.shell_focus_index == 0,
			"Escape returns to World and keeps shell focus aligned with the active destination")
	for _shell_step in range(5):
		_send_key(desktop, KEY_TAB)
	_check(desktop.shell_focus_index == desktop.SHELL_FOCUS_MORE,
			"shell Tab traversal reaches More after the five primary destinations")
	_send_key(desktop, KEY_ENTER)
	_check(desktop.more_menu_open and not desktop.shell_keyboard_focus
			and not desktop._shell_keyboard_available()
			and desktop.shell_focus_return_valid
			and desktop.shell_focus_return_index == desktop.SHELL_FOCUS_MORE,
			"Enter opens More and remembers its shell focus return target")
	_send_key(desktop, KEY_ESCAPE)
	_check(not desktop.more_menu_open and desktop.shell_keyboard_focus
			and desktop._shell_keyboard_available()
			and desktop.shell_focus_index == desktop.SHELL_FOCUS_MORE
			and not desktop.shell_focus_return_valid,
			"Escape closes keyboard-opened More and restores its visible shell focus")
	_send_key(desktop, KEY_ENTER)
	_send_key(desktop, KEY_DOWN)
	_send_key(desktop, KEY_DOWN)
	_send_key(desktop, KEY_ENTER)
	_check(desktop.modal == "codex" and not desktop.more_menu_open
			and desktop.shell_keyboard_focus
			and desktop.shell_focus_index == desktop.SHELL_FOCUS_MORE,
			"keyboard activation from More preserves shell focus after routing")
	_send_key(desktop, KEY_1)
	_check(desktop.modal == "" and desktop.shell_keyboard_focus and desktop.shell_focus_index == 0,
			"number-key navigation also updates the visible shell focus target")
	_send_key(desktop, KEY_TAB, true)
	_check(desktop.shell_focus_index == desktop.SHELL_FOCUS_WORLD
			and desktop._shell_focus_rect(desktop.SHELL_FOCUS_WORLD) == desktop.WORLD_EXPEDITION_BUTTON,
			"World keyboard traversal reaches the high-priority expedition action")
	_send_key(desktop, KEY_ENTER)
	_check(desktop.modal == "campaign" and desktop.shell_focus_index == 0,
			"keyboard activation enters Campaign and returns shell focus to its active tab")
	_send_key(desktop, KEY_1)
	_send_key(desktop, KEY_TAB, true)
	_send_key(desktop, KEY_TAB, true)
	_check(desktop.shell_focus_index == desktop.SHELL_FOCUS_AUDIO,
			"Shift-Tab can move from the World action to the Audio shell utility")
	_send_key(desktop, KEY_ENTER)
	_check(desktop.audio_settings_open and not desktop.shell_keyboard_focus
			and not desktop._shell_keyboard_available()
			and desktop.shell_focus_return_valid
			and desktop.shell_focus_return_index == desktop.SHELL_FOCUS_AUDIO,
			"Enter opens Audio Settings and remembers its shell focus return target")
	_send_key(desktop, KEY_TAB, true)
	_check(desktop.audio_keyboard_focus and desktop.audio_focus_index == desktop.AUDIO_FOCUS_CLOSE,
			"reverse Tab reaches the dedicated Audio close target")
	_send_key(desktop, KEY_ENTER)
	_check(not desktop.audio_settings_open and desktop.shell_keyboard_focus
			and desktop.shell_focus_index == desktop.SHELL_FOCUS_AUDIO
			and desktop._shell_keyboard_available(),
			"Enter on Audio Close returns focus to the Audio shell utility")
	_send_key(desktop, KEY_ENTER)
	_send_key(desktop, KEY_ESCAPE)
	_check(not desktop.audio_settings_open and desktop.shell_keyboard_focus
			and desktop.shell_focus_index == desktop.SHELL_FOCUS_AUDIO,
			"Escape on Audio Settings also restores the shell focus origin")
	desktop._desktop_click(desktop.MORE_MENU_BUTTON.get_center())
	_check(desktop.more_menu_open, "hamburger menu opens")
	var menu_page_before_shortcut: String = desktop.modal
	var menu_hotkey := InputEventKey.new()
	menu_hotkey.keycode = KEY_2
	menu_hotkey.pressed = true
	desktop._unhandled_key_input(menu_hotkey)
	_check(desktop.more_menu_open and desktop.modal == menu_page_before_shortcut,
			"open More menu consumes page shortcuts without navigating underneath")
	var menu_down := InputEventKey.new()
	menu_down.keycode = KEY_DOWN
	menu_down.pressed = true
	desktop._unhandled_key_input(menu_down)
	_check(desktop.more_menu_keyboard_focus and desktop.more_menu_focus_index == 0,
			"More keyboard navigation reveals a focus ring on the first row")
	var menu_up := InputEventKey.new()
	menu_up.keycode = KEY_UP
	menu_up.pressed = true
	desktop._unhandled_key_input(menu_up)
	_check(desktop.more_menu_focus_index == 3,
			"More keyboard focus wraps upward to the last row")
	desktop._desktop_click(desktop.MORE_MENU_PANEL.position + Vector2(40, 20))
	_check(desktop.more_menu_open and not desktop.more_menu_keyboard_focus,
			"pointer clicks on menu chrome hand off cleanly from keyboard focus")
	var menu_escape := InputEventKey.new()
	menu_escape.keycode = KEY_ESCAPE
	menu_escape.pressed = true
	desktop._unhandled_key_input(menu_escape)
	_check(not desktop.more_menu_open and not desktop.more_menu_keyboard_focus
			and desktop.modal == menu_page_before_shortcut,
			"Escape closes More and clears focus without changing the underlying page")
	desktop._desktop_click(desktop.MORE_MENU_BUTTON.get_center())
	var keyboard_menu_down := InputEventKey.new()
	keyboard_menu_down.keycode = KEY_DOWN
	keyboard_menu_down.pressed = true
	desktop._unhandled_key_input(keyboard_menu_down)
	desktop._unhandled_key_input(keyboard_menu_down)
	var keyboard_menu_enter := InputEventKey.new()
	keyboard_menu_enter.keycode = KEY_ENTER
	keyboard_menu_enter.pressed = true
	desktop._unhandled_key_input(keyboard_menu_enter)
	_check(desktop.modal == "codex" and not desktop.more_menu_open,
			"keyboard focus activates the selected More destination")
	desktop._navigate("campaign")
	desktop._desktop_click(desktop.MORE_MENU_BUTTON.get_center())
	var modal_before_menu_drag: String = desktop.modal
	var world_offset_before_menu_drag: float = desktop.world_offset
	var target_offset_before_menu_drag: float = desktop.target_offset
	desktop.modal = ""
	var menu_drag_start: Vector2 = desktop.WORLD_VIEW.get_center()
	desktop._desktop_down(menu_drag_start)
	desktop._desktop_move(menu_drag_start + Vector2(140, 0))
	desktop._desktop_up(menu_drag_start + Vector2(140, 0))
	_check(desktop.more_menu_open and desktop.world_offset == world_offset_before_menu_drag
			and desktop.target_offset == target_offset_before_menu_drag,
			"open More menu prevents a drag from panning the World underlay")
	desktop.modal = modal_before_menu_drag
	_check(desktop._is_interactive(desktop._more_menu_item_rect(0).get_center()), "menu rows are interactive")
	_check(desktop._is_interactive(desktop._nav_rect(1).get_center()), "visible primary navigation stays interactive beside the menu")
	var menu_underlay_node: Vector2 = desktop._campaign_stage_center(3) + desktop.PAGE_CENTER_OFFSET
	var selected_before_menu_dismissal: int = desktop.campaign_selected_stage
	_check(not desktop._is_interactive(menu_underlay_node), "open menu gates the page beneath its popup")
	desktop._desktop_click(menu_underlay_node)
	_check(not desktop.more_menu_open and desktop.campaign_selected_stage == selected_before_menu_dismissal,
			"outside click closes the menu without activating the obscured page")
	desktop._desktop_click(desktop.MORE_MENU_BUTTON.get_center())
	desktop._desktop_click(desktop._more_menu_item_rect(0).get_center())
	_check(desktop.modal == "store" and not desktop.more_menu_open, "daily rewards route to the existing Shop")
	var tokens_before_daily: int = desktop.game.tokens
	var daily_button := Rect2(329, 530, 472, 56)
	desktop._desktop_click(daily_button.get_center() + desktop.PAGE_CENTER_OFFSET)
	_check(not desktop.game.can_claim_daily() and desktop.game.tokens > tokens_before_daily, "Shop daily reward remains claimable from its menu route")
	desktop._navigate("")
	desktop._desktop_click(desktop.MORE_MENU_BUTTON.get_center())
	desktop._desktop_click(desktop._more_menu_item_rect(1).get_center())
	_check(desktop.modal == "codex", "menu opens the Field Codex")
	var codex_all: Array = desktop._codex_visible_records()
	var saw_hero := false
	var saw_unit := false
	for record in codex_all:
		saw_hero = saw_hero or str(record["kind"]) == "hero"
		saw_unit = saw_unit or str(record["kind"]) == "unit"
	_check(saw_hero and saw_unit, "codex contains heroes and units")
	desktop._desktop_click(desktop.CODEX_KIND_RECTS[2].get_center() + desktop.PAGE_CENTER_OFFSET)
	_check(desktop.codex_kind == "units", "codex kind filter shows units")
	desktop._desktop_click(desktop.CODEX_STATUS_RECTS[1].get_center() + desktop.PAGE_CENTER_OFFSET)
	var discovered_units: Array = desktop._codex_visible_records()
	_check(not discovered_units.is_empty(), "codex can filter to owned units")
	for record in discovered_units:
		_check(bool(record["discovered"]), "discovered status filter only shows owned units")
	desktop._desktop_click(desktop.CODEX_STATUS_RECTS[2].get_center() + desktop.PAGE_CENTER_OFFSET)
	var undiscovered_units: Array = desktop._codex_visible_records()
	_check(not undiscovered_units.is_empty(), "codex can filter to undiscovered units")
	_check(str(undiscovered_units[0]["kind"]) == "unit" and not bool(undiscovered_units[0]["discovered"]), "codex status filter is respected")
	var wasteland_filter: Vector2 = desktop._codex_category_rect(1).get_center() + desktop.PAGE_CENTER_OFFSET
	_check(desktop._is_interactive(wasteland_filter), "biome index entries are interactive")
	desktop._desktop_click(wasteland_filter)
	_check(desktop.codex_category == "WASTELAND", "biome selection filters the Codex")
	var wasteland_records: Array = desktop._codex_visible_records()
	_check(not wasteland_records.is_empty(), "selected biome has matching unit records")
	for record in wasteland_records:
		_check(str(record["card"]["category"]) == "WASTELAND", "biome filter keeps records in the selected region")
	desktop._desktop_click(desktop.CODEX_CATEGORY_ALL_RECT.get_center() + desktop.PAGE_CENTER_OFFSET)
	_check(desktop.codex_category == "ALL" and desktop._codex_visible_records().size() == undiscovered_units.size(),
			"all-biomes control restores the full filtered ledger")
	_check(desktop._is_interactive(desktop.CODEX_PAGE_NEXT.get_center() + desktop.PAGE_CENTER_OFFSET),
			"Codex pagination exposes the next page")
	desktop._desktop_click(desktop.CODEX_PAGE_NEXT.get_center() + desktop.PAGE_CENTER_OFFSET)
	_check(desktop.codex_page == 1 and desktop.codex_selected_id == str(undiscovered_units[4]["id"]),
			"Codex next-page selects the next four records")
	_check(desktop._is_interactive(desktop.CODEX_PAGE_BACK.get_center() + desktop.PAGE_CENTER_OFFSET),
			"Codex pagination exposes the previous page")
	desktop._desktop_click(desktop.CODEX_PAGE_BACK.get_center() + desktop.PAGE_CENTER_OFFSET)
	_check(desktop.codex_page == 0, "Codex previous-page returns to the first records")
	var first_codex_unit := str(undiscovered_units[0]["id"])
	desktop._desktop_click(desktop._codex_card_rect(0).get_center() + desktop.PAGE_CENTER_OFFSET)
	_check(desktop.codex_selected_id == first_codex_unit, "codex card selection opens its field notes")
	var codex_summon_button: Vector2 = desktop.CODEX_SUMMON_BUTTON.get_center() + desktop.PAGE_CENTER_OFFSET
	_check(desktop._is_interactive(codex_summon_button), "sealed codex unit offers a Summon route")
	desktop._desktop_click(codex_summon_button)
	_check(desktop.modal == "summon", "codex summon call-to-action reuses the existing rite")
	desktop._navigate("")
	desktop._desktop_click(desktop.MORE_MENU_BUTTON.get_center())
	desktop._desktop_click(desktop._more_menu_item_rect(2).get_center())
	_check(desktop.modal == "inventory", "menu routes to existing Artifacts inventory")
	var utility_group: Rect2 = desktop._nav_utility_group_rect()
	_check(utility_group.encloses(desktop.MORE_MENU_BUTTON)
			and utility_group.encloses(desktop.AUDIO_SETTINGS_BUTTON)
			and not desktop.MORE_MENU_BUTTON.intersects(desktop.AUDIO_SETTINGS_BUTTON),
			"reference-style utility dock preserves separate menu and audio hit regions")
	var menu_escape_hint: Rect2 = desktop._escape_hint_rect(
		desktop.MORE_MENU_PANEL, desktop.MORE_MENU_CLOSE_RECT
	)
	var audio_escape_hint: Rect2 = desktop._escape_hint_rect(
		desktop.AUDIO_SETTINGS_PANEL, desktop.AUDIO_CLOSE_BUTTON
	)
	var card_escape_panel: Rect2 = desktop._ci_window()
	var card_escape_close: Rect2 = desktop._ci_close()
	var card_escape_hint: Rect2 = desktop._escape_hint_rect(card_escape_panel, card_escape_close)
	var skill_escape_panel: Rect2 = desktop._ci_skill_popup()
	var skill_escape_close: Rect2 = desktop._ci_pop_close(skill_escape_panel)
	var skill_escape_hint: Rect2 = desktop._escape_hint_rect(skill_escape_panel, skill_escape_close)
	var relic_escape_panel: Rect2 = desktop._ci_art_popup()
	var relic_escape_close: Rect2 = desktop._ci_pop_close(relic_escape_panel)
	var relic_escape_hint: Rect2 = desktop._escape_hint_rect(relic_escape_panel, relic_escape_close)
	var sparring_escape_panel: Rect2 = desktop._sp_info_box()
	var sparring_escape_close: Rect2 = desktop._sp_info_close()
	var sparring_escape_hint: Rect2 = desktop._escape_hint_rect(sparring_escape_panel, sparring_escape_close)
	var pool_escape_hint: Rect2 = desktop._escape_hint_rect(
		desktop.SUMMON_POOL_WINDOW, desktop.SUMMON_POOL_CLOSE_RECT
	)
	_check(desktop.MORE_MENU_PANEL.encloses(menu_escape_hint)
			and not menu_escape_hint.intersects(desktop.MORE_MENU_CLOSE_RECT)
			and desktop.AUDIO_SETTINGS_PANEL.encloses(audio_escape_hint)
			and not audio_escape_hint.intersects(desktop.AUDIO_CLOSE_BUTTON)
			and card_escape_panel.encloses(card_escape_hint)
			and not card_escape_hint.intersects(card_escape_close)
			and skill_escape_panel.encloses(skill_escape_hint)
			and not skill_escape_hint.intersects(skill_escape_close)
			and relic_escape_panel.encloses(relic_escape_hint)
			and not relic_escape_hint.intersects(relic_escape_close)
			and sparring_escape_panel.encloses(sparring_escape_hint)
			and not sparring_escape_hint.intersects(sparring_escape_close)
			and desktop.SUMMON_POOL_WINDOW.encloses(pool_escape_hint)
			and not pool_escape_hint.intersects(desktop.SUMMON_POOL_CLOSE_RECT),
			"shared Escape keycaps fit modal title bars without covering their close targets")
	var menu_keyboard_hint := Rect2(
		desktop.MORE_MENU_PANEL.position.x + 20.0,
		desktop.MORE_MENU_PANEL.end.y - 32.0,
		desktop.MORE_MENU_PANEL.size.x - 40.0,
		18.0
	)
	_check(desktop.MORE_MENU_PANEL.encloses(menu_keyboard_hint)
			and not menu_keyboard_hint.intersects(desktop._more_menu_item_rect(3)),
			"More keyboard instructions fit its footer below the final action row")
	var audio_keyboard_hint := Rect2(
		desktop.AUDIO_SETTINGS_PANEL.position.x + 20.0,
		desktop.AUDIO_SETTINGS_PANEL.end.y - 26.0,
		desktop.AUDIO_SETTINGS_PANEL.size.x - 40.0,
		14.0
	)
	var audio_focus_rects_fit := true
	var audio_hit_rects_fit := true
	var audio_hit_rects: Array[Rect2] = []
	for audio_focus_index in range(desktop.AUDIO_FOCUS_COUNT):
		var audio_focus_rect: Rect2 = desktop._audio_focus_rect(audio_focus_index)
		var audio_hit_rect: Rect2 = desktop._audio_focus_hit_rect(audio_focus_index)
		audio_focus_rects_fit = audio_focus_rects_fit \
				and desktop.AUDIO_SETTINGS_PANEL.encloses(audio_focus_rect)
		audio_hit_rects_fit = audio_hit_rects_fit \
				and audio_focus_rect.encloses(audio_hit_rect) \
				and desktop.AUDIO_SETTINGS_PANEL.encloses(audio_hit_rect)
		for previous_hit_rect in audio_hit_rects:
			audio_hit_rects_fit = audio_hit_rects_fit and not previous_hit_rect.intersects(audio_hit_rect)
		audio_hit_rects.append(audio_hit_rect)
	var audio_close_separate := true
	for audio_hit_index in range(audio_hit_rects.size() - 1):
		audio_close_separate = audio_close_separate \
				and not audio_hit_rects[audio_hit_index].intersects(desktop.AUDIO_CLOSE_BUTTON)
	_check(desktop.AUDIO_SETTINGS_PANEL.encloses(audio_keyboard_hint)
			and not audio_keyboard_hint.intersects(desktop.AUDIO_TEST_BUTTON)
			and not audio_keyboard_hint.intersects(desktop.AUDIO_DONE_BUTTON)
			and audio_focus_rects_fit and audio_hit_rects_fit and audio_close_separate
			and desktop.AUDIO_SETTINGS_PANEL.encloses(desktop.AUDIO_CLOSE_BUTTON),
			"Audio guidance, focus frames, and six disjoint pointer targets fit inside its panel")
	_check(is_equal_approx(desktop._audio_volume_step(0.5, 1), 0.55)
			and desktop._audio_volume_step(0.98, 1) == 1.0
			and desktop._audio_volume_step(0.02, -1) == 0.0,
			"keyboard volume steps are small and clamp to the supported range")
	var audio_manager = root.get_node("AudioManager")
	var saved_music_volume: float = float(audio_manager.music_volume)
	var saved_sfx_volume: float = float(audio_manager.sfx_volume)
	var music_slider_point := Vector2(
		desktop.AUDIO_MUSIC_TRACK.position.x + desktop.AUDIO_MUSIC_TRACK.size.x * 0.75,
		desktop.AUDIO_MUSIC_TRACK.get_center().y
	)
	desktop._audio_set_volume_at_pointer(desktop.AUDIO_FOCUS_MUSIC, music_slider_point, false)
	var pointer_volume_maps: bool = is_equal_approx(float(audio_manager.music_volume), 0.75)
	desktop.audio_focus_index = desktop.AUDIO_FOCUS_SFX
	desktop._audio_adjust_focused_volume(1, false)
	var keyboard_volume_steps: bool = is_equal_approx(
		float(audio_manager.sfx_volume),
		desktop._audio_volume_step(saved_sfx_volume, 1)
	)
	audio_manager.set_music_volume(saved_music_volume, false)
	audio_manager.set_sfx_volume(saved_sfx_volume, false)
	_check(pointer_volume_maps and keyboard_volume_steps,
			"pointer slider mapping and keyboard volume adjustment update preferences without committing test values")
	var results_keyboard_hint_fit: bool = Rect2(540, 96, 1100, 800).encloses(desktop.RESULTS_KEYBOARD_HINT_RECT) \
			and not desktop.RESULTS_KEYBOARD_HINT_RECT.intersects(desktop.RESULTS_CONTINUE_RECT)
	var retreat_panel := Rect2(605, 335, 710, 340)
	var retreat_keyboard_hint := Rect2(650, 635, 620, 18)
	_check(results_keyboard_hint_fit
			and retreat_panel.encloses(desktop.RETREAT_STAY_BUTTON)
			and retreat_panel.encloses(desktop.RETREAT_LEAVE_BUTTON)
			and retreat_panel.encloses(retreat_keyboard_hint)
			and not desktop.RETREAT_STAY_BUTTON.intersects(desktop.RETREAT_LEAVE_BUTTON)
			and not retreat_keyboard_hint.intersects(desktop.RETREAT_STAY_BUTTON)
			and not retreat_keyboard_hint.intersects(desktop.RETREAT_LEAVE_BUTTON)
			and desktop.retreat_focus_index == desktop.RETREAT_FOCUS_STAY
			and desktop._retreat_focus_rect() == desktop.RETREAT_STAY_BUTTON,
			"Results and retreat keyboard cues fit their panels and separate safe/danger actions")
	var sparring_info_panel: Rect2 = desktop._sp_info_box()
	var sparring_info_hint := Rect2(
		sparring_info_panel.position.x + 40.0,
		sparring_info_panel.end.y - 28.0,
		sparring_info_panel.size.x - 80.0,
		18.0
	)
	_check(sparring_info_panel.encloses(desktop._sp_info_action())
			and sparring_info_panel.encloses(desktop._sp_info_closebtn())
			and sparring_info_panel.encloses(sparring_info_hint)
			and not desktop._sp_info_action().intersects(desktop._sp_info_closebtn())
			and not sparring_info_hint.intersects(desktop._sp_info_action())
			and not sparring_info_hint.intersects(desktop._sp_info_closebtn())
			and desktop._sparring_info_focus_rect() == desktop._sp_info_closebtn(),
			"sparring detail focus outline and keyboard hint fit without merging its two actions")
	var modal_before_global_overlays: String = desktop.modal
	desktop.modal = "battle"
	desktop.battle_guide_open = true
	var nav_under_guide: Vector2 = desktop._nav_rect(1).get_center()
	_check(not desktop._is_interactive(nav_under_guide),
			"battle guide owns pointer focus above the persistent footer")
	desktop._desktop_click(nav_under_guide)
	_check(desktop.modal == "battle" and desktop.battle_guide_open,
			"footer navigation cannot change pages beneath the battle guide")
	desktop.battle_guide_open = false
	desktop.results_open = true
	_check(not desktop._is_interactive(nav_under_guide)
			and desktop._is_interactive(desktop.RESULTS_CONTINUE_RECT.get_center()),
			"battle results expose only their explicit continue action")
	desktop._desktop_click(nav_under_guide)
	_check(desktop.modal == "battle" and desktop.results_open,
			"footer navigation cannot leave the results overlay")
	var results_escape := InputEventKey.new()
	results_escape.keycode = KEY_ESCAPE
	results_escape.pressed = true
	desktop._unhandled_key_input(results_escape)
	_check(desktop.results_open, "Escape keeps results available until the explicit return action")
	var saved_result_state := {
		"result": desktop.battle.result,
		"pending_reward": desktop.battle_reward_pending,
		"dungeon": desktop.battle_dungeon_id,
		"arena_tier": desktop.battle_arena_tier,
	}
	var saved_pending_route: String = desktop.pending_route
	desktop.battle.result = "victory"
	desktop.battle_reward_pending = false
	desktop.battle_dungeon_id = ""
	desktop.battle_arena_tier = -1
	desktop.results_keyboard_focus = true
	var results_enter := InputEventKey.new()
	results_enter.keycode = KEY_ENTER
	results_enter.pressed = true
	desktop._unhandled_key_input(results_enter)
	_check(not desktop.results_open and desktop.modal == "campaign"
			and desktop.battle.result == "victory",
			"Enter activates Results Return without discarding the battle result")
	desktop.modal = "battle"
	desktop.battle.result = str(saved_result_state["result"])
	desktop.battle_reward_pending = bool(saved_result_state["pending_reward"])
	desktop.battle_dungeon_id = str(saved_result_state["dungeon"])
	desktop.battle_arena_tier = int(saved_result_state["arena_tier"])
	desktop.results_open = false
	desktop.confirm_retreat = true
	desktop.pending_route = "deck"
	desktop.retreat_keyboard_focus = true
	desktop.retreat_focus_index = desktop.RETREAT_FOCUS_STAY
	var retreat_tab := InputEventKey.new()
	retreat_tab.keycode = KEY_TAB
	retreat_tab.pressed = true
	desktop._unhandled_key_input(retreat_tab)
	_check(desktop.confirm_retreat and desktop.retreat_keyboard_focus
			and desktop.retreat_focus_index == desktop.RETREAT_FOCUS_LEAVE,
			"retreat focus advances to the explicitly dangerous Leave action")
	var retreat_enter := InputEventKey.new()
	retreat_enter.keycode = KEY_ENTER
	retreat_enter.pressed = true
	desktop._unhandled_key_input(retreat_enter)
	_check(not desktop.confirm_retreat and desktop.modal == "deck",
			"Enter activates the focused Leave action after explicit confirmation")
	desktop.modal = "battle"
	desktop.pending_route = saved_pending_route
	desktop.confirm_retreat = true
	_check(not desktop._is_interactive(desktop.AUDIO_SETTINGS_BUTTON.get_center())
			and not desktop._is_interactive(nav_under_guide),
			"retreat confirmation blocks footer navigation and audio hit targets")
	desktop._desktop_click(nav_under_guide)
	_check(desktop.modal == "battle" and desktop.confirm_retreat,
			"footer navigation cannot bypass retreat confirmation")
	desktop._desktop_click(desktop.AUDIO_SETTINGS_BUTTON.get_center())
	_check(not desktop.audio_settings_open and desktop.confirm_retreat,
			"footer click cannot open Audio Settings beneath retreat confirmation")
	desktop.confirm_retreat = false
	desktop.modal = modal_before_global_overlays
	desktop._desktop_click(desktop.AUDIO_SETTINGS_BUTTON.get_center())
	_check(desktop.audio_settings_open, "audio settings remain accessible beside the menu")
	var audio_actions_interactive: bool = desktop._is_interactive(desktop.AUDIO_CLOSE_BUTTON.get_center()) \
			and desktop._is_interactive(desktop.AUDIO_MUTE_BUTTON.get_center()) \
			and desktop._is_interactive(desktop.AUDIO_MUSIC_HIT.get_center()) \
			and desktop._is_interactive(desktop.AUDIO_SFX_HIT.get_center()) \
			and desktop._is_interactive(desktop.AUDIO_TEST_BUTTON.get_center()) \
			and desktop._is_interactive(desktop.AUDIO_DONE_BUTTON.get_center())
	var audio_panel_blank := Vector2(desktop.AUDIO_SETTINGS_PANEL.position.x + 8.0,
			desktop.AUDIO_SETTINGS_PANEL.position.y + 100.0)
	_check(audio_actions_interactive and not desktop._is_interactive(audio_panel_blank)
			and not desktop._is_interactive(desktop.AUDIO_SETTINGS_BUTTON.get_center()),
			"Audio modal exposes its six real controls while blocking blank-panel and footer hit areas")
	var audio_drag_world_before: float = desktop.world_offset
	var audio_drag_target_before: float = desktop.target_offset
	var audio_underlay_drag_start: Vector2 = desktop.WORLD_VIEW.get_center()
	desktop._desktop_down(audio_underlay_drag_start)
	desktop._desktop_move(audio_underlay_drag_start + Vector2(140.0, 0.0))
	desktop._desktop_up(audio_underlay_drag_start + Vector2(140.0, 0.0))
	_check(desktop.audio_settings_open and desktop.world_offset == audio_drag_world_before
			and desktop.target_offset == audio_drag_target_before,
			"Audio veil prevents World-map drag-through without closing or changing pages")
	var audio_underlay_modal: String = desktop.modal
	desktop._desktop_click(desktop._nav_rect(1).get_center())
	_check(not desktop.audio_settings_open and desktop.modal == audio_underlay_modal,
			"outside click dismisses Audio Settings without activating footer navigation")
	desktop._desktop_click(desktop.AUDIO_SETTINGS_BUTTON.get_center())
	desktop._desktop_click(desktop.AUDIO_CLOSE_BUTTON.get_center())
	_check(not desktop.audio_settings_open, "audio settings close cleanly")
	var audio_page_before_shortcut: String = desktop.modal
	desktop._desktop_click(desktop.AUDIO_SETTINGS_BUTTON.get_center())
	var audio_hotkey := InputEventKey.new()
	audio_hotkey.keycode = KEY_2
	audio_hotkey.pressed = true
	desktop._unhandled_key_input(audio_hotkey)
	_check(desktop.audio_settings_open and desktop.modal == audio_page_before_shortcut,
			"open Audio Settings consumes page shortcuts without navigating underneath")
	var audio_tab := InputEventKey.new()
	audio_tab.keycode = KEY_TAB
	audio_tab.pressed = true
	desktop._unhandled_key_input(audio_tab)
	_check(desktop.audio_keyboard_focus and desktop.audio_focus_index == desktop.AUDIO_FOCUS_MUTE,
			"Audio keyboard focus appears on the first control when tabbing into the panel")
	var audio_focus_up := InputEventKey.new()
	audio_focus_up.keycode = KEY_UP
	audio_focus_up.pressed = true
	desktop._unhandled_key_input(audio_focus_up)
	_check(desktop.audio_focus_index == desktop.AUDIO_FOCUS_CLOSE,
			"Audio keyboard focus wraps upward to the close action")
	var audio_enter := InputEventKey.new()
	audio_enter.keycode = KEY_ENTER
	audio_enter.pressed = true
	desktop._unhandled_key_input(audio_enter)
	_check(not desktop.audio_settings_open and desktop.modal == audio_page_before_shortcut,
			"Enter activates the focused Audio Done action")
	desktop._desktop_click(desktop.AUDIO_SETTINGS_BUTTON.get_center())
	var audio_escape := InputEventKey.new()
	audio_escape.keycode = KEY_ESCAPE
	audio_escape.pressed = true
	desktop._unhandled_key_input(audio_escape)
	_check(not desktop.audio_settings_open and not desktop.audio_keyboard_focus
			and desktop.modal == audio_page_before_shortcut,
			"Escape closes Audio Settings and clears focus without changing the page")
	desktop._desktop_click(desktop.MORE_MENU_BUTTON.get_center())
	desktop._desktop_click(desktop._more_menu_item_rect(3).get_center())
	_check(desktop.game.reduced_motion and not desktop.more_menu_open, "Motion settings remain available inside the menu")
	desktop._navigate("deck")
	_check(desktop.modal == "deck" and not desktop.transition_active, "reduced motion changes screen immediately")
	var wayfarer_record: Dictionary = desktop._codex_record(GAME.HERO, "hero")
	_check(str(wayfarer_record.get("id", "")) == "wayfarer" and bool(wayfarer_record.get("discovered", false)),
			"the active Wayfarer hero has a discovered Codex record")
	_check(desktop.game.rarity_stars("rare") == "★★★☆☆", "rarity star baselines are visible across the card roster")
	desktop.game.coins = 400
	desktop._open_card_info("warden")
	desktop.card_info_skill = true
	var card_info_escape := InputEventKey.new()
	card_info_escape.keycode = KEY_ESCAPE
	card_info_escape.pressed = true
	desktop._unhandled_key_input(card_info_escape)
	_check(desktop.card_info_open and not desktop.card_info_skill,
			"Escape closes the topmost card skill popup before the base card window")
	desktop.card_info_artifact = str(desktop._ci_owned_relics()[0])
	desktop._unhandled_key_input(card_info_escape)
	_check(desktop.card_info_open and desktop.card_info_artifact == "",
			"Escape closes the topmost relic popup before the base card window")
	desktop._unhandled_key_input(card_info_escape)
	_check(not desktop.card_info_open,
			"a subsequent Escape closes the card window after its nested popups")
	desktop._open_card_info("warden")
	var nav_under_card_info: Vector2 = desktop._nav_rect(1).get_center()
	_check(not desktop._is_interactive(nav_under_card_info),
			"card-detail modal removes the footer from pointer focus")
	desktop._desktop_click(nav_under_card_info)
	_check(not desktop.card_info_open and desktop.modal == "deck",
			"outside card-detail click closes the modal without activating footer navigation")
	desktop._open_card_info("warden")
	_check(desktop.card_info_open and desktop._is_interactive(desktop._ci_slot(0).get_center()),
			"card detail opens with a clickable relic collection")
	var ci_window_rect: Rect2 = desktop._ci_window()
	var ci_equipment_panel: Rect2 = desktop._ci_equipment_panel()
	var ci_progression_panel: Rect2 = desktop._ci_progression_panel()
	var ci_column_geometry_ok := ci_window_rect.encloses(ci_equipment_panel) \
			and ci_window_rect.encloses(ci_progression_panel) \
			and not ci_equipment_panel.intersects(ci_progression_panel) \
			and ci_equipment_panel.encloses(desktop._ci_relic_page_back()) \
			and ci_equipment_panel.encloses(desktop._ci_relic_page_next()) \
			and ci_progression_panel.encloses(desktop._ci_skill_box()) \
			and ci_progression_panel.encloses(desktop._ci_rank_upgrade()) \
			and ci_progression_panel.encloses(desktop._ci_skill_upgrade())
	for ci_slot_index in range(desktop.game.MAX_ARTIFACTS_PER_CARD):
		var ci_slot_rect: Rect2 = desktop._ci_slot(ci_slot_index)
		ci_column_geometry_ok = ci_column_geometry_ok and ci_equipment_panel.encloses(ci_slot_rect)
		for previous_ci_slot in range(ci_slot_index):
			ci_column_geometry_ok = ci_column_geometry_ok \
					and not ci_slot_rect.intersects(desktop._ci_slot(previous_ci_slot))
	_check(ci_column_geometry_ok,
			"Card Info equipment, skill, and progression columns contain all non-overlapping actions")
	var card_info_blank: Vector2 = desktop._ci_window().position + Vector2(18.0, 180.0)
	_check(desktop._is_interactive(desktop._ci_close().get_center())
			and desktop._is_interactive(desktop._ci_skill_box().get_center())
			and desktop._is_interactive(desktop._ci_lineup_earlier().get_center())
			and not desktop._is_interactive(card_info_blank),
			"card detail hit-testing exposes visible controls but not empty window space")
	_check(desktop._is_interactive(desktop._ci_rank_upgrade().get_center())
			and desktop._is_interactive(desktop._ci_skill_upgrade().get_center()),
			"owned cards expose separate rank and skill progression controls")
	var card_focus_targets: Array[Rect2] = desktop._card_info_focus_targets()
	var skill_box_focus_index := card_focus_targets.find(desktop._ci_skill_box())
	_send_key(desktop, KEY_TAB)
	for _card_focus_step in range(maxi(0, skill_box_focus_index)):
		_send_key(desktop, KEY_TAB)
	_check(skill_box_focus_index >= 0 and desktop.card_info_keyboard_focus
			and desktop.card_info_focus_index == skill_box_focus_index
			and desktop._card_info_focus_rect() == desktop._ci_skill_box(),
			"card detail Tab traversal visibly reaches skill information")
	_send_key(desktop, KEY_ENTER)
	_check(desktop.card_info_skill and desktop.card_info_keyboard_focus
			and desktop.card_info_focus_return_valid
			and desktop._card_info_focus_rect() == desktop._ci_pop_close(desktop._ci_skill_popup()),
			"Enter opens nested skill detail with a visible Close target")
	_send_key(desktop, KEY_ESCAPE)
	_check(not desktop.card_info_skill and desktop.card_info_keyboard_focus
			and desktop.card_info_focus_index == skill_box_focus_index,
			"Escape returns keyboard focus from skill detail to its parent control")
	desktop._desktop_click(desktop._ci_skill_box().get_center())
	_send_key(desktop, KEY_TAB)
	_send_key(desktop, KEY_ESCAPE)
	_check(not desktop.card_info_skill and desktop.card_info_keyboard_focus
			and desktop.card_info_focus_index == skill_box_focus_index,
			"keyboard focus returns to a skill control opened first by pointer")
	card_focus_targets = desktop._card_info_focus_targets()
	var first_relic_focus_index := -1
	for focus_index in range(card_focus_targets.size()):
		if card_focus_targets[focus_index] == desktop._ci_slot(0):
			first_relic_focus_index = focus_index
			break
	var focus_steps_to_relic := posmod(first_relic_focus_index - desktop.card_info_focus_index,
			maxi(1, card_focus_targets.size()))
	for _relic_focus_step in range(focus_steps_to_relic):
		_send_key(desktop, KEY_TAB)
	_send_key(desktop, KEY_ENTER)
	_check(first_relic_focus_index >= 0 and desktop.card_info_artifact != ""
			and desktop.card_info_focus_return_valid,
			"Enter opens a focused relic and retains its parent focus location")
	_send_key(desktop, KEY_ESCAPE)
	_check(desktop.card_info_artifact == "" and desktop.card_info_keyboard_focus
			and desktop.card_info_focus_index == first_relic_focus_index,
			"Escape returns keyboard focus from relic detail to its selected slot")
	var strength_before_rank: int = desktop.game.modified_card(desktop.game.unit_by_id("warden"))["strength"]
	desktop._desktop_click(desktop._ci_rank_upgrade().get_center())
	_check(desktop.game.card_rank("warden") == 2 and desktop.game.coins == 300
			and desktop.game.modified_card(desktop.game.unit_by_id("warden"))["strength"] == strength_before_rank + 1,
			"card rank purchase saves and adds its explicit strength bonus")
	desktop._desktop_click(desktop._ci_skill_upgrade().get_center())
	_check(desktop.game.card_skill_level("warden") == 1 and desktop.game.coins == 100,
			"card skill purchase is separate from rank and spends its own cost")
	var owned_relics: Array = desktop._ci_owned_relics()
	_check(owned_relics.size() >= 1, "starter relics are listed in card detail")
	var relic_id := str(owned_relics[0])
	desktop._desktop_click(desktop._ci_slot(0).get_center())
	_check(desktop.card_info_artifact == relic_id, "selecting an owned relic opens its detail")
	_check(desktop._is_interactive(desktop._ci_pop_close(desktop._ci_art_popup()).get_center())
			and desktop._is_interactive(desktop._ci_art_upgrade().get_center())
			and desktop._is_interactive(desktop._ci_art_equip().get_center())
			and not desktop._is_interactive(Vector2(700, 500)),
			"topmost relic detail exposes its real actions and blocks empty popup space")
	desktop._desktop_click(desktop._ci_art_equip().get_center())
	_check(str(desktop.game.equipment.get(relic_id, "")) == "warden", "relic detail equips to the inspected card")
	desktop._desktop_click(desktop._ci_pop_close(desktop._ci_art_popup()).get_center())
	_check(desktop.card_info_artifact == "", "relic detail returns to the card equipment grid")
	for artifact in GAME.ARTIFACTS:
		var extra_relic := str(artifact.get("id", ""))
		if not desktop.game.artifacts_owned.has(extra_relic):
			desktop.game.artifacts_owned.append(extra_relic)
		if desktop.game.artifacts_owned.size() >= 8:
			break
	desktop._desktop_click(desktop._ci_relic_page_next().get_center())
	_check(desktop.card_info_artifact_page == 1, "card detail paginates a larger relic collection")
	var next_page_relics: Array = desktop._ci_owned_relics()
	desktop._desktop_click(desktop._ci_slot(0).get_center())
	_check(desktop.card_info_artifact == str(next_page_relics[6]), "later relic pages open their selected item")
	desktop._desktop_click(desktop._ci_pop_close(desktop._ci_art_popup()).get_center())
	desktop._desktop_click(desktop._ci_skill_box().get_center())
	_check(desktop.card_info_skill, "card skill detail opens from the card panel")
	_check(desktop._is_interactive(desktop._ci_pop_close(desktop._ci_skill_popup()).get_center())
			and not desktop._is_interactive(Vector2(700, 500)),
			"topmost skill detail exposes Close but not empty popup space")
	desktop._desktop_click(desktop._ci_pop_close(desktop._ci_skill_popup()).get_center())
	_check(not desktop.card_info_skill, "skill detail returns to the card panel")
	desktop._desktop_click(desktop._ci_close().get_center())
	_check(not desktop.card_info_open, "card detail closes cleanly")
	var reloaded = GAME.new()
	reloaded.save_path = "user://deck_of_doom_desktop_test.json"
	reloaded.load_save()
	_check(reloaded.reduced_motion, "motion preference persists")
	_check(reloaded.opening_seen, "skipped or begun opening persists")
	_check(reloaded.card_rank("warden") == 2 and reloaded.card_skill_level("warden") == 1,
			"separate per-card progression persists across reload")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(reloaded.save_path))
	desktop.queue_free()
	await process_frame
	if failures == 0:
		print("Desktop smoke tests passed")
	quit(1 if failures > 0 else 0)

func _test_market_workstream(desktop) -> void:
	var saved_game = desktop.game
	var saved_fx_game = desktop.fx.game
	var saved_modal: String = desktop.modal
	var saved_shop_tab: String = desktop.shop_tab
	var saved_shop_page: int = desktop.shop_page
	var saved_notice: String = desktop.notice
	var saved_coins: int = desktop.game.coins
	var saved_tokens: int = desktop.game.tokens
	var saved_artifacts: Array = desktop.game.artifacts_owned.duplicate()
	var saved_daily_claimed: String = desktop.game.daily_claimed
	var saved_weekly_claimed: String = desktop.game.weekly_claimed
	var saved_rng_state: int = desktop.game.rng.state
	var saved_reduced_motion: bool = desktop.game.reduced_motion
	var saved_save_blocked: bool = desktop.game.save_blocked
	var saved_transitions_enabled: bool = desktop.transitions_enabled
	var saved_transition_active: bool = desktop.transition_active
	var saved_transition_destination: String = desktop.transition_destination
	var saved_transition_elapsed: float = desktop.transition_elapsed
	var saved_transition_switched: bool = desktop.transition_switched
	var saved_shop_fx_index: int = desktop.shop_fx_index
	var saved_shop_fx_t: float = desktop.shop_fx_t
	var market_canvas := Rect2(0, 0, 1920, 1080)

	desktop.transitions_enabled = false
	desktop.transition_active = false
	desktop.game.reduced_motion = false
	desktop.game.save_blocked = false
	desktop.game.daily_claimed = ""
	desktop.game.weekly_claimed = ""
	desktop.game.artifacts_owned = saved_artifacts.duplicate()
	desktop.modal = "shop"
	desktop.shop_tab = "relics"
	desktop.shop_page = 0

	# Rarity grouping, three-offer paging, and shared visual/hit rectangles.
	var market_sale: Array = desktop._shop_sale_items()
	var market_page_count: int = ceili(float(market_sale.size()) / float(desktop.MARKET_PAGE_SIZE))
	var market_ordered := not market_sale.is_empty()
	var previous_rarity_rank := -1
	var previous_market_name := ""
	for item_value in market_sale:
		var item: Dictionary = item_value
		var rarity_rank: int = desktop.GAME_STATE.RARITY_ORDER.find(str(item.get("rarity", "common")))
		var market_name := str(item.get("name", ""))
		market_ordered = market_ordered and rarity_rank >= previous_rarity_rank \
				and (rarity_rank != previous_rarity_rank or market_name >= previous_market_name) \
				and int(item.get("price", 0)) > 0
		previous_rarity_rank = rarity_rank
		previous_market_name = market_name
	_check(market_ordered,
			"sale reference order is stable by ascending rarity then name and contains only priced relics")
	_check(market_page_count > 1, "market relics expose multiple three-offer pages")
	var visited_market_ids: Array[String] = []
	var market_geometry_ok: bool = market_canvas.encloses(desktop.MARKET_CONTENT_PANEL) \
			and market_canvas.encloses(desktop.MARKET_CATEGORY_PANEL) \
			and market_canvas.encloses(desktop.MARKET_CATALOG_PANEL) \
			and market_canvas.encloses(desktop.MARKET_DETAIL_PANEL) \
			and desktop.MARKET_DETAIL_PANEL.encloses(desktop._market_detail_buy_rect())
	for market_page_index in range(market_page_count):
		desktop.shop_page = market_page_index
		var page_items: Array = desktop._shop_page_items()
		var expected_page_size: int = mini(desktop.MARKET_PAGE_SIZE, market_sale.size() - market_page_index * desktop.MARKET_PAGE_SIZE)
		market_geometry_ok = market_geometry_ok and page_items.size() == expected_page_size
		for slot_index in range(page_items.size()):
			var slot: Rect2 = desktop._market_slot_rect(slot_index)
			market_geometry_ok = market_geometry_ok and desktop.MARKET_CATALOG_PANEL.encloses(slot)
			visited_market_ids.append(str(page_items[slot_index].get("id", "")))
	var unique_market_ids := {}
	for relic_id in visited_market_ids:
		unique_market_ids[relic_id] = true
	var all_market_ids_present := unique_market_ids.size() == market_sale.size()
	for item_value in market_sale:
		all_market_ids_present = all_market_ids_present and unique_market_ids.has(str(item_value.get("id", "")))
	_check(market_geometry_ok and all_market_ids_present,
			"market pages reach every relic once and fit the list, detail panel, and purchase target")
	_check(desktop.MARKET_RELIC_NOTICE_RECT.end.y < 958.0
			and desktop.MARKET_TOKEN_NOTICE_RECT.end.y < 958.0,
			"Market success and failure copy stays above the persistent navigation rail")

	var tab_one_screen: Vector2 = desktop._shop_tab_rect(1).get_center() + desktop.PAGE_CENTER_OFFSET
	var tab_zero_screen: Vector2 = desktop._shop_tab_rect(0).get_center() + desktop.PAGE_CENTER_OFFSET
	var tab_gap_screen: Vector2 = Vector2(483, 318) + desktop.PAGE_CENTER_OFFSET
	_check(desktop._is_interactive(tab_zero_screen) and desktop._is_interactive(tab_one_screen)
			and not desktop._is_interactive(tab_gap_screen),
			"Relics and Tokens tab hitboxes match the visible faces without filling the gap")
	desktop._desktop_shop_click(desktop._shop_tab_rect(1).get_center())
	_check(desktop.shop_tab == "tokens", "Market Tokens tab switches from the tab face")
	desktop.shop_tab = "relics"
	desktop.shop_page = 0
	var first_market_item: Dictionary = desktop._shop_page_items()[0]
	var first_market_id: String = str(first_market_item.get("id", ""))
	var first_market_price: int = int(first_market_item.get("price", 0))
	desktop.shop_selected_relic_id = first_market_id
	var first_market_button_screen: Vector2 = desktop._market_detail_buy_rect().get_center() + desktop.PAGE_CENTER_OFFSET
	var first_market_card_screen: Vector2 = desktop._market_slot_rect(0).get_center() + desktop.PAGE_CENTER_OFFSET
	var detail_copy_screen: Vector2 = Vector2(desktop.MARKET_DETAIL_PANEL.position.x + 12.0,
			desktop.MARKET_DETAIL_PANEL.position.y + 110.0) + desktop.PAGE_CENTER_OFFSET
	_check(desktop._coin_shortfall_label(1) == "NEED 1 MORE COIN"
			and desktop._coin_shortfall_label(2) == "NEED 2 MORE COINS",
			"coin shortfall feedback keeps singular and plural copy grammatically correct")
	var market_targets_valid: bool = desktop._is_interactive(first_market_button_screen) \
			and desktop._is_interactive(first_market_card_screen) \
			and not desktop._is_interactive(detail_copy_screen)
	_check(market_targets_valid, "offer rows select relics while only the detail CTA purchases")
	var insufficient_relic_state: String = desktop._market_offer_state(first_market_item)
	_check(insufficient_relic_state == "need_coins"
			and desktop._market_offer_label(insufficient_relic_state) == "NEED COINS"
			and desktop._market_detail_offer_label(first_market_item, insufficient_relic_state)
				== desktop._coin_shortfall_label(first_market_price - desktop.game.coins),
			"insufficient relic funds display the exact shortfall instead of a purchase CTA")
	desktop.game.coins = first_market_price
	var affordable_relic_state: String = desktop._market_offer_state(first_market_item)
	_check(affordable_relic_state == "buy"
			and desktop._market_offer_label(affordable_relic_state) == "BUY",
			"relic offer becomes purchasable at its exact listed price")
	desktop.game.artifacts_owned.append(first_market_id)
	var owned_relic_state: String = desktop._market_offer_state(first_market_item)
	_check(owned_relic_state == "owned" and desktop._market_offer_label(owned_relic_state) == "OWNED"
			and desktop._market_detail_offer_label(first_market_item, owned_relic_state) == "IN COLLECTION",
			"relic offer and detail CTA switch to their owned states after collection")
	desktop.game.artifacts_owned = saved_artifacts.duplicate()
	var token_pack: Dictionary = desktop.GAME_STATE.TOKEN_PACKS[0]
	desktop.game.coins = maxi(0, int(token_pack["price"]) - 1)
	var insufficient_pack_state: String = desktop._market_pack_state(token_pack)
	_check(insufficient_pack_state == "need_coins"
			and desktop._market_pack_label(token_pack, insufficient_pack_state) == "NEED 1 MORE COIN",
			"insufficient token-pack funds expose the exact missing coin amount before activation")
	desktop.game.coins = int(token_pack["price"])
	var affordable_pack_state: String = desktop._market_pack_state(token_pack)
	_check(affordable_pack_state == "buy"
			and desktop._market_pack_label(token_pack, affordable_pack_state) == "BUY TOKENS",
			"token pack becomes purchasable at its listed price")
	desktop.game.save_blocked = true
	var blocked_relic_state: String = desktop._market_offer_state(first_market_item)
	var blocked_pack_state: String = desktop._market_pack_state(token_pack)
	_check(blocked_relic_state == "saving_disabled"
			and desktop._market_offer_label(blocked_relic_state) == "SAVING DISABLED"
			and desktop._market_detail_offer_label(first_market_item, blocked_relic_state) == "SAVING DISABLED"
			and blocked_pack_state == "saving_disabled"
			and desktop._market_pack_label(token_pack, blocked_pack_state) == "SAVING DISABLED",
			"Market CTAs expose save-blocked transactions")
	var blocked_coins_before: int = desktop.game.coins
	var blocked_tokens_before: int = desktop.game.tokens
	desktop.shop_selected_relic_id = first_market_id
	desktop._desktop_shop_click(desktop._market_detail_buy_rect().get_center())
	var relic_blocked_without_mutation: bool = desktop.game.coins == blocked_coins_before \
			and not desktop.game.artifacts_owned.has(first_market_id)
	desktop.shop_tab = "tokens"
	desktop._desktop_shop_click(desktop._market_pack_buy(0).get_center())
	var pack_blocked_without_mutation: bool = desktop.game.coins == blocked_coins_before \
			and desktop.game.tokens == blocked_tokens_before
	_check(relic_blocked_without_mutation and pack_blocked_without_mutation,
			"save-blocked detail and token-pack purchases leave the live balances unchanged")
	desktop.shop_tab = "relics"
	desktop.game.save_blocked = false

	# Both pager directions change page; disabled directions are not live hits.
	desktop.shop_page = 0
	_check(desktop._is_interactive(desktop.MARKET_PAGE_NEXT_RECT.get_center() + desktop.PAGE_CENTER_OFFSET)
			and not desktop._is_interactive(desktop.MARKET_PAGE_BACK_RECT.get_center() + desktop.PAGE_CENTER_OFFSET),
			"first Market page enables Next and gates Back")
	desktop._desktop_shop_click(desktop.MARKET_PAGE_NEXT_RECT.get_center())
	_check(desktop.shop_page == 1, "Market Next advances the relic page")
	desktop.shop_page = market_page_count - 1
	_check(desktop._is_interactive(desktop.MARKET_PAGE_BACK_RECT.get_center() + desktop.PAGE_CENTER_OFFSET)
			and not desktop._is_interactive(desktop.MARKET_PAGE_NEXT_RECT.get_center() + desktop.PAGE_CENTER_OFFSET),
			"last Market page enables Back and gates Next")
	desktop._desktop_shop_click(desktop.MARKET_PAGE_BACK_RECT.get_center())
	_check(desktop.shop_page == market_page_count - 2, "Market Back returns to the preceding relic page")
	desktop.shop_page = 0

	# The Shop's right-hand column, action rectangles, and modal isolation.
	desktop.modal = "store"
	var store_panels_fit := market_canvas.encloses(desktop.STORE_DAILY_RECT) \
			and market_canvas.encloses(desktop.STORE_WEEKLY_RECT) \
			and market_canvas.encloses(desktop.STORE_SUPPLIES_RECT) \
			and market_canvas.encloses(desktop.STORE_BACK_RECT)
	var store_buttons_fit: bool = desktop.STORE_DAILY_RECT.encloses(desktop.STORE_DAILY_CLAIM_RECT) \
			and desktop.STORE_WEEKLY_RECT.encloses(desktop.STORE_WEEKLY_CLAIM_RECT)
	var supply_rows_fit := true
	for supply_index in range(desktop.GAME_STATE.SUPPLY_PACKS.size()):
		var supply_row: Rect2 = desktop._store_supply_row_rect(supply_index)
		var supply_button: Rect2 = desktop._store_supply_buy_rect(supply_index)
		store_panels_fit = store_panels_fit and desktop.STORE_SUPPLIES_RECT.encloses(supply_row) \
				and market_canvas.encloses(supply_row) and supply_row.encloses(supply_button) \
				and market_canvas.encloses(supply_button)
		supply_rows_fit = supply_rows_fit and desktop._is_interactive(supply_button.get_center() + desktop.PAGE_CENTER_OFFSET) \
				and not desktop._is_interactive(supply_row.get_center() + desktop.PAGE_CENTER_OFFSET)
	_check(store_panels_fit and store_buttons_fit and supply_rows_fit,
			"daily, weekly, supply rows, and their exact buttons fit within the 1920x1080 canvas")
	var daily_title_plate: Rect2 = desktop._store_heading_plate_rect(desktop.STORE_DAILY_RECT, "DAILY OFFER", 22)
	var weekly_title_plate: Rect2 = desktop._store_heading_plate_rect(desktop.STORE_WEEKLY_RECT, "WEEKLY BUNDLE", 22)
	var supplies_title_plate: Rect2 = desktop._store_heading_plate_rect(desktop.STORE_SUPPLIES_RECT, "SUPPLIES", 20)
	var title_wells_valid: bool = desktop.STORE_DAILY_RECT.encloses(daily_title_plate) \
			and desktop.STORE_WEEKLY_RECT.encloses(weekly_title_plate) \
			and desktop.STORE_SUPPLIES_RECT.encloses(supplies_title_plate) \
			and daily_title_plate.end.y <= desktop.STORE_DAILY_RECT.position.y + 50.0 \
			and weekly_title_plate.end.y <= desktop.STORE_WEEKLY_RECT.position.y + 50.0 \
			and supplies_title_plate.end.y <= desktop.STORE_SUPPLIES_RECT.position.y + 50.0 \
			and not daily_title_plate.intersects(desktop.STORE_DAILY_CLAIM_RECT) \
			and not weekly_title_plate.intersects(desktop.STORE_WEEKLY_CLAIM_RECT) \
			and not supplies_title_plate.intersects(desktop._store_supply_row_rect(0))
	_check(title_wells_valid,
			"Shop title wells mask the ornate rail without covering offer actions or content")
	_check(desktop._is_interactive(desktop.STORE_DAILY_CLAIM_RECT.get_center() + desktop.PAGE_CENTER_OFFSET)
			and not desktop._is_interactive(desktop.STORE_DAILY_RECT.get_center() + desktop.PAGE_CENTER_OFFSET)
			and desktop._is_interactive(desktop.STORE_WEEKLY_CLAIM_RECT.get_center() + desktop.PAGE_CENTER_OFFSET)
			and not desktop._is_interactive(desktop.STORE_WEEKLY_RECT.get_center() + desktop.PAGE_CENTER_OFFSET),
			"daily and weekly hitboxes are limited to their visible claim buttons")
	_check(desktop._is_interactive(desktop.STORE_BACK_RECT.get_center() + desktop.PAGE_CENTER_OFFSET),
			"Shop Back to Market has a matching hit target")

	var daily_state_before: String = desktop.game.daily_claimed
	var weekly_state_before: String = desktop.game.weekly_claimed
	desktop.game.save_blocked = false
	desktop.game.daily_claimed = ""
	desktop.game.weekly_claimed = ""
	_check(desktop._store_daily_state() == "claim", "unclaimed daily gift exposes Claim Free")
	desktop.game.daily_claimed = desktop.game._day_key()
	_check(desktop._store_daily_state() == "claimed", "claimed daily gift exposes its once-per-day state")
	desktop.game.daily_claimed = ""
	var weekly_price: int = int(desktop.GAME_STATE.WEEKLY_GRANT["price"])
	desktop.game.coins = maxi(0, weekly_price - 1)
	var weekly_state: String = desktop._store_weekly_state()
	_check(weekly_state == "need_coins"
			and desktop._store_weekly_label(weekly_state) == "NEED 1 MORE COIN",
			"weekly bundle states the live coin shortfall, not just its total price")
	desktop.game.coins = weekly_price
	desktop.game.rng.seed = 75501
	var offer_rng_before: int = desktop.game.rng.state
	var weekly_offer_is_stable := true
	for _redraw in range(12):
		weekly_offer_is_stable = weekly_offer_is_stable and desktop._store_weekly_state() == "buy"
	_check(weekly_offer_is_stable and desktop.game.rng.state == offer_rng_before,
			"repeated weekly-offer eligibility checks do not consume the authoritative RNG")
	desktop.game.weekly_claimed = desktop.game._week_key()
	_check(desktop._store_weekly_state() == "claimed", "weekly claim state follows the saved week marker")
	desktop.game.weekly_claimed = ""
	var market_sellable_ids: Array[String] = []
	for sellable_value in market_sale:
		market_sellable_ids.append(str(sellable_value.get("id", "")))
	desktop.game.artifacts_owned = saved_artifacts.duplicate()
	for sellable_id in market_sellable_ids:
		if not desktop.game.artifacts_owned.has(sellable_id):
			desktop.game.artifacts_owned.append(sellable_id)
	_check(not desktop.game.has_unowned_market_relic()
			and desktop._store_weekly_state() == "all_relics_owned",
			"weekly bundle disables its relic grant after all market relics are owned")
	desktop.game.artifacts_owned = saved_artifacts.duplicate()
	var supply_state_pack: Dictionary = desktop.GAME_STATE.SUPPLY_PACKS[0]
	desktop.game.coins = maxi(0, int(supply_state_pack["price"]) - 1)
	var supply_state: String = desktop._store_supply_state(supply_state_pack)
	_check(supply_state == "need_coins"
			and desktop._store_supply_label(supply_state_pack, supply_state) == "NEED 1 MORE COIN",
			"repeatable supplies expose the exact coin shortfall before activation")
	desktop.game.coins = int(supply_state_pack["price"])
	var affordable_supply_state: String = desktop._store_supply_state(supply_state_pack)
	_check(affordable_supply_state == "buy"
			and desktop._store_supply_label(supply_state_pack, affordable_supply_state) == "BUY",
			"repeatable supply becomes purchasable at its listed price")
	desktop.game.save_blocked = true
	_check(desktop._store_daily_state() == "saving_disabled"
			and desktop._store_weekly_state() == "saving_disabled"
			and desktop._store_supply_state(supply_state_pack) == "saving_disabled"
			and desktop._store_supply_label(supply_state_pack, "saving_disabled") == "SAVING DISABLED",
			"Shop claims and supplies expose save-blocked transactions")
	desktop.game.save_blocked = false

	# Opening the Shop from Tokens is modal: clicks on the Market beneath it do nothing.
	desktop.game.coins = saved_coins
	desktop.game.tokens = saved_tokens
	desktop.game.artifacts_owned = saved_artifacts.duplicate()
	desktop.shop_tab = "tokens"
	desktop.modal = "shop"
	var shop_door_screen: Vector2 = desktop._market_store_rect().get_center() + desktop.PAGE_CENTER_OFFSET
	var underlay_pack_screen: Vector2 = desktop._market_pack_buy(0).get_center() + desktop.PAGE_CENTER_OFFSET
	_check(desktop._is_interactive(shop_door_screen), "Tokens tab exposes the visible Visit the Shop door")
	desktop._desktop_click(shop_door_screen)
	_check(desktop.modal == "store", "Visit the Shop door opens the Shop page")
	var underlay_coins_before: int = desktop.game.coins
	var underlay_tokens_before: int = desktop.game.tokens
	_check(not desktop._is_interactive(underlay_pack_screen), "Shop page gates the Market control beneath it")
	desktop._desktop_click(underlay_pack_screen)
	_check(desktop.modal == "store" and desktop.game.coins == underlay_coins_before
			and desktop.game.tokens == underlay_tokens_before,
			"clicking the veiled Market page cannot buy a token pack")
	desktop._desktop_click(desktop.STORE_BACK_RECT.get_center() + desktop.PAGE_CENTER_OFFSET)
	_check(desktop.modal == "shop", "Shop Back to Market returns to the Tokens tab")
	desktop._desktop_click(shop_door_screen)
	_send_key(desktop, KEY_ESCAPE)
	_check(desktop.modal == "", "Escape closes the Shop to the World page")

	# Real UI purchases use an isolated save and keep text/FX attached to the offer.
	var market_save_path := "user://deck_of_doom_desktop_market_test.json"
	for stale_path in [market_save_path, market_save_path + ".tmp"]:
		if FileAccess.file_exists(stale_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(stale_path))
	var fixture = GAME.new()
	fixture.save_path = market_save_path
	fixture.rng.seed = 8642
	fixture.reduced_motion = false
	fixture.coins = first_market_price
	desktop.game = fixture
	desktop.fx.game = fixture
	desktop.fx.clear_all()
	desktop.modal = "shop"
	desktop.shop_tab = "relics"
	desktop.shop_page = 0
	desktop.shop_selected_relic_id = first_market_id
	desktop.notice = ""
	var first_purchase_target: Vector2 = desktop._page_fx_pos(desktop._market_slot_rect(0).get_center())
	desktop._desktop_click(desktop._market_slot_rect(0).get_center() + desktop.PAGE_CENTER_OFFSET)
	var selected_on_click: bool = desktop.shop_selected_relic_id == first_market_id
	desktop._desktop_click(desktop._market_detail_buy_rect().get_center() + desktop.PAGE_CENTER_OFFSET)
	_check(selected_on_click and fixture.artifacts_owned.has(first_market_id) and fixture.coins == 0,
			"Market detail CTA commits the selected relic at its exact price")
	_check(first_market_item["name"] in desktop.notice and str(first_market_price) in desktop.notice
			and "saved" in desktop.notice,
			"relic purchase confirmation names the item, price, and saved result")
	_check(_has_coin_flight_between(desktop.fx, Vector2(1560, 46), first_purchase_target),
			"relic spending FX travels from the currency ledger to the purchased offer")
	var reloaded_market = GAME.new()
	reloaded_market.save_path = market_save_path
	reloaded_market.load_save()
	_check(reloaded_market.coins == 0 and reloaded_market.artifacts_owned.has(first_market_id),
			"Market UI purchase is present after reloading its isolated save")
	var second_market_item: Dictionary = market_sale[1]
	var second_market_id: String = str(second_market_item.get("id", ""))
	desktop.fx.clear_all()
	desktop.notice = ""
	fixture.coins = 0
	desktop._desktop_click(desktop._market_slot_rect(1).get_center() + desktop.PAGE_CENTER_OFFSET)
	desktop._desktop_click(desktop._market_detail_buy_rect().get_center() + desktop.PAGE_CENTER_OFFSET)
	_check(desktop.notice == "Not enough coins." and not fixture.artifacts_owned.has(second_market_id)
			and desktop.fx._flights.is_empty(),
			"failed detail purchase keeps clear failure text without success FX")
	fixture.coins = int(second_market_item["price"])
	fixture.reduced_motion = true
	desktop.fx.clear_all()
	desktop.notice = ""
	desktop._desktop_click(desktop._market_slot_rect(1).get_center() + desktop.PAGE_CENTER_OFFSET)
	desktop._desktop_click(desktop._market_detail_buy_rect().get_center() + desktop.PAGE_CENTER_OFFSET)
	_check(fixture.artifacts_owned.has(second_market_id) and fixture.coins == 0
			and second_market_item["name"] in desktop.notice and "saved" in desktop.notice,
			"reduced-motion relic purchase retains its saved success message")
	_check(desktop.shop_fx_index == -1 and desktop.fx._flights.is_empty(),
			"reduced-motion relic purchase omits travel FX but keeps persistent confirmation")

	# Token pack purchase, failure, and receipt text use the same live transaction.
	fixture.reduced_motion = false
	desktop.shop_tab = "tokens"
	var ui_token_pack: Dictionary = desktop.GAME_STATE.TOKEN_PACKS[0]
	var tokens_before_pack: int = fixture.tokens
	fixture.coins = int(ui_token_pack["price"])
	desktop.fx.clear_all()
	desktop.notice = ""
	var token_fx_target: Vector2 = desktop._page_fx_pos(desktop._market_pack_rect(0).get_center())
	desktop._desktop_shop_click(desktop._market_pack_buy(0).get_center())
	_check(fixture.tokens == tokens_before_pack + int(ui_token_pack["tokens"])
			and fixture.coins == 0 and str(ui_token_pack["tokens"]) in desktop.notice
			and str(ui_token_pack["price"]) in desktop.notice,
			"token pack confirmation reports its grant and coin spend")
	_check(_has_coin_flight_between(desktop.fx, Vector2(1560, 46), token_fx_target),
			"token pack spending FX lands on the selected pack")
	var tokens_after_pack: int = fixture.tokens
	fixture.coins = 0
	desktop.fx.clear_all()
	desktop.notice = ""
	desktop._desktop_shop_click(desktop._market_pack_buy(0).get_center())
	_check(desktop.notice == "Not enough coins." and fixture.tokens == tokens_after_pack
			and desktop.fx._flights.is_empty(),
			"unaffordable token-pack click reports failure without granting or FX")

	# Daily and weekly Shop claims remain textual in static mode; their FX is anchored to each offer.
	desktop.modal = "store"
	fixture.coins = 0
	fixture.reduced_motion = false
	var expected_daily: Dictionary = fixture.daily_variant()
	var daily_tokens_before: int = fixture.tokens
	var daily_coins_before: int = fixture.coins
	desktop.fx.clear_all()
	desktop.notice = ""
	desktop._desktop_store_click(desktop.STORE_DAILY_CLAIM_RECT.get_center())
	_check(fixture.tokens == daily_tokens_before + int(expected_daily["tokens"])
			and fixture.coins == daily_coins_before + int(expected_daily["coins"])
			and not fixture.can_claim_daily(),
			"daily Shop claim grants its current offer once")
	_check(str(expected_daily["tokens"]) in desktop.notice and str(expected_daily["coins"]) in desktop.notice,
			"daily Shop success text names both granted currencies")
	var daily_fx_source: Vector2 = desktop._page_fx_pos(desktop.STORE_DAILY_RECT.get_center())
	_check(_has_coin_flight_between(desktop.fx, daily_fx_source, Vector2(1560, 46)),
			"daily coin reward FX travels from the daily card to the currency ledger")
	fixture.reduced_motion = true
	desktop.fx.clear_all()
	desktop.notice = ""
	desktop._desktop_store_click(desktop.STORE_DAILY_CLAIM_RECT.get_center())
	_check("already claimed" in desktop.notice and desktop.fx._flights.is_empty(),
			"reduced-motion daily failure remains visible without reward travel")

	fixture.reduced_motion = false
	var weekly_price_for_ui: int = int(desktop.GAME_STATE.WEEKLY_GRANT["price"])
	fixture.coins = weekly_price_for_ui
	var weekly_tokens_before: int = fixture.tokens
	var weekly_owned_before: Array = fixture.artifacts_owned.duplicate()
	desktop.fx.clear_all()
	desktop.notice = ""
	var weekly_fx_target: Vector2 = desktop._page_fx_pos(desktop.STORE_WEEKLY_RECT.get_center())
	desktop._desktop_store_click(desktop.STORE_WEEKLY_CLAIM_RECT.get_center())
	var weekly_granted_id := ""
	for owned_id in fixture.artifacts_owned:
		if not weekly_owned_before.has(owned_id):
			weekly_granted_id = str(owned_id)
	var weekly_granted_item: Dictionary = fixture.artifact_by_id(weekly_granted_id)
	_check(fixture.tokens == weekly_tokens_before + int(desktop.GAME_STATE.WEEKLY_GRANT["tokens"])
			and fixture.coins == 0 and weekly_granted_id != "" and not fixture.can_claim_weekly(),
			"weekly Shop claim spends its listed price and grants tokens plus one unowned relic")
	_check(str(weekly_granted_item.get("name", "")) in desktop.notice
			and str(weekly_price_for_ui) in desktop.notice,
			"weekly success text identifies its relic grant and coin cost")
	_check(_has_coin_flight_between(desktop.fx, Vector2(1560, 46), weekly_fx_target),
			"weekly bundle spending FX lands on its own offer card")
	var saved_weekly_marker: String = fixture.weekly_claimed
	fixture.weekly_claimed = ""
	fixture.coins = 0
	var tokens_before_weekly_failure: int = fixture.tokens
	desktop.fx.clear_all()
	desktop.notice = ""
	desktop._desktop_store_click(desktop.STORE_WEEKLY_CLAIM_RECT.get_center())
	_check(desktop.notice == "Not enough coins." and fixture.tokens == tokens_before_weekly_failure
			and fixture.weekly_claimed == "",
			"insufficient-funds weekly claim shows the authoritative failure")
	fixture.weekly_claimed = saved_weekly_marker

	var ui_supply: Dictionary = desktop.GAME_STATE.SUPPLY_PACKS[0]
	fixture.coins = int(ui_supply["price"])
	var supply_tokens_before: int = fixture.tokens
	desktop.fx.clear_all()
	desktop.notice = ""
	var supply_fx_target: Vector2 = desktop._page_fx_pos(desktop._store_supply_row_rect(0).get_center())
	desktop._desktop_store_click(desktop._store_supply_buy_rect(0).get_center())
	_check(fixture.tokens == supply_tokens_before + int(ui_supply["tokens"])
			and fixture.coins == 0 and str(ui_supply["price"]) in desktop.notice,
			"repeatable supply purchase commits and reports both sides of the trade")
	_check(_has_coin_flight_between(desktop.fx, Vector2(1560, 46), supply_fx_target),
			"supply spending FX lands on the purchased row")
	var supply_tokens_after: int = fixture.tokens
	fixture.coins = 0
	desktop.fx.clear_all()
	desktop.notice = ""
	desktop._desktop_store_click(desktop._store_supply_buy_rect(1).get_center())
	_check(desktop.notice == "Not enough coins." and fixture.tokens == supply_tokens_after
			and desktop.fx._flights.is_empty(),
			"unaffordable supply reports failure without changing currency")
	var static_supply: Dictionary = desktop.GAME_STATE.SUPPLY_PACKS[2]
	fixture.reduced_motion = true
	fixture.coins = int(static_supply["price"])
	desktop.fx.clear_all()
	desktop.notice = ""
	desktop._desktop_store_click(desktop._store_supply_buy_rect(2).get_center())
	_check(str(static_supply["tokens"]) in desktop.notice and str(static_supply["price"]) in desktop.notice
			and desktop.fx._flights.is_empty(),
			"reduced-motion supply success retains textual grant and cost without travel FX")

	var reloaded_shop = GAME.new()
	reloaded_shop.save_path = market_save_path
	reloaded_shop.load_save()
	_check(reloaded_shop.coins == fixture.coins and reloaded_shop.tokens == fixture.tokens
			and not reloaded_shop.can_claim_daily() and not reloaded_shop.can_claim_weekly(),
			"Shop daily, weekly, pack, relic, and supply UI transactions persist together")
	desktop.fx.clear_all()
	for stale_path in [market_save_path, market_save_path + ".tmp"]:
		if FileAccess.file_exists(stale_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(stale_path))

	# Restore the shared desktop fixture before the rest of its smoke suite continues.
	desktop.game = saved_game
	desktop.fx.game = saved_fx_game
	desktop.modal = saved_modal
	desktop.shop_tab = saved_shop_tab
	desktop.shop_page = saved_shop_page
	desktop.notice = saved_notice
	desktop.game.coins = saved_coins
	desktop.game.tokens = saved_tokens
	desktop.game.artifacts_owned = saved_artifacts
	desktop.game.daily_claimed = saved_daily_claimed
	desktop.game.weekly_claimed = saved_weekly_claimed
	desktop.game.rng.state = saved_rng_state
	desktop.game.reduced_motion = saved_reduced_motion
	desktop.game.save_blocked = saved_save_blocked
	desktop.transitions_enabled = saved_transitions_enabled
	desktop.transition_active = saved_transition_active
	desktop.transition_destination = saved_transition_destination
	desktop.transition_elapsed = saved_transition_elapsed
	desktop.transition_switched = saved_transition_switched
	desktop.shop_fx_index = saved_shop_fx_index
	desktop.shop_fx_t = saved_shop_fx_t
	desktop._sync_viewport_updates()


func _has_coin_flight_between(fx, expected_from: Vector2, expected_to: Vector2) -> bool:
	for flight_value in fx._flights:
		var flight: Dictionary = flight_value
		if str(flight.get("kind", "")) != "coin":
			continue
		var config: Dictionary = flight.get("cfg", {})
		var start := Vector2(float(config.get("x0", -10000.0)), float(config.get("y0", -10000.0)))
		var finish := Vector2(float(config.get("x1", -10000.0)), float(config.get("y1", -10000.0)))
		if absf(start.x - expected_from.x) <= 0.01 and absf(start.y - expected_from.y) <= 0.01 \
				and absf(finish.x - expected_to.x) <= 26.1 and absf(finish.y - expected_to.y) <= 18.1:
			return true
	return false


func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("Desktop smoke test failed: " + message)
		failures += 1
