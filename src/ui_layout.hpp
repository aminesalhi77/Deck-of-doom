#pragma once

#include <array>

namespace ui_layout {

constexpr int CAMPAIGN_STAGE_COUNT = 12;
constexpr int CAMPAIGN_BIOME_COUNT = 4;
constexpr int CAMPAIGN_MAP_WIDTH = 1080;
constexpr int CAMPAIGN_MAP_HEIGHT = 2880;
constexpr int CAMPAIGN_VIEW_WIDTH = 672;
constexpr int CAMPAIGN_VIEW_HEIGHT = 760;
constexpr int CAMPAIGN_NODE_SIZE = 96;

struct CampaignStage {
    const char *name;
    int biome;
    int x;
    int y;
};

struct CampaignBiome {
    const char *name;
    const char *subtitle;
    int first_stage;
    int y;
};

inline constexpr std::array<CampaignBiome, CAMPAIGN_BIOME_COUNT> biomes{{
    {"ASHEN COAST", "The first road", 0, 2500},
    {"CINDERWOOD", "Roots and ruin", 3, 1780},
    {"FROST PASS", "The cold crossing", 6, 1060},
    {"VOID CITADEL", "The last gate", 9, 340},
}};

// Stages are horizontal rows; each new biome is higher on the same continuous map.
// The route snakes back so the last stage of a row meets the next biome naturally.
inline constexpr std::array<CampaignStage, CAMPAIGN_STAGE_COUNT> stages{{
    {"ASHEN GATE", 0, 170, 2500},
    {"SALT ROAD", 0, 540, 2500},
    {"EMBER FORD", 0, 910, 2500},
    {"CINDERWOOD", 1, 910, 1780},
    {"ROOTWATCH", 1, 540, 1780},
    {"HOLLOW SHRINE", 1, 170, 1780},
    {"FROST PASS", 2, 170, 1060},
    {"GLASS BRIDGE", 2, 540, 1060},
    {"ICEBOUND KEEP", 2, 910, 1060},
    {"VOID GATE", 3, 910, 340},
    {"WARDEN'S KEEP", 3, 540, 340},
    {"BLACK CITADEL", 3, 170, 340},
}};

inline constexpr int campaign_scroll_x(int stage) {
    return stage >= 0 && stage < CAMPAIGN_STAGE_COUNT
        ? (stages[stage].x - CAMPAIGN_VIEW_WIDTH / 2 < 0 ? 0 :
           (stages[stage].x - CAMPAIGN_VIEW_WIDTH / 2 > CAMPAIGN_MAP_WIDTH - CAMPAIGN_VIEW_WIDTH ?
            CAMPAIGN_MAP_WIDTH - CAMPAIGN_VIEW_WIDTH : stages[stage].x - CAMPAIGN_VIEW_WIDTH / 2))
        : 0;
}

inline constexpr int campaign_scroll_y(int stage) {
    return stage >= 0 && stage < CAMPAIGN_STAGE_COUNT
        ? (stages[stage].y - CAMPAIGN_VIEW_HEIGHT / 2 < 0 ? 0 :
           (stages[stage].y - CAMPAIGN_VIEW_HEIGHT / 2 > CAMPAIGN_MAP_HEIGHT - CAMPAIGN_VIEW_HEIGHT ?
            CAMPAIGN_MAP_HEIGHT - CAMPAIGN_VIEW_HEIGHT : stages[stage].y - CAMPAIGN_VIEW_HEIGHT / 2))
        : 0;
}

} // namespace ui_layout
