shader_type canvas_item;
// Card defeat dissolve (GAME_RULES 37): noise-threshold alpha cut with a
// burning gold edge. progress 0 = intact, 1 = gone. Paired with
// shaders/fx-dissolve-noise.png (tools/native/fx_noise_gen.cpp).

uniform sampler2D noise_tex : source_color, filter_nearest;
uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform vec4 burn_color : source_color = vec4(1.0, 0.78, 0.35, 1.0);
uniform float edge_width : hint_range(0.01, 0.4) = 0.09;

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	// The generator's value noise tops out below 1.0; remap to full range.
	float n = clamp(texture(noise_tex, UV).r * 1.35, 0.0, 1.0);
	float cut = clamp(progress, 0.0, 1.0);
	float keep = step(cut, n);
	float edge = (1.0 - smoothstep(cut, cut + edge_width, n)) * keep;
	vec4 outc = base;
	outc.a = base.a * keep;
	// Hot rim where the material is actively burning away.
	outc.rgb = mix(outc.rgb, burn_color.rgb, edge);
	outc.rgb += burn_color.rgb * edge * 0.65;
	outc.a = max(outc.a, edge * base.a);
	COLOR = outc;
}
