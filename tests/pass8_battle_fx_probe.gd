extends SceneTree

# Pass-8 battle presentation probe: lunge/impact stamps, ranged arrival
# stamps, per-turn decay events, status attach clocks, guarded strikes and
# reduced-motion gating. Presentation-only — rules are covered by battle_smoke.
# godot --headless --path . --script res://tests/pass8_battle_fx_probe.gd

const DESKTOP = preload("res://scripts/desktop.gd")
const FX = preload("res://scripts/fx_director.gd")

var failures := 0


func _initialize() -> void:
	var d = DESKTOP.new()
	d.game.reduced_motion = false
	_check(d.battle.start(d.game, 0), "battle starts for presentation probe")
	d.modal = "battle"
	d.fx = FX.new()
	d.elapsed = 0.0

	# Projectile profiles exist for every element plus the default shot.
	_check(FX.flight_duration("fire") == 0.46 and FX.flight_duration("lightning") == 0.24
			and FX.flight_duration("frost") == 0.40 and FX.flight_duration("poison") == 0.52
			and FX.flight_duration("") == 0.42, "per-element flight durations are exposed")
	_check(FX.PROJ_SPRITES.size() == 5 and int(FX.PROJ_SPRITES["fire"].get_width()) == 96
			and int(FX.PROJ_SPRITES["frost"].get_width()) == 96,
			"five 96px projectile sprites are loaded")

	# Melee strike: attacker lunges, impact is stamped at the hit moment.
	d.battle.player_attack()
	d._update_battle_fx()
	_check(str(d.lunge["side"]) == "player", "melee strike lunges the attacker toward the target")
	var melee_stamp := -1.0
	var saw_damage_data := false
	for event in d.battle.fx_events:
		if str(event["kind"]) == "damage" and not event.get("data", {}).is_empty():
			saw_damage_data = true
			melee_stamp = float(d.fx_spawn.get(int(event["seq"]), -1.0))
	_check(saw_damage_data, "strike events carry presentation metadata")
	_check(melee_stamp >= d.elapsed + 0.1, "melee impact lands at the hit moment, not at launch")
	_check(str(d.target_mark["side"]) in ["player", "enemy"] and float(d.target_mark["t"]) >= 0.0,
			"the struck side is marked for the hit frame")

	# Lunge curve: out, hold, back.
	var curve: Callable = d._lunge_curve
	_check(curve.call(0.0) == 0.0 and absf(curve.call(0.45) - 1.0) < 0.001
			and curve.call(1.0) == 0.0 and curve.call(2.0) == 0.0,
			"lunge curve eases out, holds and returns")

	# Ranged strike: launch now, number/slash stamped at arrival time.
	d.battle.start(d.game, 0)
	d.fx_spawn.clear()
	d.fx_impact_done.clear()
	d.lunge = {"side": "", "t": -1.0}
	d.elapsed = 10.0
	d.battle.player_front()["type"] = "ranged"
	d.battle.player_attack()
	d._update_battle_fx()
	var ranged_stamp := -1.0
	for event in d.battle.fx_events:
		if str(event["kind"]) == "damage" and bool(event.get("data", {}).get("ranged", false)):
			ranged_stamp = float(d.fx_spawn.get(int(event["seq"]), -1.0))
	_check(ranged_stamp > d.elapsed + 0.2,
			"ranged impact waits for the projectile arrival")
	_check(str(d.lunge["side"]) != "player", "ranged attacks do not lunge their attacker")

	# Elemental strike attaches a status clock on the defender.
	d.battle.start(d.game, 0)
	d.fx_spawn.clear()
	d.fx_impact_done.clear()
	d.status_attach.clear()
	d.elapsed = 20.0
	d.battle.enemy_front()["strength"] = 99   # keep the defender alive so the status lands
	d.battle.player_front()["element"] = "frost"
	d.battle.player_attack()
	d._update_battle_fx()
	_check(d.status_attach.has("enemy/frost"), "status attach clock is set on the defender")

	# Per-turn reduction: the holder's fire ticks down with decay + break events.
	d.battle.start(d.game, 0)
	d.fx_spawn.clear()
	d.status_tick.clear()
	d.status_out.clear()
	d.elapsed = 30.0
	d.battle.player_front()["effects"]["fire"] = 1
	d.battle.player_attack()
	var saw_decay := false
	var saw_break := false
	for event in d.battle.fx_events:
		if str(event["kind"]) == "decay" and str(event["element"]) == "fire":
			saw_decay = true
			_check(int(event["amount"]) == 0, "decay reports the remaining turns after the tick")
		if str(event["kind"]) == "break" and str(event["element"]) == "fire":
			saw_break = true
	_check(saw_decay, "fire emits a per-turn decay event")
	_check(saw_break, "fire emits a break event when the duration ends")
	d._update_battle_fx()
	_check(d.status_tick.has("player/fire"), "decay lights the countdown tick clock")
	_check(d.status_out.has("player/fire"), "break lights the dissolve-out clock")

	# Guarded strike: the enemy hit is flagged reduced for the bubble text.
	d.battle.start(d.game, 0)
	d.fx_spawn.clear()
	d.fx_impact_done.clear()
	d.elapsed = 40.0
	d.battle.player_guard()
	d.battle.player_attack()
	var saw_reduced := false
	for event in d.battle.fx_events:
		if str(event["kind"]) == "damage" and not event.get("data", {}).is_empty() \
				and bool(event.get("data", {}).get("reduced", false)):
			saw_reduced = true
	_check(saw_reduced, "guarded enemy strikes carry the reduced flag")

	# Reduced motion: no lunge travel, no future impact stamps.
	d.game.reduced_motion = true
	d.battle.start(d.game, 0)
	d.fx_spawn.clear()
	d.fx_impact_done.clear()
	d.lunge = {"side": "", "t": -1.0}
	d.target_mark = {"side": "", "t": -1.0}
	d.elapsed = 50.0
	d.battle.player_attack()
	d._update_battle_fx()
	_check(str(d.lunge["side"]) == "" and str(d.target_mark["side"]) == "",
			"reduced motion skips the lunge and target frame")
	for event in d.battle.fx_events:
		if str(event["kind"]) == "damage" and not event.get("data", {}).is_empty():
			var stamp := float(d.fx_spawn.get(int(event["seq"]), -1.0))
			_check(stamp <= d.elapsed, "reduced motion keeps impacts immediate")
	_check(d._battle_card_rect.call(Rect2(850, 500, 280, 420), "player", false)
			== Rect2(850, 500, 280, 420), "reduced motion keeps the card box put")
	d.game.reduced_motion = false

	# Card rect math: lunge offsets the box toward the defender and back.
	d.lunge = {"side": "player", "t": 60.0}
	d.elapsed = 60.0 + 0.45 * 0.5
	var moved: Rect2 = d._battle_card_rect.call(Rect2(850, 500, 280, 420), "player", false)
	_check(moved.position.x > 850.0, "mid-lunge the attacker box has travelled forward")
	_check(moved.size.x > 280.0, "mid-lunge the attacker box has scaled up")
	var hero_rect: Rect2 = d._battle_card_rect.call(Rect2(850, 500, 280, 420), "player", true)
	_check(hero_rect.position.x == 850.0, "heroes never lunge")

	if failures == 0:
		print("PASS8_BATTLE_FX_PROBE_DONE")
	quit(1 if failures > 0 else 0)


func _check(condition: bool, message: String) -> void:
	if condition:
		return
	failures += 1
	print("FAIL: " + message)
