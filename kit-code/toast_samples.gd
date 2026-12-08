extends VBoxContainer

const TOAST_SCENE = preload("res://ui/kit/toast.tscn")
const Toast = preload("res://ui/kit/toast.gd")
const LONG_TEXT := "И у реки, и у леса, и у тихих вод, тихо и светло: свет тут, души тут, а путь уже открыт, и все, кто шёл к реке, уже у цели и рады свету, теплу и тихой воде у берега. И у реки тихо."
const TYPE_SAMPLES := {
	&"normal_reward": [&"reward", "Осколки Бездны: 25", "Abyss Shards: 25"],
	&"normal_success": [&"success", "Задание выполнено", "Quest complete"],
	&"normal_warning": [&"warning", "Мало здоровья", "Low health"],
	&"normal_error": [&"error", "Нет соединения", "No connection"],
	&"normal_information": [&"info", "Новая глава открыта", "New chapter unlocked"],
}

@export_enum("types", "states", "long") var mode: String = "types"
@export_enum("ru", "en") var language: String = "ru"
@export var blank := false

var _flow: HFlowContainer
var _selected := &""


func _ready() -> void:
	if mode == "long":
		_add_toast(self, &"normal", &"info").set_message(LONG_TEXT)
		return
	_flow = HFlowContainer.new()
	_flow.name = &"Messages"
	_flow.theme_type_variation = &"ToastSheet"
	_flow.alignment = FlowContainer.ALIGNMENT_CENTER
	_flow.last_wrap_alignment = FlowContainer.LAST_WRAP_ALIGNMENT_BEGIN
	_flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flow)
	if mode == "types":
		for state: StringName in TYPE_SAMPLES:
			_add_toast(_flow, state, TYPE_SAMPLES[state][0])
	elif mode == "states":
		for state: String in Toast.STATES:
			_add_toast(_flow, StringName(state), &"info").set_state(StringName(state))
	resized.connect(_fit_width)
	_fit_width()
	set_language(language)
	if not _selected.is_empty():
		show_only(_selected)


func set_language(code: String) -> void:
	language = code
	if not is_instance_valid(_flow):
		return
	for toast: Toast in _flow.get_children():
		var sample: Array = TYPE_SAMPLES.get(toast.name, TYPE_SAMPLES[&"normal_information"])
		var message := toast.get_node("Content/Message") as Label
		message.language = code
		toast.set_message(sample[2 if code == "en" else 1])
		message.self_modulate.a = 0.0 if blank else 1.0


func show_only(state: StringName) -> void:
	_selected = state
	if mode != "types" or not is_instance_valid(_flow):
		return
	for toast: Toast in _flow.get_children():
		toast.set_state(&"normal" if state.is_empty() or toast.name == state else &"empty")


func _fit_width() -> void:
	var gap := _flow.get_theme_constant("h_separation")
	var sample_width := _flow.get_theme_constant("sample_width")
	for toast: Toast in _flow.get_children():
		toast.custom_minimum_size.x = minf(sample_width, maxf(0.0, size.x - 2 * gap))


func _add_toast(parent: Container, sample_name: StringName, type: StringName) -> Toast:
	var toast := TOAST_SCENE.instantiate() as Toast
	toast.name = sample_name
	toast.set_type(type)
	parent.add_child(toast)
	return toast
