shader_type canvas_item;

uniform bool active = false;
uniform vec2 cell = vec2(0.0);   // frame size on a sprite sheet, zero outlines the whole texture
uniform vec4 region = vec4(0.0); // x, y, width, height inside the frame
uniform float width = 1.0;       // outline thickness in texture pixels, for sprites drawn scaled down
uniform vec3 ambient_undo = vec3(1.0);  // 1 / the dusk dim, so the outline still shows pure white
uniform bool bag_open = false;    // the rider's bag shows its inside: dark, with the pizza box and the walnut in it
uniform sampler2D bag_mask : filter_nearest;  // white on the bag's inside, laid out like the sheet
uniform vec2 bag_cell = vec2(96.0, 80.0);
uniform vec4 bag_rect = vec4(0.0);     // the inside's bounds in the frame: x0, y0, x1, y1 (exclusive)
uniform vec3 bag_dark : source_color = vec3(0.13, 0.03, 0.04);
uniform vec3 bag_rim : source_color = vec3(0.42, 0.10, 0.10);  // the inside's edge
uniform sampler2D pizza_tex : filter_nearest;
uniform vec4 pizza_rect = vec4(0.0);   // x, y, width, height inside the frame; a negative width mirrors it
uniform sampler2D nut_tex : filter_nearest;
uniform vec4 nut_rect = vec4(0.0);

#include "res://scenes/map/shaders/rim_light.gdshaderinc"

// one of the things inside the bag at cell pixel `g`, over `under`
vec4 inside_bag(sampler2D tex, vec4 rect, vec2 g, vec4 under, vec3 tint) {
	vec2 q = (g - rect.xy) / max(abs(rect.zw), vec2(1.0));
	if (any(lessThan(q, vec2(0.0))) || any(greaterThanEqual(q, vec2(1.0)))) {
		return under;
	}
	if (rect.z < 0.0) {
		q.x = 1.0 - q.x;
	}
	vec4 c = texture(tex, q);
	return vec4(mix(under.rgb, c.rgb * tint, c.a), 1.0);
}

// stitching within the inside's bounds, at cell pixel `g`, colour `t`
bool stitch(vec2 g, vec4 t) {
	return all(greaterThanEqual(g, bag_rect.xy)) && all(lessThan(g, bag_rect.zw)) && t.a > 0.5 && min(t.r, min(t.g, t.b)) > 0.78;
}

// the bag's inside at sheet `uv`, cell pixel `g`: its panel, and the stitching within its bounds
#define IN_BAG(uv, g) (texture(bag_mask, uv).a > 0.5 || stitch(g, texture(TEXTURE, uv)))

void fragment() {
	RIM_FRAGMENT
	// after the dusk shading, so the walnut and the box stand out in the dark bag
	if (bag_open) {
		vec2 g = floor(mod(UV / TEXTURE_PIXEL_SIZE, bag_cell)) + vec2(0.5);
		if (IN_BAG(UV, g)) {
			vec2 p = TEXTURE_PIXEL_SIZE;
			bool rim = !IN_BAG(UV + vec2(p.x, 0.0), g + vec2(1.0, 0.0)) || !IN_BAG(UV - vec2(p.x, 0.0), g - vec2(1.0, 0.0))
					|| !IN_BAG(UV + vec2(0.0, p.y), g + vec2(0.0, 1.0)) || !IN_BAG(UV - vec2(0.0, p.y), g - vec2(0.0, 1.0));
			vec4 c = vec4(rim ? bag_rim : bag_dark, 1.0);
			c = inside_bag(pizza_tex, pizza_rect, g, c, ambient_undo);
			COLOR = inside_bag(nut_tex, nut_rect, g, c, ambient_undo);
		}
	}
	// sprites need a transparent margin of `width` px, the outline is drawn into it
	if (active && COLOR.a < 0.5 && fract(TIME * 2.0) < 0.5) {
		vec2 p = TEXTURE_PIXEL_SIZE;
		vec2 d = p * width;
		float near = texture(TEXTURE, UV + vec2(d.x, 0.0)).a + texture(TEXTURE, UV - vec2(d.x, 0.0)).a
				+ texture(TEXTURE, UV + vec2(0.0, d.y)).a + texture(TEXTURE, UV - vec2(0.0, d.y)).a;
		if (width > 1.0) {  // diagonals too, so a thick outline has no gaps at the corners
			near += texture(TEXTURE, UV + d * 0.7).a + texture(TEXTURE, UV - d * 0.7).a
					+ texture(TEXTURE, UV + vec2(d.x, -d.y) * 0.7).a + texture(TEXTURE, UV - vec2(d.x, -d.y) * 0.7).a;
		}
		vec2 at = mod(UV / p, max(cell, vec2(1.0))) - region.xy;
		bool inside = cell.x == 0.0 || (all(greaterThanEqual(at, vec2(0.0))) && all(lessThan(at, region.zw)));
		if (near > 0.5 && inside) {
			COLOR = vec4(ambient_undo, 1.0);
		}
	}
}
