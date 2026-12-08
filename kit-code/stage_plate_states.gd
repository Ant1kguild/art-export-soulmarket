extends Control

const Plate := preload("res://ui/kit/stage_plate.gd")
const PLATE := preload("res://ui/kit/stage_plate.tscn")
const TOKENS := &"KitTokens"
const LANDSCAPE_FIT := 720.0 / 780.0
const VIEWS := {
	"normal_forward": "Вперёд / Forward",
	"selected_stand": "Стоять / Stay",
	"hover": "Наведение / Hover",
	"pressed": "Нажатие / Pressed",
	"focus": "Фокус / Focus",
	"normal_path": "Дорожка / Track",
	"normal_boss": "Босс / Boss",
	"normal_past_wall": "Стена / Wall",
	"normal_limit": "Предел / Limit",
	"normal_mark_far": "После провала / After a fail",
	"normal_below_frontier": "Стоим ниже фронтира / Standing below",
}

@export_enum("none", "text", "parts") var hide_mode := "none"

@onready var _flow: HFlowContainer = $Sheet


func _ready() -> void:
	for property in ["h_separation", "v_separation"]:
		_flow.add_theme_constant_override(property, get_theme_constant("small_gap", TOKENS))
	for view: String in VIEWS:
		_add_cell(view, "ru")
	_add_cell("normal_below_frontier", "en")
	resized.connect(_layout)
	_flow.minimum_size_changed.connect(_layout)
	_layout()


func _add_cell(view: String, language: String) -> void:
	var cell := VBoxContainer.new()
	cell.name = view + "_" + language
	cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cell.add_theme_constant_override("separation", 0)
	_flow.add_child(cell)
	var title := Label.new()
	title.text = VIEWS[view]
	title.theme_type_variation = &"Caption"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cell.add_child(title)
	var plate := PLATE.instantiate() as Plate
	plate.name = "Plate_" + view + "_" + language
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.focus_mode = Control.FOCUS_NONE
	plate.set_language(language)
	match view:
		"normal_forward", "selected_stand", "hover", "pressed", "focus":
			plate.set_track(-1, false)
			plate.set_state({"normal_forward": "normal", "selected_stand": "selected"}.get(view, view))
		"normal_boss":
			plate.set_stage(70)
			plate.set_boss(true)
		"normal_path":
			plate.set_stage(67)
			plate.set_enemies(10, 4, 0, 70, &"stage")
		"normal_limit":
			plate.set_stage(99)
			plate.set_enemies(10, 6, 0, 100, &"limit")
		"normal_past_wall":
			plate.set_stage(124)
			plate.set_enemies(10, 6, 0, 125, &"wall")
		"normal_mark_far":
			plate.set_stage(69)
			plate.set_state(&"selected")
			plate.set_enemies(10, 3, 0, 70, &"stage")
		"normal_below_frontier":
			plate.set_stage(63)
			plate.set_state(&"selected")
			plate.set_enemies(10, 2, 7, 65, &"passed")
	cell.add_child(plate)
	if hide_mode != "none":
		for label: Label in plate.find_children("*", "Label", true, false):
			label.self_modulate.a = 0.0
	if hide_mode == "parts":
		for icon: TextureRect in plate.find_children("*", "TextureRect", true, false):
			icon.self_modulate.a = 0.0


func _layout() -> void:
	var fit := LANDSCAPE_FIT if size.x > size.y else 0.5
	_flow.scale = Vector2.ONE * fit
	var padding := get_theme_constant("padding_x", TOKENS) * fit
	var width := size.x - 2.0 * padding
	_flow.size = Vector2(width / fit, _flow.get_combined_minimum_size().y)
	_flow.position = ((size - _flow.size * fit) * 0.5).floor()
