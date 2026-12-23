extends SceneTree

const GAME = preload("res://scripts/game_state.gd")
const BATTLE = preload("res://scripts/battle.gd")
const SAVE = "user://deck_of_doom_dungeon_flow_test.json"
var failures := 0

class FailingDungeonSave extends "res://scripts/game_state.gd":
	var fail_replace := true
	func _replace_save_file(from_path: String, to_path: String) -> Error:
		if fail_replace:
			return ERR_CANT_CREATE
		return super._replace_save_file(from_path, to_path)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	_cleanup()
	var state = GAME.new()
	state.save_path = SAVE
	state.rng.seed = 481516
	_check(GAME.DUNGEON_WINGS.size() == 4 and GAME.DUNGEON_ROOMS.size() == 3,
			"four elemental wings each contain three rooms")
	_check(not state.can_enter_dungeon("fire", 1),
			"room two is sealed until room one is cleared")
	_check(not state.claim_dungeon_victory("fire", 1)["ok"],
			"a locked room cannot be claimed out of order")
	state.equipment["ash_blade"] = "wayfarer"
	state.faction_levels["fire"] = 2

	var battle = BATTLE.new()
	_check(not battle.start_dungeon(state, "fire", 1),
			"battle model refuses a locked room")
	_check(battle.start_dungeon(state, "fire", 0),
			"first room starts with the selected eight-unit deck")
	var expected_hero: Dictionary = state.modified_card(GAME.HERO)
	_check(int(battle.player_hero["strength"]) == int(expected_hero["strength"]),
			"dungeon player hero keeps existing equipment bonuses")
	var lead_unit: Dictionary = state.modified_card(state.unit_by_id(state.selected[0]))
	_check(int(battle.player_roster[1]["strength"]) == int(lead_unit["strength"]),
			"dungeon units keep existing training and faction bonuses")
	_check(battle.player_roster.size() == 9 and battle.enemy_roster.size() == 9,
			"dungeon battle reuses the six-field, three-reserve roster")
	var enemy_is_elemental := str(battle.enemy_hero["element"]) == "fire"
	_check(str(battle.enemy_hero["name"]) == "Cinder Warden" and enemy_is_elemental,
			"wing guardian carries the chapter's element")
	_check(not battle.start_dungeon(state, "unknown", 0), "unknown wing is rejected")

	var first: Dictionary = state.claim_dungeon_victory("fire", 0)
	_check(first["ok"] and first["first_clear"] and int(first["coins"]) == 45,
			"first room clear pays its one-time coin reward")
	_check(int(state.dungeon_progress.get("fire", -1)) == 0 and state.can_enter_dungeon("fire", 1),
			"first clear persists progress and opens the next room")
	var replay: Dictionary = state.claim_dungeon_victory("fire", 0)
	var replay_paid := int(replay["coins"]) == GAME.DUNGEON_REPLAY_REWARD
	_check(replay["ok"] and not replay["first_clear"] and replay_paid,
			"a cleared room can be replayed for the smaller coin purse")
	_check(int(state.dungeon_wins.get("fire:0", 0)) == 2, "successful replay count is recorded")
	_check(not state.claim_dungeon_victory("fire", 2)["ok"],
			"the final room remains sealed until room two is cleared")
	var second: Dictionary = state.claim_dungeon_victory("fire", 1)
	_check(second["ok"] and second["first_clear"] and int(second["coins"]) == 65,
			"second room first clear pays its coin reward")
	var boss: Dictionary = state.claim_dungeon_victory("fire", 2)
	var boss_first_clear := int(boss["coins"]) == GAME.DUNGEON_ROOMS[2]["first_clear_coins"]
	_check(boss["ok"] and boss["first_clear"] and boss["boss_clear"] and boss_first_clear,
			"final room first clear pays its coins and clears the wing")
	var relic_id := str(boss.get("artifact", ""))
	_check(relic_id != "" and state.artifacts_owned.has(relic_id),
			"first boss clear awards one owned, themed relic")
	var relic_set := str(state.artifact_by_id(relic_id).get("set", ""))
	_check(relic_set == "sunforged", "boss cache matches its wing's equipment set")
	var boss_gems := int(boss.get("gems", 0)) == GAME.DUNGEON_BOSS_GEM_REWARD
	_check(boss_gems and state.gems == GAME.DUNGEON_BOSS_GEM_REWARD,
			"first boss cache grants the one-time gem purse")
	var repeat_boss: Dictionary = state.claim_dungeon_victory("fire", 2)
	var no_repeat_cache := str(repeat_boss.get("artifact", "")) == ""
	var repeat_paid := int(repeat_boss["coins"]) == GAME.DUNGEON_REPLAY_REWARD
	_check(repeat_boss["ok"] and no_repeat_cache and repeat_paid and int(repeat_boss["gems"]) == 0,
			"boss relic and gems are unique to the first clear; later wins pay replay coins")

	# Save payload must preserve both dungeon state and fields already restored by load_save.
	state.tokens = 77
	state.banner_pity["verdant"] = 12
	state.daily_claimed = "2026-12-15"
	state.weekly_claimed = "2026-W51"
	state.sparring_unlocked = 3
	state.sparring_slots = [{"unit": "scout", "ends_at": 1234.0}]
	state.unit_levels["scout"] = 2
	state.faction_levels["fire"] = 3
	_check(state.save(), "complete progression save succeeds")
	var restored = GAME.new()
	restored.save_path = SAVE
	restored.load_save()
	var boss_progress_saved := int(restored.dungeon_progress.get("fire", -1)) == 2
	var boss_wins_saved := int(restored.dungeon_wins.get("fire:2", 0)) == 2
	_check(boss_progress_saved and boss_wins_saved,
			"dungeon rooms and run counts survive reload")
	var cache_flag_saved := bool(restored.dungeon_boss_claimed.get("fire", false))
	var relic_saved: bool = restored.artifacts_owned.has(relic_id)
	_check(cache_flag_saved and relic_saved,
			"unique boss cache and relic ownership survive reload")
	_check(restored.coins == state.coins and restored.gems == GAME.DUNGEON_BOSS_GEM_REWARD,
			"coins and boss gems survive reload")
	_check(restored.tokens == 77 and int(restored.banner_pity["verdant"]) == 12,
			"summon tokens and pity survive reload")
	_check(restored.daily_claimed == "2026-12-15" and restored.weekly_claimed == "2026-W51",
			"daily and weekly claims survive reload")
	_check(restored.sparring_unlocked == 3 and restored.sparring_slots.size() == 1,
			"sparring slots survive reload")
	_check(int(restored.unit_levels.get("scout", 0)) == 2 and restored.faction_level("fire") == 3,
			"unit training and faction levels survive reload")

	# A failed write rolls back the room, currency, cache flag and relic atomically.
	var failing = FailingDungeonSave.new()
	failing.save_path = SAVE + ".failing"
	failing.dungeon_progress["frost"] = 1
	var before_relics: Array = failing.artifacts_owned.duplicate()
	var failed_reward: Dictionary = failing.claim_dungeon_victory("frost", 2)
	var failed_balance_rolled_back: bool = failing.coins == 0 and failing.gems == 0
	var failed_progress_rolled_back: bool = int(failing.dungeon_progress["frost"]) == 1
	_check(not failed_reward["ok"] and failed_balance_rolled_back and failed_progress_rolled_back,
			"failed boss-cache save rolls back coins, gems and room progress")
	var failed_relic_rolled_back: bool = failing.artifacts_owned == before_relics
	var failed_claim_rolled_back: bool = not failing.dungeon_boss_claimed.get("frost", false)
	_check(failed_relic_rolled_back and failed_claim_rolled_back,
			"failed save cannot leak a relic or cache claim")

	# An exhausted set pays the documented coin substitute with its first cache.
	var fallback = GAME.new()
	fallback.save_path = SAVE + ".fallback"
	fallback.dungeon_progress["frost"] = 1
	for artifact in GAME.ARTIFACTS:
		if str(artifact.get("set", "")) == "glacial" and int(artifact.get("price", 0)) > 0:
			fallback.artifacts_owned.append(str(artifact["id"]))
	var fallback_reward: Dictionary = fallback.claim_dungeon_victory("frost", 2)
	var fallback_coins: int = GAME.DUNGEON_ROOMS[2]["first_clear_coins"]
	fallback_coins += GAME.DUNGEON_BOSS_FALLBACK_COINS
	_check(fallback_reward["ok"] and str(fallback_reward["artifact"]) == "",
			"exhausted wing set grants the coin substitute instead of a relic")
	var fallback_gems := int(fallback_reward["gems"]) == GAME.DUNGEON_BOSS_GEM_REWARD
	_check(int(fallback_reward["coins"]) == fallback_coins and fallback_gems,
			"coin substitute preserves the one-time gem reward")

	# Exercise the desktop entry, shared victory-claim path, and return-to-wing routing.
	var desktop = load("res://scenes/desktop.tscn").instantiate()
	root.add_child(desktop)
	await process_frame
	var audio_manager = root.get_node("AudioManager")
	desktop.game = restored
	desktop.transitions_enabled = false
	desktop.modal = "dungeon"
	desktop.dungeon_selected = 0
	desktop._desktop_click(Vector2(1800, 1017))
	_check(desktop.audio_settings_open, "footer sound control opens the audio mixer")
	desktop._desktop_click(Vector2(1835, 533))
	_check(not desktop.audio_settings_open, "audio mixer closes without leaving the page")
	desktop._desktop_click(Vector2(1600, 485))
	var battle_context_saved: bool = desktop.modal == "battle"
	battle_context_saved = battle_context_saved and desktop.battle_dungeon_id == "fire"
	battle_context_saved = battle_context_saved and desktop.battle_dungeon_floor == 0
	_check(battle_context_saved,
			"room entry records dungeon context and opens battle")
	_check(audio_manager.current_track == "battle",
			"entering battle switches to the combat music loop")
	_check(desktop._battle_return_route() == "dungeon",
			"battle escape/result routing returns to the wing")
	desktop.battle.result = "victory"
	_check(desktop._claim_battle_reward(),
			"desktop claims a dungeon victory through the shared transaction")
	var replay_receipt: bool = desktop.battle_reward == GAME.DUNGEON_REPLAY_REWARD
	var no_replay_gems: bool = desktop.battle_reward_gems == 0
	_check(replay_receipt and no_replay_gems and not desktop.battle_reward_pending,
			"desktop displays the replay purse after a successful save")
	desktop._open_results(true)
	desktop._desktop_click(Vector2(960, 828))
	_check(desktop.modal == "dungeon" and not desktop.results_open,
			"results continue returns to the dungeon wings")
	_check(audio_manager.current_track == "world",
			"returning from battle restores the exploration music loop")

	_cleanup()
	if failures == 0:
		print("Dungeon flow smoke tests passed")
	quit(1 if failures > 0 else 0)

func _cleanup() -> void:
	var paths := [SAVE, SAVE + ".tmp", SAVE + ".failing", SAVE + ".failing.tmp"]
	paths.append_array([SAVE + ".fallback", SAVE + ".fallback.tmp"])
	for path in paths:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("Dungeon flow smoke test failed: " + message)
		failures += 1
