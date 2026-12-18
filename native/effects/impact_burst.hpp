#pragma once

#include <array>
#include <cstddef>

namespace deck_of_doom::effects {

// Pure visual state. This class never reads or mutates game/combat state.
struct Spark {
    float x = 0.0f;
    float y = 0.0f;
    float velocity_x = 0.0f;
    float velocity_y = 0.0f;
    float opacity = 0.0f;
};

class ImpactBurst {
public:
    static constexpr std::size_t max_sparks = 24;
    static constexpr float duration_seconds = 0.60f;

    // Positions are in caller-defined screen units; no game object is retained.
    void start(float origin_x, float origin_y, bool reduced_motion) noexcept;
    void advance(float delta_seconds) noexcept;
    void clear() noexcept;
    bool active() const noexcept { return active_; }
    std::size_t count() const noexcept { return count_; }
    const Spark &spark(std::size_t index) const noexcept { return sparks_[index]; }

private:
    std::array<Spark, max_sparks> sparks_{};
    std::size_t count_ = 0;
    float elapsed_ = 0.0f;
    bool active_ = false;
};

} // namespace deck_of_doom::effects
