shader_type canvas_item;
render_mode unshaded;

// The clouds of dust in a desert storm: two drifting looks at one small noise picture, in dithered steps
// on the pixels of the art. One layer over the screen, two texture reads for each pixel.

uniform sampler2D noise : filter_linear, repeat_enable;
uniform vec2 area = vec2(720.0, 1280.0);
uniform vec2 scroll = vec2(0.0);
uniform float px = 3.0;
uniform vec4 thin_tone : source_color = vec4(1.0);
uniform vec4 thick_tone : source_color = vec4(1.0);
uniform float amount = 0.0;

float bayer2(vec2 a) {
	a = floor(a);
	return fract(a.x * 0.5 + a.y * a.y * 0.75);
}

void fragment() {
	vec2 dot_at = floor(UV * area / px);
	vec2 p = (dot_at - floor(scroll / px)) / 128.0;
	float dust = texture(noise, p * vec2(0.42, 1.0) - vec2(TIME * 0.42, TIME * 0.03)).r * 0.62;
	dust += texture(noise, p * vec2(0.9, 2.1) - vec2(TIME * 1.1, TIME * 0.05)).r * 0.38;
	float threshold = bayer2(dot_at * 0.5) * 0.25 + bayer2(dot_at);
	dust = floor(smoothstep(0.32, 0.72, dust) * 5.0 + threshold) / 5.0;
	COLOR = mix(thin_tone, thick_tone, dust);
	COLOR.a *= amount;
}
