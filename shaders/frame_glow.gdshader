shader_type canvas_item;
// Rarity frame-chase light (GAME_RULES 37): additive soft-glow halo whose
// colour comes from the sprite's modulate, breathing gently. Replaces the
// old draw_line/draw_circle frame beam so the light is textured, not
// vector-drawn. Reduced motion holds the pulse via a static time uniform.

render_mode blend_add;

uniform float time = 0.0;
uniform float pulse_speed = 3.4;
uniform float pulse_amount : hint_range(0.0, 1.0) = 0.35;

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	float wave = 1.0 - pulse_amount + pulse_amount * (0.5 + 0.5 * sin(time * pulse_speed));
	COLOR = vec4(base.rgb * COLOR.rgb, base.a * wave * COLOR.a);
}
