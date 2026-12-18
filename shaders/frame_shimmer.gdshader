shader_type canvas_item;
// Rarity frame shimmer (GAME_RULES 37): slow diagonal highlight travelling
// across a card frame texture for epic/legendary rarities. Applied to a
// sprite overlay that sits exactly on the card frame.

uniform float time = 0.0;
uniform float speed = 0.30;
uniform float width : hint_range(0.02, 0.5) = 0.14;
uniform vec4 shimmer_color : source_color = vec4(1.0, 0.9, 0.62, 1.0);
uniform float intensity : hint_range(0.0, 1.0) = 0.65;

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	float t = fract(time * speed);
	// Wrapped diagonal coordinate so the band enters and leaves cleanly.
	float d = fract(UV.x * 0.8 + UV.y * 0.5 - t * 1.8 + 0.5);
	float band = 1.0 - smoothstep(0.0, width, abs(d - 0.5));
	base.rgb += shimmer_color.rgb * band * intensity * base.a;
	COLOR = base;
}
