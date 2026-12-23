shader_type canvas_item;
render_mode unshaded, blend_mul;

// Multiplies the island's ground by its light map (see MergeNight). The light comes in steps with an
// ordered dither between them, on the pixels of the art, so it looks drawn rather than blurred.
// The dither idea is from "2D Retro Dithered Lighting" on godotshaders.com.

uniform sampler2D light_map : filter_nearest, repeat_disable;
uniform float night = 0.0;
uniform vec3 ambient = vec3(1.0);
uniform float steps = 11.0;

float bayer2(vec2 a) {
	a = floor(a);
	return fract(a.x * 0.5 + a.y * a.y * 0.75);
}

void fragment() {
	// TEXTURE is the shape of the land.
	vec2 px = floor(UV / TEXTURE_PIXEL_SIZE);
	float threshold = bayer2(px * 0.5) * 0.25 + bayer2(px);
	vec3 light = texture(light_map, UV).rgb;
	light *= 2.0; // The map holds half, to have room for lights that overlap.
	// Only what lamps add to the moonlight comes in steps.
	vec3 lamps = max(light - ambient, vec3(0.0));
	float level = max(lamps.r, max(lamps.g, lamps.b));
	lamps *= floor(level * steps + threshold * 0.8) / steps / max(level, 0.01);
	light = min(light, ambient) + lamps;
	// Where lamps overlap it gets no brighter than by day, and keeps its colour.
	light /= max(1.0, max(light.r, max(light.g, light.b)));
	float land = step(0.5, texture(TEXTURE, UV).a);
	COLOR = vec4(mix(vec3(1.0), light, night * land), 1.0);
}
