extends SceneTree

var failures := 0
const GAME = preload("res://scripts/game_state.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var desktop = load("res://scenes/desktop.tscn").instantiate()
	root.add_child(desktop)
	await process_frame
	desktop.game = GAME.new()
	desktop.game.save_path = "user://deck_of_doom_summon_ui_test.json"
	desktop.transitions_enabled = false
	_check(desktop.summon_viewport != null and desktop.summon_gate != null, "3D gate scene builds at startup")
	_check(desktop.summon_viewport.get_child_count() >= 2, "gate viewport contains gate and camera")
	# Portal scene: original GLB arch, shader vortex, camera, light, motes.
	var arch_found := false
	var disc_found := false
	for child in desktop.summon_gate.get_children():
		if child is Node3D and str(child.name) == "PortalArch":
			arch_found = true
		if child is MeshInstance3D and str(child.name) == "VortexDisc" and child.material_override is ShaderMaterial:
			disc_found = true
	_check(arch_found, "original GLB portal arch instantiates in the gate")
	_check(disc_found, "vortex disc carries the portal shader")
	_check(desktop.summon_camera != null and desktop.summon_viewport.get_camera_3d() == desktop.summon_camera, "portal camera is active in the viewport")
	_check(desktop.summon_portal_light != null and desktop.summon_motes != null, "phase light and rune motes build")
	# Routing from the six-item navigation.
	_check(desktop.NAV_ITEMS.size() == 6, "six navigation destinations")
	desktop._desktop_click(Vector2(970, 1010))
	_check(desktop.modal == "summon", "nav opens the summon rite")
	# Insufficient tokens: notice only, no commit.
	desktop.game.tokens = 0
	desktop._desktop_click(Vector2(800, 860))
	_check(desktop.notice != "" and desktop.summon_phase == "idle" and desktop.game.summon_count == 0, "insufficient funds refuses the rite")
	# Exact funds: commit happens before the reveal phase begins.
	desktop.game.coins = 100
	desktop.game.tokens = 100
	desktop._desktop_click(Vector2(800, 860))
	_check(desktop.game.summon_count == 1, "receipt commits during the channel phase")
	_check(desktop.summon_phase == "channel", "channel phase plays after commit")
	_check(desktop.summon_reveal_i == 0, "reveal has not started during channel")
	# Advance the channel: camera dollies in, light ramps, vortex time advances.
	var cam_z_idle: float = desktop.summon_camera.position.z
	var vortex_t0: float = desktop.summon_vortex_time
	desktop._process(0.5)
	_check(desktop.summon_phase == "channel", "channel still plays halfway through")
	desktop._process(0.5)
	_check(desktop.summon_camera.position.z < cam_z_idle, "camera dollies toward the portal during the channel")
	_check(desktop.summon_portal_light.light_energy > 2.2, "portal light ramps with the channel")
	_check(desktop.summon_vortex_time > vortex_t0, "vortex time advances with the rite")
	_check(desktop.summon_phase == "reveal", "reveal follows the channel")
	_check(desktop.summon_shock_t == 0.0, "portal burst starts with the reveal")
	_check(desktop.summon_reveal_i >= 0 and desktop.summon_receipt.get("results", []).size() == 1, "reveal presents the committed receipt")
	# Skip fast-forwards without touching state.
	var coins_after_commit: int = desktop.game.coins
	desktop._desktop_click(Vector2(1400, 890))
	_check(desktop.summon_reveal_i == desktop.summon_receipt["results"].size(), "skip completes the reveal")
	_check(desktop.summon_arrivals.size() == desktop.summon_receipt["results"].size(), "skip stamps every card arrival")
	var all_settled := true
	for key in desktop.summon_arrivals:
		if float(desktop.summon_arrivals[key]) < 99.0:
			all_settled = true and false
	_check(all_settled, "skipped cards land instantly")
	_check(desktop.game.coins == coins_after_commit and desktop.game.summon_count == 1, "skipping never re-rolls or refunds")
	desktop._desktop_click(Vector2(960, 890))
	_check(desktop.summon_phase == "idle", "close returns the rite to idle")
	_check(desktop.summon_arrivals.is_empty(), "close clears arrival state")
	_check(desktop.summon_shock_t >= desktop.SUMMON_SHOCK_TIME, "burst parked after close")
	# Reduced motion: instant reveal, no flash.
	desktop.game.reduced_motion = true
	desktop.game.coins = 100
	desktop._desktop_click(Vector2(800, 860))
	_check(desktop.summon_phase == "reveal" and desktop.summon_reveal_i == desktop.summon_receipt["results"].size(), "reduced motion reveals instantly")
	_check(desktop.summon_flash == 0.0, "reduced motion skips the flash")
	_check(desktop.summon_shock_t >= desktop.SUMMON_SHOCK_TIME, "reduced motion skips the burst")
	_check(desktop.summon_arrivals.size() == desktop.summon_receipt["results"].size(), "reduced motion lands cards instantly")
	_check(float(desktop.summon_arrivals[0]) >= 99.0, "reduced arrivals fully settled")
	var vortex_frozen: float = desktop.summon_vortex_time
	desktop._process(0.1)
	_check(desktop.summon_vortex_time == vortex_frozen, "reduced motion freezes vortex time")
	desktop._desktop_click(Vector2(960, 890))
	desktop.game.reduced_motion = false
	# Market purchase flow.
	desktop._desktop_click(Vector2(1200, 1010))
	_check(desktop.modal == "shop", "nav opens the market")
	desktop.game.coins = 200
	desktop._desktop_click(Vector2(500, 690))
	_check(desktop.game.artifacts_owned.has("ember_idol") and desktop.game.coins == 20, "market buy commits from the screen")
	_check("acquired" in desktop.notice, "market confirms the purchase")
	desktop._desktop_click(Vector2(1050, 690))
	_check(not desktop.game.artifacts_owned.has("tide_charm"), "market refuses a purchase without funds")
	_check("Not enough" in desktop.notice, "market explains the refusal")
	# Deck filters round-trip through the new screen.
	desktop._desktop_click(Vector2(700, 1010))
	_check(desktop.modal == "deck", "nav opens the deck")
	desktop._desktop_deck_click(Vector2(1266, 789))
	_check(desktop.deck_filter == "melee", "deck melee filter engages")
	for u in desktop._deck_filtered_units():
		_check(u["type"] == "melee", "melee filter shows only melee units")
	desktop._desktop_deck_click(Vector2(1152, 789))
	_check(desktop.deck_filter == "all", "deck filter returns to all")
	# Earlier rites may have owned some units: pick the first sealed unit that
	# lives on collection page 2 (sealed units always sit at coll indices >= 10).
	var coll: Array = desktop._deck_filtered_units()
	var sealed_index := -1
	for i in range(6, coll.size()):
		var uid: String = str(coll[i]["id"])
		if uid != "wayfarer" and not desktop.game.owned.has(uid):
			sealed_index = i
			break
	_check(sealed_index >= 6, "a sealed unit waits on page 2")
	while desktop.deck_page < sealed_index / 6:
		desktop._desktop_deck_click(Vector2(1406, 825))
	_check(desktop.deck_page == sealed_index / 6, "collection pages to the sealed unit")
	var sealed_rect: Rect2 = desktop._deck_coll_rect(sealed_index % 6)
	desktop._desktop_deck_click(sealed_rect.position + sealed_rect.size * 0.5)
	_check(desktop.modal == "summon", "sealed slot routes to the summon rite")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(desktop.game.save_path))
	if failures == 0:
		print("Summon UI smoke tests passed")
	quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("Summon UI smoke test failed: " + message)
		failures += 1
