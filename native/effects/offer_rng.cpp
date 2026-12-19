#include "offer_rng.hpp"

namespace deck {

long OfferRng::day_index(long epoch_seconds, long day_seconds) {
	if (day_seconds <= 0) {
		return 0;
	}
	long days = epoch_seconds / day_seconds;
	// Negative timestamps round toward zero; push them back one day so each
	// distinct day maps to a distinct index.
	if (epoch_seconds < 0 && epoch_seconds % day_seconds != 0) {
		days -= 1;
	}
	return days;
}

int OfferRng::day_variant(long day_index_value, int variants) {
	if (variants <= 1) {
		return 0;
	}
	long m = day_index_value % variants;
	if (m < 0) {
		m += variants;
	}
	return static_cast<int>(m);
}

int OfferRng::weight_total(const std::vector<int> &weights) {
	int total = 0;
	for (int w : weights) {
		if (w > 0) {
			total += w;
		}
	}
	return total;
}

int OfferRng::weighted_pick(const std::vector<int> &weights, int roll) {
	int total = weight_total(weights);
	if (total <= 0 || roll < 1) {
		return -1;
	}
	int acc = 0;
	for (std::size_t i = 0; i < weights.size(); i++) {
		int w = weights[i];
		if (w <= 0) {
			continue;
		}
		acc += w;
		if (roll <= acc) {
			return static_cast<int>(i);
		}
	}
	// A roll inside [1, total] always lands above; clamp defensively.
	for (int i = static_cast<int>(weights.size()) - 1; i >= 0; i--) {
		if (weights[i] > 0) {
			return i;
		}
	}
	return -1;
}

} // namespace deck
