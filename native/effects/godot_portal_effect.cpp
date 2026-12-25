#include "godot_portal_effect.hpp"
#include <godot_cpp/core/class_db.hpp>

using godot::ClassDB;

void DeckSummonPortalEffect::_bind_methods() {
    ClassDB::bind_method(godot::D_METHOD("configure", "tier_index"), &DeckSummonPortalEffect::configure);
    ClassDB::bind_method(godot::D_METHOD("advance", "delta_seconds", "progress", "reduced_motion"), &DeckSummonPortalEffect::advance);
    ClassDB::bind_method(godot::D_METHOD("get_tier"), &DeckSummonPortalEffect::get_tier);
    ClassDB::bind_method(godot::D_METHOD("get_particle_count"), &DeckSummonPortalEffect::get_particle_count);
    ClassDB::bind_method(godot::D_METHOD("sample_particle", "index"), &DeckSummonPortalEffect::sample_particle);
    ClassDB::bind_method(godot::D_METHOD("sample_particle_scale", "index"), &DeckSummonPortalEffect::sample_particle_scale);
    ClassDB::bind_method(godot::D_METHOD("sample_particle_rotation", "index"), &DeckSummonPortalEffect::sample_particle_rotation);
    ClassDB::bind_method(godot::D_METHOD("sample_ring", "index"), &DeckSummonPortalEffect::sample_ring);
    ClassDB::bind_method(godot::D_METHOD("sample_glow"), &DeckSummonPortalEffect::sample_glow);
}

void DeckSummonPortalEffect::configure(int tier_index) {
    choreography_.configure(tier_index);
}

void DeckSummonPortalEffect::advance(double delta_seconds, double progress, bool reduced_motion) {
    choreography_.advance(static_cast<float>(delta_seconds), static_cast<float>(progress), reduced_motion);
}

int DeckSummonPortalEffect::get_tier() const {
    return choreography_.tier();
}

int DeckSummonPortalEffect::get_particle_count() const {
    return choreography_.particle_count();
}

godot::Vector3 DeckSummonPortalEffect::sample_particle(int index) const {
    const auto sample = choreography_.particle(index);
    return {sample.x, sample.y, sample.opacity};
}

float DeckSummonPortalEffect::sample_particle_scale(int index) const {
    return choreography_.particle(index).scale;
}

float DeckSummonPortalEffect::sample_particle_rotation(int index) const {
    return choreography_.particle(index).rotation;
}

godot::Vector3 DeckSummonPortalEffect::sample_ring(int index) const {
    const auto sample = choreography_.ring(index);
    return {sample.rotation, sample.scale, sample.opacity};
}

godot::Vector3 DeckSummonPortalEffect::sample_glow() const {
    const auto sample = choreography_.glow();
    return {sample.scale, sample.opacity, sample.pulse};
}
