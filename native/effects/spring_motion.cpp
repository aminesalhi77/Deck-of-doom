#include "spring_motion.hpp"

#include <cmath>

namespace deck_of_doom::effects {

namespace {
constexpr float kMaxStep = 1.0f / 240.0f;
constexpr float kMaxDelta = 0.25f; // clamp huge frame gaps (tab switches)
constexpr int kMaxSubsteps = 64;
} // namespace

void SpringMotion::configure(float value, float target, float stiffness, float damping,
                             bool reduced_motion) noexcept {
    value_ = value;
    target_ = target;
    velocity_ = 0.0f;
    stiffness_ = stiffness > 0.0f ? stiffness : 350.0f;
    damping_ = damping >= 0.0f ? damping : 12.0f;
    reduced_ = reduced_motion;
    if (reduced_) {
        value_ = target_;
    }
}

void SpringMotion::set_target(float target) noexcept {
    target_ = target;
}

void SpringMotion::step(float delta_seconds) noexcept {
    if (reduced_) {
        value_ = target_;
        velocity_ = 0.0f;
        return;
    }
    float remaining = delta_seconds < 0.0f ? 0.0f : delta_seconds;
    if (remaining > kMaxDelta) {
        remaining = kMaxDelta;
    }
    int substeps = static_cast<int>(remaining / kMaxStep) + 1;
    if (substeps > kMaxSubsteps) {
        substeps = kMaxSubsteps;
    }
    const float dt = remaining / static_cast<float>(substeps);
    for (int i = 0; i < substeps; ++i) {
        const float accel = stiffness_ * (target_ - value_) - damping_ * velocity_;
        velocity_ += accel * dt;
        value_ += velocity_ * dt;
    }
    if (!std::isfinite(value_) || !std::isfinite(velocity_)) {
        value_ = target_;
        velocity_ = 0.0f;
    }
}

bool SpringMotion::settled(float epsilon) const noexcept {
    return std::fabs(target_ - value_) <= epsilon && std::fabs(velocity_) <= epsilon;
}

} // namespace deck_of_doom::effects
