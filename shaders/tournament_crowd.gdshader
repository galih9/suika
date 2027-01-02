shader_type canvas_item;

// Everyone on the stands of the Grand Summer Tournament, in one picture with four poses below each other: sitting
// twice, then jumping low and high. `bays` says for each pixel which block of seats it belongs to, and each block
// picks its own pose, so a wave can run round the stadium without a sprite for every cat. See MergeTournament.

uniform sampler2D bays : filter_nearest, repeat_disable;
const float BLOCKS = 24.0;
instance uniform float time = 0.0;
instance uniform float wave = 0.0; // Rounds of the wave so far.
instance uniform float cheer = 0.0; // The share of the blocks that is jumping.

void fragment() {
	vec2 at = vec2(UV.x, fract(UV.y * 4.0));
	float bay = floor(textureLod(bays, at, 0.0).r * 25.5 + 0.5);
	float own = fract(bay * 0.618 + 0.13);
	bool up = fract(wave - bay / BLOCKS) < 0.06 || cheer > own;
	float pose = up ? (sin(time * 9.0 + own * 6.0) > 0.2 ? 3.0 : 2.0) : (fract(time * 0.7 + own) < 0.5 ? 0.0 : 1.0);
	COLOR *= textureLod(TEXTURE, vec2(at.x, (at.y + pose) / 4.0), 0.0) / max(texture(TEXTURE, UV), vec4(0.0001));
}
