extends SceneTree

const GAME = preload("res://scripts/game_state.gd")
const LEVEL_GAIN := 2
const SAVE = "user://deck_of_doom_sparring_test.json"
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	# --- state: slots, unlocks, drills, level-ups ---
	_cleanup()
	var state = GAME.new()
	state.save_path = SAVE
	state.rng.seed = 4242
	_check(state.sparring_unlocked == 1, "one slot opens with the pit")
	_check(state.sparring_unlock_cost(0) == -1, "the open slot has no unlock price")
	_check(state.sparring_unlock_cost(1) == 500, "the second slot prices at 500 coins")
	_check(state.sparring_unlock_cost(2) == -2, "slots unlock in order")
	state.coins = 0
	_check(not state.unlock_sparring(1)["ok"] and state.coins == 0, "unlock without funds is refused")
	state.coins = 500
	var unlock: Dictionary = state.unlock_sparring(1)
	_check(unlock["ok"] and state.coins == 0 and state.sparring_unlocked == 2, "unlock spends coins and opens the slot")
	_check(not state.unlock_sparring(1)["ok"], "an open slot cannot be bought twice")
	_check(not state.start_training(1, "not_a_unit")["ok"], "unknown unit refused")
	_check(not state.start_training(5, "warden")["ok"], "locked slot refuses drills")
	var stranger := ""
	for unit in state.all_units():
		if not state.owned.has(str(unit["id"])):
			stranger = str(unit["id"])
			break
	_check(stranger != "" and not state.start_training(0, stranger)["ok"], "unrecruited unit refused")
	var trainee := ""
	for unit in state.all_units():
		if state.owned.has(str(unit["id"])):
			trainee = str(unit["id"])
			break
	_check(trainee != "", "a recruited unit exists for training")
	var start: Dictionary = state.start_training(0, trainee)
	_check(start["ok"], "the drill starts")
	_check(state.sparring_time_left(0) > 0.0, "the clock is running")
	_check(not state.sparring_ready(0), "a running drill is not ready")
	_check(not state.start_training(1, trainee)["ok"], "one unit cannot drill twice")
	_check(not state.claim_training(0)["ok"], "a running drill cannot be claimed")
	# Expire the clock, then claim manually.
	state.sparring_slots[0]["ends_at"] = Time.get_unix_time_from_system() - 1.0
	_check(state.sparring_ready(0), "an expired drill is ready")
	var before_level := state.unit_level(trainee)
	var before_strength := int(state.unit_by_id(trainee)["strength"])
	var claim: Dictionary = state.claim_training(0)
	_check(claim["ok"] and int(claim["level"]) == before_level + 1, "claim raises the level")
	_check(int(state.unit_by_id(trainee)["strength"]) == before_strength + LEVEL_GAIN,
			"level-up adds its strength gain")
	_check(str(state.sparring_slots[0].get("unit", "")) == "", "the slot frees after the claim")
	_check(not state.claim_training(0)["ok"], "an empty slot cannot be claimed")
	# Persistence: unlock, levels and the clock survive a reload.
	state.coins = 1200
	state.unlock_sparring(2)
	var started_again: Dictionary = state.start_training(1, trainee)
	_check(started_again["ok"], "a second slot trains after unlocking")
	state.load_save()
	_check(state.sparring_unlocked == 3, "unlocks persist")
	_check(state.unit_level(trainee) == before_level + 1, "training levels persist")
	_check(str(state.sparring_slots[1].get("unit", "")) == trainee, "the running drill persists")

	# --- desktop: the world circle opens the pit, pickers assign units ---
	var desktop = load("res://scenes/desktop.tscn").instantiate()
	root.add_child(desktop)
	await process_frame
	desktop.game = state
	desktop.transitions_enabled = false
	# The desktop scene can start the first-run intro before this isolated game
	# fixture is assigned; dismiss that shell state so the marker click reaches
	# the World route under test.
	desktop.opening_intro_active = false
	desktop.opening_intro_closing = false
	var sparring_place: Dictionary = {}
	for place in desktop.WORLD_PLACES:
		if str(place["id"]) == "sparring":
			sparring_place = place
	_check(not sparring_place.is_empty(), "the world map carries the sparring pit circle")
	desktop.modal = ""     # the world map is the empty modal
	desktop.world_offset = 720.0
	desktop.target_offset = 720.0
	var marker: Vector2 = desktop._world_marker_position(sparring_place)
	desktop._desktop_click(marker)
	_check(desktop.modal == "sparring", "the circle opens the sparring pit")
	# Index 3 stays locked (the state section opened three slots). The card
	# opens its details first; the action then gives the live affordability or
	# progression refusal without changing the unlock count.
	desktop._desktop_click(desktop._sparring_slot_rect(3).get_center() + desktop.PAGE_CENTER_OFFSET)
	_check(desktop.sparring_info == 3, "a locked stand opens its slot details")
	desktop._desktop_click(desktop._sp_info_action().get_center() + desktop.PAGE_CENTER_OFFSET)
	_check(desktop.notice != "" and desktop.game.sparring_unlocked == 3,
			"a locked slot reports its unlock refusal without granting an extra stand")
	desktop._desktop_click(desktop._sp_info_closebtn().get_center() + desktop.PAGE_CENTER_OFFSET)
	# Find the free slot (one holds the running drill) and open its picker.
	var free_slot := -1
	for i in range(2):
		if str(desktop.game.sparring_slots[i].get("unit", "")) == "":
			free_slot = i
	_check(free_slot >= 0, "one slot is free for the picker")
	if free_slot >= 0:
		desktop._desktop_click(
				desktop._sparring_slot_rect(free_slot).get_center() + desktop.PAGE_CENTER_OFFSET
		)
		_check(desktop.sparring_info == free_slot, "an empty stand opens its slot details")
		desktop._desktop_click(desktop._sp_info_action().get_center() + desktop.PAGE_CENTER_OFFSET)
		_check(desktop.sparring_pick == free_slot and desktop.sparring_info == -1,
				"the slot's Choose a Unit action opens the picker")
		var picker_row := -1
		var row := 0
		for unit in desktop.game.all_units():
			var uid := str(unit["id"])
			if not desktop.game.owned.has(uid):
				continue
			var busy := false
			for slot in desktop.game.sparring_slots:
				if str(slot.get("unit", "")) == uid:
					busy = true
			if not busy and picker_row < 0:
				picker_row = row
			row += 1
		_check(picker_row >= 0, "the picker offers a free unit")
		desktop._desktop_click(
				desktop._sparring_picker_rect(picker_row).get_center() + desktop.PAGE_CENTER_OFFSET
		)
		_check(desktop.sparring_pick == -1, "choosing closes the picker")
	_cleanup()
	if failures == 0:
		print("Sparring pit smoke tests passed")
	quit(1 if failures > 0 else 0)

func _cleanup() -> void:
	for path in [SAVE, SAVE + ".tmp"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("Sparring pit smoke test failed: " + message)
		failures += 1
