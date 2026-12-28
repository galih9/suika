shader_type canvas_item;
render_mode unshaded;

// An item on the island at night: moonlit, with its lower part catching the light that falls on the
// ground in front of it (so the side that faces a lamp is the bright one), and its own windows, bulbs
// and flames shining. See MergeNight.

uniform sampler2D light_map : filter_nearest, repeat_disable;
uniform sampler2D glow_map : filter_nearest, repeat_disable, hint_default_transparent;
uniform vec2 map_origin;
uniform vec2 map_size = vec2(1.0);
uniform vec3 ambient = vec3(1.0);
uniform vec3 tint = vec3(1.0); // The board's own night tint, which is taken off again.
uniform float night = 0.0;
uniform float lift = 0.0; // How far the tint is taken off what shines too.
// Footprint centre on the board, half the footprint's height, and how lit the item is by itself.
instance uniform vec4 foot = vec4(0.0, 0.0, 8.0, 0.0);

varying vec2 at;

void vertex() {
	at = VERTEX;
}

void fragment() {
	vec4 art = COLOR;
	vec2 p = floor(at) + 0.5;
	float edge = max(foot.z - abs(p.x) * 0.5, 0.0);
	float height = edge - p.y;
	vec3 light = texture(light_map, (foot.xy + vec2(p.x, edge + 3.0) - map_origin) / map_size).rgb * 2.0;
	light = max(light - ambient, vec3(0.0)) * (1.0 - smoothstep(6.0, 46.0, height));
	light = floor(light * 10.0 + 0.5) / 10.0;
	vec3 own = mix(ambient, vec3(1.0, 0.9, 0.76), foot.w);
	light = max(ambient + light, own);
	light /= max(1.0, max(light.r, max(light.g, light.b)));
	vec4 glow = texture(glow_map, UV);
	vec3 lit = mix(art.rgb, art.rgb * light, night) / tint;
	COLOR = vec4(mix(lit, glow.rgb / mix(vec3(1.0), tint, lift), glow.a * night), max(art.a, glow.a * night));
}
