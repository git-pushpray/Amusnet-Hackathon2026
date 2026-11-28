shader_type canvas_item;
render_mode unshaded;

uniform sampler2D current_sky : source_color, filter_nearest;
uniform vec2 current_origin = vec2(0.0);
uniform vec2 current_span = vec2(1.0);
uniform float progress : hint_range(0.0, 1.0) = 0.0;

vec3 sunset(float y) {
	float step_y = floor(y * 72.0) / 72.0;
	vec3 violet = vec3(0.137, 0.133, 0.325);
	vec3 purple = vec3(0.353, 0.196, 0.494);
	vec3 pink = vec3(0.784, 0.286, 0.514);
	vec3 coral = vec3(0.976, 0.427, 0.506);
	vec3 peach = vec3(1.0, 0.827, 0.541);
	vec3 color = mix(violet, purple, smoothstep(0.0, 0.34, step_y));
	color = mix(color, pink, smoothstep(0.26, 0.55, step_y));
	color = mix(color, coral, smoothstep(0.48, 0.68, step_y));
	return mix(color, peach, smoothstep(0.61, 0.80, step_y));
}

void fragment() {
	vec3 original = texture(current_sky, clamp(current_origin + UV * current_span, vec2(0.0), vec2(1.0))).rgb;
	vec3 target = sunset(UV.y);
	vec2 at = floor(UV * vec2(480.0, 270.0));
	float sun_y = round(mix(320.0, 161.0, progress));
	float sun_row = at.y - sun_y;
	bool sun = distance(at, vec2(112.0, sun_y)) <= 49.0;
	bool stripe = sun_row >= 0.0 && mod(sun_row, 10.0) < floor((sun_row + 7.0) / 10.0);
	if (sun && !stripe) {
		target = vec3(1.0, 0.827, 0.541);
	}
	COLOR = vec4(mix(original, target, progress), 1.0);
}
