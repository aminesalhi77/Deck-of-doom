#include "core/battle.hpp"
#include "ui_layout.hpp"

#include <cassert>
#include <iostream>

int main() {
    deck::BattleState battle;
    assert(battle.turn() == 1);
    assert(battle.player_turn());
    assert(battle.player().size() == 6 && battle.enemy().size() == 6);
    assert(battle.player()[0].rarity == deck::Rarity::Rare);
    assert(battle.player()[4].rarity == deck::Rarity::Common);
    assert(battle.player()[5].rarity == deck::Rarity::Legendary);
    assert(!battle.player()[0].hero);
    assert(ui_layout::CAMPAIGN_STAGE_COUNT == 12);
    assert(ui_layout::stages[0].y > ui_layout::stages[11].y);
    assert(ui_layout::stages[0].x < ui_layout::stages[2].x);
    assert(ui_layout::campaign_scroll_x(0) == 0);
    assert(ui_layout::campaign_scroll_x(2) == ui_layout::CAMPAIGN_MAP_WIDTH - ui_layout::CAMPAIGN_VIEW_WIDTH);
    assert(ui_layout::campaign_scroll_x(0, 808) == 0);
    assert(ui_layout::campaign_scroll_x(2, 808) == ui_layout::CAMPAIGN_MAP_WIDTH - 808);
    assert(ui_layout::campaign_scroll_x(2, 1200) == 0);
    assert(ui_layout::campaign_scroll_y(0, 506) == ui_layout::stages[0].y - 253);
    assert(ui_layout::campaign_scroll_y(11, 506) == 87);
    assert(ui_layout::campaign_scroll_y(11, 760) == 0);
    assert(!battle.attack(-1, 0));
    assert(!battle.attack(0, 99));
    assert(battle.attack(1, 0)); // ranged, rune bonus, no counterattack
    assert(battle.enemy()[0].health == 6);
    assert(battle.player()[1].health == 10);
    assert(battle.acted(1));
    assert(!battle.attack(1, 0));
    assert(battle.swap(0, 2));
    assert(!battle.swap(0, 2));
    assert(battle.player()[0].name == "Iron Warden");
    assert(battle.end_turn());
    assert(battle.turn() == 2);
    assert(battle.swap_available());
    battle.reset();
    assert(battle.player()[0].name == "Wolf Rider");
    assert(battle.enemy()[0].health == 10);
    assert(battle.evolve(0, 0));
    assert(battle.player()[0].health == 15 && battle.player()[0].attack == 3);
    battle.reset();
    assert(battle.evolve(0, 1));
    assert(battle.player()[0].health == 11 && battle.player()[0].attack == 6);
    std::cout << "core tests passed\n";
    return 0;
}
