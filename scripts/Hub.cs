// UNVERIFIED PORT of scripts/hub.gd
// Source: lines 1-1231 of 1231
// Chunk: H1
// Gaps in this chunk: preload resources mapped to GD.Load; script preloads mapped to C# type aliases; dynamic Variant conversions are inferred and unvalidated.
using Godot;
using System;
using System.Collections.Generic;
using System.Linq;
using BATTLE = Battle;
using FX_DIRECTOR = FxDirector;
using GAME_STATE = GameState;
using GdArray = Godot.Collections.Array;
using GdDictionary = Godot.Collections.Dictionary;

public partial class Hub : Control
{
	// Hub, deck, campaign and battle interface. Game rules live in separate models.
	// All positions are in the project's 720 x 1280 design space.

	protected static readonly Font SERIF = GD.Load<Font>("res://assets/fonts/DejaVuSerif.ttf");
	protected static readonly Font SERIF_BOLD = GD.Load<Font>("res://assets/fonts/DejaVuSerif-Bold.ttf");
	protected static readonly Font SANS = GD.Load<Font>("res://assets/fonts/DejaVuSans.ttf");
	protected static readonly Texture2D LEFT_WORLD = GD.Load<Texture2D>("res://assets/backgrounds/main-left.png");
	protected static readonly Texture2D RIGHT_WORLD = GD.Load<Texture2D>("res://assets/backgrounds/main-right.png");
	protected static readonly Texture2D CIRCLE = GD.Load<Texture2D>("res://assets/ui/buttons/circle.png");
	protected static readonly Texture2D WORLD_CLOUDS = GD.Load<Texture2D>("res://assets/production/world/clouds-alpha.png");
	protected static readonly Texture2D WORLD_RAYS = GD.Load<Texture2D>("res://assets/production/world/light-rays-alpha.png");
	protected static readonly Texture2D WORLD_LIGHT = GD.Load<Texture2D>("res://assets/production/world/light-glow-alpha.png");
	protected static readonly Texture2D WORLD_WIND = GD.Load<Texture2D>("res://assets/production/intro/ash-wind.png");
	protected static readonly Texture2D HERO_FRAME = GD.Load<Texture2D>("res://assets/cards/frames/hero-rare.png");
	protected static readonly Texture2D UNIT_FRAME = GD.Load<Texture2D>("res://assets/cards/frames/unit-common.png");
	protected static readonly Texture2D HUB_HERO_ART = GD.Load<Texture2D>("res://assets/production/deck/hero-portrait.png");
	protected static readonly Dictionary<string, Texture2D> HUB_CARD_FRAMES = new()
	{
		["hero-common"] = GD.Load<Texture2D>("res://assets/cards/frames/hero-common.png"),
		["hero-uncommon"] = GD.Load<Texture2D>("res://assets/cards/frames/hero-uncommon.png"),
		["hero-rare"] = GD.Load<Texture2D>("res://assets/cards/frames/hero-rare.png"),
		["hero-epic"] = GD.Load<Texture2D>("res://assets/cards/frames/hero-epic.png"),
		["hero-legendary"] = GD.Load<Texture2D>("res://assets/cards/frames/hero-legendary.png"),
		["unit-common"] = GD.Load<Texture2D>("res://assets/cards/frames/unit-common.png"),
		["unit-uncommon"] = GD.Load<Texture2D>("res://assets/cards/frames/unit-uncommon.png"),
		["unit-rare"] = GD.Load<Texture2D>("res://assets/cards/frames/unit-rare.png"),
		["unit-epic"] = GD.Load<Texture2D>("res://assets/cards/frames/unit-epic.png"),
		["unit-legendary"] = GD.Load<Texture2D>("res://assets/cards/frames/unit-legendary.png"),
	};
	protected static readonly Texture2D HUB_ENEMY_PORTRAIT = GD.Load<Texture2D>("res://assets/cards/portraits/hollow.png");
	protected static readonly Dictionary<string, Color> HUB_RARITY_COLORS = new()
	{
		["common"] = new Color("a9b9c5"),
		["uncommon"] = new Color("78ce9b"),
		["rare"] = new Color("66c9e8"),
		["epic"] = new Color("c28fea"),
		["legendary"] = new Color("f2c775"),
	};
	protected static readonly Dictionary<string, Color> HUB_ELEMENT_TINTS = new()
	{
		["fire"] = new Color("ef9b64"),
		["frost"] = new Color("87dce5"),
		["poison"] = new Color("8fd376"),
		["lightning"] = new Color("d5c7ff"),
	};
	protected static readonly Rect2 HUB_BATTLE_ENEMY_RECT = new(205, 265, 310, 260);
	protected static readonly Rect2 HUB_BATTLE_PLAYER_RECT = new(205, 655, 310, 260);
	protected static readonly Dictionary<string, string> HUB_PORTRAIT_PATHS = new()
	{
		["wayfarer"] = "res://assets/cards/portraits/wayfarer.png",
		["warden"] = "res://assets/cards/portraits/warden.png",
		["scout"] = "res://assets/cards/portraits/scout.png",
		["guard"] = "res://assets/cards/portraits/guard.png",
		["archer"] = "res://assets/cards/portraits/archer.png",
		["lancer"] = "res://assets/cards/portraits/lancer.png",
		["slinger"] = "res://assets/cards/portraits/slinger.png",
		["veteran"] = "res://assets/cards/portraits/veteran.png",
		["bowyer"] = "res://assets/cards/portraits/bowyer.png",
		["hunter"] = "res://assets/production/units/hunter.png",
	};
	// Normalized largest clear rectangles in the transparent portrait wells,
	// inset by one source pixel so the artwork always tucks beneath the metal.
	protected static readonly Dictionary<string, Rect2> CARD_FRAME_APERTURES = new()
	{
		["unit-common"] = new Rect2(0.2063f, 0.2045f, 0.5906f, 0.6295f),
		["unit-uncommon"] = new Rect2(0.1750f, 0.1545f, 0.6500f, 0.7045f),
		["unit-rare"] = new Rect2(0.1844f, 0.1955f, 0.6312f, 0.6341f),
		["unit-epic"] = new Rect2(0.1813f, 0.1977f, 0.6375f, 0.6364f),
		["unit-legendary"] = new Rect2(0.1563f, 0.1773f, 0.6875f, 0.7023f),
		["hero-common"] = new Rect2(0.1806f, 0.1813f, 0.6389f, 0.6688f),
		["hero-uncommon"] = new Rect2(0.2083f, 0.2521f, 0.5861f, 0.5833f),
		["hero-rare"] = new Rect2(0.1972f, 0.2417f, 0.6056f, 0.5979f),
		["hero-epic"] = new Rect2(0.2111f, 0.2333f, 0.5806f, 0.5729f),
		["hero-legendary"] = new Rect2(0.2139f, 0.2250f, 0.5722f, 0.5979f),
	};
	protected static readonly Dictionary<string, Texture2D> ICONS = new()
	{
		["campaign"] = GD.Load<Texture2D>("res://assets/ui/icons/campaign.png"),
		["dungeon"] = GD.Load<Texture2D>("res://assets/ui/icons/dungeon.png"),
		["arena"] = GD.Load<Texture2D>("res://assets/ui/icons/arena.png"),
		["treasure"] = GD.Load<Texture2D>("res://assets/ui/icons/treasure.png"),
		["quests"] = GD.Load<Texture2D>("res://assets/ui/icons/quests.png"),
		["town"] = GD.Load<Texture2D>("res://assets/ui/icons/town.png"),
		["guild"] = GD.Load<Texture2D>("res://assets/ui/icons/guild.png"),
		["forge"] = GD.Load<Texture2D>("res://assets/ui/icons/forge.png"),
		["alchemist"] = GD.Load<Texture2D>("res://assets/ui/icons/alchemist.png"),
		["summon"] = GD.Load<Texture2D>("res://assets/ui/icons/summon.png"),
		["sparring"] = GD.Load<Texture2D>("res://assets/ui/icons/forge.png"),
		["market"] = GD.Load<Texture2D>("res://assets/ui/icons/market.png"),
		["shop"] = GD.Load<Texture2D>("res://assets/ui/icons/shop.png"),
		["deck"] = GD.Load<Texture2D>("res://assets/ui/icons/deck.png"),
		["inventory"] = GD.Load<Texture2D>("res://assets/ui/icons/inventory.png"),
		["gold"] = GD.Load<Texture2D>("res://assets/ui/icons/gold.png"),
		["upgrade"] = GD.Load<Texture2D>("res://assets/ui/icons/upgrade.png"),
		["melee"] = GD.Load<Texture2D>("res://assets/ui/icons/melee.png"),
		["ranged"] = GD.Load<Texture2D>("res://assets/ui/icons/ranged.png"),
		["gems"] = GD.Load<Texture2D>("res://assets/ui/icons/gems.png"),
		["energy"] = GD.Load<Texture2D>("res://assets/ui/icons/energy.png"),
		["profile"] = GD.Load<Texture2D>("res://assets/ui/icons/profile.png"),
		["fire"] = GD.Load<Texture2D>("res://assets/ui/icons/element-fire.png"),
		["frost"] = GD.Load<Texture2D>("res://assets/ui/icons/element-frost.png"),
		["poison"] = GD.Load<Texture2D>("res://assets/ui/icons/element-poison.png"),
		["lightning"] = GD.Load<Texture2D>("res://assets/ui/icons/element-lightning.png"),
	};
	protected static readonly List<GdDictionary> NAV = new()
	{
		new GdDictionary { { "id", "shop" }, { "label", "SHOP" } },
		new GdDictionary { { "id", "deck" }, { "label", "DECK" } },
		new GdDictionary { { "id", "campaign" }, { "label", "CAMPAIGN" } },
		new GdDictionary { { "id", "quests" }, { "label", "QUESTS" } },
		new GdDictionary { { "id", "inventory" }, { "label", "ITEMS" } },
	};
	protected static readonly List<GdDictionary> PLACES = new()
	{
		new GdDictionary { { "id", "treasure" }, { "label", "TREASURE TOWER" }, { "sub", "A perilous ascent" }, { "pos", new Vector2(175, 315) }, { "r", 66.0f } },
		new GdDictionary { { "id", "dungeon" }, { "label", "DUNGEONS" }, { "sub", "Enter the depths" }, { "pos", new Vector2(535, 345) }, { "r", 66.0f } },
		new GdDictionary { { "id", "campaign" }, { "label", "CAMPAIGN" }, { "sub", "Begin your journey" }, { "pos", new Vector2(355, 584) }, { "r", 90.0f } },
		new GdDictionary { { "id", "arena" }, { "label", "ARENA" }, { "sub", "Prove your strength" }, { "pos", new Vector2(178, 826) }, { "r", 66.0f } },
		new GdDictionary { { "id", "quests" }, { "label", "QUESTS" }, { "sub", "Seek your purpose" }, { "pos", new Vector2(535, 846) }, { "r", 66.0f } },
		new GdDictionary { { "id", "town" }, { "label", "TOWN HALL" }, { "sub", "A place to rebuild" }, { "pos", new Vector2(893, 315) }, { "r", 66.0f } },
		new GdDictionary { { "id", "guild" }, { "label", "GUILD" }, { "sub", "Stand together" }, { "pos", new Vector2(1255, 350) }, { "r", 66.0f } },
		new GdDictionary { { "id", "forge" }, { "label", "FORGE" }, { "sub", "Temper your gear" }, { "pos", new Vector2(880, 590) }, { "r", 66.0f } },
		new GdDictionary { { "id", "alchemist" }, { "label", "ALCHEMIST" }, { "sub", "Brew and refine" }, { "pos", new Vector2(1255, 615) }, { "r", 66.0f } },
		new GdDictionary { { "id", "summon" }, { "label", "SUMMON" }, { "sub", "Call the forgotten" }, { "pos", new Vector2(890, 860) }, { "r", 66.0f } },
		new GdDictionary { { "id", "market" }, { "label", "MARKET" }, { "sub", "Browse the wares" }, { "pos", new Vector2(1250, 875) }, { "r", 66.0f } },
	};
	protected static readonly Dictionary<string, string[]> DESCRIPTIONS = new()
	{
		["shop"] = new[] { "Supplies for the road ahead.", "The shop and its economy are not implemented yet." },
		["quests"] = new[] { "Every journey begins with a task.", "Quests and rewards are not implemented yet." },
		["treasure"] = new[] { "Climb higher into the unknown.", "Treasure Tower is not implemented yet." },
		["dungeon"] = new[] { "Four elemental wings. Three rooms each. A relic waits beyond the final seal.", "Clear rooms to unlock the next descent; replay cleared rooms for coins." },
		["arena"] = new[] { "Test your deck against rivals.", "Arena battles are not implemented yet." },
		["town"] = new[] { "A sanctuary among the ruins.", "Town Hall is not implemented yet." },
		["guild"] = new[] { "No one faces the darkness alone.", "Guilds are not implemented yet." },
		["forge"] = new[] { "Shape iron into something greater.", "Crafting and upgrades are not implemented yet." },
		["alchemist"] = new[] { "Even the smallest vial holds promise.", "Alchemy is not implemented yet." },
		["summon"] = new[] { "Call forgotten champions to your side.", "Summoning is not implemented yet." },
		["market"] = new[] { "A gathering of curious wares.", "The market is not implemented yet." },
	};
	protected static readonly Color INK = new("e9dfcb");
	protected static readonly Color MUTED = new("abb7b8");
	protected static readonly Color GOLD = new("d9b978");
	protected static readonly Color TEAL = new("78c6c6");

	protected float world_offset = 0.0f;
	protected float target_offset = 0.0f;
	protected bool dragging = false;
	protected bool dragged = false;
	protected Vector2 press_pos = Vector2.Zero;
	protected Vector2 last_pos = Vector2.Zero;
	protected int active_touch = -1;
	protected string modal = "";
	protected double elapsed = 0.0;
	protected double attack_flash = 0.0;
	protected GAME_STATE game = new();
	protected BATTLE battle = new();
	protected int stage_index = 0;
	protected int campaign_page = 0;
	protected const int STAGES_PER_PAGE = 3;
	protected int inventory_card_index = 0;
	protected int battle_reward = 0;
	protected bool battle_reward_claimed = false;
	protected bool battle_reward_pending = false;
	protected int battle_reward_gems = 0;
	// >= 0 while an Ashen Circuit exhibition bout is the active battle (-1 = campaign/dungeon).
	protected int battle_arena_tier = -1;
	// Dungeon battle context is kept beside the shared reward transaction state.
	protected string battle_dungeon_id = "";
	protected int battle_dungeon_floor = -1;
	protected string battle_dungeon_artifact = "";
	protected string notice = "";
	protected GodotObject native_atmosphere;
	protected FX_DIRECTOR hub_fx = null;
	protected int _hub_fx_max_seq = 0;
	protected GdDictionary _hub_portrait_cache = new();

	protected static string str(object value) => value is Variant variant ? variant.ToString() : value?.ToString() ?? "";
	protected static Color WithAlpha(Color color, float alpha) => new(color.R, color.G, color.B, alpha);
	protected static GdDictionary AsDictionary(Variant value) => value.AsGodotDictionary();

	protected Rect2 _card_frame_aperture(Rect2 frame_rect, string frame_key, float height_limit = -1.0f)
	{
		// The normalized boxes are measured from each frame's transparent well
		// and inset slightly so antialiased art always tucks beneath the metal.
		Rect2 normalized = CARD_FRAME_APERTURES.TryGetValue(frame_key, out var apertureRect)
			? apertureRect
			: new Rect2(0.19f, 0.17f, 0.62f, 0.65f);
		var aperture = new Rect2(
				frame_rect.Position + new Vector2(frame_rect.Size.X * normalized.Position.X,
						frame_rect.Size.Y * normalized.Position.Y),
				new Vector2(frame_rect.Size.X * normalized.Size.X,
						frame_rect.Size.Y * normalized.Size.Y));
		if (height_limit > 0.0f)
			aperture.Size = new Vector2(aperture.Size.X, Mathf.Min(aperture.Size.Y, height_limit));
		return aperture;
	}

	protected Texture2D _hub_card_portrait(GdDictionary card)
	{
		var id = str(card.GetValueOrDefault("id", ""));
		if (id == str(GAME_STATE.HERO["id"]))
			return HUB_HERO_ART;
		if (str(card.GetValueOrDefault("portrait", "")) == "hollow")
			return HUB_ENEMY_PORTRAIT;
		if (_hub_portrait_cache.ContainsKey(id))
			return _hub_portrait_cache[id].AsGodotObject() as Texture2D;
		Texture2D portrait = TEX_CARD_FACE;
		string path = HUB_PORTRAIT_PATHS.GetValueOrDefault(id, "");
		if (path == "" && id != "")
			path = $"res://assets/production/units/{id}.png";
		if (path != "" && ResourceLoader.Exists(path))
		{
			var loaded = ResourceLoader.Load<Texture2D>(path);
			if (loaded != null)
				portrait = loaded;
		}
		_hub_portrait_cache[id] = portrait;
		return portrait;
	}

	protected void _draw_hub_art_cover(Texture2D tex, Rect2 rect)
	{
		// Aspect-fill crop with a top bias, matching the desktop portrait treatment.
		if (tex == null || rect.Size.X <= 0.0f || rect.Size.Y <= 0.0f)
			return;
		var tex_size = new Vector2(tex.GetWidth(), tex.GetHeight());
		var source = new Rect2(Vector2.Zero, tex_size);
		var rect_aspect = rect.Size.X / rect.Size.Y;
		var source_aspect = tex_size.X / tex_size.Y;
		if (source_aspect > rect_aspect)
		{
			var width = tex_size.Y * rect_aspect;
			source = new Rect2((tex_size.X - width) * 0.5f, 0.0f, width, tex_size.Y);
		}
		else
		{
			var height = tex_size.X / rect_aspect;
			source = new Rect2(0.0f, (tex_size.Y - height) * 0.3f, tex_size.X, height);
		}
		DrawTextureRectRegion(tex, rect, source);
	}

	public override void _Ready()
	{
		game.load_save();
		// Optional native presentation class; the static fallback keeps the hub usable.
		if (ClassDB.ClassExists("DeckAtmosphereEffect"))
			native_atmosphere = ClassDB.Instantiate("DeckAtmosphereEffect");
		if (_uses_mobile_feedback())
		{
			hub_fx = new FX_DIRECTOR();
			hub_fx.Name = "HubFxDirector";
			AddChild(hub_fx);
			hub_fx.setup(game);
		}
		MouseFilter = MouseFilterEnum.Stop;
		FocusMode = FocusModeEnum.All;
		GrabFocus();
		SetProcess(true);
	}

	protected virtual bool _uses_mobile_feedback()
	{
		// Desktop inherits the world model, but owns its own screen-space director.
		return true;
	}

	protected void _set_modal(string destination)
	{
		if (destination == modal)
			return;
		if (hub_fx != null)
			hub_fx.clear_all();
		modal = destination;
		if (destination == "battle")
			_hub_fx_max_seq = 0;
		if (destination != "" && hub_fx != null)
			hub_fx.ping(_hub_modal_anchor(destination), _hub_modal_tint(destination), 120.0f);
	}

	protected Vector2 _hub_modal_anchor(string destination)
	{
		switch (destination)
		{
			case "deck":
				return new Vector2(360, 296);
			case "campaign":
				var index = game.campaign_next_stage();
				if (index < 0)
					index = GAME_STATE.STAGES.Count - 1;
				return _campaign_card_rect(index).GetCenter();
			case "inventory":
				return new Vector2(360, 298);
			case "battle":
				return new Vector2(360, 592);
			default:
				return new Vector2(360, 510);
		}
	}

	protected Color _hub_modal_tint(string destination)
	{
		switch (destination)
		{
			case "deck":
		case "battle":
			return TEAL;
			case "inventory":
			return new Color("b9c7c1");
			default:
				return GOLD;
		}
	}

	protected void _hub_feedback_ping(Vector2 point, Color tint = default, float size = 96.0f)
	{
		if (tint == default)
			tint = TEAL;
		if (hub_fx != null)
			hub_fx.ping(point, tint, size);
	}

	protected void _hub_campaign_reward(int amount, int resolved_index)
	{
		if (hub_fx == null || game.reduced_motion)
			return;
		var frontier = game.campaign_next_stage();
		var feedback_index = frontier < 0 ? resolved_index : frontier;
		var point = _campaign_card_rect(feedback_index).GetCenter();
		hub_fx.ping(point, GOLD, 136.0f);
		hub_fx.burst("star", point, 0.72f);
		if (amount > 0)
			hub_fx.float_text(point + new Vector2(0, -42), $"+{amount} COINS", GOLD, 16);
	}

	protected Vector2 _hub_battle_point(string side)
	{
		return side == "enemy" ? HUB_BATTLE_ENEMY_RECT.GetCenter() : HUB_BATTLE_PLAYER_RECT.GetCenter();
	}

	protected void _hub_show_battle_damage(Vector2 point, int amount, Color tint)
	{
		if (hub_fx == null || amount <= 0)
			return;
		hub_fx.float_text(point + new Vector2(0, -96), $"-{amount}", tint, 23);
	}

	protected void _hub_play_battle_events()
	{
		if (hub_fx == null || modal != "battle")
			return;
		var max_seq = 0;
		foreach (Variant event_value in battle.fx_events)
		{
			var event_data = AsDictionary(event_value);
			max_seq = Math.Max(max_seq, event_data.GetValueOrDefault("seq", 0).AsInt32());
		}
		if (max_seq < _hub_fx_max_seq)
		{
			// A fresh battle resets its event sequence; forget the previous field.
			_hub_fx_max_seq = 0;
		}
		foreach (Variant event_value in battle.fx_events)
		{
			var ev = AsDictionary(event_value);
			var seq = ev.GetValueOrDefault("seq", 0).AsInt32();
			if (seq <= _hub_fx_max_seq)
				continue;
			_hub_fx_max_seq = seq;
			var kind = str(ev.GetValueOrDefault("kind", ""));
			var side = str(ev.GetValueOrDefault("side", "enemy"));
			var point = _hub_battle_point(side);
			var data = AsDictionary(ev.GetValueOrDefault("data", new GdDictionary()));
			var element = str(ev.GetValueOrDefault("element", ""));
			if (element == "")
				element = str(data.GetValueOrDefault("element", ""));
			var tint = HUB_ELEMENT_TINTS.GetValueOrDefault(element, GOLD);
			switch (kind)
			{
				case "damage":
			{
				var amount = ev.GetValueOrDefault("amount", 0).AsInt32();
				if (game.reduced_motion)
				{
					_hub_show_battle_damage(point, amount, tint);
					continue;
				}
				if (data.GetValueOrDefault("ranged", false).AsBool() && data.ContainsKey("attacker_slot"))
				{
					var attacker_side = side == "enemy" ? "player" : "enemy";
					hub_fx.projectile(_hub_battle_point(attacker_side), point, element,
						Callable.From(() => _hub_show_battle_damage(point, amount, tint)));
				}
				else
				{
					var neutral_melee = (element == "" || element == "neutral")
							&& data.ContainsKey("attacker_slot") && !data.GetValueOrDefault("ranged", false).AsBool();
					var burst_kind = neutral_melee ? "cleave" :
							(FX_DIRECTOR.BURSTS.Contains(element) ? element : "spark");
					hub_fx.burst(burst_kind, point, 0.92f);
					_hub_show_battle_damage(point, amount, tint);
				}
				break;
			}
				case "status":
				{
				var status_text = $"{element.ToUpperInvariant()}  ·  {ev.GetValueOrDefault("amount", 0).AsInt32()} TURNS";
				if (game.reduced_motion)
					hub_fx.float_text(point, status_text, tint, 15);
				else
				{
					hub_fx.burst(element, point, 1.0f);
					hub_fx.burst("arrow_down", point + new Vector2(0, -92), 0.68f);
					hub_fx.float_text(point + new Vector2(0, 82), status_text, tint, 15);
				}
				break;
			}
				case "decay":
					if (ev.GetValueOrDefault("amount", 0).AsInt32() > 0)
						hub_fx.float_text(point + new Vector2(0, 88),
							$"{element.ToUpperInvariant()}  {ev["amount"].AsInt32()}", tint, 13);
					break;
				case "break":
					hub_fx.float_text(point + new Vector2(0, 88), $"{element.ToUpperInvariant()} CLEARED", tint, 14);
					if (!game.reduced_motion)
						hub_fx.burst("spark", point, 0.62f);
					break;
				case "heal":
					hub_fx.float_text(point + new Vector2(0, -96),
						$"+{ev.GetValueOrDefault("amount", 0).AsInt32()}", new Color("78ce9b"), 21);
					if (!game.reduced_motion)
						hub_fx.burst("arrow_up", point + new Vector2(0, -90), 0.68f);
					break;
				case "evade":
					hub_fx.float_text(point, "EVADED", TEAL, 16);
					if (!game.reduced_motion)
						hub_fx.burst("star", point, 0.68f);
					break;
				case "fall":
					hub_fx.float_text(point, "FALLEN", new Color("df9d8b"), 16);
					if (!game.reduced_motion)
						hub_fx.burst("star", point, 0.82f);
					break;
				case "summon":
					hub_fx.float_text(point, $"SUMMONED  +{ev.GetValueOrDefault("amount", 0).AsInt32()}", TEAL, 15);
					if (!game.reduced_motion)
						hub_fx.burst("star", point, 0.9f);
					break;
			}
		}
	}

	protected void _hub_battle_reward_feedback()
	{
		if (hub_fx == null)
			return;
		hub_fx.clear_all();
		var point = new Vector2(360, 592);
		hub_fx.float_text(point + new Vector2(0, -102), $"+{battle_reward} COINS", GOLD, 19);
		if (battle_reward_gems > 0)
			hub_fx.float_text(point + new Vector2(0, -134), $"+{battle_reward_gems} GEMS", TEAL, 16);
		if (battle_dungeon_artifact != "")
			hub_fx.float_text(point + new Vector2(0, -164), "RELIC SECURED", GOLD, 16);
		if (game.reduced_motion)
			return;
		hub_fx.glow("gold", point, 260.0f, 0.78f);
		hub_fx.burst("star", point, 1.02f);
		if (battle_reward > 0)
			hub_fx.coins(point + new Vector2(0, 32), new Vector2(412, 55), battle_reward);
	}

	public override void _Process(double delta)
	{
		elapsed += delta;
		attack_flash = Math.Max(0.0, attack_flash - delta);
		_hub_play_battle_events();
		if (!dragging)
			world_offset = Mathf.Lerp(world_offset, target_offset, Mathf.Min((float)delta * 9.0f, 1.0f));
		QueueRedraw();
	}

	public override void _Draw()
	{
		_draw_world();
		_draw_header();
		_draw_bottom();
		if (modal == "deck" || modal == "campaign" || modal == "battle" || modal == "inventory")
			_draw_game_screen();
		else if (modal != "")
			_draw_modal();
	}

	protected virtual void _draw_world()
	{
		DrawTextureRect(LEFT_WORLD, new Rect2(-world_offset, 0, 720, 1280), false);
		DrawTextureRect(RIGHT_WORLD, new Rect2(720 - world_offset, 0, 720, 1280), false);
		// The overlay lets labels remain readable while retaining the scenery.
		DrawRect(new Rect2(0, 0, 720, 1280), new Color(0.015f, 0.025f, 0.035f, 0.24f));
		_draw_world_atmosphere();
		DrawRect(new Rect2(0, 112, 720, 84), new Color(0.025f, 0.039f, 0.047f, 0.66f));
		DrawLine(new Vector2(40, 196), new Vector2(680, 196), new Color(0.77f, 0.67f, 0.45f, 0.25f), 1);
		var heading = world_offset < 360 ? "THE WILDS" : "THE SETTLEMENT";
		var small = world_offset < 360 ? "BATTLES  /  EXPLORE" : "TOWN  /  PREPARE";
		_text(SANS, small, new Rect2(42, 121, 340, 18), 12, GOLD);
		_text(SERIF, heading, new Rect2(42, 143, 430, 39), 25, INK);
		_text(SANS, "DRAG TO EXPLORE  ›", new Rect2(445, 152, 232, 22), 13, MUTED, HorizontalAlignment.Right);
		// Restrained motion: a quiet shimmer over the water, never across the HUD.
		var shimmer = game.reduced_motion ? 0.031f : 0.025f + 0.012f * Mathf.Sin((float)elapsed * 0.8f);
		DrawRect(new Rect2(0, 975, 720, 2), new Color(0.43f, 0.78f, 0.8f, shimmer));
		for (var i = 0; i < PLACES.Count; i++)
		{
			var place = PLACES[i];
			var p = place["pos"].AsVector2() - new Vector2(world_offset, 0);
			if (p.X < -140 || p.X > 860)
				continue;
			_draw_place(place, p, i);
		}
		// Page indicator does not imply that the backgrounds are a single picture.
		DrawCircle(new Vector2(350, 1070), 4.5f, world_offset < 360 ? GOLD : new Color("596668"));
		DrawCircle(new Vector2(370, 1070), 4.5f, world_offset >= 360 ? GOLD : new Color("596668"));
		_text(SANS, "WILDS", new Rect2(251, 1059, 80, 20), 11, MUTED, HorizontalAlignment.Right);
		_text(SANS, "TOWN", new Rect2(389, 1059, 80, 20), 11, MUTED);
	}

	protected Vector3 _atmosphere_state(double time_value = -1.0, double offset_value = -1.0)
	{
		var t = time_value < 0.0 ? elapsed : Math.Max(0.0, time_value);
		var page_offset = offset_value < 0.0 ? world_offset : offset_value;
		if (game.reduced_motion)
		{
			t = 0.0;
			page_offset = 360.0;
		}
		var pan = Mathf.Clamp((float)(page_offset / 720.0), 0.0f, 1.0f);
		var cloud = 42.0f * Mathf.Sin((float)t * 0.21f) + 19.0f * Mathf.Sin((float)t * 0.073f + 0.9f) + 16.0f * (pan - 0.5f);
		var rays = 24.0f * Mathf.Sin((float)t * 0.13f + 1.1f) + 10.0f * (pan - 0.5f);
		var light = 0.60f + 0.16f * Mathf.Sin((float)t * 0.55f) + 0.06f * Mathf.Sin((float)t * 1.4f + 0.8f);
		if (native_atmosphere != null)
		{
			var native_sample = native_atmosphere.Call("sample", t, page_offset, game.reduced_motion).AsVector3();
			cloud += native_sample.X * 0.35f;
			rays += native_sample.Y * 0.4f;
			light = Mathf.Lerp(light, native_sample.Z, 0.25f);
		}
		return new Vector3(cloud, rays, Mathf.Clamp(light, 0.35f, 0.95f));
	}

	protected float _world_place_light(int index)
	{
		if (game.reduced_motion)
			return 0.72f;
		var t = (float)elapsed;
		var pulse = 0.67f + 0.18f * Mathf.Sin(t * (0.9f + (index % 3) * 0.13f) + index * 1.4f);
		pulse += 0.11f * Mathf.Sin(t * (5.1f + (index % 4) * 0.75f) + index * 2.2f);
		if (native_atmosphere != null)
			pulse = Mathf.Lerp(pulse, (float)native_atmosphere.Call("sample_lantern", index % 9, t, false).AsDouble(), 0.18f);
		return Mathf.Clamp(pulse, 0.12f, 1.0f);
	}

	protected void _draw_texture_clipped(Texture2D texture, Rect2 rect, Rect2 clip, Color tint)
	{
		var visible = rect.Intersection(clip);
		if (visible.Size.X <= 0.0f || visible.Size.Y <= 0.0f)
			return;
		var texture_size = new Vector2(texture.GetWidth(), texture.GetHeight());
		var source_pos = (visible.Position - rect.Position) / rect.Size * texture_size;
		var source_size = visible.Size / rect.Size * texture_size;
		DrawTextureRectRegion(texture, visible, new Rect2(source_pos, source_size), tint);
	}

	protected void _draw_hub_wind()
	{
		if (game.reduced_motion)
			return;
		var texture_width = (float)WORLD_WIND.GetWidth();
		var clip = new Rect2(0, 0, 720, 1102);
		for (var layer = 0; layer < 2; layer++)
		{
			var speed = 30.0f + layer * 18.0f;
			for (var page = 0; page < 2; page++)
			{
				var page_x = page * 720.0f - world_offset;
				var phase = Mathf.PosMod(-(float)elapsed * speed + (page * 311 + layer * 227), 720.0f);
				var left = page_x + phase - texture_width;
				var y = 315.0f + layer * 360.0f;
				var tint = new Color(0.86f, 0.94f, 0.97f, layer == 0 ? 0.15f : 0.10f);
				for (var tile = 0; tile < 2; tile++)
				{
					var rect = new Rect2(left + tile * texture_width, y, texture_width, 310.0f);
					_draw_texture_clipped(WORLD_WIND, rect, clip, tint);
				}
			}
		}
	}

	protected void _draw_world_atmosphere()
	{
		var atmosphere = _atmosphere_state();
		var cloud_size = WORLD_CLOUDS.GetSize();
		var cloud_source = new Rect2(112.0f + atmosphere.X, 0, 800.0f, cloud_size.Y);
		DrawTextureRectRegion(WORLD_CLOUDS, new Rect2(0, 0, 720, 640), cloud_source, new Color(1, 1, 1, 0.22f));
		var lower = _atmosphere_state(elapsed * 0.62 + 7.0, world_offset * 0.7);
		var lower_source = new Rect2(112.0f + lower.X, 0, 800.0f, cloud_size.Y);
		DrawTextureRectRegion(WORLD_CLOUDS, new Rect2(0, 640, 720, 640), lower_source, new Color(0.78f, 0.86f, 1.0f, 0.12f));
		var rays_size = WORLD_RAYS.GetSize();
		var rays_source = new Rect2(112.0f + atmosphere.Y, 0, 800.0f, rays_size.Y);
		DrawTextureRectRegion(WORLD_RAYS, new Rect2(0, 0, 720, 660), rays_source, new Color(1, 1, 1, 0.20f * atmosphere.Z));
		_draw_hub_wind();
	}

	protected void _draw_place(GdDictionary place, Vector2 p, int index)
	{
		var radius = place["r"].AsSingle();
		var is_featured = str(place["id"]) == "campaign";
		var width = is_featured ? 230.0f : 198.0f;
		var label_rect = new Rect2(p.X - width / 2, p.Y + radius - 3, width, 38);
		var mouse = GetLocalMousePosition();
		var hovered = modal == "" && !dragging && (mouse.DistanceTo(p) <= radius + 18.0f || label_rect.HasPoint(mouse));
		// Locally illuminated place: a warm breathing glow behind the marker.
		var lamp = _world_place_light(index);
		var glow_r = radius + 42.0f;
		DrawTextureRectRegion(WORLD_LIGHT, new Rect2(p - Vector2.One * glow_r, Vector2.One * glow_r * 2.0f), new Rect2(Vector2.Zero, WORLD_LIGHT.GetSize()), new Color(1.0f, 0.66f, 0.30f, 0.20f * lamp));
		if (hovered)
		{
			var accent = is_featured ? GOLD : TEAL;
			var pulse = game.reduced_motion ? 0.62f : 0.54f + 0.22f * Mathf.Sin((float)elapsed * 2.1f);
			var hover_glow = radius + 62.0f;
			DrawTextureRectRegion(WORLD_LIGHT,
				new Rect2(p - Vector2.One * hover_glow, Vector2.One * hover_glow * 2.0f),
				new Rect2(Vector2.Zero, WORLD_LIGHT.GetSize()), WithAlpha(accent, 0.14f * pulse));
			var orbit_start = game.reduced_motion ? 0.0f : Mathf.PosMod((float)elapsed * 0.65f, Mathf.Tau);
			DrawArc(p, radius + 19.0f, orbit_start, orbit_start + Mathf.Pi * 0.84f, 40,
				WithAlpha(accent, 0.62f), 2.0f, true);
			DrawArc(p, radius + 23.0f, orbit_start + Mathf.Pi, orbit_start + Mathf.Pi * 1.78f, 40,
				WithAlpha(GOLD, 0.34f), 1.3f, true);
		}
		DrawCircle(p + new Vector2(0, 5), radius + 10, new Color(0.01f, 0.02f, 0.025f, 0.48f));
		DrawCircle(p, radius - 6, new Color(0.035f, 0.055f, 0.062f, 0.88f));
		DrawTextureRect(CIRCLE, new Rect2(p - Vector2.One * (radius + 8), Vector2.One * (radius + 8) * 2), false);
		var icon_size = radius * (is_featured ? 1.20f : 1.13f);
		DrawTextureRect(ICONS[str(place["id"])], new Rect2(p - Vector2.One * icon_size / 2.0f, Vector2.One * icon_size), false);
		DrawRect(label_rect, new Color(0.025f, 0.04f, 0.047f, 0.95f));
		DrawLine(label_rect.Position, label_rect.Position + new Vector2(width, 0), WithAlpha(GOLD, 0.7f), 1.0f);
		DrawLine(label_rect.Position + new Vector2(12, 37), label_rect.Position + new Vector2(width - 12, 37), WithAlpha(GOLD, 0.35f), 1.0f);
		_text(SERIF_BOLD, str(place["label"]), new Rect2(label_rect.Position.X, label_rect.Position.Y + 6, width, 24), is_featured ? 16 : 13, INK, HorizontalAlignment.Center);
		_text(SANS, str(place["sub"]), new Rect2(p.X - width / 2 - 10, label_rect.End.Y + 7, width + 20, 20), 12, new Color("d6d5c8"), HorizontalAlignment.Center);
	}

	protected void _draw_header()
	{
		DrawRect(new Rect2(0, 0, 720, 112), new Color("101b22"));
		DrawRect(new Rect2(0, 105, 720, 7), new Color("4b4432"));
		DrawLine(new Vector2(0, 104), new Vector2(720, 104), GOLD, 1);
		DrawCircle(new Vector2(56, 53), 37, new Color("293a3b"));
		DrawArc(new Vector2(56, 53), 37, 0, Mathf.Tau, 48, GOLD, 2);
		DrawTextureRect(ICONS["profile"], new Rect2(26, 22, 60, 60), false);
		_text(SANS, "THE WAYFARER", new Rect2(104, 24, 220, 19), 12, GOLD);
		_text(SERIF_BOLD, "Deck of Doom", new Rect2(104, 44, 250, 29), 21, INK);
		_text(SANS, $"CAMPAIGN  ·  {game.completed} / {GAME_STATE.STAGES.Count} NODES", new Rect2(105, 78, 200, 18), 10, MUTED);
		var resources = new[] { "gold", "gems", "energy" };
		for (var i = 0; i < resources.Length; i++)
		{
			var x = 364.0f + i * 116.0f;
			DrawRect(new Rect2(x, 34, 104, 42), new Color(0.025f, 0.04f, 0.05f, 0.85f));
			DrawRect(new Rect2(x, 34, 104, 42), new Color(0.54f, 0.49f, 0.37f, 0.45f), false, 1);
			DrawTextureRect(ICONS[resources[i]], new Rect2(x + 5, 39, 32, 32), false);
			var resource_value = i == 0 ? str(game.coins) : (i == 1 ? str(game.gems) : "—");
			_text(SANS, resource_value, new Rect2(x + 37, 43, 62, 22), 14, INK, HorizontalAlignment.Center);
		}
	}

	protected void _draw_bottom()
	{
		DrawRect(new Rect2(0, 1102, 720, 178), new Color("101a20"));
		DrawLine(new Vector2(0, 1102), new Vector2(720, 1102), GOLD, 2);
		DrawLine(new Vector2(0, 1108), new Vector2(720, 1108), new Color(0.71f, 0.63f, 0.45f, 0.25f), 1);
		for (var i = 0; i < NAV.Count; i++)
		{
			var item = NAV[i];
			var x = i * 144.0f;
			var featured = str(item["id"]) == "campaign";
			if (featured)
			{
				DrawRect(new Rect2(x + 8, 1112, 128, 151), new Color(0.27f, 0.24f, 0.17f, 0.3f));
				DrawLine(new Vector2(x + 22, 1113), new Vector2(x + 122, 1113), GOLD, 2);
			}
			if (i > 0)
				DrawLine(new Vector2(x, 1132), new Vector2(x, 1230), new Color(0.55f, 0.52f, 0.44f, 0.17f), 1);
			var icon_size = featured ? 76.0f : 66.0f;
			DrawTextureRect(ICONS[str(item["id"])], new Rect2(x + (144 - icon_size) / 2, 1133 - (featured ? 6 : 0), icon_size, icon_size), false);
			_text(SANS, str(item["label"]), new Rect2(x + 2, 1213, 140, 23), 12, featured ? GOLD : INK, HorizontalAlignment.Center);
		}
		_text(SANS, "DECK OF DOOM  ·  THE ROAD BEGINS", new Rect2(0, 1253, 720, 15), 9, new Color("829091"), HorizontalAlignment.Center);
	}

	protected void _draw_modal()
	{
		DrawRect(new Rect2(0, 0, 720, 1280), new Color(0.005f, 0.01f, 0.015f, 0.84f));
		var panel = new Rect2(45, 225, 630, 815);
		DrawRect(panel, new Color("14232a"));
		DrawRect(panel.Grow(-6), new Color("101a20"));
		DrawRect(panel, new Color("b19560"), false, 2);
		DrawRect(panel.Grow(-8), new Color(0.67f, 0.57f, 0.39f, 0.35f), false, 1);
		_text(SANS, "DECK OF DOOM  /  NOT YET AVAILABLE", new Rect2(79, 257, 510, 18), 11, GOLD);
		_text(SANS, "×", new Rect2(609, 246, 45, 42), 30, INK, HorizontalAlignment.Center);
		DrawLine(new Vector2(80, 296), new Vector2(640, 296), new Color(0.73f, 0.64f, 0.43f, 0.4f), 1);
		var title = _title_for(modal);
		_text(SERIF_BOLD, title, new Rect2(78, 325, 564, 45), 30, INK, HorizontalAlignment.Center);
		DrawCircle(new Vector2(360, 510), 100, new Color("1b3034"));
		DrawArc(new Vector2(360, 510), 101, 0, Mathf.Tau, 72, WithAlpha(GOLD, 0.7f), 2);
		DrawTextureRect(ICONS[modal], new Rect2(285, 435, 150, 150), false);
		var copy = DESCRIPTIONS[modal];
		_text(SERIF, copy[0], new Rect2(80, 694, 560, 36), 20, INK, HorizontalAlignment.Center);
		_text(SANS, copy[1], new Rect2(78, 750, 564, 28), 14, MUTED, HorizontalAlignment.Center);
		DrawRect(new Rect2(151, 866, 418, 64), new Color("26363a"));
		DrawRect(new Rect2(151, 866, 418, 64), WithAlpha(GOLD, 0.7f), false, 1);
		_text(SERIF_BOLD, "RETURN TO THE WORLD", new Rect2(151, 886, 418, 26), 15, INK, HorizontalAlignment.Center);
		_text(SANS, "THIS FEATURE IS NOT AVAILABLE YET", new Rect2(90, 977, 540, 19), 10, MUTED, HorizontalAlignment.Center);
	}

	protected string _title_for(string id)
	{
		switch (id)
		{
			case "deck": return "YOUR DECK";
			case "inventory": return "INVENTORY";
			case "town": return "TOWN HALL";
			case "dungeon": return "THE DEEP ROADS";
			case "treasure": return "TREASURE TOWER";
			default: return id.ToUpperInvariant();
		}
	}

	protected void _text(Font font, string value, Rect2 rect, int font_size, Color color, HorizontalAlignment alignment = HorizontalAlignment.Left)
	{
		// Rect y is the top of the text box; draw_string uses a baseline.
		DrawString(font, new Vector2(rect.Position.X, rect.Position.Y + font.GetAscent(font_size)), value, alignment, rect.Size.X, font_size, color, TextServer.JustificationFlag.None, TextServer.Direction.Auto, TextServer.Orientation.Horizontal);
	}

	public override void _GuiInput(InputEvent @event)
	{
		if (@event is InputEventScreenTouch screenTouch)
		{
			if (screenTouch.Pressed && active_touch == -1)
			{
				active_touch = screenTouch.Index;
				_pointer_down(screenTouch.Position);
			}
			else if (!screenTouch.Pressed && screenTouch.Index == active_touch)
			{
				_pointer_up(screenTouch.Position);
				active_touch = -1;
			}
			AcceptEvent();
		}
		else if (@event is InputEventScreenDrag screenDrag && screenDrag.Index == active_touch)
		{
			_pointer_move(screenDrag.Position);
			AcceptEvent();
		}
		else if (@event is InputEventMouseButton mouseButton && mouseButton.ButtonIndex == MouseButton.Left)
		{
			if (mouseButton.Pressed)
				_pointer_down(mouseButton.Position);
			else
				_pointer_up(mouseButton.Position);
			AcceptEvent();
		}
		else if (@event is InputEventMouseMotion mouseMotion && dragging)
		{
			_pointer_move(mouseMotion.Position);
			AcceptEvent();
		}
	}

	public override void _UnhandledKeyInput(InputEvent @event)
	{
		if (@event is not InputEventKey key || !key.Pressed || key.Echo)
			return;
		if (key.Keycode == Key.Escape && modal != "")
		{
			if (modal == "battle")
			{
				if (battle_reward_pending)
					notice = "Reward not saved. Retry before leaving.";
				else
					_open_campaign();
			}
			else
				_set_modal("");
			GetViewport().SetInputAsHandled();
		}
		else if (modal == "" && (key.Keycode == Key.Left || key.Keycode == Key.Right))
		{
			target_offset = key.Keycode == Key.Left ? 0.0f : 720.0f;
			GetViewport().SetInputAsHandled();
		}
	}

	protected void _pointer_down(Vector2 pos)
	{
		press_pos = pos;
		last_pos = pos;
		dragging = true;
		dragged = false;
	}

	protected void _pointer_move(Vector2 pos)
	{
		if (!dragging)
			return;
		if (pos.DistanceTo(press_pos) > 12)
			dragged = true;
		if (modal == "" && press_pos.Y > 196 && press_pos.Y < 1102 && dragged)
			world_offset = Mathf.Clamp(world_offset - (pos.X - last_pos.X), 0.0f, 720.0f);
		last_pos = pos;
	}

	protected void _pointer_up(Vector2 pos)
	{
		if (!dragging)
			return;
		dragging = false;
		if (modal == "deck" || modal == "campaign" || modal == "battle" || modal == "inventory")
		{
			if (!dragged)
				_game_click(pos);
			return;
		}
		if (modal != "")
		{
			if (!dragged && (new Rect2(585, 230, 80, 70).HasPoint(pos) || new Rect2(151, 856, 418, 90).HasPoint(pos) || !new Rect2(45, 225, 630, 815).HasPoint(pos)))
				_set_modal("");
			return;
		}
		if (dragged)
		{
			var delta_x = pos.X - press_pos.X;
			if (Mathf.Abs(delta_x) > 70)
				target_offset = delta_x < 0 ? 720.0f : 0.0f;
			else
				target_offset = world_offset > 360 ? 720.0f : 0.0f;
			return;
		}
		if (pos.Y >= 1102 && pos.Y <= 1248)
		{
			var index = Mathf.Clamp((int)(pos.X / 144.0f), 0, NAV.Count - 1);
			var destination = str(NAV[index]["id"]);
			if (destination == "campaign")
				_open_campaign();
			else
				_set_modal(destination);
			return;
		}
		if (pos.Y > 196 && pos.Y < 1035)
		{
			foreach (var place in PLACES)
			{
				var p = place["pos"].AsVector2() - new Vector2(world_offset, 0);
				var r = place["r"].AsSingle();
				if (pos.DistanceTo(p) <= r + 18 || new Rect2(p.X - 105, p.Y + r - 3, 210, 65).HasPoint(pos))
				{
					if (str(place["id"]) == "campaign")
						_open_campaign();
					else
						_set_modal(str(place["id"]));
					return;
				}
			}
		}
	}

	protected virtual void _draw_game_screen()
	{
		DrawTextureRect(RIGHT_WORLD, new Rect2(0, 0, 720, 1280), false);
		DrawRect(new Rect2(0, 0, 720, 1280), new Color(0.02f, 0.035f, 0.045f, 0.89f));
		DrawRect(new Rect2(0, 0, 720, 105), new Color("101a20"));
		DrawLine(new Vector2(0, 104), new Vector2(720, 104), GOLD, 2);
		_text(SANS, "‹  BACK", new Rect2(30, 39, 112, 27), 15, INK);
		var title = modal == "deck" ? "YOUR DECK" : (modal == "campaign" ? "CAMPAIGN" : (modal == "inventory" ? "ARTIFACTS" : "BATTLE"));
		_text(SERIF_BOLD, title, new Rect2(140, 31, 440, 40), 25, INK, HorizontalAlignment.Center);
		if (modal == "deck")
			_draw_deck_screen();
		else if (modal == "campaign")
			_draw_campaign_screen();
		else if (modal == "inventory")
			_draw_inventory_screen();
		else
			_draw_battle_screen();
	}

	protected void _draw_deck_screen()
	{
		_text(SANS, "YOUR LINEUP", new Rect2(40, 139, 250, 22), 12, GOLD);
		_text(SERIF, "One hero. Eight units.", new Rect2(40, 165, 550, 38), 25, INK);
		_text(SANS, "Tap to remove or add. Order selected is battle order.", new Rect2(40, 212, 640, 24), 14, MUTED);
		_draw_box(new Rect2(40, 253, 640, 86), new Color("192c32"), WithAlpha(GOLD, 0.6f));
		_text(SERIF_BOLD, str(GAME_STATE.HERO["name"]), new Rect2(61, 268, 370, 27), 19, INK);
		_text(SANS, $"HERO  ·  MELEE  ·  {game.modified_card(GAME_STATE.HERO)["strength"].AsInt32()} STRENGTH", new Rect2(61, 300, 450, 20), 12, GOLD);
		_text(SANS, "FIXED", new Rect2(552, 283, 100, 24), 13, MUTED, HorizontalAlignment.Right);
		_text(SANS, $"UNITS  {game.selected.Count} / 8", new Rect2(40, 368, 300, 23), 14, GOLD);
		_text(SANS, "Tap a unit to change your lineup", new Rect2(330, 370, 350, 20), 12, MUTED, HorizontalAlignment.Right);
		for (var i = 0; i < GAME_STATE.UNITS.Count; i++)
		{
			var unit = GAME_STATE.UNITS[i];
			var rect = new Rect2(40 + (i % 2) * 325, 409 + i / 2 * 120, 315, 106);
			var selected = game.selected.Contains(str(unit["id"]));
			_draw_box(rect, selected ? new Color("1d3034") : new Color("111f25"), selected ? WithAlpha(GOLD, 0.75f) : new Color("3d5154"));
			_text(SERIF_BOLD, str(unit["name"]), new Rect2(rect.Position.X + 14, rect.Position.Y + 14, 280, 24), 15, INK);
			_text(SANS, $"{str(unit["type"]).ToUpperInvariant()}  ·  {game.modified_card(unit)["strength"].AsInt32()} STR", new Rect2(rect.Position.X + 14, rect.Position.Y + 46, 190, 20), 12, MUTED);
			if (unit.ContainsKey("element"))
				_text(SANS, str(unit["element"]).ToUpperInvariant(), new Rect2(rect.Position.X + 14, rect.Position.Y + 72, 160, 18), 11, TEAL);
			else if (str(unit.GetValueOrDefault("passive", "")) == "regenerate")
				_text(SANS, "REGENERATE +1", new Rect2(rect.Position.X + 14, rect.Position.Y + 72, 160, 18), 11, TEAL);
			var badge = selected ? $"#{game.selected.IndexOf(str(unit["id"])) + 1}" : "+ ADD";
			_text(SANS, badge, new Rect2(rect.Position.X + 202, rect.Position.Y + 70, 96, 20), 12, selected ? GOLD : TEAL, HorizontalAlignment.Right);
		}
		var status = game.deck_ready() ? "READY FOR BATTLE" : "SELECT EXACTLY EIGHT UNITS";
		_text(SANS, status, new Rect2(40, 1042, 640, 24), 14, game.deck_ready() ? GOLD : new Color("e59c84"), HorizontalAlignment.Center);
		if (notice != "")
			_text(SANS, notice, new Rect2(40, 1082, 640, 25), 13, MUTED, HorizontalAlignment.Center);
		_draw_button(new Rect2(140, 1154, 440, 68), "VIEW CAMPAIGN", true);
	}

	protected Rect2 _campaign_card_rect(int index)
	{
		var slot = ((index % STAGES_PER_PAGE) + STAGES_PER_PAGE) % STAGES_PER_PAGE;
		return new Rect2(42, 315 + slot * 184, 636, 157);
	}

	protected void _draw_campaign_screen()
	{
		_text(SANS, "THE ASHEN ROAD  /  TEN CATEGORY BIOMES", new Rect2(43, 146, 600, 22), 13, GOLD);
		_text(SERIF, "A world of connected paths", new Rect2(43, 178, 630, 40), 28, INK);
		_text(SANS, "Pick a route, clear guardians, and visit events between battles.", new Rect2(43, 235, 620, 24), 13, MUTED);
		var frontier = game.campaign_next_stage();
		for (var slot = 0; slot < STAGES_PER_PAGE; slot++)
		{
			var i = campaign_page * STAGES_PER_PAGE + slot;
			if (i >= GAME_STATE.STAGES.Count)
				break;
			var stage = GAME_STATE.STAGES[i];
			var rect = _campaign_card_rect(i);
			var unlocked = game.campaign_stage_unlocked(i);
			var done = game.campaign_stage_cleared(i);
			var kind = game.campaign_stage_kind(i).ToUpperInvariant().Replace("_", " ");
			_draw_box(rect, unlocked ? new Color("1a2b30") : new Color("111d22"), unlocked ? WithAlpha(GOLD, 0.65f) : new Color("3b494a"));
			_text(SANS, $"NODE {i + 1:00}  ·  {str(stage.GetValueOrDefault("biome", ""))}  ·  {kind}", new Rect2(62, rect.Position.Y + 19, 480, 19), 11, unlocked ? GOLD : MUTED);
			_text(SERIF_BOLD, str(stage["name"]), new Rect2(62, rect.Position.Y + 48, 455, 32), 22, unlocked ? INK : MUTED);
			_text(SANS, str(stage["subtitle"]), new Rect2(62, rect.Position.Y + 95, 380, 21), 13, MUTED);
			if (game.campaign_stage_kind(i) == "event" && unlocked && !done)
			{
				var biome_index = i / GAME_STATE.CAMPAIGN_NODES_PER_BIOME;
				var aid_reward = GAME_STATE.CAMPAIGN_EVENT_AID_BASE + biome_index * 5;
				var toll_reward = GAME_STATE.CAMPAIGN_EVENT_TOLL_BASE + biome_index * 10;
				var event_status = game.campaign_stage_is_optional_route(i) ? "OPTIONAL PATH" : (i == frontier ? "MAIN ROAD" : "OPEN");
				_text(SANS, event_status, new Rect2(505, rect.Position.Y + 94, 146, 18), 10, GOLD, HorizontalAlignment.Right);
				_draw_button(new Rect2(rect.Position.X + 300, rect.Position.Y + 116, 160, 32), $"AID  +{aid_reward}", true);
				_draw_button(new Rect2(rect.Position.X + 470, rect.Position.Y + 116, 154, 32), $"COLLECT  +{toll_reward}", false);
			}
			else
			{
				var status = done ? "CLEARED" : (game.campaign_stage_is_optional_route(i) ? "OPTIONAL PATH" : (i == frontier ? "MAIN ROAD" : (unlocked ? "OPEN" : "SEALED")));
				_text(SANS, status, new Rect2(505, rect.Position.Y + 102, 146, 22), 11, unlocked ? GOLD : MUTED, HorizontalAlignment.Right);
			}
		}
		_draw_button(new Rect2(42, 895, 180, 48), "PREVIOUS", campaign_page > 0);
		_text(SANS, $"PAGE {campaign_page + 1} / {Mathf.CeilToInt((float)GAME_STATE.STAGES.Count / STAGES_PER_PAGE)}", new Rect2(235, 907, 250, 20), 12, MUTED, HorizontalAlignment.Center);
		_draw_button(new Rect2(498, 895, 180, 48), "NEXT", (campaign_page + 1) * STAGES_PER_PAGE < GAME_STATE.STAGES.Count);
		_text(SANS, $"DECK  {game.selected.Count} / 8 UNITS", new Rect2(43, 955, 300, 24), 14, GOLD);
		if (notice != "")
			_text(SANS, notice, new Rect2(43, 995, 634, 25), 14, new Color("e6ad94"), HorizontalAlignment.Center);
		_draw_button(new Rect2(140, 1154, 440, 68), "EDIT YOUR DECK", false);
	}

	protected void _focus_campaign_frontier()
	{
		var frontier = game.campaign_next_stage();
		if (frontier >= 0)
			campaign_page = frontier / STAGES_PER_PAGE;
		else if (GAME_STATE.STAGES.Count > 0)
			campaign_page = (GAME_STATE.STAGES.Count - 1) / STAGES_PER_PAGE;
	}

	protected void _open_campaign()
	{
		_focus_campaign_frontier();
		_set_modal("campaign");
	}

	protected void _draw_battle_screen()
	{
		var stage = GAME_STATE.STAGES[stage_index];
		_text(SANS, $"ASHEN ROAD  /  NODE {stage_index + 1:00}", new Rect2(40, 130, 400, 20), 12, GOLD);
		_text(SERIF, str(stage["name"]), new Rect2(40, 153, 500, 35), 24, INK);
		_text(SANS, "ENEMY", new Rect2(40, 230, 300, 20), 13, GOLD);
		_text(SANS, $"{battle.enemy_alive_total()} CARDS REMAIN", new Rect2(380, 230, 300, 20), 12, MUTED, HorizontalAlignment.Right);
		_draw_battle_card(battle.first_alive("enemy"), HUB_BATTLE_ENEMY_RECT, battle.enemy_alive_total() == 0);
		_text(SANS, "STRENGTH IS DAMAGE AND LIFE", new Rect2(60, 555, 600, 22), 12, MUTED, HorizontalAlignment.Center);
		DrawLine(new Vector2(100, 592), new Vector2(620, 592), WithAlpha(GOLD, 0.35f), 1);
		if (attack_flash > 0.0 && !game.reduced_motion)
		{
			var flash_alpha = Mathf.Min((float)attack_flash * 1.2f, 0.55f);
			DrawLine(new Vector2(160, 592), new Vector2(560, 592), WithAlpha(TEAL, flash_alpha), 4);
			DrawCircle(new Vector2(360, 592), 7 + (0.6f - (float)attack_flash) * 20, WithAlpha(GOLD, flash_alpha));
		}
		_text(SANS, "YOUR FRONT", new Rect2(40, 620, 300, 20), 13, GOLD);
		_text(SANS, $"{battle.player_alive_total()} CARDS REMAIN", new Rect2(380, 620, 300, 20), 12, MUTED, HorizontalAlignment.Right);
		_draw_battle_card(battle.first_alive("player"), HUB_BATTLE_PLAYER_RECT, battle.player_alive_total() == 0);
		var line_y = 946;
		var start_line = Math.Max(0, battle.log_lines.Count - 3);
		for (var lineIndex = start_line; lineIndex < battle.log_lines.Count; lineIndex++)
		{
			_text(SANS, str(battle.log_lines[lineIndex]), new Rect2(30, line_y, 660, 23), 12, MUTED, HorizontalAlignment.Center);
			line_y += 23;
		}
		if (battle.result == "")
		{
			_text(SANS, "MELEE RETALIATES  ·  RANGED DOES NOT", new Rect2(50, 1031, 620, 20), 11, GOLD, HorizontalAlignment.Center);
			_draw_button(new Rect2(140, 1101, 440, 75), "ATTACK", true);
			_text(SANS, "BACK RETREATS WITHOUT REWARDS", new Rect2(40, 1214, 640, 20), 11, MUTED, HorizontalAlignment.Center);
		}
		else
		{
			_text(SERIF_BOLD, battle.result == "victory" ? "VICTORY" : "DEFEAT", new Rect2(60, 1025, 600, 34), 25, battle.result == "victory" ? GOLD : new Color("df9d8b"), HorizontalAlignment.Center);
			if (battle.result == "victory")
				_text(SANS, battle_reward_pending ? "REWARD NOT SAVED" : $"+{battle_reward} COINS", new Rect2(40, 1068, 640, 20), 13, GOLD, HorizontalAlignment.Center);
			_draw_button(new Rect2(140, 1101, 440, 75), battle_reward_pending ? "RETRY REWARD SAVE" : "RETURN TO CAMPAIGN", true);
		}
	}

	protected void _draw_battle_card(GdDictionary card, Rect2 rect, bool is_depleted)
	{
		var empty_card = is_depleted || card.IsEmpty();
		var card_id = str(card.GetValueOrDefault("id", ""));
		var enemy_leader_name = str(battle.enemy_hero.GetValueOrDefault("name", ""));
		var is_hero = !empty_card && (card_id == str(GAME_STATE.HERO["id"])
				|| (str(card.GetValueOrDefault("portrait", "")) == "hollow"
					&& str(card.GetValueOrDefault("name", "")) == enemy_leader_name));
		var rarity = empty_card ? "common" : str(card.GetValueOrDefault("rarity", "common"));
		var frame_key = (is_hero ? "hero-" : "unit-") + rarity;
		var frame = HUB_CARD_FRAMES.GetValueOrDefault(frame_key, is_hero ? HERO_FRAME : UNIT_FRAME);
		var glow = empty_card ? new Color("667276") : HUB_RARITY_COLORS.GetValueOrDefault(rarity, GOLD);
		var pulse = game.reduced_motion ? 0.082f : 0.07f + 0.025f * (Mathf.Sin((float)elapsed * 1.8f) + 1.0f);
		// Multiple soft, translucent outlines add depth without obscuring frame art.
		for (var i = 5; i >= 1; i--)
			DrawRect(rect.Grow(i * 3.0f), WithAlpha(glow, pulse / (i + 1)), false, 3.0f);
		DrawRect(rect, new Color("192c32"));
		var aperture = new Rect2();
		if (!empty_card)
		{
			aperture = _card_frame_aperture(rect, frame_key);
			_draw_hub_art_cover(_hub_card_portrait(card), aperture);
			var plaque = new Rect2(aperture.Position.X, aperture.End.Y - 78.0f,
					aperture.Size.X, 78.0f);
			DrawRect(plaque, new Color(0.027f, 0.067f, 0.086f, 0.88f));
			DrawRect(new Rect2(plaque.Position, new Vector2(plaque.Size.X, 1.0f)), WithAlpha(glow, 0.65f));
			var title = (is_hero ? "HERO" : "UNIT") + "  ·  " + rarity.ToUpperInvariant();
			var tag = new Rect2(aperture.Position.X + 8.0f, aperture.Position.Y + 5.0f,
					aperture.Size.X - 16.0f, 19.0f);
			DrawRect(tag, new Color(0.027f, 0.067f, 0.086f, 0.78f));
			_text(SANS, title, new Rect2(tag.Position.X, tag.Position.Y + 2.0f, tag.Size.X, 15.0f),
					9, GOLD, HorizontalAlignment.Center);
			_text(SERIF_BOLD, str(card.GetValueOrDefault("name", "Unknown")),
				new Rect2(plaque.Position.X + 6.0f, plaque.Position.Y + 6.0f,
					plaque.Size.X - 12.0f, 18.0f), 13, INK, HorizontalAlignment.Center);
			var type_line = str(card.GetValueOrDefault("type", "")).ToUpperInvariant();
			if (card.ContainsKey("element"))
				type_line += "  ·  " + str(card["element"]).ToUpperInvariant();
			if (str(card.GetValueOrDefault("passive", "")) == "regenerate")
				type_line += "  ·  REGEN +1";
			_text(SANS, type_line, new Rect2(plaque.Position.X + 6.0f, plaque.Position.Y + 26.0f,
					plaque.Size.X - 12.0f, 14.0f), 8, MUTED, HorizontalAlignment.Center);
			_text(SERIF_BOLD, str(card.GetValueOrDefault("strength", 0)),
				new Rect2(plaque.Position.X + 6.0f, plaque.Position.Y + 38.0f,
					plaque.Size.X - 12.0f, 27.0f), 22, GOLD, HorizontalAlignment.Center);
			_text(SANS, "STRENGTH", new Rect2(plaque.Position.X + 6.0f, plaque.Position.Y + 64.0f,
					plaque.Size.X - 12.0f, 11.0f), 8, MUTED, HorizontalAlignment.Center);
		}
		else
			_text(SANS, "NO CARD ON THE FIELD", new Rect2(rect.Position.X + 30.0f,
				rect.GetCenter().Y - 10.0f, rect.Size.X - 60.0f, 20.0f),
				11, MUTED, HorizontalAlignment.Center);
		DrawTextureRect(frame, rect, false);
		var effects = empty_card ? new GdDictionary() : AsDictionary(card.GetValueOrDefault("effects", new GdDictionary()));
		var row = 0;
		foreach (var effect in new[] { "fire", "poison", "frost", "lightning" })
		{
			if (effects.ContainsKey(effect))
			{
				var icon_pos = new Vector2(aperture.End.X - 27.0f - row * 29.0f,
						aperture.Position.Y + 29.0f);
				DrawTextureRect(ICONS[effect], new Rect2(icon_pos, new Vector2(22, 22)), false);
				_text(SANS, $"{effects[effect].AsInt32()}", new Rect2(icon_pos.X + 12.0f,
						icon_pos.Y + 12.0f, 15.0f, 12.0f), 8, INK);
				row += 1;
			}
		}
	}

	// --- Pass-6 interface kit: nine-slice plates, veil and ambient motes. ---
	protected static readonly Texture2D TEX_PANEL = GD.Load<Texture2D>("res://assets/ui/kit/plate-9.png");
	protected static readonly Texture2D TEX_GILT = GD.Load<Texture2D>("res://assets/ui/kit/gilt-9.png");
	protected static readonly Texture2D TEX_INSET = GD.Load<Texture2D>("res://assets/ui/kit/inset-9.png");
	protected static readonly Texture2D TEX_CHIP = GD.Load<Texture2D>("res://assets/ui/kit/chip-9.png");
	protected static readonly Texture2D TEX_VIGNETTE = GD.Load<Texture2D>("res://assets/ui/kit/vignette.png");
	protected static readonly Texture2D TEX_RULE = GD.Load<Texture2D>("res://assets/ui/kit/header-rule.png");
	protected static readonly Texture2D TEX_FRAME_ORNATE = GD.Load<Texture2D>("res://assets/ui/kit/frame-ornate-9.png");
	protected static readonly Texture2D TEX_WINDOW_TOP = GD.Load<Texture2D>("res://assets/ui/kit/window-top-bar.png");
	protected static readonly Texture2D TEX_CLOSE_BUTTON = GD.Load<Texture2D>("res://assets/ui/kit/close-button.png");
	protected static readonly Texture2D TEX_CARD_FACE = GD.Load<Texture2D>("res://assets/ui/kit/card-face.png");
	protected static readonly Texture2D TEX_GLOW_GOLD = GD.Load<Texture2D>("res://assets/production/fx/fx-glow-gold.png");
	protected static readonly Texture2D TEX_GLOW_VIOLET = GD.Load<Texture2D>("res://assets/production/fx/fx-glow-violet.png");
	protected static readonly Texture2D TEX_GLOW_TEAL = GD.Load<Texture2D>("res://assets/production/fx/fx-glow-teal.png");
	protected static readonly Texture2D TEX_MIST = GD.Load<Texture2D>("res://assets/production/fx/fx-mist-strip.png");

	protected double _atmos_t = 0.0;

	protected void _nine_slice(Texture2D tex, Rect2 rect, float border, Color modulate = default)
	{
		if (modulate == default)
			modulate = Colors.White;
		if (rect.Size.X < 2.0f || rect.Size.Y < 2.0f)
			return;
		var sw = (float)tex.GetWidth();
		var sh = (float)tex.GetHeight();
		var bx = Mathf.Min(border, rect.Size.X * 0.5f);
		var by = Mathf.Min(border, rect.Size.Y * 0.5f);
		var sx = Mathf.Min(border, sw * 0.5f);
		var sy = Mathf.Min(border, sh * 0.5f);
		DrawTextureRectRegion(tex, new Rect2(rect.Position, new Vector2(bx, by)), new Rect2(0, 0, sx, sy), modulate);
		DrawTextureRectRegion(tex, new Rect2(rect.Position + new Vector2(rect.Size.X - bx, 0.0f), new Vector2(bx, by)), new Rect2(sw - sx, 0.0f, sx, sy), modulate);
		DrawTextureRectRegion(tex, new Rect2(rect.Position + new Vector2(0.0f, rect.Size.Y - by), new Vector2(bx, by)), new Rect2(0.0f, sh - sy, sx, sy), modulate);
		DrawTextureRectRegion(tex, new Rect2(rect.Position + new Vector2(rect.Size.X - bx, rect.Size.Y - by), new Vector2(bx, by)), new Rect2(sw - sx, sh - sy, sx, sy), modulate);
		DrawTextureRectRegion(tex, new Rect2(rect.Position + new Vector2(bx, 0.0f), new Vector2(rect.Size.X - 2.0f * bx, by)), new Rect2(sx, 0.0f, sw - 2.0f * sx, sy), modulate);
		DrawTextureRectRegion(tex, new Rect2(rect.Position + new Vector2(bx, rect.Size.Y - by), new Vector2(rect.Size.X - 2.0f * bx, by)), new Rect2(sx, sh - sy, sw - 2.0f * sx, sy), modulate);
		DrawTextureRectRegion(tex, new Rect2(rect.Position + new Vector2(0.0f, by), new Vector2(bx, rect.Size.Y - 2.0f * by)), new Rect2(0.0f, sy, sx, sh - 2.0f * sy), modulate);
		DrawTextureRectRegion(tex, new Rect2(rect.Position + new Vector2(rect.Size.X - bx, by), new Vector2(bx, rect.Size.Y - 2.0f * by)), new Rect2(sw - sx, sy, sx, sh - 2.0f * sy), modulate);
		DrawTextureRectRegion(tex, new Rect2(rect.Position + new Vector2(bx, by), new Vector2(rect.Size.X - 2.0f * bx, rect.Size.Y - 2.0f * by)), new Rect2(sx, sy, sw - 2.0f * sx, sh - 2.0f * sy), modulate);
	}

	protected void _plate(Rect2 rect, bool gilt = false)
	{
		_nine_slice(gilt ? TEX_GILT : TEX_PANEL, rect, 18.0f);
	}

	protected void _screen_veil()
	{
		// Vignette plus drifting dust motes: one pass under the navigation.
		if (TEX_VIGNETTE != null)
			DrawTextureRect(TEX_VIGNETTE, new Rect2(0, 0, 1920, 1080), false, new Color(1, 1, 1, 0.9f));
		_draw_atmosphere();
	}

	protected void _draw_atmosphere()
	{
		if (game == null || game.reduced_motion)
			return;
		for (var i = 0; i < 16; i++)
		{
			var seedf = i * 47.0f;
			var drift = 10.0f + i % 5 * 6.0f;
			var x = Mathf.PosMod(seedf * 173.0f + (float)_atmos_t * drift, 2000.0f) - 40.0f;
			var y = Mathf.PosMod(seedf * 89.0f - (float)_atmos_t * (4.0f + i % 4 * 3.0f) + 1100.0f, 1140.0f) - 30.0f;
			var twinkle = 0.5f + 0.5f * Mathf.Sin((float)_atmos_t * 1.6f + seedf);
			var alpha = 0.05f + 0.09f * twinkle;
			var radius = 2.0f + i % 3 * 1.5f;
			DrawCircle(new Vector2(x, y), radius, new Color(1.0f, 0.83f, 0.55f, alpha));
		}
		// Rising embers: warm sparks lifting off the lower edge, fading toward the top.
		for (var i = 0; i < 10; i++)
		{
			var eseed = i * 91.0f;
			var ex = 140.0f + Mathf.PosMod(eseed * 137.0f + Mathf.Sin((float)_atmos_t * 0.8f + eseed) * 46.0f, 1660.0f);
			var ey = 1055.0f - Mathf.PosMod((float)_atmos_t * (24.0f + i % 4 * 8.0f) + eseed * 53.0f, 1100.0f);
			var fade = Mathf.Clamp(ey / 420.0f, 0.0f, 1.0f);
			var eflicker = 0.45f + 0.55f * (0.5f + 0.5f * Mathf.Sin((float)_atmos_t * 6.0f + eseed * 3.0f));
			DrawCircle(new Vector2(ex, ey), 2.0f + i % 3, new Color(1.0f, 0.56f, 0.22f, 0.5f * fade * eflicker));
		}
	}

	protected void _draw_box(Rect2 rect, Color fill, Color border)
	{
		// Large surfaces become textured plates; bars and chips stay flat.
		if (rect.Size.X >= 96.0f && rect.Size.Y >= 44.0f && TEX_PANEL != null)
			_nine_slice(TEX_PANEL, rect, 18.0f);
		else
			DrawRect(rect, fill, true);
		DrawRect(rect, border, false, 1);
	}

	protected void _draw_button(Rect2 rect, string label, bool primary)
	{
		_draw_box(rect, primary ? new Color("544934") : new Color("26363a"), WithAlpha(GOLD, 0.85f));
		_text(SERIF_BOLD, label, new Rect2(rect.Position.X, rect.Position.Y + (rect.Size.Y - 22) / 2, rect.Size.X, 26), 15, INK, HorizontalAlignment.Center);
	}

	protected void _game_click(Vector2 pos)
	{
		if (new Rect2(0, 0, 135, 105).HasPoint(pos))
		{
			if (modal == "battle" && battle_reward_pending)
			{
				notice = "Reward not saved. Retry before leaving.";
				return;
			}
			if (modal == "battle")
				_open_campaign();
			else
				_set_modal("");
			notice = "";
			return;
		}
		if (modal == "deck")
		{
			for (var i = 0; i < GAME_STATE.UNITS.Count; i++)
			{
				var rect = new Rect2(40 + (i % 2) * 325, 409 + i / 2 * 120, 315, 106);
				if (rect.HasPoint(pos))
				{
					var unit_id = str(GAME_STATE.UNITS[i]["id"]);
					if (!game.toggle_unit(unit_id))
						notice = game.last_save_ok ? "Remove a unit before adding another." : "Could not save; lineup unchanged.";
					else
					{
						notice = game.last_save_ok ? "Lineup saved." : "Could not save lineup on this device.";
						var tint = game.selected.Contains(unit_id) ? TEAL : new Color("b9c7c1");
						_hub_feedback_ping(rect.GetCenter(), tint, 112.0f);
					}
					return;
				}
			}
			if (new Rect2(140, 1154, 440, 68).HasPoint(pos))
			{
				_open_campaign();
				notice = "";
			}
		}
		else if (modal == "campaign")
		{
			if (new Rect2(140, 1154, 440, 68).HasPoint(pos))
			{
				_set_modal("deck");
				notice = "";
				return;
			}
			if (new Rect2(42, 895, 180, 48).HasPoint(pos))
			{
				campaign_page = Math.Max(0, campaign_page - 1);
				return;
			}
			if (new Rect2(498, 895, 180, 48).HasPoint(pos))
			{
				campaign_page = Math.Min(Mathf.CeilToInt((float)GAME_STATE.STAGES.Count / STAGES_PER_PAGE) - 1, campaign_page + 1);
				return;
			}
			for (var slot = 0; slot < STAGES_PER_PAGE; slot++)
			{
				var i = campaign_page * STAGES_PER_PAGE + slot;
				if (i >= GAME_STATE.STAGES.Count)
					break;
				var card_rect = _campaign_card_rect(i);
				if (!card_rect.HasPoint(pos))
					continue;
				if (!game.campaign_stage_unlocked(i))
				{
					notice = "Clear a connected route first.";
					return;
				}
				var kind = game.campaign_stage_kind(i);
				if (kind == "event")
				{
					if (game.campaign_stage_cleared(i))
					{
						notice = "This event has already been resolved.";
						return;
					}
					var aid_rect = new Rect2(card_rect.Position.X + 300, card_rect.Position.Y + 116, 160, 32);
					var toll_rect = new Rect2(card_rect.Position.X + 470, card_rect.Position.Y + 116, 154, 32);
					var choice = aid_rect.HasPoint(pos) ? "aid" : (toll_rect.HasPoint(pos) ? "toll" : "");
					if (choice == "")
					{
						notice = "Choose AID or COLLECT on the event card.";
						return;
					}
					var event_result = game.resolve_campaign_node(i, choice);
					if (event_result.GetValueOrDefault("ok", false).AsBool())
					{
						var reward = event_result.GetValueOrDefault("reward", 0).AsInt32();
						notice = $"Event resolved. +{reward} coins.";
						_hub_campaign_reward(reward, i);
						_focus_campaign_frontier();
					}
					else
						notice = str(event_result.GetValueOrDefault("error", "Could not resolve the event."));
					return;
				}
				if (game.campaign_stage_is_battle(i))
				{
					if (!game.deck_ready())
						notice = "Select eight units in your deck first.";
					else if (battle.start(game, i))
					{
						stage_index = i;
						_reset_battle_reward();
						_set_modal("battle");
						notice = "";
					}
					else
						notice = "This battle cannot be entered yet.";
					return;
				}
				var route_result = game.resolve_campaign_node(i);
				if (route_result.GetValueOrDefault("ok", false).AsBool())
				{
					var reward = route_result.GetValueOrDefault("reward", 0).AsInt32();
					notice = $"Route resolved. +{reward} coins.";
					_hub_campaign_reward(reward, i);
					_focus_campaign_frontier();
				}
				else
					notice = str(route_result.GetValueOrDefault("error", "Could not resolve this route."));
				return;
			}
		}
		else if (modal == "inventory")
			_inventory_click(pos);
		else if (modal == "battle" && new Rect2(140, 1101, 440, 75).HasPoint(pos))
		{
			if (battle.result == "")
			{
				// Portrait fallback: auto-pick the first card of each side.
				var p_slots = battle.alive_player_slots();
				var e_slots = battle.alive_enemy_slots();
				if (p_slots.Count == 0 || e_slots.Count == 0)
					return;
				battle.select_player(p_slots[0].AsInt32());
				battle.attack_target(e_slots[0].AsInt32());
				attack_flash = 0.6;
				if (battle.result == "victory")
					_claim_battle_reward();
			}
			else if (battle_reward_pending)
				_claim_battle_reward();
			else
			{
				_open_campaign();
				notice = battle.result == "victory" ? $"+{battle_reward} coins earned." : "Your deck can try again.";
				if (!game.last_save_ok)
					notice = "Could not save progress on this device.";
			}
		}
	}

	// One reward attempt per resolved battle; failed saves can be retried safely.
	protected void _reset_battle_reward()
	{
		battle_reward = 0;
		battle_reward_claimed = false;
		battle_reward_pending = false;
		battle_reward_gems = 0;
		battle_dungeon_artifact = "";
	}

	protected bool _claim_battle_reward()
	{
		if (battle.result != "victory")
			return false;
		if (battle_reward_claimed)
			return true;
		if (battle_dungeon_id != "")
			_claim_dungeon_reward();
		else if (battle_arena_tier >= 0)
			_claim_arena_reward();
		else
			_claim_campaign_reward();
		if (battle_reward_claimed)
			_hub_battle_reward_feedback();
		return battle_reward_claimed;
	}

	protected void _claim_dungeon_reward()
	{
		var receipt = game.claim_dungeon_victory(battle_dungeon_id, battle_dungeon_floor);
		if (!receipt.GetValueOrDefault("ok", false).AsBool())
		{
			battle_reward_pending = true;
			notice = str(receipt.GetValueOrDefault("error", "Dungeon reward could not be saved."));
			return;
		}
		battle_reward = receipt.GetValueOrDefault("coins", 0).AsInt32();
		battle_reward_gems = receipt.GetValueOrDefault("gems", 0).AsInt32();
		battle_dungeon_artifact = str(receipt.GetValueOrDefault("artifact", ""));
		battle_reward_claimed = true;
		battle_reward_pending = false;
		notice = "";
	}

	protected void _claim_arena_reward()
	{
		// Exhibition purses pay in coins only; stage progress and stars stay untouched.
		var purse = GAME_STATE.ARENA_BOUTS[battle_arena_tier]["purse"].AsInt32();
		if (!game.award_coins(purse))
		{
			battle_reward_pending = true;
			notice = "Reward not saved. Retry or restore your save.";
			return;
		}
		battle_reward = purse;
		battle_reward_claimed = true;
		battle_reward_pending = false;
		notice = "";
	}

	protected void _claim_campaign_reward()
	{
		var survivors = battle.player_alive_total();
		var reward = game.mark_stage_won(stage_index, survivors);
		if (!game.last_save_ok)
		{
			battle_reward_pending = true;
			notice = "Reward not saved. Retry or restore your save.";
			return;
		}
		battle_reward = reward;
		battle_reward_claimed = true;
		battle_reward_pending = false;
		notice = "";
	}

	protected List<GdDictionary> _inventory_cards()
	{
		var cards = new List<GdDictionary> { GAME_STATE.HERO };
		foreach (var unit in game.all_units())
		{
			if (game.owned.ContainsKey(unit["id"]))
				cards.Add(unit);
		}
		return cards;
	}

	protected void _draw_inventory_screen()
	{
		var cards = _inventory_cards();
		var card = cards[inventory_card_index];
		var card_id = str(card["id"]);
		_text(SANS, "ARTIFACT COLLECTION", new Rect2(40, 132, 400, 22), 12, GOLD);
		_text(SERIF, "Equip your cards", new Rect2(40, 162, 550, 38), 26, INK);
		_text(SANS, "Three starter artifacts  ·  up to six per card", new Rect2(40, 208, 630, 24), 13, MUTED);
		_draw_box(new Rect2(40, 250, 640, 96), new Color("1b2e32"), WithAlpha(GOLD, 0.65f));
		_text(SANS, "‹", new Rect2(48, 271, 60, 40), 29, INK, HorizontalAlignment.Center);
		_text(SANS, "›", new Rect2(612, 271, 60, 40), 29, INK, HorizontalAlignment.Center);
		_text(SERIF_BOLD, str(card["name"]), new Rect2(115, 260, 490, 30), 19, INK, HorizontalAlignment.Center);
		_text(SANS, $"{game.modified_card(card)["strength"].AsInt32()} STRENGTH  ·  {game.equipped_count(card_id)} / 6 ARTIFACTS", new Rect2(115, 303, 490, 20), 12, GOLD, HorizontalAlignment.Center);
		_text(SANS, "SELECT A CARD WITH THE ARROWS", new Rect2(40, 361, 640, 20), 11, MUTED, HorizontalAlignment.Center);
		for (var i = 0; i < GAME_STATE.ARTIFACTS.Count; i++)
		{
			var item = GAME_STATE.ARTIFACTS[i];
			var id = str(item["id"]);
			var level = game.upgrades.GetValueOrDefault(id, 0).AsInt32();
			var owner = str(game.equipment.GetValueOrDefault(id, ""));
			var is_equipped = owner == card_id;
			var y = 405.0f + i * 192.0f;
			_draw_box(new Rect2(40, y, 640, 167), new Color("192a2f"), is_equipped ? WithAlpha(GOLD, 0.6f) : new Color("435456"));
			_text(SERIF_BOLD, $"{str(item["name"])}  +{level}", new Rect2(60, y + 16, 395, 28), 19, INK);
			var bonus = item["flat"].AsInt32() > 0 ? $"+{item["flat"].AsInt32() + level} Strength" : $"+{item["percent"].AsInt32() + 5 * level}% base Strength";
			_text(SANS, bonus, new Rect2(60, y + 51, 300, 20), 13, TEAL);
			var owner_label = owner == "" ? "Unequipped" : "Equipped: " + str(game.card_by_id(owner).GetValueOrDefault("name", "Unknown"));
			_text(SANS, owner_label, new Rect2(60, y + 78, 570, 20), 12, MUTED);
			_draw_button(new Rect2(60, y + 108, 270, 43), is_equipped ? "UNEQUIP" : "EQUIP", false);
			var cost = game.upgrade_cost(id);
			_draw_button(new Rect2(345, y + 108, 310, 43), cost < 0 ? "MAX LEVEL" : $"UPGRADE  ·  {cost} COINS", false);
		}
		_text(SANS, $"{game.coins} COINS", new Rect2(40, 1010, 640, 24), 15, GOLD, HorizontalAlignment.Center);
		if (notice != "")
			_text(SANS, notice, new Rect2(40, 1055, 640, 24), 13, MUTED, HorizontalAlignment.Center);
		_draw_button(new Rect2(140, 1154, 440, 68), "RETURN TO WORLD", false);
	}

	protected void _inventory_click(Vector2 pos)
	{
		var cards = _inventory_cards();
		if (new Rect2(40, 250, 70, 96).HasPoint(pos))
		{
			inventory_card_index = ((inventory_card_index - 1) % cards.Count + cards.Count) % cards.Count;
			notice = "";
			return;
		}
		if (new Rect2(610, 250, 70, 96).HasPoint(pos))
		{
			inventory_card_index = ((inventory_card_index + 1) % cards.Count + cards.Count) % cards.Count;
			notice = "";
			return;
		}
		for (var i = 0; i < GAME_STATE.ARTIFACTS.Count; i++)
		{
			var y = 405.0f + i * 192.0f;
			var id = str(GAME_STATE.ARTIFACTS[i]["id"]);
			if (new Rect2(60, y + 108, 270, 43).HasPoint(pos))
			{
				if (game.toggle_artifact(id, str(cards[inventory_card_index]["id"])))
					notice = game.last_save_ok ? "Equipment saved." : "Could not save on this device.";
				else
					notice = game.last_save_ok ? "This card has no free artifact slots." : "Could not save; equipment unchanged.";
				return;
			}
			if (new Rect2(345, y + 108, 310, 43).HasPoint(pos))
			{
				if (game.upgrade_artifact(id))
					notice = game.last_save_ok ? "Artifact upgraded." : "Could not save on this device.";
				else if (!game.last_save_ok)
					notice = "Could not save; upgrade unchanged.";
				else if (game.upgrade_cost(id) < 0)
					notice = "This artifact is at maximum level.";
				else
					notice = "Not enough coins. Win campaign stages to earn more.";
				return;
			}
		}
		if (new Rect2(140, 1154, 440, 68).HasPoint(pos))
		{
			_set_modal("");
			notice = "";
		}
	}
}
