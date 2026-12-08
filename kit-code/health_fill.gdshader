shader_type canvas_item;
// Край заливки — живая волна с раскалённой кромкой; за ним тает след потерянного здоровья.

uniform float edge = 0.0;
uniform float trail = 0.0;
uniform vec2 extent = vec2(600.0, 24.0);
uniform vec4 ember : source_color = vec4(1.0, 0.72, 0.36, 1.0);

varying vec2 at;

void vertex() {
	at = VERTEX;
}

void fragment() {
	float y = at.y / extent.y;
	float wave = sin(y * 5.0 + TIME * 4.6) * 0.13 + sin(y * 10.0 - TIME * 7.4) * 0.07;
	// У полной и почти пустой полосы волне некуда идти.
	float room = clamp(min(edge, extent.x - edge) / extent.y, 0.0, 1.0);
	float line = edge + wave * extent.y * room;
	float body = clamp((line - at.x) * 0.5 + 0.5, 0.0, 1.0);
	float glow = (1.0 - smoothstep(0.0, extent.y * 0.55, line - at.x)) * room;
	// Медленный блик течёт к краю.
	float flow = pow(0.5 + 0.5 * sin((at.x - y * extent.y * 0.6) / extent.y * 0.9 - TIME * 1.7), 6.0) * 0.12;
	vec3 lit = COLOR.rgb * (1.0 + flow) + ember.rgb * glow * glow * 0.85;
	// Потерянное тает от края к концу следа.
	float lost = (1.0 - body) * pow(clamp((trail - at.x) / max(trail - line, 1.0), 0.0, 1.0), 1.5);
	COLOR = vec4(mix(ember.rgb * 0.95, lit, body), COLOR.a * max(body, lost * 0.6));
}
