shader_type canvas_item;
render_mode unshaded;

// An item's outline in one flat colour (COLOR of the drawing is that colour).
varying flat vec4 colour;

void vertex() {
	colour = COLOR;
}

void fragment() {
	COLOR = vec4(colour.rgb, step(0.5, texture(TEXTURE, UV).a));
}
