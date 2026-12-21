extends SceneTree

const GAME = preload("res://scripts/game_state.gd")
const SAVE = "user://deck_of_doom_summon_txn_test.json"
var failures := 0

class FailingSave extends "res://scripts/game_state.gd":
	func _replace_save_file(_from_path: String, _to_path: String) -> Error:
		return ERR_CANT_CREATE

func _initialize() -> void:
	_cleanup()
	var state = GAME.new()
	state.save_path = SAVE
	state.rng.seed = 12345
	_check(state._pool_valid(), "summon pool validates")
	_check(not state.summon(5)["ok"], "unsupported count rejected")
	_check(not state.summon(1)["ok"] and state.coins == 0, "insufficient funds rejected without mutation")
	state.coins = 100
	var one: Dictionary = state.summon(1)
	_check(one["ok"], "single summon commits with exact funds")
	_check(state.summon_count == 1, "counter advances once")
	_check(state.summon_history.size() == 1, "one receipt recorded")
	var receipt: Dictionary = one["receipt"]
	_check(receipt["count"] == 1 and receipt["results"].size() == 1, "receipt describes the batch")
	_check(state.coins == 100 - 100 + int(receipt["refunds"]), "debit and refund reconcile")
	_check(state.owned.size() >= 10, "collection only grows")
	# Deterministic persistence round trip.
	var restored = GAME.new()
	restored.save_path = SAVE
	restored.load_save()
	_check(restored.summon_count == state.summon_count and restored.owned == state.owned, "summon state persists")
	_check(restored.summon_history.size() == 1, "history persists")
	# Guarantee seam: pure helpers, exact expectations.
	var all_common := ["warden", "guard", "lancer", "sentinel", "warden", "guard", "lancer", "sentinel", "warden", "guard"]
	_check(not state._ids_have_rare_plus(all_common), "all-common batch detected")
	_check(state._ids_have_rare_plus(["tide_wraith"]), "rare+ batch detected")
	# Twenty seeded ten-pulls must all satisfy the disclosed guarantee.
	state.coins = 1000000
	for trial in range(20):
		state.rng.seed = 4000 + trial
		var ten: Dictionary = state.summon(10)
		_check(ten["ok"], "ten summon commits (trial %d)" % trial)
		var ids: Array = []
		for entry in ten["receipt"]["results"]:
			ids.append(str(entry["id"]))
		_check(state._ids_have_rare_plus(ids), "ten-pull guarantee holds (trial %d)" % trial)
		_check(ids.size() == 10, "ten-pull yields ten results (trial %d)" % trial)
	# Direct commit seam on a fresh state: one known duplicate, one known new unit.
	var craft_state = GAME.new()
	craft_state.save_path = SAVE + ".craft"
	craft_state.coins = 1000
	var batch: Dictionary = craft_state._commit_batch(2, 200, ["warden", "ash_colossus"])
	_check(batch["ok"], "crafted batch commits")
	var batch_receipt: Dictionary = batch["receipt"]
	_check(craft_state.coins == 825, "crafted debit minus one dupe refund reconciles")
	_check(int(batch_receipt["refunds"]) == 25, "known duplicate refunds exactly 25")
	_check(craft_state.summon_history.size() == 1, "crafted batch appends one receipt")
	_check(craft_state.owned.has("ash_colossus") and craft_state.owned.count("warden") == 1, "new unit grants and duplicates never copy")
	# Save failure rolls the entire batch back.
	var failing = FailingSave.new()
	failing.save_path = SAVE + ".failing"
	failing.coins = 500
	var before_owned: Array = failing.owned.duplicate()
	var failed: Dictionary = failing.summon(1)
	_check(not failed["ok"] and "cancelled" in str(failed["error"]), "save failure reports cancellation")
	_check(failing.coins == 500 and failing.owned == before_owned and failing.summon_history.is_empty(), "save failure rolls back coins, collection and history")
	# v3/v4 sequential progress migrates to stable connected-map node IDs.
	var legacy = GAME.new()
	legacy.save_path = SAVE + ".legacy"
	var file := FileAccess.open(legacy.save_path, FileAccess.WRITE)
	file.store_string(JSON.stringify({"version": 3, "coins": 40, "selected": ["warden", "scout", "guard", "archer", "lancer", "slinger", "veteran", "bowyer"], "completed": 2}))
	file.close()
	legacy.load_save()
	_check(legacy.owned.size() == 10 and legacy.artifacts_owned.size() == 3, "v3 save migrates to the starter collection")
	_check(not legacy.opening_seen, "v3 save defaults the new opening flag to unseen")
	_check(legacy.completed == 2 and legacy.campaign_stage_cleared(0) and legacy.campaign_stage_cleared(1), "v3 linear clears map to stable node IDs")
	_check(legacy.campaign_next_stage() == 3, "migrated progress unlocks the first long-road stage")
	_check(legacy.save(), "migrated v3 save writes")
	var written: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(legacy.save_path))
	_check(int(written.get("version", 0)) == GAME.SAVE_VERSION, "migration upgrades the save version")
	var version_four = GAME.new()
	version_four.save_path = SAVE + ".v4"
	file = FileAccess.open(version_four.save_path, FileAccess.WRITE)
	file.store_string(JSON.stringify({"version": 4, "coins": 90, "completed": 4}))
	file.close()
	version_four.load_save()
	_check(not version_four.opening_seen, "v4 save defaults the new opening flag to unseen")
	_check(version_four.completed == 4 and version_four.campaign_next_stage() == 3, "v4 progress retains the old guardian and surfaces new optional roads")
	_check(version_four.campaign_stage_cleared(9) and version_four.campaign_stage_unlocked(10), "v4 guardian clear still opens the next biome")
	_check(version_four.save(), "migrated v4 save writes")
	written = JSON.parse_string(FileAccess.get_file_as_string(version_four.save_path))
	_check(int(written.get("version", 0)) == GAME.SAVE_VERSION, "v4 migration upgrades the save version")
	var version_five = GAME.new()
	version_five.save_path = SAVE + ".v5"
	file = FileAccess.open(version_five.save_path, FileAccess.WRITE)
	file.store_string(JSON.stringify({"version": 5, "coins": 123,
			"campaign_cleared": {"city_entry": true, "city_north": true}, "stars": {"0": 3, "3": 2}}))
	file.close()
	version_five.load_save()
	_check(version_five.completed == 2 and not version_five.opening_seen, "v5 campaign progress migrates and intro defaults unseen")
	_check(int(version_five.stars.get("city_entry", 0)) == 3 and int(version_five.stars.get("city_boss", 0)) == 2,
			"legacy numeric star indices map through the original stable-ID list")
	_check(version_five.save(), "migrated v5 save writes")
	written = JSON.parse_string(FileAccess.get_file_as_string(version_five.save_path))
	_check(int(written.get("version", 0)) == GAME.SAVE_VERSION and written.has("opening_seen")
			and not bool(written.get("opening_seen", true))
			and written.get("stars", {}).has("city_entry"), "v5 migration writes stable stars in the current format")
	var version_six = GAME.new()
	version_six.save_path = SAVE + ".v6"
	file = FileAccess.open(version_six.save_path, FileAccess.WRITE)
	file.store_string(JSON.stringify({
		"version": 6, "coins": 1234, "owned": ["warden", "archer"],
		"campaign_cleared": {"city_entry": true, "city_north": true, "city_boss": true},
		"stars": {"0": 3, "1": 2, "3": 1},
		"card_ranks": {"warden": 4, "archer": 2, "ash_colossus": 5},
		"card_skill_levels": {"archer": 2, "ash_colossus": 3},
	}))
	file.close()
	version_six.load_save()
	_check(version_six.completed == 3 and version_six.campaign_stage_unlocked(10),
			"v6 stable clears preserve the next-biome unlock")
	_check(int(version_six.stars.get("city_entry", 0)) == 3
			and int(version_six.stars.get("city_north", 0)) == 2
			and int(version_six.stars.get("city_boss", 0)) == 1,
			"v6 stage-indexed stars survive the 100-stage reorder")
	_check(version_six.card_rank("warden") == 4 and version_six.card_rank("archer") == 2
			and not version_six.card_ranks.has("ash_colossus"),
			"card ranks migrate only for owned cards")
	_check(version_six.card_skill_level("archer") == 2
			and not version_six.card_skill_levels.has("ash_colossus"),
			"skill levels migrate only for owned cards")
	_check(version_six.save(), "migrated v6 save writes")
	written = JSON.parse_string(FileAccess.get_file_as_string(version_six.save_path))
	_check(int(written.get("version", 0)) == GAME.SAVE_VERSION
			and written.get("stars", {}).has("city_boss")
			and written.get("card_ranks", {}).get("warden", 0) == 4,
			"v6 migration writes stable campaign and per-card progression state")

	# --- pass-10 C: sigil banners, tokens and per-banner pity ---
	state.tokens = 5000
	_check(not state.summon_on_banner("void", 1)["ok"], "unknown banner rejected")
	state.banner_pity["azure"] = 49
	var guaranteed: Dictionary = state.summon_on_banner("azure", 1)
	_check(guaranteed["ok"], "banner pull commits with tokens")
	_check(state.tokens == 5000 - 25, "banner pull spends its token price")
	_check(int(state.banner_pity["azure"]) == 0, "the guarantee resets the pity counter")
	_check(str(guaranteed["receipt"]["results"][0]["rarity"]) == "epic",
			"a full pity guarantees the banner's epic")
	_check(str(guaranteed["receipt"].get("banner", "")) == "azure", "receipt names its banner")
	var saw_reset := false
	for i in range(80):
		if not state.summon_on_banner("azure", 1)["ok"]:
			break
		var last: Dictionary = state.summon_history[0]
		var rolled: String = str(last["results"][0]["rarity"])
		if GAME.RARITY_ORDER.find(rolled) >= GAME.RARITY_ORDER.find("rare"):
			saw_reset = int(state.banner_pity["azure"]) == 0
			if saw_reset:
				break
	_check(saw_reset, "pulling the featured tier or better resets pity to zero")
	state.banner_pity["azure"] = 17
	state.banner_pity["verdant"] = 5
	state.summon_on_banner("verdant", 1)
	var verdant_after: int = int(state.banner_pity["verdant"])
	_check(int(state.banner_pity["azure"]) == 17 and (verdant_after == 0 or verdant_after == 6),
			"each banner keeps its own independent pity counter")
	state.tokens = 0
	_check(not state.summon_on_banner("verdant", 1)["ok"] and state.tokens == 0,
			"insufficient tokens reject the pull")
	_check(state.summon_on_banner("verdant", 1)["error"].find("tokens") >= 0,
			"the refusal names the token currency")
	_cleanup()
	if failures == 0:
		print("Summon transaction smoke tests passed")
	quit(1 if failures > 0 else 0)

func _cleanup() -> void:
	for path in [SAVE, SAVE + ".tmp", SAVE + ".craft", SAVE + ".craft.tmp", SAVE + ".failing", SAVE + ".failing.tmp", SAVE + ".legacy", SAVE + ".legacy.tmp", SAVE + ".v4", SAVE + ".v4.tmp", SAVE + ".v5", SAVE + ".v5.tmp", SAVE + ".v6", SAVE + ".v6.tmp"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("Summon transaction smoke test failed: " + message)
		failures += 1
