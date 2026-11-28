shader_type canvas_item;

uniform sampler2D palette_apocalypse : filter_linear, repeat_disable;
uniform sampler2D palette_ordinary : filter_linear, repeat_disable;
uniform sampler2D palette_miracle : filter_linear, repeat_disable;
uniform float fill_apocalypse : hint_range(0.0, 1.0) = 0.0;
uniform float fill_ordinary : hint_range(0.0, 1.0) = 0.0;
uniform float fill_miracle : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec4 c = COLOR;
	float total = fill_apocalypse + fill_ordinary + fill_miracle;
	if (total > 0.0) {
		vec2 lookup = vec2((c.r * 4.0 + 0.5) / 5.0, 0.5);
		vec3 mixed = (texture(palette_apocalypse, lookup).rgb * fill_apocalypse
			+ texture(palette_ordinary, lookup).rgb * fill_ordinary
			+ texture(palette_miracle, lookup).rgb * fill_miracle) / total;
		c.rgb = mix(c.rgb, mixed, min(total, 1.0));
	}
	COLOR = c;
}
