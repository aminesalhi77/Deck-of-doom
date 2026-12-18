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
