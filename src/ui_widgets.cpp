#include "ui_widgets.hpp"

#include <godot_cpp/classes/font.hpp>
#include <godot_cpp/classes/resource_loader.hpp>
#include <godot_cpp/classes/style_box_flat.hpp>
#include <godot_cpp/classes/style_box_texture.hpp>
#include <godot_cpp/classes/texture2d.hpp>
#include <godot_cpp/core/class_db.hpp>

#include <algorithm>
#include <cmath>

using namespace godot;

static Ref<Texture2D> texture_at(const char *path) {
    return ResourceLoader::get_singleton()->load(path);
}

static Ref<StyleBoxFlat> flat_style(const Color &bg, const Color &border, int width = 1, int radius = 8) {
    Ref<StyleBoxFlat> style;
    style.instantiate();
    style->set_bg_color(bg);
    style->set_border_color(border);
    style->set_border_width_all(width);
    style->set_corner_radius_all(radius);
    style->set_content_margin_all(8);
    return style;
}

void DoomButton::_bind_methods() {
    ClassDB::bind_method(D_METHOD("set_action", "value"), &DoomButton::set_action);
    ClassDB::bind_method(D_METHOD("set_ornate", "value"), &DoomButton::set_ornate);
    ClassDB::bind_method(D_METHOD("set_circular", "value"), &DoomButton::set_circular);
    ClassDB::bind_method(D_METHOD("_on_pressed"), &DoomButton::_on_pressed);
    ADD_SIGNAL(MethodInfo("activated", PropertyInfo(Variant::INT, "action")));
}

void DoomButton::_ready() {
    set_focus_mode(Control::FOCUS_NONE);
    set_mouse_filter(Control::MOUSE_FILTER_STOP);
    connect("pressed", callable_mp(this, &DoomButton::_on_pressed));
    add_theme_color_override("font_color", Color(0.93f, 0.89f, 0.77f, 1));
    add_theme_color_override("font_hover_color", Color(1, 0.97f, 0.83f, 1));
    add_theme_color_override("font_pressed_color", Color(0.55f, 0.88f, 0.95f, 1));
    add_theme_color_override("font_disabled_color", Color(0.42f, 0.46f, 0.5f, 1));
    if (!has_theme_font_size_override("font_size")) add_theme_font_size_override("font_size", get_size().x < 120 ? 16 : (get_size().x < 190 ? 18 : 21));
    add_theme_font_override("font", ResourceLoader::get_singleton()->load("res://assets/fonts/ui-bold.ttf"));
    apply_style();
}

void DoomButton::apply_style() {
    if (circular) {
        Ref<Texture2D> texture = texture_at("res://assets/ui/circle-button.png");
        if (texture.is_valid()) {
            Ref<StyleBoxTexture> normal; normal.instantiate(); normal->set_texture(texture); normal->set_content_margin_all(8);
            Ref<StyleBoxTexture> hover = normal->duplicate(true); hover->set_modulate(Color(1.18f, 1.12f, 0.94f, 1));
            Ref<StyleBoxTexture> pressed = normal->duplicate(true); pressed->set_modulate(Color(0.72f, 0.9f, 1.0f, 1));
            Ref<StyleBoxTexture> disabled = normal->duplicate(true); disabled->set_modulate(Color(0.42f, 0.48f, 0.52f, 1));
            add_theme_stylebox_override("normal", normal); add_theme_stylebox_override("hover", hover);
            add_theme_stylebox_override("pressed", pressed); add_theme_stylebox_override("focus", hover); add_theme_stylebox_override("disabled", disabled);
        } else {
            Ref<StyleBoxFlat> normal = flat_style(Color(0.045f,0.07f,0.09f,0.95f), Color(0.69f,0.52f,0.28f,1), 2, 999);
            add_theme_stylebox_override("normal", normal); add_theme_stylebox_override("hover", normal); add_theme_stylebox_override("pressed", normal); add_theme_stylebox_override("focus", normal); add_theme_stylebox_override("disabled", normal);
        }
        return;
    }

    if (!get_text().is_empty()) {
        Ref<Texture2D> texture = texture_at("res://assets/ui/button-ashen.png");
        if (texture.is_valid()) {
            Ref<StyleBoxTexture> normal; normal.instantiate(); normal->set_texture(texture);
            int horizontal = get_size().x < 120 ? 14 : (get_size().x < 190 ? 28 : (get_size().x < 260 ? 42 : 58));
            int vertical = get_size().y < 54 ? 12 : (get_size().y < 74 ? 18 : 28);
            normal->set_texture_margin(SIDE_LEFT, horizontal); normal->set_texture_margin(SIDE_RIGHT, horizontal);
            normal->set_texture_margin(SIDE_TOP, vertical); normal->set_texture_margin(SIDE_BOTTOM, vertical);
            normal->set_content_margin_all(8);
            if (get_size().y < 44) {
                normal->set_content_margin(SIDE_TOP, 2); normal->set_content_margin(SIDE_BOTTOM, 2);
                normal->set_content_margin(SIDE_LEFT, 6); normal->set_content_margin(SIDE_RIGHT, 6);
            }
            normal->set_modulate(ornate ? Color(1,1,1,1) : Color(0.68f,0.78f,0.84f,1));
            Ref<StyleBoxTexture> hover = normal->duplicate(true); hover->set_modulate(ornate ? Color(1.14f,1.09f,0.94f,1) : Color(0.84f,0.93f,1,1));
            Ref<StyleBoxTexture> pressed = normal->duplicate(true); pressed->set_modulate(Color(0.65f,0.86f,0.96f,1));
            Ref<StyleBoxTexture> disabled = normal->duplicate(true); disabled->set_modulate(Color(0.4f,0.45f,0.5f,1));
            add_theme_stylebox_override("normal", normal); add_theme_stylebox_override("hover", hover);
            add_theme_stylebox_override("pressed", pressed); add_theme_stylebox_override("focus", hover); add_theme_stylebox_override("disabled", disabled);
            return;
        }
    }

    Ref<StyleBoxFlat> normal = flat_style(Color(0.055f,0.075f,0.1f,0.95f), Color(0.42f,0.33f,0.19f,0.85f));
    Ref<StyleBoxFlat> hover = flat_style(Color(0.09f,0.13f,0.17f,0.98f), Color(0.78f,0.58f,0.3f,1), 2);
    Ref<StyleBoxFlat> pressed = flat_style(Color(0.08f,0.22f,0.27f,1), Color(0.2f,0.78f,0.9f,1), 2);
    Ref<StyleBoxFlat> disabled = flat_style(Color(0.04f,0.05f,0.07f,0.8f), Color(0.2f,0.2f,0.25f,0.8f));
    add_theme_stylebox_override("normal", normal); add_theme_stylebox_override("hover", hover);
    add_theme_stylebox_override("pressed", pressed); add_theme_stylebox_override("focus", normal); add_theme_stylebox_override("disabled", disabled);
}

void DoomButton::_on_pressed() { emit_signal("activated", action); }

void DoomIcon::_bind_methods() {
    ClassDB::bind_method(D_METHOD("set_kind", "value"), &DoomIcon::set_kind);
    ClassDB::bind_method(D_METHOD("set_color", "value"), &DoomIcon::set_color);
}

void DoomIcon::_draw() {
    Vector2 size = get_size();
    float s = std::min(size.x, size.y);
    if (s <= 0) return;
    Vector2 c = size * 0.5f;
    float w = std::max(2.0f, s * 0.055f);
    auto line = [&](float x1, float y1, float x2, float y2) {
        draw_line(c + Vector2(x1 * s, y1 * s), c + Vector2(x2 * s, y2 * s), color, w, true);
    };
    auto poly = [&](std::initializer_list<Vector2> list, bool filled = false) {
        PackedVector2Array p;
        for (const Vector2 &v : list) p.push_back(c + v * s);
        if (filled) draw_colored_polygon(p, color);
        else { p.push_back(p[0]); draw_polyline(p, color, w, true); }
    };

    switch (kind) {
    case 1: line(-0.28f,0.28f,0.27f,-0.28f); line(-0.08f,-0.02f,0.05f,0.11f); line(-0.36f,0.19f,-0.19f,0.36f); line(-0.28f,0.28f,-0.4f,0.4f); break;
    case 2: poly({{-0.3f,-0.3f},{0.3f,-0.3f},{0.24f,0.12f},{0,0.38f},{-0.24f,0.12f}}); line(0,-0.2f,0,0.22f); break;
    case 3: poly({{-0.36f,-0.2f},{-0.12f,-0.32f},{0.12f,-0.2f},{0.36f,-0.32f},{0.36f,0.28f},{0.12f,0.36f},{-0.12f,0.24f},{-0.36f,0.32f}}); line(-0.12f,-0.32f,-0.12f,0.24f); line(0.12f,-0.2f,0.12f,0.36f); break;
    case 4: draw_rect(Rect2(c+Vector2(-0.28f*s,-0.34f*s),Vector2(0.43f*s,0.6f*s)),color,false,w,true); draw_rect(Rect2(c+Vector2(-0.08f*s,-0.2f*s),Vector2(0.43f*s,0.6f*s)),color,false,w,true); break;
    case 5: poly({{-0.3f,-0.12f},{0.3f,-0.12f},{0.24f,0.32f},{-0.24f,0.32f}}); draw_arc(c+Vector2(0,-0.1f*s),0.16f*s,3.14f,6.28f,12,color,w,true); break;
    case 6: draw_circle(c,0.18f*s,color,false,w,true); for(int i=0;i<8;i++){float a=i*3.1415926f/4; Vector2 d(std::cos(a),std::sin(a)); draw_line(c+d*s*0.25f,c+d*s*0.4f,color,w,true);} break;
    case 7: line(0.3f,0,-0.25f,0); line(-0.25f,0,-0.05f,-0.2f); line(-0.25f,0,-0.05f,0.2f); break;
    case 8: draw_circle(c,0.3f*s,color,false,w,true); line(-0.12f,-0.12f,0.12f,-0.12f); line(0,-0.12f,0,0.2f); break;
    case 9: poly({{0,-0.35f},{0.3f,-0.08f},{0.18f,0.3f},{-0.18f,0.3f},{-0.3f,-0.08f}}); line(-0.3f,-0.08f,0.3f,-0.08f); line(0,-0.35f,0,0.3f); break;
    case 10: poly({{0,-0.38f},{0.2f,-0.05f},{0.15f,0.08f},{0.3f,0.02f},{0.26f,0.28f},{0,0.4f},{-0.28f,0.2f},{-0.2f,-0.05f},{-0.05f,0.08f}}); break;
    case 11: draw_arc(c,0.3f*s,-1.3f,1.3f,16,color,w,true); line(0.08f,-0.3f,0.08f,0.3f); line(-0.3f,0,0.36f,0); line(0.22f,-0.1f,0.36f,0); line(0.22f,0.1f,0.36f,0); break;
    case 12: poly({{0,-0.38f},{0.3f,0},{0,0.38f},{-0.3f,0}}); line(0,-0.22f,0,0.22f); line(-0.18f,0,0.18f,0); break;
    case 13: draw_rect(Rect2(c+Vector2(-0.25f*s,-0.05f*s),Vector2(0.5f*s,0.36f*s)),color,false,w,true); draw_arc(c+Vector2(0,-0.05f*s),0.18f*s,3.14f,6.28f,12,color,w,true); break;
    case 14: poly({{-0.22f,-0.3f},{0.32f,0},{-0.22f,0.3f}},true); break;
    case 15: line(-0.3f,0,-0.05f,0.25f); line(-0.05f,0.25f,0.34f,-0.25f); break;
    case 16: line(-0.3f,0,0.3f,0); line(0,-0.3f,0,0.3f); break;
    default: poly({{0,-0.4f},{0.12f,-0.12f},{0.4f,0},{0.12f,0.12f},{0,0.4f},{-0.12f,0.12f},{-0.4f,0},{-0.12f,-0.12f}}); draw_circle(c,0.08f*s,color,false,w,true); break;
    }
}

void DoomAtmosphere::_bind_methods() {
    ClassDB::bind_method(D_METHOD("set_enabled", "value"), &DoomAtmosphere::set_enabled);
    ClassDB::bind_method(D_METHOD("set_mode", "value"), &DoomAtmosphere::set_mode);
}
void DoomAtmosphere::_ready() { set_mouse_filter(Control::MOUSE_FILTER_IGNORE); set_process(true); }
void DoomAtmosphere::_process(double delta) { if (enabled) { time += delta; queue_redraw(); } }
void DoomAtmosphere::_draw() {
    if (!enabled) return;
    Vector2 size = get_size();
    if (size.x <= 0 || size.y <= 0) return;
    int count = mode == 1 ? 22 : 14;
    for (int i=0; i<count; ++i) {
        float seed = i * 97.13f;
        float edge = std::fmod(seed, size.x);
        float x = edge + std::sin(time * 0.12f + i) * 12.0f;
        float y = std::fmod(i * 137.7f - time * (5.0f + i % 5), size.y);
        if (y < 0) y += size.y;
        float pulse = 0.10f + 0.12f * (std::sin(time * 0.8f + i) + 1.0f) * 0.5f;
        Color c = i % 3 == 0 ? Color(0.22f,0.70f,0.82f,pulse) : Color(0.82f,0.38f,0.16f,pulse * 0.75f);
        draw_circle(Vector2(x,y), i % 4 == 0 ? 2.0f : 1.2f, c, true);
    }
    if (mode == 0 || mode == 3) {
        const Vector2 portrait_lights[] = {Vector2(size.x*0.28f,size.y*0.62f), Vector2(size.x*0.69f,size.y*0.62f), Vector2(size.x*0.82f,size.y*0.62f)};
        const Vector2 desktop_lights[] = {Vector2(size.x*0.815f,size.y*0.57f), Vector2(size.x*0.682f,size.y*0.59f), Vector2(size.x*0.638f,size.y*0.60f), Vector2(size.x*0.82f,size.y*0.85f)};
        int lights = mode == 3 ? 4 : 3;
        for (int i=0;i<lights;i++) {
            Vector2 position = mode == 3 ? desktop_lights[i] : portrait_lights[i];
            float pulse = 0.08f + 0.05f * (std::sin(time*1.1f+i*2.0f)+1.0f)*0.5f;
            draw_circle(position, mode == 3 ? 22 : 18, Color(0.92f,0.45f,0.13f,pulse*0.30f), true);
            draw_circle(position, mode == 3 ? 10 : 8, Color(1.0f,0.62f,0.22f,pulse), true);
        }
        for (int i=0;i<8;i++) {
            float t = i / 7.0f;
            float x = size.x * (mode == 3 ? 0.13f + t*0.40f : 0.42f + i*0.055f) + std::sin(time*0.4f+i)*5.0f;
            float y = size.y * (mode == 3 ? 0.94f - t*0.30f : 0.62f + i*0.045f);
            Color c(0.28f,0.72f,0.82f,0.08f + 0.05f*(std::sin(time+i)+1.0f)*0.5f);
            draw_line(Vector2(x,y), Vector2(x+12+i*2,y), c, 2, true);
        }
    }
    if (mode == 0 || mode == 1 || mode == 3) {
        for (int band=0; band<3; ++band) {
            PackedVector2Array p;
            float base = size.y * (mode == 3 ? 0.70f : (mode == 0 ? 0.58f : 0.35f)) + band * 36.0f;
            for (int x=0; x<=static_cast<int>(size.x); x+=32) {
                float y = base + std::sin(x*0.012f + time*0.28f + band)*9.0f;
                p.push_back(Vector2(x,y));
            }
            draw_polyline(p, Color(0.22f,0.62f,0.72f,0.055f - band*0.012f), 3.0f, true);
        }
    }
}

void DoomRarityFx::_bind_methods() {
    ClassDB::bind_method(D_METHOD("set_enabled", "value"), &DoomRarityFx::set_enabled);
}
void DoomRarityFx::_ready() { set_mouse_filter(Control::MOUSE_FILTER_IGNORE); set_process(true); set_z_index(4); }
void DoomRarityFx::_process(double delta) { if (enabled && rarity > 0) { time += delta; queue_redraw(); } }
void DoomRarityFx::_draw() {
    if (!enabled || rarity <= 0) return;
    Vector2 size = get_size();
    if (size.x <= 0 || size.y <= 0) return;
    int sparks = rarity == 1 ? 1 : (rarity == 2 ? 2 : (rarity == 3 ? 3 : 5));
    float perimeter = 2.0f * (size.x + size.y);
    for (int i=0; i<sparks; ++i) {
        float t = std::fmod(time * (0.10f + rarity*0.015f) + i*0.19f, 1.0f) * perimeter;
        Vector2 p;
        if (t < size.x) p = Vector2(t, 6);
        else if (t < size.x+size.y) p = Vector2(size.x-6,t-size.x);
        else if (t < 2*size.x+size.y) p = Vector2(size.x-(t-size.x-size.y),size.y-6);
        else p = Vector2(6,size.y-(t-2*size.x-size.y));
        float pulse = 0.22f + 0.22f * (std::sin(time*1.4f+i)+1.0f)*0.5f;
        Color halo = color; halo.a = pulse*0.25f;
        Color core = color; core.a = pulse;
        draw_circle(p, 6.0f, halo, true);
        draw_circle(p, 1.8f, core, true);
    }
}

void DoomFx::_bind_methods() {}
void DoomFx::_ready() {
    set_mouse_filter(Control::MOUSE_FILTER_IGNORE); set_process(true); set_z_index(20);
    glow = texture_at("res://assets/ui/glow.png");
}
void DoomFx::_process(double delta) { if (active) { elapsed += delta; if (elapsed > 0.7) active = false; queue_redraw(); } }
void DoomFx::play(const Vector2 &p_from, const Vector2 &p_to, const Color &p_color) { from=p_from; to=p_to; color=p_color; elapsed=0; active=true; burst_only=false; queue_redraw(); }
void DoomFx::burst(const Vector2 &p_position, const Color &p_color) { from=p_position; to=p_position; color=p_color; elapsed=0; active=true; burst_only=true; queue_redraw(); }
void DoomFx::stop() { active=false; queue_redraw(); }
void DoomFx::_draw() {
    if (!active) return;
    if (!burst_only && elapsed < 0.38) {
        float t = std::min(1.0f, static_cast<float>(elapsed / 0.25));
        Vector2 head = from + (to-from)*t;
        Color halo = color; halo.a = 0.18f;
        draw_line(from, head, halo, 10, true);
        draw_line(from, head, color, 3, true);
        if (glow.is_valid()) { Color c=color; c.a=0.35f; draw_texture_rect(glow, Rect2(head-Vector2(24,24),Vector2(48,48)), false, c); }
        else draw_circle(head, 6, color, true);
    }
    if (elapsed > (burst_only ? 0.0 : 0.2)) {
        float t = std::min(1.0f, static_cast<float>((elapsed-(burst_only ? 0.0 : 0.2))/0.45));
        Color ring = color; ring.a = 0.8f*(1.0f-t);
        if (glow.is_valid()) { Color c=color; c.a=0.26f*(1.0f-t); draw_texture_rect(glow, Rect2(to-Vector2(48,48),Vector2(96,96)), false, c); }
        draw_arc(to, 8+t*42, 0, 6.28f, 28, ring, 3*(1-t)+1, true);
        for (int i=0;i<8;i++) {
            float a=i*3.1415926f/4.0f;
            Vector2 d(std::cos(a),std::sin(a));
            draw_line(to+d*(8+t*18), to+d*(14+t*38), ring, 2, true);
        }
    }
}

void DoomRoute::_bind_methods() { ClassDB::bind_method(D_METHOD("set_points", "value"), &DoomRoute::set_points); }
void DoomRoute::_draw() {
    if (points.size() < 2) return;
    draw_polyline(points, Color(0.10f,0.60f,0.72f,0.18f), 10, true);
    draw_polyline(points, Color(0.78f,0.58f,0.30f,0.78f), 3, true);
}
