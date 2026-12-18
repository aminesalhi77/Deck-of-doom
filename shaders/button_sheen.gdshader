shader_type canvas_item;
// Button sheen (GAME_RULES 37): a skewed highlight band sweeping across the
// button texture. The sprite carrying this material re-draws the button art,
// so the gold rim and rounded corners stay intact while the band passes.

uniform float time = 0.0;
uniform float speed = 0.55;
uniform float intensity : hint_range(0.0, 1.0) = 0.5;
uniform vec4 sheen_color : source_color = vec4(1.0, 0.94, 0.78, 1.0);

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	float t = fract(time * speed);
	float pos = mix(-0.4, 1.4, t);
	float d = (UV.x + (UV.y - 0.5) * 0.45) - pos;
	float band = exp(-d * d / 0.010);
	base.rgb += sheen_color.rgb * band * intensity * base.a;
	COLOR = base;
}
