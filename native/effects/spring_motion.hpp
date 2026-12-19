#pragma once

namespace deck_of_doom::effects {

// Critically/under-damped scalar spring used by UI presentation easing
// (nav-rail slab, backdrop parallax pan — GAME_RULES section 39). Pure
// visual interpolation: only a screen value, a target and timing constants
// are ever supplied; no game state is read or written. Reduced motion
// snaps the value straight to the target on the next step.
class SpringMotion {
public:
    // stiffness/damping follow the oil-ui feel table (e.g. click 350-400 /
    // 10-15, flow 150-200 / 30-40). reduced_motion freezes travel.
    void configure(float value, float target, float stiffness, float damping,
                   bool reduced_motion) noexcept;

    void set_target(float target) noexcept;

    // Semi-implicit Euler with fixed 1/240 s substeps so frame-time spikes
    // cannot make the spring explode.
    void step(float delta_seconds) noexcept;

    float value() const noexcept { return value_; }
    float velocity() const noexcept { return velocity_; }
    float target() const noexcept { return target_; }

    // True once position and velocity are both inside epsilon of rest.
    bool settled(float epsilon = 0.005f) const noexcept;

    bool reduced() const noexcept { return reduced_; }

private:
    float value_ = 0.0f;
    float velocity_ = 0.0f;
    float target_ = 0.0f;
    float stiffness_ = 350.0f;
    float damping_ = 12.0f;
    bool reduced_ = false;
};

} // namespace deck_of_doom::effects
