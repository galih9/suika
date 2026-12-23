shader_type canvas_item;
render_mode unshaded;

// All the raindrops of a shower in one draw. The vertex shader makes them fall, so the phone's processor
// does nothing for them. Each drop is a quad: VERTEX is its place in the shower (0 to 1), UV the corner,
// COLOR.r how near it is and COLOR.g its turn to show as `amount` rises. See MergeWeather.

uniform vec2 area = vec2(720.0, 1280.0);
uniform vec2 scroll = vec2(0.0); // Follows the island when the player looks around.
uniform float px = 3.0; // Size of one pixel of the art.
uniform float slant = 0.2; // Pixels to the right for each one down.
uniform float drop_length = 8.0;
uniform float speed = 900.0;
uniform vec4 tone : source_color = vec4(1.0);
uniform float amount = 0.0;

varying vec2 cell;
varying flat vec2 box;
varying flat float strength;

void vertex() {
	float near = COLOR.r;
	float len = floor(drop_length * mix(0.55, 1.0, near));
	box = vec2(floor((len - 1.0) * slant) + 1.0, len);
	vec2 room = area + box * px * 2.0;
	float fall = TIME * speed * mix(0.7, 1.0, near);
	vec2 at = mod(VERTEX * room + scroll + vec2(slant, 1.0) * fall, room) - box * px;
	at = floor(at / px) * px;
	cell = UV * box;
	strength = mix(0.45, 1.0, near);
	VERTEX = COLOR.g < amount ? at + cell * px : vec2(-9999.0);
}

void fragment() {
	// A stair of single pixels, brighter towards the bottom.
	vec2 c = floor(cell);
	float on = step(abs(c.x - floor(c.y * slant)), 0.5);
	float head = floor((c.y + 1.0) / box.y * 3.0 + 0.5) / 3.0;
	COLOR = vec4(tone.rgb, tone.a * on * strength * mix(0.35, 1.0, head));
}
