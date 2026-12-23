extends SceneTree

const GAME = preload("res://scripts/game_state.gd")

var failures := 0

# Run after importing: godot --headless --path . --script res://tests/hub_smoke.gd
func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var hub = load("res://scenes/main.tscn").instantiate()
	root.add_child(hub)
	await process_frame
	hub.game.campaign_cleared.clear()
	hub.game.completed = 0
	hub.campaign_page = 0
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
	hub.game.campaign_cleared = {"city_entry": true, "city_north": true, "city_boss": true}
	hub.game.completed = 3
	hub.campaign_page = 1
	hub._open_campaign()
	_check(hub.game.campaign_next_stage() == 2 and hub.campaign_page == 0,
			"phone fallback returns to the optional sibling route after guardian victory")
	_check(hub.game.campaign_stage_is_optional_route(2), "phone campaign identifies the sibling as optional")
	hub.modal = ""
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
	# The animated GDScript atmosphere remains complete without the optional extension.
	var native_atmosphere: Object = hub.native_atmosphere
	hub.native_atmosphere = null
	var mist_a: Vector3 = hub._atmosphere_state()
	var lamp_a: float = hub._world_place_light(2)
	hub.elapsed += 5.0
	var mist_b: Vector3 = hub._atmosphere_state()
	_check(mist_a != mist_b, "phone cloud and moonlight fallback animates with time")
	_check(not is_equal_approx(lamp_a, hub._world_place_light(2)), "GDScript place lights flicker independently")
	hub.game.reduced_motion = true
	var calm: Vector3 = hub._atmosphere_state()
	var calm_lamp: float = hub._world_place_light(2)
	hub.elapsed += 90.0
	_check(hub._atmosphere_state() == calm, "reduced motion keeps phone atmosphere still")
	_check(hub._world_place_light(2) == calm_lamp, "reduced-motion place lights stay still")
	hub.game.reduced_motion = false
	hub.native_atmosphere = native_atmosphere
	if native_atmosphere != null:
		_check(native_atmosphere.sample_lantern(0, 1.0, false) != native_atmosphere.sample_lantern(4, 1.0, false),
				"optional native place glows vary independently")
	# Modal echoes are bounded, clear on navigation, and suppressed under reduced motion.
	hub._set_modal("")
	hub.hub_fx.clear_all()
	hub._set_modal("deck")
	_check(hub.hub_fx._ping_life.size() == 1, "opening a hub screen emits one pooled echo")
	hub._set_modal("deck")
	_check(hub.hub_fx._ping_life.size() == 1, "repeating the active route does not stack an echo")
	hub._set_modal("")
	_check(hub.hub_fx._ping_life.is_empty(), "leaving a hub screen clears its transient FX")
	hub.game.reduced_motion = true
	hub._set_modal("deck")
	_check(hub.hub_fx._ping_life.is_empty(), "reduced motion suppresses hub navigation pings")
	hub._set_modal("")
	hub.game.reduced_motion = false
	# The mobile battle view consumes sequence-stamped events once, with a still
	# hit cue under reduced motion.
	hub._set_modal("battle")
	hub.hub_fx.clear_all()
	hub._hub_fx_max_seq = 0
	hub.battle.fx_events = [{
		"seq": 1, "side": "enemy", "kind": "damage", "amount": 7,
		"element": "fire", "data": {"slot": 0, "attacker_slot": 0, "ranged": true, "element": "fire"},
	}]
	hub._hub_play_battle_events()
	_check(hub.hub_fx._flights.size() == 1,
			"ranged battle damage creates one element-colored projectile")
	hub._hub_play_battle_events()
	_check(hub.hub_fx._flights.size() == 1,
			"a battle sequence event is not replayed on the next frame")
	hub.hub_fx.clear_all()
	hub.game.reduced_motion = true
	hub.battle.fx_events = [{
		"seq": 2, "side": "enemy", "kind": "damage", "amount": 7,
		"element": "fire", "data": {"slot": 0, "attacker_slot": 0, "ranged": true, "element": "fire"},
	}]
	hub._hub_play_battle_events()
	var still_damage := false
	for label in hub.hub_fx._texts:
		if label.visible and label.text == "-7":
			still_damage = label.rise == 0.0 and not label.pop
	_check(hub.hub_fx._flights.is_empty() and still_damage,
			"reduced-motion battle damage settles as a still number without a projectile")
	hub._set_modal("campaign")
	_check(hub.hub_fx._flights.is_empty(), "leaving the battle clears in-flight feedback")
	# A failed purse save gets no reward confirmation; a committed claim does, once.
	hub.game = GAME.new()
	hub.game.save_path = "user://deck_of_doom_hub_fx_test.json"
	hub.hub_fx.game = hub.game
	hub.game.save_blocked = true
	hub.game.reduced_motion = false
	hub.battle.result = "victory"
	hub.battle_arena_tier = 0
	hub.battle_dungeon_id = ""
	hub._reset_battle_reward()
	hub.hub_fx.clear_all()
	_check(not hub._claim_battle_reward() and hub.battle_reward_pending,
			"failed arena reward save stays pending")
	_check(hub.hub_fx._flights.is_empty() and hub.hub_fx._glow_life.is_empty(),
			"failed reward save emits no confirmation FX")
	hub.game.save_blocked = false
	_check(hub._claim_battle_reward() and hub.battle_reward_claimed,
			"retry commits the arena reward")
	_check(not hub.hub_fx._flights.is_empty() and not hub.hub_fx._glow_life.is_empty(),
			"committed reward creates bounded purse and glow feedback")
	var settled_flights: int = hub.hub_fx._flights.size()
	hub._claim_battle_reward()
	_check(hub.hub_fx._flights.size() == settled_flights,
			"retrying an already-claimed reward does not replay confirmation FX")
	hub._reset_battle_reward()
	hub.battle_arena_tier = 1
	hub.game.reduced_motion = true
	hub.hub_fx.clear_all()
	_check(hub._claim_battle_reward(), "reduced-motion arena reward still commits")
	var reward_static := false
	var expected_reward_text := "+%d COINS" % hub.battle_reward
	for label in hub.hub_fx._texts:
		if label.visible and label.text == expected_reward_text:
			reward_static = label.rise == 0.0 and not label.pop
	_check(hub.hub_fx._flights.is_empty() and hub.hub_fx._glow_life.is_empty() and reward_static,
			"reduced-motion reward keeps a static success label without travel or glow")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(hub.game.save_path))
	if failures == 0:
		print("Hub smoke tests passed")
	quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("Hub smoke test failed: " + message)
		failures += 1
