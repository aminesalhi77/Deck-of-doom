#pragma once

#include <array>
#include <string>
#include <vector>

#include <godot_cpp/classes/check_button.hpp>
#include <godot_cpp/classes/color_rect.hpp>
#include <godot_cpp/classes/control.hpp>
#include <godot_cpp/classes/h_slider.hpp>
#include <godot_cpp/classes/label.hpp>
#include <godot_cpp/classes/panel.hpp>
#include <godot_cpp/classes/scroll_container.hpp>
#include <godot_cpp/classes/texture_rect.hpp>
#include <godot_cpp/core/class_db.hpp>

#include "core/battle.hpp"
#include "ui_layout.hpp"
#include "ui_widgets.hpp"

namespace godot {

struct CardView {
    Control *root = nullptr;
    TextureRect *backdrop = nullptr;
    ColorRect *tint = nullptr;
    TextureRect *frame = nullptr;
    DoomIcon *icon = nullptr;
    Label *name = nullptr;
    Label *attack = nullptr;
    Label *health = nullptr;
    Label *terrain = nullptr;
    Label *rarity = nullptr;
    DoomRarityFx *rarity_fx = nullptr;
    DoomButton *hit = nullptr;
};

class DoomApp : public Control {
    GDCLASS(DoomApp, Control)

public:
    enum Screen { HOME, CAMPAIGN, DECK, SHOP, SETTINGS, BATTLE, SCREEN_COUNT };

private:
    std::array<Control *, SCREEN_COUNT> screens{};
    std::array<DoomButton *, 5> nav_buttons{};
    std::array<ColorRect *, 5> nav_markers{};
    std::array<DoomButton *, ui_layout::CAMPAIGN_STAGE_COUNT> campaign_nodes{};
    std::array<DoomIcon *, ui_layout::CAMPAIGN_STAGE_COUNT> campaign_locks{};
    std::array<DoomButton *, 3> shop_tabs{};
    std::array<CardView, deck::BOARD_SIZE> deck_cards{};
    std::array<CardView, deck::BOARD_SIZE> player_cards{};
    std::array<CardView, deck::BOARD_SIZE> enemy_cards{};
    std::array<CardView, 4> hero_cards{};
    std::array<CardView, deck::BOARD_SIZE> unit_cards{};
    std::array<int, deck::BOARD_SIZE> evolution_choices{};
    std::array<deck::Unit, deck::BOARD_SIZE> collection{};
    std::array<deck::Unit, 4> hero_collection{};
    std::vector<DoomRarityFx *> rarity_effects;
    Control *canvas = nullptr;
    Vector2 canvas_offset;
    Vector2 last_root_size;
    bool desktop_layout = false;
    bool layout_initialized = false;
    int requested_layout = -1;
    TextureRect *background = nullptr;
    TextureRect *vignette = nullptr;
    ColorRect *shade = nullptr;
    DoomAtmosphere *atmosphere = nullptr;
    DoomAtmosphere *campaign_atmosphere = nullptr;
    DoomFx *fx = nullptr;
    Control *currency_bar = nullptr;
    Control *nav = nullptr;
    Panel *toast_panel = nullptr;
    Label *toast_label = nullptr;
    Label *gold_label = nullptr;
    Label *gem_label = nullptr;
    Label *campaign_detail = nullptr;
    Label *deck_detail = nullptr;
    Label *evolution_label = nullptr;
    Label *deck_tab_label = nullptr;
    Label *turn_label = nullptr;
    Label *battle_status = nullptr;
    Label *player_hp = nullptr;
    Label *enemy_hp = nullptr;
    HSlider *master_slider = nullptr;
    HSlider *music_slider = nullptr;
    HSlider *sfx_slider = nullptr;
    CheckButton *vfx_toggle = nullptr;
    CheckButton *shake_toggle = nullptr;
    CheckButton *reduced_toggle = nullptr;
    CheckButton *fullscreen_toggle = nullptr;
    ScrollContainer *campaign_scroll = nullptr;
    ScrollContainer *deck_scroll = nullptr;
    ScrollContainer *hero_scroll = nullptr;
    ScrollContainer *unit_scroll = nullptr;
    ScrollContainer *shop_scroll = nullptr;
    Control *campaign_content = nullptr;
    Control *deck_content = nullptr;
    Control *hero_section = nullptr;
    Control *unit_section = nullptr;
    Control *shop_content = nullptr;
    Control *shop_featured = nullptr;
    Control *shop_currency = nullptr;
    Control *shop_gifts = nullptr;
    DoomButton *vanguard_button = nullptr;
    DoomButton *hunter_button = nullptr;

    Screen current = HOME;
    deck::BattleState battle;
    int selected_campaign = 0;
    int campaign_unlocked = 3;
    int selected_card = 0;
    int selected_hero = 0;
    bool hero_selected = false;
    int deck_tab = 0;
    int shop_tab = 0;
    int campaign_focus_pending = -1;
    int gold = 1240;
    int gems = 80;
    bool daily_claimed = false;
    bool vfx = true;
    bool shake = true;
    bool reduced_motion = false;
    bool fullscreen = false;
    bool auto_battle = false;
    bool swap_mode = false;
    int swap_first = -1;
    int selected_player = -1;
    double master = 0.8;
    double music = 0.6;
    double sfx = 0.8;
    double toast_time = 0.0;
    double shake_time = 0.0;
    double shake_phase = 0.0;
    double auto_timer = 0.0;
    bool auto_attacked = false;

    DoomButton *make_button(Control *parent, const String &text, float x, float y, float w, float h, int action, bool ornate = true);
    DoomButton *make_circle(Control *parent, int icon, float x, float y, float size, int action, const Color &color);
    void make_header(Control *parent, const String &title, const String &subtitle);
    CardView make_card(Control *parent, int slot, bool enemy, int action, float x, float y, float w, float h, const deck::Unit &unit);
    void build_global();
    void build_nav();
    void build_toast();
    void build_main();
    void build_main_desktop();
    void build_campaign();
    void build_campaign_desktop();
    void build_campaign_map(Control *parent, float x, float y, float w, float h);
    void build_deck();
    void build_deck_desktop();
    void build_shop();
    void build_shop_desktop();
    void build_settings();
    void build_settings_desktop();
    void build_battle();
    void build_battle_desktop();
    void layout();
    void clear_screens();
    void refresh_currency();
    void refresh_deck();
    void refresh_battle();
    void refresh_campaign();
    void focus_campaign(int stage);
    void focus_deck_section(bool heroes);
    void focus_shop_section(int section);
    void show_screen(Screen screen);
    void show_toast(const String &text);
    void start_battle();
    void select_player(int slot);
    void attack_enemy(int slot);
    void finish_turn();
    void save_settings();
    void load_settings();
    void save_progress();
    void load_progress();
    void apply_audio();
    void apply_vfx();
    void smoke_test();

protected:
    static void _bind_methods();

public:
    DoomApp() = default;
    void _ready() override;
    void _process(double delta) override;
    void on_action(int action);
    void on_master(double value);
    void on_music(double value);
    void on_sfx(double value);
    void on_vfx(bool value);
    void on_shake(bool value);
    void on_reduced(bool value);
    void on_fullscreen(bool value);
};

} // namespace godot
