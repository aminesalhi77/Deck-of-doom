#pragma once

#include <array>

namespace deck_of_doom::effects {

struct PortalParticleSample {
    float x = 260.0f;
    float y = 260.0f;
    float opacity = 0.0f;
    float scale = 0.05f;
    float rotation = 0.0f;
};

struct PortalRingSample {
    float rotation = 0.0f;
    float scale = 0.32f;
    float opacity = 0.0f;
};

struct PortalGlowSample {
    float scale = 0.45f;
    float opacity = 0.0f;
    float pulse = 0.0f;
};

// Presentation-only 2D portal choreography. It knows nothing about pulls,
// rarity rates, card state, saves, or combat.
class PortalChoreography {
public:
    static constexpr int tier_count = 4;
    static constexpr int max_particles = 24;
    static constexpr int ring_count = 3;

    void configure(int tier_index) noexcept;
    void advance(float delta_seconds, float progress, bool reduced_motion) noexcept;

    int tier() const noexcept { return tier_; }
    int particle_count() const noexcept;
    PortalParticleSample particle(int index) const noexcept;
    PortalRingSample ring(int index) const noexcept;
    PortalGlowSample glow() const noexcept;
    float elapsed() const noexcept { return elapsed_; }

private:
    int tier_ = 0;
    float elapsed_ = 0.0f;
    float progress_ = 0.0f;
    bool reduced_motion_ = false;
};

} // namespace deck_of_doom::effects
