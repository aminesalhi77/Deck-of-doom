#include "doom_app.hpp"
#include "ui_helpers.hpp"

#include <godot_cpp/classes/check_button.hpp>
#include <godot_cpp/classes/h_slider.hpp>
#include <godot_cpp/core/memory.hpp>

#include <algorithm>

using namespace godot;

namespace {

HSlider *slider(Control *parent, float x, float y, float w, double value) {
    HSlider *node = memnew(HSlider);
    node->set_min(0); node->set_max(100); node->set_step(1); node->set_value_no_signal(value);
    ui::place(node, x, y, w, 36);
    parent->add_child(node);
    return node;
}

CheckButton *toggle(Control *parent, float x, float y, bool value) {
    CheckButton *node = memnew(CheckButton);
    node->set_pressed_no_signal(value);
    ui::place(node, x, y, 96, 42);
    parent->add_child(node);
    return node;
}

float center(float available, float width) { return (available - width) * 0.5f; }

} // namespace

void DoomApp::build_main_desktop() {
    Control *s = screens[HOME];
    Vector2 size = s->get_size();
    float w = size.x, h = size.y;
    float left = std::max(64.0f, center(w, 1152.0f));
    float title_y = 126.0f + std::max(0.0f, h - 720.0f) * 0.18f;

    ui::label(s, "DECK OF DOOM", left, title_y, 610, 78, 62, ui::GOLD, true, HORIZONTAL_ALIGNMENT_LEFT);
    ui::label(s, "THE ASHEN COVENANT", left + 3, title_y + 82, 520, 32, 22, ui::TEXT, false, HORIZONTAL_ALIGNMENT_LEFT);
    ui::divider(s, left + 3, title_y + 128, 132, ui::GOLD);
    ui::label(s, "THE ROAD IS BROKEN.\nTHE COVENANT REMAINS.", left + 3, title_y + 148, 370, 60, 17, ui::MUTED, false, HORIZONTAL_ALIGNMENT_LEFT);

    auto destination = [&](int icon, float cx, float cy, float diameter, int action, const Color &color, const char *title, const char *subtitle) {
        make_circle(s, icon, cx - diameter * 0.5f, cy - diameter * 0.5f, diameter, action, color);
        ui::label(s, title, cx - 125, cy + diameter * 0.5f + 8, 250, 34, 24, ui::TEXT, true, HORIZONTAL_ALIGNMENT_CENTER);
        if (subtitle) ui::label(s, subtitle, cx - 125, cy + diameter * 0.5f + 43, 250, 22, 13, ui::MUTED, false, HORIZONTAL_ALIGNMENT_CENTER);
    };

    destination(3, w * 0.64f, h * 0.44f, 140, 1, ui::GOLD, "CAMPAIGN", "THE ASHEN REALM");
    destination(4, w * 0.82f, h * 0.63f, 120, 2, ui::GOLD, "DECK", "HEROES / UNITS");
    destination(5, w * 0.62f, h * 0.79f, 112, 3, ui::CYAN, "SHOP", "EMBER MARKET");
    destination(1, w * 0.39f, h * 0.73f, 118, 5, ui::EMBER, "QUICK BATTLE", "ENTER THE ARENA");

    ui::image(s, "res://assets/ui/emblem-ashen.png", left, h - 112, 48, 48);
    ui::label(s, "OFFLINE • PC / LINUX • v0.1", left + 64, h - 102, 420, 28, 14, ui::MUTED, false, HORIZONTAL_ALIGNMENT_LEFT);
    ui::label(s, "01 / THE ASHEN REALM", w - 280, h - 52, 240, 24, 12, ui::MUTED, false, HORIZONTAL_ALIGNMENT_RIGHT);
}

void DoomApp::build_campaign_desktop() {
    Control *s = screens[CAMPAIGN];
    Vector2 size = s->get_size();
    float w = size.x, h = size.y;
    make_header(s, "CAMPAIGN", "ONE MAP • FOUR BIOMES • 12 LEVELS");

    float map_x = 228.0f, map_y = 190.0f;
    float available = w - 472.0f;
    float map_w = std::min(1080.0f, available);
    map_x += std::max(0.0f, available - map_w) * 0.5f;
    float map_h = h - 214.0f;
    ui::panel(s, map_x - 8, map_y - 8, map_w + 16, map_h + 16, Color(0.015f,0.025f,0.04f,0.92f), ui::GOLD, 16, false);
    build_campaign_map(s, map_x, map_y, map_w, map_h);

    ui::label(s, "REGIONS", 34, 190, 160, 28, 15, ui::MUTED, false, HORIZONTAL_ALIGNMENT_LEFT);
    const char *biome_tabs[] = {"ASHEN", "CINDER", "FROST", "VOID"};
    for (int i=0;i<4;i++) make_button(s, biome_tabs[i], 32, 230 + i * 66, 164, 54, 120+i, false);
    ui::label(s, "SCROLL TO EXPLORE\nSTAGES RUN SIDEWAYS\nBIOMES GO UP", 34, h - 142, 164, 80, 13, ui::MUTED, false, HORIZONTAL_ALIGNMENT_LEFT);

    float detail_x = w - 236.0f;
    ui::panel(s, detail_x, 190, 204, map_h, Color(0.02f,0.04f,0.06f,0.92f), ui::GOLD, 16, false);
    ui::label(s, "SELECTED STAGE", detail_x + 18, 212, 168, 28, 13, ui::MUTED, false, HORIZONTAL_ALIGNMENT_CENTER);
    ui::icon(s, 3, detail_x + 72, 258, 60, ui::GOLD);
    campaign_detail = ui::label(s, "ASHEN GATE\n150 GOLD\nASHEN COAST", detail_x + 16, 340, 172, 110, 18, ui::TEXT, true, HORIZONTAL_ALIGNMENT_CENTER);
    ui::label(s, "CLEAR TO UNLOCK\nTHE NEXT STAGE", detail_x + 16, h - 154, 172, 48, 12, ui::MUTED, false, HORIZONTAL_ALIGNMENT_CENTER);
    make_button(s, "ENTER", detail_x + 18, h - 92, 168, 58, 150, true);
}

void DoomApp::build_deck_desktop() {
    Control *s = screens[DECK];
    Vector2 size = s->get_size();
    float w = size.x, h = size.y;
    make_header(s, "DECK", "BUILD YOUR FORMATION");
    float content_w = std::min(1320.0f, w - 64.0f);
    float start = center(w, content_w);
    float left_w = std::min(560.0f, content_w * 0.44f);
    float right_x = start + left_w + 24.0f;
    float right_w = content_w - left_w - 24.0f;
    float content_y = 212.0f;
    float panel_h = h - 302.0f;

    make_button(s, "LOADOUT", start, 164, 176, 38, 200, false);
    make_button(s, "COLLECTION", start + 188, 164, 176, 38, 201, false);
    deck_tab_label = ui::label(s, "LOADOUT • 6/6 UNIT SLOTS", start + 390, 168, content_w - 390, 30, 13, ui::MUTED, false, HORIZONTAL_ALIGNMENT_RIGHT);

    ui::panel(s, start, content_y, left_w, panel_h, Color(0.02f,0.04f,0.06f,0.92f), ui::GOLD, 16, false);
    ui::label(s, "CURRENT LOADOUT", start + 18, content_y + 10, left_w - 36, 28, 17, ui::GOLD, true, HORIZONTAL_ALIGNMENT_LEFT);
    float card_h = std::min(190.0f, std::max(150.0f, (panel_h - 74.0f) * 0.5f));
    float card_w = std::min(150.0f, card_h * 0.78f);
    float row_gap = std::max(card_h + 16.0f, (panel_h - 54.0f - card_h * 2.0f) * 0.5f + card_h);
    float top = content_y + 44.0f + std::max(0.0f, (panel_h - 54.0f - card_h * 2.0f - 16.0f) * 0.5f);
    for (int i=0;i<6;i++) {
        float slot = (left_w - 32.0f) / 3.0f;
        float x = start + 16.0f + (i % 3) * slot + center(slot, card_w);
        float y = top + (i / 3) * row_gap;
        deck_cards[i] = make_card(s, i, false, 300+i, x, y, card_w, card_h, collection[i]);
    }

    deck_scroll = ui::scroll(s, right_x, content_y, right_w, h - 304.0f, false, true);
    deck_content = ui::scroll_content(deck_scroll, right_w, 440);
    hero_section = memnew(Control); ui::place(hero_section, 0, 0, right_w, 220); hero_section->set_mouse_filter(Control::MOUSE_FILTER_IGNORE); deck_content->add_child(hero_section);
    ui::label(hero_section, "HEROES", 4, 0, 240, 30, 20, ui::GOLD, true, HORIZONTAL_ALIGNMENT_LEFT);
    ui::label(hero_section, "SCROLL SIDEWAYS • ARTWORK DEFERRED", 4, 30, right_w - 130, 20, 11, ui::MUTED, false, HORIZONTAL_ALIGNMENT_LEFT);
    make_button(hero_section, "UNITS", right_w - 104, 0, 100, 36, 203, false);
    hero_scroll = ui::scroll(hero_section, 0, 48, right_w, 170, true, false);
    Control *heroes = ui::scroll_content(hero_scroll, 760, 170);
    for (int i=0;i<4;i++) hero_cards[i] = make_card(heroes, i, false, 320+i, 4+i*190, 2, 132, 164, hero_collection[i]);

    unit_section = memnew(Control); ui::place(unit_section, 0, 220, right_w, 220); unit_section->set_mouse_filter(Control::MOUSE_FILTER_IGNORE); deck_content->add_child(unit_section);
    ui::label(unit_section, "UNITS", 4, 0, 240, 30, 20, ui::GOLD, true, HORIZONTAL_ALIGNMENT_LEFT);
    ui::label(unit_section, "SCROLL SIDEWAYS • SIX OWNED", 4, 30, right_w - 130, 20, 11, ui::MUTED, false, HORIZONTAL_ALIGNMENT_LEFT);
    make_button(unit_section, "HEROES", right_w - 104, 0, 100, 36, 202, false);
    unit_scroll = ui::scroll(unit_section, 0, 48, right_w, 170, true, false);
    Control *units = ui::scroll_content(unit_scroll, 1140, 170);
    for (int i=0;i<6;i++) unit_cards[i] = make_card(units, i, false, 330+i, 4+i*190, 2, 132, 164, collection[i]);

    float footer_y = h - 86.0f;
    ui::panel(s, start, footer_y, content_w, 62, Color(0.02f,0.04f,0.06f,0.95f), ui::GOLD, 14, false);
    deck_detail = ui::label(s, "WOLF RIDER • MELEE • 4 ATK / 12 HP", start + 18, footer_y + 8, 410, 24, 17, ui::TEXT, false, HORIZONTAL_ALIGNMENT_LEFT);
    evolution_label = ui::label(s, "CHOOSE AN EVOLUTION PATH", start + 18, footer_y + 34, 410, 18, 12, ui::CYAN, false, HORIZONTAL_ALIGNMENT_LEFT);
    vanguard_button = make_button(s, "VANGUARD", start + content_w - 510, footer_y + 10, 140, 42, 400, false);
    hunter_button = make_button(s, "HUNTER", start + content_w - 354, footer_y + 10, 140, 42, 401, false);
    make_button(s, "SAVE LOADOUT", start + content_w - 198, footer_y + 10, 180, 42, 450, true);
}

void DoomApp::build_shop_desktop() {
    Control *s = screens[SHOP];
    Vector2 size = s->get_size();
    float w = size.x, h = size.y;
    make_header(s, "SHOP", "THE EMBER MARKET");
    float content_w = std::min(1120.0f, w - 80.0f);
    float start = center(w, content_w);
    const char *tabs[] = {"FEATURED", "CURRENCIES", "GIFTS"};
    for (int i=0;i<3;i++) {
        shop_tabs[i] = make_button(s, tabs[i], start + i * 176, 164, 160, 40, 510+i, false);
        shop_tabs[i]->set_modulate(i == 0 ? Color(1,1,1,1) : Color(0.68f,0.74f,0.8f,1));
    }
    ui::label(s, "SCROLL FOR MORE SECTIONS", start + 560, 170, content_w - 560, 28, 13, ui::MUTED, false, HORIZONTAL_ALIGNMENT_RIGHT);
    shop_scroll = ui::scroll(s, start, 218, content_w, h - 242, false, true);
    shop_content = ui::scroll_content(shop_scroll, content_w, 720);

    shop_featured = memnew(Control); ui::place(shop_featured, 0, 0, content_w, 250); shop_featured->set_mouse_filter(Control::MOUSE_FILTER_IGNORE); shop_content->add_child(shop_featured);
    ui::panel(shop_featured, 0, 0, content_w, 250, Color(0.025f,0.04f,0.06f,0.94f), ui::GOLD, 18);
    ui::image(shop_featured, "res://assets/ui/emblem-ashen.png", 34, 48, 150, 150);
    ui::label(shop_featured, "FEATURED", 210, 24, 400, 24, 13, ui::MUTED, false, HORIZONTAL_ALIGNMENT_LEFT);
    ui::label(shop_featured, "ASHEN CACHE", 210, 58, 420, 42, 30, ui::GOLD, true, HORIZONTAL_ALIGNMENT_LEFT);
    ui::label(shop_featured, "3 card fragments • 1 guaranteed rare", 210, 108, 480, 32, 18, ui::TEXT, false, HORIZONTAL_ALIGNMENT_LEFT);
    make_button(shop_featured, "300 GOLD", content_w - 240, 88, 210, 58, 500, true);
    ui::panel(shop_featured, 24, 184, content_w - 48, 46, Color(0.02f,0.04f,0.06f,0.9f), ui::CYAN, 12, false);
    ui::label(shop_featured, "WEEKLY OFFER • COMING LATER", 42, 190, content_w - 230, 34, 16, ui::MUTED, false, HORIZONTAL_ALIGNMENT_LEFT);
    make_button(shop_featured, "PREVIEW", content_w - 166, 190, 124, 34, 505, false);

    float section_w = (content_w - 24.0f) * 0.5f;
    float card_w = (section_w - 16.0f) * 0.5f;
    auto offer = [&](Control *parent, float x, int icon, const Color &color, const char *title, const char *subtitle, const char *button, int action) {
        ui::panel(parent, x, 42, card_w, 236, Color(0.025f,0.04f,0.06f,0.94f), color, 16);
        ui::icon(parent, icon, x + center(card_w, 64), 68, 64, color);
        ui::label(parent, title, x + 12, 142, card_w - 24, 30, 20, ui::TEXT, true, HORIZONTAL_ALIGNMENT_CENTER);
        ui::label(parent, subtitle, x + 12, 176, card_w - 24, 24, 14, ui::MUTED, false, HORIZONTAL_ALIGNMENT_CENTER);
        make_button(parent, button, x + 18, 216, card_w - 36, 44, action, false);
    };

    shop_currency = memnew(Control); ui::place(shop_currency, 0, 280, section_w, 300); shop_currency->set_mouse_filter(Control::MOUSE_FILTER_IGNORE); shop_content->add_child(shop_currency);
    ui::label(shop_currency, "CURRENCIES", 4, 0, section_w - 8, 32, 22, ui::GOLD, true, HORIZONTAL_ALIGNMENT_LEFT);
    offer(shop_currency, 0, 9, ui::CYAN, "RUNE BUNDLE", "2 rune shards", "40 GEMS", 501);
    offer(shop_currency, card_w + 16, 8, ui::GOLD, "GOLD POUCH", "+200 gold", "20 GEMS", 503);

    shop_gifts = memnew(Control); ui::place(shop_gifts, section_w + 24, 280, section_w, 300); shop_gifts->set_mouse_filter(Control::MOUSE_FILTER_IGNORE); shop_content->add_child(shop_gifts);
    ui::label(shop_gifts, "GIFTS", 4, 0, section_w - 8, 32, 22, ui::GOLD, true, HORIZONTAL_ALIGNMENT_LEFT);
    offer(shop_gifts, 0, 8, ui::GOLD, "DAILY GIFT", "100 gold • one time", "CLAIM", 502);
    offer(shop_gifts, card_w + 16, 12, ui::CYAN, "SUPPLY CRATE", "1 prototype fragment", "150 GOLD", 504);

    ui::panel(shop_content, 0, 620, content_w, 80, Color(0.02f,0.04f,0.06f,0.9f), ui::CYAN, 14, false);
    ui::icon(shop_content, 12, 24, 638, 42, ui::CYAN);
    ui::label(shop_content, "NO REAL PAYMENTS", 84, 632, 320, 28, 19, ui::GOLD, true, HORIZONTAL_ALIGNMENT_LEFT);
    ui::label(shop_content, "Shop actions are local prototype interactions.", 84, 662, content_w - 112, 24, 15, ui::MUTED, false, HORIZONTAL_ALIGNMENT_LEFT);
}

void DoomApp::build_settings_desktop() {
    Control *s = screens[SETTINGS];
    Vector2 size = s->get_size();
    float w = size.x, h = size.y;
    make_header(s, "SETTINGS", "MAKE IT YOURS");
    float content_w = std::min(1120.0f, w - 96.0f);
    float start = center(w, content_w);
    float column = (content_w - 28.0f) * 0.5f;
    float right = start + column + 28.0f;
    float top = 204.0f;

    ui::panel(s, start, top, column, 246, Color(0.02f,0.04f,0.06f,0.94f), ui::GOLD, 16);
    ui::label(s, "AUDIO", start + 24, top + 18, column - 48, 34, 23, ui::GOLD, true, HORIZONTAL_ALIGNMENT_LEFT);
    ui::label(s, "Master", start + 24, top + 72, 150, 34, 19, ui::TEXT);
    ui::label(s, "Music", start + 24, top + 124, 150, 34, 19, ui::TEXT);
    ui::label(s, "Effects", start + 24, top + 176, 150, 34, 19, ui::TEXT);
    master_slider = slider(s, start + 180, top + 72, column - 204, 80); master_slider->connect("value_changed", callable_mp(this, &DoomApp::on_master));
    music_slider = slider(s, start + 180, top + 124, column - 204, 60); music_slider->connect("value_changed", callable_mp(this, &DoomApp::on_music));
    sfx_slider = slider(s, start + 180, top + 176, column - 204, 80); sfx_slider->connect("value_changed", callable_mp(this, &DoomApp::on_sfx));

    ui::panel(s, right, top, column, 246, Color(0.02f,0.04f,0.06f,0.94f), ui::CYAN, 16);
    ui::label(s, "VISUALS", right + 24, top + 18, column - 48, 34, 23, ui::CYAN, true, HORIZONTAL_ALIGNMENT_LEFT);
    ui::label(s, "VFX / particles", right + 24, top + 72, column - 150, 34, 19, ui::TEXT);
    ui::label(s, "Screen shake", right + 24, top + 124, column - 150, 34, 19, ui::TEXT);
    ui::label(s, "Reduced motion", right + 24, top + 176, column - 150, 34, 19, ui::TEXT);
    vfx_toggle = toggle(s, right + column - 120, top + 68, true); vfx_toggle->connect("toggled", callable_mp(this, &DoomApp::on_vfx));
    shake_toggle = toggle(s, right + column - 120, top + 120, true); shake_toggle->connect("toggled", callable_mp(this, &DoomApp::on_shake));
    reduced_toggle = toggle(s, right + column - 120, top + 172, false); reduced_toggle->connect("toggled", callable_mp(this, &DoomApp::on_reduced));

    float bottom = top + 272.0f;
    ui::panel(s, start, bottom, column, 150, Color(0.02f,0.04f,0.06f,0.94f), ui::GOLD, 16);
    ui::label(s, "DISPLAY", start + 24, bottom + 18, column - 48, 34, 23, ui::GOLD, true, HORIZONTAL_ALIGNMENT_LEFT);
    ui::label(s, "Fullscreen", start + 24, bottom + 70, column - 150, 34, 19, ui::TEXT);
    fullscreen_toggle = toggle(s, start + column - 120, bottom + 66, false); fullscreen_toggle->connect("toggled", callable_mp(this, &DoomApp::on_fullscreen));
    ui::label(s, "ADAPTIVE • PC / ANDROID • GODOT 4.3+", start + 24, bottom + 112, column - 48, 22, 12, ui::MUTED, false, HORIZONTAL_ALIGNMENT_LEFT);

    ui::panel(s, right, bottom, column, 150, Color(0.02f,0.04f,0.06f,0.90f), ui::CYAN, 16);
    ui::label(s, "RESET CONFIGURATION", right + 24, bottom + 18, column - 48, 34, 20, ui::TEXT, true, HORIZONTAL_ALIGNMENT_LEFT);
    ui::label(s, "Restore audio and visual defaults.", right + 24, bottom + 58, column - 48, 24, 15, ui::MUTED, false, HORIZONTAL_ALIGNMENT_LEFT);
    make_button(s, "RESET DEFAULTS", right + 24, bottom + 94, 220, 42, 600, true);
    if (h > 760) ui::label(s, "SETTINGS ARE SAVED AUTOMATICALLY", start, h - 64, content_w, 24, 13, ui::MUTED, false, HORIZONTAL_ALIGNMENT_CENTER);
}

void DoomApp::build_battle_desktop() {
    Control *s = screens[BATTLE];
    Vector2 size = s->get_size();
    float w = size.x, h = size.y;
    DoomButton *back = make_button(s, "", 32, 24, 60, 60, 0, false); ui::icon(back, 7, 14, 14, 32, ui::GOLD);
    enemy_hp = ui::label(s, "WRAITH LORD • 30 HP", 120, 24, w - 260, 42, 24, ui::EMBER, true, HORIZONTAL_ALIGNMENT_CENTER);
    make_button(s, "RESET", w - 124, 24, 92, 60, 703, false);

    float card_h = std::min(250.0f, std::max(160.0f, (h - 280.0f) * 0.5f));
    float card_w = std::min(150.0f, card_h * 0.72f);
    float gap = 18.0f;
    float row_w = 6.0f * card_w + 5.0f * gap;
    float row_x = center(w, row_w);
    for (int i=0;i<6;i++) enemy_cards[i] = make_card(s, i, true, 1100+i, row_x + i*(card_w+gap), 84, card_w, card_h, battle.enemy()[i]);

    float mid = h * 0.5f;
    turn_label = ui::label(s, "YOUR TURN", center(w, 360), mid - 36, 360, 46, 30, ui::GOLD, true, HORIZONTAL_ALIGNMENT_CENTER);
    ui::divider(s, center(w, 620), mid - 14, 110, ui::GOLD);
    ui::divider(s, center(w, 620) + 510, mid - 14, 110, ui::GOLD);
    player_hp = ui::label(s, "ASHEN HERO • 30 HP", center(w, 420), mid + 15, 420, 28, 20, ui::CYAN, true, HORIZONTAL_ALIGNMENT_CENTER);
    float player_y = h - 96.0f - card_h;
    for (int i=0;i<6;i++) player_cards[i] = make_card(s, i, false, 1000+i, row_x + i*(card_w+gap), player_y, card_w, card_h, battle.player()[i]);

    float actions_y = h - 72.0f;
    make_button(s, "SWAP", center(w, 530), actions_y, 150, 46, 701, false);
    make_button(s, "AUTO", center(w, 530) + 170, actions_y, 150, 46, 702, false);
    make_button(s, "END TURN", center(w, 530) + 340, actions_y, 190, 46, 700, true);
    battle_status = ui::label(s, "Select an ally, then an enemy to attack.", center(w, 700), h - 23, 700, 20, 13, ui::MUTED, false, HORIZONTAL_ALIGNMENT_CENTER);
}
