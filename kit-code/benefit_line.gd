## Строка пользы окон роста (Р-2): «было → стало» крупно одной строкой, значение «стало» охрой, под ней мелкая подпись.
## Столбцов с шапкой «Сейчас / После» нет: стрелка стоит в строке. Без «стало» показывается одно значение.
extends VBoxContainer

const Frame := preload("res://ui/kit/window_frame.gd")
const InfoMark := preload("res://ui/kit/info_mark.gd")
const ACCENT_INK := Color(0.96, 0.78, 0.36)

var _row := HBoxContainer.new()
var _now := Label.new()
var _arrow := Label.new()
var _after := Label.new()
var _caption := Label.new()
var _caption_row := HBoxContainer.new()
var _mark := InfoMark.new()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 0)
	_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.add_theme_constant_override("separation", roundi(8.0 * Frame.UNIT))
	for label: Label in [_now, _arrow, _after]:
		label.theme_type_variation = &"TitleSmall"
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_arrow.autowrap_mode = TextServer.AUTOWRAP_OFF
	_arrow.text = "→"
	_after.add_theme_color_override("font_color", ACCENT_INK)
	_now.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_after.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for label: Label in [_now, _arrow, _after]:
		_row.add_child(label)
	_caption.theme_type_variation = &"Caption"
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.autowrap_mode = TextServer.AUTOWRAP_OFF
	_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caption_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_caption_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caption_row.add_child(_caption)
	_caption_row.add_child(_mark)
	_mark.hide()
	add_child(_row)
	add_child(_caption_row)


## `hint` — одна подсказка «i» по касанию к термину строки (Р-4).
func set_benefit(now: String, after := "", caption := "", hint := "") -> void:
	_now.text = now
	_after.text = after
	_after.visible = not after.is_empty()
	_arrow.visible = not after.is_empty()
	_caption.text = caption
	_caption.visible = not caption.is_empty()
	_mark.text = hint
	_mark.visible = not hint.is_empty()
	_caption_row.visible = _caption.visible or _mark.visible


func texts() -> Array:
	return [_now.text, _after.text if _after.visible else "", _caption.text]
