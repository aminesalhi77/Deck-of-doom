extends Control
## Hub, deck, campaign and battle interface. Game rules live in separate models.
## All positions are in the project's 720 x 1280 design space.

const GAME_STATE = preload("res://scripts/game_state.gd")
const BATTLE = preload("res://scripts/battle.gd")
const SERIF = preload("res://assets/fonts/DejaVuSerif.ttf")
const SERIF_BOLD = preload("res://assets/fonts/DejaVuSerif-Bold.ttf")
const SANS = preload("res://assets/fonts/DejaVuSans.ttf")
const LEFT_WORLD = preload("res://assets/backgrounds/main-left.png")
const RIGHT_WORLD = preload("res://assets/backgrounds/main-right.png")
const CIRCLE = preload("res://assets/ui/buttons/circle.png")
const WORLD_CLOUDS = preload("res://assets/production/world/clouds-alpha.png")
const WORLD_RAYS = preload("res://assets/production/world/light-rays-alpha.png")
const WORLD_LIGHT = preload("res://assets/production/world/light-glow-alpha.png")
const HERO_FRAME = preload("res://assets/cards/frames/hero-rare.png")
const UNIT_FRAME = preload("res://assets/cards/frames/unit-common.png")
const ICONS = {
	"campaign": preload("res://assets/ui/icons/campaign.png"),
	"dungeon": preload("res://assets/ui/icons/dungeon.png"),
	"arena": preload("res://assets/ui/icons/arena.png"),
	"treasure": preload("res://assets/ui/icons/treasure.png"),
	"quests": preload("res://assets/ui/icons/quests.png"),
	"town": preload("res://assets/ui/icons/town.png"),
	"guild": preload("res://assets/ui/icons/guild.png"),
	"forge": preload("res://assets/ui/icons/forge.png"),
	"alchemist": preload("res://assets/ui/icons/alchemist.png"),
	"summon": preload("res://assets/ui/icons/summon.png"),
	"sparring": preload("res://assets/ui/icons/forge.png"),
	"market": preload("res://assets/ui/icons/market.png"),
	"shop": preload("res://assets/ui/icons/shop.png"),
	"deck": preload("res://assets/ui/icons/deck.png"),
	"inventory": preload("res://assets/ui/icons/inventory.png"),
	"gold": preload("res://assets/ui/icons/gold.png"),
	"gems": preload("res://assets/ui/icons/gems.png"),
	"energy": preload("res://assets/ui/icons/energy.png"),
	"profile": preload("res://assets/ui/icons/profile.png"),
	"fire": preload("res://assets/ui/icons/element-fire.png"),
	"frost": preload("res://assets/ui/icons/element-frost.png"),
	"poison": preload("res://assets/ui/icons/element-poison.png"),
	"lightning": preload("res://assets/ui/icons/element-lightning.png"),
}
const NAV = [
	{"id": "shop", "label": "SHOP"},
	{"id": "deck", "label": "DECK"},
	{"id": "campaign", "label": "CAMPAIGN"},
	{"id": "quests", "label": "QUESTS"},
	{"id": "inventory", "label": "ITEMS"},
]
const PLACES = [
	{"id": "treasure", "label": "TREASURE TOWER", "sub": "A perilous ascent", "pos": Vector2(175, 315), "r": 66.0},
	{"id": "dungeon", "label": "DUNGEONS", "sub": "Enter the depths", "pos": Vector2(535, 345), "r": 66.0},
	{"id": "campaign", "label": "CAMPAIGN", "sub": "Begin your journey", "pos": Vector2(355, 584), "r": 90.0},
	{"id": "arena", "label": "ARENA", "sub": "Prove your strength", "pos": Vector2(178, 826), "r": 66.0},
	{"id": "quests", "label": "QUESTS", "sub": "Seek your purpose", "pos": Vector2(535, 846), "r": 66.0},
	{"id": "town", "label": "TOWN HALL", "sub": "A place to rebuild", "pos": Vector2(893, 315), "r": 66.0},
	{"id": "guild", "label": "GUILD", "sub": "Stand together", "pos": Vector2(1255, 350), "r": 66.0},
	{"id": "forge", "label": "FORGE", "sub": "Temper your gear", "pos": Vector2(880, 590), "r": 66.0},
	{"id": "alchemist", "label": "ALCHEMIST", "sub": "Brew and refine", "pos": Vector2(1255, 615), "r": 66.0},
	{"id": "summon", "label": "SUMMON", "sub": "Call the forgotten", "pos": Vector2(890, 860), "r": 66.0},
	{"id": "market", "label": "MARKET", "sub": "Browse the wares", "pos": Vector2(1250, 875), "r": 66.0},
]
const DESCRIPTIONS = {
	"shop": ["Supplies for the road ahead.", "The shop and its economy are not implemented yet."],
	"quests": ["Every journey begins with a task.", "Quests and rewards are not implemented yet."],
	"treasure": ["Climb higher into the unknown.", "Treasure Tower is not implemented yet."],
	"dungeon": [
		"Four elemental wings. Three rooms each. A relic waits beyond the final seal.",
		"Clear rooms to unlock the next descent; replay cleared rooms for coins.",
	],
	"arena": ["Test your deck against rivals.", "Arena battles are not implemented yet."],
	"town": ["A sanctuary among the ruins.", "Town Hall is not implemented yet."],
	"guild": ["No one faces the darkness alone.", "Guilds are not implemented yet."],
	"forge": ["Shape iron into something greater.", "Crafting and upgrades are not implemented yet."],
	"alchemist": ["Even the smallest vial holds promise.", "Alchemy is not implemented yet."],
	"summon": ["Call forgotten champions to your side.", "Summoning is not implemented yet."],
	"market": ["A gathering of curious wares.", "The market is not implemented yet."],
}
const INK = Color("e9dfcb")
const MUTED = Color("abb7b8")
const GOLD = Color("d9b978")
const TEAL = Color("78c6c6")

var world_offset: float = 0.0
var target_offset: float = 0.0
var dragging := false
var dragged := false
var press_pos := Vector2.ZERO
var last_pos := Vector2.ZERO
var active_touch := -1
var modal := ""
var elapsed := 0.0
var attack_flash := 0.0
var game = GAME_STATE.new()
var battle = BATTLE.new()
var stage_index := 0
var campaign_page := 0
const STAGES_PER_PAGE := 3
var inventory_card_index := 0
var battle_reward := 0
var battle_reward_claimed := false
var battle_reward_pending := false
var battle_reward_gems := 0
# >= 0 while an Ashen Circuit exhibition bout is the active battle (-1 = campaign/dungeon).
var battle_arena_tier := -1
# Dungeon battle context is kept beside the shared reward transaction state.
var battle_dungeon_id := ""
var battle_dungeon_floor := -1
var battle_dungeon_artifact := ""
var notice := ""
var native_atmosphere: Object

func _ready() -> void:
	game.load_save()
	# Optional native presentation class; the static fallback keeps the hub usable.
	if ClassDB.class_exists("DeckAtmosphereEffect"):
		native_atmosphere = ClassDB.instantiate("DeckAtmosphereEffect")
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	grab_focus()
	set_process(true)

func _process(delta: float) -> void:
	elapsed += delta
	attack_flash = maxf(0.0, attack_flash - delta)
	if not dragging:
		world_offset = lerpf(world_offset, target_offset, minf(delta * 9.0, 1.0))
	queue_redraw()

func _draw() -> void:
	_draw_world()
	_draw_header()
	_draw_bottom()
	if modal in ["deck", "campaign", "battle", "inventory"]:
		_draw_game_screen()
	elif modal != "":
		_draw_modal()

func _draw_world() -> void:
	draw_texture_rect(LEFT_WORLD, Rect2(-world_offset, 0, 720, 1280), false)
	draw_texture_rect(RIGHT_WORLD, Rect2(720 - world_offset, 0, 720, 1280), false)
	# The overlay lets labels remain readable while retaining the scenery.
	draw_rect(Rect2(0, 0, 720, 1280), Color(0.015, 0.025, 0.035, 0.24))
	_draw_world_atmosphere()
	draw_rect(Rect2(0, 112, 720, 84), Color(0.025, 0.039, 0.047, 0.66))
	draw_line(Vector2(40, 196), Vector2(680, 196), Color(0.77, 0.67, 0.45, 0.25), 1)
	var heading := "THE WILDS" if world_offset < 360 else "THE SETTLEMENT"
	var small := "BATTLES  /  EXPLORE" if world_offset < 360 else "TOWN  /  PREPARE"
	_text(SANS, small, Rect2(42, 121, 340, 18), 12, GOLD)
	_text(SERIF, heading, Rect2(42, 143, 430, 39), 25, INK)
	_text(SANS, "DRAG TO EXPLORE  ›", Rect2(445, 152, 232, 22), 13, MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	# Restrained motion: a quiet shimmer over the water, never across the HUD.
	var shimmer := 0.025 + 0.012 * sin(elapsed * 0.8)
	draw_rect(Rect2(0, 975, 720, 2), Color(0.43, 0.78, 0.8, shimmer))
	for i in range(PLACES.size()):
		var place: Dictionary = PLACES[i]
		var p: Vector2 = place["pos"] - Vector2(world_offset, 0)
		if p.x < -140 or p.x > 860:
			continue
		_draw_place(place, p, i)
	# Page indicator does not imply that the backgrounds are a single picture.
	draw_circle(Vector2(350, 1070), 4.5, GOLD if world_offset < 360 else Color("596668"))
	draw_circle(Vector2(370, 1070), 4.5, GOLD if world_offset >= 360 else Color("596668"))
	_text(SANS, "WILDS", Rect2(251, 1059, 80, 20), 11, MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	_text(SANS, "TOWN", Rect2(389, 1059, 80, 20), 11, MUTED)

func _atmosphere_state() -> Vector3:
	if native_atmosphere != null:
		return native_atmosphere.sample(elapsed, world_offset, game.reduced_motion)
	# Static, readable fallback when the platform has no native effect build.
	return Vector3(0, 0, 0.65)

func _draw_world_atmosphere() -> void:
	var atmosphere := _atmosphere_state()
	# Cropped source windows keep the mist inside the portrait page while it drifts.
	var cloud_size := WORLD_CLOUDS.get_size()
	draw_texture_rect_region(WORLD_CLOUDS, Rect2(0, 0, 720, 640), Rect2(40.0 + atmosphere.x, 0, 664.0, cloud_size.y), Color(1, 1, 1, 0.15))
	# A slower lower bank gives the valley a second depth plane.
	var lower := Vector3(0, 0, 0.65)
	if native_atmosphere != null:
		lower = native_atmosphere.sample(elapsed * 0.6 + 7.0, world_offset * 0.7, game.reduced_motion)
	draw_texture_rect_region(WORLD_CLOUDS, Rect2(0, 640, 720, 640), Rect2(90.0 + lower.x, 0, 664.0, cloud_size.y), Color(0.78, 0.86, 1.0, 0.09))
	var rays_size := WORLD_RAYS.get_size()
	draw_texture_rect_region(WORLD_RAYS, Rect2(0, 0, 720, 660), Rect2(40.0 + atmosphere.y, 0, 643.0, rays_size.y), Color(1, 1, 1, 0.13 * atmosphere.z))

func _draw_place(place: Dictionary, p: Vector2, index: int) -> void:
	var radius: float = place["r"]
	var is_featured: bool = place["id"] == "campaign"
	# Locally illuminated place: a warm breathing glow behind the marker.
	var lamp := 0.65
	if native_atmosphere != null:
		lamp = native_atmosphere.sample_lantern(index, elapsed, game.reduced_motion)
	var glow_r := radius + 42.0
	draw_texture_rect_region(WORLD_LIGHT, Rect2(p - Vector2.ONE * glow_r, Vector2.ONE * glow_r * 2.0), Rect2(Vector2.ZERO, WORLD_LIGHT.get_size()), Color(1.0, 0.66, 0.30, 0.20 * lamp))
	draw_circle(p + Vector2(0, 5), radius + 10, Color(0.01, 0.02, 0.025, 0.48))
	draw_circle(p, radius - 6, Color(0.035, 0.055, 0.062, 0.88))
	draw_texture_rect(CIRCLE, Rect2(p - Vector2.ONE * (radius + 8), Vector2.ONE * (radius + 8) * 2), false)
	var icon_size := radius * (1.20 if is_featured else 1.13)
	draw_texture_rect(ICONS[place["id"]], Rect2(p - Vector2.ONE * icon_size / 2.0, Vector2.ONE * icon_size), false)
	var width := 230.0 if is_featured else 198.0
	var label_rect := Rect2(p.x - width / 2, p.y + radius - 3, width, 38)
	draw_rect(label_rect, Color(0.025, 0.04, 0.047, 0.95))
	draw_line(label_rect.position, label_rect.position + Vector2(width, 0), Color(GOLD, 0.7), 1.0)
	draw_line(label_rect.position + Vector2(12, 37), label_rect.position + Vector2(width - 12, 37), Color(GOLD, 0.35), 1.0)
	_text(SERIF_BOLD, place["label"], Rect2(label_rect.position.x, label_rect.position.y + 6, width, 24), 16 if is_featured else 13, INK, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, place["sub"], Rect2(p.x - width / 2 - 10, label_rect.end.y + 7, width + 20, 20), 12, Color("d6d5c8"), HORIZONTAL_ALIGNMENT_CENTER)

func _draw_header() -> void:
	draw_rect(Rect2(0, 0, 720, 112), Color("101b22"))
	draw_rect(Rect2(0, 105, 720, 7), Color("4b4432"))
	draw_line(Vector2(0, 104), Vector2(720, 104), GOLD, 1)
	draw_circle(Vector2(56, 53), 37, Color("293a3b"))
	draw_arc(Vector2(56, 53), 37, 0, TAU, 48, GOLD, 2)
	draw_texture_rect(ICONS["profile"], Rect2(26, 22, 60, 60), false)
	_text(SANS, "THE WAYFARER", Rect2(104, 24, 220, 19), 12, GOLD)
	_text(SERIF_BOLD, "Deck of Doom", Rect2(104, 44, 250, 29), 21, INK)
	_text(SANS, "CAMPAIGN  ·  %d / %d" % [game.completed, GAME_STATE.STAGES.size()], Rect2(105, 78, 200, 18), 10, MUTED)
	var resources = ["gold", "gems", "energy"]
	for i in range(resources.size()):
		var x := 364.0 + i * 116.0
		draw_rect(Rect2(x, 34, 104, 42), Color(0.025, 0.04, 0.05, 0.85))
		draw_rect(Rect2(x, 34, 104, 42), Color(0.54, 0.49, 0.37, 0.45), false, 1)
		draw_texture_rect(ICONS[resources[i]], Rect2(x + 5, 39, 32, 32), false)
		var resource_value := str(game.coins) if i == 0 else (str(game.gems) if i == 1 else "—")
		_text(SANS, resource_value, Rect2(x + 37, 43, 62, 22), 14, INK, HORIZONTAL_ALIGNMENT_CENTER)

func _draw_bottom() -> void:
	draw_rect(Rect2(0, 1102, 720, 178), Color("101a20"))
	draw_line(Vector2(0, 1102), Vector2(720, 1102), GOLD, 2)
	draw_line(Vector2(0, 1108), Vector2(720, 1108), Color(0.71, 0.63, 0.45, 0.25), 1)
	for i in range(NAV.size()):
		var item: Dictionary = NAV[i]
		var x := i * 144.0
		var featured: bool = item["id"] == "campaign"
		if featured:
			draw_rect(Rect2(x + 8, 1112, 128, 151), Color(0.27, 0.24, 0.17, 0.3))
			draw_line(Vector2(x + 22, 1113), Vector2(x + 122, 1113), GOLD, 2)
		if i > 0:
			draw_line(Vector2(x, 1132), Vector2(x, 1230), Color(0.55, 0.52, 0.44, 0.17), 1)
		var icon_size := 76.0 if featured else 66.0
		draw_texture_rect(ICONS[item["id"]], Rect2(x + (144 - icon_size) / 2, 1133 - (6 if featured else 0), icon_size, icon_size), false)
		_text(SANS, item["label"], Rect2(x + 2, 1213, 140, 23), 12, GOLD if featured else INK, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "DECK OF DOOM  ·  THE ROAD BEGINS", Rect2(0, 1253, 720, 15), 9, Color("829091"), HORIZONTAL_ALIGNMENT_CENTER)

func _draw_modal() -> void:
	draw_rect(Rect2(0, 0, 720, 1280), Color(0.005, 0.01, 0.015, 0.84))
	var panel := Rect2(45, 225, 630, 815)
	draw_rect(panel, Color("14232a"))
	draw_rect(panel.grow(-6), Color("101a20"))
	draw_rect(panel, Color("b19560"), false, 2)
	draw_rect(panel.grow(-8), Color(0.67, 0.57, 0.39, 0.35), false, 1)
	_text(SANS, "DECK OF DOOM  /  NOT YET AVAILABLE", Rect2(79, 257, 510, 18), 11, GOLD)
	_text(SANS, "×", Rect2(609, 246, 45, 42), 30, INK, HORIZONTAL_ALIGNMENT_CENTER)
	draw_line(Vector2(80, 296), Vector2(640, 296), Color(0.73, 0.64, 0.43, 0.4), 1)
	var title := _title_for(modal)
	_text(SERIF_BOLD, title, Rect2(78, 325, 564, 45), 30, INK, HORIZONTAL_ALIGNMENT_CENTER)
	draw_circle(Vector2(360, 510), 100, Color("1b3034"))
	draw_arc(Vector2(360, 510), 101, 0, TAU, 72, Color(GOLD, 0.7), 2)
	draw_texture_rect(ICONS[modal], Rect2(285, 435, 150, 150), false)
	var copy: Array = DESCRIPTIONS[modal]
	_text(SERIF, copy[0], Rect2(80, 694, 560, 36), 20, INK, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, copy[1], Rect2(78, 750, 564, 28), 14, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	draw_rect(Rect2(151, 866, 418, 64), Color("26363a"))
	draw_rect(Rect2(151, 866, 418, 64), Color(GOLD, 0.7), false, 1)
	_text(SERIF_BOLD, "RETURN TO THE WORLD", Rect2(151, 886, 418, 26), 15, INK, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "THIS FEATURE IS NOT AVAILABLE YET", Rect2(90, 977, 540, 19), 10, MUTED, HORIZONTAL_ALIGNMENT_CENTER)

func _title_for(id: String) -> String:
	match id:
		"deck": return "YOUR DECK"
		"inventory": return "INVENTORY"
		"town": return "TOWN HALL"
		"dungeon": return "THE DEEP ROADS"
		"treasure": return "TREASURE TOWER"
		_: return id.to_upper()

func _text(font: Font, value: String, rect: Rect2, font_size: int, color: Color, alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> void:
	# Rect y is the top of the text box; draw_string uses a baseline.
	draw_string(font, Vector2(rect.position.x, rect.position.y + font.get_ascent(font_size)), value, alignment, rect.size.x, font_size, color, TextServer.JUSTIFICATION_NONE, TextServer.DIRECTION_AUTO, TextServer.ORIENTATION_HORIZONTAL)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and active_touch == -1:
			active_touch = event.index
			_pointer_down(event.position)
		elif not event.pressed and event.index == active_touch:
			_pointer_up(event.position)
			active_touch = -1
		accept_event()
	elif event is InputEventScreenDrag and event.index == active_touch:
		_pointer_move(event.position)
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_pointer_down(event.position)
		else:
			_pointer_up(event.position)
		accept_event()
	elif event is InputEventMouseMotion and dragging:
		_pointer_move(event.position)
		accept_event()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_ESCAPE and modal != "":
		if modal == "battle":
			if battle_reward_pending:
				notice = "Reward not saved. Retry before leaving."
			else:
				modal = "campaign"
		else:
			modal = ""
		get_viewport().set_input_as_handled()
	elif modal == "" and event.keycode in [KEY_LEFT, KEY_RIGHT]:
		target_offset = 0.0 if event.keycode == KEY_LEFT else 720.0
		get_viewport().set_input_as_handled()

func _pointer_down(pos: Vector2) -> void:
	press_pos = pos
	last_pos = pos
	dragging = true
	dragged = false

func _pointer_move(pos: Vector2) -> void:
	if not dragging:
		return
	if pos.distance_to(press_pos) > 12:
		dragged = true
	if modal == "" and press_pos.y > 196 and press_pos.y < 1102 and dragged:
		world_offset = clampf(world_offset - (pos.x - last_pos.x), 0.0, 720.0)
	last_pos = pos

func _pointer_up(pos: Vector2) -> void:
	if not dragging:
		return
	dragging = false
	if modal in ["deck", "campaign", "battle", "inventory"]:
		if not dragged:
			_game_click(pos)
		return
	if modal != "":
		if not dragged and (Rect2(585, 230, 80, 70).has_point(pos) or Rect2(151, 856, 418, 90).has_point(pos) or not Rect2(45, 225, 630, 815).has_point(pos)):
			modal = ""
		return
	if dragged:
		var delta_x := pos.x - press_pos.x
		if absf(delta_x) > 70:
			target_offset = 720.0 if delta_x < 0 else 0.0
		else:
			target_offset = 720.0 if world_offset > 360 else 0.0
		return
	if pos.y >= 1102 and pos.y <= 1248:
		var index := clampi(int(pos.x / 144.0), 0, NAV.size() - 1)
		modal = NAV[index]["id"]
		return
	if pos.y > 196 and pos.y < 1035:
		for place in PLACES:
			var p: Vector2 = place["pos"] - Vector2(world_offset, 0)
			var r: float = place["r"]
			if pos.distance_to(p) <= r + 18 or Rect2(p.x - 105, p.y + r - 3, 210, 65).has_point(pos):
				modal = place["id"]
				return

func _draw_game_screen() -> void:
	draw_texture_rect(RIGHT_WORLD, Rect2(0, 0, 720, 1280), false)
	draw_rect(Rect2(0, 0, 720, 1280), Color(0.02, 0.035, 0.045, 0.89))
	draw_rect(Rect2(0, 0, 720, 105), Color("101a20"))
	draw_line(Vector2(0, 104), Vector2(720, 104), GOLD, 2)
	_text(SANS, "‹  BACK", Rect2(30, 39, 112, 27), 15, INK)
	var title := "YOUR DECK" if modal == "deck" else ("CAMPAIGN" if modal == "campaign" else ("ARTIFACTS" if modal == "inventory" else "BATTLE"))
	_text(SERIF_BOLD, title, Rect2(140, 31, 440, 40), 25, INK, HORIZONTAL_ALIGNMENT_CENTER)
	if modal == "deck":
		_draw_deck_screen()
	elif modal == "campaign":
		_draw_campaign_screen()
	elif modal == "inventory":
		_draw_inventory_screen()
	else:
		_draw_battle_screen()

func _draw_deck_screen() -> void:
	_text(SANS, "YOUR LINEUP", Rect2(40, 139, 250, 22), 12, GOLD)
	_text(SERIF, "One hero. Eight units.", Rect2(40, 165, 550, 38), 25, INK)
	_text(SANS, "Tap to remove or add. Order selected is battle order.", Rect2(40, 212, 640, 24), 14, MUTED)
	_draw_box(Rect2(40, 253, 640, 86), Color("192c32"), Color(GOLD, 0.6))
	_text(SERIF_BOLD, GAME_STATE.HERO["name"], Rect2(61, 268, 370, 27), 19, INK)
	_text(SANS, "HERO  ·  MELEE  ·  %d STRENGTH" % game.modified_card(GAME_STATE.HERO)["strength"], Rect2(61, 300, 450, 20), 12, GOLD)
	_text(SANS, "FIXED", Rect2(552, 283, 100, 24), 13, MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	_text(SANS, "UNITS  %d / 8" % game.selected.size(), Rect2(40, 368, 300, 23), 14, GOLD)
	_text(SANS, "Tap a unit to change your lineup", Rect2(330, 370, 350, 20), 12, MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	for i in range(GAME_STATE.UNITS.size()):
		var unit: Dictionary = GAME_STATE.UNITS[i]
		var rect := Rect2(40 + (i % 2) * 325, 409 + int(i / 2) * 120, 315, 106)
		var selected: bool = game.selected.has(unit["id"])
		_draw_box(rect, Color("1d3034") if selected else Color("111f25"), Color(GOLD, 0.75) if selected else Color("3d5154"))
		_text(SERIF_BOLD, unit["name"], Rect2(rect.position.x + 14, rect.position.y + 14, 280, 24), 15, INK)
		_text(SANS, "%s  ·  %d STR" % [unit["type"].to_upper(), game.modified_card(unit)["strength"]], Rect2(rect.position.x + 14, rect.position.y + 46, 190, 20), 12, MUTED)
		if unit.has("element"):
			_text(SANS, unit["element"].to_upper(), Rect2(rect.position.x + 14, rect.position.y + 72, 160, 18), 11, TEAL)
		elif unit.get("passive", "") == "regenerate":
			_text(SANS, "REGENERATE +1", Rect2(rect.position.x + 14, rect.position.y + 72, 160, 18), 11, TEAL)
		var badge := "#%d" % (game.selected.find(unit["id"]) + 1) if selected else "+ ADD"
		_text(SANS, badge, Rect2(rect.position.x + 202, rect.position.y + 70, 96, 20), 12, GOLD if selected else TEAL, HORIZONTAL_ALIGNMENT_RIGHT)
	var status := "READY FOR BATTLE" if game.deck_ready() else "SELECT EXACTLY EIGHT UNITS"
	_text(SANS, status, Rect2(40, 1042, 640, 24), 14, GOLD if game.deck_ready() else Color("e59c84"), HORIZONTAL_ALIGNMENT_CENTER)
	if notice != "":
		_text(SANS, notice, Rect2(40, 1082, 640, 25), 13, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_draw_button(Rect2(140, 1154, 440, 68), "VIEW CAMPAIGN", true)

func _draw_campaign_screen() -> void:
	_text(SANS, "CHAPTER I  /  THE ASHEN ROAD", Rect2(43, 146, 600, 22), 13, GOLD)
	_text(SERIF, "Beyond the ruins", Rect2(43, 178, 630, 40), 28, INK)
	_text(SANS, "Clear each battle to open the next stage.", Rect2(43, 235, 620, 24), 14, MUTED)
	for slot in range(STAGES_PER_PAGE):
		var i: int = campaign_page * STAGES_PER_PAGE + slot
		if i >= GAME_STATE.STAGES.size():
			break
		var stage: Dictionary = GAME_STATE.STAGES[i]
		var rect := Rect2(42, 315 + slot * 184, 636, 157)
		var unlocked: bool = i <= game.completed
		var done: bool = i < game.completed
		_draw_box(rect, Color("1a2b30") if unlocked else Color("111d22"), Color(GOLD, 0.65) if unlocked else Color("3b494a"))
		_text(SANS, "STAGE 0%d" % (i + 1), Rect2(62, rect.position.y + 19, 250, 19), 12, GOLD if unlocked else MUTED)
		_text(SERIF_BOLD, stage["name"], Rect2(62, rect.position.y + 48, 455, 32), 22, INK if unlocked else MUTED)
		_text(SANS, stage["subtitle"], Rect2(62, rect.position.y + 95, 380, 21), 13, MUTED)
		_text(SANS, "CLEARED" if done else ("PLAY  ›" if unlocked else "LOCKED"), Rect2(505, rect.position.y + 102, 146, 22), 13, GOLD if unlocked else MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	_draw_button(Rect2(42, 895, 180, 48), "PREVIOUS", campaign_page > 0)
	_text(SANS, "PAGE %d / %d" % [campaign_page + 1, ceili(float(GAME_STATE.STAGES.size()) / STAGES_PER_PAGE)], Rect2(235, 907, 250, 20), 12, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_draw_button(Rect2(498, 895, 180, 48), "NEXT", (campaign_page + 1) * STAGES_PER_PAGE < GAME_STATE.STAGES.size())
	_text(SANS, "DECK  %d / 8 UNITS" % game.selected.size(), Rect2(43, 955, 300, 24), 14, GOLD)
	if notice != "":
		_text(SANS, notice, Rect2(43, 995, 634, 25), 14, Color("e6ad94"), HORIZONTAL_ALIGNMENT_CENTER)
	_draw_button(Rect2(140, 1154, 440, 68), "EDIT YOUR DECK", false)

func _draw_battle_screen() -> void:
	var stage: Dictionary = GAME_STATE.STAGES[stage_index]
	_text(SANS, "CHAPTER I  /  STAGE 0%d" % (stage_index + 1), Rect2(40, 130, 400, 20), 12, GOLD)
	_text(SERIF, stage["name"], Rect2(40, 153, 500, 35), 24, INK)
	_text(SANS, "ENEMY", Rect2(40, 230, 300, 20), 13, GOLD)
	_text(SANS, "%d CARDS REMAIN" % battle.enemy_alive_total(), Rect2(380, 230, 300, 20), 12, MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	_draw_battle_card(battle.first_alive("enemy"), Rect2(205, 265, 310, 260), battle.enemy_alive_total() == 0)
	_text(SANS, "STRENGTH IS DAMAGE AND LIFE", Rect2(60, 555, 600, 22), 12, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	draw_line(Vector2(100, 592), Vector2(620, 592), Color(GOLD, 0.35), 1)
	if attack_flash > 0.0:
		var flash_alpha := minf(attack_flash * 1.2, 0.55)
		draw_line(Vector2(160, 592), Vector2(560, 592), Color(TEAL, flash_alpha), 4)
		draw_circle(Vector2(360, 592), 7 + (0.6 - attack_flash) * 20, Color(GOLD, flash_alpha))
	_text(SANS, "YOUR FRONT", Rect2(40, 620, 300, 20), 13, GOLD)
	_text(SANS, "%d CARDS REMAIN" % battle.player_alive_total(), Rect2(380, 620, 300, 20), 12, MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	_draw_battle_card(battle.first_alive("player"), Rect2(205, 655, 310, 260), battle.player_alive_total() == 0)
	var line_y := 946
	var shown_lines: Array = battle.log_lines.slice(maxi(0, battle.log_lines.size() - 3))
	for line in shown_lines:
		_text(SANS, line, Rect2(30, line_y, 660, 23), 12, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		line_y += 23
	if battle.result == "":
		_text(SANS, "MELEE RETALIATES  ·  RANGED DOES NOT", Rect2(50, 1031, 620, 20), 11, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		_draw_button(Rect2(140, 1101, 440, 75), "ATTACK", true)
		_text(SANS, "BACK RETREATS WITHOUT REWARDS", Rect2(40, 1214, 640, 20), 11, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	else:
		_text(SERIF_BOLD, "VICTORY" if battle.result == "victory" else "DEFEAT", Rect2(60, 1025, 600, 34), 25, GOLD if battle.result == "victory" else Color("df9d8b"), HORIZONTAL_ALIGNMENT_CENTER)
		if battle.result == "victory":
			_text(SANS, "REWARD NOT SAVED" if battle_reward_pending else "+%d COINS" % battle_reward, Rect2(40, 1068, 640, 20), 13, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		_draw_button(Rect2(140, 1101, 440, 75), "RETRY REWARD SAVE" if battle_reward_pending else "RETURN TO CAMPAIGN", true)

func _draw_battle_card(card: Dictionary, rect: Rect2, is_hero: bool) -> void:
	var glow := Color("65c9d8") if is_hero else Color("b59b69")
	var pulse := 0.07 + 0.025 * (sin(elapsed * 1.8) + 1.0)
	# Multiple soft, translucent outlines add depth without obscuring frame art.
	for i in range(5, 0, -1):
		draw_rect(rect.grow(float(i) * 3.0), Color(glow, pulse / float(i + 1)), false, 3.0)
	draw_rect(rect, Color("192c32"))
	draw_texture_rect(HERO_FRAME if is_hero else UNIT_FRAME, rect, false)
	_text(SANS, "HERO" if is_hero else "UNIT", Rect2(rect.position.x + 35, rect.position.y + 43, rect.size.x - 70, 20), 11, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SERIF_BOLD, card["name"], Rect2(rect.position.x + 30, rect.position.y + 80, rect.size.x - 60, 30), 18, INK, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, card["type"].to_upper() + ("  ·  " + str(card["element"]).to_upper() if card.has("element") else ""), Rect2(rect.position.x + 30, rect.position.y + 121, rect.size.x - 60, 20), 12, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SERIF_BOLD, str(card["strength"]), Rect2(rect.position.x + 30, rect.position.y + 154, rect.size.x - 60, 46), 33, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "STRENGTH", Rect2(rect.position.x + 30, rect.position.y + 201, rect.size.x - 60, 20), 11, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	var element := str(card.get("element", ""))
	if ICONS.has(element):
		draw_texture_rect(ICONS[element], Rect2(rect.position.x - 58, rect.position.y + 10, 48, 48), false)
		_text(SANS, "ELEMENT", Rect2(rect.position.x - 100, rect.position.y + 60, 110, 16), 9, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	if card.get("passive", "") == "regenerate":
		_text(SANS, "REGEN +1", Rect2(rect.position.x - 115, rect.position.y + 150, 105, 20), 10, TEAL, HORIZONTAL_ALIGNMENT_RIGHT)
	var effects: Dictionary = card.get("effects", {})
	var row := 0
	for effect in ["fire", "poison", "frost", "lightning"]:
		if effects.has(effect):
			var icon_pos := Vector2(rect.end.x + 12, rect.position.y + 8 + row * 58)
			draw_texture_rect(ICONS[effect], Rect2(icon_pos, Vector2(43, 43)), false)
			_text(SANS, "%d" % effects[effect], Rect2(icon_pos.x + 42, icon_pos.y + 13, 30, 20), 14, INK)
			row += 1

# --- Pass-6 interface kit: nine-slice plates, veil and ambient motes. ---
const TEX_PANEL := preload("res://assets/ui/kit/plate-9.png")
const TEX_GILT := preload("res://assets/ui/kit/gilt-9.png")
const TEX_INSET := preload("res://assets/ui/kit/inset-9.png")
const TEX_CHIP := preload("res://assets/ui/kit/chip-9.png")
const TEX_VIGNETTE := preload("res://assets/ui/kit/vignette.png")
const TEX_RULE := preload("res://assets/ui/kit/header-rule.png")
const TEX_FRAME_ORNATE := preload("res://assets/ui/kit/frame-ornate-9.png")
const TEX_WINDOW_TOP := preload("res://assets/ui/kit/window-top-bar.png")
const TEX_CLOSE_BUTTON := preload("res://assets/ui/kit/close-button.png")
const TEX_CARD_FACE := preload("res://assets/ui/kit/card-face.png")
const TEX_GLOW_GOLD := preload("res://assets/production/fx/fx-glow-gold.png")
const TEX_GLOW_VIOLET := preload("res://assets/production/fx/fx-glow-violet.png")
const TEX_GLOW_TEAL := preload("res://assets/production/fx/fx-glow-teal.png")
const TEX_MIST := preload("res://assets/production/fx/fx-mist-strip.png")

var _atmos_t := 0.0

func _nine_slice(tex: Texture2D, rect: Rect2, border: float, modulate: Color = Color.WHITE) -> void:
	if rect.size.x < 2.0 or rect.size.y < 2.0:
		return
	var sw := float(tex.get_width())
	var sh := float(tex.get_height())
	var bx := minf(border, rect.size.x * 0.5)
	var by := minf(border, rect.size.y * 0.5)
	var sx := minf(border, sw * 0.5)
	var sy := minf(border, sh * 0.5)
	draw_texture_rect_region(tex, Rect2(rect.position, Vector2(bx, by)), Rect2(0, 0, sx, sy), modulate)
	draw_texture_rect_region(tex, Rect2(rect.position + Vector2(rect.size.x - bx, 0.0), Vector2(bx, by)), Rect2(sw - sx, 0.0, sx, sy), modulate)
	draw_texture_rect_region(tex, Rect2(rect.position + Vector2(0.0, rect.size.y - by), Vector2(bx, by)), Rect2(0.0, sh - sy, sx, sy), modulate)
	draw_texture_rect_region(tex, Rect2(rect.position + Vector2(rect.size.x - bx, rect.size.y - by), Vector2(bx, by)), Rect2(sw - sx, sh - sy, sx, sy), modulate)
	draw_texture_rect_region(tex, Rect2(rect.position + Vector2(bx, 0.0), Vector2(rect.size.x - 2.0 * bx, by)), Rect2(sx, 0.0, sw - 2.0 * sx, sy), modulate)
	draw_texture_rect_region(tex, Rect2(rect.position + Vector2(bx, rect.size.y - by), Vector2(rect.size.x - 2.0 * bx, by)), Rect2(sx, sh - sy, sw - 2.0 * sx, sy), modulate)
	draw_texture_rect_region(tex, Rect2(rect.position + Vector2(0.0, by), Vector2(bx, rect.size.y - 2.0 * by)), Rect2(0.0, sy, sx, sh - 2.0 * sy), modulate)
	draw_texture_rect_region(tex, Rect2(rect.position + Vector2(rect.size.x - bx, by), Vector2(bx, rect.size.y - 2.0 * by)), Rect2(sw - sx, sy, sx, sh - 2.0 * sy), modulate)
	draw_texture_rect_region(tex, Rect2(rect.position + Vector2(bx, by), Vector2(rect.size.x - 2.0 * bx, rect.size.y - 2.0 * by)), Rect2(sx, sy, sw - 2.0 * sx, sh - 2.0 * sy), modulate)

func _plate(rect: Rect2, gilt: bool = false) -> void:
	_nine_slice(TEX_GILT if gilt else TEX_PANEL, rect, 18.0)

func _screen_veil() -> void:
	# Vignette plus drifting dust motes: one pass under the navigation.
	if TEX_VIGNETTE != null:
		draw_texture_rect(TEX_VIGNETTE, Rect2(0, 0, 1920, 1080), false, Color(1, 1, 1, 0.9))
	_draw_atmosphere()

func _draw_atmosphere() -> void:
	if game == null or game.reduced_motion:
		return
	for i in range(16):
		var seedf := float(i) * 47.0
		var drift := 10.0 + float(i % 5) * 6.0
		var x := fmod(seedf * 173.0 + _atmos_t * drift, 2000.0) - 40.0
		var y := fmod(seedf * 89.0 - _atmos_t * (4.0 + float(i % 4) * 3.0) + 1100.0, 1140.0) - 30.0
		var twinkle := 0.5 + 0.5 * sin(_atmos_t * 1.6 + seedf)
		var alpha := 0.05 + 0.09 * twinkle
		var radius := 2.0 + float(i % 3) * 1.5
		draw_circle(Vector2(x, y), radius, Color(1.0, 0.83, 0.55, alpha))
	# Rising embers: warm sparks lifting off the lower edge, fading toward the top.
	for i in range(10):
		var eseed := float(i) * 91.0
		var ex := 140.0 + fmod(eseed * 137.0 + sin(_atmos_t * 0.8 + eseed) * 46.0, 1660.0)
		var ey := 1055.0 - fmod(_atmos_t * (24.0 + float(i % 4) * 8.0) + eseed * 53.0, 1100.0)
		var fade := clampf(ey / 420.0, 0.0, 1.0)
		var eflicker := 0.45 + 0.55 * (0.5 + 0.5 * sin(_atmos_t * 6.0 + eseed * 3.0))
		draw_circle(Vector2(ex, ey), 2.0 + float(i % 3), Color(1.0, 0.56, 0.22, 0.5 * fade * eflicker))

func _draw_box(rect: Rect2, fill: Color, border: Color) -> void:
	# Large surfaces become textured plates; bars and chips stay flat.
	if rect.size.x >= 96.0 and rect.size.y >= 44.0 and TEX_PANEL != null:
		_nine_slice(TEX_PANEL, rect, 18.0)
	else:
		draw_rect(rect, fill, true)
	draw_rect(rect, border, false, 1)

func _draw_button(rect: Rect2, label: String, primary: bool) -> void:
	_draw_box(rect, Color("544934") if primary else Color("26363a"), Color(GOLD, 0.85))
	_text(SERIF_BOLD, label, Rect2(rect.position.x, rect.position.y + (rect.size.y - 22) / 2, rect.size.x, 26), 15, INK, HORIZONTAL_ALIGNMENT_CENTER)

func _game_click(pos: Vector2) -> void:
	if Rect2(0, 0, 135, 105).has_point(pos):
		if modal == "battle" and battle_reward_pending:
			notice = "Reward not saved. Retry before leaving."
			return
		modal = "campaign" if modal == "battle" else ""
		notice = ""
		return
	if modal == "deck":
		for i in range(GAME_STATE.UNITS.size()):
			var rect := Rect2(40 + (i % 2) * 325, 409 + int(i / 2) * 120, 315, 106)
			if rect.has_point(pos):
				if not game.toggle_unit(GAME_STATE.UNITS[i]["id"]):
					notice = "Remove a unit before adding another." if game.last_save_ok else "Could not save; lineup unchanged."
				else:
					notice = "Lineup saved." if game.last_save_ok else "Could not save lineup on this device."
				return
		if Rect2(140, 1154, 440, 68).has_point(pos):
			modal = "campaign"
			notice = ""
	elif modal == "campaign":
		if Rect2(140, 1154, 440, 68).has_point(pos):
			modal = "deck"
			notice = ""
			return
		if Rect2(42, 895, 180, 48).has_point(pos):
			campaign_page = maxi(0, campaign_page - 1)
			return
		if Rect2(498, 895, 180, 48).has_point(pos):
			campaign_page = mini(ceili(float(GAME_STATE.STAGES.size()) / STAGES_PER_PAGE) - 1, campaign_page + 1)
			return
		for slot in range(STAGES_PER_PAGE):
			var i: int = campaign_page * STAGES_PER_PAGE + slot
			if i >= GAME_STATE.STAGES.size():
				break
			if Rect2(42, 315 + slot * 184, 636, 157).has_point(pos):
				if i > game.completed:
					notice = "Clear the previous stage first."
				elif not game.deck_ready():
					notice = "Select eight units in your deck first."
				elif battle.start(game, i):
					stage_index = i
					_reset_battle_reward()
					modal = "battle"
					notice = ""
				return
	elif modal == "inventory":
		_inventory_click(pos)
	elif modal == "battle" and Rect2(140, 1101, 440, 75).has_point(pos):
		if battle.result == "":
			# Portrait fallback: auto-pick the first card of each side.
			var p_slots: Array = battle.alive_player_slots()
			var e_slots: Array = battle.alive_enemy_slots()
			if p_slots.is_empty() or e_slots.is_empty():
				return
			battle.select_player(int(p_slots[0]))
			battle.attack_target(int(e_slots[0]))
			attack_flash = 0.6
			if battle.result == "victory":
				_claim_battle_reward()
		elif battle_reward_pending:
			_claim_battle_reward()
		else:
			modal = "campaign"
			notice = "+%d coins earned." % battle_reward if battle.result == "victory" else "Your deck can try again."
			if not game.last_save_ok:
				notice = "Could not save progress on this device."

# One reward attempt per resolved battle; failed saves can be retried safely.
func _reset_battle_reward() -> void:
	battle_reward = 0
	battle_reward_claimed = false
	battle_reward_pending = false
	battle_reward_gems = 0
	battle_dungeon_artifact = ""

func _claim_battle_reward() -> bool:
	if battle.result != "victory":
		return false
	if battle_reward_claimed:
		return true
	if battle_dungeon_id != "":
		_claim_dungeon_reward()
	elif battle_arena_tier >= 0:
		_claim_arena_reward()
	else:
		_claim_campaign_reward()
	return battle_reward_claimed

func _claim_dungeon_reward() -> void:
	var receipt: Dictionary = game.claim_dungeon_victory(battle_dungeon_id, battle_dungeon_floor)
	if not bool(receipt.get("ok", false)):
		battle_reward_pending = true
		notice = str(receipt.get("error", "Dungeon reward could not be saved."))
		return
	battle_reward = int(receipt.get("coins", 0))
	battle_reward_gems = int(receipt.get("gems", 0))
	battle_dungeon_artifact = str(receipt.get("artifact", ""))
	battle_reward_claimed = true
	battle_reward_pending = false
	notice = ""

func _claim_arena_reward() -> void:
	# Exhibition purses pay in coins only; stage progress and stars stay untouched.
	var purse: int = int(GAME_STATE.ARENA_BOUTS[battle_arena_tier]["purse"])
	if not game.award_coins(purse):
		battle_reward_pending = true
		notice = "Reward not saved. Retry or restore your save."
		return
	battle_reward = purse
	battle_reward_claimed = true
	battle_reward_pending = false
	notice = ""

func _claim_campaign_reward() -> void:
	var survivors: int = battle.player_alive_total()
	var reward: int = game.mark_stage_won(stage_index, survivors)
	if not game.last_save_ok:
		battle_reward_pending = true
		notice = "Reward not saved. Retry or restore your save."
		return
	battle_reward = reward
	battle_reward_claimed = true
	battle_reward_pending = false
	notice = ""

func _inventory_cards() -> Array:
	var cards: Array = [GAME_STATE.HERO]
	for unit in game.all_units():
		if game.owned.has(unit["id"]):
			cards.append(unit)
	return cards

func _draw_inventory_screen() -> void:
	var cards := _inventory_cards()
	var card: Dictionary = cards[inventory_card_index]
	var card_id: String = card["id"]
	_text(SANS, "ARTIFACT COLLECTION", Rect2(40, 132, 400, 22), 12, GOLD)
	_text(SERIF, "Equip your cards", Rect2(40, 162, 550, 38), 26, INK)
	_text(SANS, "Three starter artifacts  ·  up to six per card", Rect2(40, 208, 630, 24), 13, MUTED)
	_draw_box(Rect2(40, 250, 640, 96), Color("1b2e32"), Color(GOLD, 0.65))
	_text(SANS, "‹", Rect2(48, 271, 60, 40), 29, INK, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "›", Rect2(612, 271, 60, 40), 29, INK, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SERIF_BOLD, card["name"], Rect2(115, 260, 490, 30), 19, INK, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "%d STRENGTH  ·  %d / 6 ARTIFACTS" % [game.modified_card(card)["strength"], game.equipped_count(card_id)], Rect2(115, 303, 490, 20), 12, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_text(SANS, "SELECT A CARD WITH THE ARROWS", Rect2(40, 361, 640, 20), 11, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(GAME_STATE.ARTIFACTS.size()):
		var item: Dictionary = GAME_STATE.ARTIFACTS[i]
		var id: String = item["id"]
		var level := int(game.upgrades.get(id, 0))
		var owner: String = game.equipment.get(id, "")
		var is_equipped := owner == card_id
		var y := 405.0 + i * 192.0
		_draw_box(Rect2(40, y, 640, 167), Color("192a2f"), Color(GOLD, 0.6) if is_equipped else Color("435456"))
		_text(SERIF_BOLD, "%s  +%d" % [item["name"], level], Rect2(60, y + 16, 395, 28), 19, INK)
		var bonus := "+%d Strength" % (int(item["flat"]) + level) if int(item["flat"]) > 0 else "+%d%% base Strength" % (int(item["percent"]) + 5 * level)
		_text(SANS, bonus, Rect2(60, y + 51, 300, 20), 13, TEAL)
		var owner_label := "Unequipped" if owner == "" else "Equipped: " + str(game.card_by_id(owner).get("name", "Unknown"))
		_text(SANS, owner_label, Rect2(60, y + 78, 570, 20), 12, MUTED)
		_draw_button(Rect2(60, y + 108, 270, 43), "UNEQUIP" if is_equipped else "EQUIP", false)
		var cost: int = game.upgrade_cost(id)
		_draw_button(Rect2(345, y + 108, 310, 43), "MAX LEVEL" if cost < 0 else "UPGRADE  ·  %d COINS" % cost, false)
	_text(SANS, "%d COINS" % game.coins, Rect2(40, 1010, 640, 24), 15, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	if notice != "":
		_text(SANS, notice, Rect2(40, 1055, 640, 24), 13, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_draw_button(Rect2(140, 1154, 440, 68), "RETURN TO WORLD", false)

func _inventory_click(pos: Vector2) -> void:
	var cards := _inventory_cards()
	if Rect2(40, 250, 70, 96).has_point(pos):
		inventory_card_index = posmod(inventory_card_index - 1, cards.size())
		notice = ""
		return
	if Rect2(610, 250, 70, 96).has_point(pos):
		inventory_card_index = posmod(inventory_card_index + 1, cards.size())
		notice = ""
		return
	for i in range(GAME_STATE.ARTIFACTS.size()):
		var y := 405.0 + i * 192.0
		var id: String = GAME_STATE.ARTIFACTS[i]["id"]
		if Rect2(60, y + 108, 270, 43).has_point(pos):
			if game.toggle_artifact(id, cards[inventory_card_index]["id"]):
				notice = "Equipment saved." if game.last_save_ok else "Could not save on this device."
			else:
				notice = "This card has no free artifact slots." if game.last_save_ok else "Could not save; equipment unchanged."
			return
		if Rect2(345, y + 108, 310, 43).has_point(pos):
			if game.upgrade_artifact(id):
				notice = "Artifact upgraded." if game.last_save_ok else "Could not save on this device."
			elif not game.last_save_ok:
				notice = "Could not save; upgrade unchanged."
			elif game.upgrade_cost(id) < 0:
				notice = "This artifact is at maximum level."
			else:
				notice = "Not enough coins. Win campaign stages to earn more."
			return
	if Rect2(140, 1154, 440, 68).has_point(pos):
		modal = ""
		notice = ""
