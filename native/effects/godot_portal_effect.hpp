#pragma once

#include "portal_choreography.hpp"
#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/variant/vector3.hpp>

class DeckSummonPortalEffect : public godot::RefCounted {
    GDCLASS(DeckSummonPortalEffect, godot::RefCounted)
    deck_of_doom::effects::PortalChoreography choreography_;

protected:
    static void _bind_methods();

public:
    void configure(int tier_index);
    void advance(double delta_seconds, double progress, bool reduced_motion);
    int get_tier() const;
    int get_particle_count() const;
    godot::Vector3 sample_particle(int index) const;
    float sample_particle_scale(int index) const;
    float sample_particle_rotation(int index) const;
    godot::Vector3 sample_ring(int index) const;
    godot::Vector3 sample_glow() const;
};
