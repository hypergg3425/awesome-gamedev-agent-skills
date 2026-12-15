shader_type canvas_item;
// Province / country / front borders from static LineMeshes (a handful of draw calls, anti-aliased, widths in screen pixels).
// Every vertex carries the id of its border entry (COLOR.gb); `cls_tex` (128 px wide, R = class/255) says per entry whether it is
// a province border (0), a country border (1) or a war front (2), so a change of ownership only rewrites that tiny texture.
// The mesh is always expanded to `max_half` (the widest class present) and the fragment stage trims each class to its own width:
// the outer band (halo / glow) and the core line are composited here and the outer pixel is feathered.
uniform sampler2D cls_tex : filter_nearest, repeat_disable;
uniform float px_to_world = 1.0;
uniform float max_half = 0.45;
uniform float feather = 1.0;
uniform float prov_visible = 1.0;
uniform vec4 prov_col : source_color = vec4(0.2, 0.15, 0.1, 0.3);
uniform float prov_half = 0.45;
uniform vec4 country_col : source_color = vec4(0.1, 0.07, 0.04, 0.9);
uniform vec4 country_halo : source_color = vec4(1.0, 0.97, 0.88, 0.22);
uniform float country_half = 1.0;
uniform float country_halo_half = 2.3;
uniform vec4 front_col : source_color = vec4(0.85, 0.1, 0.06, 0.95);
uniform vec4 front_glow : source_color = vec4(0.9, 0.12, 0.08, 0.3);
uniform float front_half = 1.5;
uniform float front_glow_half = 3.5;
uniform vec4 frontier_col : source_color = vec4(0.98, 0.80, 0.30, 0.95);
uniform vec4 frontier_halo : source_color = vec4(0.05, 0.04, 0.08, 0.55);
uniform float frontier_half = 1.1;
uniform float frontier_halo_half = 2.8;
uniform float frontier_mode = 0.0;   // 0: draw every class; 1: skip frontier lines (drawn by the pass above the rivers); 2: draw only frontier lines
varying float side;
varying flat float entry;
void vertex() {
	entry = floor(COLOR.g * 255.0 + 0.5) * 256.0 + floor(COLOR.b * 255.0 + 0.5);
	VERTEX += UV * (max_half + 0.5) * px_to_world;
	side = COLOR.r * 2.0 - 1.0;
}
void fragment() {
	int id = int(entry + 0.5);
	float cls = floor(texelFetch(cls_tex, ivec2(id % 128, id / 128), 0).r * 255.0 + 0.5);
	if (cls > 2.5 && cls < 3.5) { discard; }
	if (frontier_mode > 1.5 && cls < 3.5) { discard; }
	if (frontier_mode > 0.5 && frontier_mode < 1.5 && cls > 3.5) { discard; }
	float core_half = prov_half;
	float outer_half = prov_half * prov_visible;
	vec4 core = prov_col;
	vec4 halo = vec4(prov_col.rgb, 0.0);
	if (cls > 3.5) { core_half = frontier_half; outer_half = frontier_halo_half; core = frontier_col; halo = frontier_halo; }
	else if (cls > 1.5) { core_half = front_half; outer_half = front_glow_half; core = front_col; halo = front_glow; }
	else if (cls > 0.5) { core_half = country_half; outer_half = country_halo_half; core = country_col; halo = country_halo; }
	float d = abs(side) * (max_half + 0.5);
	float ac = core.a * mix(step(d, core_half), clamp(core_half + 0.5 - d, 0.0, 1.0), feather);
	float ah = halo.a * mix(step(d, outer_half), clamp(outer_half + 0.5 - d, 0.0, 1.0), feather);
	float a = ac + ah * (1.0 - ac);
	if (a < 0.003) { discard; }
	COLOR = vec4((core.rgb * ac + halo.rgb * ah * (1.0 - ac)) / a, a);
}
