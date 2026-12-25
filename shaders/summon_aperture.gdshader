shader_type canvas_item;
render_mode unshaded;

// Re-samples the approved background's own aperture crop. Polar refraction and
// traveling ribbons make normal-motion flow legible while reduced motion parks
// the same surface on a quiet, readable frame.
uniform sampler2D world_texture : filter_linear;
uniform vec4 world_uv_rect = vec4(0.38, 0.32, 0.13, 0.38);
uniform float motion_time = 0.0;
uniform float flow_rate : hint_range(0.1, 2.0) = 0.78;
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
	float vortex = sin(radius * 11.0 - phase * 1.85
			+ sin(angle * 2.0 - phase * 0.8) * 0.7);
	vec2 tangent = vec2(-p.y, p.x);
	vec2 displacement = tangent * vortex * (0.072 * falloff);
	displacement += vec2(
		sin(angle * 3.0 - phase * 1.25 + radius * 7.0),
		cos(angle * 2.0 + phase * 1.05 - radius * 9.0)
	) * (0.024 * falloff);
	vec2 warped_uv = clamp(uv + displacement, vec2(0.01), vec2(0.99));
	vec2 source_uv = world_uv_rect.xy + warped_uv * world_uv_rect.zw;
	vec3 color = texture(world_texture, source_uv).rgb;

	// Give the center depth, then lay clearly traveling liquid-light bands over
	// the painted source. The underlying scene remains visible between them.
	float interior = 1.0 - smoothstep(0.06, 1.05, radius);
	float flow = 0.5 + 0.5 * sin(radius * 17.0 - angle * 3.0 - phase * 1.85
			+ sin(angle * 3.0 + phase * 0.55) * 0.55);
	float ripple = 0.5 + 0.5 * sin(radius * 29.0 + angle * 2.0 + phase * 1.55
			+ sin(angle * 2.0 - phase * 0.3) * 0.4);
	float ribbon = smoothstep(0.64, 0.98, flow);
	float edge_glow = exp(-pow((radius - 0.84) * 8.0, 2.0));
	color *= mix(0.82, 0.52, interior);
	color *= 0.78 + flow * 0.28;
	color = mix(color, primary_color.rgb, (0.06 + ribbon * 0.16) * falloff);
	color = mix(color, secondary_color.rgb, ripple * 0.06 * falloff);
	color += primary_color.rgb * (edge_glow * 0.12 + ribbon * 0.07 * falloff);
	color += secondary_color.rgb * ripple * 0.025 * falloff;

	COLOR = vec4(color, aperture_mask);
}
