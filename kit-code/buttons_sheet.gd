extends Control

const KitButton := preload("res://ui/kit/kit_button.gd")
const StepButton := preload("res://ui/kit/step_button.gd")
const STEP := preload("res://ui/kit/step_button.tscn")
const TOKENS := &"KitTokens"
const LANDSCAPE_FIT := 720.0 / 780.0
const BUTTONS := [
	[preload("res://ui/kit/button_primary.tscn"), "primary", ["Основная", "Primary"],
		["Нанять", "Hire"], ["normal", "pressed", "disabled", "focus", "locked", "loading", "hover"], 56],
	[preload("res://ui/kit/button_secondary.tscn"), "secondary", ["Вторичная", "Secondary"],
		["Подробнее", "Details"], ["normal", "pressed", "disabled", "focus", "hover"], 48],
	[preload("res://ui/kit/button_danger.tscn"), "danger", ["Опасная", "Danger"],
		["Удалить", "Delete"], ["normal", "pressed", "disabled", "focus", "hover"], 48],
	[preload("res://ui/kit/button_primary.tscn"), "price", ["Цена · 44 pt", "Price · 44 pt"],
		["Нанять", "Hire"], ["normal", "disabled"], 44],
]
const STATE_CAPTIONS := {
	"normal": ["Обычная", "Normal"], "pressed": ["Нажата", "Pressed"],
	"disabled": ["Недоступна", "Disabled"], "focus": ["Фокус", "Focus"],
	"locked": ["Закрыта", "Locked"], "loading": ["Загрузка", "Loading"],
	"hover": ["Наведение", "Hover"],
}

@export_enum("ru", "en") var portrait_language := "ru"
@export var portrait_steps := false

var _columns: Array[VBoxContainer] = []
@onready var _sheet: Control = $Sheet
@onready var _units := get_theme_constant("units_per_pt", TOKENS)
@onready var _gap := get_theme_constant("control_gap", TOKENS)
@onready var _small_gap := get_theme_constant("small_gap", TOKENS)


func _ready() -> void:
	for language: String in ["ru", "en"]:
		_add_language(language)
	resized.connect(_layout)
	_layout()


func _add_language(language: String) -> void:
	var index := int(language == "en")
	var column := VBoxContainer.new()
	column.name = language
	column.add_theme_constant_override("separation", _small_gap / 2)
	_sheet.add_child(column)
	_columns.append(column)
	for spec: Array in BUTTONS:
		var flow := _add_section(column, spec[1], spec[2][index])
		for state: String in spec[4]:
			var button: KitButton = spec[0].instantiate()
			button.frame_height_pt = spec[5]
			button.set_label(spec[3][index])
			button.unlock_condition = ["Ур. 50", "Lv. 50"][index]
			if spec[1] in ["primary", "price"]:
				button.set_price(["1,25K", "1.25K"][index])
			button.set_state(state)
			_add_sample(flow, state, button, STATE_CAPTIONS[state][index])
	var steps := _add_section(column, "steps", ["Шаг покупки", "Purchase step"][index])
	for step in StepButton.LABEL_KEYS.size():
		_add_step(steps, language, step, &"normal", "")
	for state: StringName in [&"pressed", &"focus", &"hover"]:
		_add_step(steps, language, 0, state, STATE_CAPTIONS[state][index])


func _add_section(column: VBoxContainer, section_name: String, heading: String) -> HFlowContainer:
	var section := VBoxContainer.new()
	section.name = section_name
	section.add_theme_constant_override("separation", _small_gap)
	column.add_child(section)
	var title := Label.new()
	title.theme_type_variation = &"TitleSmall"
	title.text = heading
	section.add_child(title)
	var flow := HFlowContainer.new()
	flow.name = "Samples"
	flow.add_theme_constant_override("h_separation", _gap)
	flow.add_theme_constant_override("v_separation", _small_gap / 2)
	section.add_child(flow)
	return flow


func _add_step(flow: HFlowContainer, language: String, index: int, state: StringName, caption: String) -> void:
	var step := STEP.instantiate() as StepButton
	step.set_language(language)
	step.set_step(index)
	step.set_state(state)
	_add_sample(flow, "step_%d_%s" % [index, state], step, caption)


func _add_sample(flow: HFlowContainer, sample_name: String, button: BaseButton, caption: String) -> void:
	var cell := VBoxContainer.new()
	cell.name = sample_name
	cell.add_theme_constant_override("separation", _small_gap / 2)
	flow.add_child(cell)
	button.name = "Button"
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cell.add_child(button)
	if not caption.is_empty():
		var label := Label.new()
		label.theme_type_variation = &"Caption"
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.text = caption
		cell.add_child(label)


func _layout() -> void:
	var landscape := size.x > size.y
	var fit := LANDSCAPE_FIT if landscape else 1.0
	var scale_factor := fit / _units
	_sheet.scale = Vector2.ONE * scale_factor
	_sheet.position = Vector2.ONE * _small_gap * scale_factor
	var column_gap := _gap if landscape else 0
	var width := floorf((size.x / scale_factor - 2 * _small_gap - column_gap) / (2 if landscape else 1))
	for index in _columns.size():
		var column := _columns[index]
		column.visible = landscape or column.name == portrait_language
		column.position.x = index * (width + column_gap) if landscape else 0.0
		column.size.x = width
		for section: VBoxContainer in column.get_children():
			section.visible = landscape or portrait_steps == (section.name in [&"price", &"steps"])
