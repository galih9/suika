shader_type canvas_item;

// Pixel-snapped fruit slicing shader supporting AtlasTexture sub-regions.
// Splits a fruit sprite cleanly along `cut_angle` / `cut_offset` for either half (`half_side` = +1 / -1),
// painting a juicy cross-section seam along the cut edge and an optional hit flash.

uniform vec4 region_uv = vec4(0.0, 0.0, 1.0, 1.0);
uniform float cut_angle = 0.0;
uniform float cut_offset = 0.0;
uniform float half_side = 1.0;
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
	vec2 snapped_local = (floor(local_uv * texel_count) + vec2(0.5)) / texel_count;

	vec2 cut_normal = vec2(-sin(cut_angle), cos(cut_angle));
	float signed_dist = (dot(snapped_local - vec2(0.5), cut_normal) - cut_offset) * half_side;
	if (signed_dist < 0.0) {
		discard;
	}

	vec4 base = texture(TEXTURE, UV);
	if (base.a < 0.05) {
		discard;
	}

	float avg_texels = max((texel_count.x + texel_count.y) * 0.5, 1.0);
	float seam_width = edge_texels / avg_texels;
	vec3 col = base.rgb;
	if (signed_dist < seam_width) {
		float edge_t = clamp(signed_dist / max(seam_width, 0.0001), 0.0, 1.0);
		vec3 inner_flesh = mix(flesh_color.rgb, vec3(1.0), 0.18 * (1.0 - edge_t));
		col = mix(inner_flesh, base.rgb, smoothstep(0.55, 1.0, edge_t));
	}

	col = mix(col, vec3(1.0), hit_flash);
	COLOR = vec4(col, base.a) * v_modulate;
}
