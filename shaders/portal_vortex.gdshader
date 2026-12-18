shader_type spatial;
render_mode blend_add, cull_disabled, unshaded;

// Portal vortex: polar swirl bands that accelerate and gold-shift with
// u_progress (0 idle, 1 full channel, 1.6 reveal burst).
uniform float u_time : hint_range(0.0, 10000.0) = 0.0;
uniform float u_progress : hint_range(0.0, 2.0) = 0.0;
uniform vec4 color_cold : source_color = vec4(0.16, 0.78, 0.84, 1.0);
uniform vec4 color_warm : source_color = vec4(1.0, 0.82, 0.45, 1.0);

void fragment() {
	vec2 p = UV - vec2(0.5);
	float r = length(p) * 2.0;
	float ang = atan(p.y, p.x);
	float speed = 0.6 + u_progress * 2.4;
	float twist = 1.5 + u_progress * 2.6;
	float swirl = ang + twist * (1.0 - clamp(r, 0.0, 1.0)) + u_time * speed;
	float bands = 0.5 + 0.5 * sin(swirl * 3.0 + r * 6.5 - u_time * 1.4);
	float fine = 0.5 + 0.5 * sin(swirl * 7.0 - u_time * 2.6 + r * 11.0);
	float core = smoothstep(1.05, 0.1, r);
	float rim = smoothstep(0.7, 1.0, r) * smoothstep(1.12, 1.0, r);
	float heat = clamp(u_progress * 0.62 + bands * 0.38, 0.0, 1.0);
	vec3 col = mix(color_cold.rgb, color_warm.rgb, heat);
	float glow = core * (0.30 + 0.42 * bands + 0.18 * fine + u_progress * 0.35);
	ALBEDO = col;
	EMISSION = col * (0.8 + u_progress * 2.2) * (glow + rim * 0.8);
	ALPHA = clamp(glow + rim * (0.45 + u_progress * 0.4), 0.0, 1.0) * 0.92;
	ROUGHNESS = 0.35;
	METALLIC = 0.0;
}
