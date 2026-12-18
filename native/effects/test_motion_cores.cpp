// Standalone test for the pass-7 motion cores (no Godot dependencies).
// Build & run (one line):
//   c++ -std=c++17 -Wall -Wextra -Werror -pedantic native/effects/arc_motion.cpp
//   native/effects/shake_field.cpp native/effects/test_motion_cores.cpp
//   -o /tmp/deck-motion-test && /tmp/deck-motion-test

#include "arc_motion.hpp"
#include "shake_field.hpp"

#include <cmath>
#include <cstdio>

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

    if (failures == 0) {
        std::printf("MOTION_CORES_OK\n");
        return 0;
    }
    std::printf("MOTION_CORES_FAILED %d\n", failures);
    return 1;
}
