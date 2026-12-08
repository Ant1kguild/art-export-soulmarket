## Шкала гарантии (Р-6): по делению на каждое вскрытие до гарантированного. Пройденные — светлые,
## ближайшее — золотое, остальные — тёмные (форма и яркость, не только цвет). Число делений не меняет ширину.
extends Control

const Frame := preload("res://ui/kit/window_frame.gd")
const UNIT := Frame.UNIT
const DONE := preload("res://assets/ui/icons/stage_notch_done_2x.png")
const CURRENT := preload("res://assets/ui/icons/stage_notch_current_2x.png")
const NEXT := preload("res://assets/ui/icons/stage_notch_next_2x.png")
## Деление 1 : 2 по рисунку; ширина не больше 10 pt.
const MAX_CELL_PT := 10.0
const GAP_PT := 1.0

var _every := 0
var _done := 0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(_rebuild)
	_rebuild()


## every — сколько вскрытий до гарантии, done — пройдено (0…every − 1).
func set_progress(every: int, done: int) -> void:
	_every = maxi(0, every)
	_done = clampi(done, 0, maxi(0, _every - 1))
	if is_node_ready():
		_rebuild()


func cell_height_pt() -> float:
	return MAX_CELL_PT * 2.0


func _get_minimum_size() -> Vector2:
	return Vector2(0.0, _cell_width_pt() * 2.0 * UNIT)


func _cell_width_pt() -> float:
	if _every <= 0 or size.x <= 0.0:
		return MAX_CELL_PT
	return clampf((size.x / UNIT - GAP_PT * float(_every - 1)) / float(_every), 3.0, MAX_CELL_PT)


func _rebuild() -> void:
	for child: Node in get_children():
		remove_child(child)
		child.queue_free()
	if _every <= 0:
		return
	var cell := _cell_width_pt() * UNIT
	var gap := GAP_PT * UNIT
	var total := cell * _every + gap * (_every - 1)
	var left := maxf(0.0, (size.x - total) * 0.5)
	for index: int in _every:
		var notch := TextureRect.new()
		notch.texture = DONE if index < _done else (CURRENT if index == _done else NEXT)
		notch.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		notch.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		notch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		notch.position = Vector2(left + (cell + gap) * index, 0.0)
		notch.size = Vector2(cell, cell * 2.0)
		add_child(notch)
	update_minimum_size()
