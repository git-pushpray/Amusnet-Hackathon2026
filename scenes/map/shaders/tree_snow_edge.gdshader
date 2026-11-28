shader_type canvas_item;

void fragment() {
	// the tree atlas has 25 frames laid out horizontally.
	float frame_x = fract(UV.x * 25.0);
	float side = abs(frame_x - 0.5) * 2.0;
	float hem = 1.0 - 0.066 * pow(side, 4.0);
	hem += 0.004 * sin(frame_x * 51.0) + 0.003 * sin(frame_x * 127.0);
	float dissolve = smoothstep(hem - 0.072, hem - 0.006, UV.y);
	float snow = step(0.045, COLOR.b - COLOR.r);
	COLOR.a *= 1.0 - dissolve * snow;
}
