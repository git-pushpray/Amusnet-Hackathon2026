shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;
uniform vec2 centre = vec2(0.5);
uniform float radius = 0.0;
uniform float width = 0.07;
uniform float strength = 0.0;
uniform vec4 tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);

void fragment() {
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 d = (SCREEN_UV - centre) * vec2(aspect, 1.0);
	float dist = length(d);
	float x = (dist - radius) / width;
	float band = exp(-x * x * 3.0);
	vec2 dir = dist > 0.0001 ? d / dist : vec2(0.0);
	vec2 push = dir * sin(x * 2.4) * band * strength * 0.035;
	vec3 c = texture(screen_texture, SCREEN_UV - push / vec2(aspect, 1.0)).rgb;
	float rim = exp(-x * x * 10.0) * strength;
	COLOR = vec4(c + tint.rgb * rim * 0.45, 1.0);
}
