#include "impact_burst.hpp"

#include <algorithm>
#include <cmath>

namespace deck_of_doom::effects {
namespace {
constexpr float pi = 3.14159265358979323846f;
}

void ImpactBurst::start(float origin_x, float origin_y, bool reduced_motion) noexcept {
    clear();
    // Ignore invalid inputs instead of allowing NaNs to enter the renderer.
    if (!std::isfinite(origin_x) || !std::isfinite(origin_y)) return;
    count_ = reduced_motion ? 1 : 16;
    active_ = true;
    for (std::size_t i = 0; i < count_; ++i) {
        const float angle = 2.0f * pi * static_cast<float>(i) / static_cast<float>(count_);
        const float speed = reduced_motion ? 0.0f : 60.0f + 12.0f * static_cast<float>(i % 4);
        sparks_[i] = {origin_x, origin_y, std::cos(angle) * speed,
                      std::sin(angle) * speed, 1.0f};
    }
}

void ImpactBurst::advance(float delta_seconds) noexcept {
    if (!active_ || !std::isfinite(delta_seconds) || delta_seconds <= 0.0f) return;
    const float step = std::min(delta_seconds, duration_seconds - elapsed_);
    elapsed_ += step;
    if (elapsed_ >= duration_seconds) {
        clear();
        return;
    }
    const float opacity = 1.0f - elapsed_ / duration_seconds;
    for (std::size_t i = 0; i < count_; ++i) {
        auto &spark = sparks_[i];
        spark.x += spark.velocity_x * step;
        spark.y += spark.velocity_y * step;
        spark.opacity = opacity;
    }
}

void ImpactBurst::clear() noexcept {
    count_ = 0;
    elapsed_ = 0.0f;
    active_ = false;
}

} // namespace deck_of_doom::effects
