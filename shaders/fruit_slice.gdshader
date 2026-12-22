shader_type canvas_item;

// Pixel-snapped fruit slicing shader supporting AtlasTexture sub-regions.
// Keeps the part of a fruit sprite on the inner side of every cut, painting a juicy cross-section
// seam along the cut edges and an optional hit flash.

// Must match MAX_CUTS in slash_arena.gd.
const int MAX_CUTS = 5;

uniform vec4 region_uv = vec4(0.0, 0.0, 1.0, 1.0);
// Each cut keeps the texels, measured from the sprite centre, where dot(texel, cut.xy) >= cut.z.
uniform vec3 cuts[MAX_CUTS];
uniform int cut_count = 0;
uniform vec4 flesh_color : source_color = vec4(1.0, 0.92, 0.82, 1.0);
uniform float edge_texels = 2.0;
uniform float hit_flash : hint_range(0.0, 1.0) = 0.0;

varying vec4 v_modulate;

void vertex() {
	v_modulate = COLOR;
}

void fragment() {
	vec2 local_uv = (UV - region_uv.xy) / max(region_uv.zw, vec2(0.0001));
	vec2 texel_count = max(round(region_uv.zw / max(TEXTURE_PIXEL_SIZE, vec2(0.00001))), vec2(1.0));
	vec2 texel = floor(local_uv * texel_count) + vec2(0.5) - texel_count * 0.5;

	float signed_dist = 100000.0;
	for (int i = 0; i < cut_count; i++) {
		signed_dist = min(signed_dist, dot(texel, cuts[i].xy) - cuts[i].z);
	}
	if (signed_dist < 0.0) {
		discard;
	}

	vec4 base = texture(TEXTURE, UV);
	if (base.a < 0.05) {
		discard;
	}

	vec3 col = base.rgb;
	if (signed_dist < edge_texels) {
		float edge_t = clamp(signed_dist / max(edge_texels, 0.0001), 0.0, 1.0);
		vec3 inner_flesh = mix(flesh_color.rgb, vec3(1.0), 0.18 * (1.0 - edge_t));
		col = mix(inner_flesh, base.rgb, smoothstep(0.55, 1.0, edge_t));
	}

	col = mix(col, vec3(1.0), hit_flash);
	COLOR = vec4(col, base.a) * v_modulate;
}
