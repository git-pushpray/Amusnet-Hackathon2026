shader_type canvas_item;
// Keeps pixel art crisp at any scale, including the in-between sizes while the
// frame grows. Pixels stay hard-edged; only their borders blend, by less than
// one screen pixel. At whole-number scales (1x, 2x) it matches plain
// nearest-neighbour exactly. The node's texture filter must be Linear.
//
// The clock is drawn into a transparent SubViewport, whose image comes out with
// colours already multiplied by their alpha, so it is blended that way
// (blend_premul_alpha); otherwise see-through parts would draw too dark.
render_mode blend_premul_alpha;

void fragment() {
	vec2 size = vec2(textureSize(TEXTURE, 0));
	vec2 p = UV * size;
	vec2 width = fwidth(p);          // how many texels one screen pixel covers
	vec2 border = floor(p + 0.5);    // nearest border between two texels
	p = border + clamp((p - border) / width, -0.5, 0.5);
	// Not "* COLOR": in Godot 4 COLOR already holds the texture sampled at the
	// unshifted UV, which would blur the result.
	COLOR = texture(TEXTURE, p / size);
}
