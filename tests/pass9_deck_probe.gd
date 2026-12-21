extends SceneTree
# Pass-9 deck probe: walks the new deck screen state headless.

const GAME = preload("res://scripts/game_state.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var desktop = load("res://scenes/desktop.tscn").instantiate()
	root.add_child(desktop)
	await process_frame
	desktop.game = GAME.new()
	desktop.game.save_path = "user://deck_of_doom_probe.json"
	desktop.fx.game = desktop.game
	desktop.game.load_save()
	desktop.transitions_enabled = false
	desktop._navigate("deck")
	print("modal=", desktop.modal)
	# Collection shape.
	var coll: Array = desktop._deck_filtered_units()
	print("coll_size=", coll.size(), " kind=", desktop.deck_kind)
	var ids: Array = []
	for u in coll:
		ids.append(str(u["id"]))
	print("coll_ids=", ids)
	# Arrow maths on slot1.
	var s1: Rect2 = desktop._deck_grid_rect(1)
	print("slot1=", s1, " earlier=", Rect2(s1.position + Vector2(82, 6), Vector2(32, 24)),
			" later=", Rect2(s1.position + Vector2(118, 6), Vector2(32, 24)))
	desktop._desktop_deck_click(s1.position + Vector2(98, 18))
	print("after_earlier selected0=", desktop.game.selected[0])
	var s0: Rect2 = desktop._deck_grid_rect(0)
	desktop._desktop_deck_click(s0.position + Vector2(134, 18))
	print("after_later selected0=", desktop.game.selected[0])
	# Exact summon-test sequence: filter roundtrip, then page 2 + sealed slot.
	desktop._desktop_deck_click(Vector2(1266, 789))
	print("filter_after_melee=", desktop.deck_filter)
	desktop._desktop_deck_click(Vector2(1152, 789))
	print("filter_after_all=", desktop.deck_filter, " coll=", desktop._deck_filtered_units().size())
	desktop._desktop_deck_click(Vector2(1406, 825))
	print("deck_page=", desktop.deck_page)
	var start: int = desktop.deck_page * 6
	for slot in range(6):
		var r: Rect2 = desktop._deck_coll_rect(slot)
		var cid := "-"
		if start + slot < ids.size():
			cid = ids[start + slot]
		print("strip slot ", slot, " id=", cid, " rect=", r)
	desktop._desktop_deck_click(Vector2(1395, 916))
	print("after_sealed modal=", desktop.modal, " notice=", desktop.notice,
			" focus=", desktop.deck_focus)
	# Native spring core must be bound when the GDExtension loads.
	print("spring_class=", ClassDB.class_exists("DeckSpringMotion"))
	var spring = ClassDB.instantiate("DeckSpringMotion") if ClassDB.class_exists("DeckSpringMotion") else null
	if spring != null:
		spring.configure(0.0, 100.0, 350.0, 26.0, false)
		for i in range(240):
			spring.step(1.0 / 60.0)
		print("spring_value=", spring.value(), " settled=", spring.is_settled(0.5))
	print("PASS9_DECK_PROBE_DONE")
	desktop.queue_free()
	quit(0)
