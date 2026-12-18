#include "shake_field.hpp"

#include <cmath>

namespace deck_of_doom::effects {

namespace {
constexpr float kPi = 3.14159265358979f;
}

void ShakeField::trigger(float intensity, float duration_seconds, bool reduced_motion) noexcept {
    intensity_ = intensity < 0.0f ? 0.0f : intensity;
    duration_ = duration_seconds < 0.0f ? 0.0f : duration_seconds;
    elapsed_ = 0.0f;
    reduced_ = reduced_motion;
}

void ShakeField::advance(float delta_seconds) noexcept {
    if (delta_seconds > 0.0f) {
        elapsed_ += delta_seconds;
    }
}

void ShakeField::clear() noexcept {
    elapsed_ = 0.0f;
    intensity_ = 0.0f;
    duration_ = 0.0f;
}

bool ShakeField::active() const noexcept {
    return !reduced_ && duration_ > 0.0f && elapsed_ < duration_;
}

float ShakeField::offset_x() const noexcept {
    if (!active()) {
        return 0.0f;
    }
    const float e = elapsed_ / duration_;
    const float envelope = (1.0f - e) * (1.0f - e);
    // Two incommensurate frequencies keep the motion from reading as a wobble.
    return intensity_ * envelope * std::sin(elapsed_ * 47.0f + 1.3f);
}

float ShakeField::offset_y() const noexcept {
    if (!active()) {
        return 0.0f;
    }
    const float e = elapsed_ / duration_;
    const float envelope = (1.0f - e) * (1.0f - e);
    return intensity_ * envelope * std::sin(elapsed_ * 61.0f + 0.7f) * 0.8f;
}

} // namespace deck_of_doom::effects
