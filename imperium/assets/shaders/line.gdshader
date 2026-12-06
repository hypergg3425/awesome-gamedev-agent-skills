shader_type canvas_item;
// Coast bands / outlines drawn from a LineMesh. The vertex stage widens the line to `half_px` screen pixels (px_to_world = 1 / zoom),
// so widths stay constant on screen at any zoom without rebuilding the mesh. The fragment feathers the outer pixel (anti-aliasing,
// `feather` = 1 on, 0 off) and, for the water band, raises the alpha inside `inner_px` (the second, narrower band).
uniform float half_px = 1.0;
uniform float px_to_world = 1.0;
uniform float inner_px = 0.0;
uniform float feather = 1.0;
uniform vec4 col : source_color = vec4(0.38, 0.62, 0.72, 0.045);
uniform float inner_alpha = 0.1;
varying float side;
void vertex() {
	VERTEX += UV * half_px * px_to_world;
	side = COLOR.r;
}
void fragment() {
	float d = abs(side) * half_px;
	float a = col.a;
	if (d < inner_px) { a = inner_alpha; }
	a *= mix(1.0, clamp(half_px - d + 0.5, 0.0, 1.0), feather);
	COLOR = vec4(col.rgb, a);
}
