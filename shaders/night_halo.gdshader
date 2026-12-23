shader_type canvas_item;
render_mode unshaded, blend_add;

// The glow in the air round a bulb, window or flame: rings on the pixels of the art, wavering a
// little. COLOR.a is the radius, in 32nds of an art pixel.

void fragment() {
	float radius = COLOR.a * 32.0;
	vec2 p = floor(UV * radius * 2.0) + 0.5 - radius;
	float beat = 0.95 + 0.05 * sin(TIME * 4.0);
	float fade = clamp(1.0 - length(p) / radius, 0.0, 1.0) * beat;
	COLOR = vec4(COLOR.rgb * floor(fade * fade * 6.0 + 0.5) / 6.0 * 1.1, 1.0);
}
