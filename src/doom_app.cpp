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
    build_global();
    for (int i = 0; i < SCREEN_COUNT; ++i) {
        Control *screen = memnew(Control);
        ui::fill(screen);
        add_child(screen);
        screens[i] = screen;
    }
    build_main();
    build_campaign();
    build_deck();
    build_shop();
    build_settings();
    build_battle();
    build_nav();
    build_toast();
    load_settings();
    load_progress();
    refresh_currency();
    refresh_deck();
    refresh_battle();
    show_screen(HOME);

    PackedStringArray args = OS::get_singleton()->get_cmdline_user_args();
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
    if (campaign_focus_pending >= 0 && current == CAMPAIGN && campaign_scroll) {
        campaign_scroll->set_h_scroll(ui_layout::campaign_scroll_x(campaign_focus_pending));
        campaign_scroll->set_v_scroll(ui_layout::campaign_scroll_y(campaign_focus_pending));
        campaign_focus_pending = -1;
    }
    if (shake_time > 0) {
        shake_time -= delta;
        shake_phase += delta * 60.0;
        if (shake_time > 0) set_position(Vector2(std::sin(shake_phase * 2.0) * 3.0, std::cos(shake_phase * 3.0) * 2.0));
        else set_position(Vector2(0, 0));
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
    background = ui::image(this, "res://assets/backgrounds/hub-world.webp", 0, 0, 720, 1280, true);
    ui::fill(background);
    shade = memnew(ColorRect);
    shade->set_color(Color(0.015f, 0.025f, 0.04f, 0.28f));
    ui::fill(shade);
    add_child(shade);
    vignette = ui::image(this, "res://assets/ui/vignette.png", 0, 0, 720, 1280);
    ui::fill(vignette);
    atmosphere = memnew(DoomAtmosphere);
    atmosphere->set_mode(0);
    ui::fill(atmosphere);
    add_child(atmosphere);

    currency_bar = memnew(Control);
    ui::place(currency_bar, 24, 24, 260, 48);
    currency_bar->set_mouse_filter(Control::MOUSE_FILTER_IGNORE);
    add_child(currency_bar);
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

void DoomApp::build_nav() {
    nav = memnew(Control);
    ui::place(nav, 0, 1158, 720, 122);
    nav->set_mouse_filter(Control::MOUSE_FILTER_IGNORE);
    add_child(nav);
    ui::panel(nav, 0, 0, 720, 122, Color(0.015f,0.025f,0.04f,0.98f), Color(0.45f,0.34f,0.18f,0.75f), 0, false);
    ui::divider(nav, 0, 0, 720, ui::GOLD);
    const char *names[] = {"HOME", "CAMPAIGN", "DECK", "SHOP", "SETTINGS"};
    int icons[] = {0,3,4,5,6};
    for (int i=0;i<5;i++) {
        DoomButton *button = make_button(nav, "", 18+i*140, 14, 124, 92, i, false);
        button->set_flat(true);
        ui::icon(button, icons[i], 42, 10, 40, ui::GOLD);
        ui::label(button, names[i], 0, 56, 124, 26, 14, ui::TEXT, false, HORIZONTAL_ALIGNMENT_CENTER);
        nav_buttons[i] = button;
        ColorRect *marker = memnew(ColorRect);
        marker->set_color(ui::GOLD);
        marker->set_mouse_filter(Control::MOUSE_FILTER_IGNORE);
        ui::place(marker, 24+i*140, 0, 112, 4);
        nav->add_child(marker);
        nav_markers[i] = marker;
    }
}

void DoomApp::build_toast() {
    toast_panel = ui::panel(this, 70, 1050, 580, 70, Color(0.025f,0.06f,0.08f,0.96f), ui::CYAN, 14, false);
    toast_panel->set_z_index(30);
    toast_panel->set_visible(false);
    toast_label = ui::label(toast_panel, "", 16, 0, 548, 70, 20, ui::TEXT, false, HORIZONTAL_ALIGNMENT_CENTER);
}

void DoomApp::make_header(Control *parent, const String &title, const String &subtitle) {
    DoomButton *back = make_button(parent, "", 24, 92, 64, 64, 0, false); ui::icon(back, 7, 14, 14, 36, ui::GOLD);
    ui::label(parent, title, 108, 88, 504, 52, 38, ui::GOLD, true, HORIZONTAL_ALIGNMENT_CENTER);
    ui::label(parent, subtitle, 108, 142, 504, 30, 15, ui::MUTED, false, HORIZONTAL_ALIGNMENT_CENTER);
}

void DoomApp::show_screen(Screen screen) {
    current = screen;
    for (int i=0;i<SCREEN_COUNT;i++) if (screens[i]) screens[i]->set_visible(i == screen);
    if (nav) nav->set_visible(screen != BATTLE);
    if (currency_bar) currency_bar->set_visible(screen != BATTLE);
    if (background) background->set_texture(ui::texture(screen == HOME ? "res://assets/backgrounds/hub-world.webp" : "res://assets/backgrounds/arena.webp"));
    if (shade) shade->set_color(Color(0.015f,0.025f,0.04f, screen == HOME ? 0.28f : (screen == BATTLE ? 0.62f : 0.72f)));
    if (vignette) vignette->set_visible(screen == HOME);
    if (atmosphere) atmosphere->set_mode(screen == HOME ? 0 : (screen == CAMPAIGN ? 1 : 2));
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
    campaign_scroll->set_h_scroll(ui_layout::campaign_scroll_x(stage));
    campaign_scroll->set_v_scroll(ui_layout::campaign_scroll_y(stage));
}

void DoomApp::focus_deck_section(bool heroes) {
    if (!deck_scroll) return;
    deck_scroll->set_v_scroll(heroes ? 560 : 920);
}

void DoomApp::focus_shop_section(int section) {
    if (!shop_scroll) return;
    shop_scroll->set_v_scroll(section == 0 ? 0 : (section == 1 ? 420 : 780));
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
        if (deck_scroll) deck_scroll->set_v_scroll(deck_tab == 0 ? 0 : 560);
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
        if (vfx && !reduced_motion) fx->burst(Vector2(360, 1040), ui::CYAN);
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
void DoomApp::on_shake(bool value) { shake=value; if (!shake) { shake_time=0; set_position(Vector2(0,0)); } save_settings(); }
void DoomApp::on_reduced(bool value) { reduced_motion=value; if (reduced_motion) { shake_time=0; set_position(Vector2(0,0)); } apply_vfx(); save_settings(); }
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
    UtilityFunctions::print("UI_SMOKE_OK: 6 screens, scrollable campaign/deck/shop and rarity UI verified");
    get_tree()->quit(0);
}
