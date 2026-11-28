shader_type canvas_item;

uniform bool active = false;

void fragment() {
	// sprites need a transparent 1 px margin, the outline is drawn into it
	if (active && COLOR.a < 0.5 && fract(TIME * 2.0) < 0.5) {
		vec2 p = TEXTURE_PIXEL_SIZE;
		float near = texture(TEXTURE, UV + vec2(p.x, 0.0)).a + texture(TEXTURE, UV - vec2(p.x, 0.0)).a
				+ texture(TEXTURE, UV + vec2(0.0, p.y)).a + texture(TEXTURE, UV - vec2(0.0, p.y)).a;
		if (near > 0.5) {
			COLOR = vec4(1.0);
		}
	}
}
