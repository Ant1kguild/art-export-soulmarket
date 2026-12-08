## Строка состояния героя под именем в карточке (Св-78, QA2 №38): значок состояния в слоте 24 pt слева
## и подпись в слоте постоянной ширины. Лунки нет. Слот подписи рассчитан на «Ур. 15000 / 15000» (в замере буквы префикса заменены латинскими: словарь строк):
## ширина не меняется от уровня и состояния; при тексте 130 % подпись сжимается до 75 %, затем переносится.
## Состояния (`state`): `owned` — нанят (значок «в строю», «ранен» или «занят» задаёт сцена), `waiting` — ждёт найма,
## `shards` — собирается из осколков, `locked` — не получен.
extends HBoxContainer

const Builder := preload("res://ui/theme/soulmarked_theme.gd")
const UNIT := float(Builder.UNITS_PER_PT)
const ICON_SLOT_PT := 24.0
const ICON_PT := 20.0
const GAP_PT := 6.0
## Самая длинная подпись уровня: слот держит её без сжатия.
const REFERENCE_TEXT := "Wi. 15000 / 15000"
const MIN_SLOT_PT := 134.0
const MIN_SCALE := 0.75
const STATES := [&"owned", &"waiting", &"locked", &"shards"]

var state: StringName = &"owned"
var _icon_slot := Control.new()
var _icon := TextureRect.new()
var _label := Label.new()
var _full_size := 0
var _slot_pt := MIN_SLOT_PT


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	add_theme_constant_override("separation", roundi(GAP_PT * UNIT))
	_icon_slot.custom_minimum_size = Vector2.ONE * ICON_SLOT_PT * UNIT
	_icon_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon_slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var inset := (ICON_SLOT_PT - ICON_PT) * 0.5 * UNIT
	_icon.offset_left = inset
	_icon.offset_top = inset
	_icon.offset_right = -inset
	_icon.offset_bottom = -inset
	_icon_slot.add_child(_icon)
	_label.theme_type_variation = &"MetaPrimary"
	_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_label.max_lines_visible = 2
	add_child(_icon_slot)
	add_child(_label)


func _ready() -> void:
	_fit_slot()


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED and is_node_ready():
		_fit_slot()


## Ширина слота подписи в pt: по самой длинной подписи уровня в шрифте роли, не уже MIN_SLOT_PT.
func slot_width_pt() -> float:
	return _slot_pt


func _fit_slot() -> void:
	_label.remove_theme_font_size_override("font_size")
	var font := _label.get_theme_font("font")
	_full_size = _label.get_theme_font_size("font_size")
	if font != null and _full_size > 0:
		var measured := font.get_string_size(REFERENCE_TEXT, HORIZONTAL_ALIGNMENT_LEFT, -1, _full_size).x / UNIT
		_slot_pt = maxf(MIN_SLOT_PT, ceilf(measured) + 2.0)
	_label.custom_minimum_size.x = _slot_pt * UNIT
	_shrink_to_one_line()


## Подпись, которая не помещается в слот в одну строку, сжимается до 75 % кегля, потом переносится.
func _shrink_to_one_line() -> void:
	_label.remove_theme_font_size_override("font_size")
	var font := _label.get_theme_font("font")
	if font == null or _full_size <= 0 or _label.text.is_empty():
		return
	var room := _slot_pt * UNIT
	var size := _full_size
	var floor_size := maxi(1, floori(_full_size * MIN_SCALE))
	while size > floor_size and font.get_string_size(_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > room:
		size -= 1
	if size != _full_size:
		_label.add_theme_font_size_override("font_size", size)


## `icon` — значок состояния; без него слот остаётся зарезервированным и пустым.
func set_chip(value: StringName, text: String, language: String, icon: Texture2D = null, dim_icon := false) -> void:
	state = value if value in STATES else &"owned"
	_label.language = language
	_label.text = text
	_icon.texture = icon
	_icon.visible = icon != null
	_icon.modulate = Color(0.62, 0.62, 0.62) if dim_icon else Color.WHITE
	accessibility_name = text
	_shrink_to_one_line()


func get_text() -> String:
	return _label.text


func get_icon_slot_rect() -> Rect2:
	return _icon_slot.get_global_rect()


func get_label_rect() -> Rect2:
	return _label.get_global_rect()
