#include "frame_beam.hpp"

#include <cmath>

namespace deck_of_doom {
namespace effects {

namespace {
constexpr double kTwoPi = 6.283185307179586;
constexpr double kHalfPi = 1.5707963267948966;
}  // namespace

FrameBeam::TierSpec FrameBeam::spec_for(int tier) {
    // Stronger card = stronger beam: faster, brighter, thicker, cooler.
    switch (tier) {
        case 1:  return {0.07, 0.30, 1.6, false, 0.5};  // common
        case 2:  return {0.11, 0.45, 2.2, false, 0.6};  // uncommon
        case 3:  return {0.15, 0.62, 2.8, false, 0.7};  // rare
        case 4:  return {0.20, 0.80, 3.4, false, 0.9};  // epic
        case 5:  return {0.26, 0.95, 4.0, true,  1.1};  // legendary (dual heads)
        default: return {0.0, 0.0, 0.0, false, 0.0};
    }
}

double FrameBeam::wrap01(double t) {
    t = std::fmod(t, 1.0);
    return t < 0.0 ? t + 1.0 : t;
}

void FrameBeam::configure(int tier, bool reduced_motion) {
    tier_ = tier < 0 ? 0 : (tier > 5 ? 5 : tier);
    reduced_ = reduced_motion;
}

void FrameBeam::heads(double time_seconds, double out[6]) const {
    const TierSpec spec = spec_for(tier_);
    if (tier_ < 1) {
        out[0] = 0.0;
        out[1] = -1.0;
        out[2] = 0.0;
        out[3] = 0.0;
        out[4] = 0.0;
        out[5] = 0.0;
        return;
    }
    const double t = reduced_ ? 0.0 : time_seconds;
    const double head1 = wrap01(t * spec.turns_per_second + 0.12);
    // Phase-shifted sine so a parked (reduced) beam sits at peak brightness.
    const double pulse = reduced_
            ? 1.0
            : 0.82 + 0.18 * std::sin(kTwoPi * spec.pulse_hz * t + kHalfPi);
    out[0] = head1;
    out[1] = spec.dual ? wrap01(head1 + 0.5) : -1.0;
    out[2] = spec.alpha * pulse;
    out[3] = spec.width;
    out[4] = kTrailSpan / static_cast<double>(kSegments);
    out[5] = static_cast<double>(kSegments);
}

void FrameBeam::trail(double time_seconds, int which, std::vector<double>& out) const {
    out.clear();
    if (tier_ < 1) {
        return;
    }
    const TierSpec spec = spec_for(tier_);
    const double t = reduced_ ? 0.0 : time_seconds;
    double head = wrap01(t * spec.turns_per_second + 0.12);
    if (which == 1) {
        if (!spec.dual) {
            return;
        }
        head = wrap01(head + 0.5);
    }
    const double pulse = reduced_
            ? 1.0
            : 0.82 + 0.18 * std::sin(kTwoPi * spec.pulse_hz * t + kHalfPi);
    const double step = kTrailSpan / static_cast<double>(kSegments);
    out.reserve(static_cast<size_t>(kSegments) * 2);
    for (int i = 0; i < kSegments; ++i) {
        const double t_start = wrap01(head - step * static_cast<double>(i + 1));
        const double frac = 1.0 - static_cast<double>(i + 1) / static_cast<double>(kSegments);
        const double alpha = spec.alpha * pulse * std::pow(frac, 1.6) * 0.9;
        out.push_back(t_start);
        out.push_back(alpha);
    }
}

}  // namespace effects
}  // namespace deck_of_doom
