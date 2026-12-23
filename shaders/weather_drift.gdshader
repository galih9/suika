shader_type canvas_item;
render_mode unshaded;

// Snowflakes or autumn leaves sailing down, all in one draw. The same idea as weather_rain.gdshader, but
// each one is a little picture from `shapes` (a row of square frames) and sways on its way.

uniform sampler2D shapes : filter_nearest, repeat_disable;
uniform float frames = 4.0;
uniform float frame_size = 7.0; // In pixels of the art.
uniform float spin = 0.0; // Frames a second; at 0 each keeps the one for its size.
uniform vec2 area = vec2(720.0, 1280.0);
uniform vec2 scroll = vec2(0.0);
uniform float px = 3.0;
uniform vec2 speed = vec2(20.0, 90.0);
uniform float sway = 20.0;
uniform vec4 tone_a : source_color = vec4(1.0);
uniform vec4 tone_b : source_color = vec4(1.0);
uniform vec4 tone_c : source_color = vec4(1.0);
uniform float amount = 0.0;

varying flat vec4 tone;
varying flat float frame;

void vertex() {
	float near = COLOR.r;
	float own = fract(COLOR.g * 37.0); // Another random number, for when it sways and its colour.
	float side = frame_size * px;
	vec2 room = area + side * 2.0;
	float swing = TIME * mix(0.9, 1.7, own) + own * 40.0;
	vec2 at = VERTEX * room + scroll + speed * TIME * mix(0.55, 1.0, near);
	at += vec2(sin(swing), cos(swing * 2.0) * 0.25) * sway;
	at = mod(at, room) - side;
	at = floor(at / px) * px;
	frame = spin > 0.0 ? mod(floor(TIME * spin * mix(0.7, 1.2, own) + own * 9.0), frames) : floor(near * frames * 0.999);
	tone = own < 0.4 ? tone_a : (own < 0.75 ? tone_b : tone_c);
	tone.a *= mix(0.7, 1.0, near);
	VERTEX = COLOR.g < amount ? at + UV * side : vec2(-9999.0);
}

void fragment() {
	vec4 shape = texture(shapes, vec2((frame + UV.x) / frames, UV.y));
	COLOR = vec4(tone.rgb * shape.rgb, tone.a * shape.a);
}
