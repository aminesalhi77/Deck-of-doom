extends SceneTree

# Pass-8/10 battle presentation probe: melee jump stamps, ranged arrival
# stamps, per-turn decay events, status attach clocks, reduced-motion gating.
# Presentation-only — rules are covered by battle_smoke.
# godot --headless --path . --script res://tests/pass8_battle_fx_probe.gd

const FX = preload("res://scripts/fx_director.gd")

var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	# Load the desktop script after the project autoloads have initialized; a
	# top-level preload resolves its AudioManager singleton too early under
	# `--script` and prevents this presentation-only probe from running.
	await process_frame
	var d = load("res://scripts/desktop.gd").new()
	d.game.reduced_motion = false
	_check(d.battle.start(d.game, 0), "battle starts for presentation probe")
	d.modal = "battle"
	d.fx = FX.new()
	d.elapsed = 0.0

	_check(
		(
			FX.BATTLE_VFX_COLUMNS == 8
			and FX.BATTLE_VFX_ROWS == 12
			and int(FX.BATTLE_VFX.get_width()) == 1024
			and int(FX.BATTLE_VFX.get_height()) == 1536
		),
		"Three.js battle atlas imports as 12 rows of eight Godot frames"
	)
	var battle_elements := ["fire", "frost", "poison", "lightning"]
	for index in range(battle_elements.size()):
		var element := str(battle_elements[index])
		_check(
			(
				FX.battle_vfx_row(element, "projectile") == index
				and FX.battle_vfx_row(element, "ranged_impact") == index + 4
				and FX.battle_vfx_row(element, "melee") == index + 8
			),
			"%s maps to ranged travel, ranged impact, and warrior slash rows" % element
		)
	d.fx.game = d.game
	d.fx._build_pools()
	_check(
		d.fx.battle_vfx("fire", "melee", Vector2(100, 100)),
		"Godot can spawn a Three.js fire-warrior effect"
	)
	var spawned_fx: Array = d.fx._burst_life.keys()
	if not spawned_fx.is_empty():
		var melee_sprite: Sprite2D = spawned_fx[0]
		var start_frame := melee_sprite.frame
		_check(
			melee_sprite.texture == FX.BATTLE_VFX and start_frame == 8 * 8,
			"warrior effect selects the correct atlas row"
		)
		d.fx._update_bursts(0.2)
		_check(
			melee_sprite.frame > start_frame and melee_sprite.frame < start_frame + 8,
			"Godot advances the animated warrior frames within their row"
		)
	d.fx.clear_all()
	d.fx.projectile(Vector2.ZERO, Vector2(180, 160), "frost")
	_check(
		(
			d.fx._flights.size() == 1
			and bool(d.fx._flights[0].get("battle_vfx", false))
			and d.fx._flights[0]["sprite"].texture == FX.BATTLE_VFX
		),
		"ranged elemental travel uses the same Three.js atlas in Godot"
	)
	d.fx.clear_all()
	d.game.reduced_motion = true
	_check(
		not d.fx.battle_vfx("poison", "melee", Vector2.ZERO),
		"reduced motion suppresses the animated Three.js atlas effect"
	)
	d.game.reduced_motion = false

	# Projectile profiles exist for every element plus the default shot.
	_check(
		(
			FX.flight_duration("fire") == 0.46
			and FX.flight_duration("lightning") == 0.24
			and FX.flight_duration("frost") == 0.40
			and FX.flight_duration("poison") == 0.52
			and FX.flight_duration("") == 0.42
		),
		"per-element flight durations are exposed"
	)
	_check(
		(
			FX.PROJ_SPRITES.size() == 5
			and int(FX.PROJ_SPRITES["fire"].get_width()) == 96
			and int(FX.PROJ_SPRITES["frost"].get_width()) == 96
		),
		"five 96px projectile sprites are loaded"
	)

	# Melee strike: the attacker card jumps, impact is stamped at the hit moment.
	d.battle.select_player(0)
	d.battle.attack_target(0)
	d._update_battle_fx()
	_check(
		str(d.lunge.get("key", "")) == "p0", "melee strike lunges the attacker toward the target"
	)
	var melee_stamp := -1.0
	var saw_damage_data := false
	for event in d.battle.fx_events:
		if str(event["kind"]) == "damage" and not event.get("data", {}).is_empty():
			saw_damage_data = true
			melee_stamp = float(d.fx_spawn.get(int(event["seq"]), -1.0))
	_check(saw_damage_data, "strike events carry presentation metadata")
	_check(melee_stamp >= d.elapsed + 0.1, "melee impact lands at the hit moment, not at launch")
	# (The enemy's counter-punch may re-mark its own target, so accept any
	# live mark — the player's strike event itself is asserted above.)
	_check(
		str(d.target_mark.get("key", "")) != "" and float(d.target_mark.get("t", -1.0)) >= 0.0,
		"a struck card is marked for the hit frame"
	)

	# Lunge curve: out, hold, back.
	var curve: Callable = d._lunge_curve
	_check(
		(
			curve.call(0.0) == 0.0
			and absf(curve.call(0.45) - 1.0) < 0.001
			and curve.call(1.0) == 0.0
			and curve.call(2.0) == 0.0
		),
		"lunge curve eases out, holds and returns"
	)

	# Ranged strike: launch now, number/slash stamped at arrival time.
	d.battle.start(d.game, 0)
	d.fx_spawn.clear()
	d.fx_impact_done.clear()
	d.lunge = {"key": "", "target": "", "t": -1.0}
	d.elapsed = 10.0
	d.battle.player_card(0)["type"] = "ranged"
	d.battle.select_player(0)
	d.battle.attack_target(0)
	d._update_battle_fx()
	var ranged_stamp := -1.0
	for event in d.battle.fx_events:
		if str(event["kind"]) == "damage" and bool(event.get("data", {}).get("ranged", false)):
			ranged_stamp = float(d.fx_spawn.get(int(event["seq"]), -1.0))
	_check(ranged_stamp > d.elapsed + 0.2, "ranged impact waits for the projectile arrival")
	_check(str(d.lunge.get("key", "")) != "p0", "ranged attacks do not lunge their attacker")

	# Elemental strike attaches a status clock on the defender.
	d.battle.start(d.game, 0)
	d.fx_spawn.clear()
	d.fx_impact_done.clear()
	d.status_attach.clear()
	d.elapsed = 20.0
	d.battle.enemy_card(0)["strength"] = 99  # keep the defender alive so the status lands
	d.battle.player_card(0)["element"] = "frost"
	d.battle.select_player(0)
	d.battle.attack_target(0)
	d._update_battle_fx()
	_check(d.status_attach.has("e0/frost"), "status attach clock is set on the defender")

	# Per-turn reduction: the holder's fire ticks down with decay + break events.
	d.battle.start(d.game, 0)
	d.fx_spawn.clear()
	d.status_tick.clear()
	d.status_out.clear()
	d.elapsed = 30.0
	d.battle.player_card(0)["effects"]["fire"] = 1
	d.battle.select_player(0)
	d.battle.attack_target(0)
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
	_check(d.status_tick.has("p0/fire"), "decay lights the countdown tick clock")
	_check(d.status_out.has("p0/fire"), "break lights the dissolve-out clock")

	# Reduced motion: no jump travel, no future impact stamps.
	d.game.reduced_motion = true
	d.battle.start(d.game, 0)
	d.fx_spawn.clear()
	d.fx_impact_done.clear()
	d.lunge = {"key": "", "target": "", "t": -1.0}
	d.target_mark = {"key": "", "t": -1.0}
	d.elapsed = 50.0
	d.battle.select_player(0)
	d.battle.attack_target(0)
	d._update_battle_fx()
	_check(
		str(d.lunge.get("key", "")) == "" and str(d.target_mark.get("key", "")) == "",
		"reduced motion skips the jump and target frame"
	)
	for event in d.battle.fx_events:
		if str(event["kind"]) == "damage" and not event.get("data", {}).is_empty():
			var stamp := float(d.fx_spawn.get(int(event["seq"]), -1.0))
			_check(stamp <= d.elapsed, "reduced motion keeps impacts immediate")
	_check(
		d._battle_card_rect.call(Rect2(40, 175, 240, 330), "p0") == Rect2(40, 175, 240, 330),
		"reduced motion keeps the card box put"
	)
	d.game.reduced_motion = false

	# Card rect math: mid-jump the box travels toward the target and swells.
	d.lunge = {"key": "p0", "target": "e0", "t": 60.0}
	d.elapsed = 60.0 + 0.45 * 0.5
	var moved: Rect2 = d._battle_card_rect.call(Rect2(40, 175, 240, 330), "p0")
	_check(moved.position.x > 40.0, "mid-jump the attacker box has travelled forward")
	_check(moved.size.x > 240.0, "mid-jump the attacker box has scaled up")
	d.elapsed = 60.0 + 10.0  # well past LUNGE_DURATION
	var settled: Rect2 = d._battle_card_rect.call(Rect2(40, 175, 240, 330), "p0")
	_check(settled == Rect2(40, 175, 240, 330), "a finished jump leaves the box put")

	# The pooled FX nodes are created outside a scene tree in this probe; free
	# them explicitly so the standalone script does not report test-only leaks.
	d.fx.free()
	d.free()
	if failures == 0:
		print("PASS8_BATTLE_FX_PROBE_DONE")
	quit(1 if failures > 0 else 0)


func _check(condition: bool, message: String) -> void:
	if condition:
		return
	failures += 1
	print("FAIL: " + message)
