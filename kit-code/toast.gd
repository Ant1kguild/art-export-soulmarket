extends PanelContainer

const Locale = preload("res://core/locale.gd")
const DeviceSettings = preload("res://core/device_settings.gd")

## Необязательное действие S в тосте (К4): «Вернуть» 96×36 справа, касание текста — переход (`text_pressed`).
const ACTION_SCENE := preload("res://ui/kit/button_secondary.tscn")
const ACTION_WIDTH_PT := 96
const ACTION_HEIGHT_PT := 36
signal action_pressed
signal text_pressed

const THEME_TYPE := &"Toast"
const STATES := [&"normal", &"empty"]
const TYPES: Array[StringName] = [&"reward", &"success", &"warning", &"error", &"info"]
# Высота корпуса, поля (лево, верх, право, низ), высота значка и просвет в px ряда 8.
# Область атласа исключает прозрачные поля исходной иконки.
const METRICS := {
	&"reward": {
		"variation": &"ToastReward", "height": 67, "insets": Vector4(27, 6, 33, 12),
		"icon_height": 49, "gap": 16, "region": Rect2(14, 4, 100, 120),
	},
	&"success": {
		"variation": &"ToastSuccess", "height": 67, "insets": Vector4(30, 12, 29, 19),
		"icon_height": 36, "gap": 16, "region": Rect2(0, 4, 48, 40),
	},
	&"warning": {
		"variation": &"ToastWarning", "height": 64, "insets": Vector4(31, 9, 76, 16),
		"icon_height": 39, "gap": 22, "region": Rect2(2, 8, 124, 111),
	},
	&"error": {
		"variation": &"ToastError", "height": 64, "insets": Vector4(32, 11, 43, 15),
		"icon_height": 37, "gap": 23, "region": Rect2(0, 0, 48, 48),
	},
	&"info": {
		"variation": &"ToastInfo", "height": 64, "insets": Vector4(31, 7, 24, 17),
		"icon_height": 40, "gap": 16, "region": Rect2(0, 0, 47, 48),
	},
}

@export var compact := false:
	set(value):
		compact = value
		if is_node_ready():
			_apply_metrics()

## Постоянный слот, pt (решение владельца 30.11.2026: сообщения состояний — слот 300 pt на всех экранах).
## 0 — ширина по тексту, как прежде. Иначе ширина плашки постоянна, текст уменьшается до 75 %, затем «…».
@export var slot_width_pt := 0.0:
	set(value):
		slot_width_pt = value
		if is_node_ready():
			_fit_text()

## Слот в одну строку: если текст не влез и после сжатия до 75 %, он переносится на две строки без обрезки.
@export var slot_wrap_when_tight := false

## В слоте текст переносится по словам внутри постоянной ширины (сообщение в две строки, например
## причина провала босса); иначе слот — одна строка с уменьшением до 75 % и «…».
@export var slot_wrap := false:
	set(value):
		slot_wrap = value
		if is_node_ready():
			_fit_text()

@onready var _message: Label = $Content/Message
@onready var _icon: TextureRect = $Content/Icon
@onready var _wrap_mode: TextServer.AutowrapMode = $Content/Message.autowrap_mode

var _state: StringName = &"normal"
var _type: StringName = &"info"
var _message_key := ""

@export var state: StringName:
	get:
		return _state
	set(value):
		set_state(value)

@export var message_type: StringName:
	get:
		return _type
	set(value):
		set_type(value)


func _enter_tree() -> void:
	DeviceSettings.shared().changed.connect(_on_device_settings_changed)
	Locale.bind_language(self, _on_language_changed, false)
	if is_node_ready():
		_on_language_changed(Locale.get_language())


func _exit_tree() -> void:
	DeviceSettings.shared().changed.disconnect(_on_device_settings_changed)
	Locale.unbind_language(self, _on_language_changed)


func _on_device_settings_changed(_settings: Dictionary) -> void:
	if is_node_ready():
		_fit_text()


func _on_language_changed(code: String) -> void:
	if not is_node_ready():
		return
	_message.language = code
	if not _message_key.is_empty():
		_message.text = Locale.tr_for(code, _message_key)
		_fit_text()


func _ready() -> void:
	if Locale.has_key(_message.text):
		_message_key = _message.text
		_message.language = Locale.get_language()
		_message.text = Locale.tr_key(_message_key)
	_apply_metrics()
	set_state(_state)
	if get_parent() is Control:
		get_parent().resized.connect(_fit_text)
	get_viewport().size_changed.connect(_fit_text)
	_fit_text.call_deferred()


var _action: Button
var _text_is_link := false


## Кнопка действия справа. Пустая подпись убирает кнопку. `text_link` — касание текста шлёт `text_pressed`.
func set_action(label: String, text_link := false) -> void:
	_text_is_link = text_link
	if label.is_empty():
		if _action != null:
			_action.queue_free()
			_action = null
		_fit_text()
		return
	if _action == null:
		_action = ACTION_SCENE.instantiate() as Button
		_action.frame_height_pt = ACTION_HEIGHT_PT
		_action.pressed.connect(action_pressed.emit)
		$Content.add_child(_action)
		_action.set_frame_width_pt(ACTION_WIDTH_PT)
		mouse_filter = Control.MOUSE_FILTER_PASS
	_action.action_label = label
	_fit_text()


func get_action_button() -> Button:
	return _action


func set_action_state(value: StringName) -> void:
	if _action != null:
		_action.set_state(value)


func _gui_input(event: InputEvent) -> void:
	if _text_is_link and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _action == null or not _action.get_global_rect().has_point(event.global_position):
			text_pressed.emit()


func _action_room() -> float:
	if _action == null:
		return 0.0
	return _action.custom_minimum_size.x + $Content.get_theme_constant("separation")


func set_message(text: String) -> void:
	var label: Label = $Content/Message
	if Locale.has_key(text):
		_message_key = text
		label.language = Locale.get_language()
		label.text = Locale.tr_key(_message_key)
	else:
		_message_key = ""
		label.text = text
	if is_node_ready():
		_fit_text()


func set_type(value: StringName) -> void:
	if value not in TYPES:
		push_error(Locale.tr_key("kit.toast.unknown_type", {"type": value, "previous": _type}))
		return
	_type = value
	theme_type_variation = METRICS[value].variation
	if is_node_ready():
		_apply_metrics()


func set_message_type(value: StringName) -> void:
	set_type(value)


func get_type() -> StringName:
	return _type


func get_message_type() -> StringName:
	return _type


func set_state(value: StringName) -> void:
	if value not in STATES:
		push_error(Locale.tr_key("kit.toast.unknown_state", {"state": value, "previous": _state}))
		return
	_state = value
	set_meta("kit_state", String(value))
	visible = value == &"normal"


func _apply_metrics() -> void:
	var metrics: Dictionary = METRICS[_type]
	theme_type_variation = metrics.variation
	var height := (32.0 if compact else 40.0) * get_theme_constant("units_per_pt", &"KitTokens")
	var factor := height / float(metrics.height)
	var insets: Vector4 = metrics.insets * factor
	var panel := theme.get_stylebox("panel", theme_type_variation).duplicate() as StyleBoxTexture
	panel.content_margin_left = insets.x
	# Метрики строки Noto выше видимых глифов. Смещение центра сохраняет
	# верхнее и нижнее поля рисунка при фиксированной высоте плашки.
	panel.content_margin_top = 0
	panel.content_margin_right = insets.z
	panel.content_margin_bottom = insets.w - insets.y
	add_theme_stylebox_override("panel", panel)
	custom_minimum_size.y = height
	$Content.add_theme_constant_override("separation", roundi(float(metrics.gap) * factor))
	var glyph := AtlasTexture.new()
	glyph.atlas = get_theme_icon("icon")
	glyph.region = metrics.region
	_icon.texture = glyph
	_icon.custom_minimum_size = glyph.region.size * (float(metrics.icon_height) * factor / glyph.region.size.y)
	if _type in [&"reward", &"success"]:
		_message.theme_type_variation = &"ToastRewardMessageShort" if compact else &"ToastRewardMessage"
	else:
		_message.theme_type_variation = &"ToastMessageShort" if compact else &"ToastMessage"
	_fit_text()


func _fit_text() -> void:
	if slot_width_pt > 0.0:
		_fit_slot()
		return
	_message.remove_theme_font_size_override("font_size")
	_message.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	_message.clip_text = false
	_message.autowrap_mode = _wrap_mode
	custom_minimum_size.x = 0
	var font := _message.get_theme_font("font")
	var font_size := _message.get_theme_font_size("font_size")
	var width := ceilf(font.get_multiline_string_size(_message.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
	var limit := get_viewport_rect().size.x / get_global_transform_with_canvas().get_scale().x
	var slot := get_parent_control()
	# Ячейка, ширину которой задают дети, должна вырасти при смене языка.
	# Закреплённый слот и экран ограничивают ширину переносимого текста.
	if slot and slot.size.x > 0 and (not slot.get_parent() is Container or slot.size_flags_horizontal & SIZE_EXPAND):
		limit = minf(limit, slot.size.x)
	limit -= get_theme_stylebox("panel").get_minimum_size().x
	limit -= _icon.custom_minimum_size.x + $Content.get_theme_constant("separation") + _action_room()
	_message.custom_minimum_size.x = minf(width, maxf(1, floorf(limit)))


func _fit_slot() -> void:
	var unit := get_theme_constant("units_per_pt", &"KitTokens")
	var slot := slot_width_pt * unit
	custom_minimum_size.x = slot
	size.x = maxf(size.x, slot)
	var room := slot - get_theme_stylebox("panel").get_minimum_size().x
	room -= _icon.custom_minimum_size.x + $Content.get_theme_constant("separation") + _action_room()
	room = maxf(1.0, floorf(room))
	_message.remove_theme_font_size_override("font_size")
	if slot_wrap:
		# Ширина подписи задана слотом, поэтому перенос не схлопывает её высоту.
		_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_message.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		_message.clip_text = false
		_message.custom_minimum_size.x = room
		return
	var font := _message.get_theme_font("font")
	var base := _message.get_theme_font_size("font_size")
	var fitted := base
	while fitted > ceili(base * 0.75) and font.get_string_size(_message.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fitted).x > room:
		fitted -= 1
	if fitted != base:
		_message.add_theme_font_size_override("font_size", fitted)
	if slot_wrap_when_tight and font.get_string_size(_message.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fitted).x > room:
		_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_message.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		_message.clip_text = false
		_message.custom_minimum_size.x = room
		return
	# Слот — одна строка: перенос из toast.tscn схлопывал высоту подписи до 1 px, и текст пропадал.
	_message.autowrap_mode = TextServer.AUTOWRAP_OFF
	_message.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_message.clip_text = true
	_message.custom_minimum_size.x = room


func get_state() -> StringName:
	return _state


func get_states() -> PackedStringArray:
	return PackedStringArray(STATES)
