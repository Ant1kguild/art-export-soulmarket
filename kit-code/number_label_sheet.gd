extends HFlowContainer

const NUMBER_SCENE = preload("res://ui/kit/number_label.tscn")
const NumberLabel = preload("res://ui/kit/number_label.gd")
const SAMPLES := {
	&"normal_hit": [&"hit", "1.25K"],
	&"normal_critical": [&"crit", "5.10K"],
	&"normal_gold": [&"gold", "+340"],
	&"normal_souls": [&"souls", "+28"],
}

@export_enum("ru", "en") var language: String = "ru"
@export var blank := false

var _selected := &""


func _ready() -> void:
	for state: StringName in SAMPLES:
		var number := NUMBER_SCENE.instantiate() as NumberLabel
		number.name = state
		number.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		number.set_kind(SAMPLES[state][0])
		number.set_value(SAMPLES[state][1])
		add_child(number)
	set_language(language)
	show_only(_selected)


func set_language(code: String) -> void:
	language = code
	for number: NumberLabel in get_children():
		var value := number.get_node("Row/Value") as Label
		value.language = code
		value.self_modulate.a = 0.0 if blank else 1.0


func show_only(state: StringName) -> void:
	_selected = state
	for number: NumberLabel in get_children():
		number.set_state(&"normal" if state.is_empty() or number.name == state else &"empty")
