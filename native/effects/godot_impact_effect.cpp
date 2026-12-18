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

#include <algorithm>
#include <cmath>

void DeckAtmosphereEffect::_bind_methods() {
    ClassDB::bind_method(godot::D_METHOD("sample", "elapsed_seconds", "page_offset", "reduced_motion"), &DeckAtmosphereEffect::sample);
    ClassDB::bind_method(godot::D_METHOD("sample_ember", "index", "elapsed_seconds", "reduced_motion"), &DeckAtmosphereEffect::sample_ember);
    ClassDB::bind_method(godot::D_METHOD("sample_water_glint", "index", "elapsed_seconds", "reduced_motion"), &DeckAtmosphereEffect::sample_water_glint);
    ClassDB::bind_method(godot::D_METHOD("sample_lantern", "index", "elapsed_seconds", "reduced_motion"), &DeckAtmosphereEffect::sample_lantern);
}
godot::Vector3 DeckAtmosphereEffect::sample(double elapsed_seconds, double page_offset, bool reduced_motion) const {
    if (reduced_motion) return {0.0, 0.0, 0.65};
    const double time = std::isfinite(elapsed_seconds) ? std::max(0.0, elapsed_seconds) : 0.0;
    const double pan = std::isfinite(page_offset) ? std::clamp(page_offset / 720.0, 0.0, 1.0) : 0.0;
    const double cloud = 24.0 * std::sin(time * 0.07) + 12.0 * (pan - 0.5);
    const double rays = 12.0 * std::sin(time * 0.045) - 6.0 * (pan - 0.5);
    const double light = 0.65 + 0.12 * std::sin(time * 0.35);
    return {static_cast<godot::real_t>(cloud), static_cast<godot::real_t>(rays), static_cast<godot::real_t>(light)};
}


godot::Vector3 DeckAtmosphereEffect::sample_ember(int index, double elapsed_seconds, bool reduced_motion) const {
    if (index < 0 || index >= 12 || reduced_motion || !std::isfinite(elapsed_seconds)) return {};
    constexpr double pi = 3.14159265358979323846;
    const double time = std::max(0.0, elapsed_seconds);
    const double phase = std::fmod(time * 0.045 + index * 0.173, 1.0);
    const double x = 0.12 + index * 0.15 + 0.008 * std::sin(time * 0.32 + index);
    const double y = 0.88 - phase * 0.20;
    const double opacity = 0.45 * std::sin(phase * pi);
    return {static_cast<godot::real_t>(x), static_cast<godot::real_t>(y), static_cast<godot::real_t>(opacity)};
}


godot::Vector3 DeckAtmosphereEffect::sample_water_glint(int index, double elapsed_seconds, bool reduced_motion) const {
    if (index < 0 || index >= 20 || !std::isfinite(elapsed_seconds)) return {};
    if (reduced_motion) return {0.0f, 0.0f, 0.10f};
    const double time = std::max(0.0, elapsed_seconds);
    const double phase = time * 0.32 + index * 0.83;
    const double dx = 5.0 * std::sin(phase * 0.48);
    const double dy = 1.0 * std::sin(phase * 0.36);
    const double opacity = 0.10 + 0.04 * std::sin(phase);
    return {static_cast<godot::real_t>(dx), static_cast<godot::real_t>(dy), static_cast<godot::real_t>(opacity)};
}


double DeckAtmosphereEffect::sample_lantern(int index, double elapsed_seconds, bool reduced_motion) const {
    if (index < 0 || index >= 9 || !std::isfinite(elapsed_seconds)) return 0.0;
    if (reduced_motion) return 0.65;
    const double time = std::max(0.0, elapsed_seconds);
    // Slow and low-contrast, with different phases so lights do not pulse together.
    return 0.65 + 0.07 * std::sin(time * (0.24 + 0.015 * (index % 3)) + index * 1.37);
}
