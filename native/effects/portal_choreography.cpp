#include "portal_choreography.hpp"

#include <algorithm>
#include <cmath>

namespace deck_of_doom::effects {
namespace {
constexpr float pi = 3.14159265358979323846f;
constexpr float tau = 2.0f * pi;

struct TierProfile {
    int particles;
    float spin;
    float radius_x;
    float radius_y;
    float phase;
    float pulse_rate;
};

constexpr std::array<TierProfile, PortalChoreography::tier_count> profiles{{
    // Verdant, Azure, Violet, Rainbow: visibly moving, but increasingly brisk.
    {10, 0.42f, 106.0f, 78.0f, 0.18f, 0.92f},
    {14, -0.58f, 116.0f, 88.0f, 0.74f, 1.15f},
    {18, 0.72f, 110.0f, 82.0f, 1.28f, 1.38f},
    {24, 0.86f, 124.0f, 92.0f, 1.86f, 1.70f},
}};

int clamp_tier(int value) noexcept {
    return std::clamp(value, 0, PortalChoreography::tier_count - 1);
}

float smooth_pulse(float time, float rate, float phase) noexcept {
    return 0.5f + 0.5f * std::sin(time * rate + phase);
}
} // namespace

void PortalChoreography::configure(int tier_index) noexcept {
    tier_ = clamp_tier(tier_index);
    elapsed_ = 0.0f;
    progress_ = 0.0f;
}

void PortalChoreography::advance(float delta_seconds, float progress, bool reduced_motion) noexcept {
    reduced_motion_ = reduced_motion;
    if (std::isfinite(progress)) {
        progress_ = std::clamp(progress, 0.0f, 1.6f);
    }
    if (reduced_motion_ || !std::isfinite(delta_seconds) || delta_seconds <= 0.0f) return;
    elapsed_ += std::clamp(delta_seconds, 0.0f, 0.1f);
    if (!std::isfinite(elapsed_)) elapsed_ = 0.0f;
}

int PortalChoreography::particle_count() const noexcept {
    return reduced_motion_ ? 6 : profiles[static_cast<std::size_t>(tier_)].particles;
}

PortalParticleSample PortalChoreography::particle(int index) const noexcept {
    const int count = particle_count();
    if (index < 0 || index >= count) return {};

    const TierProfile &profile = profiles[static_cast<std::size_t>(tier_)];
    const float slot = static_cast<float>(index) / static_cast<float>(count);
    const float angle = tau * slot + elapsed_ * profile.spin + profile.phase;
    const float phase = smooth_pulse(elapsed_, profile.pulse_rate, static_cast<float>(index) * 1.71f + profile.phase);
    const float heat = std::clamp(progress_ / 1.6f, 0.0f, 1.0f);
    const float radial_wave = reduced_motion_ ? 0.0f : 7.0f * std::sin(elapsed_ * 0.74f + static_cast<float>(index) * 0.93f);
    const float rx = profile.radius_x + radial_wave + heat * 7.0f;
    const float ry = profile.radius_y + radial_wave * 0.55f + heat * 5.0f;
    const float alpha = reduced_motion_ ? 0.19f : std::clamp(0.16f + phase * 0.22f + heat * 0.12f, 0.0f, 0.56f);
    const float scale = 0.052f + (0.5f + 0.5f * std::sin(elapsed_ * 1.2f + static_cast<float>(index))) * 0.032f;
    const float rotation = reduced_motion_ ? 0.0f : angle + pi * 0.5f;
    return {
        260.0f + std::cos(angle) * rx,
        260.0f + std::sin(angle) * ry,
        alpha,
        scale,
        rotation,
    };
}

PortalRingSample PortalChoreography::ring(int index) const noexcept {
    if (index < 0 || index >= ring_count) return {};
    const TierProfile &profile = profiles[static_cast<std::size_t>(tier_)];
    const float pulse = smooth_pulse(elapsed_, profile.pulse_rate * 0.72f, static_cast<float>(index) * 1.9f + profile.phase);
    const float heat = std::clamp(progress_ / 1.6f, 0.0f, 1.0f);
    const float direction = index == 1 ? -0.62f : (index == 2 ? 0.38f : 1.0f);
    const float rotation = reduced_motion_ ? 0.0f : elapsed_ * profile.spin * direction;
    const float base_scale = index == 0 ? 0.33f : (index == 1 ? 0.39f : 0.28f);
    const float scale = base_scale + (reduced_motion_ ? 0.0f : 0.012f * (pulse - 0.5f)) + heat * 0.018f;
    const float base_opacity = index == 1 ? 0.12f : 0.18f;
    const float opacity = std::clamp(base_opacity + pulse * 0.08f + heat * 0.07f, 0.0f, 0.34f);
    return {rotation, scale, opacity};
}

PortalGlowSample PortalChoreography::glow() const noexcept {
    const TierProfile &profile = profiles[static_cast<std::size_t>(tier_)];
    const float pulse = reduced_motion_ ? 0.5f : smooth_pulse(elapsed_, profile.pulse_rate * 0.55f, profile.phase);
    const float heat = std::clamp(progress_ / 1.6f, 0.0f, 1.0f);
    const float scale = 0.44f + (reduced_motion_ ? 0.0f : pulse * 0.05f) + heat * 0.04f;
    const float opacity = 0.12f + pulse * 0.05f + heat * 0.08f;
    return {scale, std::clamp(opacity, 0.0f, 0.27f), pulse};
}

} // namespace deck_of_doom::effects
