#pragma once

#include <godot_cpp/classes/control.hpp>
#include <godot_cpp/classes/label.hpp>
#include <godot_cpp/classes/panel.hpp>
#include <godot_cpp/classes/scroll_container.hpp>
#include <godot_cpp/classes/texture_rect.hpp>
#include <godot_cpp/classes/font.hpp>
#include <godot_cpp/classes/texture2d.hpp>
#include <godot_cpp/variant/color.hpp>
#include <godot_cpp/variant/string.hpp>

#include "ui_widgets.hpp"

namespace godot {

namespace ui {
const Color GOLD = Color(0.9f, 0.7f, 0.36f, 1);
const Color CYAN = Color(0.18f, 0.78f, 0.92f, 1);
const Color EMBER = Color(0.96f, 0.3f, 0.12f, 1);
const Color TEXT = Color(0.93f, 0.9f, 0.82f, 1);
const Color MUTED = Color(0.55f, 0.62f, 0.67f, 1);
const Color INK = Color(0.025f, 0.04f, 0.065f, 0.92f);

void place(Control *node, float x, float y, float w, float h);
void fill(Control *node);
Ref<Texture2D> texture(const String &path);
Ref<Font> font(bool heading = false, bool bold = false);
Panel *panel(Control *parent, float x, float y, float w, float h, const Color &bg = INK, const Color &border = GOLD, int radius = 14, bool textured = true);
Label *label(Control *parent, const String &text, float x, float y, float w, float h, int size = 22, const Color &color = TEXT, bool heading = false, HorizontalAlignment align = HORIZONTAL_ALIGNMENT_LEFT);
TextureRect *image(Control *parent, const String &path, float x, float y, float w, float h, bool cover = false);
DoomIcon *icon(Control *parent, int kind, float x, float y, float size, const Color &color = GOLD);
DoomButton *button(Control *parent, const String &text, float x, float y, float w, float h, int action, bool ornate = true);
void divider(Control *parent, float x, float y, float w, const Color &color = GOLD);
ScrollContainer *scroll(Control *parent, float x, float y, float w, float h, bool horizontal = false, bool vertical = true);
Control *scroll_content(ScrollContainer *parent, float w, float h);
}

} // namespace godot
