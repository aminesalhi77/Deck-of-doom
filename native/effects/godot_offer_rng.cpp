#include "godot_offer_rng.hpp"

#include "offer_rng.hpp"

#include <vector>

int DeckOfferRng::day_index(int epoch_seconds) {
	return static_cast<int>(deck::OfferRng::day_index(static_cast<long>(epoch_seconds)));
}

int DeckOfferRng::day_variant(int day_index_value, int variants) {
	return deck::OfferRng::day_variant(static_cast<long>(day_index_value), variants);
}

int DeckOfferRng::weight_total(const PackedInt32Array &weights) {
	std::vector<int> w;
	w.reserve(weights.size());
	for (int i = 0; i < weights.size(); i++) {
		w.push_back(weights[i]);
	}
	return deck::OfferRng::weight_total(w);
}

int DeckOfferRng::weighted_pick(const PackedInt32Array &weights, int roll) {
	std::vector<int> w;
	w.reserve(weights.size());
	for (int i = 0; i < weights.size(); i++) {
		w.push_back(weights[i]);
	}
	return deck::OfferRng::weighted_pick(w, roll);
}

void DeckOfferRng::_bind_methods() {
	ClassDB::bind_static_method("DeckOfferRng", D_METHOD("day_index", "epoch_seconds"), &DeckOfferRng::day_index);
	ClassDB::bind_static_method("DeckOfferRng", D_METHOD("day_variant", "day_index_value", "variants"), &DeckOfferRng::day_variant);
	ClassDB::bind_static_method("DeckOfferRng", D_METHOD("weighted_pick", "weights", "roll"), &DeckOfferRng::weighted_pick);
	ClassDB::bind_static_method("DeckOfferRng", D_METHOD("weight_total", "weights"), &DeckOfferRng::weight_total);
}
