extends "res://scripts/hub.gd"
## Landscape interface. Combat and persistence are shared with the hub models.
## All coordinates use the 1920 x 1080 design canvas.

const CARD_FRAMES = {
	"hero-common": preload("res://assets/cards/frames/hero-common.png"),
	"hero-uncommon": preload("res://assets/cards/frames/hero-uncommon.png"),
	"hero-rare": preload("res://assets/cards/frames/hero-rare.png"),
	"hero-epic": preload("res://assets/cards/frames/hero-epic.png"),
	"hero-legendary": preload("res://assets/cards/frames/hero-legendary.png"),
	"unit-common": preload("res://assets/cards/frames/unit-common.png"),
	"unit-uncommon": preload("res://assets/cards/frames/unit-uncommon.png"),
	"unit-rare": preload("res://assets/cards/frames/unit-rare.png"),
	"unit-epic": preload("res://assets/cards/frames/unit-epic.png"),
	"unit-legendary": preload("res://assets/cards/frames/unit-legendary.png"),
}
const RARITY_COLORS = {
	"common": Color("a9b9c5"),
	"uncommon": Color("78ce9b"),
	"rare": Color("66c9e8"),
	"epic": Color("c28fea"),
	"legendary": Color("f2c775"),
}
const NAV_ICONS = {
	"town": preload("res://assets/production/navigation/ready/icon-world.png"),
	"campaign": preload("res://assets/production/navigation/ready/icon-campaign.png"),
	"deck": preload("res://assets/production/navigation/ready/icon-deck.png"),
	"inventory": preload("res://assets/production/navigation/ready/icon-inventory.png"),
}
const WORLD_FOG = preload("res://assets/production/environment/fog-overlay-alpha.png")
const MOTION_TOGGLE = Rect2(1600, 985, 270, 64)

const WORLD_VIEW = Rect2(45, 126, 1395, 828)
const NAV_ITEMS = [
	{"id": "", "name": "WORLD", "icon": "town", "key": "1"},
	{"id": "campaign", "name": "CAMPAIGN", "icon": "campaign", "key": "2"},
	{"id": "deck", "name": "YOUR DECK", "icon": "deck", "key": "3"},
	{"id": "inventory", "name": "ARTIFACTS", "icon": "inventory", "key": "4"},
]
const WORLD_PLACES = [
	{"id": "treasure", "label": "TREASURE TOWER", "pos": Vector2(200, 165), "page": 0},
	{"id": "dungeon", "label": "DUNGEONS", "pos": Vector2(915, 165), "page": 0},
	{"id": "campaign", "label": "CAMPAIGN", "pos": Vector2(565, 365), "page": 0},
	{"id": "arena", "label": "ARENA", "pos": Vector2(235, 618), "page": 0},
	{"id": "quests", "label": "QUESTS", "pos": Vector2(900, 618), "page": 0},
	{"id": "town", "label": "TOWN HALL", "pos": Vector2(200, 165), "page": 1},
	{"id": "guild", "label": "GUILD", "pos": Vector2(915, 165), "page": 1},
	{"id": "forge", "label": "FORGE", "pos": Vector2(335, 380), "page": 1},
	{"id": "alchemist", "label": "ALCHEMIST", "pos": Vector2(800, 380), "page": 1},
	{"id": "summon", "label": "SUMMON", "pos": Vector2(235, 618), "page": 1},
	{"id": "market", "label": "MARKET", "pos": Vector2(900, 618), "page": 1},
]
const PAGE_CENTER_OFFSET := Vector2(-130, 0)
var page_draw_active := false
var native_impact: Object
var desktop_message := ""
var confirm_retreat := false
var pending_route := ""
var history_open := false
var history_offset := 0
var transition_active := false
var transition_elapsed := 0.0
var transition_duration := 0.32
var transition_switched := false
var transition_destination := ""
# Tests may disable transitions to check interaction state deterministically.
var transitions_enabled := true

func _ready() -> void:
	super._ready()
	# The native extension is optional for gameplay; rules do not depend on it.
	if ClassDB.class_exists("DeckImpactEffect"):
		native_impact = ClassDB.instantiate("DeckImpactEffect")

func _process(delta: float) -> void:
	super._process(delta)
	if native_impact != null:
		native_impact.advance(delta)
	if game.reduced_motion and not dragging:
		world_offset = target_offset
	if transition_active:
		transition_elapsed = minf(transition_elapsed + delta, transition_duration)
		if not transition_switched and transition_elapsed >= transition_duration * 0.5:
			modal = transition_destination
			transition_switched = true
		if transition_elapsed >= transition_duration:
			transition_active = false
	var hand := _is_interactive(get_local_mouse_position())
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if hand else Control.CURSOR_ARROW

func _transition_to(destination: String) -> void:
	if modal == "battle" and destination != "battle" and native_impact != null:
		native_impact.clear()
	if not transitions_enabled or game.reduced_motion:
		modal = destination
		transition_active = false
		return
	if destination == modal:
		return
	transition_destination = destination
	transition_elapsed = 0.0
	transition_switched = false
	transition_active = true
	dragging = false

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1920, 1080), Color("0a141a"))
	# Background texture remains separate from the two interactive world pages.
	draw_texture_rect_region(LEFT_WORLD, Rect2(0, 96, 1920, 862), Rect2(0, 220, 720, 760), Color(0.19, 0.22, 0.23, 0.35))
	_draw_desktop_header()
	if modal == "":
		_draw_desktop_world()
	else:
		# Center existing content in the full PC canvas without stretching artwork or text.
		page_draw_active = true
		draw_set_transform(PAGE_CENTER_OFFSET)
		match modal:
			"campaign": _draw_desktop_campaign()
			"deck": _draw_desktop_deck()
			"inventory": _draw_desktop_inventory()
			"battle": _draw_desktop_battle()
			_: _draw_desktop_unavailable()
		draw_set_transform(Vector2.ZERO)
		page_draw_active = false
	_draw_desktop_navigation()
	if history_open and modal == "battle":
		_draw_history()
	if confirm_retreat:
		_draw_retreat_confirmation()
	if transition_active:
		var fraction := transition_elapsed / transition_duration
		var opacity := 1.0 - absf(2.0 * fraction - 1.0)
		draw_rect(Rect2(0, 0, 1920, 1080), Color(0.01, 0.018, 0.022, opacity * 0.88))

func _draw_desktop_header() -> void:
	draw_rect(Rect2(0, 0, 1920, 96), Color("101e25"))
	draw_line(Vector2(0, 95), Vector2(1920, 95), Color(GOLD, 0.65), 2)
	_text(SERIF_BOLD, "DECK OF DOOM", Rect2(35, 22, 440, 34), 27, INK)
	_text(SANS, "THE ASHEN ROAD", Rect2(37, 62, 350, 18), 11, GOLD)
	_text(SANS, "CAMPAIGN PROGRESS", Rect2(1175, 28, 260, 18), 11, MUTED)
	_text(SANS, "%d / %d STAGES" % [game.completed, GAME_STATE.STAGES.size()], Rect2(1175, 50, 260, 22), 15, INK)
	draw_texture_rect(ICONS["gold"], Rect2(1536, 25, 42, 42), false)
	_text(SANS, "%d COINS" % game.coins, Rect2(1589, 38, 245, 25), 16, GOLD)

func _nav_rect(index: int) -> Rect2:
	return Rect2(55 + index * 370, 974, 350, 80)

func _draw_desktop_navigation() -> void:
	# Persistent bottom navigation is drawn above each page and below dialogs.
	draw_rect(Rect2(0, 958, 1920, 122), Color("101b21"))
	draw_line(Vector2(0, 958), Vector2(1920, 958), Color(GOLD, 0.6), 2)
	for i in range(NAV_ITEMS.size()):
		var item: Dictionary = NAV_ITEMS[i]
		var rect := _nav_rect(i)
		var active: bool = modal == item["id"]
		var hover := _hovered(rect)
		draw_rect(rect, Color("293e40") if active else (Color("23383d") if hover else Color("17282e")))
		draw_rect(rect, Color(GOLD, 0.8 if active else 0.32), false, 2 if active else 1)
		if active:
			draw_rect(Rect2(rect.position.x + 8, rect.position.y + 4, rect.size.x - 16, 3), GOLD)
		draw_texture_rect(NAV_ICONS[item["icon"]], Rect2(rect.position.x + 14, rect.position.y + 5, 70, 70), false)
		_text(SANS, item["name"], Rect2(rect.position.x + 88, rect.position.y + 25, 205, 24), 15, INK if active else MUTED)
		_text(SANS, item["key"], Rect2(rect.end.x - 39, rect.position.y + 27, 24, 20), 12, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_draw_box(MOTION_TOGGLE, Color("253a3c") if _hovered(MOTION_TOGGLE) else Color("19292e"), Color(GOLD, 0.45))
	_text(SANS, "MOTION: REDUCED" if game.reduced_motion else "MOTION: FULL", Rect2(1605, 1008, 260, 20), 12, INK, HORIZONTAL_ALIGNMENT_CENTER)
	if desktop_message != "":
		_text(SANS, desktop_message, Rect2(1600, 959, 270, 18), 10, INK, HORIZONTAL_ALIGNMENT_CENTER)

func _world_marker_position(place: Dictionary) -> Vector2:
	var local: Vector2 = place["pos"]
	return WORLD_VIEW.position + Vector2(local.x / 1138.0 * WORLD_VIEW.size.x + (float(place["page"]) - world_offset / 720.0) * WORLD_VIEW.size.x, local.y)

func _draw_desktop_world() -> void:
	_draw_world_segment(LEFT_WORLD, 0)
	_draw_world_segment(RIGHT_WORLD, 1)
	draw_rect(WORLD_VIEW, Color(0.015, 0.025, 0.035, 0.3))
	# A small crop shift creates slow atmospheric drift, without moving controls.
	var fog_size := WORLD_FOG.get_size()
	var fog_shift := 24.0 if game.reduced_motion else 24.0 + 20.0 * sin(elapsed * 0.12)
	draw_texture_rect_region(WORLD_FOG, WORLD_VIEW, Rect2(fog_shift, 0, fog_size.x - 48.0, fog_size.y), Color(1, 1, 1, 0.22))
	draw_rect(WORLD_VIEW, Color(GOLD, 0.4), false, 1)
	for place in WORLD_PLACES:
		var p: Vector2 = _world_marker_position(place)
		if p.x < WORLD_VIEW.position.x + 110 or p.x > WORLD_VIEW.end.x - 110:
			continue
		_draw_world_marker(place, p)
	_draw_box(Rect2(1470, 126, 418, 828), Color("132229"), Color(GOLD, 0.38))
	_text(SANS, "THE WORLD", Rect2(1505, 160, 330, 20), 12, GOLD)
	_text(SERIF, "Choose your path", Rect2(1505, 195, 335, 39), 26, INK)
	_text(SANS, "A world divided between battle", Rect2(1505, 258, 330, 24), 14, MUTED)
	_text(SANS, "and the remnants of a town.", Rect2(1505, 284, 330, 24), 14, MUTED)
	draw_line(Vector2(1505, 337), Vector2(1853, 337), Color(GOLD, 0.3), 1)
	_text(SANS, "EXPLORE", Rect2(1505, 374, 330, 20), 11, GOLD)
	_text(SERIF_BOLD, "THE WILDS" if world_offset < 360 else "THE SETTLEMENT", Rect2(1505, 407, 335, 31), 19, INK)
	_text(SANS, "Drag the world or use the arrows.", Rect2(1505, 452, 335, 23), 13, MUTED)
	_draw_button(Rect2(1505, 510, 160, 60), "‹  WILDS", false)
	_draw_button(Rect2(1680, 510, 172, 60), "TOWN  ›", false)
	draw_line(Vector2(1505, 628), Vector2(1853, 628), Color(GOLD, 0.3), 1)
	_text(SANS, "NEXT OBJECTIVE", Rect2(1505, 660, 330, 20), 11, GOLD)
	var objective: String = "All available stages cleared" if game.completed >= GAME_STATE.STAGES.size() else str(GAME_STATE.STAGES[game.completed]["name"])
	_text(SERIF, objective, Rect2(1505, 690, 335, 30), 18, INK)
	_text(SANS, "Open Campaign to continue.", Rect2(1505, 734, 335, 22), 13, MUTED)

func _draw_world_segment(texture: Texture2D, page: int) -> void:
	var left := WORLD_VIEW.position.x + page * WORLD_VIEW.size.x - world_offset / 720.0 * WORLD_VIEW.size.x
	var visible_left := maxf(left, WORLD_VIEW.position.x)
	var visible_right := minf(left + WORLD_VIEW.size.x, WORLD_VIEW.end.x)
	if visible_right <= visible_left:
		return
	# Preserve source proportions while cropping vertically for the landscape view.
	var source_height := 720.0 * WORLD_VIEW.size.y / WORLD_VIEW.size.x
	var source_y := 300.0
	var source_x := (visible_left - left) / WORLD_VIEW.size.x * 720.0
	var source_width := (visible_right - visible_left) / WORLD_VIEW.size.x * 720.0
	draw_texture_rect_region(texture, Rect2(visible_left, WORLD_VIEW.position.y, visible_right - visible_left, WORLD_VIEW.size.y), Rect2(source_x, source_y, source_width, source_height))

func _draw_world_marker(place: Dictionary, p: Vector2) -> void:
	var featured: bool = place["id"] == "campaign"
	var r := 72.0 if featured else 58.0
	var hovered := _hovered(Rect2(p.x - 114, p.y - r, 228, r * 2 + 42))
	if hovered:
		draw_circle(p, r + 16, Color(GOLD, 0.12))
	draw_circle(p, r + 8, Color(0.01, 0.02, 0.025, 0.65))
	draw_circle(p, r - 2, Color("1b3034"))
	draw_texture_rect(CIRCLE, Rect2(p - Vector2.ONE * (r + 7), Vector2.ONE * (r + 7) * 2), false)
	draw_texture_rect(ICONS[place["id"]], Rect2(p - Vector2.ONE * r * 0.59, Vector2.ONE * r * 1.18), false)
	_draw_box(Rect2(p.x - 114, p.y + r - 1, 228, 36), Color("112027"), Color(GOLD, 0.55))
	_text(SERIF_BOLD, place["label"], Rect2(p.x - 110, p.y + r + 9, 220, 20), 12, INK, HORIZONTAL_ALIGNMENT_CENTER)

func _section_header(kicker: String, title: String, subtitle: String) -> void:
	_text(SANS, kicker, Rect2(305, 135, 1200, 22), 12, GOLD)
	_text(SERIF, title, Rect2(305, 168, 1300, 48), 32, INK)
	_text(SANS, subtitle, Rect2(305, 220, 1400, 23), 14, MUTED)

func _draw_desktop_campaign() -> void:
	_section_header("CHAPTER I  /  THE ASHEN ROAD", "Beyond the ruins", "Win each battle to unlock the next stage. Cleared stages can be replayed.")
	for i in range(GAME_STATE.STAGES.size()):
		var stage: Dictionary = GAME_STATE.STAGES[i]
		var rect := Rect2(305 + i * 526, 303, 496, 477)
		var unlocked: bool = i <= game.completed
		var cleared: bool = i < game.completed
		_draw_box(rect, Color("1e3439") if unlocked and _hovered(rect) else (Color("16272d") if unlocked else Color("111d22")), Color(GOLD, 0.9) if unlocked and _hovered(rect) else (Color(GOLD, 0.7) if unlocked else Color("39494c")))
		_text(SANS, "STAGE 0%d" % (i + 1), Rect2(rect.position.x + 30, 333, 420, 20), 13, GOLD if unlocked else MUTED)
		draw_texture_rect(ICONS["campaign" if i == 0 else ("dungeon" if i == 1 else "arena")], Rect2(rect.position.x + 155, 387, 185, 185), false, Color(1, 1, 1, 1 if unlocked else 0.35))
		_text(SERIF_BOLD, stage["name"], Rect2(rect.position.x + 20, 592, 456, 36), 23, INK if unlocked else MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		_text(SANS, stage["subtitle"], Rect2(rect.position.x + 20, 641, 456, 22), 13, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		_text(SANS, "%d COINS  ·  FIRST CLEAR" % (60 + i * 30), Rect2(rect.position.x + 20, 675, 456, 22), 12, GOLD if unlocked else MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		_draw_button(Rect2(rect.position.x + 73, 715, 350, 45), "REPLAY" if cleared else ("ENTER BATTLE" if unlocked else "LOCKED"), unlocked)
	_text(SANS, "DECK: %d / 8 UNITS" % game.selected.size(), Rect2(305, 836, 500, 24), 14, GOLD)
	if notice != "":
		_text(SANS, notice, Rect2(305, 882, 1050, 25), 14, Color("e6ad94"))
	_draw_button(Rect2(1465, 841, 405, 62), "EDIT YOUR DECK", false)

func _draw_desktop_deck() -> void:
	_section_header("YOUR COLLECTION", "Build your lineup", "Select eight units. Selection order determines the order they enter battle.")
	_draw_box(Rect2(305, 270, 1565, 82), Color("1a3034"), Color(GOLD, 0.6))
	_draw_portrait(GAME_STATE.HERO, Rect2(320, 277, 48, 68))
	_text(SERIF_BOLD, GAME_STATE.HERO["name"], Rect2(383, 284, 500, 28), 20, INK)
	_text(SANS, "HERO  ·  MELEE  ·  %d STRENGTH" % game.modified_card(GAME_STATE.HERO)["strength"], Rect2(383, 320, 700, 20), 12, GOLD)
	_text(SANS, "FIXED HERO", Rect2(1600, 301, 230, 20), 12, MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	for i in range(GAME_STATE.UNITS.size()):
		var unit: Dictionary = GAME_STATE.UNITS[i]
		var rect := Rect2(305 + (i % 5) * 317, 384 + int(i / 5) * 202, 297, 177)
		var selected: bool = game.selected.has(unit["id"])
		_draw_box(rect, Color("293e40") if _hovered(rect) else (Color("1c3034") if selected else Color("142229")), Color(GOLD, 0.9) if _hovered(rect) else (Color(GOLD, 0.72) if selected else Color("405257")))
		_draw_portrait(unit, Rect2(rect.position.x + 12, rect.position.y + 12, 82, 153))
		draw_rect(Rect2(rect.position.x + 12, rect.position.y + 12, 82, 153), Color(GOLD, 0.35), false, 1)
		_text(SERIF_BOLD, unit["name"], Rect2(rect.position.x + 106, rect.position.y + 20, 178, 25), 14, INK)
		_text(SANS, "%s  ·  %d STR" % [unit["type"].to_upper(), game.modified_card(unit)["strength"]], Rect2(rect.position.x + 106, rect.position.y + 62, 180, 20), 11, MUTED)
		var trait_label := str(unit.get("element", "")).to_upper()
		if unit.get("passive", "") == "regenerate":
			trait_label = "REGEN +1"
		_text(SANS, str(unit.get("rarity", "common")).to_upper(), Rect2(rect.position.x + 106, rect.position.y + 90, 180, 18), 11, RARITY_COLORS.get(unit.get("rarity", "common"), TEAL))
		_text(SANS, trait_label, Rect2(rect.position.x + 106, rect.position.y + 111, 180, 18), 10, TEAL)
		_text(SANS, "LINEUP  #%d" % (game.selected.find(unit["id"]) + 1) if selected else "+  ADD TO LINEUP", Rect2(rect.position.x + 106, rect.position.y + 139, 180, 20), 11, GOLD if selected else MUTED)
	_text(SANS, "READY FOR BATTLE  ·  %d / 8 UNITS" % game.selected.size() if game.deck_ready() else "SELECT EXACTLY EIGHT UNITS  ·  %d / 8" % game.selected.size(), Rect2(305, 842, 800, 24), 14, GOLD if game.deck_ready() else Color("e59c84"))
	if notice != "":
		_text(SANS, notice, Rect2(305, 889, 900, 24), 13, MUTED)
	_draw_button(Rect2(1465, 839, 405, 64), "VIEW CAMPAIGN", true)

func _draw_desktop_inventory() -> void:
	_section_header("ARTIFACT COLLECTION", "Equip your cards", "Each artifact is unique. Equip it to a card or upgrade it with coins.")
	var cards := _inventory_cards()
	var card: Dictionary = cards[inventory_card_index]
	var card_id: String = card["id"]
	_draw_box(Rect2(305, 267, 1565, 86), Color("1a3034"), Color(GOLD, 0.6))
	_text(SANS, "‹", Rect2(315, 278, 65, 45), 29, INK, HORIZONTAL_ALIGNMENT_CENTER)
	_draw_portrait(card, Rect2(405, 275, 48, 68))
	_text(SERIF_BOLD, card["name"], Rect2(470, 277, 500, 28), 20, INK)
	_text(SANS, "%d STRENGTH   ·   %d / 6 ARTIFACTS" % [game.modified_card(card)["strength"], game.equipped_count(card_id)], Rect2(470, 316, 650, 20), 12, GOLD)
	_text(SANS, "SELECT CARD", Rect2(1530, 301, 190, 20), 11, MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	_text(SANS, "›", Rect2(1787, 278, 65, 45), 29, INK, HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(GAME_STATE.ARTIFACTS.size()):
		var item: Dictionary = GAME_STATE.ARTIFACTS[i]
		var id: String = item["id"]
		var rect := Rect2(305 + i * 526, 391, 496, 375)
		var level := int(game.upgrades.get(id, 0))
		var owner: String = game.equipment.get(id, "")
		var equipped := owner == card_id
		_draw_box(rect, Color("182b30"), Color(GOLD, 0.65) if equipped else Color("435456"))
		draw_texture_rect(ICONS["forge"], Rect2(rect.position.x + 190, 411, 116, 116), false)
		_text(SERIF_BOLD, "%s  +%d" % [item["name"], level], Rect2(rect.position.x + 22, 541, 452, 29), 21, INK, HORIZONTAL_ALIGNMENT_CENTER)
		var bonus := "+%d STRENGTH" % (int(item["flat"]) + level) if int(item["flat"]) > 0 else "+%d%% BASE STRENGTH" % (int(item["percent"]) + 5 * level)
		_text(SANS, bonus, Rect2(rect.position.x + 22, 580, 452, 20), 13, TEAL, HORIZONTAL_ALIGNMENT_CENTER)
		var owner_label := "Unequipped" if owner == "" else "Equipped: " + str(game.card_by_id(owner).get("name", "Unknown"))
		_text(SANS, owner_label, Rect2(rect.position.x + 22, 615, 452, 20), 12, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		_draw_button(Rect2(rect.position.x + 28, 656, 213, 68), "UNEQUIP" if equipped else "EQUIP", false)
		var cost: int = game.upgrade_cost(id)
		_draw_button(Rect2(rect.position.x + 255, 656, 213, 68), "MAX LEVEL" if cost < 0 else "UPGRADE  ·  %d" % cost, false)
	_text(SANS, "%d COINS" % game.coins, Rect2(305, 839, 450, 24), 15, GOLD)
	if notice != "":
		_text(SANS, notice, Rect2(305, 885, 1200, 24), 13, MUTED)

func _draw_desktop_battle() -> void:
	var stage: Dictionary = GAME_STATE.STAGES[stage_index]
	_section_header("CHAPTER I  /  STAGE 0%d" % (stage_index + 1), stage["name"], "Strength is both damage and life. Defeat all units before attacking the enemy hero.")
	_text(SANS, "YOUR FRONT  ·  %d UNITS REMAIN" % (battle.player_units.size() - battle.player_index), Rect2(397, 285, 460, 22), 13, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "ENEMY FRONT  ·  %d UNITS REMAIN" % (battle.enemy_units.size() - battle.enemy_index), Rect2(1237, 285, 460, 22), 13, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	if notice != "":
		_text(SANS, notice, Rect2(847, 252, 400, 22), 12, Color("e6ad94"), HORIZONTAL_ALIGNMENT_CENTER)
	_draw_desktop_card(battle.player_front(), Rect2(462, 327, 330, 440), battle.player_index >= battle.player_units.size())
	_draw_desktop_card(battle.enemy_front(), Rect2(1302, 327, 330, 440), battle.enemy_index >= battle.enemy_units.size())
	_text(SERIF_BOLD, "VS", Rect2(947, 433, 200, 50), 34, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	if native_impact != null and native_impact.is_active():
		for i in range(native_impact.get_count()):
			var spark: Vector3 = native_impact.get_spark(i)
			draw_circle(Vector2(spark.x, spark.y), 4.0, Color(TEAL, spark.z * 0.75))
	elif attack_flash > 0:
		# The game remains playable if the optional native class is unavailable.
		draw_circle(Vector2(1047, 527), 18 + (0.6 - attack_flash) * 30, Color(TEAL, attack_flash * 0.55))
	_text(SANS, "MELEE RETALIATES", Rect2(887, 560, 320, 22), 12, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "RANGED DOES NOT", Rect2(887, 585, 320, 22), 12, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "GUARD: HALF STRIKE  ·  SWAP: NEXT UNIT", Rect2(850, 611, 395, 20), 11, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	if battle.result == "":
		_draw_button(Rect2(882, 647, 105, 74), "ATTACK", true)
		_draw_button(Rect2(994, 647, 105, 74), "GUARD", false)
		_draw_button(Rect2(1106, 647, 106, 74), "SWAP" if battle.can_player_swap() else "NO UNIT", false)
		_text(SANS, "SPACE                 G                  S", Rect2(882, 726, 330, 20), 10, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	else:
		_draw_button(Rect2(882, 647, 330, 74), "RETURN TO CAMPAIGN", true)
	var line_y := 806
	var shown: Array = battle.log_lines.slice(maxi(0, battle.log_lines.size() - 4))
	for line in shown:
		_text(SANS, line, Rect2(350, line_y, 1400, 22), 13, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		line_y += 26
	_draw_button(Rect2(1690, 808, 160, 50), "HISTORY  [H]", false)
	if battle.result != "":
		_text(SERIF_BOLD, "VICTORY  ·  +%d COINS" % battle_reward if battle.result == "victory" else "DEFEAT", Rect2(630, 906, 835, 36), 22, GOLD if battle.result == "victory" else Color("df9d8b"), HORIZONTAL_ALIGNMENT_CENTER)

func _draw_desktop_card(card: Dictionary, rect: Rect2, hero: bool) -> void:
	var rarity := str(card.get("rarity", "common"))
	var glow: Color = RARITY_COLORS.get(rarity, RARITY_COLORS["common"])
	var pulse := 0.08 if game.reduced_motion else 0.075 + 0.025 * (sin(elapsed * 1.8) + 1.0)
	# Layered translucent silhouettes create a soft outer halo without shaders.
	for i in range(10, 0, -1):
		draw_rect(rect.grow(float(i) * 3.0), Color(glow, pulse * 0.12))
	draw_rect(rect, Color("1a2d32"))
	_draw_portrait(card, Rect2(rect.position.x + 38, rect.position.y + 46, rect.size.x - 76, rect.size.y - 92))
	var frame_key := ("hero-" if hero else "unit-") + rarity
	var frame: Texture2D = CARD_FRAMES.get(frame_key, HERO_FRAME if hero else UNIT_FRAME)
	draw_texture_rect(frame, rect, false)
	if not game.reduced_motion:
		for i in range(4):
			var phase := elapsed * 0.8 + float(i) * 1.8
			var x := rect.position.x + 15.0 if i % 2 == 0 else rect.end.x - 15.0
			var y := rect.position.y + 28.0 + (0.5 + 0.5 * sin(phase)) * (rect.size.y - 56.0)
			draw_circle(Vector2(x, y), 2.0, Color(glow, 0.3 + 0.15 * sin(phase)))
	var inner_x := rect.position.x + 42
	var inner_width := rect.size.x - 84
	draw_rect(Rect2(inner_x, rect.position.y + 55, inner_width, 27), Color(0.025, 0.04, 0.045, 0.86))
	draw_rect(Rect2(inner_x, rect.position.y + 270, inner_width, 118), Color(0.025, 0.04, 0.045, 0.91))
	draw_line(Vector2(inner_x, rect.position.y + 270), Vector2(inner_x + inner_width, rect.position.y + 270), Color(glow, 0.7), 1)
	_text(SANS, ("HERO" if hero else "UNIT") + "  ·  " + rarity.to_upper(), Rect2(inner_x, rect.position.y + 61, inner_width, 20), 11, glow, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SERIF_BOLD, card["name"], Rect2(inner_x + 4, rect.position.y + 278, inner_width - 8, 26), 17, INK, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, str(card["type"]).to_upper() + ("  ·  " + str(card["element"]).to_upper() if card.has("element") else ""), Rect2(inner_x, rect.position.y + 307, inner_width, 20), 11, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SERIF_BOLD, str(card["strength"]), Rect2(inner_x, rect.position.y + 330, inner_width, 35), 29, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "STRENGTH", Rect2(inner_x, rect.position.y + 365, inner_width, 17), 10, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	var element := str(card.get("element", ""))
	if ICONS.has(element):
		draw_texture_rect(ICONS[element], Rect2(rect.position.x - 70, rect.position.y + 22, 52, 52), false)
		_text(SANS, "ELEMENT", Rect2(rect.position.x - 100, rect.position.y + 78, 110, 18), 9, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	var row := 0
	for effect in ["fire", "poison", "frost", "lightning"]:
		if card["effects"].has(effect):
			var p := Vector2(rect.end.x + 16, rect.position.y + 22 + row * 62)
			var effect_color: Color = {"fire": Color("ef9b64"), "poison": Color("8fd376"), "frost": Color("87dce5"), "lightning": Color("d5c7ff")}.get(effect, TEAL)
			draw_circle(p + Vector2(24, 24), 29, Color(effect_color, 0.15))
			draw_texture_rect(ICONS[effect], Rect2(p, Vector2(48, 48)), false)
			_text(SANS, str(card["effects"][effect]), Rect2(p.x + 48, p.y + 15, 30, 20), 13, INK)
			row += 1

func _draw_portrait(_card: Dictionary, rect: Rect2) -> void:
	# Character artwork is intentionally withheld until the user requests it.
	draw_rect(rect, Color("17282d"))
	draw_rect(rect.grow(-2), Color(GOLD, 0.22), false, 1)
	draw_line(rect.position + Vector2(8, 8), rect.end - Vector2(8, 8), Color(GOLD, 0.10), 1)
	draw_line(Vector2(rect.end.x - 8, rect.position.y + 8), Vector2(rect.position.x + 8, rect.end.y - 8), Color(GOLD, 0.10), 1)

func _draw_desktop_unavailable() -> void:
	var copy: Array = DESCRIPTIONS.get(modal, ["This destination awaits.", "This feature is not implemented yet."])
	_section_header("THE WORLD", _title_for(modal), copy[0])
	_draw_box(Rect2(305, 295, 1565, 500), Color("16272d"), Color(GOLD, 0.5))
	if ICONS.has(modal):
		draw_texture_rect(ICONS[modal], Rect2(983, 355, 210, 210), false)
	_text(SERIF, copy[1], Rect2(420, 603, 1330, 32), 19, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_draw_button(Rect2(862, 685, 450, 65), "RETURN TO WORLD", false)

func _draw_retreat_confirmation() -> void:
	draw_rect(Rect2(0, 0, 1920, 1080), Color(0.005, 0.01, 0.015, 0.8))
	_draw_box(Rect2(605, 335, 710, 340), Color("172a30"), GOLD)
	_text(SERIF_BOLD, "RETREAT FROM BATTLE?", Rect2(635, 390, 650, 40), 25, INK, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "Your current battle will be lost. No coins are awarded.", Rect2(640, 460, 640, 25), 14, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_draw_button(Rect2(655, 553, 285, 68), "KEEP FIGHTING", false)
	_draw_button(Rect2(980, 553, 285, 68), "RETREAT", true)

func _navigate(destination: String) -> void:
	history_open = false
	if modal == "battle" and battle.result == "" and destination != "battle":
		pending_route = destination
		confirm_retreat = true
		return
	_transition_to(destination)
	notice = ""
	desktop_message = ""

func _gui_input(event: InputEvent) -> void:
	if transition_active:
		accept_event()
		return
	if history_open and event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		_history_scroll(1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else -1)
		accept_event()
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_desktop_down(event.position)
		else:
			_desktop_up(event.position)
		accept_event()
	elif event is InputEventMouseMotion and dragging:
		_desktop_move(event.position)
		accept_event()
	elif event is InputEventScreenTouch:
		if event.pressed and active_touch == -1:
			active_touch = event.index
			_desktop_down(event.position)
		elif not event.pressed and event.index == active_touch:
			_desktop_up(event.position)
			active_touch = -1
		accept_event()
	elif event is InputEventScreenDrag and event.index == active_touch:
		_desktop_move(event.position)
		accept_event()

func _unhandled_key_input(event: InputEvent) -> void:
	if transition_active:
		return
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if confirm_retreat:
		if event.keycode == KEY_ESCAPE:
			confirm_retreat = false
		get_viewport().set_input_as_handled()
		return
	if history_open:
		match event.keycode:
			KEY_ESCAPE, KEY_H:
				history_open = false
			KEY_UP:
				_history_scroll(1)
			KEY_DOWN:
				_history_scroll(-1)
		get_viewport().set_input_as_handled()
		return
	if event.keycode == KEY_H and modal == "battle":
		history_open = true
		history_offset = 0
		get_viewport().set_input_as_handled()
		return
	match event.keycode:
		KEY_ESCAPE:
			_navigate("campaign" if modal == "battle" else "")
		KEY_1:
			_navigate("")
		KEY_2:
			_navigate("campaign")
		KEY_3:
			_navigate("deck")
		KEY_4:
			_navigate("inventory")
		KEY_LEFT:
			if modal == "":
				target_offset = 0
		KEY_RIGHT:
			if modal == "":
				target_offset = 720
		KEY_SPACE:
			if modal == "battle":
				_desktop_battle_click(Vector2(930, 684))
		KEY_G:
			if modal == "battle" and battle.result == "":
				_desktop_battle_click(Vector2(1040, 684))
		KEY_S:
			if modal == "battle" and battle.result == "":
				_desktop_battle_click(Vector2(1150, 684))
		_:
			return
	get_viewport().set_input_as_handled()

func _desktop_down(pos: Vector2) -> void:
	press_pos = pos
	last_pos = pos
	dragging = true
	dragged = false

func _desktop_move(pos: Vector2) -> void:
	if not dragging:
		return
	if pos.distance_to(press_pos) > 12:
		dragged = true
	if not confirm_retreat and modal == "" and WORLD_VIEW.has_point(press_pos) and dragged:
		world_offset = clampf(world_offset - (pos.x - last_pos.x) * 720.0 / WORLD_VIEW.size.x, 0.0, 720.0)
	last_pos = pos

func _desktop_up(pos: Vector2) -> void:
	if not dragging:
		return
	dragging = false
	if dragged:
		if modal == "" and WORLD_VIEW.has_point(press_pos):
			var movement := pos.x - press_pos.x
			target_offset = (720.0 if movement < 0 else 0.0) if absf(movement) > 75 else (720.0 if world_offset > 360 else 0.0)
		return
	_desktop_click(pos)

func _desktop_click(pos: Vector2) -> void:
	if history_open:
		if Rect2(1175, 250, 85, 60).has_point(pos) or Rect2(1080, 815, 180, 55).has_point(pos):
			history_open = false
		elif Rect2(660, 815, 180, 55).has_point(pos):
			_history_scroll(12)
		elif Rect2(870, 815, 180, 55).has_point(pos):
			_history_scroll(-12)
		return
	if confirm_retreat:
		if Rect2(655, 553, 285, 68).has_point(pos):
			confirm_retreat = false
		elif Rect2(980, 553, 285, 68).has_point(pos):
			confirm_retreat = false
			_transition_to(pending_route)
			notice = ""
		return
	if MOTION_TOGGLE.has_point(pos):
		game.reduced_motion = not game.reduced_motion
		game.save()
		desktop_message = "Settings saved." if game.last_save_ok else "Could not save settings."
		return
	for i in range(NAV_ITEMS.size()):
		if _nav_rect(i).has_point(pos):
			_navigate(NAV_ITEMS[i]["id"])
			return
	# Page drawing is centered; convert input back into its original local coordinates.
	if modal != "":
		pos -= PAGE_CENTER_OFFSET
	match modal:
		"": _desktop_world_click(pos)
		"campaign": _desktop_campaign_click(pos)
		"deck": _desktop_deck_click(pos)
		"inventory": _desktop_inventory_click(pos)
		"battle": _desktop_battle_click(pos)
		_:
			if Rect2(862, 685, 450, 65).has_point(pos):
				_navigate("")

func _desktop_world_click(pos: Vector2) -> void:
	if Rect2(1505, 510, 160, 60).has_point(pos):
		target_offset = 0.0
		return
	if Rect2(1680, 510, 172, 60).has_point(pos):
		target_offset = 720.0
		return
	if not WORLD_VIEW.has_point(pos):
		return
	for place in WORLD_PLACES:
		var p: Vector2 = _world_marker_position(place)
		if p.x < WORLD_VIEW.position.x + 110 or p.x > WORLD_VIEW.end.x - 110:
			continue
		if pos.distance_to(p) < 80 or Rect2(p.x - 114, p.y + 55, 228, 60).has_point(pos):
			_navigate(place["id"])
			return

func _desktop_campaign_click(pos: Vector2) -> void:
	if Rect2(1465, 841, 405, 62).has_point(pos):
		_navigate("deck")
		return
	for i in range(GAME_STATE.STAGES.size()):
		if Rect2(305 + i * 526, 303, 496, 477).has_point(pos):
			if i > game.completed:
				notice = "Clear the previous stage first."
			elif not game.deck_ready():
				notice = "Select exactly eight units in your deck first."
			elif battle.start(game, i):
				stage_index = i
				battle_reward = 0
				_transition_to("battle")
				notice = ""
			return

func _desktop_deck_click(pos: Vector2) -> void:
	if Rect2(1465, 839, 405, 64).has_point(pos):
		_navigate("campaign")
		return
	for i in range(GAME_STATE.UNITS.size()):
		if Rect2(305 + (i % 5) * 317, 384 + int(i / 5) * 202, 297, 177).has_point(pos):
			if game.toggle_unit(GAME_STATE.UNITS[i]["id"]):
				notice = "Lineup saved." if game.last_save_ok else "Could not save on this device."
			else:
				notice = "Remove a unit before adding another."
			return

func _desktop_inventory_click(pos: Vector2) -> void:
	var cards := _inventory_cards()
	if Rect2(305, 267, 100, 86).has_point(pos):
		inventory_card_index = posmod(inventory_card_index - 1, cards.size())
		notice = ""
		return
	if Rect2(1760, 267, 110, 86).has_point(pos):
		inventory_card_index = posmod(inventory_card_index + 1, cards.size())
		notice = ""
		return
	for i in range(GAME_STATE.ARTIFACTS.size()):
		var x := 305.0 + i * 526.0
		var id: String = GAME_STATE.ARTIFACTS[i]["id"]
		if Rect2(x + 28, 656, 213, 68).has_point(pos):
			if game.toggle_artifact(id, cards[inventory_card_index]["id"]):
				notice = "Equipment saved." if game.last_save_ok else "Could not save on this device."
			else:
				notice = "This card has no free artifact slots."
			return
		if Rect2(x + 255, 656, 213, 68).has_point(pos):
			if game.upgrade_artifact(id):
				notice = "Artifact upgraded." if game.last_save_ok else "Could not save on this device."
			elif game.upgrade_cost(id) < 0:
				notice = "This artifact is at maximum level."
			else:
				notice = "Not enough coins. Win campaign stages to earn more."
			return

func _desktop_battle_click(pos: Vector2) -> void:
	if Rect2(1690, 808, 160, 50).has_point(pos):
		history_open = true
		history_offset = 0
		return
	if not Rect2(882, 647, 330, 74).has_point(pos):
		return
	if battle.result == "":
		if Rect2(882, 647, 105, 74).has_point(pos):
			battle.player_attack()
			attack_flash = 0.0 if game.reduced_motion else 0.6
			if native_impact != null:
				native_impact.start(1047.0, 527.0, game.reduced_motion)
		elif Rect2(994, 647, 105, 74).has_point(pos):
			battle.player_guard()
			attack_flash = 0.0
		elif Rect2(1106, 647, 106, 74).has_point(pos):
			if not battle.player_swap():
				notice = "No reserve unit available."
				return
			attack_flash = 0.0
		else:
			return
		notice = ""
		if battle.result == "victory":
			battle_reward = game.mark_stage_won(stage_index)
	else:
		_transition_to("campaign")
		notice = "+%d coins earned." % battle_reward if battle.result == "victory" else "Your deck can try again."
		if not game.last_save_ok:
			notice = "Could not save progress on this device."

func _hovered(rect: Rect2) -> bool:
	if transition_active:
		return false
	if history_open and rect not in [Rect2(660, 815, 180, 55), Rect2(870, 815, 180, 55), Rect2(1080, 815, 180, 55)]:
		return false
	if confirm_retreat and rect != Rect2(655, 553, 285, 68) and rect != Rect2(980, 553, 285, 68):
		return false
	var mouse := get_local_mouse_position()
	return rect.has_point(mouse - PAGE_CENTER_OFFSET if page_draw_active else mouse)

# A button remains legible without relying on motion or color alone.
func _draw_button(rect: Rect2, label: String, primary: bool) -> void:
	var hover := _hovered(rect)
	var fill := Color("62553b") if primary and hover else (Color("544934") if primary else (Color("334c4d") if hover else Color("26363a")))
	draw_rect(rect, fill)
	draw_rect(rect, Color(GOLD, 1.0 if hover else 0.8), false, 2 if hover else 1)
	draw_line(rect.position + Vector2(6, 5), Vector2(rect.end.x - 6, rect.position.y + 5), Color(INK, 0.16 if hover else 0.07), 1)
	_text(SERIF_BOLD, label, Rect2(rect.position.x, rect.position.y + (rect.size.y - 22) / 2, rect.size.x, 26), 15, INK, HORIZONTAL_ALIGNMENT_CENTER)

func _is_interactive(pos: Vector2) -> bool:
	if transition_active:
		return false
	if history_open:
		return Rect2(1175, 250, 85, 60).has_point(pos) or Rect2(660, 815, 600, 55).has_point(pos)
	if confirm_retreat:
		return Rect2(655, 553, 285, 68).has_point(pos) or Rect2(980, 553, 285, 68).has_point(pos)
	if MOTION_TOGGLE.has_point(pos):
		return true
	for i in range(NAV_ITEMS.size()):
		if _nav_rect(i).has_point(pos):
			return true
	if modal != "":
		pos -= PAGE_CENTER_OFFSET
	match modal:
		"":
			if Rect2(1505, 510, 347, 60).has_point(pos):
				return true
			for place in WORLD_PLACES:
				var p: Vector2 = _world_marker_position(place)
				if p.x >= WORLD_VIEW.position.x + 110 and p.x <= WORLD_VIEW.end.x - 110 and Rect2(p.x - 114, p.y - 72, 228, 186).has_point(pos):
					return true
		"campaign":
			if Rect2(1465, 841, 405, 62).has_point(pos):
				return true
			for i in range(GAME_STATE.STAGES.size()):
				if Rect2(305 + i * 526, 303, 496, 477).has_point(pos):
					return true
		"deck":
			if Rect2(1465, 839, 405, 64).has_point(pos):
				return true
			for i in range(GAME_STATE.UNITS.size()):
				if Rect2(305 + (i % 5) * 317, 384 + int(i / 5) * 202, 297, 177).has_point(pos):
					return true
		"inventory":
			if Rect2(305, 267, 100, 86).has_point(pos) or Rect2(1760, 267, 110, 86).has_point(pos):
				return true
			for i in range(GAME_STATE.ARTIFACTS.size()):
				if Rect2(333 + i * 526, 656, 440, 68).has_point(pos):
					return true
		"battle":
			return Rect2(882, 647, 330, 74).has_point(pos) or Rect2(1690, 808, 160, 50).has_point(pos)
		_:
			return Rect2(862, 685, 450, 65).has_point(pos)
	return false

func _history_scroll(steps: int) -> void:
	# Offset counts entries older than the newest. Keep the last page reachable.
	history_offset = clampi(history_offset + steps, 0, maxi(0, battle.history.size() - 14))

func _draw_history() -> void:
	draw_rect(Rect2(0, 0, 1920, 1080), Color(0.005, 0.01, 0.015, 0.86))
	_draw_box(Rect2(605, 220, 710, 680), Color("15272d"), GOLD)
	_text(SANS, "BATTLE  /  EVENTS", Rect2(650, 258, 470, 20), 12, GOLD)
	_text(SERIF_BOLD, "Battle history", Rect2(650, 295, 540, 35), 24, INK)
	_text(SANS, "×", Rect2(1195, 257, 50, 35), 27, INK, HORIZONTAL_ALIGNMENT_CENTER)
	draw_line(Vector2(650, 348), Vector2(1270, 348), Color(GOLD, 0.35), 1)
	var last := maxi(0, battle.history.size() - history_offset)
	var first := maxi(0, last - 14)
	for i in range(first, last):
		var y := 365.0 + (i - first) * 29.0
		_text(SANS, str(battle.history[i]), Rect2(650, y, 620, 22), 13, INK)
	_text(SANS, "%d–%d / %d  ·  WHEEL OR ARROWS TO SCROLL" % [first + 1 if last > 0 else 0, last, battle.history.size()], Rect2(650, 776, 620, 20), 10, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_draw_button(Rect2(660, 815, 180, 55), "OLDER", false)
	_draw_button(Rect2(870, 815, 180, 55), "NEWER", false)
	_draw_button(Rect2(1080, 815, 180, 55), "CLOSE", false)
