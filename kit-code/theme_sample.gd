extends Control

const Builder = preload("res://ui/theme/soulmarked_theme.gd")
const KINDS := ["PrimaryButton", "SecondaryButton", "DangerButton"]
const HEADINGS := ["Основная / Primary", "Вторичная / Secondary", "Опасная / Danger"]
const COPY := [["Нанять", "Hire"], ["Подробнее", "Details"], ["Удалить", "Delete"]]
const LANGUAGES := ["RU", "EN"]
const STATES := ["normal", "pressed", "disabled", "focus"]
const STATE_NAMES := ["Обычно", "Нажата", "Недост.", "Фокус"]
const BUTTON_WIDTH_PT := 150
const FRAME_HEIGHTS_PT := [56, 48, 48]
const HEADING_PT := 24
const LANDSCAPE_FIT := 720.0 / 780.0
const COLUMN_PT := 374
const GRID_GAP_PT := 16

@export var text_visible := true

@onready var sheet: Control = $Sheet


func _ready() -> void:
	for kind_index in KINDS.size():
		var kind: String = KINDS[kind_index]
		var block := Control.new()
		block.name = kind
		sheet.add_child(block)
		_add_label(block, "Heading", HEADINGS[kind_index], &"TitleSmall", Vector2.ZERO)
		var height: int = FRAME_HEIGHTS_PT[kind_index]
		for state_index in STATES.size():
			var state: String = STATES[state_index]
			var y := HEADING_PT + (height + 4) * state_index
			_add_label(block, state.capitalize(), STATE_NAMES[state_index], &"Caption", Vector2(0, y + (height - 16) * 0.5))
			for language_index in LANGUAGES.size():
				var language: String = LANGUAGES[language_index]
				var x := 58 + 162 * language_index
				_add_button(block, kind, state, language, COPY[kind_index][language_index], Rect2(x, y, BUTTON_WIDTH_PT, height))
	_add_label(sheet, "PlainLabel", "Попытки появятся завтра", &"ModeAttemptsNote", Vector2.ZERO)
	_add_label(sheet, "Digits1", "1111111|", &"HealthNumber", Vector2.ZERO)
	_add_label(sheet, "Digits8", "8888888|", &"HealthNumber", Vector2.ZERO)
	resized.connect(_layout)
	_layout()


func _add_label(parent: Control, node_name: String, title: String, variation: StringName, pt: Vector2) -> Label:
	var label := Label.new()
	label.name = node_name
	label.text = title
	label.theme_type_variation = variation
	label.position = pt * Builder.UNITS_PER_PT
	parent.add_child(label)
	return label


func _add_button(block: Control, kind: String, state: String, language: String, title: String, bounds_pt: Rect2) -> void:
	var button := Button.new()
	button.name = "%s_%s_%s" % [kind, state, language]
	button.theme_type_variation = kind
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.accessibility_name = title
	button.position = bounds_pt.position * Builder.UNITS_PER_PT
	button.size = bounds_pt.size * Builder.UNITS_PER_PT
	block.add_child(button)

	# На листе состояние зафиксировано ресурсом соответствующего варианта темы.
	var body := theme.get_stylebox("normal" if state == "focus" else state, kind)
	button.add_theme_stylebox_override("normal", body)
	var caption := _add_label(button, "Caption", title, &"", Vector2.ZERO)
	caption.language = language.to_lower()
	caption.add_theme_font_override("font", theme.get_font("font", kind))
	caption.add_theme_font_size_override("font_size", theme.get_font_size("font_size", kind))
	var color := theme.get_color(Builder.button_text_key(state), kind)
	caption.add_theme_color_override("font_color", color)
	if not text_visible:
		caption.self_modulate.a = 0.0
	caption.size = caption.get_minimum_size()
	var shift := (body.get_margin(SIDE_TOP) - body.get_margin(SIDE_BOTTOM)) * 0.5
	caption.position = ((button.size - caption.size) * 0.5 + Vector2(0, shift)).snapped(Vector2(2, 2))
	if state == "focus":
		var edge := Panel.new()
		edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		edge.add_theme_stylebox_override("panel", theme.get_stylebox("focus", kind))
		edge.size = button.size
		button.add_child(edge)


func _layout() -> void:
	var fit := LANDSCAPE_FIT if size.x > size.y else 1.0
	var available := size / fit
	var wide := available.x >= 1170
	sheet.scale = Vector2.ONE * fit / Builder.UNITS_PER_PT
	sheet.size = available * Builder.UNITS_PER_PT
	var content_width := COLUMN_PT * 3 + GRID_GAP_PT * 2 if wide else COLUMN_PT
	var left := floorf((available.x - content_width) * 0.5)
	var height := HEADING_PT + (FRAME_HEIGHTS_PT[0] + 4) * STATES.size() + 62
	var top := floori((available.y - height) * 0.5) if wide else 8
	var bottom := top
	for index in KINDS.size():
		var x := left + (COLUMN_PT + GRID_GAP_PT) * index if wide else left
		var y := top if wide else bottom
		(sheet.get_node(KINDS[index]) as Control).position = Vector2(x, y) * Builder.UNITS_PER_PT
		bottom = maxi(bottom, y + HEADING_PT + (FRAME_HEIGHTS_PT[index] + 4) * STATES.size() + 8)
	var footer := bottom + 2
	$Sheet/PlainLabel.position = Vector2(left, footer) * Builder.UNITS_PER_PT
	$Sheet/Digits1.position = Vector2(left, footer + 18) * Builder.UNITS_PER_PT
	$Sheet/Digits8.position = Vector2(left, footer + 36) * Builder.UNITS_PER_PT
