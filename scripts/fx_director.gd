extends Node2D
## Presentation-only FX director (GAME_RULES section 37).
##
## Pools sprite bursts, floating text, coin flights, projectiles, glows and
## card dissolves, and owns the screen-shake field. Every entry point takes
## only screen coordinates and visual parameters: this node never reads or
## writes combat state, rewards or saves. When reduced motion is on, flights
## resolve instantly, shake stays zero and pulses hold a static pose.
##
## Positions are root/screen space. Callers inside the page transform must add
## desktop.PAGE_CENTER_OFFSET themselves (the overlay pass draws in root space).

const COIN_SPIN := preload("res://assets/ui/coins/coin-spin.png")
const BURSTS := {
	"fire": preload("res://assets/production/fx/burst-fire.png"),
	"frost": preload("res://assets/production/fx/burst-frost.png"),
	"lightning": preload("res://assets/production/fx/burst-lightning.png"),
	"poison": preload("res://assets/production/fx/burst-poison.png"),
	"cleave": preload("res://assets/production/fx/burst-cleave.png"),
}
const SPARK := preload("res://assets/production/fx/hit-spark.png")
const STAR := preload("res://assets/production/fx/star-burst.png")
const SHIELD := preload("res://assets/production/fx/shield-hex.png")
const ARROW_UP := preload("res://assets/production/fx/arrow-up.png")
const ARROW_DOWN := preload("res://assets/production/fx/arrow-down.png")
const GLOWS := {
	"gold": preload("res://assets/production/fx/fx-glow-gold.png"),
	"teal": preload("res://assets/production/fx/fx-glow-teal.png"),
	"violet": preload("res://assets/production/fx/fx-glow-violet.png"),
	"green": preload("res://assets/production/fx/fx-glow-green.png"),
	"blue": preload("res://assets/production/fx/fx-glow-blue.png"),
	"steel": preload("res://assets/production/fx/fx-glow-steel.png"),
	"ember": preload("res://assets/production/fx/fx-glow-ember.png"),
}
# Original projectile sprites remain as neutral/unknown-element fallbacks;
# four elemental flights now use the Three.js-generated atlas below.
const PROJ_SPRITES := {
	"default": preload("res://assets/fx/proj-default.png"),
	"fire": preload("res://assets/fx/proj-fire.png"),
	"lightning": preload("res://assets/fx/proj-lightning.png"),
	"frost": preload("res://assets/fx/proj-frost.png"),
	"poison": preload("res://assets/fx/proj-poison.png"),
}
# Rendered by preview/battle_element_fx.html with Three.js and consumed as a
# native Godot Sprite2D atlas: 8 frames per row, twelve 128px effect rows.
const BATTLE_VFX := preload("res://assets/production/fx/battle-element-vfx.png")
const BATTLE_VFX_COLUMNS := 8
const BATTLE_VFX_ROWS := 12
const BATTLE_VFX_FRAMES := 8
const BATTLE_VFX_ROW := {
	"fire_projectile": 0,
	"frost_projectile": 1,
	"poison_projectile": 2,
	"lightning_projectile": 3,
	"fire_ranged_impact": 4,
	"frost_ranged_impact": 5,
	"poison_ranged_impact": 6,
	"lightning_ranged_impact": 7,
	"fire_melee": 8,
	"frost_melee": 9,
	"poison_melee": 10,
	"lightning_melee": 11,
}
# Flight profiles: Ball arcs (fire/lightning) vs flat Waves (frost/poison).
const FLIGHT := {
	"default": {"peak": 70.0, "turns": 0.8, "dur": 0.42, "scale": 0.95},
	"fire": {"peak": 130.0, "turns": 1.5, "dur": 0.46, "scale": 0.95},
	"lightning": {"peak": 45.0, "turns": 0.5, "dur": 0.24, "scale": 0.9},
	"frost": {"peak": 24.0, "turns": 0.0, "dur": 0.40, "scale": 1.15},
	"poison": {"peak": 60.0, "turns": 0.0, "dur": 0.52, "scale": 1.15},
}


const SHEEN_SHADER := preload("res://shaders/button_sheen.gdshader")
const SHIMMER_SHADER := preload("res://shaders/frame_shimmer.gdshader")
const GLOW_PULSE_SHADER := preload("res://shaders/glow_pulse.gdshader")
const DISSOLVE_SHADER := preload("res://shaders/card_dissolve.gdshader")
const NOISE_TEX := preload("res://shaders/fx-dissolve-noise.png")
const TEXT_FONT := preload("res://assets/fonts/DejaVuSerif-Bold.ttf")

const POOL_BURSTS := 14
const POOL_COINS := 22
const POOL_TEXTS := 12
const POOL_GLOWS := 8
const POOL_DISSOLVE := 4
const FRAME_GLOW_SHADER := preload("res://shaders/frame_glow.gdshader")
const GLOW_TEX := preload("res://assets/production/fx/fx-glow-steel.png")
const SPARK_TEX := preload("res://assets/production/fx/fx-spark.png")
const UI_PING_RING := preload("res://assets/production/fx/fx-ring.png")
const POOL_PINGS := 12

var game = null

var _time := 0.0
var _bursts: Array = []
var _coins: Array = []
var _texts: Array = []
var _glows: Array = []
var _pings: Array = []
var _dissolves: Array = []
var _flights: Array = []
var _shake_native: Object = null
var _shake_fallback := {"active": false, "elapsed": 0.0, "intensity": 0.0, "duration": 0.0}
var _arc_native_class := ""
var _sheen_sprite: Sprite2D = null
var _sheen_mat: ShaderMaterial = null
var _shimmer_sprite: Sprite2D = null
var _shimmer_mat: ShaderMaterial = null
var _glow_mat: ShaderMaterial = null
# Frame-chase light + impact sparks: pooled TEXTURE sprites (no canvas
# vector drawing) driven by the C++ FrameBeam / ImpactBurst cores.
var _frame_regs: Dictionary = {}      # rect-key -> {rect, xform, color, tier}
var _frame_sprites: Array = []
var _frame_native: Object = null
var _frame_mat: ShaderMaterial = null
var _spark_sprites: Array = []
var _spark_native: Object = null
var _spark_tint := Color.WHITE
var _spark_offset := Vector2.ZERO


class FloatText:
	extends Control
	var text := ""
	var color := Color.WHITE
	var font: Font = null
	var font_size := 22
	var age := 0.0
	var duration := 1.2
	var rise := 54.0
	var pop := true

	func _process(delta: float) -> void:
		if not visible:
			return
		age += delta
		queue_redraw()
		if age >= duration:
			visible = false

	func _draw() -> void:
		if font == null or text == "":
			return
		var t := clampf(age / duration, 0.0, 1.0)
		var alpha := 1.0 - t * t
		var y := -rise * t
		# Impact pop: scale 1.5 -> 1.0 over the first 0.16 s (motion-gated).
		var s := 1.0
		if pop:
			s = 1.0 + 0.5 * (1.0 - ease(minf(age / 0.16, 1.0), -1.6))
		draw_set_transform(Vector2(0.0, y), 0.0, Vector2(s, s))
		draw_string(font, Vector2(-160.0, 0.0), text, HORIZONTAL_ALIGNMENT_CENTER, 320.0,
				font_size, Color(color, alpha))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func flight_duration(element: String) -> float:
	var key := element if FLIGHT.has(element) else "default"
	return float(FLIGHT[key]["dur"])


static func battle_vfx_row(element: String, mode: String) -> int:
	return int(BATTLE_VFX_ROW.get("%s_%s" % [element, mode], -1))


func setup(state) -> void:
	game = state
	if ClassDB.class_exists("DeckArcMotion"):
		_arc_native_class = "DeckArcMotion"
	if ClassDB.class_exists("DeckShakeField"):
		_shake_native = ClassDB.instantiate("DeckShakeField")
	if ClassDB.class_exists("DeckFrameBeam"):
		_frame_native = ClassDB.instantiate("DeckFrameBeam")
	_build_pools()


func _ready() -> void:
	z_index = 40
	_build_pools()


func _build_pools() -> void:
	if _bursts.size() > 0:
		return
	for i in range(POOL_BURSTS):
		var s := Sprite2D.new()
		s.visible = false
		s.z_index = 2
		add_child(s)
		_bursts.append(s)
	for i in range(POOL_COINS):
		var s := Sprite2D.new()
		s.visible = false
		s.z_index = 3
		add_child(s)
		_coins.append(s)
	for i in range(POOL_TEXTS):
		var t := FloatText.new()
		t.visible = false
		t.z_index = 4
		add_child(t)
		_texts.append(t)
	for i in range(POOL_GLOWS):
		var s := Sprite2D.new()
		s.visible = false
		s.z_index = 1
		if _glow_mat == null:
			_glow_mat = ShaderMaterial.new()
			_glow_mat.shader = GLOW_PULSE_SHADER
		s.material = _glow_mat
		add_child(s)
		_glows.append(s)
	for i in range(POOL_PINGS):
		var s := Sprite2D.new()
		s.visible = false
		s.z_index = 7
		s.texture = UI_PING_RING
		var mat := CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		s.material = mat
		add_child(s)
		_pings.append(s)
	_frame_mat = ShaderMaterial.new()
	_frame_mat.shader = FRAME_GLOW_SHADER
	for i in range(POOL_DISSOLVE):
		var s := Sprite2D.new()
		s.visible = false
		s.z_index = 5
		var mat := ShaderMaterial.new()
		mat.shader = DISSOLVE_SHADER
		mat.set_shader_parameter("noise_tex", NOISE_TEX)
		s.material = mat
		add_child(s)
		_dissolves.append(s)
	_sheen_sprite = Sprite2D.new()
	_sheen_sprite.visible = false
	_sheen_sprite.z_index = 6
	_sheen_mat = ShaderMaterial.new()
	_sheen_mat.shader = SHEEN_SHADER
	_sheen_sprite.material = _sheen_mat
	add_child(_sheen_sprite)
	_shimmer_sprite = Sprite2D.new()
	_shimmer_sprite.visible = false
	_shimmer_sprite.z_index = 6
	_shimmer_mat = ShaderMaterial.new()
	_shimmer_mat.shader = SHIMMER_SHADER
	_shimmer_sprite.material = _shimmer_mat
	add_child(_shimmer_sprite)


func _reduced() -> bool:
	return game != null and game.reduced_motion


func _process(delta: float) -> void:
	if not _reduced():
		_time += delta
	_update_flights(delta)
	_update_bursts(delta)
	_update_pings(delta)
	_update_shake(delta)
	_update_glows(delta)
	_update_frame_beams()
	_update_sparks()
	_update_dissolves(delta)
	if _sheen_mat != null:
		_sheen_mat.set_shader_parameter("time", 0.7 if _reduced() else _time)
	if _shimmer_mat != null:
		_shimmer_mat.set_shader_parameter("time", 0.7 if _reduced() else _time)
	if _glow_mat != null:
		_glow_mat.set_shader_parameter("time", 0.7 if _reduced() else _time)
	if _frame_mat != null:
		_frame_mat.set_shader_parameter("time", 0.7 if _reduced() else _time)


# --- Public FX entry points -------------------------------------------------

func burst(kind: String, pos: Vector2, scale := 1.0) -> void:
	# Every registered burst strip plays four frames; symbols stay on one frame.
	var sprite: Sprite2D = _pop(_bursts)
	if sprite == null:
		return
	var atlas: Texture2D = null
	var frames := 1
	if BURSTS.has(kind):
		atlas = BURSTS[kind]
		frames = 4
	elif kind == "spark":
		atlas = SPARK
	elif kind == "star":
		atlas = STAR
	elif kind == "shield":
		atlas = SHIELD
	elif kind == "arrow_up":
		atlas = ARROW_UP
	elif kind == "arrow_down":
		atlas = ARROW_DOWN
	else:
		return
	sprite.texture = atlas
	sprite.hframes = frames
	sprite.vframes = 1
	sprite.frame = 0
	sprite.rotation = 0.0
	sprite.position = pos
	sprite.scale = Vector2.ONE * scale
	sprite.modulate = Color(1, 1, 1, 1)
	sprite.visible = true
	_burst_life[sprite] = {
		"t": 0.0, "dur": 0.34 if frames > 1 else 0.45, "frames": frames, "start_frame": 0
	}


func battle_vfx(element: String, mode: String, pos: Vector2, scale := 1.0) -> bool:
	if _reduced():
		return false
	var row := battle_vfx_row(element, mode)
	if row < 0:
		return false
	var sprite: Sprite2D = _pop(_bursts)
	if sprite == null:
		return false
	var first_frame := row * BATTLE_VFX_FRAMES
	sprite.texture = BATTLE_VFX
	sprite.hframes = BATTLE_VFX_COLUMNS
	sprite.vframes = BATTLE_VFX_ROWS
	sprite.frame = first_frame
	sprite.rotation = 0.0
	sprite.position = pos
	sprite.scale = Vector2.ONE * scale
	sprite.modulate = Color(1, 1, 1, 1)
	sprite.visible = true
	_burst_life[sprite] = {
		"t": 0.0,
		"dur": 0.4,
		"frames": BATTLE_VFX_FRAMES,
		"start_frame": first_frame
	}
	return true


func float_text(pos: Vector2, text: String, color: Color, size := 22) -> void:
	var label: FloatText = null
	for t in _texts:
		if not t.visible:
			label = t
			break
	if label == null:
		return
	label.text = text
	label.color = color
	label.font_size = size
	label.font = TEXT_FONT
	label.position = pos
	label.age = 0.0
	label.duration = 1.25
	label.rise = 0.0 if _reduced() else 54.0
	label.pop = not _reduced()
	label.visible = true
	label.queue_redraw()


func clear_float_text(text: String) -> void:
	for label_value in _texts:
		var label: FloatText = label_value
		if label.visible and label.text == text:
			label.visible = false
			label.age = label.duration


func coins(from: Vector2, to: Vector2, count: int, done: Callable = Callable()) -> void:
	if count <= 0:
		if done.is_valid():
			done.call()
		return
	if _reduced():
		# Instant settlement: no flight, callback fires on the next frame.
		if done.is_valid():
			done.call()
		return
	var n := mini(count, 8)
	for i in range(n):
		var sprite: Sprite2D = null
		for s in _coins:
			if not s.visible:
				sprite = s
				break
		if sprite == null:
			break
		var jitter := Vector2(randf_range(-26.0, 26.0), randf_range(-18.0, 18.0))
		var cfg := {
			"x0": from.x, "y0": from.y, "x1": to.x + jitter.x, "y1": to.y + jitter.y,
			"peak": randf_range(70.0, 150.0), "dur": randf_range(0.55, 0.8),
			"turns": randf_range(1.0, 2.0), "reduced": false,
		}
		sprite.texture = COIN_SPIN
		sprite.hframes = 8
		sprite.frame = 0
		sprite.scale = Vector2.ONE
		sprite.modulate = Color(1, 1, 1, 1)
		sprite.visible = true
		_flights.append({
			"sprite": sprite, "cfg": cfg, "native": _make_arc(cfg),
			"t": -float(i) * 0.07, "kind": "coin",
			"done": done if i == 0 else Callable(),
		})


func projectile(from: Vector2, to: Vector2, kind: String, done: Callable = Callable()) -> void:
	var key := kind if FLIGHT.has(kind) else "default"
	if _reduced():
		# Skip-to-impact: land the impact immediately, no travel.
		burst(kind if BURSTS.has(kind) else "spark", to, 1.15)
		if done.is_valid():
			done.call()
		return
	var profile: Dictionary = FLIGHT[key]
	var sprite: Sprite2D = null
	for s in _bursts:
		if not s.visible:
			sprite = s
			break
	if sprite == null:
		return
	var vfx_row := battle_vfx_row(key, "projectile")
	var uses_battle_vfx := vfx_row >= 0
	if uses_battle_vfx:
		sprite.texture = BATTLE_VFX
		sprite.hframes = BATTLE_VFX_COLUMNS
		sprite.vframes = BATTLE_VFX_ROWS
		sprite.frame = vfx_row * BATTLE_VFX_FRAMES
	else:
		sprite.texture = PROJ_SPRITES[key]
		sprite.hframes = 1
		sprite.vframes = 1
		sprite.frame = 0
	sprite.position = from
	var projectile_scale := float(profile["scale"]) * (0.75 if uses_battle_vfx else 1.0)
	sprite.scale = Vector2.ONE * projectile_scale
	sprite.modulate = Color(1, 1, 1, 1)
	sprite.visible = true
	var turns := float(profile["turns"])
	if turns > 0.0 and randf() > 0.5:
		turns = -turns
	var cfg := {
		"x0": from.x, "y0": from.y, "x1": to.x, "y1": to.y,
		"peak": float(profile["peak"]), "dur": float(profile["dur"]),
		"turns": turns, "reduced": false,
	}
	_flights.append({
		"sprite": sprite, "cfg": cfg, "native": _make_arc(cfg),
		"t": 0.0, "kind": "projectile", "element": key,
		"done": done, "scale": projectile_scale, "battle_vfx": uses_battle_vfx,
		"battle_vfx_row": vfx_row,
	})
	_burst_life.erase(sprite)


func ping(pos: Vector2, tint: Color, size := 96.0, duration := 0.38) -> void:
	# A restrained selection/confirmation echo for non-combat screens. This is
	# a presentation-only ring, pooled separately from combat bursts.
	if _reduced() or size <= 0.0:
		return
	var sprite: Sprite2D = _pop(_pings)
	if sprite == null:
		return
	sprite.texture = UI_PING_RING
	sprite.position = pos
	sprite.scale = Vector2.ONE * (size / 512.0 * 0.42)
	sprite.modulate = Color(tint, 0.8)
	sprite.visible = true
	_ping_life[sprite] = {
		"t": 0.0, "dur": maxf(0.08, duration), "size": size, "tint": tint,
	}


func glow(kind: String, pos: Vector2, size := 220.0, duration := 0.9) -> void:
	var sprite: Sprite2D = null
	for s in _glows:
		if not s.visible:
			sprite = s
			break
	if sprite == null:
		return
	var tex: Texture2D = GLOWS.get(kind, GLOWS["gold"])
	sprite.texture = tex
	sprite.position = pos
	sprite.scale = Vector2.ONE * (size / 256.0)
	sprite.modulate = Color(1, 1, 1, 0.95)
	sprite.visible = true
	_glow_life[sprite] = {"t": 0.0, "dur": duration, "base": size / 256.0}


func dissolve(rect: Rect2, texture: Texture2D) -> void:
	var sprite: Sprite2D = null
	for s in _dissolves:
		if not s.visible:
			sprite = s
			break
	if sprite == null:
		return
	sprite.texture = texture
	sprite.position = rect.get_center()
	sprite.scale = Vector2.ONE
	# Stretch the texture to the card rect (frames are authored at card size).
	if texture != null and texture.get_width() > 0:
		sprite.scale = Vector2(rect.size.x / texture.get_width(),
				rect.size.y / texture.get_height())
	sprite.visible = true
	_dissolve_life[sprite] = {"t": 0.0, "dur": 0.55}
	var mat := sprite.material as ShaderMaterial
	if mat != null:
		mat.set_shader_parameter("progress", 0.0)


func set_sheen(rect: Rect2, texture: Texture2D, on: bool) -> void:
	if _sheen_sprite == null:
		return
	_sheen_sprite.visible = on and texture != null and not _reduced()
	if not _sheen_sprite.visible:
		return
	_sheen_sprite.texture = texture
	_sheen_sprite.position = rect.get_center()
	if texture != null and texture.get_width() > 0:
		_sheen_sprite.scale = Vector2(rect.size.x / texture.get_width(),
				rect.size.y / texture.get_height())
	else:
		_sheen_sprite.scale = Vector2.ONE


func set_shimmer(rect: Rect2, texture: Texture2D, on: bool) -> void:
	if _shimmer_sprite == null:
		return
	_shimmer_sprite.visible = on and texture != null and not _reduced()
	if not _shimmer_sprite.visible:
		return
	_shimmer_sprite.texture = texture
	_shimmer_sprite.position = rect.get_center()
	if texture != null and texture.get_width() > 0:
		_shimmer_sprite.scale = Vector2(rect.size.x / texture.get_width(),
				rect.size.y / texture.get_height())
	else:
		_shimmer_sprite.scale = Vector2.ONE


func shake(intensity: float, duration: float) -> void:
	if _reduced():
		return
	if _shake_native != null:
		_shake_native.trigger(intensity, duration, false)
		return
	_shake_fallback = {"active": true, "elapsed": 0.0, "intensity": intensity,
			"duration": duration}


func shake_offset() -> Vector2:
	if _reduced():
		return Vector2.ZERO
	if _shake_native != null:
		if not _shake_native.is_active():
			return Vector2.ZERO
		return Vector2(_shake_native.offset_x(), _shake_native.offset_y())
	if not _shake_fallback["active"]:
		return Vector2.ZERO
	var e: float = float(_shake_fallback["elapsed"]) / maxf(0.001, float(_shake_fallback["duration"]))
	if e >= 1.0:
		_shake_fallback["active"] = false
		return Vector2.ZERO
	var envelope := (1.0 - e) * (1.0 - e)
	var i: float = float(_shake_fallback["intensity"])
	return Vector2(i * envelope * sin(float(_shake_fallback["elapsed"]) * 47.0 + 1.3),
			i * envelope * sin(float(_shake_fallback["elapsed"]) * 61.0 + 0.7) * 0.8)


func clear_all() -> void:
	for s in _bursts + _coins + _glows + _pings + _dissolves:
		s.visible = false
	for t in _texts:
		t.visible = false
	_flights.clear()
	_burst_life.clear()
	_glow_life.clear()
	_ping_life.clear()
	_dissolve_life.clear()
	if _shake_native != null:
		_shake_native.clear()
	_shake_fallback["active"] = false
	if _sheen_sprite != null:
		_sheen_sprite.visible = false
	if _shimmer_sprite != null:
		_shimmer_sprite.visible = false


# --- Internals --------------------------------------------------------------

var _burst_life: Dictionary = {}
var _glow_life: Dictionary = {}
var _ping_life: Dictionary = {}
var _dissolve_life: Dictionary = {}


func _pop(pool: Array) -> Sprite2D:
	for s in pool:
		if not s.visible:
			return s
	return null


func _make_arc(cfg: Dictionary) -> Object:
	if _arc_native_class == "":
		return null
	var arc: Object = ClassDB.instantiate(_arc_native_class)
	arc.configure(cfg["x0"], cfg["y0"], cfg["x1"], cfg["y1"], cfg["peak"],
			cfg["dur"], cfg["turns"], cfg["reduced"])
	return arc


func _sample_arc(item: Dictionary, t: float) -> Dictionary:
	var cfg: Dictionary = item["cfg"]
	var native: Object = item["native"]
	if native != null:
		return {"pos": native.sample(t), "spin": native.sample_spin(t),
				"scale": native.sample_scale(t), "alpha": native.sample_alpha(t)}
	# GDScript fallback mirrors native/effects/arc_motion.cpp exactly.
	var clamped := clampf(t / maxf(0.001, float(cfg["dur"])), 0.0, 1.0)
	var inv := 1.0 - clamped
	var cx := (float(cfg["x0"]) + float(cfg["x1"])) * 0.5
	var cy := (float(cfg["y0"]) + float(cfg["y1"])) * 0.5 - float(cfg["peak"])
	var x := (
		inv * inv * float(cfg["x0"])
		+ 2.0 * inv * clamped * cx
		+ clamped * clamped * float(cfg["x1"])
	)
	var y := (
		inv * inv * float(cfg["y0"])
		+ 2.0 * inv * clamped * cy
		+ clamped * clamped * float(cfg["y1"])
	)
	var alpha := 1.0 if clamped < 0.75 else clampf((1.0 - clamped) / 0.25, 0.0, 1.0)
	return {"pos": Vector2(x, y), "spin": float(cfg["turns"]) * TAU * clamped,
			"scale": 1.0 + 0.25 * sin(TAU * 0.5 * clamped), "alpha": alpha}


func _update_flights(delta: float) -> void:
	var done_list: Array = []
	for item in _flights.duplicate():
		item["t"] = float(item["t"]) + delta
		var cfg: Dictionary = item["cfg"]
		var dur: float = float(cfg["dur"])
		var t: float = float(item["t"])
		if t < 0.0:
			item["sprite"].visible = false
			continue
		var sample := _sample_arc(item, t)
		var sprite: Sprite2D = item["sprite"]
		sprite.visible = true
		sprite.position = sample["pos"]
		sprite.modulate = Color(1, 1, 1, float(sample["alpha"]))
		if item["kind"] == "coin":
			var spin: float = float(sample["spin"])
			sprite.frame = int(absf(spin) / TAU * 8.0) % 8
			sprite.scale = Vector2.ONE * float(sample["scale"])
		else:
			# Three.js elemental projectiles animate across one atlas row while
			# traveling; neutral shots retain their single-frame sprite.
			if bool(item.get("battle_vfx", false)):
				var progress := clampf(t / maxf(dur, 0.001), 0.0, 1.0)
				var local_frame := clampi(int(progress * BATTLE_VFX_FRAMES), 0, BATTLE_VFX_FRAMES - 1)
				sprite.frame = int(item["battle_vfx_row"]) * BATTLE_VFX_FRAMES + local_frame
			else:
				sprite.frame = 0
			sprite.rotation = float(sample["spin"])
			sprite.scale = Vector2.ONE * float(item.get("scale", 0.95))
		if t >= dur:
			if item["kind"] == "projectile" and not bool(item.get("battle_vfx", false)):
				var el := str(item["element"])
				burst(el if BURSTS.has(el) else "spark",
					Vector2(item["cfg"]["x1"], item["cfg"]["y1"]), 1.15)
			sprite.rotation = 0.0
			sprite.visible = false
			_burst_life.erase(sprite)
			var done: Callable = item["done"]
			if done.is_valid():
				done_list.append(done)
			_flights.erase(item)
	for done in done_list:
		done.call()


func _update_shake(delta: float) -> void:
	if _shake_native != null:
		_shake_native.advance(delta)
		return
	if _shake_fallback["active"]:
		_shake_fallback["elapsed"] = float(_shake_fallback["elapsed"]) + delta


func frame_beam_reset() -> void:
	# Called at the top of desktop._draw: this frame's registrations follow.
	_frame_regs.clear()


func frame_beam(rect: Rect2, color: Color, tier: int, xform: Transform2D) -> void:
	# Desktop registers every card frame it draws; we render the rarity
	# light as pooled additive glow sprites positioned through the draw
	# transform (handles page offset, reveal tilt and scale).
	if tier < 1:
		return
	var key := "%d,%d,%d,%d" % [int(rect.position.x), int(rect.position.y),
			int(rect.size.x), int(rect.size.y)]
	_frame_regs[key] = {"rect": rect, "xform": xform, "color": color, "tier": tier}


func _frame_sprite(index: int) -> Sprite2D:
	while _frame_sprites.size() <= index:
		var s := Sprite2D.new()
		s.visible = false
		s.z_index = 2
		s.texture = GLOW_TEX
		s.material = _frame_mat
		add_child(s)
		_frame_sprites.append(s)
	return _frame_sprites[index]


func _perimeter_point(rect: Rect2, t: float) -> Vector2:
	# Clockwise perimeter parameterisation, t wrapped to 0..1: 0 at top-left.
	var w := rect.size.x
	var h := rect.size.y
	var per := 2.0 * (w + h)
	if per <= 0.0:
		return rect.position
	var d := fposmod(t, 1.0) * per
	if d < w:
		return rect.position + Vector2(d, 0.0)
	d -= w
	if d < h:
		return rect.position + Vector2(w, d)
	d -= h
	if d < w:
		return rect.position + Vector2(w - d, h)
	d -= w
	return rect.position + Vector2(0.0, h - d)


func _update_frame_beams() -> void:
	var used := 0
	if _frame_regs.is_empty() or _frame_native == null:
		for s in _frame_sprites:
			s.visible = false
		return
	for key in _frame_regs:
		var reg: Dictionary = _frame_regs[key]
		var tier := int(reg["tier"])
		_frame_native.configure(tier, _reduced())
		var h: PackedFloat32Array = _frame_native.heads(_time)
		var segs := int(h[5])
		if segs <= 0:
			continue
		var step := float(h[4])
		var head_alpha := float(h[2])
		var width := float(h[3])
		var heads := 2 if float(h[1]) >= 0.0 else 1
		var rect: Rect2 = reg["rect"]
		var xform: Transform2D = reg["xform"]
		var color: Color = reg["color"]
		# Head diameter in px scales with the C++ tier width; glow art is 256px.
		var head_scale := (14.0 + width * 3.0) / 256.0
		for which in range(heads):
			var tr: PackedFloat32Array = _frame_native.trail(_time, which)
			var i := 0
			var t_i := 0
			while i + 1 < tr.size() and t_i < 5:
				var t0 := float(tr[i])
				var a := float(tr[i + 1])
				var s := _frame_sprite(used)
				used += 1
				s.visible = true
				s.modulate = Color(color, clampf(a, 0.0, 1.0))
				s.scale = Vector2.ONE * head_scale * 0.72
				s.position = xform * _perimeter_point(rect, t0)
				i += 6   # every third trail step keeps the sprite budget sane
				t_i += 1
			var head_t := float(h[0]) if which == 0 else float(h[1])
			var hs := _frame_sprite(used)
			used += 1
			hs.visible = true
			hs.modulate = Color(color, clampf(head_alpha + 0.2, 0.0, 1.0))
			hs.scale = Vector2.ONE * head_scale
			hs.position = xform * _perimeter_point(rect, head_t - step)
	for i in range(used, _frame_sprites.size()):
		_frame_sprites[i].visible = false


func spark_start(native: Object, tint: Color, page_offset: Vector2) -> void:
	# Bind the C++ ImpactBurst whose sparks we render as tinted spark
	# textures (battle strikes and the summon ring share the one core).
	_spark_native = native
	_spark_tint = tint
	_spark_offset = page_offset


func _spark_sprite(index: int) -> Sprite2D:
	while _spark_sprites.size() <= index:
		var s := Sprite2D.new()
		s.visible = false
		s.z_index = 3
		s.texture = SPARK_TEX
		var mat := CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		s.material = mat
		add_child(s)
		_spark_sprites.append(s)
	return _spark_sprites[index]


func _update_sparks() -> void:
	var used := 0
	if _spark_native != null and _spark_native.is_active():
		var count := int(_spark_native.get_count())
		for i in range(count):
			var sp: Vector3 = _spark_native.get_spark(i)
			var s := _spark_sprite(used)
			used += 1
			s.visible = true
			s.position = _spark_offset + Vector2(sp.x, sp.y)
			s.modulate = Color(_spark_tint, clampf(sp.z, 0.0, 1.0) * 0.95)
			s.scale = Vector2.ONE * 0.07
	for i in range(used, _spark_sprites.size()):
		_spark_sprites[i].visible = false


func _update_glows(delta: float) -> void:
	for sprite in _glows.duplicate():
		if not sprite.visible or not _glow_life.has(sprite):
			continue
		var life: Dictionary = _glow_life[sprite]
		life["t"] = float(life["t"]) + delta
		var t: float = float(life["t"]) / float(life["dur"])
		if t >= 1.0:
			sprite.visible = false
			_glow_life.erase(sprite)
			continue
		# Quick pop in, gentle fade out.
		var base: float = float(life["base"])
		var s := base * (0.6 + 0.55 * minf(t * 3.0, 1.0))
		sprite.scale = Vector2.ONE * s
		sprite.modulate = Color(1, 1, 1, (1.0 - t) * 0.95)


func _update_pings(delta: float) -> void:
	if _reduced():
		for sprite in _pings:
			sprite.visible = false
		_ping_life.clear()
		return
	for sprite in _pings.duplicate():
		if not sprite.visible or not _ping_life.has(sprite):
			continue
		var life: Dictionary = _ping_life[sprite]
		life["t"] = float(life["t"]) + delta
		var t := clampf(float(life["t"]) / float(life["dur"]), 0.0, 1.0)
		var eased := 1.0 - pow(1.0 - t, 3.0)
		var diameter := float(life["size"])
		sprite.scale = Vector2.ONE * (diameter / 512.0 * lerpf(0.42, 1.08, eased))
		sprite.modulate = Color(life["tint"], 0.78 * pow(1.0 - t, 1.25))
		if t >= 1.0:
			sprite.visible = false
			_ping_life.erase(sprite)


func _update_dissolves(delta: float) -> void:
	for sprite in _dissolves.duplicate():
		if not sprite.visible or not _dissolve_life.has(sprite):
			continue
		var life: Dictionary = _dissolve_life[sprite]
		life["t"] = float(life["t"]) + delta
		var t: float = clampf(float(life["t"]) / float(life["dur"]), 0.0, 1.0)
		var mat := sprite.material as ShaderMaterial
		if mat != null:
			mat.set_shader_parameter("progress", t)
		if t >= 1.0:
			sprite.visible = false
			_dissolve_life.erase(sprite)


func _update_bursts(delta: float) -> void:
	for sprite in _bursts.duplicate():
		if not sprite.visible or not _burst_life.has(sprite):
			continue
		var life: Dictionary = _burst_life[sprite]
		life["t"] = float(life["t"]) + delta
		var t: float = float(life["t"]) / float(life["dur"])
		if int(life["frames"]) > 1:
			var frame_offset := int(life.get("start_frame", 0))
			var frame_index := clampi(int(t * float(life["frames"])), 0, int(life["frames"]) - 1)
			sprite.frame = frame_offset + frame_index
		sprite.modulate = Color(1, 1, 1, 1.0 - clampf((t - 0.55) / 0.45, 0.0, 1.0))
		if t >= 1.0:
			sprite.visible = false
			_burst_life.erase(sprite)
