shader_type canvas_item;
render_mode unshaded;

// Re-samples the approved background's own aperture crop. Small polar UV
// displacement animates the painted interior without introducing another gate.
uniform sampler2D world_texture : filter_linear;
uniform vec4 world_uv_rect = vec4(0.38, 0.32, 0.13, 0.38);
uniform float motion_time = 0.0;
uniform float flow_rate : hint_range(0.1, 2.0) = 0.56;
uniform float aperture_shape : hint_range(0.0, 1.0) = 0.0;
uniform vec4 primary_color : source_color = vec4(0.38, 0.76, 0.52, 1.0);
uniform vec4 secondary_color : source_color = vec4(0.22, 0.60, 0.48, 1.0);

void fragment() {
	vec2 uv = UV;
	vec2 p = (uv - vec2(0.5)) * 2.0;
	float abs_x = abs(p.x);

	// Rounded arch for Verdant/Azure, blended toward round apertures for
	// Violet/Prismatic. The soft edge preserves the illustrated stone rim.
	float arch_top = 0.035 + (1.0 - sqrt(max(0.0, 1.0 - abs_x * abs_x))) * 0.90;
	float arch_bottom = 0.985 - uv.y;
	float arch_side = min(uv.x, 1.0 - uv.x);
	float arch_edge = min(min(uv.y - arch_top, arch_bottom), arch_side);
	float arch_mask = smoothstep(0.0, 0.035, arch_edge);
	float circle_radius = length(vec2(p.x * 0.94, p.y));
	float circle_mask = 1.0 - smoothstep(0.94, 1.0, circle_radius);
	float aperture_mask = mix(arch_mask, circle_mask, aperture_shape);

	float radius = length(vec2(p.x * 0.92, p.y));
	float angle = atan(p.y, p.x);
	float phase = motion_time * flow_rate;
	float falloff = max(0.0, 1.0 - radius * radius);
	float current = sin(radius * 10.5 - phase * 1.55 + sin(angle * 2.0 - phase * 0.7) * 0.55);
	vec2 tangent = vec2(-p.y, p.x);
	vec2 displacement = tangent * current * (0.025 * falloff);
	displacement += vec2(
		sin(angle * 3.0 - phase + radius * 6.0),
		cos(angle * 2.0 + phase * 0.82 - radius * 8.0)
	) * (0.009 * falloff);
	vec2 warped_uv = clamp(uv + displacement, vec2(0.01), vec2(0.99));
	vec2 source_uv = world_uv_rect.xy + warped_uv * world_uv_rect.zw;
	vec3 color = texture(world_texture, source_uv).rgb;

	// Moving color/refraction washes ride over the original painted surface;
	// their strength is intentionally restrained so each rarity keeps its art.
	float filament = 0.5 + 0.5 * sin(angle * 2.0 - radius * 13.0 + phase * 1.45);
	float ripple = 0.5 + 0.5 * sin(radius * 28.0 - phase * 2.2 + sin(angle * 2.0 + phase) * 0.65);
	float edge_glow = exp(-pow((radius - 0.84) * 8.0, 2.0));
	color = mix(color, primary_color.rgb, 0.045 + filament * 0.075);
	color = mix(color, secondary_color.rgb, ripple * 0.045);
	color += primary_color.rgb * (edge_glow * 0.12 + ripple * 0.035);
	color *= 0.91 + filament * 0.09;

	// Fully replace the still pixels inside the soft mask with their warped
	// sample. At rest the source and plate align pixel-for-pixel; reduced motion
	// parks the clock and therefore retains a crisp, informative static scene.
	COLOR = vec4(color, aperture_mask);
}
