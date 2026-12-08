extends Control

const Power := preload("res://ui/kit/power_plate.tscn")
const Toast := preload("res://ui/kit/toast.tscn")
const Number := preload("res://ui/kit/number_label.tscn")
const Chat := preload("res://ui/kit/chat_line.tscn")
const Messages := preload("res://ui/kit/toast_samples.gd")
const Numbers := preload("res://ui/kit/number_label_sheet.gd")
const TOKENS := &"KitTokens"
const POWER_STATES := {
	"empty": "Ноль · Empty", "loading": "Ожидание · Loading",
	"hover": "Наведение · Hover", "pressed": "Нажатие · Pressed", "focus": "Фокус · Focus",
}

@onready var _sheet: VBoxContainer = $Sheet
@onready var _gap := get_theme_constant("small_gap", TOKENS)
var _sections: Array[GridContainer] = []


func _ready() -> void:
	_sheet.add_theme_constant_override("separation", _gap)
	var powers := _section()
	powers.add_theme_constant_override("h_separation", _gap)
	for locale: String in ["ru", "en"]:
		var group := VBoxContainer.new()
		powers.add_child(group)
		group.add_theme_constant_override("separation", 0)
		var caption := Label.new()
		caption.theme_type_variation = &"LabelSmall"
		caption.text = "Путь · Отряд" if locale == "ru" else "Path · Squad"
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		group.add_child(caption)
		var row := _row(group)
		_add_power(row, locale, "1.23B", "45.6M", false)
		_add_power(row, locale, "999.9Q", "", false)
		_add_power(row, locale, "1.23B", "", true)

	var messages := _section()
	for state: StringName in Messages.TYPE_SAMPLES:
		var pair := VBoxContainer.new()
		pair.add_theme_constant_override("separation", _gap)
		messages.add_child(pair)
		var copy: Array = Messages.TYPE_SAMPLES[state]
		for locale: String in ["ru", "en"]:
			var toast := Toast.instantiate()
			toast.name = "%s_%s" % [state, locale]
			toast.compact = locale == "en"
			toast.set_type(copy[0])
			toast.set_message(copy[1 if locale == "ru" else 2])
			toast.get_node("Content/Message").language = locale
			toast.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			pair.add_child(toast)

	_add_power_states(messages)

	var numbers := _section()
	var chats := _section()
	for locale: String in ["ru", "en"]:
		var row := _row(numbers)
		for state: StringName in Numbers.SAMPLES:
			var sample := Number.instantiate()
			sample.name = "%s_%s" % [state, locale]
			sample.set_kind(Numbers.SAMPLES[state][0])
			sample.set_value(Numbers.SAMPLES[state][1])
			sample.get_node("Row/Value").language = locale
			row.add_child(sample)
		var chat := Chat.instantiate()
		chat.name = "Chat_" + locale
		chat.set_language(locale)
		chats.add_child(chat)

	resized.connect(_layout)
	_sheet.minimum_size_changed.connect(_layout)
	_layout()


func _section() -> GridContainer:
	var section := GridContainer.new()
	section.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	section.add_theme_constant_override("h_separation", get_theme_constant("padding_x", TOKENS))
	section.add_theme_constant_override("v_separation", _gap)
	_sections.append(section)
	_sheet.add_child(section)
	return section


func _row(parent: Container) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", _gap)
	parent.add_child(row)
	return row


func _add_power(row: Container, locale: String, swords: String, palm: String, squad: bool) -> void:
	var plate := Power.instantiate()
	plate.name = ("Squad" if squad else ("Long" if palm.is_empty() else "Path")) + "_" + locale
	plate.surface = &"SquadPower" if squad else &""
	plate.clickable = not palm.is_empty()
	plate.set_values(swords, palm)
	plate.set_language(locale)
	row.add_child(plate)


func _add_power_states(grid: Container) -> void:
	var group := VBoxContainer.new()
	group.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	group.add_theme_constant_override("separation", _gap)
	grid.add_child(group)
	var readouts := _row(group)
	var actions := _row(group)
	for state: String in POWER_STATES:
		var action := state in ["hover", "pressed", "focus"]
		var cell: BoxContainer = VBoxContainer.new() if action else HBoxContainer.new()
		cell.add_theme_constant_override("separation", 0 if action else _gap)
		var row := actions if action else readouts
		row.add_child(cell)
		var plate := Power.instantiate()
		plate.name = "Power_" + state
		plate.clickable = action
		plate.set_values("1.23B", "")
		plate.set_state(state)
		cell.add_child(plate)
		var label := Label.new()
		label.text = POWER_STATES[state]
		label.theme_type_variation = &"Caption"
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.add_child(label)


func _layout() -> void:
	var wide := size.x > size.y
	var factor := 720.0 / 780.0 if wide else 1.0 / get_theme_constant("units_per_pt", TOKENS)
	_sheet.scale = Vector2.ONE * factor
	for section in _sections:
		section.columns = 2 if wide else 1
	_sheet.reset_size()
	_sheet.position = ((size - _sheet.size * factor) * 0.5).round()
