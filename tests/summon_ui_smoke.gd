extends SceneTree

var failures := 0
const GAME = preload("res://scripts/game_state.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var desktop = load("res://scenes/desktop.tscn").instantiate()
	root.add_child(desktop)
	await process_frame
	desktop.game = GAME.new()
	desktop.game.save_path = "user://deck_of_doom_summon_ui_test.json"
	desktop.fx.game = desktop.game
	desktop.opening_intro_active = false
	desktop.opening_intro_closing = false
	desktop.transitions_enabled = false
	_check(desktop.summon_viewport == null and desktop.battle_arena == null
			and desktop.town_viewport == null and desktop.arena_viewport == null
			and desktop.shop_showcases.is_empty(),
			"page-only 3D viewports are absent from the startup path")
	# First entry constructs the portal and activates only its render target.
	desktop._desktop_click(desktop._nav_rect(2).get_center())
	_check(desktop.modal == "summon", "nav opens the summon rite")
	_check(desktop.summon_viewport != null and desktop.summon_gate != null,
			"summon gate builds on first visit")
	_check(desktop.summon_viewport.get_child_count() >= 2, "gate viewport contains gate and camera")
	_check(desktop.summon_viewport.render_target_update_mode == SubViewport.UPDATE_ALWAYS,
			"only the active animated summon portal renders continuously")
	# Portal scene: rarity-specific matte GLB arch, shader vortex, camera, light, motes.
	var arch_found := false
	var disc_found := false
	var vortex_disc: MeshInstance3D = null
	for child in desktop.summon_gate.get_children():
		if child is Node3D and str(child.name) == "PortalArch":
			arch_found = true
		if child is MeshInstance3D and str(child.name) == "VortexDisc" and child.material_override is ShaderMaterial:
			disc_found = true
			vortex_disc = child as MeshInstance3D
	_check(arch_found, "rarity-specific GLB portal base instantiates in the gate")
	_check(disc_found, "vortex disc carries the separate portal shader")
	_check(desktop.summon_portal_arch_rarity == "uncommon"
			and desktop.summon_portal_arch != null
			and _portal_base_mesh_count(desktop.summon_portal_arch) == 4
			and _portal_base_is_matte(desktop.summon_portal_arch),
			"default Verdant base maps to Uncommon, stays matte, and uses four material batches")
	var arch_parts_are_spatially_separated := false
	var arch_fills_the_gate := false
	if desktop.summon_portal_arch != null:
		var left_shaft := desktop.summon_portal_arch.find_child("PillarShaftL", true, false) as Node3D
		var right_shaft := desktop.summon_portal_arch.find_child("PillarShaftR", true, false) as Node3D
		var keystone := desktop.summon_portal_arch.find_child("Keystone", true, false) as Node3D
		var arch_bounds: AABB = desktop._node_bounds(desktop.summon_portal_arch)
		arch_parts_are_spatially_separated = left_shaft != null and right_shaft != null \
				and keystone != null and left_shaft.global_position.x < -1.0 \
				and right_shaft.global_position.x > 1.0 \
				and right_shaft.global_position.x - left_shaft.global_position.x > 2.0 \
				and keystone.global_position.y > 2.0
		arch_fills_the_gate = arch_bounds.size.x > 3.0 \
				and arch_bounds.size.y >= 3.55 and arch_bounds.size.y <= 3.65
	_check(arch_parts_are_spatially_separated and arch_fills_the_gate,
			"portal GLB places its pillars, raised keystone, and frame across the aperture instead of stacking all meshes at the origin")
	var portal_face_layers_aligned := false
	if vortex_disc != null and desktop.summon_portal_arch != null:
		var authored_inner_ring := desktop.summon_portal_arch.find_child("InnerRing", true, false) as Node3D
		portal_face_layers_aligned = is_equal_approx(vortex_disc.position.y, desktop.SUMMON_PORTAL_CENTER_Y) \
				and authored_inner_ring != null \
				and absf(authored_inner_ring.global_position.y - desktop.SUMMON_PORTAL_CENTER_Y) < 0.05
		for ring_node in desktop.summon_portal_ring_nodes:
			if absf(ring_node.rotation.x) > 1.0:
				portal_face_layers_aligned = portal_face_layers_aligned \
						and ring_node.position.z > vortex_disc.position.z
	_check(portal_face_layers_aligned,
			"vortex, authored rim, and luminous orbit rings align at the camera-facing aperture")
	var camera_focus_y: float = desktop.summon_camera.position.y \
			- tan(deg_to_rad(-desktop.summon_camera.rotation_degrees.x)) * desktop.summon_camera.position.z
	_check(absf(camera_focus_y - desktop.SUMMON_PORTAL_CENTER_Y) < 0.02,
			"the pitched Summon camera axis meets the aperture center beneath the 2D face overlay")
	var portal_face_clear := false
	var portal_scale_ok := false
	var core_aperture_ok := false
	var core_translucent := false
	var core_material_is_tinted := false
	if vortex_disc != null and desktop.summon_portal_arch != null and desktop.summon_portal_core != null:
		var arch_bounds: AABB = desktop._node_bounds(desktop.summon_portal_arch)
		var disc_mesh := vortex_disc.mesh as CylinderMesh
		var core_bounds: AABB = desktop._node_bounds(desktop.summon_portal_core)
		var core_extent := maxf(core_bounds.size.x, maxf(core_bounds.size.y, core_bounds.size.z))
		portal_face_clear = vortex_disc.global_position.z > arch_bounds.end.z \
				and desktop.summon_portal_core.global_position.z > vortex_disc.global_position.z
		portal_scale_ok = disc_mesh != null \
				and is_equal_approx(disc_mesh.top_radius, desktop.SUMMON_VORTEX_RADIUS)
		core_aperture_ok = core_extent <= desktop.SUMMON_CORE_MAX_EXTENT + 0.01 \
				and disc_mesh != null and core_extent / (disc_mesh.top_radius * 2.0) <= 0.30
		for core_part in desktop.summon_portal_core.find_children("*", "MeshInstance3D", true, false):
			if str(core_part.name).to_lower() == "core":
				var core_material := core_part.material_override as StandardMaterial3D
				core_translucent = core_material != null \
						and core_material.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA \
						and core_material.albedo_color.a < 0.5
				var core_tint := core_material.albedo_color if core_material != null else Color.WHITE
				var tint_spread := maxf(core_tint.r, maxf(core_tint.g, core_tint.b)) \
						- minf(core_tint.r, minf(core_tint.g, core_tint.b))
				core_material_is_tinted = core_material != null and tint_spread > 0.18 \
						and core_material.emission_energy_multiplier <= 0.78
	_check(portal_face_clear, "vortex face and emissive core sit in front of the arch instead of being occluded")
	_check(portal_scale_ok, "vortex disc uses the authored readable portal-aperture radius")
	_check(core_aperture_ok, "the focal core stays small enough to leave the vortex aperture readable")
	_check(core_translucent and core_material_is_tinted,
			"the portal core is a low-energy tier-tinted lens that leaves the vortex visible instead of reading as a white bulb")
	var shadow_image: Image = desktop.SUMMON_CONTACT_SHADOW.get_image()
	var shadow_mask_ok := shadow_image != null and shadow_image.get_width() == 512 \
			and shadow_image.get_height() == 256
	if shadow_mask_ok:
		shadow_mask_ok = shadow_image.get_pixel(256, 128).a > 0.20 \
				and shadow_image.get_pixel(0, 0).a < 0.01
	var contact_shadow_rect: Rect2 = desktop._summon_contact_shadow_rect(Vector2(1050, 545))
	var pity_dial_rect := Rect2(1050 - 78, 754 - 78, 156, 156)
	_check(shadow_mask_ok, "generated contact-shadow mask is bounded RGBA with transparent corners")
	_check(contact_shadow_rect == Rect2(830, 609, 440, 64)
			and not contact_shadow_rect.intersects(pity_dial_rect),
			"static contact shadow sits below the gate without obscuring the pity dial")
	_check(desktop.summon_camera != null and desktop.summon_viewport.get_camera_3d() == desktop.summon_camera, "portal camera is active in the viewport")
	_check(desktop.summon_portal_light != null and desktop.summon_motes != null, "phase light and rune motes build")
	var portal_shadow_budget_used := int(desktop._fallback_shadow_lights_used)
	if desktop.native_light_rig != null:
		portal_shadow_budget_used = int(desktop.native_light_rig.shadow_lights_used())
	var fill_lights_unshadowed := true
	for fill_light in desktop.summon_portal_fill_lights:
		fill_lights_unshadowed = fill_lights_unshadowed and not fill_light.shadow_enabled
	_check(desktop.summon_portal_key_light != null
			and desktop.summon_portal_key_light.shadow_enabled
			and not desktop.summon_portal_light.shadow_enabled
			and fill_lights_unshadowed and portal_shadow_budget_used == 1,
			"one bounded key casts a shadow while portal core/rim fills remain unshadowed")
	if desktop.summon_portal_key_light != null:
		_check(desktop.summon_portal_key_light.directional_shadow_mode == DirectionalLight3D.SHADOW_ORTHOGONAL
				and is_equal_approx(desktop.summon_portal_key_light.directional_shadow_max_distance,
					desktop.PREVIEW_DIRECTIONAL_SHADOW_MAX_DISTANCE)
				and is_equal_approx(desktop.summon_portal_key_light.shadow_blur, desktop.PREVIEW_SHADOW_BLUR),
				"portal shadow key stays soft and bounded to its small viewport")
	_check(desktop.summon_sparks != null and desktop.summon_spark_material != null, "separate portal spark layer builds")
	_check(desktop.summon_portal_ring_nodes.size() == 4 and desktop.summon_portal_ring_materials.size() == 4,
			"four independent runic orbit meshes build")
	_check(desktop.summon_portal_anchor_nodes.size() == 12 and desktop.summon_portal_cap_nodes.size() == 4
			and desktop.summon_portal_fill_lights.size() == 2,
			"portal has tiered sigils, four keyed caps and two rim lights")
	var motifs: Dictionary = {}
	var ring_profiles: Dictionary = {}
	var portal_base_rarities: Dictionary = {}
	var expected_portal_motifs := {
		"verdant": "LeafCrest",
		"azure": "CrystalCrown",
		"violet": "VioletCrest",
		"rainbow": "CelestialCrown",
	}
	var previous_banner_rects: Array[Rect2] = []
	var banner_geometry_ok := true
	var banner_live_contracts_ok := true
	var tokens_before_banner_switch: int = desktop.game.tokens
	var coins_before_banner_switch: int = desktop.game.coins
	var summons_before_banner_switch: int = desktop.game.summon_count
	var owned_before_banner_switch: Array = desktop.game.owned.duplicate()
	var pity_before_banner_switch: Dictionary = desktop.game.banner_pity.duplicate(true)
	var history_before_banner_switch: Array = desktop.game.summon_history.duplicate(true)
	for banner_index in range(desktop.GAME_STATE.SUMMON_BANNERS.size()):
		var banner: Dictionary = desktop.GAME_STATE.SUMMON_BANNERS[banner_index]
		var banner_id := str(banner.get("id", ""))
		var featured_rarity := str(banner.get("featured", ""))
		portal_base_rarities[featured_rarity] = true
		var profile: Dictionary = desktop._summon_portal_profile(banner_id)
		motifs[str(profile.get("motif", ""))] = true
		var layout: Array = desktop._summon_ring_layout(banner_id)
		var first_ring: Dictionary = layout[0]
		var second_ring: Dictionary = layout[1]
		var second_rotation: Vector3 = second_ring.get("rotation", Vector3.ZERO)
		var third_ring: Dictionary = layout[2]
		var signature: String = "%.2f/%.2f/%.2f" % [float(first_ring["radius"]), second_rotation.y, float(third_ring["radius"])]
		ring_profiles[signature] = true
		var banner_rect: Rect2 = desktop._summon_banner_rect(banner_index)
		var visible_banner_rect := Rect2(banner_rect.position + desktop.PAGE_CENTER_OFFSET, banner_rect.size)
		banner_geometry_ok = banner_geometry_ok and visible_banner_rect.position.x >= 0.0 \
				and visible_banner_rect.end.x <= 1920.0 and visible_banner_rect.position.y >= 96.0 \
				and visible_banner_rect.end.y < desktop._nav_rect(0).position.y \
				and desktop._is_interactive(visible_banner_rect.get_center())
		for prior_rect in previous_banner_rects:
			banner_geometry_ok = banner_geometry_ok and not banner_rect.intersects(prior_rect)
		previous_banner_rects.append(banner_rect)
		_page_click(desktop, banner_rect.get_center())
		banner_live_contracts_ok = banner_live_contracts_ok and desktop.summon_banner == banner_id
		desktop._update_summon_portal(0.0)
		_check(desktop.summon_portal_profile_id == banner_id, "%s applies its own portal profile" % banner_id)
		var portal_motif_name := str(expected_portal_motifs.get(banner_id, ""))
		var portal_motif_node: Node = null
		if desktop.summon_portal_arch != null:
			portal_motif_node = desktop.summon_portal_arch.find_child(portal_motif_name, true, false)
		_check(desktop.summon_portal_arch_rarity == featured_rarity
				and portal_motif_node != null
				and _portal_base_mesh_count(desktop.summon_portal_arch) == 4
				and _portal_base_is_matte(desktop.summon_portal_arch),
				"%s selects its featured-rarity matte base in four material batches" % banner_id)
		_check(is_equal_approx(float(desktop.summon_vortex_mat.get_shader_parameter("u_pattern")), float(profile["pattern"])),
				"%s drives a unique vortex pattern" % banner_id)
		var visible_anchor_count := 0
		for anchor in desktop.summon_portal_anchor_nodes:
			if anchor.visible:
				visible_anchor_count += 1
		_check(visible_anchor_count == int(profile["anchor_count"])
					and desktop.summon_motes.amount == int(profile["mote_amount"])
					and desktop.summon_sparks.amount == int(profile["spark_amount"]),
				"%s applies its own anchor and particle density" % banner_id)
		var live_rates: Dictionary = desktop.GAME_STATE.BANNER_RATES.get(banner_id, {})
		var banner_sections: Array = desktop._summon_pool_sections()
		var total_weight: int = 0
		var banner_rates_ok: bool = banner_sections.size() == desktop.GAME_STATE.RARITY_ORDER.size()
		for section_value in banner_sections:
			var section: Dictionary = section_value
			var rarity: String = str(section.get("rarity", ""))
			var weight: int = int(live_rates.get(rarity, -1))
			var pool_ids: Array = desktop.game._pool_for_rarity(rarity)
			var pool_size: int = pool_ids.size()
			total_weight += weight
			banner_rates_ok = banner_rates_ok and int(section.get("weight", -2)) == weight \
					and int(section.get("pool", []).size()) == pool_size
			var expected_each: float = float(weight) / float(maxi(1, pool_size))
			banner_rates_ok = banner_rates_ok and abs(float(section.get("each", -1.0)) - expected_each) < 0.0001
		banner_live_contracts_ok = banner_live_contracts_ok and banner_rates_ok and total_weight == 100
		var selected_banner: Dictionary = desktop.game.banner_by_id(banner_id)
		var featured_rank: int = desktop.GAME_STATE.RARITY_ORDER.find(str(selected_banner.get("featured", "")))
		var previews: Array = desktop._summon_featured_preview_units(selected_banner)
		var previews_match_featured := previews.size() == 2 and featured_rank >= 0
		for preview_value in previews:
			var preview: Dictionary = preview_value
			var preview_rank: int = desktop.GAME_STATE.RARITY_ORDER.find(str(preview.get("rarity", "")))
			previews_match_featured = previews_match_featured and preview_rank >= featured_rank
		var guarantee_line := "FEATURED %s  ·  GUARANTEED %s" % [
				str(selected_banner.get("featured", "")).to_upper(),
				str(selected_banner.get("guarantee", "")).to_upper()]
		var pity_line := "PITY %d / %d" % [int(desktop.game.banner_pity.get(banner_id, 0)), int(selected_banner.get("pity", 0))]
		var cost_line := "%d TOK / PULL" % int(selected_banner.get("cost", 0))
		var text_labels_fit: bool = desktop.SANS.get_string_size(guarantee_line, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x <= 294.0 \
				and desktop.SANS.get_string_size(pity_line, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x <= 140.0 \
				and desktop.SANS.get_string_size(cost_line, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x <= 152.0
		banner_live_contracts_ok = banner_live_contracts_ok and previews_match_featured \
				and int(selected_banner.get("pity", 0)) > 0 and int(selected_banner.get("cost", 0)) > 0 \
				and text_labels_fit
	_check(banner_geometry_ok, "four tier tabs have disjoint visible hit geometry between the header and footer")
	_check(banner_live_contracts_ok, "every banner tab presents live rates, previews, pity, and costs within its label wells")
	_check(desktop.game.tokens == tokens_before_banner_switch and desktop.game.coins == coins_before_banner_switch
			and desktop.game.summon_count == summons_before_banner_switch
			and desktop.game.owned == owned_before_banner_switch
			and desktop.game.banner_pity == pity_before_banner_switch
			and desktop.game.summon_history == history_before_banner_switch,
			"switching tier tabs changes presentation only, never saved summon state")
	_check(motifs.size() == 4 and ring_profiles.size() == 4, "four banners produce four distinct motif and orbit profiles")
	_check(portal_base_rarities.size() == 4
			and portal_base_rarities.has("uncommon") and portal_base_rarities.has("rare")
			and portal_base_rarities.has("epic") and portal_base_rarities.has("legendary")
			and not portal_base_rarities.has("common"),
			"four portal bases map to the existing featured rarities without adding or relabeling a game tier")
	var chamber_paths: Dictionary = {}
	var chamber_assets_exist := true
	for banner in desktop.GAME_STATE.SUMMON_BANNERS:
		var banner_id := str(banner.get("id", ""))
		var chamber_path := str(desktop.SUMMON_CHAMBER_PATHS.get(banner_id, ""))
		chamber_paths[chamber_path] = true
		chamber_assets_exist = chamber_assets_exist and ResourceLoader.exists(chamber_path)
	_check(chamber_paths.size() == 4 and chamber_assets_exist, "each live banner has a separate existing chamber view")
	# A static reduced-motion viewport must render again when the player changes
	# tier, otherwise its old banner's 3D material remains on screen.
	desktop.game.reduced_motion = true
	desktop._viewport_sync_key = ""
	desktop._sync_viewport_updates()
	# Simulate the renderer having consumed its one-shot update before the click.
	desktop.summon_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_page_click(desktop, desktop._summon_banner_rect(1).get_center())
	desktop._process(0.016)
	var azure_inner := Color(str(desktop._summon_portal_profile("azure").get("inner", "95e7ff")))
	var azure_vortex_colour: Color = desktop.summon_vortex_mat.get_shader_parameter("color_cold")
	_check(desktop.summon_banner == "azure" and desktop.summon_portal_profile_id == "azure"
			and desktop.summon_viewport.render_target_update_mode == SubViewport.UPDATE_ONCE
			and desktop._viewport_sync_key.ends_with("|azure/idle")
			and azure_vortex_colour.is_equal_approx(azure_inner),
			"changing summon tiers in reduced motion reapplies the shader profile and rearms its static viewport")
	desktop.game.reduced_motion = false
	_page_click(desktop, desktop._summon_banner_rect(0).get_center())
	desktop._process(0.016)
	_check(desktop.summon_banner == "verdant", "the Verdant tab restores the default rite")
	# Routing from the five-item navigation; campaign is a world-map destination.
	_check(desktop.NAV_ITEMS.size() == 5, "five persistent navigation destinations")
	# Rarity vault: one section per tier, live weights, live pools,
	# per-card chance = weight / pool (the roll is uniform per tier).
	var sections: Array = desktop._summon_pool_sections()
	_check(sections.size() == desktop.GAME_STATE.RARITY_ORDER.size(), "vault has one section per rarity")
	var weights_ok := true
	var pools_ok := true
	var chances_ok := true
	for sec in sections:
		var rarity: String = str(sec["rarity"])
		var live_weight: int = int(desktop.GAME_STATE.BANNER_RATES[desktop.summon_banner].get(rarity, -1))
		weights_ok = weights_ok and int(sec["weight"]) == live_weight
		var pool_size: int = desktop.game._pool_for_rarity(rarity).size()
		pools_ok = pools_ok and int(sec["pool"].size()) == pool_size
		var expected := 0.0
		if pool_size > 0:
			expected = float(live_weight) / float(pool_size)
			chances_ok = chances_ok and abs(float(sec["each"]) - expected) < 0.0001
	_check(weights_ok, "section weights mirror the live banner rates")
	_check(pools_ok, "section pools mirror the live rarity pools")
	_check(chances_ok, "per-card chance equals weight over pool size")
	var pool_copy_fonts_ok: bool = desktop.SUMMON_POOL_CHANCE_FONT_SIZE >= 14 \
			and desktop.SUMMON_POOL_COUNT_FONT_SIZE >= 12 \
			and desktop.SUMMON_POOL_HINT_FONT_SIZE >= 12 \
			and desktop.SUMMON_POOL_SUMMARY_FONT_SIZE >= 12
	var chance_labels_fit := true
	for sec in sections:
		var chance_text: String = desktop._summon_card_chance_text(float(sec["each"]))
		var chance_width: float = desktop.SANS.get_string_size(
			chance_text, HORIZONTAL_ALIGNMENT_LEFT, -1, desktop.SUMMON_POOL_CHANCE_FONT_SIZE
		).x
		chance_labels_fit = chance_labels_fit and chance_width <= 68.0
	_check(pool_copy_fonts_ok, "drop odds, pool counts, and guidance meet the minimum design-copy sizes")
	_check(chance_labels_fit, "enlarged per-card odds fit below each pool portrait without clipping")
	var pool_header_geometry_ok: bool = desktop.SUMMON_POOL_WINDOW.encloses(desktop.SUMMON_POOL_ODDS_HEADER_RECT) \
			and desktop.SUMMON_POOL_WINDOW.encloses(desktop.SUMMON_POOL_HINT_HEADER_RECT) \
			and not desktop.SUMMON_POOL_ODDS_HEADER_RECT.intersects(desktop.SUMMON_POOL_HINT_HEADER_RECT) \
			and desktop.SUMMON_POOL_ODDS_HEADER_RECT.end.y <= 596.0 \
			and desktop.SUMMON_POOL_HINT_HEADER_RECT.end.y <= 596.0
	_check(pool_header_geometry_ok, "drop-rate title wells fit above the rarity shelves without overlap")
	# Pool details are a live-data modal and never alter summon state.
	_page_click(desktop, desktop.SUMMON_POOL_OPEN_RECT.get_center())
	_check(desktop.summon_pool_open, "drop-rate button opens the live pool window")
	_check(desktop._is_interactive(desktop.SUMMON_POOL_CLOSE_RECT.get_center() + desktop.PAGE_CENTER_OFFSET)
			and not desktop._is_interactive(desktop.SUMMON_POOL_WINDOW.get_center() + desktop.PAGE_CENTER_OFFSET),
			"pool exposes its close target without advertising blank panel space")
	_check(desktop.SUMMON_POOL_WINDOW.encloses(desktop.SUMMON_POOL_KEYBOARD_HINT_RECT)
			and not desktop.SUMMON_POOL_KEYBOARD_HINT_RECT.intersects(Rect2(200, 566, 1780, 242)),
			"pool keyboard guidance fits below its rarity shelves")
	_check(desktop._is_interactive(desktop._nav_rect(1).get_center()),
			"persistent footer remains interactive outside the pool veil")
	_page_click(desktop, desktop.SUMMON_POOL_CLOSE_RECT.get_center())
	_check(not desktop.summon_pool_open, "pool close button dismisses the window")
	_page_click(desktop, desktop.SUMMON_POOL_OPEN_RECT.get_center())
	var pool_hotkey := InputEventKey.new()
	pool_hotkey.keycode = KEY_2
	pool_hotkey.pressed = true
	desktop._unhandled_key_input(pool_hotkey)
	_check(desktop.summon_pool_open and desktop.modal == "summon",
			"open pool window consumes page hotkeys without navigating underneath")
	desktop._desktop_click(desktop._nav_rect(1).get_center())
	_check(not desktop.summon_pool_open and desktop.modal == "deck",
			"visible footer navigation remains routable outside the pool veil")
	desktop._desktop_click(desktop._nav_rect(2).get_center())
	_check(desktop.modal == "summon", "footer returns to the summon rite")
	_page_click(desktop, desktop.SUMMON_POOL_OPEN_RECT.get_center())
	var pool_tab := InputEventKey.new()
	pool_tab.keycode = KEY_TAB
	pool_tab.pressed = true
	desktop._unhandled_key_input(pool_tab)
	_check(desktop.summon_pool_keyboard_focus,
			"Tab shows keyboard focus on the pool window's Close action")
	var pool_enter := InputEventKey.new()
	pool_enter.keycode = KEY_ENTER
	pool_enter.pressed = true
	desktop._unhandled_key_input(pool_enter)
	_check(not desktop.summon_pool_open and not desktop.summon_pool_keyboard_focus,
			"Enter activates the focused pool Close action")
	_page_click(desktop, desktop.SUMMON_POOL_OPEN_RECT.get_center())
	var pool_escape := InputEventKey.new()
	pool_escape.keycode = KEY_ESCAPE
	pool_escape.pressed = true
	desktop._unhandled_key_input(pool_escape)
	_check(not desktop.summon_pool_open, "Escape dismisses the drop-rate window")
	# Insufficient tokens: notice only, no commit.
	desktop.game.tokens = 0
	_page_click(desktop, Vector2(930, 860))
	_check(desktop.notice != "" and desktop.summon_phase == "idle" and desktop.game.summon_count == 0, "insufficient funds refuses the rite")
	_check(desktop.fx._ping_life.is_empty(), "failed summon does not emit success feedback")
	var failed_spend_visible := false
	for label in desktop.fx._texts:
		if label.visible and label.text == "-10 TOKENS":
			failed_spend_visible = true
	_check(not failed_spend_visible, "failed summon does not show a token debit")
	# Exact funds: commit happens before the reveal phase begins.
	desktop.game.coins = 100
	desktop.game.tokens = 100
	_page_click(desktop, Vector2(930, 860))
	_check(desktop.game.summon_count == 1, "receipt commits during the channel phase")
	_check(desktop.summon_phase == "channel", "channel phase plays after commit")
	_check(desktop.summon_reveal_i == 0, "reveal has not started during channel")
	var summon_spend_visible := false
	for label in desktop.fx._texts:
		if label.visible and label.text == "-10 TOKENS":
			summon_spend_visible = true
	_check(summon_spend_visible, "a committed pull shows its exact token spend")
	# Advance the channel: camera dollies in, light ramps, vortex time advances.
	var cam_z_idle: float = desktop.summon_camera.position.z
	var vortex_t0: float = desktop.summon_vortex_time
	var portal_light_idle := float(desktop._summon_portal_profile().get("light_idle", 0.9))
	var portal_light_channel := float(desktop._summon_portal_profile().get("light_channel", 3.2))
	desktop._process(0.5)
	_check(desktop.summon_phase == "channel", "channel still plays halfway through")
	desktop._process(0.5)
	_check(desktop.summon_camera.position.z < cam_z_idle, "camera dollies toward the portal during the channel")
	var camera_focus_y_after_dolly: float = desktop.summon_camera.position.y \
			- tan(deg_to_rad(-desktop.summon_camera.rotation_degrees.x)) * desktop.summon_camera.position.z
	_check(absf(camera_focus_y_after_dolly - desktop.SUMMON_PORTAL_CENTER_Y) < 0.02,
			"the channel dolly keeps the aperture center on the camera axis")
	_check(desktop.summon_portal_light.light_energy > portal_light_idle + 0.1
			and desktop.summon_portal_light.light_energy < portal_light_channel,
			"portal light rises above its idle value without blowing past the tier's channel target")
	_check(desktop.summon_vortex_time > vortex_t0, "vortex time advances with the rite")
	_check(desktop.summon_phase == "reveal", "reveal follows the channel")
	_check(desktop.summon_shock_t == 0.0, "portal burst starts with the reveal")
	_check(desktop.summon_reveal_i >= 0 and desktop.summon_receipt.get("results", []).size() == 1, "reveal presents the committed receipt")
	_check(not desktop.SUMMON_RESULTS_KEYBOARD_HINT_RECT.intersects(desktop.SUMMON_REVEAL_CLOSE_RECT.grow(4.0))
			and not desktop.SUMMON_RESULTS_KEYBOARD_HINT_RECT.intersects(desktop._nav_rect(0)),
			"result keyboard guidance fits between the active action and persistent footer")
	_check(desktop._is_interactive(desktop.SUMMON_REVEAL_SKIP_RECT.get_center() + desktop.PAGE_CENTER_OFFSET)
			and desktop._is_interactive(desktop._nav_rect(1).get_center()),
			"reveal exposes its action while the visible footer remains interactive")
	desktop._desktop_click(Vector2(500, 400) + desktop.PAGE_CENTER_OFFSET)
	_check(desktop.summon_phase == "reveal" and desktop.modal == "summon",
			"page-body clicks cannot reach through the committed reveal overlay")
	# Keyboard focus and activation fast-forward the committed receipt without touching state.
	var coins_after_commit: int = desktop.game.coins
	var reveal_tab := InputEventKey.new()
	reveal_tab.keycode = KEY_TAB
	reveal_tab.pressed = true
	desktop._unhandled_key_input(reveal_tab)
	_check(desktop.summon_results_keyboard_focus
			and desktop._summon_reveal_action_rect() == desktop.SUMMON_REVEAL_SKIP_RECT,
			"Tab shows focus on the active Skip Reveal action")
	var reveal_enter := InputEventKey.new()
	reveal_enter.keycode = KEY_ENTER
	reveal_enter.pressed = true
	desktop._unhandled_key_input(reveal_enter)
	_check(desktop.summon_reveal_i == desktop.summon_receipt["results"].size()
			and desktop.summon_results_keyboard_focus
			and desktop._summon_reveal_action_rect() == desktop.SUMMON_REVEAL_CLOSE_RECT,
			"Enter fast-forwards the receipt and carries focus to Close")
	_check(desktop.summon_arrivals.size() == desktop.summon_receipt["results"].size(), "skip stamps every card arrival")
	var all_settled := true
	for key in desktop.summon_arrivals:
		if float(desktop.summon_arrivals[key]) < 99.0:
			all_settled = true and false
	_check(all_settled, "skipped cards land instantly")
	_check(desktop.game.coins == coins_after_commit and desktop.game.summon_count == 1, "skipping never re-rolls or refunds")
	desktop._unhandled_key_input(reveal_enter)
	_check(desktop.summon_phase == "idle" and not desktop.summon_results_keyboard_focus,
			"Enter closes a focused, completed reveal")
	_check(desktop.summon_arrivals.is_empty(), "close clears arrival state")
	_check(desktop.summon_shock_t >= desktop.SUMMON_SHOCK_TIME, "burst parked after close")
	# Reduced motion: instant reveal, no flash or travelling UI ring.
	desktop.fx.clear_all()
	desktop.game.reduced_motion = true
	desktop.game.coins = 100
	_page_click(desktop, Vector2(930, 860))
	_check(desktop.summon_phase == "reveal" and desktop.summon_reveal_i == desktop.summon_receipt["results"].size(), "reduced motion reveals instantly")
	_check(desktop.fx._ping_life.is_empty(), "reduced motion suppresses summon button pings")
	var reduced_spend_static := false
	for label in desktop.fx._texts:
		if label.visible and label.text == "-10 TOKENS" and label.rise == 0.0 and not label.pop:
			reduced_spend_static = true
	_check(reduced_spend_static, "reduced motion keeps the spend cue static")
	_check(desktop.summon_flash == 0.0, "reduced motion skips the flash")
	_check(desktop.summon_shock_t >= desktop.SUMMON_SHOCK_TIME, "reduced motion skips the burst")
	_check(desktop.summon_arrivals.size() == desktop.summon_receipt["results"].size(), "reduced motion lands cards instantly")
	_check(float(desktop.summon_arrivals[0]) >= 99.0, "reduced arrivals fully settled")
	# Rarity-arranged reveal: a ten-pull reveals common-first, legend-last,
	# grouped into rarity rows, with every receipt index shown exactly once.
	_page_click(desktop, Vector2(1090, 894))
	desktop.game.tokens = 1000
	_page_click(desktop, Vector2(1170, 860))
	_check(desktop.summon_phase == "reveal" and desktop.summon_reveal_i == 10, "reduced ten-pull reveals all ten")
	var seq10: Array = desktop._reveal_sequence()
	_check(seq10.size() == 10, "reveal sequence covers the ten-pull")
	var seen: Dictionary = {}
	var permutation := true
	for idx in seq10:
		if int(idx) < 0 or int(idx) >= 10 or seen.has(int(idx)):
			permutation = false
		seen[int(idx)] = true
	_check(permutation, "sequence is a permutation of the receipt")
	var prev_rank := -1
	var prev_idx := -1
	var ordered := true
	var stable := true
	for idx in seq10:
		var uid: String = str(desktop.summon_receipt["results"][int(idx)].get("id", ""))
		var rank: int = desktop.GAME_STATE.RARITY_ORDER.find(str(desktop.game.unit_by_id(uid).get("rarity", "common")))
		if rank < prev_rank:
			ordered = false
		if rank == prev_rank and int(idx) < prev_idx:
			stable = false
		prev_rank = rank
		prev_idx = int(idx)
	_check(ordered, "sequence ascends from common to legendary")
	_check(stable, "sequence keeps receipt order inside a tier")
	var rows: Array = desktop._summon_reveal_rows(seq10)
	var row_rarities: Array = []
	var row_total := 0
	for row in rows:
		row_rarities.append(str(row["rarity"]))
		row_total += int(row["members"].size())
	_check(row_total == 10, "rarity rows account for every card")
	var row_order_ok := true
	var last_row_rank := -1
	for rarity in row_rarities:
		var rr: int = desktop.GAME_STATE.RARITY_ORDER.find(rarity)
		if rr <= last_row_rank:
			row_order_ok = false
		last_row_rank = rr
	_check(row_order_ok, "rows follow the rarity ladder common to legendary")
	_page_click(desktop, Vector2(1090, 894))
	_check(desktop.summon_phase == "idle", "ten-pull reveal closes")
	var vortex_frozen: float = desktop.summon_vortex_time
	desktop._process(0.1)
	_check(desktop.summon_vortex_time == vortex_frozen, "reduced motion freezes vortex time")
	desktop.game.reduced_motion = false
	# Market purchase flow.
	desktop._desktop_click(Vector2(1200, 1010))
	_check(desktop.modal == "shop", "nav opens the market")
	desktop.game.coins = 200
	desktop.fx.clear_all()
	var sorted_sale: Array = desktop._shop_sale_items()
	var ember_index := -1
	var tide_index := -1
	var previous_rarity_rank := -1
	var previous_name := ""
	var rarity_sort_ok := true
	for sale_index in range(sorted_sale.size()):
		var sale_item: Dictionary = sorted_sale[sale_index]
		var rarity_name := str(sale_item.get("rarity", "common"))
		var sale_rarity_rank: int = desktop.GAME_STATE.RARITY_ORDER.find(rarity_name)
		var sale_name := str(sale_item.get("name", ""))
		if sale_rarity_rank < previous_rarity_rank:
			rarity_sort_ok = false
		elif sale_rarity_rank == previous_rarity_rank and sale_name < previous_name:
			rarity_sort_ok = false
		previous_rarity_rank = sale_rarity_rank
		previous_name = sale_name
		if str(sale_item.get("id", "")) == "ember_idol":
			ember_index = sale_index
		elif str(sale_item.get("id", "")) == "tide_charm":
			tide_index = sale_index
	_check(rarity_sort_ok and ember_index >= 0 and tide_index >= 0,
			"market offers are rarity-ordered while retaining both relics")
	ember_index = maxi(0, ember_index)
	tide_index = maxi(0, tide_index)
	_check(desktop._market_offer_state(sorted_sale[ember_index]) == "buy"
			and desktop._market_offer_state(sorted_sale[tide_index]) == "need_coins",
			"market distinguishes an affordable offer from a shortfall before purchase")
	var ember_page := int(ember_index / 12)
	var ember_slot := ember_index % 12
	desktop.shop_page = ember_page
	var ember_buy_pos: Vector2 = (
		desktop._market_buy_rect(ember_slot).get_center() + desktop.PAGE_CENTER_OFFSET
	)
	desktop._desktop_click(ember_buy_pos)
	_check(desktop.game.artifacts_owned.has("ember_idol") and desktop.game.coins == 20, "market buy commits from the screen")
	_check(desktop._market_offer_state(sorted_sale[ember_index]) == "owned",
			"market updates the same offer to its owned state after commit")
	_check("acquired" in desktop.notice, "market confirms the purchase")
	_check(desktop.fx._ping_life.size() == 1, "committed market purchase emits its confirmation")
	_check(desktop.shop_fx_index == ember_slot, "committed market purchase starts its card flourish")
	desktop.game.reduced_motion = true
	desktop._update_shop_fx(0.01)
	_check(desktop.shop_fx_index == -1, "enabling reduced motion cancels the active market flourish")
	desktop.game.reduced_motion = false
	desktop.fx.clear_all()
	var tide_page := int(tide_index / 12)
	var tide_slot := tide_index % 12
	desktop.shop_page = tide_page
	var tide_buy_pos: Vector2 = (
		desktop._market_buy_rect(tide_slot).get_center() + desktop.PAGE_CENTER_OFFSET
	)
	desktop._desktop_click(tide_buy_pos)
	_check(not desktop.game.artifacts_owned.has("tide_charm"), "market refuses a purchase without funds")
	_check("Not enough" in desktop.notice, "market explains the refusal")
	_check(desktop.fx._ping_life.is_empty(), "failed market purchase emits no success confirmation")
	desktop.game.reduced_motion = true
	desktop.game.coins = 1000
	desktop.fx.clear_all()
	desktop._desktop_click(tide_buy_pos)
	_check(desktop.game.artifacts_owned.has("tide_charm") and "acquired" in desktop.notice,
			"reduced motion retains the committed market confirmation")
	_check(desktop.fx._ping_life.is_empty() and desktop.shop_fx_index == -1,
			"reduced motion keeps the market confirmation static")
	desktop.game.reduced_motion = false
	# Deck filters round-trip through the new screen.
	desktop._desktop_click(desktop._nav_rect(1).get_center())
	_check(desktop.modal == "deck", "nav opens the deck")
	desktop._desktop_deck_click(desktop.DECK_ATTACK_ROW.position + Vector2(167, 19))
	_check(desktop.deck_filter == "melee", "deck melee filter engages")
	for u in desktop._deck_filtered_units():
		_check(u["type"] == "melee", "melee filter shows only melee units")
	desktop._desktop_deck_click(desktop.DECK_ATTACK_ROW.position + Vector2(53, 19))
	_check(desktop.deck_filter == "all", "deck filter returns to all")
	# Earlier rites may have owned some units: find an unowned collection card
	# on a later page using the current 12-card page geometry.
	var coll: Array = desktop._deck_filtered_units()
	var sealed_index := -1
	var sealed_unit_id := ""
	for i in range(desktop.COLL_PAGE, coll.size()):
		var uid: String = str(coll[i]["id"])
		if uid != "wayfarer" and not desktop.game.owned.has(uid):
			sealed_index = i
			sealed_unit_id = uid
			break
	_check(sealed_index >= desktop.COLL_PAGE, "a sealed unit waits beyond the first collection page")
	var sealed_page: int = int(sealed_index / desktop.COLL_PAGE)
	for page_step in range(maxi(0, sealed_page - desktop.deck_page)):
		desktop._desktop_deck_click(desktop.DECK_COLL_PAGE_NEXT_RECT.get_center())
	_check(desktop.deck_page == sealed_page, "collection pages to the sealed unit")
	var sealed_rect: Rect2 = desktop._deck_coll_rect(sealed_index % desktop.COLL_PAGE)
	desktop._desktop_deck_click(sealed_rect.get_center())
	_check(desktop.modal == "deck" and desktop.card_info_open and desktop.card_info_id == sealed_unit_id,
			"sealed collection card opens its own Card Info before routing to Summon")
	desktop._desktop_card_info_click(desktop._ci_lineup_summon().get_center())
	_check(desktop.modal == "summon" and not desktop.card_info_open,
			"sealed Card Info action opens the Summon rite")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(desktop.game.save_path))
	if failures == 0:
		print("Summon UI smoke tests passed")
	quit(1 if failures > 0 else 0)

func _page_click(desktop, page_position: Vector2) -> void:
	desktop._desktop_click(page_position + desktop.PAGE_CENTER_OFFSET)

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("Summon UI smoke test failed: " + message)
		failures += 1


func _portal_base_mesh_count(root_node: Node3D) -> int:
	if root_node == null:
		return 0
	return root_node.find_children("*", "MeshInstance3D", true, false).size()


func _portal_base_is_matte(root_node: Node3D) -> bool:
	if root_node == null:
		return false
	var found_material := false
	for node in root_node.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := node as MeshInstance3D
		if mesh_instance == null or mesh_instance.mesh == null:
			continue
		var override_material := mesh_instance.material_override
		if override_material != null:
			found_material = true
			if not _portal_material_is_matte(override_material):
				return false
			continue
		for surface_index in range(mesh_instance.mesh.get_surface_count()):
			var surface_material := mesh_instance.mesh.surface_get_material(surface_index)
			if surface_material == null:
				continue
			found_material = true
			if not _portal_material_is_matte(surface_material):
				return false
	return found_material


func _portal_material_is_matte(material: Material) -> bool:
	if not material is BaseMaterial3D:
		return false
	var base_material := material as BaseMaterial3D
	return not base_material.emission_enabled and base_material.emission.is_equal_approx(Color.BLACK)
