extends RefCounted
## Small shared drawing system for the desktop interface.
##
## StyleBoxes are cached by visual tokens so screens can reuse modern surfaces
## without allocating new resources during every CanvasItem redraw. The helper
## only changes drawing; screen-specific hit rectangles and game state remain
## owned by desktop.gd.

var _surface_cache: Dictionary = {}


func draw_surface(
		control: Control,
		rect: Rect2,
		fill: Color,
		border: Color,
		corner_radius: int = 14,
		border_width: int = 1
) -> void:
	if control == null or rect.size.x <= 0.0 or rect.size.y <= 0.0:
		return
	control.draw_style_box(
			_surface_style(fill, border, corner_radius, border_width), rect
	)


func _surface_style(
		fill: Color,
		border: Color,
		corner_radius: int,
		border_width: int
) -> StyleBoxFlat:
	var radius := maxi(0, corner_radius)
	var width := maxi(0, border_width)
	var key := "%s:%s:%d:%d" % [fill.to_html(true), border.to_html(true), radius, width]
	if _surface_cache.has(key):
		return _surface_cache[key] as StyleBoxFlat

	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.border_width_left = width
	style.border_width_top = width
	style.border_width_right = width
	style.border_width_bottom = width
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_right = radius
	style.corner_radius_bottom_left = radius
	style.anti_aliasing = true
	style.anti_aliasing_size = 1.0
	_surface_cache[key] = style
	return style
