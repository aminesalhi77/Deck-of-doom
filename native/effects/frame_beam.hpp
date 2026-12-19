#pragma once
#include <vector>

namespace deck_of_doom {
namespace effects {

// Pass-10 (P10-A3): glowing beam heads travelling clockwise around a card
// frame rectangle. Presentation-only — perimeter parameters in, polyline
// parameters out; it never sees game state. Tier 1..5 maps rarity to
// speed/brightness/width (stronger card = stronger beam); legendary runs two
// opposite heads. Reduced motion parks the beam as a static glow.
class FrameBeam {
public:
    static constexpr int kSegments = 14;
    static constexpr double kTrailSpan = 0.24;  // trail covers 24% of perimeter

    struct TierSpec {
        double turns_per_second;  // head speed around the perimeter
        double alpha;             // peak alpha at the head
        double width;             // beam width in px
        bool dual;                // second opposite head
        double pulse_hz;          // brightness breathing
    };

    void configure(int tier, bool reduced_motion);
    int tier() const { return tier_; }
    bool is_reduced() const { return reduced_; }

    // out[0]=head1_t, [1]=head2_t (-1 when single), [2]=head_alpha,
    // [3]=width, [4]=step (per-segment perimeter share), [5]=segment count.
    void heads(double time_seconds, double out[6]) const;
    // Flat (t_start, alpha) pairs, nearest-to-head first. Empty when tier<1.
    // which: 0 = primary head, 1 = opposite head (only when dual).
    void trail(double time_seconds, int which, std::vector<double>& out) const;

    static TierSpec spec_for(int tier);
    static double wrap01(double t);

private:
    int tier_ = 0;
    bool reduced_ = false;
};

}  // namespace effects
}  // namespace deck_of_doom
