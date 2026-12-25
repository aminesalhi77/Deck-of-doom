extends SceneTree

var failures := 0

const SAVE = "user://deck_of_doom_arena_flow_test.json"
const GAME = preload("res://scripts/game_state.gd")

class FailingSave extends "res://scripts/game_state.gd":
	var fail_replace := true
	func _replace_save_file(from_path: String, to_path: String) -> Error:
		if fail_replace:
			return ERR_CANT_CREATE
		return super._replace_save_file(from_path, to_path)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	_cleanup()
	# --- award_coins transactional semantics ---
	var state = GAME.new()
	state.save_path = SAVE
	_check(state.award_coins(30) and state.coins == 30, "award_coins commits a positive purse")
	_check(not state.award_coins(0) and state.coins == 30, "award_coins rejects a zero amount")
	_check(not state.award_coins(-5) and state.coins == 30, "award_coins rejects a negative amount")
	var failing = FailingSave.new()
	failing.save_path = SAVE
	failing.coins = 50
	_check(not failing.award_coins(40) and failing.coins == 50, "a failed save rolls the award back")
	var reloaded = GAME.new()
	reloaded.save_path = SAVE
	reloaded.load_save()
	_check(reloaded.coins == 30, "the committed award persists")
	_check(state.award_coins(500) and state.coins == 530, "further awards stack on the balance")

	# --- start_arena construction ---
	var desktop = load("res://scenes/desktop.tscn").instantiate()
	root.add_child(desktop)
	await process_frame
	desktop.game = state
	desktop.fx.game = state
	desktop.transitions_enabled = false
	# The desktop scene may start its first-run intro before this test fixture is
	# assigned; route tests begin after clearing that independent shell overlay.
	desktop.opening_intro_active = false
	desktop.opening_intro_closing = false
	_check(desktop.battle.start_arena(state, 0), "tier-0 bout starts")
	_check(desktop.battle.player_roster.size() == 9 and desktop.battle.enemy_roster.size() == 9, "nine cards a side: six field plus three reserve")
	_check(int(desktop.battle.enemy_roster[1]["strength"]) == 6 and int(desktop.battle.enemy_roster[8]["strength"]) == 5, "tier-0 uses the base strength line")
	_check(desktop.battle.enemy_hero["name"] == "Scrapyard Lead" and int(desktop.battle.enemy_hero["strength"]) == 12, "tier-0 circuit hero")
	_check(desktop.battle.start_arena(state, 2), "tier-2 bout starts")
	_check(int(desktop.battle.enemy_roster[1]["strength"]) == 10 and int(desktop.battle.enemy_roster[8]["strength"]) == 9, "tier-2 adds +2 strength")
	_check(str(desktop.battle.enemy_roster[3].get("element", "")) == "fire", "tier-2 brings fire on the third fighter")
	_check(str(desktop.battle.enemy_roster[6].get("element", "")) == "frost", "tier-2 brings frost on the sixth fighter")
	_check(desktop.battle.enemy_hero["name"] == "The Uncrowned" and int(desktop.battle.enemy_hero["strength"]) == 20, "tier-2 circuit hero")
	_check(not desktop.battle.start_arena(state, 3), "an unknown tier is refused")

	# --- desktop arena flow: enter, win, claim, continue ---
	var coins0: int = state.coins
	desktop.modal = "arena"
	var first_bout_button: Vector2 = _arena_enter_center(desktop, 0)
	_check(desktop._is_interactive(first_bout_button), "first Arena entry hitbox matches its visible button")
	desktop._desktop_click(first_bout_button)
	_check(desktop.modal == "battle", "ENTER opens the bout")
	_check(desktop.battle_arena_tier == 0, "the entered tier is recorded")
	_check(desktop.stage_index == -1, "an arena battle is not a stage")
	_check(desktop.battle_reward == 0 and not desktop.battle_reward_pending, "no reward exists before resolution")
	# The pending-retry click path is how a resolved victory reaches the results.
	desktop.battle.result = "victory"
	desktop.battle_reward_pending = true
	desktop._desktop_battle_click(Vector2(980, 732))
	_check(desktop.results_open and desktop.results_victory, "an arena victory opens the results procession")
	_check(state.coins == coins0 + 30, "the purse is paid on victory")
	_check(state.completed == 0, "an arena bout never advances stages")
	_check(state.stars.is_empty(), "an arena bout writes no stars")
	var results_t0: float = desktop.results_t
	desktop._process(0.3)
	_check(desktop.results_t > results_t0, "the results timer advances")
	desktop._desktop_click(Vector2(960, 828))
	_check(desktop.modal == "arena" and not desktop.results_open, "Continue returns to the arena")

	# --- defeat pays nothing and returns to the arena ---
	var coins1: int = state.coins
	desktop._desktop_click(_arena_enter_center(desktop, 1))
	_check(desktop.battle_arena_tier == 1, "the tier-1 bout is entered")
	desktop.battle.result = "defeat"
	_check(not desktop._claim_battle_reward() and state.coins == coins1, "a lost bout never claims a purse")
	desktop._open_results(false)
	_check(desktop.results_open and not desktop.results_victory, "defeat opens the defeat panel")
	_check(state.coins == coins1, "a lost bout pays nothing")
	desktop._desktop_click(Vector2(960, 828))
	_check(desktop.modal == "arena", "defeat Continue returns to the arena")

	# --- a campaign battle clears the arena flag ---
	desktop.modal = "campaign"
	desktop._campaign_open_biome(0)
	desktop._desktop_click(desktop.CAMPAIGN_ENTER_RECT.get_center() + desktop.PAGE_CENTER_OFFSET)
	_check(desktop.modal == "battle" and desktop.battle_arena_tier == -1, "a campaign battle clears the arena flag")

	# --- market showcase and purchase celebration ---
	desktop.modal = "campaign"
	desktop._desktop_click(desktop._nav_rect(3).get_center())
	_check(desktop.modal == "shop", "nav opens the market")
	_check(desktop.shop_showcases.size() == 3, "three relic showcases are built")
	var coins2: int = state.coins
	var first_market_offer: Dictionary = desktop._shop_page_items()[0]
	var first_market_price: int = int(first_market_offer.get("price", 0))
	var first_market_row: Vector2 = desktop._market_slot_rect(0).get_center() + desktop.PAGE_CENTER_OFFSET
	var first_market_detail_buy: Vector2 = desktop._market_detail_buy_rect().get_center() + desktop.PAGE_CENTER_OFFSET
	_check(desktop._is_interactive(first_market_detail_buy), "Market detail CTA matches its visible purchase action")
	desktop._desktop_click(first_market_row)
	_check(desktop.shop_selected_relic_id == str(first_market_offer.get("id", "")),
			"selecting a Market row updates the relic detail panel")
	desktop._desktop_click(first_market_detail_buy)
	_check("acquired" in desktop.notice, "market confirms the purchase")
	_check(desktop.shop_fx_index == 0 and desktop.shop_fx_t == 0.0, "purchase starts the celebration FX")
	_check(state.coins == coins2 - first_market_price and first_market_price > 0,
			"the purchase spends the exact live listed price")
	desktop._process(1.0)
	_check(desktop.shop_fx_index == -1, "the celebration FX retires")
	_cleanup()
	if failures == 0:
		print("Arena flow smoke tests passed")
	quit(1 if failures > 0 else 0)

func _arena_enter_center(desktop, tier: int) -> Vector2:
	var bout_rect: Rect2 = desktop._arena_bout_rects()[tier]
	return Rect2(1600, bout_rect.position.y + 53, 230, 50).get_center() + desktop.PAGE_CENTER_OFFSET


func _cleanup() -> void:
	for path in [SAVE, SAVE + ".tmp"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("Arena flow smoke test failed: " + message)
		failures += 1
