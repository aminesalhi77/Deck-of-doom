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
	desktop.transitions_enabled = false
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
	if desktop.native_atmosphere != null:
		desktop.elapsed = 0.0
		var atmosphere_a: Vector3 = desktop._world_atmosphere_state()
		desktop.elapsed = 5.0
		_check(desktop._world_atmosphere_state() != atmosphere_a, "native atmosphere moves over time")
		desktop.game.reduced_motion = true
		var still: Vector3 = desktop._world_atmosphere_state()
		desktop.elapsed = 30.0
		_check(desktop._world_atmosphere_state() == still, "reduced-motion atmosphere stays still")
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
	_check(desktop._is_interactive(Vector2(1160, 830)), "campaign next page control is interactive")
	desktop._desktop_click(Vector2(1160, 830))
	_check(desktop.campaign_page == 1, "campaign next page opens later stages")
	desktop._desktop_click(Vector2(200, 500))
	_check(desktop.modal == "campaign" and desktop.notice != "", "locked later stage cannot start")
	desktop._desktop_click(Vector2(730, 830))
	_check(desktop.campaign_page == 0, "campaign previous page returns to opening stages")
	_check(desktop._is_interactive(Vector2(200, 500)), "centered campaign card is interactive")
	desktop._desktop_click(Vector2(200, 500))
	_check(desktop.modal == "battle", "first stage starts battle")
	_check(desktop.battle.player_front()["id"] == "warden", "battle retains player identity")
	_check(desktop.battle.enemy_front()["portrait"] == "hollow", "enemy identity remains available in data")
	desktop._desktop_click(Vector2(1620, 770))
	_check(desktop.battle_guide_open, "field guide opens")
	var guide_history: int = desktop.battle.history.size()
	desktop._desktop_click(Vector2(800, 680))
	_check(desktop.battle.history.size() == guide_history, "guide blocks battle actions behind it")
	desktop._desktop_click(Vector2(950, 850))
	_check(not desktop.battle_guide_open, "field guide closes")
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
	_check(desktop.swap_picker_open, "swap button opens the reserve picker")
	desktop._desktop_click(Vector2(740, 440))
	_check(not desktop.swap_picker_open, "choosing a reserve closes the picker")
	_check(desktop.battle.player_front()["id"] != previous_id, "chosen reserve takes the front")
	desktop._desktop_click(Vector2(1120, 680))
	_check(desktop.battle.hero_art_cd == 4, "rally button commits and starts cooldown")
	desktop._desktop_click(Vector2(1620, 830))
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
	desktop._desktop_click(Vector2(1700, 1010))
	_check(desktop.game.reduced_motion, "reduced motion can be enabled")
	desktop._navigate("deck")
	_check(desktop.modal == "deck" and not desktop.transition_active, "reduced motion changes screen immediately")
	var reloaded = GAME.new()
	reloaded.save_path = "user://deck_of_doom_desktop_test.json"
	reloaded.load_save()
	_check(reloaded.reduced_motion, "motion preference persists")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(reloaded.save_path))
	if failures == 0:
		print("Desktop smoke tests passed")
	quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("Desktop smoke test failed: " + message)
		failures += 1
