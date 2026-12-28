shader_type canvas_item;

// A cat (or a boat, or flames) that is part of a grand building with a depth picture: it's hidden
// behind whatever stands nearer to the viewer. The picture holds u + v for each pixel of the
// building's own, as (u + v + 170) / 340. See MergeGrand.hide_behind.

uniform sampler2D depth_map : filter_nearest, repeat_disable;
uniform vec2 anchor; // The pixel of the picture that sits on the building's centre.
// Where it is, from the building's centre, and how near.
instance uniform vec3 place = vec3(0.0, 0.0, 1000.0);

varying vec2 at;

void vertex() {
	at = VERTEX;
}

void fragment() {
	ivec2 p = ivec2(floor(at + place.xy + anchor));
	ivec2 size = textureSize(depth_map, 0);
	if (all(greaterThanEqual(p, ivec2(0))) && all(lessThan(p, size))) {
		if (texelFetch(depth_map, p, 0).r * 340.0 - 170.0 > place.z + 1.6) {
			COLOR.a = 0.0;
		}
	}
}
