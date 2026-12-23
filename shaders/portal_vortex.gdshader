shader_type spatial;
render_mode blend_mix, cull_disabled, unshaded;

// Portal vortex: polar swirl bands that accelerate and gold-shift with
// u_progress (0 idle, 1 full channel, 1.6 reveal burst).
uniform float u_time : hint_range(0.0, 10000.0) = 0.0;
uniform float u_progress : hint_range(0.0, 2.0) = 0.0;
uniform float u_flow : hint_range(0.1, 2.0) = 0.8;
uniform float u_twist : hint_range(0.0, 4.0) = 1.5;
uniform float u_pattern : hint_range(3.0, 12.0) = 5.0;
uniform vec4 color_cold : source_color = vec4(0.16, 0.78, 0.84, 1.0);
uniform vec4 color_warm : source_color = vec4(1.0, 0.82, 0.45, 1.0);

void fragment() {
	// CylinderMesh packs its front (+Y) cap into UV center (0.25, 0.75)
	// with radius 0.25. Remap that cap to a unit disk; treating it as a full
	// square made the vortex off-center and washed out across the aperture.
	vec2 p = (UV - vec2(0.25, 0.75)) * 4.0;
	float r = length(p);
	float ang = atan(p.y, p.x);
	float speed = u_flow + u_progress * 2.4;
	float twist = u_twist + u_progress * 2.6;
	float swirl = ang + twist * (1.0 - clamp(r, 0.0, 1.0)) + u_time * speed;
	float bands = 0.5 + 0.5 * sin(swirl * 3.0 + r * 6.5 - u_time * 1.4);
	float fine = 0.5 + 0.5 * sin(swirl * 7.0 - u_time * 2.6 + r * 11.0);
	float runes = 0.5 + 0.5 * sin(ang * u_pattern + r * 9.0 - u_time * speed * 0.35);
	// Keep smoothstep edges ordered; reversed edges are undefined in GLSL.
	float core = 1.0 - smoothstep(0.10, 1.05, r);
	float rim = smoothstep(0.70, 1.0, r) * (1.0 - smoothstep(1.0, 1.12, r));
	float heat = clamp(u_progress * 0.62 + bands * 0.38, 0.0, 1.0);
	float face = 1.0 - smoothstep(0.88, 1.0, r);
	float field = clamp(0.14 + 0.58 * bands + 0.20 * fine + 0.08 * runes, 0.0, 1.0);
	field = pow(field, 1.65);
	vec3 deep = mix(color_cold.rgb * 0.08, color_warm.rgb * 0.06, heat);
	vec3 bright = mix(color_cold.rgb * 0.78, color_warm.rgb * 0.90, heat);
	vec3 col = mix(deep, bright, field);
	float glow = core * (0.18 + 0.30 * bands + 0.16 * fine + 0.22 * runes + u_progress * 0.35);
	ALBEDO = col;
	EMISSION = col * (0.50 + u_progress * 1.35) * (0.28 + 0.42 * field + 0.14 * fine + 0.16 * runes + 0.18 * glow + u_progress * 0.18);
	ALPHA = clamp(face * (0.80 + 0.14 * field) + rim * (0.12 + u_progress * 0.10), 0.0, 0.96);
	ROUGHNESS = 0.35;
	METALLIC = 0.0;
}
