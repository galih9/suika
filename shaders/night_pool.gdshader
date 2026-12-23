shader_type canvas_item;
render_mode unshaded, blend_add;

// One light's pool in the light map: UV is the distance from the light, 1 being as far as it reaches.
void fragment() {
	float fade = clamp(1.0 - length(UV), 0.0, 1.0);
	COLOR = vec4(COLOR.rgb * fade * (1.5 - 0.5 * fade), 1.0);
}
