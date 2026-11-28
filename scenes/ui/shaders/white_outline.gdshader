shader_type canvas_item;
render_mode unshaded;  // the Play walnut stays bright when the street is dimmed to dusk

uniform float strength : hint_range(0.0, 1.0) = 0.0;
uniform vec4 outline_color : source_color = vec4(1.0);
uniform float width = 2.0;

void fragment() {
	vec4 c = COLOR;
	if (strength > 0.0 && c.a < 0.5) {
		vec2 px = TEXTURE_PIXEL_SIZE * width;
		float a = texture(TEXTURE, UV + vec2(px.x, 0.0)).a
			+ texture(TEXTURE, UV - vec2(px.x, 0.0)).a
			+ texture(TEXTURE, UV + vec2(0.0, px.y)).a
			+ texture(TEXTURE, UV - vec2(0.0, px.y)).a;
		if (a > 0.0) {
			c = vec4(outline_color.rgb, outline_color.a * strength);
		}
	}
	COLOR = c;
}
