shader_type canvas_item;

uniform bool active = false;
uniform vec2 cell = vec2(0.0);   // frame size on a sprite sheet, zero outlines the whole texture
uniform vec4 region = vec4(0.0); // x, y, width, height inside the frame
uniform float width = 1.0;       // outline thickness in texture pixels, for sprites drawn scaled down
uniform vec3 ambient_undo = vec3(1.0);  // 1 / the dusk dim, so the outline still shows pure white

#include "res://scenes/map/shaders/rim_light.gdshaderinc"

void fragment() {
	RIM_FRAGMENT
	// sprites need a transparent margin of `width` px, the outline is drawn into it
	if (active && COLOR.a < 0.5 && fract(TIME * 2.0) < 0.5) {
		vec2 p = TEXTURE_PIXEL_SIZE;
		vec2 d = p * width;
		float near = texture(TEXTURE, UV + vec2(d.x, 0.0)).a + texture(TEXTURE, UV - vec2(d.x, 0.0)).a
				+ texture(TEXTURE, UV + vec2(0.0, d.y)).a + texture(TEXTURE, UV - vec2(0.0, d.y)).a;
		if (width > 1.0) {  // diagonals too, so a thick outline has no gaps at the corners
			near += texture(TEXTURE, UV + d * 0.7).a + texture(TEXTURE, UV - d * 0.7).a
					+ texture(TEXTURE, UV + vec2(d.x, -d.y) * 0.7).a + texture(TEXTURE, UV - vec2(d.x, -d.y) * 0.7).a;
		}
		vec2 at = mod(UV / p, max(cell, vec2(1.0))) - region.xy;
		bool inside = cell.x == 0.0 || (all(greaterThanEqual(at, vec2(0.0))) && all(lessThan(at, region.zw)));
		if (near > 0.5 && inside) {
			COLOR = vec4(ambient_undo, 1.0);
		}
	}
}
