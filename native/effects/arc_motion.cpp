#include "arc_motion.hpp"

#include <cmath>

namespace deck_of_doom::effects {

namespace {
constexpr float kPi = 3.14159265358979f;

float Clampf(float v, float lo, float hi) noexcept {
    return v < lo ? lo : (v > hi ? hi : v);
}
} // namespace

void ArcMotion::configure(float x0, float y0, float x1, float y1, float peak_height,
                          float duration_seconds, float spin_turns,
                          bool reduced_motion) noexcept {
    x0_ = x0;
    y0_ = y0;
    x1_ = x1;
    y1_ = y1;
    peak_ = peak_height;
    duration_ = duration_seconds;
    spin_turns_ = spin_turns;
    reduced_ = reduced_motion;
    valid_ = true;
}

ArcSample ArcMotion::sample(float time_seconds) const noexcept {
    ArcSample out;
    if (!valid_) {
        return out;
    }
    if (reduced_) {
        // Static pose: the mid-point of the arc, full opacity, no motion.
        out.x = (x0_ + x1_) * 0.5f;
        out.y = (y0_ + y1_) * 0.5f - peak_ * 0.5f;
        out.spin_radians = 0.0f;
        out.scale = 1.0f;
        out.alpha = 1.0f;
        return out;
    }
    float t = duration_ > 0.0f ? time_seconds / duration_ : 1.0f;
    t = Clampf(t, 0.0f, 1.0f);
    const float inv = 1.0f - t;
    // Control point sits on the midpoint, lifted by the peak height.
    const float cx = (x0_ + x1_) * 0.5f;
    const float cy = (y0_ + y1_) * 0.5f - peak_;
    out.x = inv * inv * x0_ + 2.0f * inv * t * cx + t * t * x1_;
    out.y = inv * inv * y0_ + 2.0f * inv * t * cy + t * t * y1_;
    out.spin_radians = spin_turns_ * 2.0f * kPi * t;
    out.scale = 1.0f + 0.25f * std::sin(kPi * t);
    // Hold full opacity for most of the flight, then fade into the target.
    out.alpha = t < 0.75f ? 1.0f : Clampf((1.0f - t) / 0.25f, 0.0f, 1.0f);
    return out;
}

} // namespace deck_of_doom::effects
