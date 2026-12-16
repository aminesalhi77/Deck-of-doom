#pragma once

#include <godot_cpp/classes/button.hpp>
#include <godot_cpp/classes/control.hpp>
#include <godot_cpp/classes/texture2d.hpp>
#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/variant/color.hpp>
#include <godot_cpp/variant/packed_vector2_array.hpp>
#include <godot_cpp/variant/vector2.hpp>

namespace godot {

class DoomButton : public Button {
    GDCLASS(DoomButton, Button)

private:
    int action = 0;
    bool ornate = true;
    bool circular = false;
    void _on_pressed();
    void apply_style();

protected:
    static void _bind_methods();

public:
    DoomButton() = default;
    void _ready() override;
    void set_action(int value) { action = value; }
    void set_ornate(bool value) { ornate = value; apply_style(); }
    void set_circular(bool value) { circular = value; apply_style(); }
};

class DoomIcon : public Control {
    GDCLASS(DoomIcon, Control)

private:
    int kind = 0;
    Color color = Color(0.88f, 0.68f, 0.35f, 1.0f);

protected:
    static void _bind_methods();

public:
    DoomIcon() = default;
    void _draw() override;
    void set_kind(int value) { kind = value; queue_redraw(); }
    void set_color(const Color &value) { color = value; queue_redraw(); }
};

class DoomAtmosphere : public Control {
    GDCLASS(DoomAtmosphere, Control)

private:
    double time = 0.0;
    bool enabled = true;
    int mode = 0;

protected:
    static void _bind_methods();

public:
    DoomAtmosphere() = default;
    void _ready() override;
    void _process(double delta) override;
    void _draw() override;
    void set_enabled(bool value) { enabled = value; queue_redraw(); }
    void set_mode(int value) { mode = value; queue_redraw(); }
};

class DoomRarityFx : public Control {
    GDCLASS(DoomRarityFx, Control)

private:
    int rarity = 0;
    double time = 0.0;
    bool enabled = true;
    Color color = Color(0.45f, 0.65f, 0.75f, 1.0f);

protected:
    static void _bind_methods();

public:
    DoomRarityFx() = default;
    void _ready() override;
    void _process(double delta) override;
    void _draw() override;
    void set_rarity(int value, const Color &p_color) { rarity = value; color = p_color; queue_redraw(); }
    void set_enabled(bool value) { enabled = value; queue_redraw(); }
};

class DoomFx : public Control {
    GDCLASS(DoomFx, Control)

private:
    bool active = false;
    double elapsed = 0.0;
    Vector2 from;
    Vector2 to;
    Color color = Color(0.2f, 0.8f, 1.0f, 1.0f);
    bool burst_only = false;
    Ref<Texture2D> glow;

protected:
    static void _bind_methods();

public:
    DoomFx() = default;
    void _ready() override;
    void _process(double delta) override;
    void _draw() override;
    void play(const Vector2 &p_from, const Vector2 &p_to, const Color &p_color);
    void burst(const Vector2 &p_position, const Color &p_color);
    void stop();
};

class DoomRoute : public Control {
    GDCLASS(DoomRoute, Control)

private:
    PackedVector2Array points;

protected:
    static void _bind_methods();

public:
    DoomRoute() = default;
    void _draw() override;
    void set_points(const PackedVector2Array &value) { points = value; queue_redraw(); }
};

} // namespace godot
