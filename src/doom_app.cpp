#include "doom_app.hpp"
#include "ui_helpers.hpp"

#include <godot_cpp/classes/audio_server.hpp>
#include <godot_cpp/classes/config_file.hpp>
#include <godot_cpp/classes/display_server.hpp>
#include <godot_cpp/classes/os.hpp>
#include <godot_cpp/classes/scene_tree.hpp>
#include <godot_cpp/classes/style_box_flat.hpp>
#include <godot_cpp/core/memory.hpp>
#include <godot_cpp/variant/utility_functions.hpp>

#include <algorithm>
#include <cmath>
#include <string>

using namespace godot;

static String currency(int value) {
    std::string text = std::to_string(value);
    for (int i = static_cast<int>(text.size()) - 3; i > 0; i -= 3) text.insert(i, ",");
    return String(text.c_str());
}

void DoomApp::_bind_methods() {
    ClassDB::bind_method(D_METHOD("on_action", "action"), &DoomApp::on_action);
    ClassDB::bind_method(D_METHOD("on_master", "value"), &DoomApp::on_master);
    ClassDB::bind_method(D_METHOD("on_music", "value"), &DoomApp::on_music);
    ClassDB::bind_method(D_METHOD("on_sfx", "value"), &DoomApp::on_sfx);
    ClassDB::bind_method(D_METHOD("on_vfx", "value"), &DoomApp::on_vfx);
    ClassDB::bind_method(D_METHOD("on_shake", "value"), &DoomApp::on_shake);
    ClassDB::bind_method(D_METHOD("on_reduced", "value"), &DoomApp::on_reduced);
    ClassDB::bind_method(D_METHOD("on_fullscreen", "value"), &DoomApp::on_fullscreen);
}

DoomButton *DoomApp::make_button(Control *parent, const String &text, float x, float y, float w, float h, int action, bool ornate) {
    DoomButton *button = ui::button(parent, text, x, y, w, h, action, ornate);
    button->connect("activated", callable_mp(this, &DoomApp::on_action));
    return button;
}

DoomButton *DoomApp::make_circle(Control *parent, int icon, float x, float y, float size, int action, const Color &color) {
    DoomButton *button = make_button(parent, "", x, y, size, size, action, false);
    button->set_circular(true);
    ui::icon(button, icon, size*0.25f, size*0.25f, size*0.5f, color);
    return button;
}

void DoomApp::_ready() {
    set_process(true);
    set_mouse_filter(Control::MOUSE_FILTER_IGNORE);
    evolution_choices.fill(-1);
    collection = battle.player();
    hero_collection = {{
        {100, "Ashen Hero", 0, 30, 30, false, 0, deck::Rarity::Legendary, true},
        {101, "Hero Slot 02", 0, 0, 0, false, 1, deck::Rarity::Epic, true},
        {102, "Hero Slot 03", 0, 0, 0, false, 2, deck::Rarity::Rare, true},
        {103, "Hero Slot 04", 0, 0, 0, false, 3, deck::Rarity::Uncommon, true},
    }};
    PackedStringArray args = OS::get_singleton()->get_cmdline_user_args();
    for (int i = 0; i < args.size(); ++i) {
        if (args[i] == "--portrait") requested_layout = 0;
        if (args[i] == "--desktop") requested_layout = 1;
    }
    build_global();
    layout();
    load_settings();
    load_progress();
    refresh_currency();
    refresh_deck();
    refresh_battle();
    show_screen(HOME);

    for (int i = 0; i < args.size(); ++i) {
        String arg = args[i];
        if (arg == "--smoke") { smoke_test(); return; }
        if (arg.begins_with("--screen=")) {
            String screen = arg.substr(9);
            if (screen == "campaign") show_screen(CAMPAIGN);
            if (screen == "deck") show_screen(DECK);
            if (screen == "shop") show_screen(SHOP);
            if (screen == "settings") show_screen(SETTINGS);
            if (screen == "battle") start_battle();
        }
    }
}

void DoomApp::_process(double delta) {
    if (canvas && get_size() != last_root_size) layout();
    if (campaign_focus_pending >= 0 && current == CAMPAIGN && campaign_scroll) {
        campaign_scroll->set_h_scroll(ui_layout::campaign_scroll_x(campaign_focus_pending, static_cast<int>(campaign_scroll->get_size().x)));
        campaign_scroll->set_v_scroll(ui_layout::campaign_scroll_y(campaign_focus_pending, static_cast<int>(campaign_scroll->get_size().y)));
        campaign_focus_pending = -1;
    }
    if (shake_time > 0) {
        shake_time -= delta;
        shake_phase += delta * 60.0;
        if (shake_time > 0 && canvas) canvas->set_position(canvas_offset + Vector2(std::sin(shake_phase * 2.0) * 3.0, std::cos(shake_phase * 3.0) * 2.0));
        else if (canvas) canvas->set_position(canvas_offset);
    }
    if (toast_time > 0) {
        toast_time -= delta;
        if (toast_time <= 0 && toast_panel) toast_panel->set_visible(false);
    }
    if (auto_battle && current == BATTLE && battle.outcome() == deck::Outcome::Ongoing) {
        auto_timer -= delta;
        if (auto_timer <= 0) {
            auto_timer = 0.8;
            int player = -1, enemy = -1;
            for (int i = 0; i < deck::BOARD_SIZE; ++i) if (battle.player()[i].alive() && !battle.acted(i)) { player = i; break; }
            for (int i = 0; i < deck::BOARD_SIZE; ++i) if (battle.enemy()[i].alive()) { enemy = i; break; }
            if (player >= 0 && enemy >= 0) { selected_player = player; attack_enemy(enemy); }
            else finish_turn();
        }
    }
}

void DoomApp::build_global() {
    background = ui::image(this, "res://assets/backgrounds/hub-world-desktop.webp", 0, 0, 1280, 720, true);
    ui::fill(background);
    shade = memnew(ColorRect);
    shade->set_color(Color(0.015f, 0.025f, 0.04f, 0.28f));
    ui::fill(shade);
    add_child(shade);
    vignette = ui::image(this, "res://assets/ui/vignette.png", 0, 0, 1280, 720);
    ui::fill(vignette);
    atmosphere = memnew(DoomAtmosphere);
    atmosphere->set_mode(3);
    ui::fill(atmosphere);
    add_child(atmosphere);

    canvas = memnew(Control);
    canvas->set_mouse_filter(Control::MOUSE_FILTER_IGNORE);
    ui::place(canvas, 0, 0, 1280, 720);
    add_child(canvas);

    currency_bar = memnew(Control);
    ui::place(currency_bar, 24, 24, 260, 48);
    currency_bar->set_z_index(12);
    currency_bar->set_mouse_filter(Control::MOUSE_FILTER_IGNORE);
    canvas->add_child(currency_bar);
    ui::panel(currency_bar, 0, 0, 126, 48, Color(0.02f,0.04f,0.06f,0.8f), ui::GOLD, 12, false);
    ui::icon(currency_bar, 8, 8, 8, 30, ui::GOLD);
    gold_label = ui::label(currency_bar, "1,240", 44, 0, 74, 48, 20, ui::TEXT, false, HORIZONTAL_ALIGNMENT_LEFT);
    ui::panel(currency_bar, 138, 0, 112, 48, Color(0.02f,0.04f,0.06f,0.8f), ui::CYAN, 12, false);
    ui::icon(currency_bar, 9, 146, 8, 30, ui::CYAN);
    gem_label = ui::label(currency_bar, "80", 182, 0, 58, 48, 20, ui::TEXT, false, HORIZONTAL_ALIGNMENT_LEFT);

    fx = memnew(DoomFx);
    ui::fill(fx);
    add_child(fx);
}

void DoomApp::clear_screens() {
    auto discard = [&](Control *node) { if (node) { canvas->remove_child(node); node->queue_free(); } };
    for (Control *screen : screens) discard(screen);
    discard(nav); discard(toast_panel);
    screens.fill(nullptr); nav_buttons.fill(nullptr); nav_markers.fill(nullptr);
    campaign_nodes.fill(nullptr); campaign_locks.fill(nullptr); shop_tabs.fill(nullptr);
    deck_cards.fill(CardView{}); player_cards.fill(CardView{}); enemy_cards.fill(CardView{});
    hero_cards.fill(CardView{}); unit_cards.fill(CardView{}); rarity_effects.clear();
    nav = nullptr; toast_panel = nullptr; toast_label = nullptr;
    campaign_scroll = nullptr; deck_scroll = nullptr; hero_scroll = nullptr; unit_scroll = nullptr; shop_scroll = nullptr;
    campaign_content = nullptr; deck_content = nullptr; hero_section = nullptr; unit_section = nullptr;
    shop_content = nullptr; shop_featured = nullptr; shop_currency = nullptr; shop_gifts = nullptr;
    campaign_detail = nullptr; deck_detail = nullptr; evolution_label = nullptr; deck_tab_label = nullptr;
    turn_label = nullptr; battle_status = nullptr; player_hp = nullptr; enemy_hp = nullptr;
    master_slider = nullptr; music_slider = nullptr; sfx_slider = nullptr;
    vfx_toggle = nullptr; shake_toggle = nullptr; reduced_toggle = nullptr; fullscreen_toggle = nullptr;
    vanguard_button = nullptr; hunter_button = nullptr; campaign_atmosphere = nullptr;
    campaign_focus_pending = -1; toast_time = 0;
}

void DoomApp::layout() {
    if (!canvas) return;
    Vector2 root_size = get_size();
    if (root_size.x < 1 || root_size.y < 1) root_size = get_viewport_rect().get_size();
    if (root_size.x < 1 || root_size.y < 1) root_size = Vector2(1280, 720);
    last_root_size = get_size();
    bool desired = requested_layout >= 0 ? requested_layout == 1 :
        (OS::get_singleton()->has_feature("android") ? false : root_size.x / root_size.y >= 1.15f);
    float base_w = desired ? ui_layout::DESKTOP_WIDTH : ui_layout::PORTRAIT_WIDTH;
    float base_h = desired ? ui_layout::DESKTOP_HEIGHT : ui_layout::PORTRAIT_HEIGHT;
    float scale = std::min(root_size.x / base_w, root_size.y / base_h);
    Vector2 logical(root_size.x / scale, root_size.y / scale);
    Vector2 old_canvas_size = canvas->get_size();
    canvas->set_scale(Vector2(scale, scale));
    canvas->set_position(canvas_offset);
    canvas->set_size(logical);
    if (layout_initialized && desktop_layout == desired && std::abs(old_canvas_size.x - logical.x) < 0.5f && std::abs(old_canvas_size.y - logical.y) < 0.5f) return;
    bool first = !layout_initialized;
    if (!first) clear_screens();
    desktop_layout = desired;
    layout_initialized = true;
    float portrait_x = (logical.x - ui_layout::PORTRAIT_WIDTH) * 0.5f;
    float portrait_y = (logical.y - ui_layout::PORTRAIT_HEIGHT) * 0.5f;
    for (int i = 0; i < SCREEN_COUNT; ++i) {
        Control *screen = memnew(Control);
        screen->set_mouse_filter(Control::MOUSE_FILTER_IGNORE);
        if (desktop_layout) ui::place(screen, 0, 0, logical.x, logical.y);
        else ui::place(screen, portrait_x, portrait_y, ui_layout::PORTRAIT_WIDTH, ui_layout::PORTRAIT_HEIGHT);
        canvas->add_child(screen);
        screens[i] = screen;
    }
    build_main(); build_campaign(); build_deck(); build_shop(); build_settings(); build_battle();
    build_nav(); build_toast();
    if (currency_bar) ui::place(currency_bar, desktop_layout ? logical.x - 284 : 24 + portrait_x, desktop_layout ? 15 : 24, 260, 48);
    if (master_slider) master_slider->set_value_no_signal(master * 100);
    if (music_slider) music_slider->set_value_no_signal(music * 100);
    if (sfx_slider) sfx_slider->set_value_no_signal(sfx * 100);
    if (vfx_toggle) vfx_toggle->set_pressed_no_signal(vfx);
    if (shake_toggle) shake_toggle->set_pressed_no_signal(shake);
    if (reduced_toggle) reduced_toggle->set_pressed_no_signal(reduced_motion);
    if (fullscreen_toggle) fullscreen_toggle->set_pressed_no_signal(fullscreen);
    if (!first) { refresh_deck(); refresh_battle(); show_screen(current); }
}

void DoomApp::build_nav() {
    Vector2 size = canvas->get_size();
    nav = memnew(Control);
    ui::place(nav, 0, desktop_layout ? 0 : size.y - 122, size.x, desktop_layout ? 78 : 122);
    nav->set_z_index(10);
    nav->set_mouse_filter(Control::MOUSE_FILTER_IGNORE);
    canvas->add_child(nav);
    ui::panel(nav, 0, 0, size.x, desktop_layout ? 78 : 122, Color(0.015f,0.025f,0.04f,0.95f), Color(0.45f,0.34f,0.18f,0.75f), 0, false);
    ui::divider(nav, 0, desktop_layout ? 76 : 0, size.x, ui::GOLD);
    const char *names[] = {"HOME", "CAMPAIGN", "DECK", "SHOP", "SETTINGS"};
    int icons[] = {0,3,4,5,6};
    if (desktop_layout) {
        ui::image(nav, "res://assets/ui/emblem-ashen.png", 28, 15, 48, 48);
        ui::label(nav, "DECK OF DOOM", 88, 12, 220, 30, 21, ui::GOLD, true, HORIZONTAL_ALIGNMENT_LEFT);
        ui::label(nav, "THE ASHEN COVENANT", 89, 43, 220, 20, 10, ui::MUTED, false, HORIZONTAL_ALIGNMENT_LEFT);
    }
    float start = desktop_layout ? std::max(320.0f, (size.x - 660.0f) * 0.5f) : (size.x - 720.0f) * 0.5f + 18.0f;
    for (int i=0;i<5;i++) {
        float x = start + i * (desktop_layout ? 132 : 140);
        DoomButton *button = make_button(nav, "", x, desktop_layout ? 8 : 14, desktop_layout ? 120 : 124, desktop_layout ? 60 : 92, i, false);
        button->set_flat(true);
        if (desktop_layout) {
            ui::icon(button, icons[i], 10, 15, 30, ui::GOLD);
            ui::label(button, names[i], 44, 13, 72, 34, 13, ui::TEXT, false, HORIZONTAL_ALIGNMENT_LEFT);
        } else {
            ui::icon(button, icons[i], 42, 10, 40, ui::GOLD);
            ui::label(button, names[i], 0, 56, 124, 26, 14, ui::TEXT, false, HORIZONTAL_ALIGNMENT_CENTER);
        }
        nav_buttons[i] = button;
        ColorRect *marker = memnew(ColorRect);
        marker->set_color(ui::GOLD);
        marker->set_mouse_filter(Control::MOUSE_FILTER_IGNORE);
        ui::place(marker, x + (desktop_layout ? 8 : 6), desktop_layout ? 70 : 0, desktop_layout ? 104 : 112, 4);
        nav->add_child(marker);
        nav_markers[i] = marker;
    }
}

void DoomApp::build_toast() {
    Vector2 size = canvas->get_size();
    float width = desktop_layout ? 600 : 580;
    float x = (size.x - width) * 0.5f;
    float y = desktop_layout ? size.y - 110 : size.y - 196;
    toast_panel = ui::panel(canvas, x, y, width, 70, Color(0.025f,0.06f,0.08f,0.96f), ui::CYAN, 14, false);
    toast_panel->set_z_index(30);
    toast_panel->set_visible(false);
    toast_label = ui::label(toast_panel, "", 16, 0, width - 32, 70, 20, ui::TEXT, false, HORIZONTAL_ALIGNMENT_CENTER);
}

void DoomApp::make_header(Control *parent, const String &title, const String &subtitle) {
    if (desktop_layout) {
        DoomButton *back = make_button(parent, "", 32, 98, 58, 58, 0, false); ui::icon(back, 7, 13, 13, 32, ui::GOLD);
        ui::label(parent, title, 110, 94, 520, 48, 36, ui::GOLD, true, HORIZONTAL_ALIGNMENT_LEFT);
        ui::label(parent, subtitle, 112, 143, 520, 24, 13, ui::MUTED, false, HORIZONTAL_ALIGNMENT_LEFT);
        return;
    }
    DoomButton *back = make_button(parent, "", 24, 92, 64, 64, 0, false); ui::icon(back, 7, 14, 14, 36, ui::GOLD);
    ui::label(parent, title, 108, 88, 504, 52, 38, ui::GOLD, true, HORIZONTAL_ALIGNMENT_CENTER);
    ui::label(parent, subtitle, 108, 142, 504, 30, 15, ui::MUTED, false, HORIZONTAL_ALIGNMENT_CENTER);
}

void DoomApp::show_screen(Screen screen) {
    current = screen;
    for (int i=0;i<SCREEN_COUNT;i++) if (screens[i]) screens[i]->set_visible(i == screen);
    if (nav) nav->set_visible(screen != BATTLE);
    if (currency_bar) currency_bar->set_visible(screen != BATTLE);
    if (background) {
        String path = screen == HOME ? (desktop_layout ? "res://assets/backgrounds/hub-world-desktop.webp" : "res://assets/backgrounds/hub-world.webp") :
            (desktop_layout && screen != BATTLE ? "res://assets/backgrounds/hub-world-desktop.webp" : "res://assets/backgrounds/arena.webp");
        background->set_texture(ui::texture(path));
    }
    if (shade) shade->set_color(Color(0.015f,0.025f,0.04f, screen == HOME ? 0.22f : (screen == BATTLE ? 0.62f : 0.76f)));
    if (vignette) vignette->set_visible(screen == HOME);
    if (atmosphere) atmosphere->set_mode(screen == HOME ? (desktop_layout ? 3 : 0) : (screen == CAMPAIGN ? 1 : 2));
    if (campaign_atmosphere) campaign_atmosphere->set_enabled(vfx && !reduced_motion && screen == CAMPAIGN);
    apply_vfx();
    for (int i=0;i<5;i++) {
        if (nav_buttons[i]) nav_buttons[i]->set_modulate(i == screen ? Color(1,1,1,1) : Color(0.65f,0.7f,0.75f,1));
        if (nav_markers[i]) nav_markers[i]->set_visible(i == screen);
    }
    if (screen == DECK) refresh_deck();
    if (screen == BATTLE) refresh_battle();
    if (screen == CAMPAIGN) { refresh_campaign(); focus_campaign(selected_campaign); }
}

void DoomApp::show_toast(const String &text) {
    if (!toast_panel || !toast_label) return;
    toast_label->set_text(text);
    toast_panel->set_visible(true);
    toast_time = 2.6;
}

void DoomApp::refresh_currency() {
    if (gold_label) gold_label->set_text(currency(gold));
    if (gem_label) gem_label->set_text(currency(gems));
}

void DoomApp::start_battle() {
    battle.reset();
    for (int i=0;i<deck::BOARD_SIZE;i++) if (evolution_choices[i] >= 0) battle.evolve(i, evolution_choices[i]);
    selected_player = -1;
    swap_first = -1;
    swap_mode = false;
    auto_attacked = false;
    auto_timer = 0.8;
    refresh_battle();
    show_screen(BATTLE);
    show_toast("Select an ally, then an enemy to attack.");
}

void DoomApp::select_player(int slot) {
    if (!battle.player()[slot].alive()) return;
    if (swap_mode) {
        if (swap_first < 0) { swap_first = slot; show_toast("Choose a second ally to swap."); }
        else if (battle.swap(swap_first, slot)) { swap_mode = false; swap_first = -1; refresh_battle(); show_toast("Formation swapped."); }
        else show_toast("Swap unavailable or invalid target.");
        return;
    }
    selected_player = slot;
    refresh_battle();
    if (battle_status) battle_status->set_text(String(battle.player()[slot].name.c_str()) + " selected");
}

void DoomApp::attack_enemy(int slot) {
    if (selected_player < 0) { show_toast("Select one of your cards first."); return; }
    if (!battle.can_attack(selected_player, slot)) { show_toast("That target is not available."); return; }
    Vector2 from = player_cards[selected_player].root->get_global_position() + player_cards[selected_player].root->get_size() * 0.5f;
    Vector2 to = enemy_cards[slot].root->get_global_position() + enemy_cards[slot].root->get_size() * 0.5f;
    bool success = battle.attack(selected_player, slot);
    if (success && vfx && !reduced_motion) fx->play(from, to, ui::CYAN);
    if (success && shake && !reduced_motion) shake_time = 0.18;
    refresh_battle();
    if (battle.outcome() == deck::Outcome::Victory) {
        gold += 150;
        campaign_unlocked = std::min(ui_layout::CAMPAIGN_STAGE_COUNT, std::max(campaign_unlocked, selected_campaign + 2));
        save_progress(); refresh_currency();
        show_toast("Victory! +150 gold. Next stage unlocked.");
    } else if (battle.outcome() == deck::Outcome::Defeat) show_toast("Defeat. Try a different formation.");
}

void DoomApp::finish_turn() {
    if (!battle.end_turn()) return;
    selected_player = -1;
    refresh_battle();
    if (battle.outcome() == deck::Outcome::Defeat) show_toast("Defeat. Rebuild your formation.");
    else show_toast("Enemy turn resolved. Your turn.");
}

void DoomApp::focus_campaign(int stage) {
    if (!campaign_scroll || stage < 0 || stage >= ui_layout::CAMPAIGN_STAGE_COUNT) return;
    campaign_focus_pending = stage;
    campaign_scroll->set_h_scroll(ui_layout::campaign_scroll_x(stage, static_cast<int>(campaign_scroll->get_size().x)));
    campaign_scroll->set_v_scroll(ui_layout::campaign_scroll_y(stage, static_cast<int>(campaign_scroll->get_size().y)));
}

void DoomApp::focus_deck_section(bool heroes) {
    if (!deck_scroll) return;
    Control *target = heroes ? hero_section : unit_section;
    if (target) deck_scroll->set_v_scroll(static_cast<int>(target->get_position().y));
}

void DoomApp::focus_shop_section(int section) {
    if (!shop_scroll) return;
    Control *target = section == 0 ? shop_featured : (section == 1 ? shop_currency : shop_gifts);
    if (target) shop_scroll->set_v_scroll(static_cast<int>(target->get_position().y));
}

void DoomApp::on_action(int action) {
    if (action >= 0 && action <= 5) { if (action == 5) start_battle(); else show_screen(static_cast<Screen>(action)); return; }
    if (action >= 100 && action < 100 + ui_layout::CAMPAIGN_STAGE_COUNT) {
        int node = action - 100;
        if (node >= campaign_unlocked) { show_toast("Complete the previous stage to unlock this route."); return; }
        selected_campaign = node; refresh_campaign(); focus_campaign(node); save_progress(); return;
    }
    if (action >= 120 && action < 120 + ui_layout::CAMPAIGN_BIOME_COUNT) {
        int biome = action - 120;
        focus_campaign(ui_layout::biomes[biome].first_stage);
        show_toast(String(ui_layout::biomes[biome].name) + " • scroll to explore"); return;
    }
    if (action == 150) { if (selected_campaign < campaign_unlocked) start_battle(); return; }
    if (action == 200 || action == 201) {
        deck_tab = action - 200;
        if (deck_tab == 0 && deck_scroll) deck_scroll->set_v_scroll(0);
        if (deck_tab == 1) focus_deck_section(true);
        refresh_deck(); return;
    }
    if (action == 202 || action == 203) { deck_tab = 1; focus_deck_section(action == 202); refresh_deck(); return; }
    if (action >= 300 && action < 300 + deck::BOARD_SIZE) { hero_selected = false; selected_card = action - 300; refresh_deck(); return; }
    if (action >= 320 && action < 324) { hero_selected = true; selected_hero = action - 320; refresh_deck(); if (selected_hero > 0) show_toast("Hero placeholder • artwork is deferred."); return; }
    if (action >= 330 && action < 330 + deck::BOARD_SIZE) { hero_selected = false; selected_card = action - 330; refresh_deck(); return; }
    if (action == 400 || action == 401) {
        if (hero_selected) { show_toast("Evolution is available for units in this prototype."); return; }
        evolution_choices[selected_card] = action - 400;
        refresh_deck(); save_progress(); show_toast(action == 400 ? "Vanguard path selected." : "Hunter path selected.");
        if (vfx && !reduced_motion && fx && deck_detail) fx->burst(deck_detail->get_global_position() + deck_detail->get_size() * 0.5f, ui::CYAN);
        return;
    }
    if (action == 450) { save_progress(); show_toast("Loadout saved."); return; }
    if (action == 500) { if (gold >= 300) { gold -= 300; show_toast("Ashen Cache opened: +3 card fragments."); } else show_toast("Not enough gold."); refresh_currency(); save_progress(); return; }
    if (action == 501) { if (gems >= 40) { gems -= 40; show_toast("Rune Bundle claimed: +2 rune shards."); } else show_toast("Not enough gems."); refresh_currency(); save_progress(); return; }
    if (action == 502) { if (!daily_claimed) { gold += 100; daily_claimed = true; show_toast("Daily gift claimed: +100 gold."); refresh_currency(); save_progress(); } else show_toast("Daily gift already claimed."); return; }
    if (action == 503) { if (gems >= 20) { gems -= 20; gold += 200; show_toast("Gold pouch claimed: +200 gold."); } else show_toast("Not enough gems."); refresh_currency(); save_progress(); return; }
    if (action == 504) { if (gold >= 150) { gold -= 150; show_toast("Supply crate opened: +1 prototype fragment."); } else show_toast("Not enough gold."); refresh_currency(); save_progress(); return; }
    if (action == 505) { show_toast("Weekly offers are not available in this prototype."); return; }
    if (action >= 510 && action <= 512) { shop_tab = action - 510; focus_shop_section(shop_tab); for (int i=0;i<3;i++) if (shop_tabs[i]) shop_tabs[i]->set_modulate(i == shop_tab ? Color(1,1,1,1) : Color(0.68f,0.74f,0.8f,1)); return; }
    if (action == 600) {
        master=0.8; music=0.6; sfx=0.8; vfx=true; shake=true; reduced_motion=false; fullscreen=false;
        if (master_slider) master_slider->set_value_no_signal(80);
        if (music_slider) music_slider->set_value_no_signal(60);
        if (sfx_slider) sfx_slider->set_value_no_signal(80);
        if (vfx_toggle) vfx_toggle->set_pressed_no_signal(true);
        if (shake_toggle) shake_toggle->set_pressed_no_signal(true);
        if (reduced_toggle) reduced_toggle->set_pressed_no_signal(false);
        if (fullscreen_toggle) fullscreen_toggle->set_pressed_no_signal(false);
        DisplayServer::get_singleton()->window_set_mode(DisplayServer::WINDOW_MODE_WINDOWED);
        apply_audio(); apply_vfx(); save_settings(); show_toast("Settings reset to defaults."); return;
    }
    if (action == 700) { finish_turn(); return; }
    if (action == 701) { swap_mode = !swap_mode; swap_first = -1; show_toast(swap_mode ? "Select two allies to swap." : "Swap mode off."); return; }
    if (action == 702) { auto_battle = !auto_battle; auto_timer = 0.8; auto_attacked = false; show_toast(auto_battle ? "Auto battle enabled." : "Auto battle disabled."); return; }
    if (action == 703) { start_battle(); return; }
    if (action >= 1000 && action < 1000 + deck::BOARD_SIZE) { select_player(action-1000); return; }
    if (action >= 1100 && action < 1100 + deck::BOARD_SIZE) { attack_enemy(action-1100); return; }
}

void DoomApp::on_master(double value) { master = value / 100.0; apply_audio(); save_settings(); }
void DoomApp::on_music(double value) { music = value / 100.0; apply_audio(); save_settings(); }
void DoomApp::on_sfx(double value) { sfx = value / 100.0; apply_audio(); save_settings(); }
void DoomApp::on_vfx(bool value) { vfx=value; apply_vfx(); save_settings(); }
void DoomApp::on_shake(bool value) { shake=value; if (!shake) { shake_time=0; if (canvas) canvas->set_position(canvas_offset); } save_settings(); }
void DoomApp::on_reduced(bool value) { reduced_motion=value; if (reduced_motion) { shake_time=0; if (canvas) canvas->set_position(canvas_offset); } apply_vfx(); save_settings(); }
void DoomApp::on_fullscreen(bool value) { fullscreen=value; DisplayServer::get_singleton()->window_set_mode(value ? DisplayServer::WINDOW_MODE_FULLSCREEN : DisplayServer::WINDOW_MODE_WINDOWED); save_settings(); }

void DoomApp::apply_audio() {
    AudioServer *audio = AudioServer::get_singleton();
    auto db = [](double value) { return value <= 0.001 ? -80.0 : 20.0 * std::log10(value); };
    if (audio->get_bus_count() > 0) audio->set_bus_volume_db(0, db(master));
    if (audio->get_bus_count() > 1) audio->set_bus_volume_db(1, db(music));
    if (audio->get_bus_count() > 2) audio->set_bus_volume_db(2, db(sfx));
}

void DoomApp::apply_vfx() {
    bool enabled = vfx && !reduced_motion;
    if (atmosphere) atmosphere->set_enabled(enabled && (current == HOME || current == CAMPAIGN || current == BATTLE));
    if (campaign_atmosphere) campaign_atmosphere->set_enabled(enabled && current == CAMPAIGN);
    for (DoomRarityFx *effect : rarity_effects) if (effect) effect->set_enabled(enabled);
    if (!enabled && fx) fx->stop();
}

void DoomApp::save_settings() {
    Ref<ConfigFile> cfg; cfg.instantiate();
    cfg->set_value("audio", "master", master); cfg->set_value("audio", "music", music); cfg->set_value("audio", "sfx", sfx);
    cfg->set_value("visual", "vfx", vfx); cfg->set_value("visual", "shake", shake); cfg->set_value("visual", "reduced_motion", reduced_motion); cfg->set_value("visual", "fullscreen", fullscreen);
    cfg->save("user://settings.cfg");
}

void DoomApp::load_settings() {
    Ref<ConfigFile> cfg; cfg.instantiate();
    if (cfg->load("user://settings.cfg") == OK) {
        master = static_cast<double>(cfg->get_value("audio", "master", master));
        music = static_cast<double>(cfg->get_value("audio", "music", music));
        sfx = static_cast<double>(cfg->get_value("audio", "sfx", sfx));
        vfx = static_cast<bool>(cfg->get_value("visual", "vfx", vfx));
        shake = static_cast<bool>(cfg->get_value("visual", "shake", shake));
        reduced_motion = static_cast<bool>(cfg->get_value("visual", "reduced_motion", reduced_motion));
        fullscreen = static_cast<bool>(cfg->get_value("visual", "fullscreen", fullscreen));
    }
    if (master_slider) master_slider->set_value_no_signal(master*100);
    if (music_slider) music_slider->set_value_no_signal(music*100);
    if (sfx_slider) sfx_slider->set_value_no_signal(sfx*100);
    if (vfx_toggle) vfx_toggle->set_pressed_no_signal(vfx);
    if (shake_toggle) shake_toggle->set_pressed_no_signal(shake);
    if (reduced_toggle) reduced_toggle->set_pressed_no_signal(reduced_motion);
    if (fullscreen_toggle) fullscreen_toggle->set_pressed_no_signal(fullscreen);
    if (fullscreen) DisplayServer::get_singleton()->window_set_mode(DisplayServer::WINDOW_MODE_FULLSCREEN);
    apply_audio(); apply_vfx();
}

void DoomApp::save_progress() {
    Ref<ConfigFile> cfg; cfg.instantiate();
    cfg->set_value("wallet", "gold", gold); cfg->set_value("wallet", "gems", gems); cfg->set_value("wallet", "daily_claimed", daily_claimed);
    cfg->set_value("campaign", "unlocked", campaign_unlocked); cfg->set_value("campaign", "selected", selected_campaign);
    for (int i=0;i<deck::BOARD_SIZE;i++) cfg->set_value("evolution", String::num_int64(i), evolution_choices[i]);
    cfg->save("user://progress.cfg");
}

void DoomApp::load_progress() {
    Ref<ConfigFile> cfg; cfg.instantiate();
    if (cfg->load("user://progress.cfg") != OK) return;
    gold = static_cast<int>(cfg->get_value("wallet", "gold", gold));
    gems = static_cast<int>(cfg->get_value("wallet", "gems", gems));
    daily_claimed = static_cast<bool>(cfg->get_value("wallet", "daily_claimed", daily_claimed));
    campaign_unlocked = std::clamp(static_cast<int>(cfg->get_value("campaign", "unlocked", campaign_unlocked)), 1, ui_layout::CAMPAIGN_STAGE_COUNT);
    selected_campaign = std::clamp(static_cast<int>(cfg->get_value("campaign", "selected", selected_campaign)), 0, campaign_unlocked-1);
    for (int i=0;i<deck::BOARD_SIZE;i++) evolution_choices[i] = static_cast<int>(cfg->get_value("evolution", String::num_int64(i), evolution_choices[i]));
}

void DoomApp::smoke_test() {
    for (int i=0;i<SCREEN_COUNT;i++) if (!screens[i]) { UtilityFunctions::printerr("UI_SMOKE_FAILED"); get_tree()->quit(1); return; }
    if (!campaign_scroll || !deck_scroll || !hero_scroll || !unit_scroll || !shop_scroll) { UtilityFunctions::printerr("UI_SCROLL_FAILED"); get_tree()->quit(1); return; }
    if (desktop_layout && (campaign_scroll->get_size().x <= ui_layout::CAMPAIGN_VIEW_WIDTH || !background || !background->get_texture().is_valid())) { UtilityFunctions::printerr("UI_DESKTOP_CONTENT_FAILED"); get_tree()->quit(1); return; }
    if (!desktop_layout && campaign_scroll->get_size().x != ui_layout::CAMPAIGN_VIEW_WIDTH) { UtilityFunctions::printerr("UI_PORTRAIT_CONTENT_FAILED"); get_tree()->quit(1); return; }
    if (rarity_effects.empty() || !hero_cards[0].frame || !hero_cards[0].frame->get_texture().is_valid() || !unit_cards[4].frame || !unit_cards[4].frame->get_texture().is_valid()) { UtilityFunctions::printerr("UI_RARITY_ASSET_FAILED"); get_tree()->quit(1); return; }
    for (DoomButton *node : campaign_nodes) if (!node) { UtilityFunctions::printerr("UI_CAMPAIGN_NODE_FAILED"); get_tree()->quit(1); return; }
    for (int i=0;i<5;i++) { on_action(i); if (current != static_cast<Screen>(i)) { UtilityFunctions::printerr("UI_NAV_FAILED"); get_tree()->quit(1); return; } }
    on_action(1); on_action(100); if (selected_campaign != 0) { UtilityFunctions::printerr("UI_CAMPAIGN_FAILED"); get_tree()->quit(1); return; }
    on_action(2); on_action(201); on_action(202); on_action(203); on_action(320); if (!hero_selected) { UtilityFunctions::printerr("UI_HERO_FAILED"); get_tree()->quit(1); return; }
    on_action(330); if (hero_selected || selected_card != 0) { UtilityFunctions::printerr("UI_UNIT_FAILED"); get_tree()->quit(1); return; }
    on_action(3); on_action(510); on_action(511); on_action(512); if (shop_tab != 2) { UtilityFunctions::printerr("UI_SHOP_FAILED"); get_tree()->quit(1); return; }
    start_battle();
    if (current != BATTLE) { UtilityFunctions::printerr("UI_BATTLE_FAILED"); get_tree()->quit(1); return; }
    on_action(0);
    int original_layout = requested_layout;
    bool original_desktop = desktop_layout;
    requested_layout = original_desktop ? 0 : 1;
    layout();
    if (desktop_layout == original_desktop || !campaign_scroll || !hero_scroll || !unit_scroll || !shop_scroll) { UtilityFunctions::printerr("UI_RESIZE_FAILED"); get_tree()->quit(1); return; }
    requested_layout = original_layout;
    layout();
    if (desktop_layout != original_desktop || current != HOME) { UtilityFunctions::printerr("UI_RESIZE_RESTORE_FAILED"); get_tree()->quit(1); return; }
    UtilityFunctions::print(desktop_layout ? "UI_SMOKE_OK: desktop layout, 6 screens, scrollable campaign/deck/shop and rarity UI verified" : "UI_SMOKE_OK: portrait layout, 6 screens, scrollable campaign/deck/shop and rarity UI verified");
    get_tree()->quit(0);
}
