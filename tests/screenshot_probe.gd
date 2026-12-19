extends SceneTree
# Screenshot probe: captures every major screen of the shipped game into
# res://screenshots/ as real rendered PNGs (run under --headless).
# Prints the mean luminance of each shot so blank captures are detectable.

const GAME = preload("res://scripts/game_state.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var desktop = load("res://scenes/desktop.tscn").instantiate()
	root.add_child(desktop)
	await process_frame
	desktop.game = GAME.new()
	desktop.game.save_path = "user://deck_of_doom_shot.json"
	desktop.game.load_save()
	desktop.transitions_enabled = false
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://screenshots"))
	# World / hub (two-panel world with places).
	await _shot(desktop, "", "01-world")
	# Campaign chapter map.
	await _shot(desktop, "campaign", "02-campaign")
	# Deck builder (pass-9 hero panel + 4x2 grid + filters + strip).
	await _shot(desktop, "deck", "03-deck-builder")
	# Summon rite gate.
	await _shot(desktop, "summon", "04-summon")
	# Market.
	await _shot(desktop, "shop", "05-market")
	# Artifacts ledger.
	await _shot(desktop, "inventory", "06-artifacts")
	# Town hall.
	await _shot(desktop, "town", "07-town")
	# Arena circuit.
	await _shot(desktop, "arena", "08-arena")
	# Battle on stage 1 (starter deck vs opening lineup).
	desktop.battle.start(desktop.game, 0)
	await _shot(desktop, "battle", "09-battle")
	# Battle with an attack FX moment: trigger a player strike, capture mid-FX.
	if desktop.battle.result == "" and not desktop.battle.alive_player_slots().is_empty() \
			and not desktop.battle.alive_enemy_slots().is_empty():
		desktop.battle.select_player(int(desktop.battle.alive_player_slots()[0]))
		desktop.battle.attack_target(int(desktop.battle.alive_enemy_slots()[0]))
		for i in range(6):
			await process_frame
		await _capture("10-battle-attack")
	print("SHOTS_DONE")
	desktop.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://deck_of_doom_shot.json"))
	quit(0)

func _shot(desktop: Node, screen: String, name: String) -> void:
	desktop.modal = screen
	for i in range(10):
		await process_frame
	await _capture(name)

func _capture(name: String) -> void:
	var img: Image = root.get_texture().get_image()
	if img == null or img.is_empty():
		print("SHOT ", name, " EMPTY")
		return
	var sum := 0.0
	var count := 0
	# Sample a sparse grid for the luminance check (full scan is wasteful).
	for y in range(0, img.get_height(), 32):
		for x in range(0, img.get_width(), 32):
			sum += img.get_pixel(x, y).get_luminance()
			count += 1
	var mean := sum / maxf(1.0, float(count))
	img.save_png("res://screenshots/%s.png" % name)
	print("SHOT ", name, " ", img.get_width(), "x", img.get_height(),
			" mean_lum=", "%.4f" % mean)
