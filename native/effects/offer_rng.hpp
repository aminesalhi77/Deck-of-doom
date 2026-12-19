#pragma once
// Pass-10 (I): deterministic offer helpers. The daily offer rotates on a
// calendar day index that any client computes identically, and weighted
// rolls share one boundary-safe implementation for banners and supplies.
#include <vector>

namespace deck {

class OfferRng {
public:
	// Whole days since the Unix epoch for a given unix time.
	static long day_index(long epoch_seconds, long day_seconds = 86400L);
	// Stable variant index for a day: [0, variants).
	static int day_variant(long day_index_value, int variants);
	// Boundary-safe weighted pick: roll is in [1, total]; returns the index
	// of the winning weight, or -1 when the weights are empty/degenerate.
	static int weighted_pick(const std::vector<int> &weights, int roll);
	// Convenience: total of the weights (0 when empty).
	static int weight_total(const std::vector<int> &weights);
};

} // namespace deck
