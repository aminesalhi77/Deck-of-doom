extends SceneTree

var failures := 0

const GAME = preload("res://scripts/game_state.gd")
const BATTLE = preload("res://scripts/battle.gd")
const TEST_SAVE = "user://deck_of_doom_progression_test.json"

class FailingSave extends "res://scripts/game_state.gd":
	func _replace_save_file(_from_path: String, _to_path: String) -> Error:
		return ERR_CANT_CREATE

# Uses its own test file and never modifies the player's normal save.
func _initialize() -> void:
	var state = GAME.new()
	state.save_path = TEST_SAVE
	state.coins = 100
	_check(state.toggle_artifact("ash_blade", "wayfarer"), "equip starter artifact")
	_check(state.modified_card(GAME.HERO)["strength"] == 20, "flat bonus applies to hero")
	_check(state.upgrade_artifact("ash_blade"), "upgrade costs coins")
	_check(state.coins == 75 and state.modified_card(GAME.HERO)["strength"] == 21, "upgrade applies and spends 25")
	_check(state.toggle_artifact("ash_blade", "warden"), "move item to another card")
	_check(state.modified_card(GAME.HERO)["strength"] == 18, "artifact cannot be on two cards")
	_check(state.toggle_artifact("rune_seal", "warden"), "equip percentage artifact")
	_check(state.modified_card(state.unit_by_id("warden"))["strength"] == 16, "flat and percentage bonus")
	_check(state.move_unit("scout", -1) and state.selected[0] == "scout", "move unit earlier")
	_check(not state.move_unit("scout", -1) and state.selected[0] == "scout", "cannot move earlier than first slot")
	_check(state.move_unit("scout", 1) and state.selected[0] == "warden", "move unit later")
	_check(not state.move_unit("scout", 2), "invalid direction rejected")
	var battle = BATTLE.new()
	_check(battle.start(state, 0), "start a battle with equipped cards")
	_check(battle.player_roster[1]["strength"] == 16, "battle uses equipped strength")
	var restored = GAME.new()
	restored.save_path = TEST_SAVE
	restored.load_save()
	_check(restored.coins == 75 and restored.equipment.get("ash_blade") == "warden", "coins and equipment persist")
	_check(restored.upgrades.get("ash_blade") == 1, "upgrade persists")
	_check(restored.mark_stage_won(0) == 60, "first clear reward")
	_check(restored.mark_stage_won(0) == 20, "replay reward")
	_check(restored.mark_stage_won(3) == 0, "guardian cannot award coins before either fork")
	_check(restored.completed == 1 and restored.coins == 155, "rewards and progression")
	var again = GAME.new()
	again.save_path = TEST_SAVE
	again.load_save()
	_check(again.completed == 1 and again.coins == 155, "reward and progression persist")
	_check(restored.mark_stage_won(1, 7) == 92, "first clear pays the three-star bonus")
	_check(int(restored.stars.get("city_north", 0)) == 3, "three stars recorded by stable campaign ID")
	_check(restored.mark_stage_won(1, 1) == 20 and int(restored.stars.get("city_north", 0)) == 3, "replay pays flat and keeps best stars")
	_check(restored.mark_stage_won(0, 7) == 20 and int(restored.stars.get("city_entry", 0)) == 3, "replay raises stored stars without extra coins")
	# --- pass-10 H: card skills and passive slots ---
	var archer_skill: Dictionary = state.skill_for(state.unit_by_id("archer"))
	_check(str(archer_skill.get("name", "")) == "SCORCH", "fire units carry the scorch skill")
	var scout_skill: Dictionary = state.skill_for(state.unit_by_id("scout"))
	_check(str(scout_skill.get("name", "")) == "DEEP CHILL", "frost units carry deep chill")
	var veteran_skill: Dictionary = state.skill_for(state.unit_by_id("veteran"))
	_check(str(veteran_skill.get("name", "")) == "REGENERATE", "explicit passives surface as skills")
	_check(state.passive_slots("common") == 1 and state.passive_slots("rare") == 2
			and state.passive_slots("legendary") == 3, "rarities open more passive slots")
	_check(state.passive_slots("legendary") > state.passive_slots("common"), "slot count grows with rarity")

	# Per-card ranks and skill levels are independent, owned-only and persistent.
	var mastery = GAME.new()
	mastery.save_path = TEST_SAVE + ".mastery"
	mastery.coins = 5000
	var warden_base := int(mastery.modified_card(mastery.unit_by_id("warden"))["strength"])
	_check(mastery.card_rank("warden") == 1 and mastery.card_skill_level("warden") == 0,
			"owned cards start at rank one with an untrained skill")
	_check(mastery.card_rank_upgrade_cost("warden") == 100
			and mastery.card_skill_upgrade_cost("warden") == 200,
			"rank and skill have separate disclosed upgrade costs")
	_check(not bool(mastery.upgrade_card_rank("ash_colossus").get("ok", false)),
			"unowned cards cannot be ranked")
	var rank_upgrade: Dictionary = mastery.upgrade_card_rank("warden")
	_check(bool(rank_upgrade.get("ok", false)) and mastery.card_rank("warden") == 2
			and int(mastery.modified_card(mastery.unit_by_id("warden"))["strength"]) == warden_base + 1,
			"rank two adds one Strength without changing its innate skill")
	var skill_upgrade: Dictionary = mastery.upgrade_card_skill("warden")
	_check(bool(skill_upgrade.get("ok", false)) and mastery.card_skill_level("warden") == 1
			and mastery.card_rank("warden") == 2,
			"skill level advances independently from card rank")
	_check(mastery.card_skill_effect_summary("warden") == "3 damage per turn-start tick for 2 turns.",
			"skill panel reports the trained scorch damage")
	var skill_battle = BATTLE.new()
	var trained_target: Dictionary = skill_battle._make_card({"name": "Target", "type": "ranged", "strength": 20})
	skill_battle._apply_element(trained_target, "fire", "player", 0, mastery.card_skill_level("warden"))
	skill_battle._tick_effects(trained_target, "enemy", 0)
	_check(int(trained_target["strength"]) == 17,
			"trained fire skill carries its extra damage into the status tick")
	_check(bool(mastery.upgrade_card_skill("scout").get("ok", false)), "frost skill can be trained per card")
	var frozen_target: Dictionary = skill_battle._make_card({"name": "Frozen Target", "type": "melee", "strength": 20})
	skill_battle._apply_element(frozen_target, "frost", "player", 0, mastery.card_skill_level("scout"))
	_check(int(frozen_target["effects"].get("frost", 0)) == 2,
			"trained frost extends the freeze duration")
	_check(bool(mastery.upgrade_card_skill("veteran").get("ok", false)), "passive skill can be trained")
	var trained_healer: Dictionary = skill_battle._make_card({
		"name": "Trained Veteran", "type": "melee", "strength": 10,
		"passive": "regenerate", "skill_level": mastery.card_skill_level("veteran")})
	trained_healer["strength"] = 5
	skill_battle._apply_passive(trained_healer, false)
	_check(int(trained_healer["strength"]) == 7, "trained regeneration restores its leveled amount")
	var mastery_reload = GAME.new()
	mastery_reload.save_path = mastery.save_path
	mastery_reload.load_save()
	_check(mastery_reload.card_rank("warden") == 2 and mastery_reload.card_skill_level("warden") == 1
			and mastery_reload.card_skill_level("scout") == 1 and mastery_reload.card_skill_level("veteran") == 1,
			"card ranks and per-card skill levels survive reload")
	var failing_mastery = FailingSave.new()
	failing_mastery.save_path = TEST_SAVE + ".failing"
	failing_mastery.coins = 100
	var failed_rank: Dictionary = failing_mastery.upgrade_card_rank("warden")
	_check(not bool(failed_rank.get("ok", false)) and failing_mastery.coins == 100
			and failing_mastery.card_rank("warden") == 1,
			"failed save rolls back both rank and coins")

	# --- elemental families: same archetype, themed variants, themed skill ---
	_check(state.family_units("archer").size() == 4 and state.family_units("scout").size() == 4
			and state.family_units("slinger").size() == 4 and state.family_units("lancer").size() == 4,
			"each family covers all four elements (base + three themes)")
	var family_elements: Dictionary = {}
	for member in state.family_units("archer"):
		family_elements[str(member["element"])] = true
	_check(family_elements.size() == 4, "the archer family spans fire, frost, lightning and poison")
	_check(state.family_units("shaolin").size() == 4, "the four Shaolin brothers form one family")
	var shaolin_elements: Dictionary = {}
	for brother in state.family_units("shaolin"):
		shaolin_elements[str(brother["element"])] = true
	_check(shaolin_elements.size() == 4, "each Shaolin brother carries a different element")
	var frost_archer: Dictionary = state.unit_by_id("frost_archer")
	_check(str(frost_archer.get("family", "")) == "archer" and str(frost_archer.get("element", "")) == "frost",
			"frost archer is a themed archer card")
	_check(str(state.skill_for(frost_archer).get("name", "")) == "DEEP CHILL",
			"each theme carries its element's skill")
	_check(str(state.skill_for(state.unit_by_id("ember_scout")).get("name", "")) == "SCORCH",
			"ember scout carries scorch")
	_check(str(state.skill_for(state.unit_by_id("storm_slinger")).get("name", "")) == "SURGE",
			"storm sling")
	_check(str(state.skill_for(state.unit_by_id("grave_lancer")).get("name", "")) == "VENOM",
			"grave lancer carries venom")
	for path in [TEST_SAVE, TEST_SAVE + ".tmp", TEST_SAVE + ".mastery", TEST_SAVE + ".mastery.tmp",
			TEST_SAVE + ".failing", TEST_SAVE + ".failing.tmp"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	if failures == 0:
		print("Progression smoke tests passed")
	quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("Progression smoke test failed: " + message)
		failures += 1
