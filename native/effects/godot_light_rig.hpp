#pragma once

#include <godot_cpp/classes/object.hpp>
#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/variant/color.hpp>
#include <godot_cpp/variant/vector3.hpp>

// Creates renderer-native Light3D nodes for decorative viewport rigs. The
// budget is deliberately separate per viewport/group, so shadow cost cannot
// silently multiply as more FX previews are opened. It receives no game state.
class DeckLightRig : public godot::RefCounted {
    GDCLASS(DeckLightRig, godot::RefCounted)

    int shadow_budget_ = 0;
    int shadow_lights_used_ = 0;

protected:
    static void _bind_methods();

public:
    void begin_group(int max_shadow_lights);
    godot::Object *make_directional_light(godot::Color color, double energy,
                                          godot::Vector3 rotation_degrees,
                                          bool request_shadow);
    godot::Object *make_omni_light(godot::Color color, double energy, double range,
                                   godot::Vector3 position, bool request_shadow);
    int shadow_budget() const noexcept { return shadow_budget_; }
    int shadow_lights_used() const noexcept { return shadow_lights_used_; }

private:
    bool grant_shadow(bool requested) noexcept;
};
