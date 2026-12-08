extends Control

const Builder = preload("res://ui/theme/soulmarked_theme.gd")
const StepButton = preload("res://ui/kit/step_button.gd")
const BUTTON = preload("res://ui/kit/step_button.tscn")
const STATES := [&"normal", &"pressed", &"focus"]
const HEADINGS := {
	"ru": ["Обычно", "Нажата", "Фокус"],
	"en": ["Normal", "Pressed", "Focus"],
}
const PORTRAIT_WIDTH_PT := 320

@export_enum("ru", "en") var language: String = "ru"
@export var labels_visible := true

@onready var _sheet: VBoxContainer = $Sheet


func _ready() -> void:
	var gap := get_theme_constant("padding_x", Builder.TOKEN_TYPE)
	_sheet.add_theme_constant_override("separation", gap)
	for state: StringName in STATES:
		var block := VBoxContainer.new()
		block.name = state
		block.add_theme_constant_override("separation", get_theme_constant("small_gap", Builder.TOKEN_TYPE))
		_sheet.add_child(block)
		var heading := Label.new()
		heading.name = "Heading"
		heading.theme_type_variation = &"TitleSmall"
		heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		block.add_child(heading)
		var steps := HFlowContainer.new()
		steps.name = "Steps"
		steps.alignment = FlowContainer.ALIGNMENT_CENTER
		steps.add_theme_constant_override("h_separation", gap)
		steps.add_theme_constant_override("v_separation", get_theme_constant("control_gap", Builder.TOKEN_TYPE))
		block.add_child(steps)
		for index in StepButton.LABEL_KEYS.size():
			var button := BUTTON.instantiate() as StepButton
			button.name = "Step%d" % index
			button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			button.focus_mode = Control.FOCUS_NONE
			button.set_step(index)
			button.set_state(state)
			steps.add_child(button)
	set_language(language)
	set_labels_visible(labels_visible)
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	resized.connect(_layout)
	_layout()


func set_language(code: String) -> void:
	language = "en" if code.to_lower() == "en" else "ru"
	if not is_node_ready():
		return
	for index in STATES.size():
		var block := _sheet.get_node(NodePath(STATES[index]))
		var heading := block.get_node("Heading") as Label
		heading.text = HEADINGS[language][index]
		for button: StepButton in block.get_node("Steps").get_children():
			button.set_language(language)


func set_labels_visible(flag: bool) -> void:
	labels_visible = flag
	if not is_node_ready():
		return
	for block in _sheet.get_children():
		var heading := block.get_node("Heading") as Label
		heading.self_modulate.a = 1.0 if flag else 0.0
		for button: StepButton in block.get_node("Steps").get_children():
			button.set_labels_visible(flag)


# Размер кадра может быть в пикселях 1×, тогда как ресурсы темы заданы в 2×.
func set_pixels_per_point(value: float) -> void:
	var units := get_theme_constant("units_per_pt", Builder.TOKEN_TYPE)
	_sheet.scale = Vector2.ONE * (value / units)
	_layout()


func _layout() -> void:
	var available := size / _sheet.scale
	var units := get_theme_constant("units_per_pt", Builder.TOKEN_TYPE)
	var margin := get_theme_constant("padding_x", Builder.TOKEN_TYPE)
	var width := available.x - 2 * margin
	if available.x < available.y:
		width = minf(width, PORTRAIT_WIDTH_PT * units)
	_sheet.size = Vector2(width, available.y - 2 * margin)
	_sheet.position = Vector2(floorf((size.x - width * _sheet.scale.x) * 0.5), margin * _sheet.scale.y)
