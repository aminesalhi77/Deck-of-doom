#include "impact_burst.hpp"
#include <cassert>
#include <cmath>
#include <limits>

using deck_of_doom::effects::ImpactBurst;
int main() {
    ImpactBurst burst;
    assert(!burst.active() && burst.count() == 0);
    burst.start(10.0f, 20.0f, false);
    assert(burst.active() && burst.count() == 16);
    burst.advance(0.2f);
    assert(burst.spark(0).x > 10.0f && burst.spark(0).opacity < 1.0f);
    const auto x = burst.spark(0).x;
    burst.advance(-1.0f);
    burst.advance(std::numeric_limits<float>::quiet_NaN());
    assert(burst.spark(0).x == x);
    burst.advance(1.0f);
    assert(!burst.active() && burst.count() == 0);
    burst.start(3.0f, 4.0f, true);
    assert(burst.active() && burst.count() == 1);
    burst.advance(0.2f);
    assert(burst.spark(0).x == 3.0f && burst.spark(0).y == 4.0f);
    burst.clear();
    burst.start(std::numeric_limits<float>::infinity(), 0.0f, false);
    assert(!burst.active());
}
