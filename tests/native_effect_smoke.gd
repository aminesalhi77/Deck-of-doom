extends SceneTree

var failures := 0

func _initialize() -> void:
	_check(ClassDB.class_exists("DeckImpactEffect"), "native effect class registered")
	var effect: Object = ClassDB.instantiate("DeckImpactEffect")
	_check(effect != null, "native effect can be instantiated")
	effect.start(10.0, 20.0, false)
	_check(effect.is_active() and effect.get_count() == 16, "native burst starts")
	effect.advance(0.2)
	var spark: Vector3 = effect.get_spark(0)
	_check(spark.x > 10.0 and spark.z < 1.0, "native burst advances")
	effect.advance(1.0)
	_check(not effect.is_active() and effect.get_count() == 0, "native burst expires")
	effect.start(3.0, 4.0, true)
	effect.advance(0.2)
	spark = effect.get_spark(0)
	_check(effect.get_count() == 1 and spark.x == 3.0 and spark.y == 4.0, "reduced motion is stationary")
	_check(effect.get_spark(-1) == Vector3.ZERO, "invalid index is safe")
	effect = null
	_check(ClassDB.class_exists("DeckAtmosphereEffect"), "atmosphere class registered")
	var atmosphere: Object = ClassDB.instantiate("DeckAtmosphereEffect")
	var full_a: Vector3 = atmosphere.sample(0.0, 0.0, false)
	var full_b: Vector3 = atmosphere.sample(5.0, 720.0, false)
	_check(full_a != full_b, "atmosphere responds to time and pan")
	var calm_a: Vector3 = atmosphere.sample(0.0, 0.0, true)
	var calm_b: Vector3 = atmosphere.sample(999.0, 720.0, true)
	_check(calm_a == calm_b and calm_a.x == 0.0 and calm_a.y == 0.0, "reduced motion is stationary")
	_check(full_b.z >= 0.53 and full_b.z <= 0.77, "light intensity remains bounded")
	var ember: Vector3 = atmosphere.sample_ember(3, 2.0, false)
	_check(ember.x >= 0.0 and ember.x <= 2.0 and ember.y >= 0.0 and ember.y <= 1.0 and ember.z > 0.0 and ember.z <= 0.45, "embers are inside world and have bounded opacity")
	_check(atmosphere.sample_ember(3, 2.0, true) == Vector3.ZERO, "reduced motion disables drifting embers")
	_check(atmosphere.sample_ember(-1, 2.0, false) == Vector3.ZERO and atmosphere.sample_ember(12, 2.0, false) == Vector3.ZERO, "invalid ember indices are rejected")
	var water_a: Vector3 = atmosphere.sample_water_glint(2, 0.0, false)
	var water_b: Vector3 = atmosphere.sample_water_glint(2, 7.0, false)
	_check(water_a != water_b and water_b.z >= 0.059 and water_b.z <= 0.141, "water glints move with bounded opacity")
	_check(atmosphere.sample_water_glint(2, 0.0, true) == atmosphere.sample_water_glint(2, 99.0, true), "reduced-motion water stays still")
	_check(atmosphere.sample_water_glint(-1, 0.0, false) == Vector3.ZERO and atmosphere.sample_water_glint(20, 0.0, false) == Vector3.ZERO, "invalid glint indices are rejected")
	var lamp_a: float = atmosphere.sample_lantern(1, 3.0, false)
	var lamp_b: float = atmosphere.sample_lantern(2, 3.0, false)
	_check(lamp_a >= 0.58 and lamp_a <= 0.72 and lamp_a != lamp_b, "lanterns vary independently in a gentle range")
	_check(is_equal_approx(atmosphere.sample_lantern(2, 0.0, true), atmosphere.sample_lantern(2, 90.0, true)), "reduced-motion lanterns remain still")
	_check(atmosphere.sample_lantern(-1, 0.0, false) == 0.0 and atmosphere.sample_lantern(9, 0.0, false) == 0.0, "invalid lantern indices are rejected")
	atmosphere = null
	_check(ClassDB.class_exists("DeckLightRig"), "native light rig class registered")
	if ClassDB.class_exists("DeckLightRig"):
		var light_rig: Object = ClassDB.instantiate("DeckLightRig")
		light_rig.begin_group(1)
		var key_light: Object = light_rig.make_directional_light(
			Color("ffe2b0"), 1.4, Vector3(-40, -30, 0), true
		)
		var fill_light: Object = light_rig.make_omni_light(
			Color("6fd0de"), 14.0, 8.0, Vector3(-2.5, 2.5, -1.5), true
		)
		_check(key_light is DirectionalLight3D and fill_light is OmniLight3D,
			"native rig creates real Godot directional and omni lights")
		if key_light is DirectionalLight3D and fill_light is OmniLight3D:
			_check(is_equal_approx(key_light.light_energy, 1.4)
					and (key_light.rotation_degrees - Vector3(-40, -30, 0)).length() < 0.01,
				"native directional-light parameters preserve the authored profile")
			_check(is_equal_approx(fill_light.light_energy, 14.0)
					and is_equal_approx(fill_light.omni_range, 8.0)
					and (fill_light.position - Vector3(-2.5, 2.5, -1.5)).length() < 0.01,
				"native omni-light parameters preserve the authored profile")
			_check(key_light.shadow_enabled and not fill_light.shadow_enabled
					and light_rig.shadow_lights_used() == 1,
				"native shadow quota enables only one requested shadow light")
			_check(is_equal_approx(key_light.shadow_bias, 0.04)
					and is_equal_approx(key_light.shadow_normal_bias, 0.20)
					and is_equal_approx(key_light.shadow_opacity, 0.52)
					and is_equal_approx(key_light.shadow_blur, 0.70)
					and key_light.directional_shadow_mode == DirectionalLight3D.SHADOW_ORTHOGONAL
					and is_equal_approx(key_light.directional_shadow_max_distance, 12.0),
				"native shadow key uses bounded, soft, single-split preview settings")
		if key_light != null:
			key_light.free()
		if fill_light != null:
			fill_light.free()
		light_rig.begin_group(0)
		var unshadowed: Object = light_rig.make_omni_light(
			Color.WHITE, 100.0, 400.0, Vector3.ZERO, true
		)
		if unshadowed is OmniLight3D:
			_check(not unshadowed.shadow_enabled
					and is_equal_approx(unshadowed.light_energy, 64.0)
					and is_equal_approx(unshadowed.omni_range, 128.0),
				"zero-shadow rigs and native light limits guard decorative viewports")
		else:
			_check(false, "native light rig returns a Godot omni light")
		if unshadowed != null:
			unshadowed.free()
		light_rig = null
	# Pass-7 motion adapters share the same presentation-only contract.
	_check(ClassDB.class_exists("DeckArcMotion"), "arc motion class registered")
	if ClassDB.class_exists("DeckArcMotion"):
		var arc: Object = ClassDB.instantiate("DeckArcMotion")
		arc.configure(0.0, 0.0, 100.0, 0.0, 40.0, 1.0, 1.0, false)
		_check(arc.is_valid() and not arc.is_reduced(), "arc configured")
		var p0: Vector2 = arc.sample(0.0)
		var p1: Vector2 = arc.sample(1.0)
		_check(absf(p0.x) < 0.01 and absf(p0.y) < 0.01, "arc starts at origin")
		_check(absf(p1.x - 100.0) < 0.01 and arc.sample_alpha(1.0) < 0.01, "arc ends faded at target")
		var pm: Vector2 = arc.sample(0.5)
		_check(pm.y < -10.0, "arc lifts upward on screen")
		arc.configure(0.0, 0.0, 10.0, 10.0, 5.0, 1.0, 1.0, true)
		var pc: Vector2 = arc.sample(0.0)
		var pd: Vector2 = arc.sample(1.0)
		_check(pc == pd and arc.is_reduced(), "reduced arc is a frozen pose")
		arc = null
	_check(ClassDB.class_exists("DeckShakeField"), "shake field class registered")
	if ClassDB.class_exists("DeckShakeField"):
		var shake: Object = ClassDB.instantiate("DeckShakeField")
		shake.trigger(6.0, 0.3, false)
		_check(shake.is_active(), "shake activates")
		shake.advance(0.35)
		_check(not shake.is_active() and shake.offset_x() == 0.0, "shake expires to stillness")
		shake.trigger(6.0, 0.3, true)
		shake.advance(0.05)
		_check(not shake.is_active() and shake.offset_y() == 0.0, "reduced-motion shake never moves")
		shake.clear()
		_check(not shake.is_active(), "shake clear resets the field")
		shake = null
	if failures == 0:
		print("Native GDExtension smoke tests passed")
	quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("Native GDExtension smoke test failed: " + message)
		failures += 1
