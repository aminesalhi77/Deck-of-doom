#pragma once
#include "arc_motion.hpp"
#include "frame_beam.hpp"
#include "shake_field.hpp"
#include "spring_motion.hpp"
#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/variant/variant.hpp>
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

class DeckSpringMotion : public godot::RefCounted {
    GDCLASS(DeckSpringMotion, godot::RefCounted)
    deck_of_doom::effects::SpringMotion spring_;
protected:
    static void _bind_methods();
public:
    void configure(double value, double target, double stiffness, double damping,
                   bool reduced_motion);
    void set_target(double target);
    void step(double delta_seconds);
    double value() const;
    double velocity() const;
    double target() const;
    bool is_settled(double epsilon) const;
    bool is_reduced() const;
};

// Pass-10 A3: rarity-scaled beams travelling around card frames.
class DeckFrameBeam : public godot::RefCounted {
    GDCLASS(DeckFrameBeam, godot::RefCounted)
    deck_of_doom::effects::FrameBeam beam_;
protected:
    static void _bind_methods();
public:
    void configure(int tier, bool reduced_motion);
    godot::PackedFloat32Array heads(double time_seconds);
    godot::PackedFloat32Array trail(double time_seconds, int which);
    int tier() const;
    bool is_reduced() const;
};
