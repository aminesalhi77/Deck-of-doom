#pragma once
#include "impact_burst.hpp"
#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/variant/vector3.hpp>

class DeckImpactEffect : public godot::RefCounted {
    GDCLASS(DeckImpactEffect, godot::RefCounted)
    deck_of_doom::effects::ImpactBurst burst_;
protected:
    static void _bind_methods();
public:
    void start(double x, double y, bool reduced_motion);
    void advance(double delta);
    void clear();
    bool is_active() const;
    int get_count() const;
    godot::Vector3 get_spark(int index) const;
};

// Presentation-only motion parameters; no access to gameplay state.
class DeckAtmosphereEffect : public godot::RefCounted {
    GDCLASS(DeckAtmosphereEffect, godot::RefCounted)
protected:
    static void _bind_methods();
public:
    godot::Vector3 sample(double elapsed_seconds, double page_offset, bool reduced_motion) const;
    godot::Vector3 sample_ember(int index, double elapsed_seconds, bool reduced_motion) const;
    godot::Vector3 sample_water_glint(int index, double elapsed_seconds, bool reduced_motion) const;
    double sample_lantern(int index, double elapsed_seconds, bool reduced_motion) const;
};
