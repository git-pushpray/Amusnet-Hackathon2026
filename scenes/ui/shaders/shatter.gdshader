shader_type canvas_item;

uniform sampler2D screen : hint_screen_texture, filter_nearest;
uniform sampler2D feathers : filter_nearest, repeat_disable;
uniform float progress = 0.0;
uniform float reset_cover = 0.0;

const vec2 VIEW = vec2(480.0, 270.0);
const vec2 IMPACT = vec2(240.0, 135.0);
const vec3 BACKING = vec3(0.034, 0.031, 0.046);
const int BANDS = 12;
const int FEATHERS = 14;

float noise(float key) {
	return fract(sin(key * 27.31) * 43758.5453);
}

float band_edge(float x, int band) {
	float y = float(band) * VIEW.y / float(BANDS);
	if (band == 0 || band == BANDS) {
		return y;
	}
	float slope = (noise(float(band) + 18.0) - 0.5) * (x / VIEW.x - 0.5) * 20.0;
	float nick = (noise(floor(x / 6.0) + float(band) * 83.0) - 0.5) * 5.0;
	return y + slope + nick;
}

vec3 peel_screen(vec2 pixel) {
	for (int band = 0; band < BANDS; band++) {
		float id = float(band);
		float seed = noise(id + 41.0);
		float distance_to_hit = abs(id + 0.5 - float(BANDS) * 0.5) / (float(BANDS) * 0.5);
		float peel = smoothstep(0.15 + distance_to_hit * 0.13 + seed * 0.08, 0.91, progress);
		float side = mod(id, 2.0) == 0.0 ? -1.0 : 1.0;
		vec2 pull = vec2(side * (340.0 + seed * 185.0) * peel, 54.0 * peel * peel);
		vec2 at = pixel - round(pull);
		at.y -= round((at.x - IMPACT.x) * side * peel * 0.065);
		if (any(lessThan(at, vec2(0.0))) || any(greaterThanEqual(at, VIEW))) {
			continue;
		}
		float top = band_edge(at.x, band);
		float bottom = band_edge(at.x, band + 1);
		if (at.y >= top && at.y < bottom) {
			return texture(screen, at / VIEW).rgb * (1.0 - 0.48 * peel);
		}
	}
	return BACKING;
}

vec3 scatter_feathers(vec2 pixel, vec3 scene) {
	for (int index = 0; index < FEATHERS; index++) {
		float id = float(index);
		float seed = noise(id + 3.0);
		float flight = clamp((progress - seed * 0.075) / 0.73, 0.0, 1.0);
		float angle = id * 2.39996;
		vec2 direction = vec2(cos(angle), sin(angle));
		vec2 center = IMPACT + direction * (16.0 + (flight - 0.32 * flight * flight) * (153.0 + 182.0 * seed));
		center.y += 94.0 * flight * flight;
		float size = 13.0 + 29.0 * noise(id + 77.0);
		vec2 delta = (pixel - center) / size;
		if (any(greaterThan(abs(delta), vec2(0.73)))) {
			continue;
		}
		float turn = angle + (seed - 0.5) * flight * 2.6;
		vec2 axis = vec2(cos(turn), sin(turn));
		vec2 uv = vec2(dot(delta, axis), dot(delta, vec2(-axis.y, axis.x))) + 0.5;
		if (any(lessThan(uv, vec2(0.0))) || any(greaterThanEqual(uv, vec2(1.0)))) {
			continue;
		}
		vec4 feather = texture(feathers, vec2((uv.x + mod(id, 3.0)) / 3.0, uv.y));
		float opacity = smoothstep(0.0, 0.08, flight) * (1.0 - smoothstep(0.57, 1.0, flight));
		scene = mix(scene, feather.rgb, feather.a * opacity);
	}
	return scene;
}

void fragment() {
	if (reset_cover > 0.0) {
		COLOR = vec4(0.0, 0.0, 0.0, reset_cover);
	} else {
		vec2 pixel = SCREEN_UV * VIEW;
		vec3 scene = peel_screen(pixel);
		scene = scatter_feathers(floor(pixel) + 0.5, scene);
		COLOR = vec4(scene * (1.0 - smoothstep(0.69, 1.0, progress)), 1.0);
	}
}
