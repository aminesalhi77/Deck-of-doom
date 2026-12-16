#include "doom_app.hpp"
#include "ui_helpers.hpp"

#include <godot_cpp/classes/check_button.hpp>
#include <godot_cpp/classes/color_rect.hpp>
#include <godot_cpp/classes/h_slider.hpp>
#include <godot_cpp/classes/style_box_flat.hpp>
#include <godot_cpp/core/memory.hpp>

#include <algorithm>

using namespace godot;

static int faction_icon(int faction) {
    switch (faction) { case 0: return 1; case 1: return 11; case 2: return 2; case 3: return 10; default: return 12; }
}

static Color faction_color(int faction) {
    switch (faction) { case 0: return Color(0.25f,0.65f,0.35f,0.32f); case 1: return Color(0.1f,0.5f,0.75f,0.32f); case 2: return Color(0.45f,0.4f,0.28f,0.32f); case 3: return Color(0.72f,0.2f,0.08f,0.32f); default: return Color(0.35f,0.2f,0.65f,0.32f); }
}

static const char *rarity_name(deck::Rarity rarity) {
    switch (rarity) { case deck::Rarity::Uncommon: return "UNCOMMON"; case deck::Rarity::Rare: return "RARE"; case deck::Rarity::Epic: return "EPIC"; case deck::Rarity::Legendary: return "LEGENDARY"; default: return "COMMON"; }
}

static const char *rarity_frame(deck::Rarity rarity) {
    switch (rarity) { case deck::Rarity::Uncommon: return "res://assets/ui/frame-uncommon.png"; case deck::Rarity::Rare: return "res://assets/ui/frame-rare.png"; case deck::Rarity::Epic: return "res://assets/ui/frame-epic.png"; case deck::Rarity::Legendary: return "res://assets/ui/frame-legendary.png"; default: return "res://assets/ui/frame-common.png"; }
}

static Color rarity_color(deck::Rarity rarity) {
    switch (rarity) { case deck::Rarity::Uncommon: return Color(0.39f,0.68f,0.47f,1); case deck::Rarity::Rare: return Color(0.31f,0.70f,0.88f,1); case deck::Rarity::Epic: return Color(0.67f,0.45f,0.82f,1); case deck::Rarity::Legendary: return Color(0.88f,0.65f,0.29f,1); default: return Color(0.55f,0.62f,0.68f,1); }
}

static void update_card(CardView &view, const deck::Unit &unit, bool enemy) {
    if (view.frame) view.frame->set_texture(ui::texture(rarity_frame(unit.rarity)));
    if (view.rarity) { view.rarity->set_text(rarity_name(unit.rarity)); view.rarity->add_theme_color_override("font_color", rarity_color(unit.rarity)); }
    if (view.rarity_fx) view.rarity_fx->set_rarity(static_cast<int>(unit.rarity), rarity_color(unit.rarity));
    if (view.icon) { view.icon->set_kind(unit.hero ? 0 : faction_icon(unit.faction)); view.icon->set_color(enemy ? ui::EMBER : (unit.hero ? ui::GOLD : ui::CYAN)); }
}

CardView DoomApp::make_card(Control *parent, int slot, bool enemy, int action, float x, float y, float w, float h, const deck::Unit &unit) {
    CardView view;
    view.root = memnew(Control);
    ui::place(view.root, x, y, w, h);
    view.root->set_mouse_filter(Control::MOUSE_FILTER_IGNORE);
    parent->add_child(view.root);

    view.backdrop = ui::image(view.root, "res://assets/ui/card-backdrop.png", 6, 6, w-12, h-12);
    view.backdrop->set_z_index(0);
    view.tint = memnew(ColorRect);
    view.tint->set_color(faction_color(unit.faction));
    ui::place(view.tint, 16, 16, w-32, h-32);
    view.tint->set_mouse_filter(Control::MOUSE_FILTER_IGNORE);
    view.tint->set_z_index(1);
    view.root->add_child(view.tint);

    view.icon = ui::icon(view.root, unit.hero ? 0 : faction_icon(unit.faction), w*0.25f, h*0.23f, w*0.50f, enemy ? ui::EMBER : (unit.hero ? ui::GOLD : ui::CYAN));
    view.icon->set_z_index(2);
    view.frame = ui::image(view.root, rarity_frame(unit.rarity), 0, 0, w, h);
    view.frame->set_z_index(3);
    view.rarity_fx = memnew(DoomRarityFx);
    ui::place(view.rarity_fx, 0, 0, w, h);
    view.rarity_fx->set_rarity(static_cast<int>(unit.rarity), rarity_color(unit.rarity));
    view.rarity_fx->set_enabled(vfx && !reduced_motion);
    view.root->add_child(view.rarity_fx);
    rarity_effects.push_back(view.rarity_fx);

    view.rarity = ui::label(view.root, rarity_name(unit.rarity), 10, 8, w-20, 18, 10, rarity_color(unit.rarity), false, HORIZONTAL_ALIGNMENT_CENTER);
    view.rarity->set_z_index(5);
    view.name = ui::label(view.root, String(unit.name.c_str()), 8, h-72, w-16, 28, w < 150 ? 12 : 15, ui::TEXT, false, HORIZONTAL_ALIGNMENT_CENTER);
    view.name->set_z_index(5);
    view.attack = ui::label(view.root, unit.hero ? "HERO" : String::num_int64(unit.attack), 14, h-40, 62, 30, unit.hero ? 14 : 22, ui::GOLD, true, HORIZONTAL_ALIGNMENT_LEFT);
    view.attack->set_z_index(5);
    view.health = ui::label(view.root, unit.health > 0 ? String::num_int64(unit.health) : "--", w-64, h-40, 50, 30, 22, ui::TEXT, true, HORIZONTAL_ALIGNMENT_RIGHT);
    view.health->set_z_index(5);
    view.terrain = ui::label(view.root, "", 10, 28, w-20, 20, 10, ui::CYAN, false, HORIZONTAL_ALIGNMENT_CENTER);
    view.terrain->set_z_index(5);

    view.hit = make_button(view.root, "", 0, 0, w, h, action, false);
    view.hit->set_modulate(Color(1,1,1,0));
    view.hit->set_z_index(10);
    (void)slot;
    return view;
}

void DoomApp::build_main() {
    if (desktop_layout) { build_main_desktop(); return; }
    Control *s = screens[HOME];
    ui::label(s, "DECK OF DOOM", 40, 116, 640, 78, 58, ui::GOLD, true, HORIZONTAL_ALIGNMENT_CENTER);
    ui::label(s, "THE ASHEN COVENANT", 80, 198, 560, 34, 21, ui::TEXT, false, HORIZONTAL_ALIGNMENT_CENTER);
    ui::image(s, "res://assets/ui/emblem-ashen.png", 332, 250, 56, 56);

    make_circle(s, 3, 282, 390, 156, 1, ui::GOLD);
    ui::label(s, "CAMPAIGN", 230, 552, 260, 38, 28, ui::TEXT, true, HORIZONTAL_ALIGNMENT_CENTER);
    ui::label(s, "THE ASHEN REALM", 230, 590, 260, 26, 15, ui::MUTED, false, HORIZONTAL_ALIGNMENT_CENTER);

    make_circle(s, 5, 70, 700, 132, 3, ui::CYAN);
    ui::label(s, "SHOP", 32, 842, 208, 34, 24, ui::TEXT, true, HORIZONTAL_ALIGNMENT_CENTER);
    ui::label(s, "EMBER MARKET", 32, 878, 208, 24, 14, ui::MUTED, false, HORIZONTAL_ALIGNMENT_CENTER);

    make_circle(s, 4, 518, 700, 132, 2, ui::GOLD);
    ui::label(s, "DECK", 480, 842, 208, 34, 24, ui::TEXT, true, HORIZONTAL_ALIGNMENT_CENTER);
    ui::label(s, "HEROES / UNITS", 480, 878, 208, 24, 14, ui::MUTED, false, HORIZONTAL_ALIGNMENT_CENTER);

    make_circle(s, 1, 290, 900, 140, 5, ui::EMBER);
    ui::label(s, "QUICK BATTLE", 230, 1048, 260, 34, 24, ui::TEXT, true, HORIZONTAL_ALIGNMENT_CENTER);

    make_circle(s, 6, 610, 92, 64, 4, ui::MUTED);
    ui::label(s, "SETTINGS", 584, 160, 116, 24, 12, ui::MUTED, false, HORIZONTAL_ALIGNMENT_CENTER);
    ui::label(s, "OFFLINE • ANDROID / LINUX • v0.1", 80, 1110, 560, 28, 14, ui::MUTED, false, HORIZONTAL_ALIGNMENT_CENTER);
}

void DoomApp::build_campaign() {
    if (desktop_layout) { build_campaign_desktop(); return; }
    Control *s = screens[CAMPAIGN];
    make_header(s, "CAMPAIGN", "ONE MAP • FOUR BIOMES • 12 LEVELS");
    const char *biome_tabs[] = {"ASHEN", "CINDER", "FROST", "VOID"};
    for (int i=0;i<4;i++) make_button(s, biome_tabs[i], 32+i*168, 192, 152, 52, 120+i, false);
    ui::label(s, "SWIPE / SCROLL • LEVELS RUN SIDEWAYS • BIOMES GO UP", 30, 250, 660, 24, 13, ui::MUTED, false, HORIZONTAL_ALIGNMENT_CENTER);
    build_campaign_map(s, 24, 282, ui_layout::CAMPAIGN_VIEW_WIDTH, ui_layout::CAMPAIGN_VIEW_HEIGHT);
    ui::panel(s, 24, 1048, 672, 96, Color(0.02f,0.04f,0.06f,0.92f), ui::GOLD, 16, false);
    campaign_detail = ui::label(s, "ASHEN GATE\nReward: 150 gold", 46, 1058, 420, 72, 20, ui::TEXT, false, HORIZONTAL_ALIGNMENT_LEFT);
    make_button(s, "ENTER", 510, 1064, 160, 64, 150, true);
}

void DoomApp::build_campaign_map(Control *parent, float x, float y, float w, float h) {
    campaign_scroll = ui::scroll(parent, x, y, w, h, true, true);
    campaign_content = ui::scroll_content(campaign_scroll, ui_layout::CAMPAIGN_MAP_WIDTH, ui_layout::CAMPAIGN_MAP_HEIGHT);
    ui::image(campaign_content, "res://assets/backgrounds/campaign-route.webp", 0, 0, ui_layout::CAMPAIGN_MAP_WIDTH, ui_layout::CAMPAIGN_MAP_HEIGHT);
    ColorRect *map_shade = memnew(ColorRect);
    map_shade->set_color(Color(0.015f,0.025f,0.04f,0.24f));
    ui::place(map_shade, 0, 0, ui_layout::CAMPAIGN_MAP_WIDTH, ui_layout::CAMPAIGN_MAP_HEIGHT);
    map_shade->set_mouse_filter(Control::MOUSE_FILTER_IGNORE);
    campaign_content->add_child(map_shade);
    campaign_atmosphere = memnew(DoomAtmosphere);
    campaign_atmosphere->set_mode(1);
    ui::place(campaign_atmosphere, 0, 0, ui_layout::CAMPAIGN_MAP_WIDTH, ui_layout::CAMPAIGN_MAP_HEIGHT);
    campaign_atmosphere->set_z_index(1);
    campaign_content->add_child(campaign_atmosphere);

    DoomRoute *route = memnew(DoomRoute);
    ui::place(route, 0, 0, ui_layout::CAMPAIGN_MAP_WIDTH, ui_layout::CAMPAIGN_MAP_HEIGHT);
    route->set_mouse_filter(Control::MOUSE_FILTER_IGNORE);
    route->set_z_index(2);
    PackedVector2Array points;
    for (int i=0;i<ui_layout::CAMPAIGN_STAGE_COUNT;i++) {
        const auto &stage = ui_layout::stages[i];
        if (i > 0 && ui_layout::stages[i-1].biome != stage.biome) {
            const auto &previous = ui_layout::stages[i-1];
            points.push_back(Vector2(previous.x, previous.y-180));
            points.push_back(Vector2(previous.x, previous.y-360));
            points.push_back(Vector2(stage.x, stage.y+180));
        }
        points.push_back(Vector2(stage.x, stage.y));
    }
    route->set_points(points);
    campaign_content->add_child(route);

    for (const auto &biome : ui_layout::biomes) {
        ui::label(campaign_content, biome.name, 280, biome.y-190, 520, 46, 30, ui::GOLD, true, HORIZONTAL_ALIGNMENT_CENTER);
        ui::label(campaign_content, biome.subtitle, 280, biome.y-142, 520, 26, 15, ui::MUTED, false, HORIZONTAL_ALIGNMENT_CENTER);
    }
    for (int i=0;i<ui_layout::CAMPAIGN_STAGE_COUNT;i++) {
        const auto &stage = ui_layout::stages[i];
        DoomButton *node = make_button(campaign_content, String::num_int64(i+1), stage.x-48, stage.y-48, 96, 96, 100+i, false);
        node->set_circular(true);
        node->add_theme_font_size_override("font_size", 28);
        node->set_z_index(3);
        campaign_nodes[i] = node;
        ui::label(campaign_content, stage.name, stage.x-115, stage.y+58, 230, 28, 15, ui::TEXT, false, HORIZONTAL_ALIGNMENT_CENTER);
        campaign_locks[i] = ui::icon(campaign_content, 13, stage.x+38, stage.y-58, 28, ui::MUTED);
        campaign_locks[i]->set_z_index(4);
    }
}

void DoomApp::refresh_campaign() {
    if (selected_campaign < 0 || selected_campaign >= ui_layout::CAMPAIGN_STAGE_COUNT) selected_campaign = 0;
    const auto &stage = ui_layout::stages[selected_campaign];
    if (campaign_detail) campaign_detail->set_text(desktop_layout ? String(stage.name) + "\n150 GOLD\n" + ui_layout::biomes[stage.biome].name : String(stage.name) + "\nReward: 150 gold • " + ui_layout::biomes[stage.biome].name);
    for (int i=0;i<ui_layout::CAMPAIGN_STAGE_COUNT;i++) {
        if (campaign_nodes[i]) campaign_nodes[i]->set_modulate(i == selected_campaign ? Color(1.12f,1.08f,0.9f,1) : (i < campaign_unlocked ? Color(0.82f,0.88f,0.92f,1) : Color(0.35f,0.4f,0.45f,1)));
        if (campaign_locks[i]) campaign_locks[i]->set_visible(i >= campaign_unlocked);
    }
}

void DoomApp::build_deck() {
    if (desktop_layout) { build_deck_desktop(); return; }
    Control *s = screens[DECK];
    make_header(s, "DECK", "BUILD YOUR FORMATION");
    make_button(s, "LOADOUT", 48, 192, 290, 54, 200, false);
    make_button(s, "COLLECTION", 382, 192, 290, 54, 201, false);
    deck_tab_label = ui::label(s, "LOADOUT • 6/6 UNIT SLOTS", 48, 250, 624, 26, 14, ui::MUTED, false, HORIZONTAL_ALIGNMENT_CENTER);

    deck_scroll = ui::scroll(s, 24, 282, 672, 700, false, true);
    deck_content = ui::scroll_content(deck_scroll, 672, 1280);
    ui::label(deck_content, "LOADOUT • 6 UNIT SLOTS", 28, 8, 616, 34, 20, ui::GOLD, true, HORIZONTAL_ALIGNMENT_LEFT);
    for (int i=0;i<6;i++) {
        int x = 52 + (i%3)*218;
        int y = 52 + (i/3)*260;
        deck_cards[i] = make_card(deck_content, i, false, 300+i, x, y, 180, 240, collection[i]);
    }

    hero_section = memnew(Control); ui::place(hero_section, 0, 560, 672, 320); hero_section->set_mouse_filter(Control::MOUSE_FILTER_IGNORE); deck_content->add_child(hero_section);
    ui::label(hero_section, "HEROES", 28, 0, 360, 36, 24, ui::GOLD, true, HORIZONTAL_ALIGNMENT_LEFT);
    ui::label(hero_section, "SCROLL SIDEWAYS • ARTWORK DEFERRED", 28, 36, 616, 22, 12, ui::MUTED, false, HORIZONTAL_ALIGNMENT_LEFT);
    make_button(hero_section, "UNITS", 510, 0, 132, 42, 203, false);
    hero_scroll = ui::scroll(hero_section, 24, 68, 624, 250, true, false);
    Control *heroes = ui::scroll_content(hero_scroll, 760, 250);
    for (int i=0;i<4;i++) hero_cards[i] = make_card(heroes, i, false, 320+i, 8+i*190, 8, 170, 230, hero_collection[i]);

    unit_section = memnew(Control); ui::place(unit_section, 0, 920, 672, 320); unit_section->set_mouse_filter(Control::MOUSE_FILTER_IGNORE); deck_content->add_child(unit_section);
    ui::label(unit_section, "UNITS", 28, 0, 360, 36, 24, ui::GOLD, true, HORIZONTAL_ALIGNMENT_LEFT);
    ui::label(unit_section, "SCROLL SIDEWAYS • SIX OWNED", 28, 36, 616, 22, 12, ui::MUTED, false, HORIZONTAL_ALIGNMENT_LEFT);
    make_button(unit_section, "HEROES", 510, 0, 132, 42, 202, false);
    unit_scroll = ui::scroll(unit_section, 24, 68, 624, 250, true, false);
    Control *units = ui::scroll_content(unit_scroll, 1140, 250);
    for (int i=0;i<6;i++) unit_cards[i] = make_card(units, i, false, 330+i, 8+i*190, 8, 170, 230, collection[i]);

    ui::panel(s, 24, 990, 672, 148, Color(0.02f,0.04f,0.06f,0.94f), ui::GOLD, 16);
    deck_detail = ui::label(s, "WOLF RIDER • MELEE • 4 ATK / 12 HP", 46, 1002, 628, 34, 20, ui::TEXT, false, HORIZONTAL_ALIGNMENT_CENTER);
    evolution_label = ui::label(s, "CHOOSE AN EVOLUTION PATH", 46, 1038, 628, 24, 15, ui::CYAN, false, HORIZONTAL_ALIGNMENT_CENTER);
    vanguard_button = make_button(s, "VANGUARD", 46, 1074, 170, 48, 400, false);
    hunter_button = make_button(s, "HUNTER", 236, 1074, 170, 48, 401, false);
    make_button(s, "SAVE LOADOUT", 426, 1074, 248, 48, 450, true);
}

void DoomApp::refresh_deck() {
    if (deck_tab_label) deck_tab_label->set_text(deck_tab == 0 ? "LOADOUT • 6/6 UNIT SLOTS" : "COLLECTION • HEROES / UNITS • SCROLL");
    for (int i=0;i<6;i++) {
        CardView &view = deck_cards[i];
        if (view.root) { update_card(view, collection[i], false); view.frame->set_modulate(!hero_selected && i == selected_card ? Color(1.2f,1.08f,0.8f,1) : Color(0.9f,0.92f,0.96f,1)); }
        CardView &unit = unit_cards[i];
        if (unit.root) { update_card(unit, collection[i], false); unit.frame->set_modulate(!hero_selected && i == selected_card ? Color(1.2f,1.08f,0.8f,1) : Color(0.9f,0.92f,0.96f,1)); }
    }
    for (int i=0;i<4;i++) if (hero_cards[i].root) {
        update_card(hero_cards[i], hero_collection[i], false);
        hero_cards[i].frame->set_modulate(hero_selected && i == selected_hero ? Color(1.2f,1.08f,0.8f,1) : Color(i == 0 ? 0.95f : 0.65f, i == 0 ? 0.95f : 0.7f, i == 0 ? 1.0f : 0.75f, 1));
    }
    if (hero_selected) {
        const deck::Unit &hero = hero_collection[selected_hero];
        if (deck_detail) deck_detail->set_text(String(hero.name.c_str()) + " • " + rarity_name(hero.rarity) + (hero.health > 0 ? " • 30 HP" : " • PREVIEW"));
        if (evolution_label) evolution_label->set_text("HERO ARTWORK IS DEFERRED • PLACEHOLDER ONLY");
    } else {
        const deck::Unit &unit = collection[selected_card];
        if (deck_detail) deck_detail->set_text(String(unit.name.c_str()) + (unit.ranged ? " • RANGED" : " • MELEE") + " • " + String::num_int64(unit.attack) + " ATK / " + String::num_int64(unit.health) + " HP");
        if (evolution_label) evolution_label->set_text(evolution_choices[selected_card] < 0 ? "CHOOSE AN EVOLUTION PATH" : (evolution_choices[selected_card] == 0 ? "VANGUARD • +3 HP / -1 ATK" : "HUNTER • +2 ATK / -1 HP"));
    }
    if (vanguard_button) vanguard_button->set_disabled(hero_selected);
    if (hunter_button) hunter_button->set_disabled(hero_selected);
}

void DoomApp::build_shop() {
    if (desktop_layout) { build_shop_desktop(); return; }
    Control *s = screens[SHOP];
    make_header(s, "SHOP", "THE EMBER MARKET");
    const char *tabs[] = {"FEATURED", "CURRENCIES", "GIFTS"};
    for (int i=0;i<3;i++) { shop_tabs[i] = make_button(s, tabs[i], 32+i*224, 192, 208, 54, 510+i, false); shop_tabs[i]->set_modulate(i == 0 ? Color(1,1,1,1) : Color(0.68f,0.74f,0.8f,1)); }
    ui::label(s, "SCROLL FOR MORE SECTIONS", 48, 250, 624, 26, 14, ui::MUTED, false, HORIZONTAL_ALIGNMENT_CENTER);
    shop_scroll = ui::scroll(s, 24, 282, 672, 850, false, true);
    shop_content = ui::scroll_content(shop_scroll, 672, 1360);

    shop_featured = memnew(Control); ui::place(shop_featured, 0, 0, 672, 400); shop_featured->set_mouse_filter(Control::MOUSE_FILTER_IGNORE); shop_content->add_child(shop_featured);
    ui::label(shop_featured, "FEATURED", 28, 8, 616, 34, 24, ui::GOLD, true, HORIZONTAL_ALIGNMENT_LEFT);
    ui::panel(shop_featured, 24, 52, 624, 240, Color(0.035f,0.05f,0.07f,0.94f), ui::GOLD, 18);
    ui::image(shop_featured, "res://assets/ui/emblem-ashen.png", 48, 82, 150, 150);
    ui::label(shop_featured, "ASHEN CACHE", 230, 78, 390, 42, 30, ui::GOLD, true, HORIZONTAL_ALIGNMENT_LEFT);
    ui::label(shop_featured, "3 card fragments\n1 guaranteed rare", 230, 128, 390, 62, 20, ui::TEXT, false, HORIZONTAL_ALIGNMENT_LEFT);
    make_button(shop_featured, "300 GOLD", 230, 204, 390, 62, 500, true);
    ui::panel(shop_featured, 24, 312, 624, 76, Color(0.02f,0.04f,0.06f,0.9f), ui::CYAN, 14, false);
    ui::label(shop_featured, "WEEKLY OFFER • COMING LATER", 48, 326, 430, 46, 20, ui::MUTED, false, HORIZONTAL_ALIGNMENT_LEFT);
    make_button(shop_featured, "PREVIEW", 500, 326, 124, 46, 505, false);

    shop_currency = memnew(Control); ui::place(shop_currency, 0, 420, 672, 340); shop_currency->set_mouse_filter(Control::MOUSE_FILTER_IGNORE); shop_content->add_child(shop_currency);
    ui::label(shop_currency, "CURRENCIES", 28, 8, 616, 34, 24, ui::GOLD, true, HORIZONTAL_ALIGNMENT_LEFT);
    ui::panel(shop_currency, 24, 52, 300, 260, Color(0.025f,0.04f,0.06f,0.94f), ui::CYAN, 16);
    ui::icon(shop_currency, 9, 128, 82, 86, ui::CYAN);
    ui::label(shop_currency, "RUNE BUNDLE", 44, 174, 260, 32, 22, ui::TEXT, true, HORIZONTAL_ALIGNMENT_CENTER);
    ui::label(shop_currency, "2 rune shards", 44, 208, 260, 24, 16, ui::MUTED, false, HORIZONTAL_ALIGNMENT_CENTER);
    make_button(shop_currency, "40 GEMS", 54, 244, 240, 54, 501, false);
    ui::panel(shop_currency, 348, 52, 300, 260, Color(0.025f,0.04f,0.06f,0.94f), ui::GOLD, 16);
    ui::icon(shop_currency, 8, 452, 82, 86, ui::GOLD);
    ui::label(shop_currency, "GOLD POUCH", 368, 174, 260, 32, 22, ui::TEXT, true, HORIZONTAL_ALIGNMENT_CENTER);
    ui::label(shop_currency, "+200 gold", 368, 208, 260, 24, 16, ui::MUTED, false, HORIZONTAL_ALIGNMENT_CENTER);
    make_button(shop_currency, "20 GEMS", 378, 244, 240, 54, 503, false);

    shop_gifts = memnew(Control); ui::place(shop_gifts, 0, 780, 672, 340); shop_gifts->set_mouse_filter(Control::MOUSE_FILTER_IGNORE); shop_content->add_child(shop_gifts);
    ui::label(shop_gifts, "GIFTS", 28, 8, 616, 34, 24, ui::GOLD, true, HORIZONTAL_ALIGNMENT_LEFT);
    ui::panel(shop_gifts, 24, 52, 300, 260, Color(0.025f,0.04f,0.06f,0.94f), ui::GOLD, 16);
    ui::icon(shop_gifts, 8, 128, 82, 86, ui::GOLD);
    ui::label(shop_gifts, "DAILY GIFT", 44, 174, 260, 32, 22, ui::TEXT, true, HORIZONTAL_ALIGNMENT_CENTER);
    ui::label(shop_gifts, "100 gold • one time", 44, 208, 260, 24, 16, ui::MUTED, false, HORIZONTAL_ALIGNMENT_CENTER);
    make_button(shop_gifts, "CLAIM", 54, 244, 240, 54, 502, false);
    ui::panel(shop_gifts, 348, 52, 300, 260, Color(0.025f,0.04f,0.06f,0.94f), ui::CYAN, 16);
    ui::icon(shop_gifts, 12, 452, 82, 86, ui::CYAN);
    ui::label(shop_gifts, "SUPPLY CRATE", 368, 174, 260, 32, 22, ui::TEXT, true, HORIZONTAL_ALIGNMENT_CENTER);
    ui::label(shop_gifts, "1 prototype fragment", 368, 208, 260, 24, 16, ui::MUTED, false, HORIZONTAL_ALIGNMENT_CENTER);
    make_button(shop_gifts, "150 GOLD", 378, 244, 240, 54, 504, false);

    ui::panel(shop_content, 24, 1140, 624, 150, Color(0.02f,0.04f,0.06f,0.9f), Color(0.3f,0.35f,0.4f,0.7f), 16);
    ui::icon(shop_content, 12, 50, 1172, 70, ui::CYAN);
    ui::label(shop_content, "NO REAL PAYMENTS", 144, 1160, 480, 34, 24, ui::GOLD, true, HORIZONTAL_ALIGNMENT_LEFT);
    ui::label(shop_content, "Shop actions are local prototype interactions.", 144, 1202, 480, 54, 18, ui::MUTED, false, HORIZONTAL_ALIGNMENT_LEFT);
}

static HSlider *slider(Control *parent, float x, float y, float w, double value) {
    HSlider *node = memnew(HSlider);
    node->set_min(0); node->set_max(100); node->set_step(1); node->set_value_no_signal(value);
    ui::place(node, x, y, w, 36);
    parent->add_child(node);
    return node;
}

static CheckButton *toggle(Control *parent, float x, float y, bool value) {
    CheckButton *node = memnew(CheckButton);
    node->set_pressed_no_signal(value);
    ui::place(node, x, y, 110, 42);
    parent->add_child(node);
    return node;
}

void DoomApp::build_settings() {
    if (desktop_layout) { build_settings_desktop(); return; }
    Control *s = screens[SETTINGS];
    make_header(s, "SETTINGS", "MAKE IT YOURS");
    ui::panel(s, 40, 210, 640, 238, Color(0.02f,0.04f,0.06f,0.94f), ui::GOLD, 16);
    ui::label(s, "AUDIO", 64, 228, 590, 36, 24, ui::GOLD, true, HORIZONTAL_ALIGNMENT_LEFT);
    ui::label(s, "Master", 64, 282, 180, 34, 20, ui::TEXT);
    ui::label(s, "Music", 64, 332, 180, 34, 20, ui::TEXT);
    ui::label(s, "Effects", 64, 382, 180, 34, 20, ui::TEXT);
    master_slider = slider(s, 250, 282, 390, 80); master_slider->connect("value_changed", callable_mp(this, &DoomApp::on_master));
    music_slider = slider(s, 250, 332, 390, 60); music_slider->connect("value_changed", callable_mp(this, &DoomApp::on_music));
    sfx_slider = slider(s, 250, 382, 390, 80); sfx_slider->connect("value_changed", callable_mp(this, &DoomApp::on_sfx));

    ui::panel(s, 40, 478, 640, 238, Color(0.02f,0.04f,0.06f,0.94f), ui::CYAN, 16);
    ui::label(s, "VISUALS", 64, 496, 590, 36, 24, ui::CYAN, true, HORIZONTAL_ALIGNMENT_LEFT);
    ui::label(s, "VFX / particles", 64, 550, 420, 34, 20, ui::TEXT);
    ui::label(s, "Screen shake", 64, 600, 420, 34, 20, ui::TEXT);
    ui::label(s, "Reduced motion", 64, 650, 420, 34, 20, ui::TEXT);
    vfx_toggle = toggle(s, 560, 546, true); vfx_toggle->connect("toggled", callable_mp(this, &DoomApp::on_vfx));
    shake_toggle = toggle(s, 560, 596, true); shake_toggle->connect("toggled", callable_mp(this, &DoomApp::on_shake));
    reduced_toggle = toggle(s, 560, 646, false); reduced_toggle->connect("toggled", callable_mp(this, &DoomApp::on_reduced));

    ui::panel(s, 40, 746, 640, 190, Color(0.02f,0.04f,0.06f,0.94f), ui::GOLD, 16);
    ui::label(s, "DISPLAY", 64, 764, 590, 36, 24, ui::GOLD, true, HORIZONTAL_ALIGNMENT_LEFT);
    ui::label(s, "Fullscreen", 64, 820, 420, 34, 20, ui::TEXT);
    fullscreen_toggle = toggle(s, 560, 816, false); fullscreen_toggle->connect("toggled", callable_mp(this, &DoomApp::on_fullscreen));
    ui::label(s, "ADAPTIVE • PC / ANDROID • GODOT 4.3+", 64, 872, 590, 28, 16, ui::MUTED);
    make_button(s, "RESET DEFAULTS", 190, 1020, 340, 72, 600, true);
}

void DoomApp::build_battle() {
    if (desktop_layout) { build_battle_desktop(); return; }
    Control *s = screens[BATTLE];
    DoomButton *back = make_button(s, "", 24, 24, 64, 64, 0, false); ui::icon(back, 7, 14, 14, 36, ui::GOLD);
    enemy_hp = ui::label(s, "WRAITH LORD • 30 HP", 110, 28, 500, 42, 24, ui::EMBER, true, HORIZONTAL_ALIGNMENT_CENTER);
    make_button(s, "RESET", 620, 24, 76, 64, 703, false);
    for (int i=0;i<6;i++) {
        int x = 72 + (i%3)*210;
        int y = 120 + (i/3)*220;
        enemy_cards[i] = make_card(s, i, true, 1100+i, x, y, 150, 190, battle.enemy()[i]);
    }
    turn_label = ui::label(s, "YOUR TURN", 120, 570, 480, 58, 34, ui::GOLD, true, HORIZONTAL_ALIGNMENT_CENTER);
    ui::divider(s, 60, 598, 140, ui::GOLD); ui::divider(s, 520, 598, 140, ui::GOLD);
    player_hp = ui::label(s, "ASHEN HERO • 30 HP", 110, 640, 500, 38, 22, ui::CYAN, true, HORIZONTAL_ALIGNMENT_CENTER);
    for (int i=0;i<6;i++) {
        int x = 72 + (i%3)*210;
        int y = 700 + (i/3)*210;
        player_cards[i] = make_card(s, i, false, 1000+i, x, y, 150, 190, battle.player()[i]);
    }
    make_button(s, "SWAP", 40, 1130, 170, 70, 701, false);
    make_button(s, "AUTO", 230, 1130, 170, 70, 702, false);
    make_button(s, "END TURN", 430, 1130, 250, 70, 700, true);
    battle_status = ui::label(s, "Select an ally, then an enemy to attack.", 50, 1210, 620, 34, 16, ui::MUTED, false, HORIZONTAL_ALIGNMENT_CENTER);
}

void DoomApp::refresh_battle() {
    if (turn_label) turn_label->set_text(battle.player_turn() ? "YOUR TURN" : "ENEMY TURN");
    if (player_hp) player_hp->set_text("ASHEN HERO • " + String::num_int64(battle.player_hero()) + " HP");
    if (enemy_hp) enemy_hp->set_text("WRAITH LORD • " + String::num_int64(battle.enemy_hero()) + " HP");
    if (battle_status && battle.outcome() == deck::Outcome::Ongoing) battle_status->set_text("Turn " + String::num_int64(battle.turn()) + " • Select an ally, then an enemy.");
    if (battle.outcome() == deck::Outcome::Victory && battle_status) battle_status->set_text("VICTORY • The gate is yours.");
    if (battle.outcome() == deck::Outcome::Defeat && battle_status) battle_status->set_text("DEFEAT • Rebuild your formation.");

    for (int i=0;i<6;i++) {
        CardView &p = player_cards[i];
        const deck::Unit &pu = battle.player()[i];
        if (p.root) {
            update_card(p, pu, false);
            p.name->set_text(String(pu.name.c_str())); p.attack->set_text(String::num_int64(pu.attack)); p.health->set_text(String::num_int64(pu.health));
            p.tint->set_color(pu.alive() ? faction_color(pu.faction) : Color(0.08f,0.08f,0.1f,0.6f));
            p.icon->set_color(battle.acted(i) ? ui::MUTED : ui::CYAN);
            p.frame->set_modulate(i == selected_player ? Color(1.3f,1.15f,0.7f,1) : (battle.acted(i) ? Color(0.6f,0.65f,0.7f,1) : Color(0.95f,0.95f,1.0f,1)));
            p.hit->set_disabled(!pu.alive());
            p.terrain->set_text(battle.player_terrain()[i] == deck::Terrain::Rune ? "RUNE +1 ATK" : "");
        }
        CardView &e = enemy_cards[i];
        const deck::Unit &eu = battle.enemy()[i];
        if (e.root) {
            update_card(e, eu, true);
            e.name->set_text(String(eu.name.c_str())); e.attack->set_text(String::num_int64(eu.attack)); e.health->set_text(String::num_int64(eu.health));
            e.tint->set_color(eu.alive() ? Color(0.5f,0.08f,0.08f,0.32f) : Color(0.08f,0.08f,0.1f,0.6f));
            e.hit->set_disabled(!eu.alive());
            e.terrain->set_text(battle.enemy_terrain()[i] == deck::Terrain::Ember ? "EMBER • 1 DMG" : "");
        }
    }
}
