// Pass-10 (I): doctest suite for the native offer/frame math. Vendored at
// thirdparty/doctest (MIT). Build:
// Build: c++ -std=c++17 -I thirdparty/doctest -I native/effects
//   native/effects/test_deck_math.cpp native/effects/offer_rng.cpp
//   native/effects/frame_beam.cpp -o /tmp/deck-math-test
#define DOCTEST_CONFIG_IMPLEMENT_WITH_MAIN
#include "doctest.h"

#include "frame_beam.hpp"
#include "offer_rng.hpp"

#include <cmath>

TEST_CASE("day index is monotonic and stable") {
	using deck::OfferRng;
	CHECK(OfferRng::day_index(0) == 0);
	CHECK(OfferRng::day_index(86399) == 0);
	CHECK(OfferRng::day_index(86400) == 1);
	CHECK(OfferRng::day_index(86401) == 1);
	CHECK(OfferRng::day_index(1766000000) == 1766000000L / 86400L);
	// Negative timestamps keep distinct days distinct.
	CHECK(OfferRng::day_index(-1) == -1);
	CHECK(OfferRng::day_index(-86400) == -1);
	CHECK(OfferRng::day_index(-86401) == -2);
}

TEST_CASE("day variant cycles without drift") {
	using deck::OfferRng;
	for (long d = -40; d <= 40; d++) {
		int v = OfferRng::day_variant(d, 3);
		CHECK(v >= 0);
		CHECK(v < 3);
		CHECK(v == OfferRng::day_variant(d + 3, 3));
	}
	CHECK(OfferRng::day_variant(7, 1) == 0);
	CHECK(OfferRng::day_variant(7, 0) == 0);
}

TEST_CASE("weighted pick respects boundaries") {
	using deck::OfferRng;
	std::vector<int> w = {55, 27, 12, 4, 2};
	CHECK(OfferRng::weight_total(w) == 100);
	CHECK(OfferRng::weighted_pick(w, 1) == 0);
	CHECK(OfferRng::weighted_pick(w, 55) == 0);
	CHECK(OfferRng::weighted_pick(w, 56) == 1);
	CHECK(OfferRng::weighted_pick(w, 82) == 1);
	CHECK(OfferRng::weighted_pick(w, 83) == 2);
	CHECK(OfferRng::weighted_pick(w, 95) == 3);
	CHECK(OfferRng::weighted_pick(w, 98) == 3);
	CHECK(OfferRng::weighted_pick(w, 99) == 4);
	CHECK(OfferRng::weighted_pick(w, 100) == 4);
	// Degenerate inputs.
	CHECK(OfferRng::weighted_pick({}, 5) == -1);
	CHECK(OfferRng::weighted_pick(w, 0) == -1);
	CHECK(OfferRng::weighted_pick(w, 101) == 4); // defensive clamp
	// Zero weights are skipped entirely.
	std::vector<int> sparse = {0, 3, 0, 1};
	CHECK(OfferRng::weight_total(sparse) == 4);
	CHECK(OfferRng::weighted_pick(sparse, 1) == 1);
	CHECK(OfferRng::weighted_pick(sparse, 4) == 3);
}

TEST_CASE("frame beam heads advance and park under reduced motion") {
	using deck_of_doom::effects::FrameBeam;
	FrameBeam beam;
	beam.configure(1, false);
	double h1[6] = {0};
	double h2[6] = {0};
	beam.heads(0.0, h1);
	beam.heads(0.5, h2);
	CHECK(h2[0] > h1[0]); // the head travels
	CHECK(h1[1] < 0.0); // tier 1 runs a single head
	CHECK(h1[5] == 14.0); // segment count
	beam.configure(5, false);
	double d[6] = {0};
	beam.heads(0.1, d);
	CHECK(d[1] >= 0.0); // legendary runs the opposite head too
	beam.configure(3, true);
	double r1[6] = {0};
	double r2[6] = {0};
	beam.heads(0.0, r1);
	beam.heads(100.0, r2);
	CHECK(std::fabs(r1[0] - r2[0]) < 1e-9); // reduced motion parks at t=0
	std::vector<double> trail;
	beam.trail(0.25, 0, trail);
	REQUIRE(trail.size() == 28); // 14 (t, alpha) pairs
	CHECK(trail[0] >= 0.0);
	CHECK(trail[0] <= 1.0);
	// Trail alphas fall off away from the head (nearest pair first).
	CHECK(trail[1] >= trail[27]);
}
