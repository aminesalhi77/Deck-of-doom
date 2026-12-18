#pragma once
#include "arc_motion.hpp"
#include "shake_field.hpp"
#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/variant/vector2.hpp>

// Presentation-only motion adapters (GAME_RULES section 37). These classes
// receive only screen coordinates, elapsed time and the reduced-motion flag;
// they cannot read or modify combat state, rewards or saves.

class DeckArcMotion : public godot::RefCounted {
    GDCLASS(DeckArcMotion, godot::RefCounted)
    deck_of_doom::effects::ArcMotion arc_;
protected:
    static void _bind_methods();
public:
    void configure(double x0, double y0, double x1, double y1, double peak_height,
                   double duration_seconds, double spin_turns, bool reduced_motion);
    godot::Vector2 sample(double time_seconds) const;
    double sample_spin(double time_seconds) const;
    double sample_scale(double time_seconds) const;
    double sample_alpha(double time_seconds) const;
    bool is_valid() const;
    bool is_reduced() const;
};

class DeckShakeField : public godot::RefCounted {
    GDCLASS(DeckShakeField, godot::RefCounted)
    deck_of_doom::effects::ShakeField field_;
protected:
    static void _bind_methods();
public:
    void trigger(double intensity, double duration_seconds, bool reduced_motion);
    void advance(double delta_seconds);
    void clear();
    bool is_active() const;
    double offset_x() const;
    double offset_y() const;
};
