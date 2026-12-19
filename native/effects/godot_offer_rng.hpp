#pragma once
// Pass-10 (I): Godot binding for deck::OfferRng — the deterministic daily
// offer rotation and the shared weighted-roll helper used by banners.
#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/variant/packed_int32_array.hpp>

using namespace godot;

class DeckOfferRng : public RefCounted {
	GDCLASS(DeckOfferRng, RefCounted);

public:
	static int day_index(int epoch_seconds);
	static int day_variant(int day_index_value, int variants);
	static int weighted_pick(const PackedInt32Array &weights, int roll);
	static int weight_total(const PackedInt32Array &weights);

protected:
	static void _bind_methods();
};
