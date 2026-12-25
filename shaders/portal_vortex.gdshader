shader_type spatial;
render_mode blend_mix, cull_disabled, unshaded;

// Historical 3D portal shader, retained as source only. Current desktop Summon
// uses Sprite2D art and never loads this spatial shader.
// A deliberately high-contrast, tier-tinted portal face. The CylinderMesh
// front cap occupies a quarter-sized UV island centered at (0.25, 0.75), so
// remap that cap before evaluating the circular vortex field.
uniform float u_time : hint_range(0.0, 10000.0) = 0.0;
uniform float u_progress : hint_range(0.0, 2.0) = 0.0;
uniform float u_flow : hint_range(0.1, 2.0) = 0.8;
uniform float u_twist : hint_range(0.0, 4.0) = 1.5;
uniform float u_pattern : hint_range(3.0, 12.0) = 5.0;
uniform vec4 color_cold : source_color = vec4(0.16, 0.78, 0.84, 1.0);
uniform vec4 color_warm : source_color = vec4(1.0, 0.82, 0.45, 1.0);

void fragment() {
	vec2 p = (UV - vec2(0.25, 0.75)) * 4.0;
	float r = length(p);
	float angle = atan(p.y, p.x);
	float speed = u_flow + u_progress * 2.4;
	float twist = u_twist + u_progress * 2.6;
	float spiral_angle = angle + twist * (1.0 - clamp(r, 0.0, 1.0)) - u_time * speed;

	// Three broad curling arms carry the eye inward; finer bands and rune
	// spokes keep the aperture from reading as a flat, uniformly lit disc.
	float broad = 0.5 + 0.5 * sin(spiral_angle * 3.0 - r * 12.0);
	float arms = pow(max(0.0, 0.5 + 0.5 * cos(spiral_angle * 3.0 + r * 8.0)), 3.0);
	float fine = 0.5 + 0.5 * sin(spiral_angle * 8.0 + r * 19.0 - u_time * speed * 1.7);
	float runes = 0.5 + 0.5 * sin(angle * u_pattern + r * 22.0 - u_time * speed * 0.42);
	float spokes = pow(max(0.0, 0.5 + 0.5 * cos(angle * u_pattern - u_time * speed * 0.2)), 7.0);
	float portal_rim = 1.0 - smoothstep(0.0, 0.12, abs(r - 0.91));
	float core_glow = exp(-r * r * 34.0);
	float dark_eye = 1.0 - smoothstep(0.06, 0.30, r);
	float face = 1.0 - smoothstep(0.94, 1.0, r);
	float heat = clamp(u_progress * 0.62 + broad * 0.24 + arms * 0.14, 0.0, 1.0);

	float field = clamp(0.06 + 0.32 * broad + 0.38 * arms + 0.16 * fine + 0.08 * runes, 0.0, 1.0);
	field = smoothstep(0.16, 0.76, field);
	vec3 abyss = mix(color_cold.rgb * 0.035, color_warm.rgb * 0.045, heat);
	vec3 current = mix(color_cold.rgb * 0.72, color_warm.rgb * 0.86, heat);
	vec3 col = mix(abyss, current, field);
	vec3 eye = mix(color_cold.rgb * 0.12, color_warm.rgb * 0.16, heat);
	col = mix(col, eye, dark_eye * 0.72);
	col += color_cold.rgb * portal_rim * 0.30;
	col += color_warm.rgb * core_glow * 0.52;
	col += mix(color_cold.rgb, color_warm.rgb, heat) * spokes * 0.24;

	ALBEDO = col;
	// Keep the vortex vivid without clipping its color into a pale hotspot.
	EMISSION = col * (0.10 + arms * 0.35 + runes * 0.08 + u_progress * 0.16);
	ALPHA = clamp(face * (0.88 + 0.10 * field) + portal_rim * 0.04, 0.0, 0.97);
	ROUGHNESS = 0.3;
	METALLIC = 0.0;
}
