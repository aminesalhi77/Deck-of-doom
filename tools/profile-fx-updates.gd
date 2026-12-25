extends SceneTree
## CPU-only microbenchmark for the pooled FX update loops.
## Run: godot --headless --path . --script res://tools/profile-fx-updates.gd
## Add `-- --fallback` to force the GDScript arc path. This does not measure
## rendering, GPU time, or end-to-end FPS on a target device.

const FX_SCRIPT := preload("res://scripts/fx_director.gd")
const DISSOLVE_TEXTURE: Texture2D = preload("res://assets/ui/coins/coin-spin.png")
const WARMUP_ITERATIONS := 1000
const MEASURE_ITERATIONS := 8000
const SAMPLE_COUNT := 7
const STEP_DELTA := 0.000001
const LIVE_DURATION := 1000000.0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var samples_usec: Array = []
	var force_fallback := OS.get_cmdline_user_args().has("--fallback")
	var arc_native := ClassDB.class_exists("DeckArcMotion") and not force_fallback
	for _sample_index in range(SAMPLE_COUNT):
		samples_usec.append(_measure_sample(force_fallback))
	var ordered: Array = samples_usec.duplicate()
	ordered.sort()
	var total_usec := 0.0
	for sample_value in samples_usec:
		total_usec += float(sample_value)
	var report := {
		"platform": OS.get_name(),
		"processor": OS.get_processor_name(),
		"logical_processors": OS.get_processor_count(),
		"godot": str(Engine.get_version_info().get("string", "unknown")),
		"arc_backend": "native" if arc_native else "gdscript_fallback",
		"workload": "12 flights, 14 bursts, 8 glows, 12 pings, 4 dissolves",
		"warmup_iterations": WARMUP_ITERATIONS,
		"iterations_per_sample": MEASURE_ITERATIONS,
		"samples": SAMPLE_COUNT,
		"median_us_per_iteration": float(ordered[int(ordered.size() / 2)]) / float(MEASURE_ITERATIONS),
		"mean_us_per_iteration": total_usec / float(ordered.size() * MEASURE_ITERATIONS),
		"sample_elapsed_us": samples_usec,
	}
	print("FX_UPDATE_PROFILE " + JSON.stringify(report))
	quit()


func _measure_sample(force_fallback: bool) -> float:
	var fx = FX_SCRIPT.new()
	fx.setup(null)
	if force_fallback:
		fx._arc_native_class = ""
	_prime_active_effects(fx)
	for _iteration in range(WARMUP_ITERATIONS):
		_step_updates(fx)
	var started_usec := Time.get_ticks_usec()
	for _iteration in range(MEASURE_ITERATIONS):
		_step_updates(fx)
	var elapsed_usec := Time.get_ticks_usec() - started_usec
	fx.free()
	return float(elapsed_usec)


func _prime_active_effects(fx) -> void:
	for index in range(fx.POOL_BURSTS):
		fx.burst("fire", Vector2(480.0 + float(index), 320.0), 0.9)
	for sprite in fx._burst_life.keys():
		var life: Dictionary = fx._burst_life[sprite]
		life["dur"] = LIVE_DURATION
	for index in range(fx.POOL_GLOWS):
		fx.glow("teal", Vector2(400.0 + float(index), 280.0), 220.0, LIVE_DURATION)
	for index in range(fx.POOL_PINGS):
		fx.ping(Vector2(620.0 + float(index), 420.0), Color("78c6c6"), 104.0, LIVE_DURATION)
	for index in range(fx.POOL_DISSOLVE):
		fx.dissolve(Rect2(100.0 + float(index) * 120.0, 300.0, 96.0, 128.0), DISSOLVE_TEXTURE)
	for sprite in fx._glow_life.keys():
		var life: Dictionary = fx._glow_life[sprite]
		life["dur"] = LIVE_DURATION
	for sprite in fx._ping_life.keys():
		var life: Dictionary = fx._ping_life[sprite]
		life["dur"] = LIVE_DURATION
	for sprite in fx._dissolve_life.keys():
		var life: Dictionary = fx._dissolve_life[sprite]
		life["dur"] = LIVE_DURATION
	for index in range(12):
		var sprite := Sprite2D.new()
		sprite.visible = true
		fx.add_child(sprite)
		var cfg := {
			"x0": 180.0 + float(index) * 12.0,
			"y0": 540.0,
			"x1": 1280.0 - float(index) * 8.0,
			"y1": 260.0,
			"peak": 70.0,
			"dur": LIVE_DURATION,
			"turns": 0.8,
			"reduced": false,
		}
		var kind := "coin" if index < 4 else "projectile"
		var item := {
			"sprite": sprite,
			"cfg": cfg,
			"native": fx._make_arc(cfg),
			"t": 0.0,
			"kind": kind,
			"done": Callable(),
		}
		if kind == "projectile":
			item["element"] = "fire"
			item["scale"] = 0.95
			item["battle_vfx"] = false
			item["battle_vfx_row"] = -1
		fx._flights.append(item)


func _step_updates(fx) -> void:
	fx._update_flights(STEP_DELTA)
	fx._update_bursts(STEP_DELTA)
	fx._update_pings(STEP_DELTA)
	fx._update_glows(STEP_DELTA)
	fx._update_dissolves(STEP_DELTA)
