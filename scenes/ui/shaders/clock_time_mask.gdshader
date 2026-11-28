shader_type canvas_item;
// Darkens the part of the clock face whose time has passed, sweeping clockwise
// from twelve o'clock. It decides per texel, so the edge stays pixel-sharp.

uniform float remaining : hint_range(0.0, 1.0) = 1.0;  // 1 = all time left
uniform vec2 center = vec2(32.0, 32.0);                // in texels
uniform float passed_brightness : hint_range(0.0, 1.0) = 0.35;

void fragment() {
	vec4 c = COLOR;  // in Godot 4 this is already texture colour x modulate
	vec2 size = vec2(textureSize(TEXTURE, 0));
	vec2 p = floor(UV * size) + 0.5 - center;
	float angle = atan(p.x, -p.y);  // 0 at twelve o'clock, growing clockwise
	if (angle < 0.0) {
		angle += TAU;
	}
	if (angle < (1.0 - remaining) * TAU) {
		c.rgb *= passed_brightness;
	}
	COLOR = c;
}
