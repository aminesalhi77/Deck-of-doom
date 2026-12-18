extends SceneTree

var failures := 0

const GAME = preload("res://scripts/game_state.gd")
const BATTLE = preload("res://scripts/battle.gd")

# Run after importing: godot --headless --path . --script res://tests/battle_smoke.gd
func _initialize() -> void:
	var game = GAME.new()
	var battle = BATTLE.new()
	_check(game.deck_ready(), "starter deck has eight units")
	_check(battle.start(game, 0), "valid battle starts")
	_check(battle.player_units.size() == 8 and battle.enemy_units.size() == 8, "both sides have eight units")
	_check(battle.start(game, 3), "fourth stage starts")
	_check(battle.enemy_units[2].get("element") == "frost" and battle.enemy_units[3].get("element") == "poison", "drowned ford has its own elemental lineup")
	_check(battle.start(game, 4), "fifth stage starts")
	_check(battle.enemy_units[3].get("element") == "fire" and not battle.enemy_units[6].get("element", "") == "lightning", "ember vault has its own elemental lineup")
	_check(battle.start(game, 5), "final stage starts without rarity overflow")
	_check(battle.enemy_units[6].get("element") == "lightning", "final stage includes lightning")
	_check(battle.start(game, 0), "reset to opening stage")
	var melee = {"name": "Melee", "type": "melee", "strength": 8}
	var target = {"name": "Target", "type": "melee", "strength": 5}
	battle._strike(melee, target, true)
	_check(melee["strength"] == 3 and target["strength"] == 0, "melee receives simultaneous retaliation")
	var ranged = {"name": "Ranged", "type": "ranged", "strength": 8}
	target = {"name": "Target", "type": "melee", "strength": 5}
	battle._strike(ranged, target, true)
	_check(ranged["strength"] == 8 and target["strength"] == 0, "ranged does not receive retaliation")
	var elemental = battle._make_card({"name": "Frost card", "type": "ranged", "strength": 12, "element": "frost"})
	battle._apply_element(elemental, "frost", "player")
	_check(elemental["effects"].is_empty(), "matching element grants immunity")
	battle._apply_element(elemental, "fire", "player")
	_check(elemental["effects"]["fire"] == 2, "fire applies for two turns")
	battle._tick_effects(elemental, "player")
	_check(elemental["strength"] == 10 and elemental["effects"]["fire"] == 1, "fire deals strength damage")
	battle._tick_effects(elemental, "player")
	_check(elemental["strength"] == 8 and not elemental["effects"].has("fire"), "fire expires")
	battle._apply_element(elemental, "poison", "player")
	battle._apply_element(elemental, "poison", "player")
	_check(elemental["effects"]["poison"] == 2, "reapplication refreshes without stacking")
	battle._apply_element(elemental, "lightning", "player")
	_check(elemental["effects"]["lightning"] == 2, "lightning silence is tracked")
	var healer = battle._make_card({"name": "Healer", "type": "melee", "strength": 10, "passive": "regenerate"})
	healer["strength"] = 5
	battle._apply_passive(healer, true)
	_check(healer["strength"] == 5, "silence suppresses regeneration")
	battle._apply_passive(healer, false)
	_check(healer["strength"] == 6, "regeneration restores strength")
	healer["strength"] = 10
	battle._apply_passive(healer, false)
	_check(healer["strength"] == 10, "regeneration cannot exceed maximum")
	var frozen_card = battle._make_card({"name": "Frozen", "type": "melee", "strength": 9})
	battle._apply_element(frozen_card, "frost", "player")
	_check(battle._tick_effects(frozen_card, "player"), "frost skips the next action")
	_check(not battle._tick_effects(frozen_card, "player"), "frost expires after one action")
	# Guard is an original tactical choice: one action for one reduced enemy strike.
	_check(battle.start(game, 0), "fresh battle for guard")
	battle.enemy_units[0]["type"] = "ranged"
	battle.player_guard()
	_check(battle.player_front()["strength"] == 9, "guard rounds five damage up to three")
	_check(battle.enemy_front()["strength"] == 5, "guard does not make a player attack")
	_check(not battle.guarding, "guard expires after the enemy turn")
	_check("Guard reduces the incoming strike to 3." in battle.history, "guard reduction is logged")
	_check(battle.start(game, 0), "fresh battle for damage over time and guard")
	battle.enemy_units[0]["type"] = "ranged"
	battle.player_front()["effects"]["fire"] = 1
	battle.player_guard()
	_check(battle.player_front()["strength"] == 7, "guard does not reduce own fire damage")
	_check(battle.start(game, 0), "fresh battle for melee retaliation and guard")
	battle.player_guard()
	_check(battle.player_front()["strength"] == 9 and battle.enemy_index == 1, "guard halves incoming melee damage but retaliation stays full")
	_check(battle.start(game, 0), "fresh battle for frost and guard")
	battle.enemy_units[0]["type"] = "ranged"
	battle.player_front()["effects"]["frost"] = 1
	battle.player_guard()
	_check(battle.player_front()["strength"] == 7, "frozen player cannot establish guard")
	_check(not battle.guarding, "guard is cleared when player is frozen")
	_check(battle.start(game, 0), "fresh battle for enemy frost")
	battle.enemy_front()["effects"]["frost"] = 1
	battle.player_guard()
	_check(battle.player_front()["strength"] == 12 and not battle.guarding, "guard expires when enemy misses turn")
	battle.player_attack()
	_check(not battle.guarding, "guard does not carry into a later enemy turn")
	# Swap spends the player's action and exchanges the front with the next reserve.
	_check(battle.start(game, 0), "fresh battle for swap")
	var preview: Dictionary = battle.next_player_reserve()
	_check(preview["id"] == "scout", "reserve preview identifies next unit")
	preview["strength"] = 999
	_check(battle.player_units[1]["strength"] == 8, "reserve preview cannot mutate battle state")
	battle.enemy_front()["type"] = "ranged"
	battle.player_front()["effects"]["lightning"] = 2
	_check(battle.player_swap(), "swap with reserve succeeds")
	_check(battle.player_front()["id"] == "scout", "next reserve takes the front")
	_check(battle.player_front()["strength"] == 3, "enemy attacks the newly deployed card")
	_check(battle.player_units[1]["id"] == "warden" and battle.player_units[1]["effects"]["lightning"] == 1, "withdrawn unit retains its state after its turn tick")
	_check(battle.start(game, 0), "fresh battle for frozen swap")
	battle.enemy_front()["type"] = "ranged"
	battle.player_front()["effects"]["frost"] = 1
	_check(battle.player_swap(), "legal swap request consumes frozen action")
	_check(battle.player_front()["id"] == "warden" and battle.player_front()["strength"] == 7, "frozen unit cannot swap and enemy still attacks")
	_check(battle.start(game, 0), "fresh battle for unavailable swap")
	battle.player_index = battle.player_units.size() - 1
	var last_health: int = battle.player_front()["strength"]
	var old_history: int = battle.history.size()
	_check(not battle.player_swap(), "last unit cannot swap without reserve")
	_check(battle.player_front()["strength"] == last_health and battle.history.size() == old_history, "invalid swap does not advance turn")
	battle.player_index = battle.player_units.size()
	_check(not battle.player_swap(), "hero cannot swap without reserve")
	_check(battle.start(game, 0), "fresh battle for simultaneous deaths")
	battle.player_units[0]["strength"] = 0
	battle.enemy_units[0]["strength"] = 0
	battle._resolve_deaths()
	_check(battle.player_index == 1 and battle.enemy_index == 1, "both dead units replace immediately")
	_check(battle.enemy_front() == battle.enemy_units[1], "enemy hero remains protected")
	_check(battle.start(game, 0), "battle restarts")
	var turns := 0
	while battle.result == "" and turns < 100:
		battle.player_attack()
		turns += 1
	_check(battle.result == "victory", "starter deck can clear the first stage")
	battle.start(game, 0)
	battle.player_hero["strength"] = 0
	battle.enemy_hero["strength"] = 0
	battle._resolve_deaths()
	_check(battle.result == "defeat", "simultaneous hero death is PvE defeat")
	var history_size: int = battle.history.size()
	battle.player_guard()
	_check(battle.result == "defeat" and battle.history.size() == history_size, "guard cannot act after battle ends")
	_check(battle.start(game, 0), "fresh battle for hero art")
	_check(battle.hero_art_ready(), "rally is ready at battle start")
	# Freeze the enemy so the counterattack cannot obscure the +3 measurement.
	battle.enemy_front()["effects"]["frost"] = 1
	var rally_front: int = int(battle.player_front()["strength"])
	_check(battle.player_art(), "rally activates")
	_check(int(battle.player_front()["strength"]) == rally_front + 3, "rally grants +3 strength to the front")
	_check(str(battle.log_lines[0]).find("rally banner") >= 0, "rally reports the banner in the log")
	var saw_buff := false
	for event in battle.fx_events:
		if str(event["kind"]) == "buff" and int(event["amount"]) == 3:
			saw_buff = true
	_check(saw_buff, "rally emits a +3 buff event")
	_check(not battle.hero_art_ready() and battle.hero_art_cd == 4, "rally starts its cooldown")
	battle.player_attack()
	_check(battle.hero_art_cd == 3, "cooldown ticks after each player turn")
	_check(not battle.player_art(), "rally is blocked during cooldown")
	_check(battle.start(game, 0), "fresh battle for chosen-reserve swap")
	var chosen: String = battle.player_units[2]["name"]
	var old_front: String = battle.player_front()["id"]
	_check(battle.player_swap_with(2), "swap with a chosen reserve succeeds")
	_check(battle.player_front()["name"] == chosen, "chosen reserve takes the front")
	_check(battle.player_units[2]["id"] == old_front, "withdrawn front returns to the chosen slot")
	_check(not battle.player_swap_with(9), "out-of-range swap is rejected")
	_check(not battle.player_swap_with(0), "zero-offset swap is rejected")
	battle.player_attack()
	_check(battle.fx_events.size() > 0, "combat emits presentation events")
	_check(int(battle.fx_events[-1]["seq"]) >= 1, "fx events carry sequence stamps")
	_check(str(battle.fx_events[-1]["side"]) in ["player", "enemy"], "fx events name the struck side")
	game.selected.resize(7)
	_check(not battle.start(game, 0), "incomplete deck cannot start battle")
	if failures == 0:
		print("Battle smoke tests passed")
	quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("Battle smoke test failed: " + message)
		failures += 1
