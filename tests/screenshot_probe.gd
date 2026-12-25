extends SceneTree
# Deterministic P0 composed-render capture harness.
#
# Run with the project renderer (not --headless's dummy renderer):
#   godot --path . --resolution 1920x1080 --script res://tests/screenshot_probe.gd -- \
#       --suite full --motion normal --out-dir /tmp/deck-of-doom-p0/1920-normal
#   Use --suite campaign, deck, inventory, summon, or battle for focused page captures.
#
# The script mutates only an isolated GameState and writes PNGs/manifests to
# the caller-selected directory. It never points at the player's save file.

const GAME = preload("res://scripts/game_state.gd")
const SEED := 20261215

var desktop: Node = null
var out_dir := ""
var motion_name := "normal"
var suite_name := "full"
var fixture_path := ""
var manifest: FileAccess = null
var capture_count := 0
var expected_design_size := Vector2i.ZERO
var configured_window_override := Vector2i.ZERO
var capture_commit := "unspecified"
var capture_tree_hash := "unspecified"
var capture_device := "unspecified"
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _parse_args() -> void:
	var args := OS.get_cmdline_user_args()
	for i in range(args.size()):
		var arg := str(args[i])
		if arg == "--out-dir" and i + 1 < args.size():
			out_dir = str(args[i + 1])
		elif arg.begins_with("--out-dir="):
			out_dir = arg.trim_prefix("--out-dir=")
		elif arg == "--motion" and i + 1 < args.size():
			motion_name = str(args[i + 1]).to_lower()
		elif arg.begins_with("--motion="):
			motion_name = arg.trim_prefix("--motion=").to_lower()
		elif arg == "--suite" and i + 1 < args.size():
			suite_name = str(args[i + 1]).to_lower()
		elif arg.begins_with("--suite="):
			suite_name = arg.trim_prefix("--suite=").to_lower()
	if out_dir.is_empty():
		out_dir = OS.get_environment("ARENA_CAPTURE_DIR")
	if out_dir.is_empty():
		out_dir = "/tmp/deck-of-doom-p0/%s-%s" % [suite_name, motion_name]
	if not out_dir.is_absolute_path():
		out_dir = ProjectSettings.globalize_path(out_dir)
	capture_commit = OS.get_environment("ARENA_CAPTURE_COMMIT")
	if capture_commit.is_empty():
		capture_commit = "unspecified"
	capture_tree_hash = OS.get_environment("ARENA_CAPTURE_TREE_SHA256")
	if capture_tree_hash.is_empty():
		capture_tree_hash = "unspecified"
	capture_device = OS.get_environment("ARENA_CAPTURE_DEVICE")
	if capture_device.is_empty():
		capture_device = "unspecified"
	motion_name = "reduced" if motion_name in ["reduced", "reduced-motion", "on"] else "normal"
	expected_design_size = Vector2i(
		int(ProjectSettings.get_setting("display/window/size/viewport_width", 1920)),
		int(ProjectSettings.get_setting("display/window/size/viewport_height", 1080))
	)
	configured_window_override = Vector2i(
		int(ProjectSettings.get_setting("display/window/size/window_width_override", 0)),
		int(ProjectSettings.get_setting("display/window/size/window_height_override", 0))
	)

func _run() -> void:
	_parse_args()
	var mkdir_err := DirAccess.make_dir_recursive_absolute(out_dir)
	if mkdir_err != OK:
		push_error("Could not create capture output directory: %s (%s)" % [out_dir, error_string(mkdir_err)])
		quit(2)
		return
	fixture_path = out_dir.path_join("isolated-fixture-%s.json" % motion_name)
	if FileAccess.file_exists(fixture_path):
		DirAccess.remove_absolute(fixture_path)
	if FileAccess.file_exists(fixture_path + ".tmp"):
		DirAccess.remove_absolute(fixture_path + ".tmp")
	manifest = FileAccess.open(out_dir.path_join("manifest.tsv"), FileAccess.WRITE)
	if manifest == null:
		push_error("Could not open capture manifest in %s" % out_dir)
		quit(2)
		return
	manifest.store_line("id\tstate\tfile\timage_px\troot_viewport_px\tdesign_canvas_px\tproject_window_override_px\tmotion\tfixture\tengine\trendering_method\trendering_driver\tdevice\tcommit\tworking_tree_sha256")

	var fixture = GAME.new()
	fixture.save_path = fixture_path
	fixture.reduced_motion = motion_name == "reduced"
	fixture.rng.seed = SEED
	fixture.opening_seen = false
	fixture.coins = 1250
	fixture.tokens = 220
	fixture.gems = 12
	desktop = load("res://scenes/desktop.tscn").instantiate()
	desktop.game = fixture
	root.add_child(desktop)
	await process_frame
	if desktop.fx != null:
		desktop.fx.game = fixture
	desktop.transitions_enabled = false
	desktop.coin_shown = float(fixture.coins)
	_clear_overlays()

	if suite_name == "probe":
		await _capture_probe()
	elif suite_name == "campaign":
		await _capture_campaign()
	elif suite_name == "deck":
		await _capture_deck()
	elif suite_name == "inventory":
		await _capture_inventory()
	elif suite_name == "summon":
		await _capture_summon()
	elif suite_name == "summon-motion":
		await _capture_summon_motion()
	elif suite_name == "battle":
		await _capture_battle_field_state()
	elif suite_name == "high-risk":
		await _capture_high_risk()
	elif suite_name == "market":
		await _capture_market_and_store()
	else:
		await _capture_opening_and_world()
		await _capture_campaign()
		await _capture_deck()
		await _capture_summon()
		await _capture_inventory()
		await _capture_market_and_store()
		await _capture_town_and_arena()
		await _capture_sparring()
		await _capture_battle()
		await _capture_overlays()

	manifest.flush()
	manifest.close()
	if FileAccess.file_exists(fixture_path):
		DirAccess.remove_absolute(fixture_path)
	if FileAccess.file_exists(fixture_path + ".tmp"):
		DirAccess.remove_absolute(fixture_path + ".tmp")
	print("SHOTS_DONE count=%d suite=%s motion=%s out=%s failures=%d" % [
		capture_count, suite_name, motion_name, out_dir, failures
	])
	if desktop != null and is_instance_valid(desktop):
		desktop.queue_free()
	quit(1 if failures > 0 else 0)

func _clear_overlays() -> void:
	desktop.opening_intro_active = false
	desktop.opening_intro_closing = false
	desktop.transition_active = false
	desktop.more_menu_open = false
	desktop.audio_settings_open = false
	desktop.confirm_retreat = false
	desktop.results_open = false
	desktop.history_open = false
	desktop.battle_guide_open = false
	desktop.card_info_open = false
	desktop.card_info_skill = false
	desktop.card_info_artifact = ""
	desktop.summon_pool_open = false
	desktop.summon_phase = "idle"
	desktop.summon_receipt = {}
	desktop.summon_arrivals = {}
	desktop.summon_flash = 0.0
	desktop.sparring_info = -1
	desktop.sparring_pick = -1
	desktop.shop_fx_index = -1
	desktop.notice = ""
	desktop.desktop_message = ""

func _set_modal(destination: String) -> void:
	_clear_overlays()
	_clear_transient_visuals()
	desktop.modal = destination
	desktop.transition_active = false
	desktop.transition_destination = ""
	desktop.campaign_zoom_active = false
	desktop.campaign_zoom_elapsed = 0.0
	desktop._viewport_sync_key = ""
	desktop._ensure_page_viewport(destination)
	desktop._sync_viewport_updates()
	desktop.queue_redraw()

func _clear_transient_visuals() -> void:
	if desktop.fx != null:
		desktop.fx.clear_all()
	if desktop.native_impact != null:
		desktop.native_impact.clear()
	desktop.position = Vector2.ZERO
	desktop.fx_spawn.clear()
	desktop.lunge = {"key": "", "target": "", "t": -1.0}
	desktop.hit_shake.clear()
	desktop.hit_tint.clear()
	desktop.tint_element.clear()
	desktop.target_mark = {"key": "", "t": -1.0}
	desktop.status_attach.clear()
	desktop.status_tick.clear()
	desktop.status_out.clear()
	desktop.fx_impact_done.clear()
	desktop._fx_max_seq = 0

func _warm_page(frames: int = 5) -> void:
	# First draw requests lazy page textures; subsequent process frames settle
	# ResourceLoader requests and one-shot SubViewport renders before evidence.
	for i in range(maxi(1, frames)):
		await process_frame
	await RenderingServer.frame_post_draw

func _wait_for_requested_textures(max_frames: int = 120) -> void:
	# Standalone Summon captures do not inherit the portrait cache warmed by
	# the earlier Deck suite. Let every texture requested by the current modal
	# resolve before taking evidence, rather than preserving fallback placeholders.
	await process_frame
	await RenderingServer.frame_post_draw
	var waited := 0
	while not desktop._async_texture_pending.is_empty() and waited < max_frames:
		await process_frame
		await RenderingServer.frame_post_draw
		waited += 1
	if not desktop._async_texture_pending.is_empty():
		_fail("lazy textures did not settle before capture (%d pending after %d frames)" % [
			desktop._async_texture_pending.size(), waited
		])

func _capture(label: String, detail: String = "") -> void:
	if desktop == null or not is_instance_valid(desktop):
		_fail("desktop instance is unavailable for %s" % label)
		return
	if not detail.is_empty():
		print("CAPTURE_STATE ", label, " ", detail)
	desktop.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var viewport_texture: Texture2D = root.get_texture()
	if viewport_texture == null:
		_fail("root viewport texture is null for %s" % label)
		return
	var image: Image = viewport_texture.get_image()
	if image == null or image.is_empty():
		_fail("root viewport readback is empty for %s" % label)
		return
	var width := image.get_width()
	var height := image.get_height()
	var size_tag := "%dx%d" % [width, height]
	var filename := "%02d-%s-%s-%s.png" % [capture_count + 1, label, size_tag, motion_name]
	var path := out_dir.path_join(filename)
	var save_err := image.save_png(path)
	if save_err != OK:
		_fail("failed to write %s (%s)" % [path, error_string(save_err)])
		return
	var viewport_size: Vector2i = root.size
	var mean_luminance := _sample_mean_luminance(image)
	var state_id := "%02d" % (capture_count + 1)
	var image_rel := filename
	var engine_version := str(Engine.get_version_info().get("string", "unknown"))
	manifest.store_line("\t".join([
		state_id,
		label,
		image_rel,
		size_tag,
		"%dx%d" % [viewport_size.x, viewport_size.y],
		"%dx%d" % [expected_design_size.x, expected_design_size.y],
		"%dx%d" % [configured_window_override.x, configured_window_override.y],
		motion_name,
		fixture_path.get_file(),
		engine_version,
		str(RenderingServer.get_current_rendering_method()),
		str(RenderingServer.get_current_rendering_driver_name()),
		capture_device,
		capture_commit,
		capture_tree_hash
	]))
	manifest.flush()
	capture_count += 1
	print("SHOT ", filename, " mean_lum=", "%.4f" % mean_luminance)
	if width < 800 or height < 450 or mean_luminance < 0.008:
		_fail("capture looks blank/suspiciously small: %s (%s, mean %.4f)" % [path, size_tag, mean_luminance])

func _sample_mean_luminance(image: Image) -> float:
	var sum := 0.0
	var count := 0
	for y in range(0, image.get_height(), 48):
		for x in range(0, image.get_width(), 48):
			sum += image.get_pixel(x, y).get_luminance()
			count += 1
	return sum / maxf(1.0, float(count))

func _check(condition: bool, message: String) -> void:
	if not condition:
		_fail(message)

func _fail(message: String) -> void:
	failures += 1
	push_error("Screenshot probe: " + message)

func _capture_probe() -> void:
	await _capture_opening_and_world()
	_set_modal("campaign")
	desktop.campaign_biome_open = false
	await _warm_page(2)
	await _capture("02-campaign-overview-probe")

func _capture_opening_and_world() -> void:
	# Two explicit poses make both skip and Begin controls inspectable. For a
	# reduced-motion run the intro lands directly on its static Begin pose.
	desktop.game.opening_seen = false
	desktop.modal = ""
	desktop.opening_intro_active = true
	desktop.opening_intro_closing = false
	desktop.opening_exit_elapsed = 0.0
	if motion_name == "reduced":
		# Reduced motion opens directly into the static, actionable Begin pose.
		desktop.opening_intro_time = desktop.OPENING_BEGIN_START + 0.55
		await _capture("01-opening-title-begin")
	else:
		desktop.opening_intro_time = 1.0
		await _capture("01-opening-skip-intro")
		desktop.opening_intro_active = true
		desktop.opening_intro_closing = false
		desktop.opening_intro_time = desktop.OPENING_BEGIN_START + 0.55
		await _capture("01-opening-title-begin")
	desktop.opening_intro_active = false
	desktop.game.opening_seen = true
	_set_modal("")
	desktop.world_offset = 0.0
	desktop.target_offset = 0.0
	await _warm_page(2)
	await _capture("01-world-page-one", "World atlas settled at offset 0")
	desktop.world_offset = 720.0
	desktop.target_offset = 720.0
	await _warm_page(2)
	await _capture("01-world-page-two-transition-settled", "World atlas page 1 to page 2 settled at 720")

func _reset_campaign_fixture(cleared: Dictionary = {}) -> void:
	desktop.game.campaign_cleared = cleared.duplicate(true)
	desktop.game.completed = cleared.size()
	desktop.game.stars.clear()
	desktop.campaign_selected_stage = 0
	desktop.campaign_selected_biome = -1
	desktop.campaign_hover_biome = -1
	desktop.campaign_biome_open = false
	desktop.campaign_zoom_active = false
	desktop.notice = ""

func _capture_campaign() -> void:
	_set_modal("campaign")
	_reset_campaign_fixture()
	await _warm_page(3)
	await _capture("02-campaign-overview-choose-region")
	await _move_pointer_to_logical(desktop._campaign_biome_screen_point(0))
	await _capture("02-campaign-overview-biome-preview")
	await _move_pointer_to_logical(
			desktop.CAMPAIGN_OVERVIEW_HUD_RECT.get_center() + desktop.PAGE_CENTER_OFFSET)

	_reset_campaign_fixture()
	desktop.campaign_selected_biome = 0
	desktop.campaign_selected_stage = 0
	desktop.campaign_biome_open = true
	await _capture("02-campaign-frontier-biome")

	_reset_campaign_fixture()
	desktop.campaign_selected_biome = GAME.CAMPAIGN_BIOMES.size() - 1
	desktop.campaign_selected_stage = (GAME.CAMPAIGN_BIOMES.size() - 1) * GAME.CAMPAIGN_NODES_PER_BIOME
	desktop.campaign_biome_open = true
	await _capture("02-campaign-later-biome-locked")

	_reset_campaign_fixture({"city_entry": true})
	desktop.campaign_selected_biome = 0
	desktop.campaign_selected_stage = 1
	desktop.campaign_biome_open = true
	await _capture("02-campaign-selected-route-locked-neighbor")

	_reset_campaign_fixture({"forest_entry": true})
	desktop.campaign_selected_biome = 2
	desktop.campaign_selected_stage = 21
	desktop.campaign_biome_open = true
	await _capture("02-campaign-event-choice")

	_reset_campaign_fixture()
	desktop.campaign_selected_biome = 0
	desktop.campaign_selected_stage = 0
	desktop.campaign_biome_open = true
	await _capture("02-campaign-battle-detail")

	_reset_campaign_fixture({"city_entry": true})
	desktop.campaign_selected_biome = 0
	desktop.campaign_selected_stage = 5
	desktop.campaign_biome_open = true
	await _capture("02-campaign-long-enemy-name-preview",
			"Two-line detail preview for The Bellwright's Yard Keeper and live squad names")

func _capture_deck() -> void:
	_set_modal("deck")
	desktop.deck_kind = "all"
	desktop.deck_filter = "all"
	desktop.deck_page = 0
	await _warm_page(4)
	await _capture("03-deck-full-lineup-all-collection")

	# Capture the custom Deck focus outline on each control family it can reach.
	# This is visual evidence only; keyboard/controller routing is covered by
	# desktop_smoke.gd using the same target list and click actions.
	desktop.deck_keyboard_focus = true
	var deck_focus_targets: Array[Dictionary] = desktop._deck_keyboard_focus_targets()
	var focus_capture_keys := [
		{"key": "lineup:warden", "label": "formation"},
		{"key": "collection:wayfarer", "label": "collection"},
		{"key": "kind:1", "label": "filter"},
		{"key": "page:next", "label": "pager"},
		{"key": "view:artifacts", "label": "view-route"},
	]
	for focus_capture_value in focus_capture_keys:
		var focus_capture: Dictionary = focus_capture_value
		var focus_index := -1
		for index in range(deck_focus_targets.size()):
			if str(deck_focus_targets[index].get("key", "")) == str(focus_capture["key"]):
				focus_index = index
				break
		if focus_index < 0:
			_fail("Deck focus capture target is missing: %s" % str(focus_capture["key"]))
			continue
		desktop.deck_focus_index = focus_index
		await _capture("03-deck-focus-%s" % str(focus_capture["label"]),
				"Visible focus outline on %s" % str(focus_capture["key"]))
	desktop.deck_keyboard_focus = false
	desktop.deck_focus_index = 0

	desktop.deck_filter = "melee"
	await _capture("03-deck-filter-melee")
	desktop.deck_filter = "ranged"
	await _capture("03-deck-filter-ranged")
	desktop.deck_filter = "all"
	desktop._open_card_info("warden")
	await _wait_for_requested_textures()
	await _capture("03-deck-card-detail")
	desktop.card_info_skill = true
	await _wait_for_requested_textures()
	await _capture("03-deck-skill-subpanel")
	desktop.card_info_skill = false
	desktop.card_info_artifact = "ash_blade"
	await _wait_for_requested_textures()
	await _capture("03-deck-relic-subpanel")
	desktop.card_info_artifact = ""
	desktop.card_info_open = false

func _capture_summon_idle(banner: String, label: String, warm_frames: int = 4) -> void:
	desktop.summon_pool_open = false
	desktop.summon_phase = "idle"
	for i in range(desktop.GAME_STATE.SUMMON_BANNERS.size()):
		var banner_data: Dictionary = desktop.GAME_STATE.SUMMON_BANNERS[i]
		if str(banner_data.get("id", "")) == banner:
			desktop._desktop_click(desktop._summon_banner_rect(i).get_center() + desktop.PAGE_CENTER_OFFSET)
			break
	await _warm_page(warm_frames)
	await _capture("04-summon-%s-idle" % label)

func _capture_summon() -> void:
	_set_modal("summon")
	desktop.game.tokens = 220
	await _capture_summon_idle("verdant", "verdant")
	await _capture_summon_idle("azure", "azure")
	await _capture_summon_idle("violet", "violet")
	await _capture_summon_idle("rainbow", "rainbow")
	desktop.summon_banner = "verdant"
	desktop._apply_summon_portal_profile()
	desktop.summon_pool_open = true
	await _wait_for_requested_textures()
	await _capture("04-summon-drop-rates-pool-modal")
	desktop.summon_pool_open = false
	desktop.game.rng.seed = SEED
	desktop.game.tokens = 220
	desktop.summon_banner = "verdant"
	desktop._start_summon(1)
	if desktop.summon_receipt.get("results", []).is_empty():
		_fail("summon fixture did not produce a result receipt")
	else:
		if motion_name == "normal":
			# The committed one-card receipt is put at a reproducible in-flight
			# reveal pose. Smoke tests cover the actual phase timing and skip.
			desktop.summon_phase = "reveal"
			desktop.fx.clear_float_text(desktop._summon_spend_copy())
			desktop.summon_reveal_i = 1
			desktop.summon_arrivals = {0: 0.24}
			desktop.summon_shock_t = desktop.SUMMON_SHOCK_TIME
		else:
			# _start_summon has already fast-forwarded the reveal under reduced motion.
			for i in range(desktop.summon_receipt.get("results", []).size()):
				desktop.summon_arrivals[i] = 99.0
		desktop.queue_redraw()
		await _wait_for_requested_textures()
		var reveal_results: Array = desktop.summon_receipt.get("results", [])
		if not reveal_results.is_empty():
			var reveal_unit_id := str(reveal_results[0].get("id", ""))
			var reveal_portrait: Texture2D = desktop._unit_portrait(reveal_unit_id)
			var reveal_portrait_image: Image = reveal_portrait.get_image() if reveal_portrait != null else null
			_check(reveal_portrait != desktop.TEX_CARD_FACE
					and reveal_portrait_image != null and not reveal_portrait_image.is_empty(),
					"Summon reveal portrait has loaded before the screenshot is captured")
		await _warm_page(2)
		await _capture("04-summon-one-pull-reveal")
		desktop.summon_phase = "idle"
		desktop.summon_receipt = {}
		desktop.summon_arrivals = {}

func _capture_summon_motion() -> void:
	_set_modal("summon")
	desktop.game.tokens = 220
	desktop.summon_banner = "verdant"
	desktop._apply_summon_portal_profile()
	await _wait_for_requested_textures()
	await _warm_page(6)
	var expected_mode: int = SubViewport.UPDATE_ONCE if motion_name == "reduced" else SubViewport.UPDATE_ALWAYS
	_check(desktop.summon_viewport != null
			and desktop.summon_viewport.render_target_update_mode == expected_mode,
			"Summon viewport uses the expected active update mode for %s motion" % motion_name)
	print("SUMMON_PORTAL_STATE mode=%s viewport_update=%d vortex_time=%.4f" % [
		motion_name,
		desktop.summon_viewport.render_target_update_mode if desktop.summon_viewport != null else -1,
		desktop.summon_vortex_time,
	])
	await _capture("07-summon-motion-before")
	var portal_before: Image = _capture_summon_portal_texture("summon-portal-before.png")
	var clock_before: float = float(desktop.summon_vortex_time)
	var wall_start: int = Time.get_ticks_msec()
	for frame in range(60):
		await process_frame
	await RenderingServer.frame_post_draw
	var elapsed_ms: int = Time.get_ticks_msec() - wall_start
	await _capture("07-summon-motion-after")
	var portal_after: Image = _capture_summon_portal_texture("summon-portal-after.png")
	var clock_delta: float = float(desktop.summon_vortex_time) - clock_before
	var portal_delta := _mean_visible_rgb_difference(portal_before, portal_after)
	print("SUMMON_PORTAL_MOTION mode=%s wall_ms=%d clock_delta=%.4f visible_rgb_diff=%.3f viewport_update=%d" % [
		motion_name,
		elapsed_ms,
		clock_delta,
		portal_delta,
		desktop.summon_viewport.render_target_update_mode if desktop.summon_viewport != null else -1,
	])
	if motion_name == "normal":
		_check(clock_delta > 0.12,
				"normal-motion Summon advances its shader/native portal clock while visible")
		_check(portal_delta > 8.0,
				"normal-motion portal viewport pixels visibly flow between runtime samples")
	else:
		_check(is_zero_approx(clock_delta),
				"reduced-motion Summon freezes the portal clock")
		_check(is_zero_approx(portal_delta),
				"reduced-motion portal viewport remains pixel-static between samples")

func _capture_summon_portal_texture(filename: String) -> Image:
	if desktop.summon_viewport == null or desktop.summon_viewport.get_texture() == null:
		_fail("Summon portal viewport texture is unavailable for %s" % filename)
		return null
	var image: Image = desktop.summon_viewport.get_texture().get_image()
	if image == null or image.is_empty():
		_fail("Summon portal viewport readback is empty for %s" % filename)
		return null
	var save_err: Error = image.save_png(out_dir.path_join(filename))
	if save_err != OK:
		_fail("failed to save Summon portal texture %s (%s)" % [filename, error_string(save_err)])
	return image

func _mean_visible_rgb_difference(first: Image, second: Image) -> float:
	if first == null or second == null or first.is_empty() or second.is_empty():
		return 0.0
	if first.get_size() != second.get_size():
		return 0.0
	var first_bytes := first.get_data()
	var second_bytes := second.get_data()
	var difference := 0.0
	var visible_channels := 0
	for offset in range(0, first_bytes.size(), 4):
		if first_bytes[offset + 3] <= 128 or second_bytes[offset + 3] <= 128:
			continue
		difference += absf(float(first_bytes[offset]) - float(second_bytes[offset]))
		difference += absf(float(first_bytes[offset + 1]) - float(second_bytes[offset + 1]))
		difference += absf(float(first_bytes[offset + 2]) - float(second_bytes[offset + 2]))
		visible_channels += 3
	return difference / maxf(1.0, float(visible_channels))

func _set_inventory_owner(unit_id: String, owned_relics: Array, equipped: Dictionary) -> void:
	desktop.game.artifacts_owned = owned_relics.duplicate()
	desktop.game.equipment = equipped.duplicate(true)
	desktop.game.upgrades.clear()
	desktop.inventory_relic_page = 0
	desktop.inventory_card_index = 0
	var cards: Array = desktop._inventory_cards()
	for index in range(cards.size()):
		if str(cards[index].get("id", "")) == unit_id:
			desktop.inventory_card_index = index
			break

func _inventory_banner_portrait_blue_variance(image: Image) -> float:
	if image == null or image.is_empty():
		return 0.0
	var scale_x := float(image.get_width()) / 1920.0
	var scale_y := float(image.get_height()) / 1080.0
	var portrait_rect: Rect2 = desktop.INVENTORY_SELECTED_PORTRAIT_RECT
	var page_offset: Vector2 = desktop.PAGE_CENTER_OFFSET
	var inset := 3.0
	var left := maxi(0, int(ceil((portrait_rect.position.x + page_offset.x) * scale_x + inset)))
	var top := maxi(0, int(ceil((portrait_rect.position.y + page_offset.y) * scale_y + inset)))
	var right := mini(image.get_width(), int(floor((portrait_rect.end.x + page_offset.x) * scale_x - inset)))
	var bottom := mini(image.get_height(), int(floor((portrait_rect.end.y + page_offset.y) * scale_y - inset)))
	var blue_sum := 0.0
	var blue_square_sum := 0.0
	var samples := 0
	for y in range(top, bottom):
		for x in range(left, right):
			var blue := image.get_pixel(x, y).b
			blue_sum += blue
			blue_square_sum += blue * blue
			samples += 1
	if samples == 0:
		return 0.0
	var mean := blue_sum / float(samples)
	return maxf(0.0, blue_square_sum / float(samples) - mean * mean)


func _capture_inventory() -> void:
	_set_modal("inventory")
	var starter_relics: Array = []
	for artifact in GAME.ARTIFACTS:
		if int(artifact.get("price", 0)) <= 0:
			starter_relics.append(str(artifact["id"]))
	_set_inventory_owner("wayfarer", starter_relics, {})
	await _warm_page(4)
	await _wait_for_requested_textures()
	await _capture("05-artifacts-few-owned-unequipped")

	var all_relics: Array = []
	for artifact in GAME.ARTIFACTS:
		all_relics.append(str(artifact["id"]))
	_set_inventory_owner("warden", all_relics, {})
	desktop.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	await _wait_for_requested_textures()
	await _capture("05-artifacts-many-owned-unequipped")
	var warden_banner_image: Image = root.get_texture().get_image()
	var warden_banner_variance := _inventory_banner_portrait_blue_variance(warden_banner_image)
	if warden_banner_variance <= 0.0025:
		_fail("inventory Warden banner portrait lacks source-art detail (blue variance %.5f)" % warden_banner_variance)
	var twelfth_relic_id := str(all_relics[mini(int(desktop.INVENTORY_PAGE_SIZE) - 1, all_relics.size() - 1)])
	var focus_targets: Array[Dictionary] = desktop._inventory_keyboard_focus_targets()
	var twelfth_equip_focus_index := -1
	for focus_index in range(focus_targets.size()):
		if str(focus_targets[focus_index].get("id", "")) == "equip:" + twelfth_relic_id:
			twelfth_equip_focus_index = focus_index
			break
	_check(twelfth_equip_focus_index >= 0,
			"the twelfth visible relic exposes an Equip focus target")
	if twelfth_equip_focus_index >= 0:
		desktop.inventory_keyboard_focus = true
		desktop.inventory_focus_index = twelfth_equip_focus_index
		await _capture("05-artifacts-twelfth-card-equip-keyboard-focus")
		desktop.inventory_keyboard_focus = false
		desktop.inventory_focus_index = 0
	_set_inventory_owner("warden", all_relics, {"ash_blade": "warden", "ward_plate": "warden"})
	await _capture("05-artifacts-selected-card-equipped-set-progress")
	_set_inventory_owner("warden", all_relics, {"ash_blade": "scout"})
	await _capture("05-artifacts-selected-card-unequipped")

	var final_inventory_page: int = int(desktop._inventory_page_count(all_relics.size())) - 1
	var final_page_start: int = final_inventory_page * int(desktop.INVENTORY_PAGE_SIZE)
	var final_page_items: int = mini(int(desktop.INVENTORY_PAGE_SIZE), all_relics.size() - final_page_start)
	_check(all_relics.size() == 73 and final_inventory_page == 6 and final_page_items == 1,
			"73-owned fixture reaches a seventh page with its final relic visible")
	desktop.inventory_relic_page = final_inventory_page
	desktop.queue_redraw()
	await _wait_for_requested_textures()
	await _capture("05-artifacts-final-page")
	desktop.inventory_relic_page = 0

func _capture_market_and_store() -> void:
	# Inventory runs immediately beforehand in the full suite and intentionally
	# owns every relic. Reset only the Shop fixture so these states still exercise
	# an unowned market offer, rather than an owned item at zero coins.
	desktop.game.artifacts_owned = desktop.game._starter_artifacts()
	desktop.game.equipment.clear()
	desktop.game.upgrades.clear()
	desktop.game.tokens = 220
	_set_modal("shop")
	desktop.shop_tab = "relics"
	desktop.shop_page = 0
	desktop.game.coins = 0
	desktop.coin_shown = 0.0
	await _warm_page(7)
	await _capture("06-market-relics-insufficient-funds")
	desktop.game.coins = 1250
	desktop.coin_shown = 1250.0
	await _capture("06-market-relics-affordable")
	desktop.shop_tab = "tokens"
	desktop.game.coins = 0
	desktop.coin_shown = 0.0
	desktop._viewport_sync_key = ""
	desktop._sync_viewport_updates()
	await _capture("06-market-tokens-insufficient-funds")
	desktop.game.coins = 1250
	desktop.coin_shown = 1250.0
	await _capture("06-market-tokens-affordable")
	_set_modal("store")
	desktop.game.coins = 800
	desktop.coin_shown = 800.0
	await _warm_page(4)
	await _capture("06-shop-daily-weekly-supplies-modal")

func _capture_town_and_arena() -> void:
	desktop.town_tab = 0
	_set_modal("town")
	await _warm_page(4)
	await _capture("07-town-services")
	desktop.town_tab = 1
	desktop._viewport_sync_key = ""
	desktop._ensure_page_viewport("town")
	desktop._sync_viewport_updates()
	await _warm_page(5)
	await _capture("07-town-records")
	desktop.town_tab = 2
	desktop.game.coins = 2500
	desktop.game.faction_levels = {"fire": GAME.FACTION_MAX_LEVEL, "frost": 2, "lightning": 0, "poison": 1}
	desktop._viewport_sync_key = ""
	desktop._sync_viewport_updates()
	await _capture("07-town-factions-one-at-cap")
	_set_modal("arena")
	desktop.game.coins = 1250
	await _warm_page(6)
	await _capture("07-arena-bout-selection")

func _set_sparring_state(unlocked: int, slot_zero_unit: String = "", ends_at: float = 0.0, slot_one_unit: String = "") -> void:
	desktop.game.sparring_unlocked = unlocked
	desktop.game._ensure_sparring()
	desktop.game.sparring_slots[0] = {"unit": slot_zero_unit, "ends_at": ends_at}
	if desktop.game.sparring_slots.size() > 1:
		desktop.game.sparring_slots[1] = {"unit": slot_one_unit, "ends_at": 0.0}
	for i in range(GAME.SPARRING_SLOT_COSTS.size()):
		desktop.sparring_ready_seen[i] = desktop.game.sparring_ready(i)
	desktop.sparring_info = -1
	desktop.sparring_pick = -1
	desktop.sparring_picker_page = 0
	desktop.sparring_info_keyboard_focus = false
	desktop.sparring_picker_keyboard_focus = false

func _capture_sparring() -> void:
	_set_modal("sparring")
	desktop.game.coins = 2500
	_set_sparring_state(1)
	await _warm_page(5)
	await _capture("08-sparring-locked-and-empty-slots")
	desktop.sparring_info = 1
	await _capture("08-sparring-locked-slot-details")
	desktop.sparring_info = 0
	await _capture("08-sparring-empty-slot-details")
	desktop.sparring_info = -1
	var now := Time.get_unix_time_from_system()
	_set_sparring_state(2, "warden", now + GAME.SPARRING_DURATION - 12.0, "scout")
	await _capture("08-sparring-drilling")
	_set_sparring_state(2, "warden", now - 1.0, "scout")
	await _capture("08-sparring-ready")
	desktop.sparring_pick = 1
	await _warm_page(3)
	await _capture("08-sparring-full-roster-picker-busy-unit")
	desktop.sparring_pick = -1

func _capture_battle_field_state() -> void:
	_set_modal("battle")
	desktop.stage_index = 0
	desktop.battle_arena_tier = -1
	desktop.battle_dungeon_id = ""
	desktop.battle_dungeon_floor = -1
	if not desktop.battle.start(desktop.game, 0):
		_fail("battle fixture failed to start")
		return
	desktop._reset_battle_reward()
	desktop.game.rng.seed = SEED
	desktop.battle.rng = desktop.game.rng
	desktop.battle.selected = -1
	desktop.results_open = false
	desktop.battle_guide_open = false
	desktop.history_open = false
	desktop.confirm_retreat = false
	desktop.queue_redraw()
	await _warm_page(5)
	await _capture("09-battle-idle")
	var player_slots: Array = desktop.battle.alive_player_slots()
	var enemy_slots: Array = desktop.battle.alive_enemy_slots()
	if player_slots.is_empty() or enemy_slots.is_empty():
		_fail("battle fixture has no live slots")
		return
	var player_slot := int(player_slots[0])
	var enemy_slot := int(enemy_slots[0])
	desktop.battle_keyboard_focus = true
	desktop.battle_keyboard_focus_side = "player"
	desktop.battle_keyboard_focus_slot = player_slot
	await _capture("09-battle-keyboard-attacker-focus")
	desktop.battle_keyboard_focus = false
	desktop.battle_keyboard_focus_slot = -1
	desktop.battle.select_player(player_slot)
	await _capture("09-battle-selected-attacker")
	desktop.battle_keyboard_focus = true
	desktop.battle_keyboard_focus_side = "enemy"
	desktop.battle_keyboard_focus_slot = enemy_slot
	await _capture("09-battle-keyboard-target-focus")
	desktop.battle_keyboard_focus = false
	desktop.battle_keyboard_focus_slot = -1
	var target_page_rect: Rect2 = desktop._battle_slot_rect("enemy", enemy_slot)
	var target_screen: Vector2 = target_page_rect.get_center() + desktop.PAGE_CENTER_OFFSET
	_move_pointer_to_logical(target_screen)
	await _capture("09-battle-selected-attacker-aiming-at-target")
	desktop.battle.clear_selection()
	var target: Dictionary = desktop.battle.enemy_card(enemy_slot)
	if not target.is_empty():
		var effects: Dictionary = target.get("effects", {})
		effects["poison"] = 2
		effects["frost"] = 1
		target["effects"] = effects
	await _capture("09-battle-status-effects")

func _move_pointer_to_logical(point: Vector2) -> void:
	# InputEvent coordinates are in the actual output window. With canvas_items
	# stretch this maps back to the 1920x1080 authored canvas used by hit tests.
	var output_size: Vector2i = root.size
	var factor_x := float(output_size.x) / float(maxi(1, expected_design_size.x))
	var factor_y := float(output_size.y) / float(maxi(1, expected_design_size.y))
	var event := InputEventMouseMotion.new()
	event.position = Vector2(point.x * factor_x, point.y * factor_y)
	event.global_position = event.position
	Input.parse_input_event(event)
	await process_frame

func _capture_battle() -> void:
	await _capture_battle_field_state()
	if desktop.battle.result == "":
		desktop.battle.result = "victory"
	desktop.battle_reward = 120
	desktop.battle_reward_pending = false
	desktop.results_open = true
	desktop.results_victory = true
	desktop.results_t = 1.0
	desktop.results_reduced_settled = true
	desktop.results_keyboard_focus = false
	desktop.results_reward_audio_played = true
	await _capture("09-battle-victory-results-settled")
	for card in desktop.battle.player_roster:
		card["strength"] = 0
	desktop.battle.result = "defeat"
	desktop.results_victory = false
	desktop.results_open = true
	desktop.results_t = 1.0
	desktop.results_reduced_settled = true
	await _capture("09-battle-defeat-results-settled")
	desktop.results_open = false
	desktop.battle.result = "victory"
	desktop.battle_reward = 120
	desktop.battle_reward_pending = true
	await _capture("09-battle-reward-save-pending")

func _capture_overlays() -> void:
	_set_modal("")
	desktop.more_menu_open = true
	await _capture("10-more-menu-open")
	desktop.more_menu_open = false
	desktop.audio_settings_open = true
	desktop.audio_keyboard_focus = true
	desktop.audio_focus_index = desktop.AUDIO_FOCUS_MUSIC
	await _capture("10-audio-settings-open")
	desktop.audio_settings_open = false
	desktop.audio_keyboard_focus = false
	await _capture_battle_field_state()
	desktop.battle_guide_open = true
	await _capture("10-battle-field-guide")
	desktop.battle_guide_open = false
	desktop.confirm_retreat = true
	desktop.pending_route = "campaign"
	desktop.retreat_keyboard_focus = true
	desktop.retreat_focus_index = desktop.RETREAT_FOCUS_STAY
	await _capture("10-battle-retreat-confirmation")

func _capture_high_risk() -> void:
	await _capture_opening_and_world()
	_set_modal("campaign")
	_reset_campaign_fixture({"city_entry": true})
	desktop.campaign_selected_biome = 0
	desktop.campaign_selected_stage = 1
	desktop.campaign_biome_open = true
	await _warm_page(3)
	await _capture("02-campaign-selected-route")
	_reset_campaign_fixture()
	desktop.campaign_biome_open = false
	await _capture("02-campaign-overview")
	_set_modal("summon")
	desktop.game.tokens = 220
	await _capture_summon_idle("verdant", "verdant", 3)
	desktop.game.rng.seed = SEED
	desktop.game.tokens = 220
	desktop._start_summon(1)
	if motion_name == "normal":
		desktop.summon_phase = "reveal"
		desktop.fx.clear_float_text(desktop._summon_spend_copy())
		desktop.summon_reveal_i = 1
		desktop.summon_arrivals = {0: 0.24}
	await _capture("04-summon-reveal")
	_set_modal("sparring")
	desktop.game.coins = 2500
	var now := Time.get_unix_time_from_system()
	_set_sparring_state(2, "warden", now + GAME.SPARRING_DURATION - 12.0, "scout")
	await _warm_page(3)
	await _capture("08-sparring-drilling")
	_set_sparring_state(2, "warden", now - 1.0, "scout")
	await _capture("08-sparring-ready")
	desktop.sparring_pick = 1
	await _capture("08-sparring-picker")
	await _capture_battle_field_state()
	desktop.battle.result = "victory"
	desktop.battle_reward = 120
	desktop.results_open = true
	desktop.results_victory = true
	desktop.results_t = 1.0
	desktop.results_reduced_settled = true
	desktop.results_reward_audio_played = true
	await _capture("09-battle-victory-results")
	for card in desktop.battle.player_roster:
		card["strength"] = 0
	desktop.battle.result = "defeat"
	desktop.results_victory = false
	await _capture("09-battle-defeat-results")
	desktop.results_open = false
	desktop.battle.result = "victory"
	desktop.battle_reward_pending = true
	await _capture("09-battle-save-pending")
