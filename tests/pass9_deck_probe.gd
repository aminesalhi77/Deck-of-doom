extends SceneTree
# Pass-9 deck probe: exercises the reference-led Deck layout headlessly.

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

	# Collection shape and the eight-card formation's explicit reorder targets.
	var coll: Array = desktop._deck_filtered_units()
	print("coll_size=", coll.size(), " kind=", desktop.deck_kind)
	var ids: Array = []
	for unit in coll:
		ids.append(str(unit["id"]))
	print("coll_ids=", ids)
	var slot1: Rect2 = desktop._deck_grid_rect(1)
	var earlier: Rect2 = desktop._deck_grid_earlier_rect(slot1)
	var later: Rect2 = desktop._deck_grid_later_rect(slot1)
	print("slot1=", slot1, " earlier=", earlier, " later=", later)
	desktop._desktop_deck_click(earlier.get_center())
	print("after_earlier selected0=", desktop.game.selected[0])
	var slot0: Rect2 = desktop._deck_grid_rect(0)
	desktop._desktop_deck_click(desktop._deck_grid_later_rect(slot0).get_center())
	print("after_later selected0=", desktop.game.selected[0])

	# Filter and collection-page controls are derived from the displayed hit wells.
	desktop._desktop_deck_click(desktop._deck_attack_filter_rect(1).get_center())
	print("filter_after_melee=", desktop.deck_filter)
	desktop._desktop_deck_click(desktop._deck_attack_filter_rect(0).get_center())
	coll = desktop._deck_filtered_units()
	print("filter_after_all=", desktop.deck_filter, " coll=", coll.size())
	if desktop._deck_page_count(coll) > 1:
		desktop._desktop_deck_click(desktop.DECK_COLL_PAGE_NEXT_RECT.get_center())
	print("deck_page=", desktop.deck_page, " page_count=", desktop._deck_page_count(coll))
	var page_start: int = desktop.deck_page * desktop.COLL_PAGE
	for slot in range(mini(desktop.COLL_PAGE, maxi(0, coll.size() - page_start))):
		var rect: Rect2 = desktop._deck_coll_rect(slot)
		print("collection slot ", slot, " id=", coll[page_start + slot]["id"], " rect=", rect)

	var sealed_index := -1
	var sealed_unit_id := ""
	for index in range(page_start, coll.size()):
		var unit_id := str(coll[index]["id"])
		if unit_id != str(desktop.GAME_STATE.HERO["id"]) and not desktop.game.owned.has(unit_id):
			sealed_index = index
			sealed_unit_id = unit_id
			break
	if sealed_index >= 0:
		var sealed_rect: Rect2 = desktop._deck_coll_rect(sealed_index % desktop.COLL_PAGE)
		desktop._desktop_deck_click(sealed_rect.get_center())
		print("after_sealed modal=", desktop.modal, " card_info_open=", desktop.card_info_open,
				" card_info_id=", desktop.card_info_id, " expected=", sealed_unit_id)
	else:
		print("no_sealed_unit_on_page=", desktop.deck_page)

	# Native spring core must be bound when the GDExtension loads.
	print("spring_class=", ClassDB.class_exists("DeckSpringMotion"))
	var spring = ClassDB.instantiate("DeckSpringMotion") if ClassDB.class_exists("DeckSpringMotion") else null
	if spring != null:
		spring.configure(0.0, 100.0, 350.0, 26.0, false)
		for i in range(240):
			spring.step(1.0 / 60.0)
		print("spring_value=", spring.value(), " settled=", spring.is_settled(0.5))
	print("PASS9_DECK_PROBE_DONE")
	var probe_save_path := ProjectSettings.globalize_path(desktop.game.save_path)
	desktop.queue_free()
	await process_frame
	if FileAccess.file_exists(probe_save_path):
		DirAccess.remove_absolute(probe_save_path)
	quit(0)
