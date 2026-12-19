extends SceneTree

var failures := 0

const GAME = preload("res://scripts/game_state.gd")
const BATTLE = preload("res://scripts/battle.gd")

# Run: godot --headless --path . --script res://tests/equipment_fx_smoke.gd
# Equipment abilities: piece fx (BDe Chest_artifacts_*), set abilities at
# 2+ pieces (BDe Set_*), battle hooks (crit/evade/protect/shield/thorns/
# lifesteal/regen/strike elements).
func _initialize() -> void:
	var game = GAME.new()
	var battle = BATTLE.new()

	# --- piece-level fx --------------------------------------------------
	game.equipment["aegis_plate"] = "iron_golem"
	var fx: Dictionary = game.equipment_fx("iron_golem")
	_check(int(fx.get("shield", 0)) == 8, "an equipped piece grants its shield")
	game.upgrades["aegis_plate"] = 2
	fx = game.equipment_fx("iron_golem")
	_check(int(fx.get("shield", 0)) == 12, "upgrades scale pool fx (+2/level)")
	game.upgrades.clear()

	# --- fx pieces add no phantom STR ------------------------------------
	var card := {"id": "iron_golem", "strength": 10, "element": "fire", "type": "melee"}
	var modified: Dictionary = game.modified_card(card)
	_check(int(modified["strength"]) == 10, "fx pieces add no phantom strength")

	# --- set ability at two pieces ---------------------------------------
	game.equipment.clear()
	game.equipment["venom_fang"] = "iron_golem"
	game.equipment["mire_cloak"] = "iron_golem"
	fx = game.equipment_fx("iron_golem")
	var elements: Array = fx.get("strike_elements", [])
	_check(elements == ["poison"], "two nightfall pieces grant the poison strikes")
	game.equipment.clear()
	game.equipment["aegis_plate"] = "iron_golem"
	game.equipment["bastion_charm"] = "iron_golem"
	fx = game.equipment_fx("iron_golem")
	_check(int(fx.get("shield", 0)) == 8 + 6,
			"guardian set adds its shield tier at 2 pieces (8 piece + 6 set)")
	_check(int(fx.get("protect", 0)) == 8,
			"bastion piece keeps its own protect while the set adds shield")
	modified = game.modified_card({"id": "iron_golem", "strength": 100, "element": "fire", "type": "melee"})
	_check(int(modified["strength"]) == 105,
			"two guardian pieces still grant the +5% STR combine bonus")

	# --- battle hooks on raw strike dicts --------------------------------
	battle.log_lines.clear()
	var attacker := {"name": "Attacker", "type": "ranged", "strength": 8, "fx": {"crit": 100}}
	var defender := {"name": "Defender", "type": "melee", "strength": 20, "fx": {}, "effects": {}}
	battle._strike(attacker, defender, "player", 0, 0)
	_check(int(defender["strength"]) == 4, "100% crit doubles the blow (8 -> 16)")

	attacker = {"name": "Attacker", "type": "ranged", "strength": 8, "fx": {}}
	defender = {"name": "Defender", "type": "melee", "strength": 20, "fx": {"evade": 100}, "effects": {}}
	battle._strike(attacker, defender, "player", 0, 0)
	_check(int(defender["strength"]) == 20 and int(attacker["strength"]) == 8,
			"100% evade sidesteps the strike entirely")

	attacker = {"name": "Attacker", "type": "ranged", "strength": 8, "fx": {}}
	defender = {"name": "Defender", "type": "melee", "strength": 20, "fx": {"protect": 50}, "effects": {}}
	battle._strike(attacker, defender, "player", 0, 0)
	_check(int(defender["strength"]) == 16, "50% protection halves incoming damage")

	attacker = {"name": "Attacker", "type": "ranged", "strength": 8, "fx": {}}
	defender = {"name": "Defender", "type": "melee", "strength": 20,
			"fx": {"shield": 3}, "shield": 3, "effects": {}}
	battle._strike(attacker, defender, "player", 0, 0)
	_check(int(defender.get("shield", 0)) == 0 and int(defender["strength"]) == 15,
			"shield pool absorbs first, then HP (8 = 3 shield + 5 HP)")

	attacker = {"name": "Attacker", "type": "ranged", "strength": 8, "fx": {}}
	defender = {"name": "Defender", "type": "melee", "strength": 20, "fx": {"thorns": 4}, "effects": {}}
	battle._strike(attacker, defender, "player", 0, 0)
	_check(int(attacker["strength"]) == 4, "thorns wounds the attacker for 4")

	# lifesteal heals back, capped at max_strength
	var stealer := battle._make_card({"name": "Stealer", "type": "ranged", "strength": 10,
			"fx": {"lifesteal": 100}})
	stealer["strength"] = 5
	battle.log_lines.clear()
	defender = {"name": "Defender", "type": "melee", "strength": 20, "fx": {}, "effects": {}}
	battle._strike(stealer, defender, "player", 0, 0)
	_check(int(stealer["strength"]) == 10, "100% lifesteal heals the strike back, capped at max")

	# set elements ride the strike through battle fx
	battle.log_lines.clear()
	attacker = {"name": "Attacker", "type": "ranged", "strength": 4,
			"fx": {"strike_elements": ["fire"]}, "effects": {}}
	defender = {"name": "Defender", "type": "melee", "strength": 20, "fx": {}, "effects": {}}
	battle._strike(attacker, defender, "player", 0, 0)
	_check(int(defender.get("effects", {}).get("fire", 0)) > 0,
			"set ability applies its element on strike")

	# --- _make_card picks equipment fx up --------------------------------
	game.equipment.clear()
	game.equipment["warden_oath"] = "iron_golem"
	battle.game_state = game
	var made := battle._make_card({"id": "iron_golem", "name": "Golem", "type": "melee", "strength": 12})
	_check(int(made.get("shield", 0)) == 14, "_make_card attaches the equipped shield pool")
	_check(int(made.get("fx", {}).get("shield", 0)) == 14, "_make_card keeps the fx dict")

	# --- new set mechanics: glacial / shatter / warhunt ------------------
	game.equipment.clear()
	game.equipment["ice_wrap"] = "iron_golem"
	game.equipment["frostbite_edge"] = "iron_golem"
	fx = game.equipment_fx("iron_golem")
	_check(fx.get("strike_elements", []) == ["frost"], "two glacial pieces grant frost strikes")
	game.equipment.clear()
	game.equipment["splinter_dagger"] = "iron_golem"
	game.equipment["shatter_axe"] = "iron_golem"
	fx = game.equipment_fx("iron_golem")
	_check(fx.get("piercing", false) == true, "two shatter pieces grant piercing")
	# piercing strikes ignore protection
	attacker = {"name": "Attacker", "type": "ranged", "strength": 8, "fx": {"piercing": true}}
	defender = {"name": "Defender", "type": "melee", "strength": 20, "fx": {"protect": 50}, "effects": {}}
	battle._strike(attacker, defender, "player", 0, 0)
	_check(int(defender["strength"]) == 12, "piercing bypasses protection (8 full damage)")
	game.equipment.clear()
	game.equipment["rally_horn"] = "iron_golem"
	game.equipment["frenzy_axe"] = "iron_golem"
	fx = game.equipment_fx("iron_golem")
	_check(int(fx.get("savage", 0)) == 40, "two warhunt pieces grant the savage tier")
	# savage adds damage only below half strength
	attacker = battle._make_card({"name": "Frenzied", "type": "ranged", "strength": 10, "fx": {"savage": 40}})
	attacker["strength"] = 4
	defender = {"name": "Defender", "type": "melee", "strength": 20, "fx": {}, "effects": {}}
	battle.log_lines.clear()
	battle._strike(attacker, defender, "player", 0, 0)
	_check(int(defender["strength"]) == 15, "savage adds 40% below half strength (4 -> 5)")
	attacker = {"name": "Fresh", "type": "ranged", "strength": 10, "fx": {"savage": 40}, "max_strength": 10}
	defender = {"name": "Defender", "type": "melee", "strength": 20, "fx": {}, "effects": {}}
	battle._strike(attacker, defender, "player", 0, 0)
	_check(int(defender["strength"]) == 10, "savage stays quiet at full strength")

	# --- new set mechanics: ghostwalk / bramble / chainvolt --------------
	game.equipment.clear()
	game.equipment["shadow_boots"] = "iron_golem"
	game.equipment["night_veil"] = "iron_golem"
	fx = game.equipment_fx("iron_golem")
	_check(fx.get("stealth", false) == true, "two ghostwalk pieces grant stealth")
	# stealth slips exactly the first strike (stealth is the DEFENDER's)
	var sneaky := {"name": "Sneaky", "type": "ranged", "strength": 20, "fx": {"stealth": true}, "effects": {}}
	attacker = {"name": "Target", "type": "ranged", "strength": 9, "fx": {}, "effects": {}}
	battle.log_lines.clear()
	battle._strike(attacker, sneaky, "player", 0, 0)
	_check(int(sneaky["strength"]) == 20, "stealth slips the first strike")
	battle._strike(attacker, sneaky, "player", 0, 0)
	_check(int(sneaky["strength"]) == 11, "the second strike lands normally")
	game.equipment.clear()
	game.equipment["thorn_gauntlets"] = "iron_golem"
	game.equipment["briar_armor"] = "iron_golem"
	fx = game.equipment_fx("iron_golem")
	_check(int(fx.get("thorns", 0)) == 4, "two bramble pieces grant the thorns tier")
	game.equipment.clear()
	game.equipment["storm_ring"] = "iron_golem"
	game.equipment["voltaic_orb"] = "iron_golem"
	fx = game.equipment_fx("iron_golem")
	_check(int(fx.get("chain", 0)) == 40, "two chainvolt pieces grant the chain tier")
	# chain arcs to another living foe (100% chain = full attack)
	battle.enemy_field = [defender, {"name": "Second", "type": "melee", "strength": 10, "fx": {}, "effects": {}},
			null, null, null, null]
	attacker = {"name": "Chainer", "type": "ranged", "strength": 6, "fx": {"chain": 100}, "effects": {}}
	defender = {"name": "First", "type": "melee", "strength": 30, "fx": {}, "effects": {}}
	battle.enemy_field[0] = defender
	battle.log_lines.clear()
	battle._strike(attacker, defender, "player", 0, 0)
	_check(int(battle.enemy_field[1]["strength"]) == 4, "chain arcs the blow to a second foe")
	battle.enemy_field = []

	# --- new set mechanics: soulreap / purge / serene --------------------
	game.equipment.clear()
	game.equipment["soul_pendant"] = "iron_golem"
	game.equipment["soul_scythe"] = "iron_golem"
	fx = game.equipment_fx("iron_golem")
	_check(int(fx.get("reaper", 0)) == 50, "two soulreap pieces grant the reaper tier")
	# reaper adds50% only against foes at/below 30% max strength
	var reaper_card := battle._make_card({"name": "Reaper", "type": "ranged", "strength": 10, "fx": {"reaper": 50}})
	var weak := {"name": "Weak", "type": "melee", "strength": 3, "max_strength": 30, "fx": {}, "effects": {}}
	battle.log_lines.clear()
	battle._strike(reaper_card, weak, "player", 0, 0)
	_check(int(weak["strength"]) == 0, "reaper executes the weak (10 +50% vs 3 HP)")
	var fresh := {"name": "Fresh", "type": "melee", "strength": 30, "max_strength": 30, "fx": {}, "effects": {}}
	reaper_card = battle._make_card({"name": "Reaper", "type": "ranged", "strength": 10, "fx": {"reaper": 50}})
	battle._strike(reaper_card, fresh, "player", 0, 0)
	_check(int(fresh["strength"]) == 20, "reaper stays quiet at full health")
	game.equipment.clear()
	game.equipment["purge_censer"] = "iron_golem"
	game.equipment["sanctified_flask"] = "iron_golem"
	fx = game.equipment_fx("iron_golem")
	_check(fx.get("cleanse", false) == true, "two purge pieces grant cleanse")
	var purified := battle._make_card({"name": "Pure", "type": "melee", "strength": 10, "fx": {"cleanse": true}})
	purified["effects"] = {"fire": 2, "poison": 2, "frost": 2}
	battle.log_lines.clear()
	battle._tick_effects(purified, "player", 0)
	_check(not purified["effects"].has("fire") and not purified["effects"].has("poison")
			and int(purified["effects"].get("frost", 0)) == 1,
			"cleanse purges burn and poison, frost runs its clock")
	game.equipment.clear()
	game.equipment["prayer_beads"] = "iron_golem"
	game.equipment["mending_robe"] = "iron_golem"
	fx = game.equipment_fx("iron_golem")
	_check(int(fx.get("regen", 0)) == 2, "two serene pieces grant the regen tier")

	# --- five new concepts: resurrect/trample/taunt/summon/dispel --------
	game.equipment.clear()
	game.equipment["everflame_heart"] = "iron_golem"
	game.equipment["ankh_relic"] = "iron_golem"
	fx = game.equipment_fx("iron_golem")
	_check(int(fx.get("resurrect", 0)) == 30, "two secondwind pieces grant the resurrect tier")
	game.equipment.clear()
	game.equipment["ruin_maul"] = "iron_golem"
	game.equipment["reckless_blade"] = "iron_golem"
	fx = game.equipment_fx("iron_golem")
	_check(int(fx.get("trample", 0)) == 50, "two onslaught pieces grant the trample tier")
	game.equipment.clear()
	game.equipment["war_banner"] = "iron_golem"
	game.equipment["champion_greaves"] = "iron_golem"
	fx = game.equipment_fx("iron_golem")
	_check(fx.get("taunt", false) == true, "two challenge pieces grant taunt")
	game.equipment.clear()
	game.equipment["bone_flute"] = "iron_golem"
	game.equipment["war_drum"] = "iron_golem"
	fx = game.equipment_fx("iron_golem")
	_check(int(fx.get("summon", 0)) == 6, "two warhost pieces grant the summon tier")
	game.equipment.clear()
	game.equipment["sealing_knife"] = "iron_golem"
	game.equipment["dispel_glyph"] = "iron_golem"
	fx = game.equipment_fx("iron_golem")
	_check(fx.get("dispel", false) == true, "two nullify pieces grant dispel")

	# resurrect: falls once, rises at30% of max, then stays down
	var risen := battle._make_card({"name": "Risen", "type": "melee", "strength": 10,
			"fx": {"resurrect": 30}})
	risen["strength"] = 0
	battle.player_field = [risen, null, null, null, null, null]
	battle.player_reserve = []
	battle.enemy_field = [{"name": "Bot", "type": "melee", "strength": 9, "fx": {}, "effects": {}}, null, null, null, null, null]
	battle.enemy_reserve = []
	battle.result = ""
	battle._resolve_deaths()
	_check(int(risen["strength"]) == 3, "resurrect lifts the fallen at30% of max")
	risen["strength"] = 0
	battle._resolve_deaths()
	_check(int(risen["strength"]) == 0, "resurrect happens only once")

	# trample: killing excess crushes another foe
	var charger := battle._make_card({"name": "Charger", "type": "ranged", "strength": 10,
			"fx": {"trample": 100}})
	var victim := {"name": "First", "type": "melee", "strength": 4, "fx": {}, "effects": {}}
	var second := {"name": "Second", "type": "melee", "strength": 20, "fx": {}, "effects": {}}
	battle.enemy_field = [victim, second, null, null, null, null]
	battle.log_lines.clear()
	battle._strike(charger, victim, "player", 0, 0)
	_check(int(victim["strength"]) == 0 and int(second["strength"]) == 14,
			"trample carries the6 excess to another foe")

	# taunt: the enemy must answer the banner
	var banner := battle._make_card({"name": "Banner", "type": "melee", "strength": 60, "fx": {"taunt": true}})
	var friend := battle._make_card({"name": "Friend", "type": "melee", "strength": 60})
	battle.player_field = [banner, friend, null, null, null, null]
	battle.player_reserve = []
	battle.enemy_field = [{"name": "Bot", "type": "ranged", "strength": 8, "fx": {}, "effects": {}}, null, null, null, null, null]
	battle.enemy_reserve = []
	battle.result = ""
	var friend_hp := int(friend["strength"])
	for _i in range(5):
		battle._enemy_turn()
	_check(int(friend["strength"]) == friend_hp and int(banner["strength"]) < 60,
			"taunt pulls every enemy attack onto the banner")

	# summon: hollow sentinel fills the line when reserves run dry
	var drummer := battle._make_card({"name": "Drummer", "type": "melee", "strength": 40, "fx": {"summon": 6}})
	var deadmate := battle._make_card({"name": "Fallen", "type": "melee", "strength": 0})
	deadmate["strength"] = 0
	battle.player_field = [drummer, deadmate, null, null, null, null]
	battle.player_reserve = []
	battle.log_lines.clear()
	battle._fill_side("player")
	_check(battle.player_field[1] is Dictionary and int(battle.player_field[1]["strength"]) == 6
			and str(battle.player_field[1]["name"]) == "Hollow Sentinel",
			"summon raises a hollow ally into the broken line")

	# dispel: shatters the shield before the blow lands
	var nullifier := battle._make_card({"name": "Nullifier", "type": "ranged", "strength": 8, "fx": {"dispel": true}})
	var shielded := {"name": "Shielded", "type": "melee", "strength": 12,
			"fx": {"protect": 0}, "shield": 5, "effects": {}}
	battle.log_lines.clear()
	battle._strike(nullifier, shielded, "player", 0, 0)
	_check(int(shielded.get("shield", 0)) == 0 and int(shielded["strength"]) == 4,
			"dispel unmakes the ward, full blow lands")

	battle.player_field = []
	battle.enemy_field = []

	# --- four pieces of one set reach the top tier -----------------------
	game.equipment.clear()
	game.equipment["everflame_heart"] = "iron_golem"
	game.equipment["ankh_relic"] = "iron_golem"
	game.equipment["rebirth_bracelet"] = "iron_golem"
	game.equipment["pilgrim_staff"] = "iron_golem"
	fx = game.equipment_fx("iron_golem")
	_check(int(fx.get("resurrect", 0)) == 60,
			"four secondwind pieces reach the top resurrect tier")
	game.equipment.clear()

	# --- regen ticks at the card's turn ----------------------------------
	made["strength"] = 5
	made["fx"] = {"regen": 3}
	battle.log_lines.clear()
	battle._tick_effects(made, "player", 0)
	_check(int(made["strength"]) == 8, "regen restores Strength on the card's turn")

	if failures == 0:
		print("equipment fx smoke: all checks passed")
	else:
		print("equipment fx smoke: %d FAILED" % failures)
	quit(failures)


func _check(condition: bool, message: String) -> void:
	if condition:
		print("  ok  ", message)
	else:
		failures += 1
		print("FAIL  ", message)
