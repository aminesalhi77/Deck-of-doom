shader_type canvas_item;
// Pulsing glow halo (GAME_RULES 37): breathes a radial glow sprite behind
// reward chests, medal stamps and summon reveals. Reduced motion holds the
// pulse at its mid value by keeping time static from GDScript.

uniform float time = 0.0;
uniform float pulse_speed = 2.6;
uniform float pulse_amount : hint_range(0.0, 1.0) = 0.4;
uniform float brightness : hint_range(0.0, 2.0) = 1.0;

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	float wave = 0.5 + 0.5 * sin(time * pulse_speed);
	float pulse = 1.0 - pulse_amount + pulse_amount * wave;
	base.a *= pulse * brightness;
	COLOR = base;
}
