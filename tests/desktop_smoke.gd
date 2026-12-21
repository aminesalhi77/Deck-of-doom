extends SceneTree

var failures := 0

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
	desktop.fx.game = desktop.game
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
	desktop.modal = ""
	desktop.game.reduced_motion = false
	# Result rewards reveal once at the chest boundary, then settle to one still pose
	# under reduced motion.
	desktop.fx.clear_all()
	desktop.battle_reward = 60
	desktop.battle_dungeon_artifact = ""
	desktop._open_results(true)
	_check(desktop.results_t == 0.0 and not desktop.results_reward_audio_played,
			"ordinary victory begins with its reward reveal pending")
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
	var native_atmosphere: Object = desktop.native_atmosphere
	desktop.native_atmosphere = null
	var atmosphere_a: Vector3 = desktop._world_atmosphere_state()
	var lantern_a: float = desktop._world_lantern_intensity(0)
	var water_a: Vector3 = desktop._world_water_glint_state(0, 0)
	var ember_a: Vector3 = desktop._world_ember_state(0)
	desktop.elapsed = 5.0
	_check(desktop._world_atmosphere_state() != atmosphere_a, "cloud and ray motion works without native effects")
	_check(not is_equal_approx(desktop._world_lantern_intensity(0), lantern_a), "settlement lights flicker over time")
	_check(desktop._world_water_glint_state(0, 0) != water_a, "water glints travel across the painted world")
	_check(desktop._world_ember_state(0) != ember_a, "world embers drift without native effects")
	desktop.game.reduced_motion = true
	var still: Vector3 = desktop._world_atmosphere_state()
	var still_lantern := desktop._world_lantern_intensity(0)
	var still_water := desktop._world_water_glint_state(0, 0)
	desktop.elapsed = 30.0
	_check(desktop._world_atmosphere_state() == still, "reduced-motion atmosphere stays still")
	_check(desktop._world_lantern_intensity(0) == still_lantern, "reduced motion freezes village lights")
	_check(desktop._world_water_glint_state(0, 0) == still_water, "reduced motion parks water glints")
	_check(desktop._world_ember_state(0) == Vector3.ZERO, "reduced motion removes drifting embers")
	desktop.native_atmosphere = native_atmosphere
	desktop.game.reduced_motion = false
	desktop.elapsed = 0.0
	desktop.world_offset = 720.0
	var town_marker: Vector2 = desktop._world_marker_position(desktop.WORLD_PLACES[5])
	desktop._desktop_click(town_marker)
	_check(desktop.modal == "town", "second-page marker remains clickable")
	_check(desktop.town_viewport != null and desktop.town_viewport.get_camera_3d() != null, "town trophy viewport builds with a camera")
	var stats: Dictionary = desktop._town_stats()
	_check(stats.has("stars") and stats.has("rites") and stats.has("relics"), "records expose expedition stats")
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
	desktop._desktop_click(Vector2(500, 1010))
	_check(desktop.modal == "campaign", "campaign bottom button")
	_check(desktop.campaign_selected_stage == 0, "campaign opens focused on its frontier")
	_check(desktop._campaign_map_max_scroll() > 0.0, "ten biomes form one scrollable connected map")
	_check(GAME.STAGES.size() == 100 and desktop._campaign_edges().size() == 109,
			"desktop atlas draws the complete connected 100-node campaign graph")
	_check(desktop._campaign_stage_center(9).y > desktop._campaign_stage_center(0).y
			and desktop._campaign_stage_center(10).y > desktop._campaign_stage_center(9).y,
			"guardian and next-biome route centers follow the vertical road")
	_check(desktop.CAMPAIGN_ATLAS.get_width() == 1632 and desktop.CAMPAIGN_ATLAS.get_height() == 2360,
			"the clean ten-biome scenic atlas is loaded behind the route UI")
	_check(desktop._campaign_kind_label(21) == "TRAVEL EVENT" and desktop._campaign_kind_label(5) == "ELITE BATTLE"
			and desktop._campaign_kind_label(9) == "BIOME GUARDIAN",
			"map nodes distinguish events, elites and guardians")
	var enemy_preview: Array = desktop.battle.campaign_enemy_sources(0)
	_check(enemy_preview.size() == 9 and str(enemy_preview[0]["name"]) == "Road Hollow",
			"selected map levels expose the complete enemy lineup before battle")
	var opening_node: Vector2 = desktop._campaign_stage_center(0)
	var opening_screen := opening_node + desktop.PAGE_CENTER_OFFSET
	_check(desktop._is_interactive(opening_screen), "opening map node is interactive")
	var scroll_before: float = desktop.campaign_scroll
	var drag_start := desktop.CAMPAIGN_MAP_VIEW.get_center() + desktop.PAGE_CENTER_OFFSET
	desktop._desktop_down(drag_start)
	desktop._desktop_move(drag_start + Vector2(0, -120))
	desktop._desktop_up(drag_start + Vector2(0, -120))
	_check(desktop.campaign_scroll > scroll_before, "dragging the map travels down the connected road")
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
	desktop._desktop_click(desktop.CAMPAIGN_ENTER_RECT.get_center() + desktop.PAGE_CENTER_OFFSET)
	_check(desktop.modal == "battle", "opening map encounter starts battle")
	_check(desktop.fx._ping_life.size() == 1, "successful campaign entry echoes onto the battle field")
	_check(desktop.battle.player_card(0)["id"] == "warden", "battle retains player identity")
	_check(desktop.battle.enemy_card(0)["portrait"] == "hollow", "enemy identity remains available in data")
	_check(desktop.battle.player_field.size() == 6 and desktop.battle.player_reserve.size() == 3,
			"battle deploys six field cards plus three reserves")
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
	desktop._desktop_click(Vector2(160, 340))
	_check(desktop.battle.selected == 0, "pressing a field card readies it")
	_check(desktop.fx._ping_life.size() == 1, "successful card selection gets a rarity-tinted echo")
	desktop._desktop_click(Vector2(1240, 340))
	_check(desktop.battle.selected == -1, "the strike clears the selection")
	_check(desktop.battle.history.size() > guide_history, "attack events are kept in history")
	desktop._desktop_click(Vector2(1020, 723))
	_check(desktop.history_open, "battle history opens")
	desktop._desktop_click(Vector2(1160, 840))
	_check(not desktop.history_open, "battle history closes")
	desktop._desktop_click(Vector2(1450, 1010))
	_check(desktop.confirm_retreat and desktop.modal == "battle", "navigation asks before retreating")
	desktop._desktop_click(Vector2(750, 580))
	_check(not desktop.confirm_retreat and desktop.modal == "battle", "cancel keeps battle")
	desktop._desktop_click(Vector2(1450, 1010))
	desktop._desktop_click(Vector2(1100, 580))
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
	desktop._transition_to("inventory")
	_check(desktop.NAV_ITEMS.size() == 6, "bottom navigation has six destinations")
	desktop._desktop_click(Vector2(700, 1010))
	_check(desktop.modal == "deck", "deck bottom button")
	_check(desktop._is_interactive(Vector2(650, 400)), "lineup grid card is interactive")
	_check(desktop._is_interactive(Vector2(300, 450)), "hero panel is interactive")
	# Page coordinates: reorder arrows on Scout in grid slot 1 (4x2 layout).
	desktop._desktop_deck_click(Vector2(1027, 362))
	_check(desktop.game.selected[0] == "scout", "deck arrow moves selected unit earlier")
	# Scout now leads slot 0; its later arrow swaps the order back.
	desktop._desktop_deck_click(Vector2(891, 362))
	_check(desktop.game.selected[0] == "warden", "deck arrow moves selected unit later")
	# The grid card body only sets the detail focus.
	desktop._desktop_deck_click(Vector2(780, 400))
	_check(desktop.deck_focus == "warden", "grid card sets detail focus")
	# Kind filter row (CardType) under the grid: all / hero / units.
	desktop._desktop_deck_click(Vector2(1038, 789))
	_check(desktop.deck_kind == "units", "kind chip switches to units")
	_check(desktop._deck_filtered_units().size() == desktop.game.all_units().size(),
			"units kind shows every unit")
	desktop._desktop_deck_click(Vector2(924, 789))
	_check(desktop.deck_kind == "hero", "kind chip switches to hero")
	_check(desktop._deck_filtered_units().size() == 1, "hero kind shows only the hero")
	desktop._desktop_deck_click(Vector2(810, 789))
	_check(desktop.deck_kind == "all", "kind chip resets to all")
	# Attack filter row (AttackType): all / melee / ranged.
	desktop._desktop_deck_click(Vector2(1266, 789))
	_check(desktop.deck_filter == "melee", "deck filter chip switches to melee")
	for u in desktop._deck_filtered_units():
		_check(u["type"] == "melee", "melee filter shows only melee units")
	desktop._desktop_deck_click(Vector2(1380, 789))
	_check(desktop.deck_filter == "ranged", "deck filter chip switches to ranged")
	desktop._desktop_deck_click(Vector2(1152, 789))
	_check(desktop.deck_filter == "all", "deck filter chip resets to all")
	# Sealed Clockwork Sentry: collection page 2, strip slot 5 (hero-first order).
	desktop._desktop_deck_click(Vector2(1406, 825))
	_check(desktop.deck_page == 1, "collection next page")
	desktop._desktop_deck_click(Vector2(1395, 916))
	_check(desktop.modal == "summon" and desktop.notice != "", "sealed card opens the summon rite")
	# Return to the deck (transitions still disabled) before the transition exercise.
	desktop._navigate("deck")
	_check(desktop.modal == "deck", "deck reopens immediately with transitions disabled")
	# Exercise both halves of the transition without waiting on wall-clock time.
	desktop.transitions_enabled = true
	desktop._navigate("campaign")
	_check(desktop.transition_active and desktop.modal == "deck", "transition starts on the old screen")
	desktop._process(0.17)
	_check(desktop.modal == "campaign" and desktop.transition_active, "destination switches at midpoint")
	desktop._process(0.17)
	_check(not desktop.transition_active, "transition finishes")
	desktop.transitions_enabled = false
	# The overflow menu reuses existing destinations rather than duplicating them.
	desktop._desktop_click(desktop.MORE_MENU_BUTTON.get_center())
	_check(desktop.more_menu_open, "hamburger menu opens")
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
	desktop._desktop_click(desktop.AUDIO_SETTINGS_BUTTON.get_center())
	_check(desktop.audio_settings_open, "audio settings remain accessible beside the menu")
	_check(not desktop._is_interactive(desktop.AUDIO_SETTINGS_BUTTON.get_center()), "audio dialog blocks background controls")
	desktop._desktop_click(desktop.AUDIO_CLOSE_BUTTON.get_center())
	_check(not desktop.audio_settings_open, "audio settings close cleanly")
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
	_check(desktop.card_info_open and desktop._is_interactive(desktop._ci_slot(0).get_center()),
			"card detail opens with a clickable relic collection")
	_check(desktop._is_interactive(desktop._ci_rank_upgrade().get_center())
			and desktop._is_interactive(desktop._ci_skill_upgrade().get_center()),
			"owned cards expose separate rank and skill progression controls")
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
	if failures == 0:
		print("Desktop smoke tests passed")
	quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("Desktop smoke test failed: " + message)
		failures += 1
