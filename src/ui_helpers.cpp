#include "ui_helpers.hpp"

#include <godot_cpp/classes/color_rect.hpp>
#include <godot_cpp/classes/resource_loader.hpp>
#include <godot_cpp/classes/style_box_flat.hpp>
#include <godot_cpp/classes/style_box_texture.hpp>
#include <godot_cpp/classes/text_server.hpp>
#include <godot_cpp/core/memory.hpp>

using namespace godot;

void ui::place(Control *node, float x, float y, float w, float h) {
    node->set_position(Vector2(x, y));
    node->set_size(Vector2(w, h));
}

void ui::fill(Control *node) {
    node->set_anchors_preset(Control::PRESET_FULL_RECT);
    node->set_mouse_filter(Control::MOUSE_FILTER_IGNORE);
}

Ref<Texture2D> ui::texture(const String &path) {
    return ResourceLoader::get_singleton()->load(path);
}

Ref<Font> ui::font(bool heading, bool bold) {
    String path = heading ? "res://assets/fonts/heading.ttf" : (bold ? "res://assets/fonts/ui-bold.ttf" : "res://assets/fonts/ui.ttf");
    return ResourceLoader::get_singleton()->load(path);
}

Panel *ui::panel(Control *parent, float x, float y, float w, float h, const Color &bg, const Color &border, int radius, bool textured) {
    Panel *node = memnew(Panel);
    Ref<Texture2D> panel_texture = textured ? texture("res://assets/ui/panel-ashen.png") : Ref<Texture2D>();
    if (textured && radius > 0 && w >= 180 && h >= 110 && panel_texture.is_valid()) {
        Ref<StyleBoxTexture> style;
        style.instantiate();
        style->set_texture(panel_texture);
        style->set_texture_margin(SIDE_LEFT, 42);
        style->set_texture_margin(SIDE_RIGHT, 42);
        style->set_texture_margin(SIDE_TOP, 42);
        style->set_texture_margin(SIDE_BOTTOM, 42);
        style->set_content_margin_all(12);
        style->set_modulate(Color(0.92f, 0.96f, 1.0f, 1.0f));
        node->add_theme_stylebox_override("panel", style);
    } else {
        Ref<StyleBoxFlat> style;
        style.instantiate();
        style->set_bg_color(bg);
        style->set_border_color(border);
        style->set_border_width_all(1);
        style->set_corner_radius_all(radius);
        style->set_content_margin_all(12);
        node->add_theme_stylebox_override("panel", style);
    }
    node->set_mouse_filter(Control::MOUSE_FILTER_IGNORE);
    place(node, x, y, w, h);
    parent->add_child(node);
    return node;
}

Label *ui::label(Control *parent, const String &text, float x, float y, float w, float h, int size, const Color &color, bool heading, HorizontalAlignment align) {
    Label *node = memnew(Label);
    node->set_text(text);
    node->set_horizontal_alignment(align);
    node->set_vertical_alignment(VERTICAL_ALIGNMENT_CENTER);
    if (text.contains("\n")) node->set_autowrap_mode(TextServer::AUTOWRAP_WORD_SMART);
    node->add_theme_color_override("font_color", color);
    node->add_theme_font_size_override("font_size", size);
    node->add_theme_font_override("font", font(heading, size >= 24 && !heading));
    node->add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8f));
    node->add_theme_constant_override("shadow_offset_x", 2);
    node->add_theme_constant_override("shadow_offset_y", 2);
    node->set_mouse_filter(Control::MOUSE_FILTER_IGNORE);
    place(node, x, y, w, h);
    parent->add_child(node);
    return node;
}

TextureRect *ui::image(Control *parent, const String &path, float x, float y, float w, float h, bool cover) {
    TextureRect *node = memnew(TextureRect);
    node->set_texture(texture(path));
    node->set_expand_mode(TextureRect::EXPAND_IGNORE_SIZE);
    node->set_stretch_mode(cover ? TextureRect::STRETCH_KEEP_ASPECT_COVERED : TextureRect::STRETCH_SCALE);
    node->set_mouse_filter(Control::MOUSE_FILTER_IGNORE);
    place(node, x, y, w, h);
    parent->add_child(node);
    return node;
}

DoomIcon *ui::icon(Control *parent, int kind, float x, float y, float size, const Color &color) {
    DoomIcon *node = memnew(DoomIcon);
    node->set_kind(kind);
    node->set_color(color);
    node->set_mouse_filter(Control::MOUSE_FILTER_IGNORE);
    place(node, x, y, size, size);
    parent->add_child(node);
    return node;
}

DoomButton *ui::button(Control *parent, const String &text, float x, float y, float w, float h, int action, bool ornate) {
    DoomButton *node = memnew(DoomButton);
    node->set_action(action);
    node->set_ornate(ornate);
    node->set_text(text);
    place(node, x, y, w, h);
    parent->add_child(node);
    return node;
}

void ui::divider(Control *parent, float x, float y, float w, const Color &color) {
    ColorRect *node = memnew(ColorRect);
    node->set_color(color);
    node->set_mouse_filter(Control::MOUSE_FILTER_IGNORE);
    place(node, x, y, w, 2);
    parent->add_child(node);
}

ScrollContainer *ui::scroll(Control *parent, float x, float y, float w, float h, bool horizontal, bool vertical) {
    ScrollContainer *node = memnew(ScrollContainer);
    place(node, x, y, w, h);
    node->set_horizontal_scroll_mode(horizontal ? ScrollContainer::SCROLL_MODE_AUTO : ScrollContainer::SCROLL_MODE_DISABLED);
    node->set_vertical_scroll_mode(vertical ? ScrollContainer::SCROLL_MODE_AUTO : ScrollContainer::SCROLL_MODE_DISABLED);
    node->set_clip_contents(true);
    node->set_mouse_filter(Control::MOUSE_FILTER_STOP);
    parent->add_child(node);
    return node;
}

Control *ui::scroll_content(ScrollContainer *parent, float w, float h) {
    Control *node = memnew(Control);
    place(node, 0, 0, w, h);
    node->set_custom_minimum_size(Vector2(w, h));
    node->set_mouse_filter(Control::MOUSE_FILTER_IGNORE);
    parent->add_child(node);
    return node;
}
