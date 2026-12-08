shader_type canvas_item;
render_mode unshaded, blend_mix;

// Godot 4.7 GL Compatibility (WebGL2 / GLES3) combat FX shader.
// Budget: 1 quad (2 tris), 1 texture sample, 1 draw call per effect instance.
// Uses blend_mix and preserves baked frame RGB so mark (#F2E8A0) and crit (#E5463C)
// never blow out to white when rendered over battle backgrounds.

uniform int hframes : hint_range(1, 16) = 1;
uniform int vframes : hint_range(1, 16) = 1;
uniform int frame : hint_range(0, 255) = 0;
uniform float opacity : hint_range(0.0, 1.0) = 1.0;
uniform float dissolve : hint_range(0.0, 1.0) = 0.0;

varying float v_modulate_alpha;

void vertex() {
	v_modulate_alpha = COLOR.a;
}

void fragment() {
	int cols = max(hframes, 1);
	int rows = max(vframes, 1);
	int total = cols * rows;
	int idx = clamp(frame, 0, total - 1);
	int col = idx % cols;
	int row = idx / cols;

	vec2 cell = vec2(1.0 / float(cols), 1.0 / float(rows));
	vec2 sample_uv = (vec2(float(col), float(row)) + UV) * cell;
	vec4 tex = texture(TEXTURE, sample_uv);

	float alpha = tex.a * opacity * v_modulate_alpha;
	if (dissolve >= 1.0) {
		alpha = 0.0;
	} else if (dissolve > 0.0) {
		float edge1 = max(dissolve + 0.001, min(1.0, dissolve + 0.18));
		alpha *= smoothstep(dissolve, edge1, tex.a);
	}

	COLOR = vec4(tex.rgb, alpha);
}
