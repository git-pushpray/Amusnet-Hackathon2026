shader_type canvas_item;

uniform float remaining : hint_range(0.0, 1.0) = 1.0;
uniform vec2 center = vec2(32.0, 32.0);
uniform float passed_brightness : hint_range(0.0, 1.0) = 0.35;

void fragment() {
	vec4 c = COLOR;
	vec2 size = vec2(textureSize(TEXTURE, 0));
	vec2 p = floor(UV * size) + 0.5 - center;
	float angle = atan(p.x, -p.y);
	if (angle < 0.0) {
		angle += TAU;
	}
	if (angle < (1.0 - remaining) * TAU) {
		c.rgb *= passed_brightness;
	}
	COLOR = c;
}
