extends SceneTree

const GAME = preload("res://scripts/game_state.gd")
const SAVE = "user://deck_of_doom_shop_txn_test.json"
var failures := 0

class FailingSave extends "res://scripts/game_state.gd":
	func _replace_save_file(_from_path: String, _to_path: String) -> Error:
		return ERR_CANT_CREATE

func _initialize() -> void:
	_cleanup()
	var state = GAME.new()
	state.save_path = SAVE
	_check(not state.purchase_artifact("ash_blade")["ok"], "starter relics are never sold")
	_check(not state.purchase_artifact("ember_idol")["ok"] and state.coins == 0, "purchase without funds is rejected")
	state.coins = 180
	var bought: Dictionary = state.purchase_artifact("ember_idol")
	_check(bought["ok"], "purchase commits with exact funds")
	_check(state.coins == 0 and state.artifacts_owned.has("ember_idol"), "purchase debits and grants together")
	_check(not state.purchase_artifact("ember_idol")["ok"], "duplicate purchase rejected")
	_check(state.toggle_artifact("ember_idol", "warden"), "owned relic can be equipped")
	_check(not state.toggle_artifact("tide_charm", "warden"), "unowned relic cannot be equipped")
	_check(not state.upgrade_artifact("tide_charm"), "unowned relic cannot be upgraded")
	var restored = GAME.new()
	restored.save_path = SAVE
	restored.load_save()
	_check(restored.artifacts_owned.has("ember_idol") and restored.equipment.get("ember_idol") == "warden", "purchase and equipment persist")
	_check(restored.coins == 0, "balance persists")
	# Save failure rolls the purchase back.
	var failing = FailingSave.new()
	failing.save_path = SAVE + ".failing"
	failing.coins = 500
	var failed: Dictionary = failing.purchase_artifact("grave_bell")
	_check(not failed["ok"] and "cancelled" in str(failed["error"]), "save failure reports cancellation")
	_check(failing.coins == 500 and not failing.artifacts_owned.has("grave_bell"), "save failure restores coins and collection")

	# Shop offers share the same save-before-success contract. A failed rename
	# must restore each currency and claimed/owned marker, not just report an error.
	failing.coins = 2000
	failing.tokens = 37
	var failure_coins_before: int = failing.coins
	var failure_tokens_before: int = failing.tokens
	var failed_daily: Dictionary = failing.claim_daily()
	_check(not failed_daily["ok"] and "rolled back" in str(failed_daily["error"]),
			"daily save failure reports a rolled-back claim")
	_check(failing.coins == failure_coins_before and failing.tokens == failure_tokens_before
			and failing.daily_claimed == "",
			"daily save failure restores balances and claim marker")
	var failure_artifacts_before: Array = failing.artifacts_owned.duplicate()
	var failed_weekly: Dictionary = failing.claim_weekly()
	_check(not failed_weekly["ok"] and "rolled back" in str(failed_weekly["error"]),
			"weekly save failure reports a rolled-back bundle")
	_check(failing.coins == failure_coins_before and failing.tokens == failure_tokens_before
			and failing.artifacts_owned == failure_artifacts_before and failing.weekly_claimed == "",
			"weekly save failure restores balances, relic ownership, and claim marker")
	var failed_supply: Dictionary = failing.buy_supply("supply_10")
	_check(not failed_supply["ok"] and "rolled back" in str(failed_supply["error"]),
			"supply save failure reports a rolled-back purchase")
	_check(failing.coins == failure_coins_before and failing.tokens == failure_tokens_before,
			"supply save failure restores both balances")
	var failed_pack: Dictionary = failing.buy_token_pack("crate_small")
	_check(not failed_pack["ok"] and "rolled back" in str(failed_pack["error"]),
			"token-pack save failure reports a rolled-back purchase")
	_check(failing.coins == failure_coins_before and failing.tokens == failure_tokens_before,
			"token-pack save failure restores both balances")

	# --- pass-10 D: daily, weekly, supplies, token crates ---
	state.coins = 2000
	var c0: int = state.coins
	var t0: int = state.tokens
	_check(state.can_claim_daily(), "a fresh save can claim the daily")
	var expected_grant: Dictionary = state.daily_variant()
	var daily: Dictionary = state.claim_daily()
	_check(daily["ok"] and state.tokens == t0 + int(expected_grant["tokens"])
			and state.coins == c0 + int(expected_grant["coins"]),
			"daily grants the day's rotating offer")
	_check(not state.can_claim_daily(), "the daily locks for the rest of the day")
	_check(not state.claim_daily()["ok"], "double claim refused")
	_check(state.can_claim_weekly(), "a fresh save can claim the weekly")
	var weekly: Dictionary = state.claim_weekly()
	_check(weekly["ok"], "weekly bundle commits")
	_check(state.tokens == t0 + int(expected_grant["tokens"]) + 100
			and state.coins == c0 + int(expected_grant["coins"]) - 750,
			"weekly spends its price and grants one hundred tokens")
	_check(state.artifacts_owned.has(str(weekly.get("relic", ""))), "weekly grants a relic")
	_check(not state.can_claim_weekly(), "weekly locks for the week")
	_check(not state.claim_weekly()["ok"], "double weekly refused")
	var supply: Dictionary = state.buy_supply("supply_10")
	_check(supply["ok"] and state.tokens == t0 + int(expected_grant["tokens"]) + 110,
			"supply trades coins for tokens")
	_check(not state.buy_supply("nope")["ok"], "unknown supply refused")
	state.coins = 0
	_check(not state.buy_supply("supply_50")["ok"], "supply without funds refused")
	state.coins = 250
	var crate: Dictionary = state.buy_token_pack("crate_small")
	_check(crate["ok"] and state.tokens == t0 + int(expected_grant["tokens"]) + 140 and state.coins == 0,
			"token crate trades coins for tokens")
	_check(not state.buy_token_pack("nope")["ok"], "unknown token crate refused")
	state.load_save()
	_check(not state.can_claim_daily() and not state.can_claim_weekly(), "offer claims persist")
	_check(int(state.banner_pity.get("verdant", -1)) >= 0, "pity counters persist with the offers")
	_check(str(state.artifact_by_id("grave_bell").get("rarity", "")) == "epic",
			"equipment carries its rarity for the market grouping")

	# --- pass-10 E: stars, named abilities and set bonuses ---
	_check(str(state.artifact_by_id("ember_idol").get("ability", "")) == "Cinder Heart",
			"equipment carries a named ability")
	_check(str(state.artifact_by_id("ash_blade").get("set", "")) == "standard",
			"equipment belongs to a set")
	_check(state.rarity_stars("common").length() == 5 and state.rarity_stars("common").begins_with("\u2605\u2606"),
			"common rarity shows one star")
	_check(state.rarity_stars("epic").begins_with("\u2605\u2605\u2605\u2605\u2606"),
			"epic rarity shows four stars")
	var warden: Dictionary = state.unit_by_id("warden")
	var plain: int = int(warden["strength"])
	state.equipment = {"ash_blade": "warden", "ward_plate": "warden"}
	var two_piece: int = int(state.modified_card(warden)["strength"])
	_check(two_piece == plain + 5 + int(floor(plain * 5 / 100.0)),
			"two set pieces grant a +5%% power-up on the card")
	var two_progress: Dictionary = state.set_progress("warden")
	_check(int(two_progress.get("standard", {}).get("pieces", 0)) == 2
			and int(two_progress.get("standard", {}).get("bonus", 0)) == 5,
			"set progress reports pieces and bonus")
	state.equipment = {"ash_blade": "warden", "ward_plate": "warden", "rune_seal": "warden"}
	var three_piece: int = int(state.modified_card(warden)["strength"])
	_check(three_piece == plain + 5 + int(floor(plain * 20 / 100.0)),
			"three set pieces grant +10%% (piece percent plus set percent)")
	state.equipment = {"ash_blade": "warden", "ward_plate": "warden", "rune_seal": "warden", "ember_idol": "warden"}
	var four_mixed: int = int(state.modified_card(warden)["strength"])
	_check(four_mixed == plain + 7 + int(floor(plain * 20 / 100.0)),
			"mixed loadouts stack: three standard pieces plus a lone ashen piece")
	state.equipment = {"ember_idol": "warden", "tide_charm": "warden", "grave_bell": "warden"}
	var ashen_three: int = int(state.modified_card(warden)["strength"])
	_check(ashen_three == plain + 6 + int(floor(plain * 18 / 100.0)),
			"the ashen circle set stacks flat and percent pieces with its bonus")
	state.equipment = {}

	# --- pass-10 G: Town Hall faction bindings ---
	_check(state.faction_boost("fire") == 0 and state.faction_cost("fire") == 250,
			"a fresh binding costs 250 and grants nothing yet")
	state.coins = 10000
	var bound: Dictionary = state.level_faction("fire")
	_check(bound["ok"] and state.faction_level("fire") == 1 and state.coins == 9750,
			"binding a faction spends its price and raises the level")
	_check(state.faction_boost("fire") == 2, "each level grants two percent")
	var archer: Dictionary = state.unit_by_id("archer")
	var archer_plain: int = int(archer["strength"])
	var archer_bound: int = int(state.modified_card(archer)["strength"])
	_check(archer_bound == archer_plain + int(floor(archer_plain * 2 / 100.0)),
			"faction percent applies to matching units")
	var warden_plain: int = int(state.unit_by_id("warden")["strength"])
	state.equipment = {}
	_check(int(state.modified_card(state.unit_by_id("warden"))["strength"]) == warden_plain,
			"faction percent skips non-matching units")
	state.faction_levels["fire"] = GAME_STATE_FACTION_MAX()
	_check(state.save(), "maxed-faction persistence fixture is written before reload")
	_check(state.faction_cost("fire") == -1, "a maxed binding cannot be bought")
	_check(not state.level_faction("fire")["ok"], "maxed binding refused")
	state.load_save()
	_check(state.faction_level("fire") == GAME_STATE_FACTION_MAX(), "faction levels persist")
	_cleanup()
	if failures == 0:
		print("Shop transaction smoke tests passed")
	quit(1 if failures > 0 else 0)

func _cleanup() -> void:
	for path in [SAVE, SAVE + ".tmp", SAVE + ".failing", SAVE + ".failing.tmp"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func GAME_STATE_FACTION_MAX() -> int:
	return 10

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("Shop transaction smoke test failed: " + message)
		failures += 1
