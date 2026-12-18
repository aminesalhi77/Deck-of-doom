#include "godot_impact_effect.hpp"
#include <godot_cpp/core/class_db.hpp>

using godot::ClassDB;
void DeckImpactEffect::_bind_methods() {
    ClassDB::bind_method(godot::D_METHOD("start", "x", "y", "reduced_motion"), &DeckImpactEffect::start);
    ClassDB::bind_method(godot::D_METHOD("advance", "delta"), &DeckImpactEffect::advance);
    ClassDB::bind_method(godot::D_METHOD("clear"), &DeckImpactEffect::clear);
    ClassDB::bind_method(godot::D_METHOD("is_active"), &DeckImpactEffect::is_active);
    ClassDB::bind_method(godot::D_METHOD("get_count"), &DeckImpactEffect::get_count);
    ClassDB::bind_method(godot::D_METHOD("get_spark", "index"), &DeckImpactEffect::get_spark);
}
void DeckImpactEffect::start(double x, double y, bool reduced_motion) { burst_.start(static_cast<float>(x), static_cast<float>(y), reduced_motion); }
void DeckImpactEffect::advance(double delta) { burst_.advance(static_cast<float>(delta)); }
void DeckImpactEffect::clear() { burst_.clear(); }
bool DeckImpactEffect::is_active() const { return burst_.active(); }
int DeckImpactEffect::get_count() const { return static_cast<int>(burst_.count()); }
godot::Vector3 DeckImpactEffect::get_spark(int index) const {
    if (index < 0 || static_cast<std::size_t>(index) >= burst_.count()) return {};
    const auto &spark = burst_.spark(static_cast<std::size_t>(index));
    return {spark.x, spark.y, spark.opacity};
}
