shader_type canvas_item;
// Greys out and slightly darkens everything drawn below it (the world) during a
// time stop. It sits on a canvas layer just under the character frame, so the
// frame keeps its colours. "amount" fades it in and out (0 = off, 1 = full).

uniform sampler2D screen_texture : hint_screen_texture, filter_linear;
uniform float amount : hint_range(0.0, 1.0) = 0.0;
uniform float colour_removed : hint_range(0.0, 1.0) = 0.85;  // 1 = fully grey
uniform float darken : hint_range(0.0, 1.0) = 0.2;

void fragment() {
	vec3 c = texture(screen_texture, SCREEN_UV).rgb;
	float lum = dot(c, vec3(0.299, 0.587, 0.114));
	vec3 grey = mix(c, vec3(lum), colour_removed) * (1.0 - darken);
	COLOR = vec4(mix(c, grey, amount), 1.0);
}
