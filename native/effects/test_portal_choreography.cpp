#include "portal_choreography.hpp"

#include <cmath>
#include <cstdio>

namespace {
int failures = 0;

void Check(bool ok, const char *what) {
    if (!ok) {
        ++failures;
        std::printf("FAIL: %s\n", what);
    }
}

bool Finite(float value) {
    return std::isfinite(value);
}
} // namespace

int main() {
    using deck_of_doom::effects::PortalChoreography;

    PortalChoreography effect;
    Check(effect.tier() == 0 && effect.particle_count() == 10, "default tier is Verdant with bounded particles");
    const auto idle_particle = effect.particle(0);
    Check(Finite(idle_particle.x) && Finite(idle_particle.y)
          && idle_particle.opacity >= 0.0f && idle_particle.opacity <= 0.52f,
          "idle particle sample is finite and low energy");
    Check(effect.particle(-1).opacity == 0.0f && effect.particle(24).opacity == 0.0f,
          "invalid particle indices return an empty sample");

    effect.advance(0.1f, 0.8f, false);
    const auto moving_particle = effect.particle(0);
    Check(std::fabs(moving_particle.x - idle_particle.x) > 0.01f
          || std::fabs(moving_particle.y - idle_particle.y) > 0.01f,
          "C++ portal particles advance with time");
    const auto charged_ring = effect.ring(0);
    Check(charged_ring.opacity > 0.18f && charged_ring.opacity <= 0.34f,
          "ring charge stays restrained and bounded");
    const auto charged_glow = effect.glow();
    Check(charged_glow.opacity <= 0.27f && charged_glow.opacity >= 0.12f,
          "portal glow stays below the low-brightness ceiling");

    const int counts[] = {10, 14, 18, 24};
    for (int tier = 0; tier < PortalChoreography::tier_count; ++tier) {
        effect.configure(tier);
        Check(effect.tier() == tier && effect.particle_count() == counts[tier],
              "each rarity configures its own bounded particle density");
        const auto first = effect.particle(0);
        effect.advance(0.06f, 0.6f, false);
        const auto second = effect.particle(0);
        Check(std::fabs(first.x - second.x) > 0.001f || std::fabs(first.y - second.y) > 0.001f,
              "each rarity motion profile animates through C++ sampling");
    }

    effect.configure(3);
    effect.advance(0.0f, 1.2f, true);
    const auto calm_before = effect.particle(0);
    effect.advance(5.0f, 1.2f, true);
    const auto calm_after = effect.particle(0);
    Check(effect.particle_count() == 6
          && std::fabs(calm_before.x - calm_after.x) < 0.001f
          && std::fabs(calm_before.y - calm_after.y) < 0.001f,
          "reduced motion uses a stationary low-density effect");
    Check(effect.ring(0).rotation == 0.0f, "reduced motion freezes ring rotation");

    effect.configure(999);
    effect.advance(0.0f, 0.0f, false);
    Check(effect.tier() == 3 && effect.particle_count() == 24,
          "tier configuration clamps to the supported Legendary profile");

    if (failures == 0) {
        std::puts("PORTAL_CHOREOGRAPHY_OK");
        return 0;
    }
    return 1;
}
