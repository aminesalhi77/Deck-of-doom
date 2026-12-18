#pragma once

namespace deck_of_doom::effects {

// Quadratic-bezier screen-space arc used by coin flights and battle
// projectiles. Pure visual interpolation: no game object is retained and no
// gameplay value is read or written. Reduced motion freezes the arc to a
// single static mid-flight pose.
struct ArcSample {
    float x = 0.0f;
    float y = 0.0f;
    float spin_radians = 0.0f;
    float scale = 1.0f;
    float alpha = 1.0f;
};

class ArcMotion {
public:
    // peak_height lifts the control point above the straight line (positive =
    // arc travels upward on screen-space y-down coordinates when negative? we
    // define peak as a positive lift toward smaller y). duration <= 0 treats
    // any sample as the arrival state.
    void configure(float x0, float y0, float x1, float y1, float peak_height,
                   float duration_seconds, float spin_turns,
                   bool reduced_motion) noexcept;

    // time_seconds is elapsed since configure(); values outside the duration
    // are clamped to the ends of the arc.
    ArcSample sample(float time_seconds) const noexcept;

    bool valid() const noexcept { return valid_; }
    bool reduced() const noexcept { return reduced_; }

private:
    float x0_ = 0.0f;
    float y0_ = 0.0f;
    float x1_ = 0.0f;
    float y1_ = 0.0f;
    float peak_ = 0.0f;
    float duration_ = 0.0f;
    float spin_turns_ = 0.0f;
    bool reduced_ = false;
    bool valid_ = false;
};

} // namespace deck_of_doom::effects
