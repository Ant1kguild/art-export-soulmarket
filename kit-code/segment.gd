## Сегмент выбора «×1 | ×10 | Макс N» (Р-3, GDD 12 `w.seals`): слоты одной ширины в одну строку, активный — охра,
## остальные — сланец. Недоступный слот серый, но не исчезает и показывает реальное число в скобках.
## Ширину задаёт хозяин (`fit`), а не подписи: смена выбора и текста сегмент не двигает.
## Это не полоса шага уровней «Отряда» (`step_button`): другой компонент и другой вид.
## Использование: `segment.set_options([{"label": "×1"}, {"label": "×10", "enabled": false, "count": 3}], 0)`.
extends HBoxContainer

signal selected(index: int)

const PrimaryScene := preload("res://ui/kit/button_primary.tscn")
const SecondaryScene := preload("res://ui/kit/button_secondary.tscn")
const Frame := preload("res://ui/kit/window_frame.gd")
const HEIGHT_PT := 44

var _options: Array = []
var _selected := 0
var _width_pt := 0


func _init() -> void:
	add_theme_constant_override("separation", roundi(Frame.BUTTON_GAP_PT * Frame.UNIT))
	alignment = BoxContainer.ALIGNMENT_CENTER


## Один вариант: `label`, `enabled` (по умолчанию да), `count` — реальное число для недоступного слота.
func set_options(options: Array, selected_index := 0) -> void:
	_options = options
	_selected = clampi(selected_index, 0, maxi(0, options.size() - 1))
	_rebuild()


func get_selected() -> int:
	return _selected


func option_count() -> int:
	return _options.size()


func button_at(index: int) -> Button:
	return get_child(index) as Button if index >= 0 and index < get_child_count() else null


## Полная ширина сегмента, pt; слоты делят её поровну.
func fit(width_pt: int) -> void:
	_width_pt = width_pt
	_apply_width()


func _rebuild() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	for index in _options.size():
		var option: Dictionary = _options[index]
		var enabled: bool = option.get("enabled", true)
		var button: Button = (PrimaryScene if index == _selected and enabled else SecondaryScene).instantiate()
		button.frame_height_pt = HEIGHT_PT
		button.compact_label = true
		button.slot_inset_pt = 3.0
		button.action_label = ""
		button.set_price("")
		var caption := str(option.label)
		if not enabled and option.has("count"):
			caption = "%s (%s)" % [caption, option.count]
		add_child(button)
		button.set_label(caption)
		button.disabled_reason = ""
		button.set_state(&"normal" if enabled else &"disabled")
		button.accessibility_name = caption
		if enabled:
			button.pressed.connect(_pick.bind(index))
	_apply_width()


func _apply_width() -> void:
	if _width_pt <= 0 or _options.is_empty():
		return
	var slot := maxi(1, floori((_width_pt - Frame.BUTTON_GAP_PT * (_options.size() - 1)) / float(_options.size())))
	for child in get_children():
		(child as Button).set_frame_width_pt(slot)


func _pick(index: int) -> void:
	if index == _selected:
		return
	_selected = index
	selected.emit(index)
