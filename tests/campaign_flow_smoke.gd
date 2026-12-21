extends SceneTree

const GAME = preload("res://scripts/game_state.gd")
const BATTLE = preload("res://scripts/battle.gd")
const SAVE = "user://deck_of_doom_campaign_flow_test.json"
var failures := 0

func _initialize() -> void:
	_cleanup()
	var state = GAME.new()
	state.save_path = SAVE
	state.rng.seed = 97531
	_check(GAME.CAMPAIGN_BIOMES.size() == 10, "campaign spans ten category biomes")
	_check(GAME.CAMPAIGN_NODES_PER_BIOME == 10 and GAME.STAGES.size() == 100,
			"campaign contains ten connected nodes in each biome")
	var categories: Array = []
	for biome in GAME.CAMPAIGN_BIOMES:
		categories.append(str(biome["id"]))
	_check(categories == ["CITY", "WASTELAND", "FOREST", "DESERT", "MOUNTAIN", "SWAMP", "TEMPLE", "CRYPT", "ISLAND", "ABYSS"], "each existing category has one biome")
	for biome_index in range(GAME.CAMPAIGN_BIOMES.size()):
		var first := biome_index * GAME.CAMPAIGN_NODES_PER_BIOME
		for route_slot in range(GAME.CAMPAIGN_NODES_PER_BIOME):
			_check(str(GAME.STAGES[first + route_slot]["biome"]) == str(GAME.CAMPAIGN_BIOMES[biome_index]["id"]),
					"stage %d stays inside its biome block" % (first + route_slot + 1))
		_check(str(GAME.STAGES[first + GAME.CAMPAIGN_GUARDIAN_SLOT]["kind"]) == "boss",
				"biome %d ends with a guardian" % (biome_index + 1))
	_check(state.campaign_next_stage() == 0 and state.campaign_stage_unlocked(0), "the trailhead is the first frontier")
	_check(not state.campaign_stage_unlocked(1) and not state.campaign_stage_unlocked(10), "unconnected route and biome begin sealed")
	_check(state.mark_stage_won(1) == 0, "a sealed route cannot award progress")
	_check(_win(state, 0), "starter lineup can win the opening encounter")
	_check(state.mark_stage_won(0) == 60, "first encounter rewards and unlocks routes")
	_check(state.campaign_stage_unlocked(1) and state.campaign_stage_unlocked(2), "both forks open from the trailhead")
	_check(not state.campaign_stage_unlocked(3) and not state.campaign_stage_unlocked(9), "the long road and guardian wait for a cleared fork")
	_check(state.mark_stage_won(1) == 72, "route encounter pays its biome-level first-clear reward")
	_check(state.campaign_stage_unlocked(2) and state.campaign_stage_unlocked(3), "either fork opens the long road while the other stays optional")
	_check(state.campaign_next_stage() == 3, "the main-road guide points to the first middle stage")
	for index in range(3, GAME.CAMPAIGN_NODES_PER_BIOME):
		_check(state.campaign_stage_unlocked(index), "city road node %d unlocks in order" % (index + 1))
		var kind := state.campaign_stage_kind(index)
		if state.campaign_stage_is_battle(index):
			_check(state.mark_stage_won(index) == state.campaign_battle_first_clear_reward(index),
					"city battle node %d pays the reviewed reward curve" % (index + 1))
		else:
			var choice := "aid" if kind == "event" else ""
			var resolution: Dictionary = state.resolve_campaign_node(index, choice)
			_check(bool(resolution.get("ok", false)), "city %s node resolves once" % kind)
	_check(state.campaign_next_stage() == 2, "the remaining side route is surfaced after the guardian")
	_check(state.campaign_stage_is_optional_route(2), "the remaining route is labeled optional after guardian victory")
	_check(state.mark_stage_won(2) == 84, "the optional opening route retains its own first-clear reward")
	_check(state.campaign_next_stage() == 10 and state.campaign_stage_unlocked(10), "the next biome opens after its guardian and optional route")
	_check(state.mark_stage_won(0) == GAME.REPLAY_REWARD, "a cleared encounter can be replayed")
	# Replays fund upgrades without injecting currency or progression.
	for replay in range(11):
		_check(_win(state, 0), "opening encounter replay %d" % replay)
		_check(state.mark_stage_won(0) == GAME.REPLAY_REWARD, "replay reward")
	_check(state.toggle_unit("lancer") and state.toggle_unit("hunter"), "replace lancer with hunter")
	var desired := ["scout", "bowyer", "hunter", "archer", "slinger", "warden", "guard", "veteran"]
	for target in range(desired.size()):
		while state.selected.find(desired[target]) > target:
			if not state.move_unit(desired[target], -1):
				_check(false, "lineup move saves")
				break
	_check(state.selected == desired, "lineup is reordered")
	_check(state.toggle_artifact("ash_blade", "scout"), "equip blade")
	_check(state.toggle_artifact("ward_plate", "bowyer"), "equip plate")
	_check(state.toggle_artifact("rune_seal", "scout"), "equip seal")
	for artifact in ["ash_blade", "ward_plate"]:
		for level in range(3):
			_check(state.upgrade_artifact(artifact), "earned coins pay for upgrade")
	_check(_win(state, 1), "upgraded deck can revisit a route battle")
	_check(state.mark_stage_won(1) == GAME.REPLAY_REWARD, "cleared route battle pays its replay purse")
	var event_visits := 0
	for index in range(2, GAME.STAGES.size()):
		if state.campaign_stage_cleared(index):
			continue
		_check(state.campaign_stage_unlocked(index), "node %d unlocks from the connected path" % (index + 1))
		var kind := state.campaign_stage_kind(index)
		if state.campaign_stage_is_battle(index):
			_check(state.mark_stage_won(index) == state.campaign_battle_first_clear_reward(index),
					"battle node %d first-clear reward" % (index + 1))
		elif kind == "event":
			var before_coins: int = state.coins
			var missing_choice: Dictionary = state.resolve_campaign_node(index)
			_check(not bool(missing_choice.get("ok", false)) and bool(missing_choice.get("choice_required", false)), "event requires a player choice")
			var choice := "aid" if event_visits % 2 == 0 else "toll"
			var event_result: Dictionary = state.resolve_campaign_node(index, choice)
			_check(bool(event_result.get("ok", false)) and bool(event_result.get("first_clear", false)), "event choice resolves once")
			_check(state.coins == before_coins + int(event_result.get("reward", 0)), "event reward is transactional")
			var coins_after: int = state.coins
			_check(int(state.resolve_campaign_node(index, "toll").get("reward", -1)) == 0 and state.coins == coins_after,
					"a resolved event cannot be farmed with another choice")
			event_visits += 1
		else:
			var node_result: Dictionary = state.resolve_campaign_node(index)
			var expected := GAME.CAMPAIGN_TREASURE_BASE + int(index / GAME.CAMPAIGN_NODES_PER_BIOME) * 10 if kind == "treasure" else GAME.CAMPAIGN_REST_BASE + int(index / GAME.CAMPAIGN_NODES_PER_BIOME) * 5
			_check(bool(node_result.get("ok", false)) and int(node_result.get("reward", -1)) == expected, "%s node resolves its one-time reward" % kind)
	_check(event_visits >= 4, "events appear across the connected world")
	_check(state.campaign_main_route_complete() and state.campaign_next_stage() == -1, "the last guardian completes the main road")
	_check(state.completed == GAME.STAGES.size(), "all campaign nodes clear")
	var restored = GAME.new()
	restored.save_path = SAVE
	restored.load_save()
	_check(restored.completed == GAME.STAGES.size() and restored.selected == state.selected, "campaign and lineup persist after reload")
	_check(restored.campaign_cleared == state.campaign_cleared, "stable cleared-node IDs persist")
	_check(restored.coins == state.coins and int(restored.upgrades.get("ash_blade", 0)) == 3 and int(restored.upgrades.get("ward_plate", 0)) == 3, "currency and upgrades persist after reload")
	_cleanup()
	if failures == 0:
		print("Campaign flow smoke tests passed")
	quit(1 if failures > 0 else 0)

func _win(state, index: int) -> bool:
	var battle = BATTLE.new()
	if not battle.start(state, index):
		return false
	var turns := 0
	while battle.result == "" and turns < 100:
		var p_slots: Array = battle.alive_player_slots()
		var e_slots: Array = battle.alive_enemy_slots()
		if p_slots.is_empty() or e_slots.is_empty():
			break
		battle.select_player(int(p_slots[0]))
		battle.attack_target(int(e_slots[0]))
		turns += 1
	return battle.result == "victory"

func _cleanup() -> void:
	for path in [SAVE, SAVE + ".tmp"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("Campaign flow smoke test failed: " + message)
		failures += 1
