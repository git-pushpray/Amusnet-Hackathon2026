// Dead Cells-style edge light: a Light2D brightens only the side of a sprite that faces it.
// light() steps from each pixel towards the light. If the first step leaves the sprite the
// pixel is the rim, if one of the next few does it is in the lit band, otherwise it stays in shade.
// Use: #include this, then put RIM_FRAGMENT at the top of fragment().

uniform vec3 actor_shade : source_color = vec3(1.0);  // the side away from every light
uniform float rim_strength = 0.8;   // added on top, so it shows on the near-black crow too
uniform float lit_strength = 0.9;
uniform float lit_glow = 0.25;      // part of the lit band added on top, so dark sprites warm up too
uniform int lit_depth = 4;          // texels of lit band behind the rim

varying float flip_x;               // -1 on a flip_h sprite, whose texture runs right to left

#define RIM_FRAGMENT flip_x = dFdx(UV.x) < 0.0 ? -1.0 : 1.0; COLOR.rgb *= actor_shade;

void light() {
	LIGHT = vec4(0.0);
	vec2 to_light = LIGHT_DIRECTION.xy;
	int depth = lit_depth + 1;
	// outline and empty pixels keep their own colour
	if (texture(TEXTURE, UV).a >= 0.5 && length(to_light) > 0.001) {
		to_light = normalize(to_light);
		to_light.x *= flip_x;
		for (int i = 1; i <= lit_depth; i++) {
			vec2 step_px = round(to_light * float(i));
			if (texture(TEXTURE, UV + step_px * TEXTURE_PIXEL_SIZE).a < 0.5) {
				depth = i;
				break;
			}
		}
	}
	vec3 lamp = LIGHT_COLOR.rgb * LIGHT_ENERGY;
	if (depth == 1) {
		LIGHT = vec4(lamp * rim_strength, LIGHT_COLOR.a);
	} else if (depth <= lit_depth) {
		LIGHT = vec4(lamp * (COLOR.rgb * lit_strength + lit_glow), LIGHT_COLOR.a);
	}
}
