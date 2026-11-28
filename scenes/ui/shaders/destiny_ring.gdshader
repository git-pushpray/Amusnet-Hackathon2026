shader_type canvas_item;
// Colours the ring by destiny, like three loading bars. Each ending owns a
// third of the ring: Apocalypse around 2 o'clock (top right), Ordinary around
// 6 o'clock (bottom), Miracle around 10 o'clock (top left). A third fills
// outward from its centre as that ending's value rises from 0 to 1; whatever
// is not filled stays dimmed.
//
// Colours come from 5-pixel palette strips (art/ui/clock/palettes): pixel 1 is
// used for black, pixel 5 for white, and grays in between blend along the strip.
//
// When an ending reaches 100%, it takes over: its colour spreads both ways
// around the ring from its own section (winner_take 0 -> 1) until it closes
// the full circle, covering the other endings' colours.

uniform sampler2D palette_apocalypse : filter_linear, repeat_disable;
uniform sampler2D palette_ordinary : filter_linear, repeat_disable;
uniform sampler2D palette_miracle : filter_linear, repeat_disable;
uniform float fill_apocalypse : hint_range(0.0, 1.0) = 0.0;
uniform float fill_ordinary : hint_range(0.0, 1.0) = 0.0;
uniform float fill_miracle : hint_range(0.0, 1.0) = 0.0;
uniform vec2 center = vec2(32.0, 32.0);  // ring centre, in texels
uniform float empty_brightness : hint_range(0.0, 1.0) = 0.42;
uniform int winner = -1;  // the ending taking over: 0 apocalypse, 1 ordinary, 2 miracle, -1 none
uniform float winner_take : hint_range(0.0, 1.0) = 0.0;  // 0 = its own section, 1 = the whole ring

float around(float a, float b) {
	// distance between two positions on the ring, as a share of a full turn
	float d = abs(a - b);
	return min(d, 1.0 - d);
}

void fragment() {
	vec4 c = COLOR;  // in Godot 4 this is already texture colour x modulate
	vec2 size = vec2(textureSize(TEXTURE, 0));
	vec2 p = floor(UV * size) + 0.5 - center;
	float turn = atan(p.x, -p.y) / TAU;  // 0 at twelve o'clock, clockwise
	if (turn < 0.0) {
		turn += 1.0;
	}
	vec2 lookup = vec2((c.r * 4.0 + 0.5) / 5.0, 0.5);  // gray -> position on the strip
	float third = 1.0 / 6.0;  // half the width of one ending's section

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

	// Takeover: the winning ending's colour reaches further around the ring,
	// from its own third (1/6 each way) to the whole circle (1/2 each way).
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
