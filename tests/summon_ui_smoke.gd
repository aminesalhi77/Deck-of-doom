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
			"page-only viewports are absent from the startup path")
	# First entry builds the 2D picture stack and activates only its render target.
	desktop._desktop_click(desktop._nav_rect(2).get_center())
	_check(desktop.modal == "summon", "nav opens the summon rite")
	_check(desktop.summon_viewport != null and desktop.summon_portal_viewport_root != null,
			"2D summon portal builds on first visit")
	_check(desktop.battle_arena == null and desktop.town_viewport == null
			and desktop.arena_viewport == null and desktop.shop_showcases.is_empty(),
			"building Summon leaves Battle, Town, Arena, and Market viewports lazy")
	_check(desktop.summon_viewport.get_child_count() == 1
			and desktop.summon_portal_viewport_root.get_parent() == desktop.summon_viewport,
			"transparent portal viewport has one dedicated 2D sprite root")
	_check(desktop.summon_viewport.render_target_update_mode == SubViewport.UPDATE_ALWAYS,
			"only the active animated summon portal renders continuously")
	var portal_tree_is_2d := true
	var portal_nodes: Array = [desktop.summon_viewport]
	var legacy_portal_art_found := false
	while not portal_nodes.is_empty():
		var portal_node := portal_nodes.pop_back() as Node
		if portal_node is Node3D:
			portal_tree_is_2d = false
		if portal_node.name == "RarityPortalIllustration":
			legacy_portal_art_found = true
		for portal_child in portal_node.get_children():
			portal_nodes.append(portal_child)
	_check(portal_tree_is_2d, "Summon portal render tree contains no 3D models, meshes, or cameras")
	_check(not legacy_portal_art_found, "integrated world art is not doubled by the retired separate portal illustration")
	_check(desktop.summon_portal_surface is ColorRect
			and desktop.summon_portal_surface_material is ShaderMaterial
			and desktop.summon_portal_glow is Sprite2D
			and desktop.summon_portal_bloom is Sprite2D
			and desktop.summon_portal_rings.size() == 3
			and desktop.summon_portal_particles.size() == 24,
			"integrated aperture shader, aura, additive bloom, orbit sprites, and bounded mote pool build in 2D")
	var bloom_material := desktop.summon_portal_bloom.material as CanvasItemMaterial
	_check(bloom_material != null
			and bloom_material.blend_mode == CanvasItemMaterial.BLEND_MODE_ADD
			and desktop.summon_portal_bloom.texture == desktop.WORLD_LIGHT
			and desktop.summon_portal_bloom.modulate.a >= 0.025
			and desktop.summon_portal_bloom.modulate.a <= 0.08
			and desktop.summon_portal_bloom.scale.x >= 2.0
			and desktop.summon_portal_bloom.scale.x <= 2.9,
			"emissive bloom uses bounded additive alpha and scale inside the portal effect viewport")
	_check(desktop.summon_portal_surface.material == desktop.summon_portal_surface_material
			and desktop.summon_portal_surface.size == Vector2(desktop.SUMMON_PORTAL_VIEWPORT_SIZE),
			"aperture shader covers only its small transparent effect viewport")
	var aperture_shader_source: String = desktop.SUMMON_APERTURE_SHADER.code
	_check(aperture_shader_source.contains("uniform sampler2D world_texture")
			and aperture_shader_source.contains("world_uv_rect.xy + warped_uv * world_uv_rect.zw")
			and aperture_shader_source.contains("uniform float motion_time")
			and aperture_shader_source.contains("aperture_shape")
			and not aperture_shader_source.contains("TIME;"),
			"aperture shader samples the integrated plate through an explicit, reduced-motion-safe clock")
	_check(desktop.native_summon_portal_effect != null,
			"native C++ portal choreography is registered for the sprite effects")
	if desktop.native_summon_portal_effect != null:
		desktop.native_summon_portal_effect.configure(0)
		desktop.native_summon_portal_effect.advance(0.04, 0.65, false)
		var native_particle: Vector3 = desktop.native_summon_portal_effect.sample_particle(0)
		_check(desktop.native_summon_portal_effect.get_particle_count() == 10
				and native_particle.z >= 0.0 and native_particle.z <= 0.52,
				"native Verdant effect returns a bounded particle sample")
	var expected_background_paths := {
		"uncommon": "res://assets/production/summon/backgrounds/verdant-uncommon.png",
		"rare": "res://assets/production/summon/backgrounds/azure-rare.png",
		"epic": "res://assets/production/summon/backgrounds/violet-epic.png",
		"legendary": "res://assets/production/summon/backgrounds/prismatic-legendary.png",
	}
	var expected_portal_tiers := {"uncommon": 0, "rare": 1, "epic": 2, "legendary": 3}
	var world_assets_valid := true
	for rarity in expected_background_paths:
		var expected_path: String = str(expected_background_paths[rarity])
		var world_profile: Dictionary = desktop.SUMMON_WORLD_PROFILES_BY_RARITY.get(rarity, {})
		world_assets_valid = world_assets_valid \
				and str(world_profile.get("path", "")) == expected_path \
				and int(desktop.SUMMON_PORTAL_TIER_BY_RARITY.get(rarity, -1)) == int(expected_portal_tiers[rarity]) \
				and ResourceLoader.exists(expected_path)
		var background_texture := ResourceLoader.load(expected_path) as Texture2D
		if background_texture == null:
			world_assets_valid = false
			continue
		var background_image: Image = background_texture.get_image()
		if background_image == null:
			world_assets_valid = false
			continue
		var aperture_center: Vector2 = world_profile.get("aperture_center", Vector2.ZERO)
		var aperture_size: Vector2 = world_profile.get("aperture_size", Vector2.ZERO)
		var source_aperture := Rect2(aperture_center - aperture_size * 0.5, aperture_size)
		var aperture_shape: float = float(world_profile.get("aperture_shape", -1.0))
		world_assets_valid = world_assets_valid \
				and background_image.get_width() == int(desktop.SUMMON_WORLD_SOURCE_SIZE.x) \
				and background_image.get_height() == int(desktop.SUMMON_WORLD_SOURCE_SIZE.y) \
				and source_aperture.position.x > 0.0 and source_aperture.position.y > 0.0 \
				and source_aperture.end.x < desktop.SUMMON_WORLD_SOURCE_SIZE.x \
				and source_aperture.end.y < desktop.SUMMON_WORLD_SOURCE_SIZE.y \
				and aperture_shape >= 0.0 and aperture_shape <= 1.0
	_check(world_assets_valid,
			"four approved rarity plates load at source resolution with in-bounds aperture and floor-reflection anchors")
	var initial_aperture_rect: Rect2 = desktop._summon_aperture_rect()
	_check(initial_aperture_rect.size.x > 150.0 and initial_aperture_rect.size.y > 180.0
			and initial_aperture_rect.get_center().x > 900.0 and initial_aperture_rect.get_center().x < 1200.0,
			"the animated surface is registered to the Verdant portal already painted into its world plate")
	var motifs: Dictionary = {}
	var effect_signatures: Dictionary = {}
	var portal_rarities: Dictionary = {}
	var background_asset_paths: Dictionary = {}
	var previous_banner_rects: Array[Rect2] = []
	var banner_geometry_ok := true
	var banner_live_contracts_ok := true
	var preview_name_labels_fit := true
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
		var expected_path := str(expected_background_paths.get(featured_rarity, ""))
		var expected_tier := int(expected_portal_tiers.get(featured_rarity, -1))
		portal_rarities[featured_rarity] = true
		background_asset_paths[expected_path] = true
		var profile: Dictionary = desktop._summon_portal_profile(banner_id)
		var world_profile: Dictionary = desktop._summon_world_profile(banner_id)
		motifs[str(profile.get("motif", ""))] = true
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
		desktop._lazy_texture(expected_path, desktop.WORLD_WILDS)
		var background_for_banner: Texture2D = await _wait_for_summon_texture(desktop, expected_path)
		if background_for_banner != null:
			desktop._async_texture_cache[expected_path] = background_for_banner
		desktop._sync_summon_world_texture()
		var expected_shape: float = float(world_profile.get("aperture_shape", -1.0))
		var source_center: Vector2 = world_profile.get("aperture_center", Vector2.ZERO)
		var source_size: Vector2 = world_profile.get("aperture_size", Vector2.ZERO)
		var source_top_left := source_center - source_size * 0.5
		var expected_uv_rect := Vector4(
			source_top_left.x / desktop.SUMMON_WORLD_SOURCE_SIZE.x,
			source_top_left.y / desktop.SUMMON_WORLD_SOURCE_SIZE.y,
			source_size.x / desktop.SUMMON_WORLD_SOURCE_SIZE.x,
			source_size.y / desktop.SUMMON_WORLD_SOURCE_SIZE.y
		)
		var actual_uv_rect: Vector4 = desktop.summon_portal_surface_material.get_shader_parameter("world_uv_rect")
		var sampler_texture := desktop.summon_portal_surface_material.get_shader_parameter("world_texture") as Texture2D
		banner_live_contracts_ok = banner_live_contracts_ok \
				and desktop.summon_portal_profile_id == banner_id \
				and desktop._summon_portal_rarity_for_banner(banner_id) == featured_rarity \
				and str(world_profile.get("path", "")) == expected_path \
				and desktop.summon_portal_surface_material != null \
				and is_equal_approx(float(desktop.summon_portal_surface_material.get_shader_parameter("aperture_shape")), expected_shape) \
				and actual_uv_rect.is_equal_approx(expected_uv_rect) \
				and desktop.summon_world_background == background_for_banner \
				and sampler_texture == background_for_banner \
				and desktop._summon_aperture_rect().size.x > 100.0
		if desktop.native_summon_portal_effect != null:
			desktop.native_summon_portal_effect.configure(expected_tier)
			desktop.native_summon_portal_effect.advance(0.04, 0.35, false)
			var ring_sample: Vector3 = desktop.native_summon_portal_effect.sample_ring(0)
			effect_signatures["%d/%.4f/%.4f" % [
					desktop.native_summon_portal_effect.get_particle_count(), ring_sample.x, ring_sample.y]] = true
			banner_live_contracts_ok = banner_live_contracts_ok \
					and desktop.native_summon_portal_effect.get_tier() == expected_tier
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
			banner_live_contracts_ok = banner_live_contracts_ok and banner_rates_ok
		banner_live_contracts_ok = banner_live_contracts_ok and total_weight == 100
		var selected_banner: Dictionary = desktop.game.banner_by_id(banner_id)
		var featured_rank: int = desktop.GAME_STATE.RARITY_ORDER.find(str(selected_banner.get("featured", "")))
		var previews: Array = desktop._summon_featured_preview_units(selected_banner)
		var previews_match_featured := previews.size() == 2 and featured_rank >= 0
		for preview_index in range(previews.size()):
			var preview: Dictionary = previews[preview_index]
			var preview_rank: int = desktop.GAME_STATE.RARITY_ORDER.find(str(preview.get("rarity", "")))
			previews_match_featured = previews_match_featured and preview_rank >= featured_rank
			var preview_name := str(preview.get("name", ""))
			var preview_name_rect: Rect2 = desktop._summon_preview_name_rect(
					desktop._summon_preview_card_rect(preview_index))
			var preview_name_size: int = desktop._fit_font_size(
					desktop.SERIF_BOLD, preview_name, preview_name_rect.size.x, 13, 9)
			var preview_name_width: float = desktop.SERIF_BOLD.get_string_size(
					preview_name, HORIZONTAL_ALIGNMENT_LEFT, -1, preview_name_size).x
			preview_name_labels_fit = preview_name_labels_fit \
					and preview_name_size >= 9 \
					and preview_name_width <= preview_name_rect.size.x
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
	_check(preview_name_labels_fit,
			"featured summon preview names fit their caption bounds on all four banners")
	var pull_hit_geometry_ok := true
	for pull_count in [1, 10]:
		var pull_rect: Rect2 = desktop._summon_pull_rect(pull_count)
		var visible_pull_rect := Rect2(pull_rect.position + desktop.PAGE_CENTER_OFFSET, pull_rect.size)
		pull_hit_geometry_ok = pull_hit_geometry_ok \
				and visible_pull_rect.position.x >= 0.0 \
				and visible_pull_rect.end.x <= 1920.0 \
				and visible_pull_rect.end.y < desktop._nav_rect(0).position.y \
				and desktop._is_interactive(visible_pull_rect.get_center())
	var one_pull_visible := Rect2(
		desktop._summon_pull_rect(1).position + desktop.PAGE_CENTER_OFFSET,
		desktop._summon_pull_rect(1).size
	)
	var ten_pull_visible := Rect2(
		desktop._summon_pull_rect(10).position + desktop.PAGE_CENTER_OFFSET,
		desktop._summon_pull_rect(10).size
	)
	var pull_gap_center := Vector2(
		(one_pull_visible.end.x + ten_pull_visible.position.x) * 0.5,
		one_pull_visible.get_center().y
	)
	pull_hit_geometry_ok = pull_hit_geometry_ok \
			and not one_pull_visible.intersects(ten_pull_visible) \
			and not desktop._is_interactive(pull_gap_center)
	_check(pull_hit_geometry_ok,
			"reference-mapped one- and ten-pull hit targets match their visible buttons and keep a clear gap")
	_check(banner_live_contracts_ok, "every banner keeps its live rates, preview, pity, price, and mapped 2D portal")
	_check(desktop.game.tokens == tokens_before_banner_switch and desktop.game.coins == coins_before_banner_switch
			and desktop.game.summon_count == summons_before_banner_switch
			and desktop.game.owned == owned_before_banner_switch
			and desktop.game.banner_pity == pity_before_banner_switch
			and desktop.game.summon_history == history_before_banner_switch,
			"switching tier tabs changes presentation only, never saved summon state")
	_check(motifs.size() == 4 and effect_signatures.size() == 4,
			"four banners produce distinct carved-stone motifs and C++ effect profiles")
	_check(portal_rarities.size() == 4 and portal_rarities.has("uncommon")
			and portal_rarities.has("rare") and portal_rarities.has("epic")
			and portal_rarities.has("legendary") and not portal_rarities.has("common")
			and background_asset_paths.size() == 4,
			"four integrated world plates map to existing featured rarities without adding a gameplay tier")
	var mapped_background_paths: Dictionary = {}
	var banner_background_mapping_ok := true
	for banner_value in desktop.GAME_STATE.SUMMON_BANNERS:
		var banner: Dictionary = banner_value
		var banner_id := str(banner.get("id", ""))
		var rarity := str(banner.get("featured", ""))
		var path := str(desktop._summon_world_profile(banner_id).get("path", ""))
		mapped_background_paths[path] = true
		banner_background_mapping_ok = banner_background_mapping_ok \
				and path == str(expected_background_paths.get(rarity, "")) \
				and desktop.SUMMON_PORTAL_TIER_BY_RARITY.has(rarity)
	_check(banner_background_mapping_ok and mapped_background_paths.size() == 4,
			"each live banner selects one unique approved rarity background by its authored featured rarity")
	# Reduced motion parks the aperture shader, C++ choreography, and one-shot viewport.
	desktop.game.reduced_motion = true
	desktop._viewport_sync_key = ""
	desktop._sync_viewport_updates()
	_check(desktop.summon_viewport.render_target_update_mode == SubViewport.UPDATE_ONCE,
			"reduced-motion portal renders its static frame once")
	# Simulate the renderer having consumed that one-shot before the tier switch.
	desktop.summon_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_page_click(desktop, desktop._summon_banner_rect(1).get_center())
	desktop._update_summon_portal(0.016)
	desktop._process(0.016)
	var azure_path: String = str(expected_background_paths["rare"])
	desktop._lazy_texture(azure_path, desktop.WORLD_WILDS)
	var azure_texture: Texture2D = await _wait_for_summon_texture(desktop, azure_path)
	if azure_texture != null:
		desktop._async_texture_cache[azure_path] = azure_texture
	desktop._sync_summon_world_texture()
	var azure_profile: Dictionary = desktop._summon_world_profile("azure")
	_check(desktop.summon_banner == "azure" and desktop.summon_portal_profile_id == "azure"
			and str(azure_profile.get("path", "")) == azure_path
			and desktop.summon_world_background == azure_texture
			and desktop.summon_portal_surface_material.get_shader_parameter("world_texture") == azure_texture
			and is_equal_approx(float(desktop.summon_portal_surface_material.get_shader_parameter("aperture_shape")), 0.0)
			and desktop.native_summon_portal_effect.get_tier() == 1
			and desktop.native_summon_portal_effect.get_particle_count() == 6
			and desktop.summon_viewport.render_target_update_mode == SubViewport.UPDATE_ONCE
			and desktop._viewport_sync_key.ends_with("|azure/idle"),
			"reduced motion selects the Azure integrated plate, freezes C++ samples, and rearms the static viewport")
	var calm_before: Vector3 = desktop.native_summon_portal_effect.sample_particle(0)
	var calm_shader_time: float = float(desktop.summon_portal_surface_material.get_shader_parameter("motion_time"))
	var bloom_scale_before: Vector2 = desktop.summon_portal_bloom.scale
	var bloom_tint_before: Color = desktop.summon_portal_bloom.modulate
	desktop._update_summon_portal(2.0)
	var calm_after: Vector3 = desktop.native_summon_portal_effect.sample_particle(0)
	var calm_shader_after: float = float(desktop.summon_portal_surface_material.get_shader_parameter("motion_time"))
	var bloom_scale_after: Vector2 = desktop.summon_portal_bloom.scale
	var bloom_tint_after: Color = desktop.summon_portal_bloom.modulate
	_check(calm_before.distance_to(calm_after) < 0.001
			and is_equal_approx(calm_shader_time, calm_shader_after),
			"reduced-motion C++ particles and aperture shader clock remain stationary")
	_check(bloom_scale_before.distance_to(bloom_scale_after) < 0.001
			and bloom_tint_before.is_equal_approx(bloom_tint_after),
			"reduced-motion additive bloom stays static at its tier tint and bounded intensity")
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
	var summon_idle_hint: String = desktop._summon_idle_keyboard_hint_copy()
	var summon_idle_hint_width: float = desktop.SANS.get_string_size(
			summon_idle_hint, HORIZONTAL_ALIGNMENT_CENTER, -1,
			desktop.SUMMON_IDLE_KEYBOARD_HINT_FONT_SIZE).x
	_check(summon_idle_hint.contains("F / X: FOCUS RITE")
			and summon_idle_hint.length() <= 60
			and summon_idle_hint_width <= desktop.SUMMON_IDLE_KEYBOARD_HINT_RECT.size.x
			and desktop.SUMMON_IDLE_KEYBOARD_HINT_RECT.end.y < desktop._nav_rect(0).position.y,
			"idle rite gives concise, fitted keyboard-focus guidance above the navigation dock")
	_send_key(desktop, KEY_F)
	var focused_summon_hint: String = desktop._summon_idle_keyboard_hint_copy()
	var focused_summon_hint_width: float = desktop.SANS.get_string_size(
			focused_summon_hint, HORIZONTAL_ALIGNMENT_CENTER, -1,
			desktop.SUMMON_IDLE_KEYBOARD_HINT_FONT_SIZE).x
	_check(desktop.summon_idle_keyboard_focus and not desktop._shell_keyboard_available()
			and desktop.summon_idle_focus_index == 0
			and desktop._summon_idle_focus_rect(desktop.summon_idle_focus_index) == desktop._summon_banner_rect(0)
			and focused_summon_hint.contains("A / ENTER SELECT")
			and focused_summon_hint.contains("X / F EXIT")
			and focused_summon_hint_width <= desktop.SUMMON_IDLE_KEYBOARD_HINT_RECT.size.x,
			"F enters on the selected banner with a visible focus target and concise activation guidance")
	_send_key(desktop, KEY_TAB)
	_check(desktop._summon_idle_focus_rect(desktop.summon_idle_focus_index) == desktop._summon_banner_rect(1),
			"Tab advances keyboard focus to the next banner")
	_send_key(desktop, KEY_TAB, true)
	_check(desktop._summon_idle_focus_rect(desktop.summon_idle_focus_index) == desktop._summon_banner_rect(0),
			"Shift-Tab reverses the banner focus order")
	_send_key(desktop, KEY_RIGHT)
	_check(desktop._summon_idle_focus_rect(desktop.summon_idle_focus_index) == desktop._summon_banner_rect(1),
			"arrow navigation focuses the next banner")
	_send_key(desktop, KEY_ENTER)
	_check(desktop.summon_banner == "azure" and desktop.game.summon_count == 0
			and desktop.summon_idle_keyboard_focus,
			"Enter selects a banner without spending currency and preserves focus")
	for _step in range(3):
		_send_key(desktop, KEY_RIGHT)
	_check(desktop._summon_idle_focus_rect(desktop.summon_idle_focus_index) == desktop._summon_pull_rect(1),
			"keyboard navigation reaches the one-pull action")
	desktop.game.tokens = 0
	_send_key(desktop, KEY_ENTER)
	_check(desktop.summon_phase == "idle" and desktop.game.summon_count == 0
			and desktop.notice != "" and desktop.summon_idle_keyboard_focus,
			"keyboard activation routes the one-pull action through the existing funds check")
	_send_key(desktop, KEY_RIGHT)
	_check(desktop._summon_idle_focus_rect(desktop.summon_idle_focus_index) == desktop._summon_pull_rect(10),
			"keyboard navigation reaches the ten-pull action")
	_send_key(desktop, KEY_ENTER)
	_check(desktop.summon_phase == "idle" and desktop.game.summon_count == 0,
			"keyboard ten-pull activation preserves the existing insufficient-funds rule")
	_send_key(desktop, KEY_RIGHT)
	_check(desktop._summon_idle_focus_rect(desktop.summon_idle_focus_index) == desktop.SUMMON_POOL_OPEN_RECT,
			"keyboard navigation reaches the drop-rates and pool action")
	_send_key(desktop, KEY_ENTER)
	_check(desktop.summon_pool_open and not desktop.summon_idle_keyboard_focus,
			"Enter opens the pool from the idle rite and transfers focus to its dialog")
	_send_key(desktop, KEY_ESCAPE)
	_send_key(desktop, KEY_F)
	_send_key(desktop, KEY_LEFT)
	_send_key(desktop, KEY_ENTER)
	_check(desktop.summon_banner == "verdant" and desktop.summon_idle_keyboard_focus,
			"keyboard focus can return to the original banner after closing the pool")
	_send_key(desktop, KEY_F)
	_check(not desktop.summon_idle_keyboard_focus and desktop._shell_keyboard_available(),
			"F exits idle-rite focus, restores shell guidance, and never navigates or commits a pull")
	# Insufficient tokens: notice only, no commit.
	desktop.fx.clear_all()
	desktop.game.tokens = 0
	_page_click(desktop, desktop._summon_pull_rect(1).get_center())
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
	_page_click(desktop, desktop._summon_pull_rect(1).get_center())
	_check(desktop.game.summon_count == 1, "receipt commits during the channel phase")
	_check(desktop.summon_phase == "channel", "channel phase plays after commit")
	_check(desktop.summon_reveal_i == 0, "reveal has not started during channel")
	var summon_spend_visible := false
	for label in desktop.fx._texts:
		if label.visible and label.text == "-10 TOKENS":
			summon_spend_visible = true
	_check(summon_spend_visible, "a committed pull shows its exact token spend during the channel")
	# Advance the channel: C++ raises the portal's bounded sprite choreography.
	var vortex_t0: float = desktop.summon_vortex_time
	var ring_before: Vector3 = desktop.native_summon_portal_effect.sample_ring(0)
	var glow_before: Vector3 = desktop.native_summon_portal_effect.sample_glow()
	desktop._process(0.5)
	_check(desktop.summon_phase == "channel", "channel still plays halfway through")
	desktop._process(0.5)
	var ring_during: Vector3 = desktop.native_summon_portal_effect.sample_ring(0)
	var glow_during: Vector3 = desktop.native_summon_portal_effect.sample_glow()
	_check(absf(ring_during.x - ring_before.x) > 0.001,
			"C++ advances the portal orbit during the channel")
	_check(glow_during.y >= 0.12 and glow_during.y <= 0.27
			and glow_before.y >= 0.12 and glow_before.y <= 0.27,
			"C++ portal glow remains in its low-energy bound throughout the channel")
	_check(desktop.summon_vortex_time > vortex_t0, "portal choreography time advances with the rite")
	_check(desktop.summon_phase == "reveal", "reveal follows the channel")
	var summon_spend_covered := false
	var summon_refund_covered := false
	var refund_copy: String = desktop._summon_refund_copy()
	for label in desktop.fx._texts:
		if label.visible and label.text == "-10 TOKENS":
			summon_spend_covered = true
		if not refund_copy.is_empty() and label.visible and label.text == refund_copy:
			summon_refund_covered = true
	var reveal_caption: String = desktop._summon_reveal_caption()
	var reveal_caption_width: float = desktop.SANS.get_string_size(
		reveal_caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	var reveal_status: String = desktop._summon_reveal_status()
	var reveal_status_width: float = desktop.SANS.get_string_size(
		reveal_status, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	var receipt_banner: Dictionary = desktop.game.banner_by_id(desktop.summon_banner)
	var receipt_pity: int = clampi(int(desktop.game.banner_pity.get(desktop.summon_banner, 0)),
			0, int(receipt_banner.get("pity", 1)))
	var receipt_pulls_remaining: int = int(receipt_banner.get("pity", 1)) - receipt_pity
	var expected_guarantee_copy := "GUARANTEE READY"
	if receipt_pulls_remaining > 0:
		var receipt_pull_word := "PULL" if receipt_pulls_remaining == 1 else "PULLS"
		expected_guarantee_copy = "%d %s TO GUARANTEED %s" % [receipt_pulls_remaining,
			receipt_pull_word, str(receipt_banner.get("guarantee", "rare")).to_upper()]
	var receipt_new_count := 0
	var receipt_duplicate_count := 0
	for receipt_entry in desktop.summon_receipt.get("results", []):
		if bool(receipt_entry.get("dupe", false)):
			receipt_duplicate_count += 1
		else:
			receipt_new_count += 1
	var expected_receipt_summary := "%d NEW  ·  %d DUPLICATES" % [
		receipt_new_count, receipt_duplicate_count,
	]
	var reveal_status_geometry_ok: bool = desktop.SUMMON_REVEAL_STATUS_RECT.end.y < 278.0 \
			and desktop.SUMMON_REVEAL_STATUS_RECT.position.y > 218.0 \
			and reveal_status_width <= desktop.SUMMON_REVEAL_STATUS_RECT.size.x
	var committed_receipt: Dictionary = desktop.summon_receipt
	desktop.summon_receipt = committed_receipt.duplicate(true)
	desktop.summon_receipt["refunds"] = 25
	var refund_caption: String = desktop._summon_reveal_caption()
	var refund_caption_width: float = desktop.SANS.get_string_size(
		refund_caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	desktop.summon_receipt = committed_receipt
	_check(not summon_spend_covered and not summon_refund_covered
			and reveal_caption.begins_with("10 TOKENS SPENT") and reveal_caption_width <= 1000.0
			and refund_caption.contains("25 COINS REFUNDED") and refund_caption_width <= 1000.0,
			"the reveal replaces spend/refund floaters with an exact, fitted receipt caption")
	_check(reveal_status.begins_with("AFTER RITE")
			and reveal_status.contains("PITY %d / %d" % [receipt_pity, int(receipt_banner.get("pity", 1))])
			and reveal_status.contains(expected_guarantee_copy)
			and reveal_status.contains(expected_receipt_summary)
			and reveal_status_geometry_ok,
			"the receipt shows live post-pull pity, guarantee distance, and new/duplicate totals " \
			+ "without touching summon rules")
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
	_page_click(desktop, desktop._summon_pull_rect(1).get_center())
	_check(desktop.summon_phase == "reveal" and desktop.summon_reveal_i == desktop.summon_receipt["results"].size(), "reduced motion reveals instantly")
	_check(desktop.fx._ping_life.is_empty(), "reduced motion suppresses summon button pings")
	var reduced_spend_visible := false
	var reduced_refund_copy: String = desktop._summon_refund_copy()
	var reduced_refund_visible := false
	for label in desktop.fx._texts:
		if label.visible and label.text == "-10 TOKENS":
			reduced_spend_visible = true
		if not reduced_refund_copy.is_empty() and label.visible and label.text == reduced_refund_copy:
			reduced_refund_visible = true
	_check(not reduced_spend_visible and not reduced_refund_visible
			and desktop._summon_reveal_caption().begins_with("10 TOKENS SPENT"),
			"reduced motion keeps exact transaction feedback in the static receipt instead of overlaid floaters")
	_check(desktop.summon_flash == 0.0, "reduced motion skips the flash")
	_check(desktop.summon_shock_t >= desktop.SUMMON_SHOCK_TIME, "reduced motion skips the burst")
	_check(desktop.summon_arrivals.size() == desktop.summon_receipt["results"].size(), "reduced motion lands cards instantly")
	_check(float(desktop.summon_arrivals[0]) >= 99.0, "reduced arrivals fully settled")
	# Rarity-arranged reveal: a ten-pull reveals common-first, legend-last,
	# grouped into rarity rows, with every receipt index shown exactly once.
	_page_click(desktop, Vector2(1090, 894))
	desktop.game.tokens = 1000
	_page_click(desktop, desktop._summon_pull_rect(10).get_center())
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
	var ember_page: int = int(ember_index / desktop.MARKET_PAGE_SIZE)
	var ember_slot: int = ember_index % desktop.MARKET_PAGE_SIZE
	desktop.shop_page = ember_page
	var ember_offer_pos: Vector2 = (
		desktop._market_slot_rect(ember_slot).get_center() + desktop.PAGE_CENTER_OFFSET
	)
	var market_detail_buy_pos: Vector2 = (
		desktop._market_detail_buy_rect().get_center() + desktop.PAGE_CENTER_OFFSET
	)
	desktop._desktop_click(ember_offer_pos)
	_check(desktop.shop_selected_relic_id == "ember_idol", "Market offer row selects the relic for inspection")
	desktop._desktop_click(market_detail_buy_pos)
	_check(desktop.game.artifacts_owned.has("ember_idol") and desktop.game.coins == 20, "market detail CTA commits from the screen")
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
	var tide_page: int = int(tide_index / desktop.MARKET_PAGE_SIZE)
	var tide_slot: int = tide_index % desktop.MARKET_PAGE_SIZE
	desktop.shop_page = tide_page
	var tide_offer_pos: Vector2 = (
		desktop._market_slot_rect(tide_slot).get_center() + desktop.PAGE_CENTER_OFFSET
	)
	desktop._desktop_click(tide_offer_pos)
	_check(desktop.shop_selected_relic_id == "tide_charm", "Tide offer row selects its detail view")
	desktop._desktop_click(market_detail_buy_pos)
	_check(not desktop.game.artifacts_owned.has("tide_charm"), "market refuses a purchase without funds")
	_check("Not enough" in desktop.notice, "market explains the refusal")
	_check(desktop.fx._ping_life.is_empty(), "failed market purchase emits no success confirmation")
	desktop.game.reduced_motion = true
	desktop.game.coins = 1000
	desktop.fx.clear_all()
	desktop._desktop_click(tide_offer_pos)
	desktop._desktop_click(market_detail_buy_pos)
	_check(desktop.game.artifacts_owned.has("tide_charm") and "acquired" in desktop.notice,
			"reduced motion retains the committed market confirmation")
	_check(desktop.fx._ping_life.is_empty() and desktop.shop_fx_index == -1,
			"reduced motion keeps the market confirmation static")
	desktop.game.reduced_motion = false
	# Deck filters round-trip through the new screen.
	desktop._desktop_click(desktop._nav_rect(1).get_center())
	_check(desktop.modal == "deck", "nav opens the deck")
	desktop._desktop_deck_click(desktop._deck_attack_filter_rect(1).get_center())
	_check(desktop.deck_filter == "melee", "deck melee filter engages")
	for u in desktop._deck_filtered_units():
		_check(u["type"] == "melee", "melee filter shows only melee units")
	desktop._desktop_deck_click(desktop._deck_attack_filter_rect(0).get_center())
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

func _wait_for_summon_texture(desktop, path: String) -> Texture2D:
	for frame in range(120):
		desktop._poll_async_textures()
		var cached := desktop._async_texture_cache.get(path) as Texture2D
		if cached != null:
			return cached
		await process_frame
	return ResourceLoader.load(path) as Texture2D


func _page_click(desktop, page_position: Vector2) -> void:
	desktop._desktop_click(page_position + desktop.PAGE_CENTER_OFFSET)

func _send_key(desktop, keycode: Key, shift_pressed: bool = false) -> void:
	var key_event := InputEventKey.new()
	key_event.keycode = keycode
	key_event.pressed = true
	key_event.shift_pressed = shift_pressed
	desktop._unhandled_key_input(key_event)

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("Summon UI smoke test failed: " + message)
		failures += 1
