shader_type canvas_item;

uniform sampler2D palette_apocalypse : filter_linear, repeat_disable;
uniform sampler2D palette_ordinary : filter_linear, repeat_disable;
uniform sampler2D palette_miracle : filter_linear, repeat_disable;
uniform float fill_apocalypse : hint_range(0.0, 1.0) = 0.0;
uniform float fill_ordinary : hint_range(0.0, 1.0) = 0.0;
uniform float fill_miracle : hint_range(0.0, 1.0) = 0.0;
uniform vec2 center = vec2(32.0, 32.0);
uniform float empty_brightness : hint_range(0.0, 1.0) = 0.42;
uniform int winner = -1;
uniform float winner_take : hint_range(0.0, 1.0) = 0.0;

float around(float a, float b) {
	float d = abs(a - b);
	return min(d, 1.0 - d);
}

void fragment() {
	vec4 c = COLOR;
	vec2 size = vec2(textureSize(TEXTURE, 0));
	vec2 p = floor(UV * size) + 0.5 - center;
	float turn = atan(p.x, -p.y) / TAU;
	if (turn < 0.0) {
		turn += 1.0;
	}
	vec2 lookup = vec2((c.r * 4.0 + 0.5) / 5.0, 0.5);
	float third = 1.0 / 6.0;

	vec3 result = c.rgb * empty_brightness;
	float d = around(turn, 1.0 / 6.0);
	if (d <= third && d <= fill_apocalypse * third) {
		result = texture(palette_apocalypse, lookup).rgb;
	}
	d = around(turn, 3.0 / 6.0);
	if (d <= third && d <= fill_ordinary * third) {
		result = texture(palette_ordinary, lookup).rgb;
	}
	d = around(turn, 5.0 / 6.0);
	if (d <= third && d <= fill_miracle * third) {
		result = texture(palette_miracle, lookup).rgb;
	}

	if (winner >= 0 && winner_take > 0.0) {
		float centre = (float(winner) * 2.0 + 1.0) / 6.0;
		float reach = third + winner_take * (0.5 - third) + 0.001;
		if (around(turn, centre) <= reach) {
			if (winner == 0) {
				result = texture(palette_apocalypse, lookup).rgb;
			} else if (winner == 1) {
				result = texture(palette_ordinary, lookup).rgb;
			} else {
				result = texture(palette_miracle, lookup).rgb;
			}
		}
	}
	COLOR = vec4(result, c.a);
}
