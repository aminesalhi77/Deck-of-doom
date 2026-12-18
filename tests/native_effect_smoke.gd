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
	if failures == 0:
		print("Native GDExtension smoke tests passed")
	quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("Native GDExtension smoke test failed: " + message)
		failures += 1
