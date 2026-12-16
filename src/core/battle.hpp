#pragma once

#include <array>
#include <string>
#include <vector>

namespace deck {

constexpr int BOARD_SIZE = 6;

enum class Terrain { None, Rune, Ember, Frost };

enum class Side { Player, Enemy };

enum class Outcome { Ongoing, Victory, Defeat };
enum class Rarity { Common, Uncommon, Rare, Epic, Legendary };

struct Unit {
    int id = -1;
    std::string name;
    int attack = 0;
    int health = 0;
    int max_health = 0;
    bool ranged = false;
    int faction = 0;
    Rarity rarity = Rarity::Common;
    bool hero = false;
    bool alive() const { return id >= 0 && health > 0; }
};

struct BattleEvent {
    enum class Kind { Attack, Death, Terrain, Swap, Turn, Victory, Defeat };
    Kind kind;
    Side side;
    int from = -1;
    int to = -1;
    int amount = 0;
    std::string message;
};

class BattleState {
public:
    BattleState();
    void reset();
    bool attack(int player_slot, int enemy_slot);
    bool swap(int first, int second);
    bool evolve(int slot, int path);
    bool end_turn();
    bool can_attack(int player_slot, int enemy_slot) const;
    Outcome outcome() const { return outcome_; }
    int turn() const { return turn_; }
    bool player_turn() const { return player_turn_; }
    int player_hero() const { return player_hero_; }
    int enemy_hero() const { return enemy_hero_; }
    bool swap_available() const { return swap_available_; }
    bool acted(int slot) const { return slot >= 0 && slot < BOARD_SIZE && acted_[slot]; }
    const std::array<Unit, BOARD_SIZE> &player() const { return player_; }
    const std::array<Unit, BOARD_SIZE> &enemy() const { return enemy_; }
    const std::array<Terrain, BOARD_SIZE> &player_terrain() const { return player_terrain_; }
    const std::array<Terrain, BOARD_SIZE> &enemy_terrain() const { return enemy_terrain_; }
    const std::vector<BattleEvent> &events() const { return events_; }
    void clear_events() { events_.clear(); }

private:
    std::array<Unit, BOARD_SIZE> player_{};
    std::array<Unit, BOARD_SIZE> enemy_{};
    std::array<Terrain, BOARD_SIZE> player_terrain_{};
    std::array<Terrain, BOARD_SIZE> enemy_terrain_{};
    std::array<bool, BOARD_SIZE> acted_{};
    std::vector<BattleEvent> events_;
    int turn_ = 1;
    bool player_turn_ = true;
    bool swap_available_ = true;
    int player_hero_ = 30;
    int enemy_hero_ = 30;
    Outcome outcome_ = Outcome::Ongoing;
    void damage(Unit &unit, int amount, Side side, int slot);
    void resolve_terrain(Side side);
    void check_outcome();
    void enemy_turn();
};

} // namespace deck
