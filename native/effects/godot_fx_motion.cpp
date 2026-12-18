#include "godot_fx_motion.hpp"

#include <godot_cpp/core/class_db.hpp>

using namespace godot;

void DeckArcMotion::_bind_methods() {
    ClassDB::bind_method(D_METHOD("configure", "x0", "y0", "x1", "y1", "peak_height",
                                  "duration_seconds", "spin_turns", "reduced_motion"),
                         &DeckArcMotion::configure);
    ClassDB::bind_method(D_METHOD("sample", "time_seconds"), &DeckArcMotion::sample);
    ClassDB::bind_method(D_METHOD("sample_spin", "time_seconds"), &DeckArcMotion::sample_spin);
    ClassDB::bind_method(D_METHOD("sample_scale", "time_seconds"), &DeckArcMotion::sample_scale);
    ClassDB::bind_method(D_METHOD("sample_alpha", "time_seconds"), &DeckArcMotion::sample_alpha);
    ClassDB::bind_method(D_METHOD("is_valid"), &DeckArcMotion::is_valid);
    ClassDB::bind_method(D_METHOD("is_reduced"), &DeckArcMotion::is_reduced);
}

void DeckArcMotion::configure(double x0, double y0, double x1, double y1, double peak_height,
                              double duration_seconds, double spin_turns,
                              bool reduced_motion) {
    arc_.configure(static_cast<float>(x0), static_cast<float>(y0),
                   static_cast<float>(x1), static_cast<float>(y1),
                   static_cast<float>(peak_height), static_cast<float>(duration_seconds),
                   static_cast<float>(spin_turns), reduced_motion);
}

Vector2 DeckArcMotion::sample(double time_seconds) const {
    const auto s = arc_.sample(static_cast<float>(time_seconds));
    return Vector2(s.x, s.y);
}

double DeckArcMotion::sample_spin(double time_seconds) const {
    return arc_.sample(static_cast<float>(time_seconds)).spin_radians;
}

double DeckArcMotion::sample_scale(double time_seconds) const {
    return arc_.sample(static_cast<float>(time_seconds)).scale;
}

double DeckArcMotion::sample_alpha(double time_seconds) const {
    return arc_.sample(static_cast<float>(time_seconds)).alpha;
}

bool DeckArcMotion::is_valid() const { return arc_.valid(); }
bool DeckArcMotion::is_reduced() const { return arc_.reduced(); }

void DeckShakeField::_bind_methods() {
    ClassDB::bind_method(D_METHOD("trigger", "intensity", "duration_seconds", "reduced_motion"),
                         &DeckShakeField::trigger);
    ClassDB::bind_method(D_METHOD("advance", "delta_seconds"), &DeckShakeField::advance);
    ClassDB::bind_method(D_METHOD("clear"), &DeckShakeField::clear);
    ClassDB::bind_method(D_METHOD("is_active"), &DeckShakeField::is_active);
    ClassDB::bind_method(D_METHOD("offset_x"), &DeckShakeField::offset_x);
    ClassDB::bind_method(D_METHOD("offset_y"), &DeckShakeField::offset_y);
}

void DeckShakeField::trigger(double intensity, double duration_seconds, bool reduced_motion) {
    field_.trigger(static_cast<float>(intensity), static_cast<float>(duration_seconds),
                   reduced_motion);
}

void DeckShakeField::advance(double delta_seconds) {
    field_.advance(static_cast<float>(delta_seconds));
}

void DeckShakeField::clear() { field_.clear(); }
bool DeckShakeField::is_active() const { return field_.active(); }
double DeckShakeField::offset_x() const { return field_.offset_x(); }
double DeckShakeField::offset_y() const { return field_.offset_y(); }
