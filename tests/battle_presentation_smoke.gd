extends SceneTree

const GAME = preload("res://scripts/game_state.gd")
const BATTLE = preload("res://scripts/battle.gd")

var failures := 0


# Run after importing with Godot 4.7:
# godot --headless --path . --script res://tests/battle_presentation_smoke.gd
func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var desktop = load("res://scenes/desktop.tscn").instantiate()
	root.add_child(desktop)
	await process_frame

	desktop.game = GAME.new()
	desktop.game.save_path = "user://deck_of_doom_battle_presentation_test.json"
	desktop.fx.game = desktop.game
	desktop.modal = "battle"
	_check(desktop.battle.start(desktop.game, 0), "battle fixture starts")

	var player_before: Array = desktop.battle.player_field.duplicate(true)
	var enemy_before: Array = desktop.battle.enemy_field.duplicate(true)
	var player_reserve_before: Array = desktop.battle.player_reserve.duplicate(true)
	var enemy_reserve_before: Array = desktop.battle.enemy_reserve.duplicate(true)
	var rng_before: int = desktop.battle.rng.state
	var history_before: Array = desktop.battle.history.duplicate(true)

	_emit_and_check(desktop, "heal", "player", 8, 2, "+8 HP", Vector2(0, -18), true)
	_emit_and_check(desktop, "evade", "enemy", 0, 4, "EVADED", Vector2(0, -18), false)
	_emit_and_check(desktop, "summon", "player", 14, 0, "SUMMONED  +14", Vector2(0, -18), true)

	_check(
		(
			desktop.battle.player_field == player_before
			and desktop.battle.enemy_field == enemy_before
			and desktop.battle.player_reserve == player_reserve_before
			and desktop.battle.enemy_reserve == enemy_reserve_before
		),
		"support-event playback leaves field cards and reserves unchanged"
	)
	_check(
		desktop.battle.rng.state == rng_before and desktop.battle.history == history_before,
		"support-event playback consumes no combat RNG and writes no battle history"
	)

	# Reduced motion keeps the same event text and anchor, but creates no
	# travelling rings, bursts, or temporary light pools.
	desktop.game.reduced_motion = true
	desktop.fx.clear_all()
	desktop.fx_spawn.clear()
	desktop.fx_impact_done.clear()
	desktop._fx_max_seq = 0
	desktop.battle.fx_events.clear()
	desktop.battle.fx_seq = 0
	_emit_and_check(desktop, "heal", "player", 8, 2, "+8 HP", Vector2(0, -18), true)
	_emit_and_check(desktop, "evade", "enemy", 0, 4, "EVADED", Vector2(0, -18), false)
	_emit_and_check(desktop, "summon", "player", 14, 0, "SUMMONED  +14", Vector2(0, -18), true)
	for label in desktop.fx._texts:
		if label.visible:
			_check(
				float(label.get("rise")) == 0.0 and not bool(label.get("pop")),
				"reduced-motion support text is static and does not scale-pop"
			)
	_check(
		(
			desktop.fx._glow_life.is_empty()
			and desktop.fx._ping_life.is_empty()
			and desktop.fx._burst_life.is_empty()
			and desktop.fx._flights.is_empty()
		),
		"reduced-motion support feedback adds no animated light or VFX"
	)
	_check(
		(
			desktop.battle.player_field == player_before
			and desktop.battle.enemy_field == enemy_before
			and desktop.battle.rng.state == rng_before
		),
		"reduced-motion playback leaves the committed battle state unchanged"
	)

	desktop.game.reduced_motion = false
	_check_ability_cues(desktop)
	_check_committed_ability_metadata()
	desktop.game.reduced_motion = true
	_check_reduced_ability_cue(desktop)
	_check_battle_result_language(desktop)
	_check_battle_guide_layout(desktop)

	if failures == 0:
		print("Battle presentation smoke tests passed")
	quit(1 if failures > 0 else 0)


func _emit_and_check(
	desktop,
	kind: String,
	side: String,
	amount: int,
	slot: int,
	expected_text: String,
	offset: Vector2,
	expect_burst: bool
) -> void:
	var text_count_before := _visible_text_count(desktop.fx)
	var glow_count_before: int = desktop.fx._glow_life.size()
	var ping_count_before: int = desktop.fx._ping_life.size()
	var burst_count_before: int = desktop.fx._burst_life.size()
	desktop.battle._emit_fx(side, kind, amount, "", {"slot": slot})
	var seq := int(desktop.battle.fx_events[-1]["seq"])
	desktop._update_battle_fx()

	var label = _find_text(desktop.fx, expected_text)
	_check(label != null, "%s event displays '%s'" % [kind, expected_text])
	if label != null:
		var expected_position: Vector2 = desktop._battle_slot_above_center(side, slot) + offset
		_check(
			label.position == expected_position,
			"%s feedback is anchored above its affected card" % kind
		)
		_check(
			label.position.y < desktop._battle_slot_rect(side, slot).position.y,
			"%s cue begins above the affected card's top edge" % kind
		)
		if desktop.game.reduced_motion:
			_check(
				float(label.get("rise")) == 0.0 and not bool(label.get("pop")),
				"%s text remains still under reduced motion" % kind
			)

	if desktop.game.reduced_motion:
		_check(
			(
				desktop.fx._glow_life.size() == glow_count_before
				and desktop.fx._ping_life.size() == ping_count_before
				and desktop.fx._burst_life.size() == burst_count_before
			),
			"%s reduced-motion cue skips glow, ring and burst" % kind
		)
	else:
		_check(
			desktop.fx._glow_life.size() == glow_count_before + 1,
			"%s cue adds one bounded localized glow" % kind
		)
		_check(
			desktop.fx._ping_life.size() == ping_count_before + 1,
			"%s cue adds one bounded localized ring" % kind
		)
		_check(
			desktop.fx._burst_life.size() == burst_count_before + (1 if expect_burst else 0),
			"%s cue uses the intended burst treatment" % kind
		)

	var text_count_after := _visible_text_count(desktop.fx)
	var glow_count_after: int = desktop.fx._glow_life.size()
	var ping_count_after: int = desktop.fx._ping_life.size()
	var burst_count_after: int = desktop.fx._burst_life.size()
	desktop._update_battle_fx()
	_check(
		(
			_visible_text_count(desktop.fx) == text_count_after
			and desktop.fx._glow_life.size() == glow_count_after
			and desktop.fx._ping_life.size() == ping_count_after
			and desktop.fx._burst_life.size() == burst_count_after
			and desktop.fx_spawn.has(seq)
		),
		"%s presentation event is consumed once" % kind
	)
	_check(text_count_after == text_count_before + 1, "%s cue uses one pooled label" % kind)


func _check_ability_cues(desktop) -> void:
	var cases: Array = [
		{
			"ability": "crit",
			"kind": "ability",
			"amount": 10,
			"element": "",
			"label": "CRITICAL",
			"burst": true
		},
		{
			"ability": "savage",
			"kind": "ability",
			"amount": 10,
			"element": "",
			"label": "FRENZY",
			"burst": true
		},
		{
			"ability": "reaper",
			"kind": "ability",
			"amount": 10,
			"element": "",
			"label": "REAPER",
			"burst": true
		},
		{
			"ability": "dispel",
			"kind": "ability",
			"amount": 10,
			"element": "",
			"label": "DISPEL",
			"burst": true
		},
		{
			"ability": "piercing",
			"kind": "ability",
			"amount": 10,
			"element": "",
			"label": "PIERCING",
			"burst": true
		},
		{
			"ability": "protect",
			"kind": "ability",
			"amount": 10,
			"element": "",
			"label": "PROTECTED",
			"burst": true
		},
		{
			"ability": "shield",
			"kind": "ability",
			"amount": 10,
			"element": "",
			"label": "SHIELDED",
			"burst": true
		},
		{
			"ability": "thorns",
			"kind": "ability",
			"amount": 4,
			"element": "",
			"label": "THORNS  -4",
			"burst": true
		},
		{
			"ability": "lifesteal",
			"kind": "heal",
			"amount": 5,
			"element": "",
			"label": "LIFESTEAL  +5",
			"burst": true
		},
		{
			"ability": "chain",
			"kind": "damage",
			"amount": 6,
			"element": "lightning",
			"label": "CHAIN ARC  -6",
			"burst": true
		},
		{
			"ability": "trample",
			"kind": "damage",
			"amount": 6,
			"element": "",
			"label": "TRAMPLE  -6",
			"burst": true
		},
		{
			"ability": "taunt",
			"kind": "ability",
			"amount": 0,
			"element": "",
			"label": "TAUNT",
			"burst": true
		},
		{
			"ability": "cleanse",
			"kind": "break",
			"amount": 0,
			"element": "fire",
			"label": "CLEANSE",
			"burst": true
		},
		{
			"ability": "regen",
			"kind": "heal",
			"amount": 3,
			"element": "",
			"label": "REGEN  +3",
			"burst": true
		},
		{
			"ability": "regenerate",
			"kind": "heal",
			"amount": 3,
			"element": "",
			"label": "REGEN  +3",
			"burst": true
		},
		{
			"ability": "resurrect",
			"kind": "heal",
			"amount": 5,
			"element": "",
			"label": "REVIVED  +5",
			"burst": true
		},
		{
			"ability": "summon",
			"kind": "summon",
			"amount": 6,
			"element": "",
			"label": "SUMMONED  +6",
			"burst": true
		},
		{
			"ability": "evade",
			"kind": "evade",
			"amount": 0,
			"element": "",
			"label": "EVADED",
			"burst": false
		},
		{
			"ability": "stealth",
			"kind": "evade",
			"amount": 0,
			"element": "",
			"label": "STEALTH",
			"burst": true
		},
		{
			"ability": "scorch",
			"kind": "status",
			"amount": 2,
			"element": "fire",
			"label": "SCORCH",
			"burst": true
		},
		{
			"ability": "deep_chill",
			"kind": "status",
			"amount": 2,
			"element": "frost",
			"label": "DEEP CHILL",
			"burst": true
		},
		{
			"ability": "venom",
			"kind": "status",
			"amount": 2,
			"element": "poison",
			"label": "VENOM",
			"burst": true
		},
		{
			"ability": "surge",
			"kind": "status",
			"amount": 2,
			"element": "lightning",
			"label": "SURGE",
			"burst": true
		},
	]
	for index in range(cases.size()):
		var cue: Dictionary = cases[index]
		desktop.fx.clear_all()
		desktop.fx_spawn.clear()
		desktop.fx_impact_done.clear()
		desktop._fx_max_seq = 0
		desktop.battle.fx_events.clear()
		desktop.battle.fx_seq = 0
		var side := "player" if index % 2 == 0 else "enemy"
		var slot := index % 6
		var data := {"slot": slot, "ability": str(cue["ability"])}
		desktop.battle._emit_fx(
			side, str(cue["kind"]), int(cue["amount"]), str(cue["element"]), data
		)
		var seq := int(desktop.battle.fx_events[-1]["seq"])
		desktop._update_battle_fx()
		var label = _find_text(desktop.fx, str(cue["label"]))
		_check(label != null, "%s ability renders its distinct cue" % str(cue["ability"]))
		if label != null:
			var anchor: Vector2 = desktop._battle_slot_above_center(side, slot) + Vector2(0, -18)
			_check(
				label.position == anchor,
				"%s cue is centered above the affected card" % str(cue["ability"])
			)
			_check(
				label.position.y < desktop._battle_slot_rect(side, slot).position.y,
				"%s cue clears the card's top edge" % str(cue["ability"])
			)
		_check(
			desktop.fx._glow_life.size() == 1,
			"%s cue uses one localized glow" % str(cue["ability"])
		)
		_check(
			desktop.fx._ping_life.size() == 1,
			"%s cue uses one localized ring" % str(cue["ability"])
		)
		_check(
			desktop.fx._burst_life.size() >= (1 if bool(cue["burst"]) else 0),
			"%s cue uses its mapped burst treatment" % str(cue["ability"])
		)
		var text_count_after := _visible_text_count(desktop.fx)
		var glow_count_after: int = desktop.fx._glow_life.size()
		var ping_count_after: int = desktop.fx._ping_life.size()
		var burst_count_after: int = desktop.fx._burst_life.size()
		desktop._update_battle_fx()
		_check(
			(
				_visible_text_count(desktop.fx) == text_count_after
				and desktop.fx._glow_life.size() == glow_count_after
				and desktop.fx._ping_life.size() == ping_count_after
				and desktop.fx._burst_life.size() == burst_count_after
				and desktop.fx_spawn.has(seq)
			),
			"%s committed cue is consumed only once" % str(cue["ability"])
		)

	desktop.fx.clear_all()
	desktop.fx_spawn.clear()
	desktop.fx_impact_done.clear()
	desktop._fx_max_seq = 0
	desktop.battle.fx_events.clear()
	desktop.battle.fx_seq = 0
	desktop.battle._emit_fx("player", "ability", 8, "", {"slot": 2, "ability": "crit"})
	desktop._update_battle_fx()
	var first_label = _find_text(desktop.fx, "CRITICAL")
	desktop.elapsed += 0.1
	desktop.battle._emit_fx("player", "ability", 8, "", {"slot": 2, "ability": "savage"})
	desktop._update_battle_fx()
	var second_label = _find_text(desktop.fx, "FRENZY")
	var stack_anchor: Vector2 = desktop._battle_slot_above_center("player", 2)
	_check(
		first_label != null and second_label != null,
		"overlapping abilities across update ticks keep readable labels"
	)
	if first_label != null and second_label != null:
		_check(
			first_label.position == stack_anchor + Vector2(0, -18),
			"first ability uses the shared above-card anchor"
		)
		_check(
			second_label.position == stack_anchor + Vector2(0, -38),
			"following abilities stack above the same card"
		)


func _check_battle_guide_layout(desktop) -> void:
	var body_rect: Rect2 = desktop.BATTLE_GUIDE_BODY_RECT
	var rules: Array = desktop.BATTLE_GUIDE_RULES
	var final_rule_bottom: float = body_rect.position.y \
			+ float(rules.size() - 1) * desktop.BATTLE_GUIDE_BODY_LINE_STEP \
			+ body_rect.size.y
	var first_hint: Rect2 = desktop.BATTLE_GUIDE_FIRST_HINT_RECT
	var second_hint: Rect2 = desktop.BATTLE_GUIDE_SECOND_HINT_RECT
	_check(
		final_rule_bottom <= first_hint.position.y,
		"Battle field-guide rules leave a gap before the controller/mouse hints"
	)
	_check(
		first_hint.position.y + first_hint.size.y <= second_hint.position.y,
		"Battle field-guide instruction hints do not overlap"
	)


func _check_battle_result_language(desktop) -> void:
	var saved_result: String = desktop.battle.result
	var saved_selection: int = desktop.battle.selected
	var saved_reward_pending: bool = desktop.battle_reward_pending
	var saved_keyboard_focus: bool = desktop.battle_keyboard_focus
	var hint_idle: Dictionary = desktop._battle_keyboard_hint_copy()
	desktop.battle_keyboard_focus = true
	desktop.battle.selected = -1
	var hint_attacker: Dictionary = desktop._battle_keyboard_hint_copy()
	desktop.battle.selected = 0
	var hint_target: Dictionary = desktop._battle_keyboard_hint_copy()
	desktop.battle.result = "victory"
	desktop.battle_reward_pending = true
	var hint_reward_retry: Dictionary = desktop._battle_keyboard_hint_copy()
	var hint_variants: Array = [hint_idle, hint_attacker, hint_target, hint_reward_retry]
	var keyboard_hint_lines_fit := true
	for hint_variant in hint_variants:
		for hint_key in ["first", "second"]:
			var hint_line := str(hint_variant.get(hint_key, ""))
			var hint_width: float = desktop.SANS.get_string_size(
					hint_line, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
			keyboard_hint_lines_fit = keyboard_hint_lines_fit \
					and not hint_line.is_empty() \
					and hint_width <= desktop.BATTLE_KEYBOARD_HINT_RECT.size.x
	_check(str(hint_idle.get("first", "")).contains("MOUSE")
			and str(hint_idle.get("second", "")).contains("B / Y FOCUS")
			and str(hint_attacker.get("first", "")).contains("READY ATTACKER")
			and str(hint_target.get("first", "")).contains("LEGAL TARGET")
			and str(hint_reward_retry.get("first", "")).contains("REWARD SAVE PENDING")
			and keyboard_hint_lines_fit,
			"Battle keyboard instructions track the actual action state and fit the shared field hint slot")
	desktop.battle.result = saved_result
	desktop.battle.selected = saved_selection
	desktop.battle_reward_pending = saved_reward_pending
	desktop.battle_keyboard_focus = saved_keyboard_focus
	_check(
		desktop._battle_campaign_result_status(2) == "THIS RUN: 2 / 3 STARS  ·  REWARD SAVED",
		"Campaign victory states that its star reward is saved"
	)
	var saved_defeat_dungeon: String = desktop.battle_dungeon_id
	var saved_defeat_arena: int = desktop.battle_arena_tier
	desktop.battle_dungeon_id = ""
	desktop.battle_arena_tier = -1
	var defeat_copy: Dictionary = desktop._battle_defeat_copy()
	_check(
		str(defeat_copy.get("summary", "")).contains("COINS OR STARS")
			and str(defeat_copy.get("next_step", "")).contains("Campaign to retry"),
		"Campaign defeat states no reward was awarded and points to an available retry"
	)
	desktop.battle_dungeon_id = "vault_depths"
	defeat_copy = desktop._battle_defeat_copy()
	_check(
		str(defeat_copy.get("summary", "")).contains("ROOM REWARD")
			and str(defeat_copy.get("next_step", "")).contains("Dungeon"),
		"Dungeon defeat names the room reward and keeps the room retry route"
	)
	desktop.battle_dungeon_id = ""
	desktop.battle_arena_tier = 1
	defeat_copy = desktop._battle_defeat_copy()
	_check(
		str(defeat_copy.get("summary", "")).contains("NO PURSE")
			and str(defeat_copy.get("next_step", "")).contains("Arena"),
		"Arena defeat avoids a false purse promise and keeps the bout available"
	)
	desktop.battle_dungeon_id = saved_defeat_dungeon
	desktop.battle_arena_tier = saved_defeat_arena


func _check_reduced_ability_cue(desktop) -> void:
	desktop.fx.clear_all()
	desktop.fx_spawn.clear()
	desktop.fx_impact_done.clear()
	desktop._fx_max_seq = 0
	desktop.battle.fx_events.clear()
	desktop.battle.fx_seq = 0
	# Earlier normal-motion cases may have left unrelated fade clocks behind;
	# isolate the new reduced-motion break event before checking its clocks.
	desktop.status_out.clear()
	desktop.battle._emit_fx("enemy", "status", 2, "frost", {"slot": 1, "ability": "deep_chill"})
	desktop._update_battle_fx()
	var label = _find_text(desktop.fx, "DEEP CHILL")
	_check(label != null, "reduced motion retains elemental ability text")
	if label != null:
		_check(
			label.position == desktop._battle_slot_above_center("enemy", 1) + Vector2(0, -18),
			"reduced-motion ability text stays above its card"
		)
		_check(
			float(label.get("rise")) == 0.0 and not bool(label.get("pop")),
			"reduced-motion ability text is static"
		)
	desktop.battle._emit_fx("enemy", "break", 0, "frost", {"slot": 1, "ability": "deep_chill"})
	desktop._update_battle_fx()
	_check(
		desktop.status_out.is_empty(), "reduced motion does not start an animated status-fade clock"
	)
	_check(
		(
			desktop.fx._glow_life.is_empty()
			and desktop.fx._ping_life.is_empty()
			and desktop.fx._burst_life.is_empty()
			and desktop.fx._flights.is_empty()
		),
		"reduced-motion ability cue adds no animated lights or travel"
	)


func _check_committed_ability_metadata() -> void:
	var probe = BATTLE.new()
	_reset_probe(probe)
	var attacker := _probe_card(
		"Frenzied Reaper", 4, {"crit": 100, "savage": 50, "reaper": 50}, {"max_strength": 10}
	)
	var defender := _probe_card("Wounded", 3, {}, {"max_strength": 30})
	probe._strike(attacker, defender, "player", 2, 4)
	_check(
		int(defender["strength"]) == 0,
		"stacked attack abilities preserve their combined committed damage"
	)
	for ability in ["crit", "savage", "reaper"]:
		_check_probe_ability(
			probe, ability, "%s proc is attached to the committed strike" % ability
		)

	_reset_probe(probe)
	attacker = _probe_card("Nullifier", 10, {"dispel": true})
	defender = _probe_card("Shielded", 30, {}, {"shield": 5})
	probe._strike(attacker, defender, "player", 0, 1)
	_check_probe_ability(probe, "dispel", "dispel cue follows the shield break")
	_check(int(defender["shield"]) == 0, "dispel event is emitted after shield state commits")

	_reset_probe(probe)
	attacker = _probe_card("Attacker", 10)
	defender = _probe_card("Ward", 30, {"protect": 50, "shield": 5})
	probe._strike(attacker, defender, "player", 0, 1)
	_check_probe_ability(probe, "protect", "protection cue follows damage reduction")
	_check_probe_ability(probe, "shield", "shield cue follows pool absorption")
	_check(
		int(defender["shield"]) == 0 and int(defender["strength"]) == 30,
		"protection and shield feedback leave the original damage calculation intact"
	)

	_reset_probe(probe)
	attacker = _probe_card("Piercer", 10, {"piercing": true})
	defender = _probe_card("Ward", 30, {"protect": 50})
	probe._strike(attacker, defender, "player", 0, 1)
	_check_probe_ability(probe, "piercing", "piercing cue follows bypassing protection")
	_check(
		int(defender["strength"]) == 20,
		"piercing still bypasses protection without changing damage"
	)

	_reset_probe(probe)
	attacker = _probe_card("Attacker", 10)
	defender = _probe_card("Thorn Guard", 30, {"thorns": 4})
	probe._strike(attacker, defender, "player", 0, 1)
	_check_probe_ability(probe, "thorns", "thorns cue follows reflected damage")
	_check(int(attacker["strength"]) == 6, "thorns keeps its original reflected damage")

	_reset_probe(probe)
	attacker = _probe_card("Bloodbound", 5, {"lifesteal": 100}, {"max_strength": 10})
	defender = _probe_card("Target", 30)
	probe._strike(attacker, defender, "player", 0, 1)
	_check_probe_ability(probe, "lifesteal", "lifesteal cue follows committed healing")
	_check(int(attacker["strength"]) == 10, "lifesteal restores only its committed amount")

	_reset_probe(probe)
	attacker = _probe_card("Storm Caller", 6, {"chain": 100})
	defender = _probe_card("First", 30)
	var chained := _probe_card("Second", 10)
	probe.enemy_field = [defender, chained, null, null, null, null]
	probe._strike(attacker, defender, "player", 0, 0)
	_check_probe_ability(probe, "chain", "chain cue names its committed secondary hit")
	_check(int(chained["strength"]) == 4, "chain keeps its original secondary damage")

	_reset_probe(probe)
	attacker = _probe_card("Charger", 10, {"trample": 100})
	defender = _probe_card("First", 4)
	var trampled := _probe_card("Second", 20)
	probe.enemy_field = [defender, trampled, null, null, null, null]
	probe._strike(attacker, defender, "player", 0, 0)
	_check_probe_ability(probe, "trample", "trample cue names its committed excess hit")
	_check(int(trampled["strength"]) == 14, "trample keeps its original excess-damage rule")

	_reset_probe(probe)
	var cleaner := _probe_card("Purifier", 10, {"cleanse": true})
	cleaner["effects"] = {"fire": 2, "poison": 2}
	probe._tick_effects(cleaner, "player", 3)
	_check_probe_ability(probe, "cleanse", "cleanse cue follows removed statuses")
	_check(cleaner["effects"].is_empty(), "cleanse still removes both committed statuses")
	var cleanse_cue_count := 0
	for event in probe.fx_events:
		if str(event.get("kind", "")) != "break":
			continue
		var cleanse_data: Dictionary = event.get("data", {})
		_check(
			bool(cleanse_data.get("suppress_generic", false)),
			"each cleansed status suppresses its duplicate generic break feedback"
		)
		if str(cleanse_data.get("ability", "")) == "cleanse":
			cleanse_cue_count += 1
	_check(cleanse_cue_count == 1, "multiple purges produce one distinct CLEANSE label")

	_reset_probe(probe)
	var healer := _probe_card("Regenerator", 5, {"regen": 3}, {"max_strength": 10})
	probe._tick_effects(healer, "player", 2)
	_check_probe_ability(probe, "regen", "equipment regen cue follows actual healing")
	_check(int(healer["strength"]) == 8, "equipment regeneration keeps its original amount")

	_reset_probe(probe)
	var passive_healer := _probe_card(
		"Veteran", 5, {}, {"max_strength": 10, "passive": "regenerate"}
	)
	probe._apply_passive(passive_healer, false, "player", 1)
	_check_probe_ability(probe, "regenerate", "innate regeneration cue follows actual healing")
	_check(
		int(passive_healer["strength"]) == 6, "innate regeneration keeps its original healing rule"
	)

	_reset_probe(probe)
	var legacy_healer := _probe_card(
		"Legacy Veteran", 5, {}, {"max_strength": 10, "passive": "regenerate"}
	)
	probe._apply_passive(legacy_healer, false)
	_check(
		int(legacy_healer["strength"]) == 6 and probe.fx_events.is_empty(),
		"legacy two-argument passive calls retain healing without a false slot cue"
	)

	_reset_probe(probe)
	var risen := _probe_card("Risen", 0, {"resurrect": 50}, {"max_strength": 20})
	probe.player_field = [risen, null, null, null, null, null]
	probe._try_revive("player")
	_check_probe_ability(probe, "resurrect", "resurrection cue follows the once-only revival")
	_check(
		int(risen["strength"]) == 10 and bool(risen["resurrect_spent"]),
		"resurrection retains its once-only committed revive"
	)

	_reset_probe(probe)
	var drummer := _probe_card("Drummer", 40, {"summon": 6})
	var fallen := _probe_card("Fallen", 0)
	probe.player_field = [drummer, fallen, null, null, null, null]
	probe._fill_side("player")
	_check_probe_ability(probe, "summon", "summon cue follows the deployed sentinel")
	_check(
		(
			str(probe.player_field[1]["name"]) == "Hollow Sentinel"
			and int(probe.player_field[1]["strength"]) == 6
		),
		"summon feedback leaves the committed sentinel deployment unchanged"
	)

	_reset_probe(probe)
	var taunter := _probe_card("Banner", 40, {"taunt": true})
	var friend := _probe_card("Friend", 40)
	var enemy := _probe_card("Enemy", 8)
	probe.player_field = [taunter, friend, null, null, null, null]
	probe.enemy_field = [enemy, null, null, null, null, null]
	probe._enemy_turn()
	_check_probe_ability(probe, "taunt", "taunt cue follows the forced target selection")
	_check(
		int(taunter["strength"]) == 32 and int(friend["strength"]) == 40,
		"taunt still directs the enemy strike to its committed target"
	)

	var elemental_abilities := {
		"fire": "scorch", "frost": "deep_chill", "poison": "venom", "lightning": "surge"
	}
	for element in elemental_abilities:
		_reset_probe(probe)
		attacker = _probe_card("Elemental", 4)
		attacker["element"] = element
		defender = _probe_card("Target", 30)
		probe._strike(attacker, defender, "player", 0, 1)
		_check_probe_ability(
			probe,
			str(elemental_abilities[element]),
			"%s skill metadata follows its applied status" % element
		)
		_check(
			int(defender["effects"].get(str(element), 0)) > 0,
			"%s feedback follows the committed status application" % element
		)

	_reset_probe(probe)
	var burning := _probe_card("Burning", 10)
	burning["effects"] = {"fire": 1}
	probe._tick_effects(burning, "enemy", 4)
	_check_probe_ability(probe, "scorch", "scorch tick retains its originating ability cue")
	_check(int(burning["strength"]) == 8, "scorch feedback follows the original tick damage")

	_reset_probe(probe)
	attacker = _probe_card("Evader", 20, {"evade": 100})
	defender = _probe_card("Attacker", 5)
	probe._strike(defender, attacker, "enemy", 1, 0)
	_check_probe_ability(probe, "evade", "evade cue follows a committed dodge")
	_check(
		int(attacker["strength"]) == 20 and int(defender["strength"]) == 5,
		"evade still prevents damage and counter-damage"
	)

	_reset_probe(probe)
	attacker = _probe_card("Attacker", 5)
	defender = _probe_card("Shadow", 20, {"stealth": true})
	probe._strike(attacker, defender, "player", 0, 1)
	_check_probe_ability(probe, "stealth", "stealth cue follows its first-strike slip")
	_check(int(defender["strength"]) == 20, "stealth still slips the strike without damage")


func _reset_probe(probe) -> void:
	probe.fx_events.clear()
	probe.fx_seq = 0
	probe.log_lines.clear()
	probe.result = ""
	probe.player_field = [null, null, null, null, null, null]
	probe.enemy_field = [null, null, null, null, null, null]
	probe.player_reserve.clear()
	probe.enemy_reserve.clear()


func _probe_card(
	name: String, strength: int, fx: Dictionary = {}, extra: Dictionary = {}
) -> Dictionary:
	var card := {
		"name": name,
		"type": "ranged",
		"strength": strength,
		"max_strength": strength,
		"fx": fx.duplicate(true),
		"shield": int(fx.get("shield", 0)),
		"effects": {},
		"effect_power": {}
	}
	for key in extra:
		card[key] = extra[key]
	return card


func _check_probe_ability(probe, ability: String, message: String) -> void:
	var matched: Dictionary = {}
	for event in probe.fx_events:
		var data: Dictionary = event.get("data", {})
		if str(data.get("ability", "")) == ability:
			matched = event
			break
	_check(not matched.is_empty(), message)
	if not matched.is_empty():
		var data: Dictionary = matched.get("data", {})
		_check(
			data.has("slot") and str(matched.get("side", "")) in ["player", "enemy"],
			"%s event carries the affected side and slot" % ability
		)


func _find_text(fx, expected: String):
	for label in fx._texts:
		if label.visible and str(label.get("text")) == expected:
			return label
	return null


func _visible_text_count(fx) -> int:
	var count := 0
	for label in fx._texts:
		if label.visible:
			count += 1
	return count


func _check(condition: bool, message: String) -> void:
	if condition:
		print("PASS: " + message)
	else:
		failures += 1
		push_error("FAIL: " + message)
