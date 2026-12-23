shader_type canvas_item;
render_mode unshaded;

// Grains of sand blown across the screen, all in one draw. The same idea as weather_rain.gdshader.

uniform vec2 area = vec2(720.0, 1280.0);
uniform vec2 scroll = vec2(0.0);
uniform float px = 3.0;
uniform float speed = 900.0;
uniform vec4 light_tone : source_color = vec4(1.0);
uniform vec4 dark_tone : source_color = vec4(1.0);
uniform float amount = 0.0;

varying float along;
varying flat vec4 tone;

void vertex() {
	float near = COLOR.r;
	float len = floor(mix(2.0, 13.0, near * near));
	vec2 box = vec2(len, near > 0.8 ? 2.0 : 1.0);
	vec2 room = area + box * px * 2.0;
	float way = TIME * speed * mix(0.45, 1.0, near);
	vec2 at = VERTEX * room + scroll + vec2(way, way * 0.09);
	at.y += sin(TIME * 2.3 + COLOR.g * 40.0) * 26.0;
	at = mod(at, room) - box * px;
	at = floor(at / px) * px;
	tone = fract(COLOR.g * 7.0) < 0.6 ? light_tone : dark_tone;
	tone.a *= mix(0.5, 1.0, near);
	along = UV.x;
	VERTEX = COLOR.g < amount ? at + UV * box * px : vec2(-9999.0);
}

void fragment() {
	COLOR = vec4(tone.rgb, tone.a * (along < 0.4 ? 0.5 : 1.0));
}
