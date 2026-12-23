#include "godot_light_rig.hpp"

#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/variant/string_name.hpp>

#include <algorithm>
#include <cmath>

using namespace godot;

namespace {
constexpr int kMaximumShadowLightsPerGroup = 2;
constexpr double kMaximumLightEnergy = 64.0;
constexpr double kMaximumLightRange = 128.0;
constexpr double kPreviewShadowBias = 0.04;
constexpr double kPreviewShadowNormalBias = 0.20;
constexpr double kPreviewShadowOpacity = 0.52;
constexpr double kPreviewShadowBlur = 0.70;
constexpr double kDirectionalShadowMaxDistance = 12.0;

float finite_component(double value) noexcept {
    return std::isfinite(value) ? static_cast<float>(value) : 0.0f;
}

double finite_clamp(double value, double low, double high) noexcept {
    if (!std::isfinite(value)) {
        return low;
    }
    return std::clamp(value, low, high);
}

void configure_shadow(Object *light, bool enabled) {
    light->set("shadow_enabled", enabled);
    if (!enabled) {
        return;
    }
    light->set("shadow_bias", kPreviewShadowBias);
    light->set("shadow_normal_bias", kPreviewShadowNormalBias);
    light->set("shadow_opacity", kPreviewShadowOpacity);
    light->set("shadow_blur", kPreviewShadowBlur);
}
} // namespace

void DeckLightRig::_bind_methods() {
    ClassDB::bind_method(D_METHOD("begin_group", "max_shadow_lights"),
                         &DeckLightRig::begin_group);
    ClassDB::bind_method(D_METHOD("make_directional_light", "color", "energy",
                                  "rotation_degrees", "request_shadow"),
                         &DeckLightRig::make_directional_light);
    ClassDB::bind_method(D_METHOD("make_omni_light", "color", "energy", "range",
                                  "position", "request_shadow"),
                         &DeckLightRig::make_omni_light);
    ClassDB::bind_method(D_METHOD("shadow_budget"), &DeckLightRig::shadow_budget);
    ClassDB::bind_method(D_METHOD("shadow_lights_used"), &DeckLightRig::shadow_lights_used);
}

void DeckLightRig::begin_group(int max_shadow_lights) {
    shadow_budget_ = std::clamp(max_shadow_lights, 0, kMaximumShadowLightsPerGroup);
    shadow_lights_used_ = 0;
}

bool DeckLightRig::grant_shadow(bool requested) noexcept {
    if (!requested || shadow_lights_used_ >= shadow_budget_) {
        return false;
    }
    ++shadow_lights_used_;
    return true;
}

Object *DeckLightRig::make_directional_light(Color color, double energy,
                                              Vector3 rotation_degrees,
                                              bool request_shadow) {
    Object *light = ClassDB::instantiate(StringName("DirectionalLight3D"));
    if (light == nullptr) {
        return nullptr;
    }

    light->set("light_color", color);
    light->set("light_energy", finite_clamp(energy, 0.0, kMaximumLightEnergy));
    light->set("rotation_degrees", Vector3(finite_component(rotation_degrees.x),
                                             finite_component(rotation_degrees.y),
                                             finite_component(rotation_degrees.z)));
    const bool shadow_enabled = grant_shadow(request_shadow);
    configure_shadow(light, shadow_enabled);
    if (shadow_enabled) {
        light->set("directional_shadow_mode", 0); // SHADOW_ORTHOGONAL: one bounded split.
        light->set("directional_shadow_max_distance", kDirectionalShadowMaxDistance);
    }
    return light;
}

Object *DeckLightRig::make_omni_light(Color color, double energy, double range,
                                      Vector3 position, bool request_shadow) {
    Object *light = ClassDB::instantiate(StringName("OmniLight3D"));
    if (light == nullptr) {
        return nullptr;
    }

    light->set("light_color", color);
    light->set("light_energy", finite_clamp(energy, 0.0, kMaximumLightEnergy));
    light->set("omni_range", finite_clamp(range, 0.0, kMaximumLightRange));
    light->set("position", Vector3(finite_component(position.x),
                                    finite_component(position.y),
                                    finite_component(position.z)));
    configure_shadow(light, grant_shadow(request_shadow));
    return light;
}
