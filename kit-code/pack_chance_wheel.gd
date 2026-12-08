extends Control
## Диаграмма шансов. Угол остановки выбирает ответ сервера, а не случайность клиента.

const Frame := preload("res://ui/kit/window_frame.gd")
const EDGE := Color("ead39e")
const SEGMENT_COLORS := [Color("80613e"), Color("485967"), Color("856831"), Color("53614b"), Color("71525c")]

var angle := 0.0:
	set(value):
		angle = value
		queue_redraw()
var _weights := PackedFloat64Array()
var _highlight := -1


func _ready() -> void:
	custom_minimum_size = Vector2.ONE * (150 * Frame.UNIT)


func set_segments(rows: Array) -> void:
	angle = 0.0
	_highlight = -1
	_weights.clear()
	var sum := 0.0
	for row: Dictionary in rows:
		var weight := maxf(0.0, float(row.chance_pct))
		_weights.append(weight)
		sum += weight
	if sum > 0.0:
		for i: int in _weights.size():
			_weights[i] = TAU * _weights[i] / sum
	queue_redraw()


func target_angle(index: int) -> float:
	var middle := _weights[index] * 0.5
	for i: int in index:
		middle += _weights[i]
	return TAU * 2.0 + fposmod(-middle, TAU)


func mark_result(index: int) -> void:
	_highlight = index
	queue_redraw()


func _draw() -> void:
	if _weights.is_empty():
		return
	var center := size * 0.5
	var radius := minf(center.x, center.y) - 12 * Frame.UNIT
	if radius <= 0.0:
		return
	var start := angle - PI * 0.5
	for i: int in _weights.size():
		var width := _weights[i]
		if width <= 0.0:
			continue
		var edges := maxi(2, ceili(width / TAU * 120))
		var vertices := PackedVector2Array([center])
		for j: int in edges + 1:
			vertices.append(center + Vector2.from_angle(start + width * j / edges) * radius)
		draw_colored_polygon(vertices, EDGE if i == _highlight else SEGMENT_COLORS[i % SEGMENT_COLORS.size()])
		draw_line(center, vertices[1], EDGE.darkened(0.55), 1.0, true)
		start += width
	draw_arc(center, radius, 0.0, TAU, 96, EDGE, 2.0, true)
	var top := center - Vector2(0, radius)
	draw_colored_polygon(PackedVector2Array([top + Vector2(-9, -10), top + Vector2(9, -10), top + Vector2(0, 9)]), EDGE)
