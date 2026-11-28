shader_type canvas_item;
render_mode blend_premul_alpha;

void fragment() {
	vec2 size = vec2(textureSize(TEXTURE, 0));
	vec2 p = UV * size;
	vec2 width = fwidth(p);
	vec2 border = floor(p + 0.5);
	p = border + clamp((p - border) / width, -0.5, 0.5);
	COLOR = texture(TEXTURE, p / size);
}
