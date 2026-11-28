shader_type canvas_item;
// Colours the crow with a mix of the three destiny palettes, weighted by how
// far each ending has got. The strength is the total progress, so the crow
// starts white and is fully coloured once the endings add up to 100%.

uniform sampler2D palette_apocalypse : filter_linear, repeat_disable;
uniform sampler2D palette_ordinary : filter_linear, repeat_disable;
uniform sampler2D palette_miracle : filter_linear, repeat_disable;
uniform float fill_apocalypse : hint_range(0.0, 1.0) = 0.0;
uniform float fill_ordinary : hint_range(0.0, 1.0) = 0.0;
uniform float fill_miracle : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec4 c = COLOR;  // in Godot 4 this is already texture colour x modulate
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
