shader_type canvas_item;

// saturation 0 — серый портрет (закрытый герой), 0,45 — не хватает золота на найм, 1 — цвет.
uniform float saturation : hint_range(0.0, 1.0) = 0.0;
uniform float brightness : hint_range(0.0, 1.0) = 0.8;

void fragment() {
	vec3 grey = vec3(dot(COLOR.rgb, vec3(0.299, 0.587, 0.114)));
	COLOR.rgb = mix(grey, COLOR.rgb, saturation) * brightness;
}
