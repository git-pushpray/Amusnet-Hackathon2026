shader_type canvas_item;

uniform sampler2D screen : hint_screen_texture, filter_nearest;
uniform sampler2D feathers : filter_nearest, repeat_disable;
uniform float progress = 0.0;
uniform float reset_cover = 0.0;

const vec2 VIEW = vec2(480.0, 270.0);
const vec2 IMPACT = vec2(240.0, 135.0);
const vec3 BACKING = vec3(0.034, 0.031, 0.046);
const vec3 GLASS = vec3(0.82, 0.9, 1.0);
const int SECTORS = 11;
const int RINGS = 4;
const int FEATHERS = 14;
const float CRACKED = 0.28;  // progress by which the cracks have spread and the first shard drops

float noise(float key) {
	return fract(sin(key * 27.31) * 43758.5453);
}

// The glass breaks like a web: uneven slices around the hit (in turns)...
float slice_edge(int slice) {
	return (float(slice) + (noise(float(slice % SECTORS) + 5.0) - 0.5) * 0.7) / float(SECTORS);
}

// ...each cut straight across at growing distances from it.
float ring_edge(int slice, int ring) {
	float base = ring == 0 ? 34.0 : (ring == 1 ? 76.0 : 135.0);
	return base * (0.75 + 0.5 * noise(float(slice * 7 + ring) + 13.0));
}

vec2 slice_direction(int slice) {
	float angle = (slice_edge(slice) + slice_edge(slice + 1)) * 0.5 * TAU;
	return vec2(cos(angle), sin(angle));
}

int shard_at(vec2 pixel) {
	vec2 from_hit = pixel - IMPACT;
	float first = slice_edge(0);
	float turn = fract(atan(from_hit.y, from_hit.x) / TAU - first) + first;
	int slice = 0;
	while (slice < SECTORS - 1 && turn >= slice_edge(slice + 1)) {
		slice++;
	}
	float out_along = dot(from_hit, slice_direction(slice));
	int ring = 0;
	while (ring < RINGS - 1 && out_along > ring_edge(slice, ring)) {
		ring++;
	}
	return slice * RINGS + ring;
}

bool on_edge(vec2 pixel, int shard) {
	return shard_at(pixel + vec2(1.0, 0.0)) != shard || shard_at(pixel + vec2(0.0, 1.0)) != shard;
}

vec3 broken_screen(vec2 pixel) {
	float reach = smoothstep(0.0, CRACKED, progress) * 290.0;
	for (int shard = 0; shard < SECTORS * RINGS; shard++) {
		int slice = shard / RINGS;
		int ring = shard % RINGS;
		float seed = noise(float(shard) + 41.0);
		// the shards by the hit drop first
		float fall = clamp((progress - CRACKED - float(ring) * 0.05 - seed * 0.1) / 0.5, 0.0, 1.0);
		vec2 direction = slice_direction(slice);
		float inner = ring == 0 ? 0.0 : ring_edge(slice, ring - 1);
		float outer = ring == RINGS - 1 ? inner + 90.0 : ring_edge(slice, ring);
		vec2 center = IMPACT + direction * (inner + outer) * 0.5;
		vec2 moved = vec2(direction.x * 42.0 * fall, direction.y * 14.0 * fall + 340.0 * fall * fall);
		float angle = (seed - 0.5) * 2.2 * fall;
		vec2 delta = pixel - moved - center;
		vec2 at = center + vec2(delta.x * cos(angle) + delta.y * sin(angle), delta.y * cos(angle) - delta.x * sin(angle));
		if (any(lessThan(at, vec2(0.0))) || any(greaterThanEqual(at, VIEW)) || shard_at(at) != shard) {
			continue;
		}
		vec3 color = texture(screen, at / VIEW).rgb * (1.0 - 0.3 * fall);
		vec2 snapped = floor(at) + 0.5;
		bool cracked = fall > 0.0 || distance(snapped, IMPACT) < reach;
		if (cracked && on_edge(snapped, shard_at(snapped))) {
			color = mix(color, GLASS, 0.75);
		}
		return color;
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
		vec3 scene = broken_screen(pixel);
		scene = scatter_feathers(floor(pixel) + 0.5, scene);
		COLOR = vec4(scene * (1.0 - smoothstep(0.8, 1.0, progress)), 1.0);
	}
}
