shader_type canvas_item;

uniform sampler2D screen : hint_screen_texture, filter_nearest;
uniform float progress = 0.0;

vec2 rand2(vec2 p) {
	return fract(sin(vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)))) * 43758.5453);
}

void fragment() {
	// voronoi shards: cracks show first, then each shard drops and the screen goes black
	vec2 grid = SCREEN_UV * vec2(9.0, 5.0);
	vec2 shard = vec2(0.0);
	float best = 9.0;
	float second = 9.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 id = floor(grid) + vec2(float(x), float(y));
			float d = distance(grid, id + rand2(id));
			if (d < best) {
				second = best;
				best = d;
				shard = id;
			} else if (d < second) {
				second = d;
			}
		}
	}
	vec2 r = rand2(shard);
	float fall = max(progress - 0.25 - r.x * 0.2, 0.0);
	vec2 uv = SCREEN_UV - vec2((r.y - 0.5) * 0.3 * fall, fall * fall * 2.5);
	vec3 colour = uv.y < 0.0 ? vec3(0.0) : texture(screen, uv).rgb * (1.0 - fall);
	if (second - best < 0.04 && progress > 0.0) {
		colour = mix(colour, vec3(1.0), 1.0 - smoothstep(0.4, 0.8, progress));
	}
	COLOR = vec4(mix(colour, vec3(0.0), smoothstep(0.8, 1.0, progress)), 1.0);
}
