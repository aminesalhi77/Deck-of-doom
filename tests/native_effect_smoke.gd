extends SceneTree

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
	print("Native GDExtension smoke tests passed")
	quit(0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("Native GDExtension smoke test failed: " + message)
		quit(1)
		assert(condition, message)
