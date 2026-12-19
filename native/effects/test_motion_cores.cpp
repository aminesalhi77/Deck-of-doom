// Standalone test for the pass-7/9 motion cores (no Godot dependencies).
// Build & run (one line):
//   c++ -std=c++17 -Wall -Wextra -Werror -pedantic native/effects/arc_motion.cpp
//   native/effects/shake_field.cpp native/effects/spring_motion.cpp
//   native/effects/test_motion_cores.cpp -o /tmp/deck-motion-test
//   && /tmp/deck-motion-test

#include "arc_motion.hpp"
#include "frame_beam.hpp"
#include "shake_field.hpp"
#include "spring_motion.hpp"

#include <cmath>
#include <cstdio>
#include <vector>

namespace {
int failures = 0;

void Check(bool ok, const char* what) {
    if (!ok) {
        ++failures;
        std::printf("FAIL: %s\n", what);
    }
}

bool Near(float a, float b, float eps = 0.001f) {
    return std::fabs(a - b) <= eps;
}
} // namespace

int main() {
    using deck_of_doom::effects::ArcMotion;
    using deck_of_doom::effects::ShakeField;

    // Arc endpoints and mid-flight lift.
    ArcMotion arc;
    arc.configure(0.0f, 0.0f, 100.0f, 0.0f, 40.0f, 1.0f, 1.0f, false);
    Check(arc.valid() && !arc.reduced(), "arc configured");
    auto start = arc.sample(0.0f);
    Check(Near(start.x, 0.0f) && Near(start.y, 0.0f), "arc starts at origin");
    auto end = arc.sample(1.0f);
    Check(Near(end.x, 100.0f) && Near(end.y, 0.0f), "arc ends at target");
    Check(Near(end.alpha, 0.0f), "arc fades out on arrival");
    auto mid = arc.sample(0.5f);
    Check(Near(mid.x, 50.0f), "arc midpoint x");
    Check(mid.y < -10.0f, "arc lifts toward negative y (screen up)");
    Check(mid.alpha > 0.99f, "arc holds opacity mid-flight");
    Check(mid.scale > 1.0f && mid.scale < 1.3f, "arc scale pop stays bounded");
    Check(Near(end.spin_radians, 2.0f * 3.14159265f, 0.01f), "one full spin over the flight");
    auto clamped = arc.sample(99.0f);
    Check(Near(clamped.x, 100.0f) && Near(clamped.alpha, 0.0f), "time past duration clamps to end");

    // Reduced motion: one frozen mid-flight pose for every sample.
    ArcMotion calm;
    calm.configure(10.0f, 20.0f, 110.0f, 60.0f, 30.0f, 0.8f, 2.0f, true);
    auto c0 = calm.sample(0.0f);
    auto c1 = calm.sample(0.8f);
    Check(Near(c0.x, c1.x) && Near(c0.y, c1.y), "reduced arc never moves");
    Check(Near(c0.spin_radians, 0.0f) && Near(c0.alpha, 1.0f), "reduced arc is static and opaque");
    Check(calm.reduced(), "reduced flag reported");

    // Unconfigured arc returns zeros safely.
    ArcMotion idle;
    auto z = idle.sample(3.0f);
    Check(!idle.valid() && Near(z.x, 0.0f) && Near(z.alpha, 1.0f), "unconfigured arc is safe");

    // Shake: decays to inactive, reduced motion stays still.
    ShakeField shake;
    shake.trigger(8.0f, 0.3f, false);
    Check(shake.active(), "shake activates");
    float max_abs = 0.0f;
    for (int i = 0; i < 35; ++i) {
        shake.advance(0.01f);
        max_abs = std::fmax(max_abs, std::fabs(shake.offset_x()));
        max_abs = std::fmax(max_abs, std::fabs(shake.offset_y()));
    }
    Check(max_abs > 0.0f && max_abs <= 8.0f, "shake offsets stay within intensity");
    Check(!shake.active(), "shake expires after duration");
    Check(Near(shake.offset_x(), 0.0f) && Near(shake.offset_y(), 0.0f), "expired shake is still");

    shake.trigger(6.0f, 0.3f, true);
    shake.advance(0.05f);
    Check(!shake.active() && Near(shake.offset_x(), 0.0f) && Near(shake.offset_y(), 0.0f),
          "reduced-motion shake never moves");
    shake.clear();
    Check(!shake.active(), "clear resets the field");

    // Trigger mid-flight restarts the envelope.
    shake.trigger(4.0f, 0.2f, false);
    shake.advance(0.05f);
    Check(shake.active(), "retrigger restarts");

    // --- SpringMotion (pass 9: nav slab + backdrop pan easing) ---
    using deck_of_doom::effects::SpringMotion;

    SpringMotion spring;
    spring.configure(0.0f, 100.0f, 350.0f, 12.0f, false);
    Check(!spring.settled(), "fresh spring is not settled");
    float max_value = 0.0f;
    float max_velocity = 0.0f;
    bool finite = true;
    for (int i = 0; i < 600 && !spring.settled(0.01f); ++i) {
        spring.step(1.0f / 60.0f);
        if (!std::isfinite(spring.value()) || !std::isfinite(spring.velocity())) {
            finite = false;
            break;
        }
        max_value = std::fmax(max_value, spring.value());
        max_velocity = std::fmax(max_velocity, std::fabs(spring.velocity()));
    }
    Check(finite, "spring stays finite");
    Check(spring.settled(0.05f), "click-feel spring settles on target");
    Check(Near(spring.value(), 100.0f, 0.1f), "spring converges to the target value");
    // oil-ui's click feel (350/12) is deliberately bouncy for small badges:
    // zeta ~ 0.32 => ~34% overshoot, so allow up to 40% here.
    Check(max_value <= 140.0f, "click-feel overshoot matches the bouncy feel table");
    Check(max_velocity > 0.0f, "spring actually moves");

    // Near-critical slab config (used by the nav-rail indicator): tiny overshoot.
    SpringMotion slab;
    slab.configure(0.0f, 100.0f, 350.0f, 26.0f, false);
    float slab_peak = 0.0f;
    for (int i = 0; i < 400 && !slab.settled(0.01f); ++i) {
        slab.step(1.0f / 60.0f);
        slab_peak = std::fmax(slab_peak, slab.value());
    }
    Check(slab.settled(0.05f), "slab spring settles");
    Check(slab_peak <= 106.0f, "slab spring overshoot stays under 6%");

    spring.configure(0.0f, 60.0f, 180.0f, 35.0f, false);
    spring.step(1.0f / 60.0f);
    Check(spring.value() > 0.0f && spring.value() < 60.0f,
          "flow-feel spring heads toward its target without jumping");

    spring.set_target(0.0f);
    for (int i = 0; i < 600 && !spring.settled(0.01f); ++i) {
        spring.step(1.0f / 60.0f);
    }
    Check(spring.settled(0.05f), "retargeting to zero settles back");

    spring.configure(13.0f, 99.0f, 350.0f, 12.0f, true);
    Check(Near(spring.value(), 99.0f), "reduced motion snaps to the target");
    spring.step(1.0f / 60.0f);
    Check(Near(spring.value(), 99.0f) && Near(spring.velocity(), 0.0f),
          "reduced-motion spring never travels");

    spring.configure(0.0f, 100.0f, 350.0f, 12.0f, false);
    spring.step(5.0f); // huge frame gap (tab switch)
    Check(std::isfinite(spring.value()), "huge delta clamps instead of exploding");

    // Frame beams (pass-10 A3): rarity tiers, dual legendary heads, parking.
    using deck_of_doom::effects::FrameBeam;
    FrameBeam beam;
    double h[6] = {0};
    beam.configure(0, false);
    beam.heads(1.0, h);
    Check(h[5] == 0.0 && h[2] == 0.0, "tier 0 draws no beam");

    beam.configure(1, false);
    beam.heads(0.0, h);
    const double common_start = h[0];
    const double common_alpha = h[2];
    beam.heads(1.0, h);
    Check(Near(static_cast<float>(h[0] - common_start), 0.07f, 0.002f),
          "common beam advances at its tier speed");

    beam.configure(5, false);
    beam.heads(0.0, h);
    const double legendary_start = h[0];
    const double legendary_alpha = h[2];
    beam.heads(1.0, h);
    Check(Near(static_cast<float>(h[0] - legendary_start), 0.26f, 0.002f),
          "legendary beam is the fastest");
    Check(legendary_alpha > common_alpha, "stronger card = stronger beam");
    Check(h[1] >= 0.0, "legendary runs two opposite heads");
    Check(h[3] > 1.6 && h[5] == FrameBeam::kSegments, "beam width and segment count");
    Check(h[4] > 0.0 && h[4] < 0.05, "trail step is a small perimeter share");

    std::vector<double> trail;
    beam.trail(0.5, 0, trail);
    Check(trail.size() == static_cast<size_t>(FrameBeam::kSegments) * 2,
          "trail returns one (t, alpha) pair per segment");
    bool falloff = true;
    bool inside = true;
    for (size_t i = 2; i < trail.size(); i += 2) {
        if (trail[i + 1] < 0.0 || trail[i + 1] > 1.0) {
            inside = false;
        }
        if (i >= 4 && trail[i + 1] > trail[i - 1] + 1e-9) {
            falloff = false;  // alpha must fade away from the head
        }
    }
    Check(inside, "trail alphas stay within [0, 1]");
    Check(falloff, "trail fades with distance from the head");
    beam.trail(0.5, 1, trail);
    Check(trail.size() == static_cast<size_t>(FrameBeam::kSegments) * 2,
          "second head has its own trail");

    beam.configure(3, true);
    double parked_a[6], parked_b[6];
    beam.heads(0.0, parked_a);
    beam.heads(10.0, parked_b);
    Check(Near(static_cast<float>(parked_a[0]), static_cast<float>(parked_b[0])) &&
                  Near(static_cast<float>(parked_a[2]), static_cast<float>(parked_b[2])),
          "reduced motion parks the beam as a static glow");
    beam.trail(10.0, 0, trail);
    Check(trail.size() == static_cast<size_t>(FrameBeam::kSegments) * 2,
          "parked beam still shows its static trail");

    if (failures == 0) {
        std::printf("MOTION_CORES_OK\n");
        return 0;
    }
    std::printf("MOTION_CORES_FAILED %d\n", failures);
    return 1;
}
