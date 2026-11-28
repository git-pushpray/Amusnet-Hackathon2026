shader_type canvas_item;

uniform bool active = false;
uniform vec2 cell = vec2(0.0);   // frame size on a sprite sheet, zero outlines the whole texture
uniform vec4 region = vec4(0.0); // x, y, width, height inside the frame

void fragment() {
	// sprites need a transparent 1 px margin, the outline is drawn into it
	if (active && COLOR.a < 0.5 && fract(TIME * 2.0) < 0.5) {
		vec2 p = TEXTURE_PIXEL_SIZE;
		float near = texture(TEXTURE, UV + vec2(p.x, 0.0)).a + texture(TEXTURE, UV - vec2(p.x, 0.0)).a
				+ texture(TEXTURE, UV + vec2(0.0, p.y)).a + texture(TEXTURE, UV - vec2(0.0, p.y)).a;
		vec2 at = mod(UV / p, max(cell, vec2(1.0))) - region.xy;
		bool inside = cell.x == 0.0 || (all(greaterThanEqual(at, vec2(0.0))) && all(lessThan(at, region.zw)));
		if (near > 0.5 && inside) {
			COLOR = vec4(1.0);
		}
	}
}
