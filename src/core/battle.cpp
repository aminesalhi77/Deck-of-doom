#include "battle.hpp"

#include <algorithm>
#include <utility>

namespace deck {

BattleState::BattleState() { reset(); }

void BattleState::reset() {
    player_ = {{
        {0, "Wolf Rider", 4, 12, 12, false, 0, Rarity::Rare},
        {1, "Ash Oracle", 3, 10, 10, true, 1, Rarity::Epic},
        {2, "Iron Warden", 5, 15, 15, false, 2, Rarity::Uncommon},
        {3, "Cinder Mage", 6, 9, 9, true, 3, Rarity::Rare},
        {4, "Dusk Archer", 4, 10, 10, true, 1, Rarity::Common},
        {5, "Grave Sentinel", 3, 13, 13, false, 2, Rarity::Legendary},
    }};
    enemy_ = {{
        {10, "Ash Hound", 3, 10, 10, false, 3, Rarity::Common},
        {11, "Ruin Guard", 4, 12, 12, false, 2, Rarity::Uncommon},
        {12, "Wisp", 2, 8, 8, true, 1, Rarity::Rare},
        {13, "Cinder Imp", 3, 9, 9, true, 3, Rarity::Rare},
        {14, "Bone Knight", 5, 13, 13, false, 2, Rarity::Epic},
        {15, "Void Acolyte", 4, 11, 11, true, 0, Rarity::Legendary},
    }};
    player_terrain_.fill(Terrain::None);
    enemy_terrain_.fill(Terrain::None);
    player_terrain_[1] = Terrain::Rune;
    enemy_terrain_[3] = Terrain::Ember;
    events_.clear();
    acted_.fill(false);
    turn_ = 1;
    player_turn_ = true;
    swap_available_ = true;
    player_hero_ = 30;
    enemy_hero_ = 30;
    outcome_ = Outcome::Ongoing;
}

bool BattleState::can_attack(int player_slot, int enemy_slot) const {
    return outcome_ == Outcome::Ongoing && player_turn_ && player_slot >= 0 && player_slot < BOARD_SIZE &&
           enemy_slot >= 0 && enemy_slot < BOARD_SIZE && player_[player_slot].alive() && enemy_[enemy_slot].alive() && !acted_[player_slot];
}

void BattleState::damage(Unit &unit, int amount, Side side, int slot) {
    if (!unit.alive() || amount <= 0) return;
    unit.health = std::max(0, unit.health - amount);
    events_.push_back({BattleEvent::Kind::Attack, side, -1, slot, amount, unit.name + " takes " + std::to_string(amount) + " damage"});
    if (unit.health == 0) {
        events_.push_back({BattleEvent::Kind::Death, side, -1, slot, 0, unit.name + " falls"});
    }
}

bool BattleState::attack(int player_slot, int enemy_slot) {
    if (!can_attack(player_slot, enemy_slot)) return false;
    acted_[player_slot] = true;
    Unit &attacker = player_[player_slot];
    Unit &target = enemy_[enemy_slot];
    int bonus = player_terrain_[player_slot] == Terrain::Rune ? 1 : 0;
    int damage_amount = attacker.attack + bonus;
    damage(target, damage_amount, Side::Enemy, enemy_slot);
    events_.push_back({BattleEvent::Kind::Attack, Side::Player, player_slot, enemy_slot, damage_amount, attacker.name + " attacks " + target.name});
    if (target.alive() && !attacker.ranged) {
        damage(attacker, target.attack, Side::Player, player_slot);
    }
    check_outcome();
    return true;
}

bool BattleState::swap(int first, int second) {
    if (!player_turn_ || !swap_available_ || first == second || first < 0 || second < 0 || first >= BOARD_SIZE || second >= BOARD_SIZE) return false;
    if (!player_[first].alive() || !player_[second].alive()) return false;
    std::swap(player_[first], player_[second]);
    std::swap(acted_[first], acted_[second]);
    swap_available_ = false;
    events_.push_back({BattleEvent::Kind::Swap, Side::Player, first, second, 0, "Formation swapped"});
    return true;
}

bool BattleState::evolve(int slot, int path) {
    if (slot < 0 || slot >= BOARD_SIZE || path < 0 || path > 1 || !player_[slot].alive()) return false;
    Unit &unit = player_[slot];
    if (path == 0) {
        unit.max_health += 3;
        unit.health += 3;
        unit.attack = std::max(1, unit.attack - 1);
    } else {
        unit.attack += 2;
        unit.max_health = std::max(1, unit.max_health - 1);
        unit.health = std::min(unit.health, unit.max_health);
    }
    return true;
}

void BattleState::resolve_terrain(Side side) {
    auto &units = side == Side::Player ? player_ : enemy_;
    auto &terrain = side == Side::Player ? player_terrain_ : enemy_terrain_;
    for (int i = 0; i < BOARD_SIZE; ++i) {
        if (!units[i].alive()) continue;
        if (terrain[i] == Terrain::Ember) {
            damage(units[i], 1, side, i);
            events_.push_back({BattleEvent::Kind::Terrain, side, -1, i, 1, "Ember tile burns " + units[i].name});
        } else if (terrain[i] == Terrain::Rune && units[i].health < units[i].max_health) {
            units[i].health = std::min(units[i].max_health, units[i].health + 1);
            events_.push_back({BattleEvent::Kind::Terrain, side, -1, i, 1, "Rune tile restores 1 health"});
        }
    }
}

void BattleState::enemy_turn() {
    for (int i = 0; i < BOARD_SIZE; ++i) {
        if (!enemy_[i].alive()) continue;
        int target = -1;
        for (int j = 0; j < BOARD_SIZE; ++j) {
            if (player_[j].alive() && (target < 0 || player_[j].health < player_[target].health)) target = j;
        }
        if (target < 0) break;
        Unit &attacker = enemy_[i];
        Unit &defender = player_[target];
        damage(defender, attacker.attack, Side::Player, target);
        events_.push_back({BattleEvent::Kind::Attack, Side::Enemy, i, target, attacker.attack, attacker.name + " attacks " + defender.name});
        if (defender.alive() && !attacker.ranged) damage(attacker, defender.attack, Side::Enemy, i);
        if (outcome_ != Outcome::Ongoing) break;
    }
}

bool BattleState::end_turn() {
    if (!player_turn_ || outcome_ != Outcome::Ongoing) return false;
    player_turn_ = false;
    events_.push_back({BattleEvent::Kind::Turn, Side::Enemy, -1, -1, 0, "Enemy turn"});
    resolve_terrain(Side::Enemy);
    enemy_turn();
    resolve_terrain(Side::Player);
    check_outcome();
    if (outcome_ == Outcome::Ongoing) {
        ++turn_;
        player_turn_ = true;
        swap_available_ = true;
        acted_.fill(false);
        events_.push_back({BattleEvent::Kind::Turn, Side::Player, -1, -1, 0, "Your turn"});
    }
    return true;
}

void BattleState::check_outcome() {
    bool enemy_alive = std::any_of(enemy_.begin(), enemy_.end(), [](const Unit &u) { return u.alive(); });
    bool player_alive = std::any_of(player_.begin(), player_.end(), [](const Unit &u) { return u.alive(); });
    if (!enemy_alive) {
        enemy_hero_ = 0;
        outcome_ = Outcome::Victory;
        events_.push_back({BattleEvent::Kind::Victory, Side::Player, -1, -1, 0, "Victory! The gate is yours."});
    } else if (!player_alive) {
        player_hero_ = 0;
        outcome_ = Outcome::Defeat;
        events_.push_back({BattleEvent::Kind::Defeat, Side::Enemy, -1, -1, 0, "Defeat. Rebuild your formation."});
    }
}

} // namespace deck
