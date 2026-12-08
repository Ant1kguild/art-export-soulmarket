## Строка журнала боя столбцами (QA2 №К2, группа «журнал боя»): раунд | значок | источник | цель | значение.
## Ширину слотов задаёт кит, а не текст: раунд, значок и значение имеют свою ширину, источник и цель делят остаток.
## Длинное имя сначала сжимается с кегля имени до 12 pt, затем обрезается «…»; числа не обрезаются и не сжимаются.
## Значение — две строки: подпись (что изменилось) и числа «до → после» в слоте справа.
extends Control

const Builder := preload("res://ui/theme/soulmarked_theme.gd")
const UNIT := float(Builder.UNITS_PER_PT)
const ROUND_PT := 32.0
const ICON_PT := 24.0
const VALUE_PT := 96.0
const GAP_PT := 6.0
const HEIGHT_PT := 44.0
const LINE_INK := Color(0.93, 0.9, 0.79, 0.22)
const ICONS := {
	"strike": preload("res://assets/ui/icons/equip_weapon_2x.png"),
	"effect": preload("res://assets/ui/icons/squad_ability_2x.png"),
	"gear": preload("res://assets/ui/icons/squad_gear_2x.png"),
	"arrival": preload("res://assets/ui/icons/combat_swords_2x.png"),
	"death": preload("res://assets/ui/icons/boss_skull_whole_2x.png"),
}

var _line := ColorRect.new()
var _content := HBoxContainer.new()
var _round := Label.new()
var _icon := TextureRect.new()
var _source := Label.new()
var _target := Label.new()
var _caption := Label.new()
var _numbers := Label.new()
var _is_header := false
var _value_slot := VBoxContainer.new()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_line.color = LINE_INK
	_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_theme_constant_override("separation", roundi(GAP_PT * UNIT))
	_round.custom_minimum_size.x = ROUND_PT * UNIT
	_round.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_icon.custom_minimum_size = Vector2.ONE * ICON_PT * UNIT
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var value := _value_slot
	value.custom_minimum_size.x = VALUE_PT * UNIT
	value.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	value.add_theme_constant_override("separation", 0)
	value.add_child(_caption)
	value.add_child(_numbers)
	for label: Label in [_round, _source, _target, _caption, _numbers]:
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	for label: Label in [_source, _target]:
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		label.custom_minimum_size.x = 0.0
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		label.clip_text = true
		label.resized.connect(_fit.bind(label))
	_caption.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_caption.clip_text = true
	_caption.theme_type_variation = &"MetaSecondary"
	_round.theme_type_variation = &"MetaSecondary"
	_numbers.theme_type_variation = &"MetaPrimary"
	_numbers.autowrap_mode = TextServer.AUTOWRAP_OFF
	_numbers.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	for part: Control in [_round, _icon, _source, _target, value]:
		_content.add_child(part)
	add_child(_line)
	add_child(_content)
	_content.minimum_size_changed.connect(update_minimum_size)
	resized.connect(_place)
	item_rect_changed.connect(_sync_line)
	visibility_changed.connect(_sync_line)


func _ready() -> void:
	_place()


## cells: round, icon (ключ из ICONS), source, target, caption, numbers. Пустая ячейка остаётся в своём слоте.
func set_cells(cells: Dictionary, header := false) -> void:
	_is_header = header
	_round.text = String(cells.get("round", ""))
	_icon.texture = ICONS.get(String(cells.get("icon", "")))
	_source.text = String(cells.get("source", ""))
	_target.text = String(cells.get("target", ""))
	_caption.text = String(cells.get("caption", ""))
	_numbers.text = String(cells.get("numbers", ""))
	# Имя в слоте значения (способность) обрезается «…»; числа не обрезаются никогда.
	_numbers.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS if cells.get("numbers_is_name", false) \
		else TextServer.OVERRUN_NO_TRIMMING
	_numbers.clip_text = cells.get("numbers_is_name", false)
	_numbers.visible = not header
	for label: Label in [_source, _target]:
		label.theme_type_variation = &"MetaSecondary" if header else &"MetaPrimary"
	_sync_line()
	_sync_value_width()
	for label: Label in [_source, _target]:
		_fit(label)
	update_minimum_size()


## Данные ячеек так, как их видит игрок; тесты читают именно их.
func cells() -> Dictionary:
	return {
		"round": _round.text, "has_icon": _icon.texture != null, "source": _source.text,
		"target": _target.text, "caption": _caption.text, "numbers": _numbers.text,
		"header": _is_header,
	}


func slot_nodes() -> Dictionary:
	return {"round": _round, "icon": _icon, "source": _source, "target": _target,
		"caption": _caption, "numbers": _numbers}


func _get_minimum_size() -> Vector2:
	var height := (HEIGHT_PT if not _is_header else 28.0) * UNIT * Builder.preview_text_scale()
	return Vector2(0.0, maxf(height, _content.get_combined_minimum_size().y))


## Имя занимает кегль темы, при нехватке места — 12 pt, затем «…».
func _fit(label: Label) -> void:
	if label.size.x <= 0.0 or label.text.is_empty():
		return
	var base := get_theme_font_size("font_size", &"MetaPrimary")
	var small := get_theme_font_size("font_size", &"MetaSecondary")
	if _is_header:
		label.remove_theme_font_size_override("font_size")
		return
	var font := label.get_theme_font("font", &"MetaPrimary")
	var width := font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, base).x
	if width <= label.size.x:
		label.remove_theme_font_size_override("font_size")
	else:
		label.add_theme_font_size_override("font_size", small)


func _sync_line() -> void:
	var above: Control = null
	if get_parent() != null:
		for index in range(get_index() - 1, -1, -1):
			var sibling := get_parent().get_child(index) as Control
			if sibling != null and sibling.visible:
				above = sibling
				break
	_line.visible = above != null and above.get_script() == get_script() and not _is_header


## Пустая ячейка источника отдаёт своё место слоту значения: подпись состояния длиннее обычной.
## Ширина столбца считается из ширины строки, поэтому у остальных строк колонки не сдвигаются.
func value_width_pt() -> float:
	return _value_slot.custom_minimum_size.x / UNIT


func _sync_value_width() -> void:
	var widen := 0.0
	if not _is_header and _source.text.is_empty() and size.x > 0.0:
		var fixed := ROUND_PT + ICON_PT + VALUE_PT + 4.0 * GAP_PT
		widen = maxf(0.0, (size.x / UNIT - fixed) / 2.0 + GAP_PT)
	_source.visible = _is_header or not _source.text.is_empty()
	_value_slot.custom_minimum_size.x = (VALUE_PT + widen) * UNIT


func _place() -> void:
	if not is_inside_tree():
		return
	var screen := get_viewport().get_final_transform() * get_global_transform_with_canvas()
	var pixel := 1.01 / maxf(0.01, screen.get_scale().y)
	_line.size = Vector2(size.x, maxf(UNIT, pixel))
	_content.position = Vector2.ZERO
	_content.size = size
	_sync_value_width()
