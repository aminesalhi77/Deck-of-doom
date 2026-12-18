#pragma once

namespace deck_of_doom::effects {

// Decaying screen-shake offsets for presentation impact. Pure visual state:
// intensities are caller-provided screen units, never derived from damage or
// any gameplay value. Reduced motion always reports a stationary field.
class ShakeField {
public:
    void trigger(float intensity, float duration_seconds, bool reduced_motion) noexcept;
    void advance(float delta_seconds) noexcept;
    void clear() noexcept;

    bool active() const noexcept;
    float offset_x() const noexcept;
    float offset_y() const noexcept;
    bool reduced() const noexcept { return reduced_; }

private:
    float elapsed_ = 0.0f;
    float intensity_ = 0.0f;
    float duration_ = 0.0f;
    bool reduced_ = false;
};

} // namespace deck_of_doom::effects
