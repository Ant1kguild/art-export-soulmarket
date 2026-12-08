extends Control

const KitButton := preload("res://ui/kit/kit_button.gd")
const SCENES := [
	preload("res://ui/kit/button_primary.tscn"),
	preload("res://ui/kit/button_secondary.tscn"),
	preload("res://ui/kit/button_danger.tscn"),
]
const KINDS := ["button_primary", "button_secondary", "button_danger"]
const COPY := {
	"ru": {
		"kinds": ["Основная", "Вторичная", "Опасная"],
		"actions": ["Нанять", "Подробнее", "Удалить"],
		"states": ["Обычная", "Нажата", "Недоступна", "Фокус", "Закрыта", "Загрузка", "Наведение"],
		"unlock": "Ур. 50",
	},
	"en": {
		"kinds": ["Primary", "Secondary", "Danger"],
		"actions": ["Hire", "Details", "Delete"],
		"states": ["Normal", "Pressed", "Disabled", "Focus", "Locked", "Loading", "Hover"],
		"unlock": "Lv. 50",
	},
}
const TOKENS := &"KitTokens"
const LANDSCAPE_FIT := 720.0 / 780.0
const FULL_WIDTH_SAMPLE_PT := 342

@export_enum("ru", "en") var language := "ru"
@export var labels_visible := true
@export_enum("all", "first", "last") var full_width_page := "all"
var _pixels_per_point := 1.0

@onready var _sheet: Control = $Sheet


func _ready() -> void:
	for kind in KINDS.size():
		var group := Control.new()
		group.name = KINDS[kind]
		_sheet.add_child(group)
		var heading := _make_caption("Kind")
		group.add_child(heading)
		for state: StringName in KitButton.STATES:
			var cell := Control.new()
			cell.name = state
			group.add_child(cell)
			cell.add_child(_make_caption("State"))
			var button := SCENES[kind].instantiate() as KitButton
			button.name = "Button"
			button.focus_mode = Control.FOCUS_NONE
			button.set_state(state)
			cell.add_child(button)
	set_language(language)
	_set_label_visibility()
	resized.connect(_layout)
	_layout.call_deferred()


func _make_caption(node_name: String) -> Label:
	var label := Label.new()
	label.name = node_name
	label.theme_type_variation = &"Caption"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func set_language(code: String) -> void:
	language = "en" if code.to_lower() == "en" else "ru"
	if not is_node_ready():
		return
	var localized: Dictionary = COPY[language]
	for kind in KINDS.size():
		var group := _sheet.get_node(KINDS[kind])
		group.get_node("Kind").text = localized.kinds[kind]
		for index in KitButton.STATES.size():
			var cell := group.get_node(NodePath(KitButton.STATES[index]))
			cell.get_node("State").text = localized.states[index]
			var button := cell.get_node("Button") as KitButton
			button.set_label(localized.actions[kind])
			button.unlock_condition = localized.unlock
			if kind == 0:
				button.set_price("1,25K" if language == "ru" else "1.25K")
	_layout()


func set_pixels_per_point(value: float) -> void:
	_pixels_per_point = value
	if is_node_ready():
		_layout()


func _set_label_visibility() -> void:
	# Служебный кадр убирает только красочный слой текста, сохраняя раскладку.
	for node in _sheet.find_children("*", "Label", true, false):
		if node is Label:
			node.self_modulate.a = 1.0 if labels_visible else 0.0


func _layout() -> void:
	if not is_node_ready() or size == Vector2.ZERO:
		return
	var units := get_theme_constant("units_per_pt", TOKENS)
	var landscape := size.x > size.y
	var fit := _pixels_per_point * (LANDSCAPE_FIT if landscape else 1.0)
	_sheet.scale = Vector2.ONE * fit / units
	var available := Vector2i((size / fit).floor())
	var pad := roundi(float(get_theme_constant("padding_x", TOKENS)) / units)
	var gap := roundi(float(get_theme_constant("control_gap", TOKENS)) / units)
	var small := roundi(float(get_theme_constant("small_gap", TOKENS)) / units)
	if full_width_page != "all":
		_layout_full_width_page(available.x, units, pad, gap, small)
		return
	var y := 0
	var column_gap := gap * 2 if landscape else gap
	var row_gap := small if landscape else floori(small * 0.5)
	var usable := available.x - (2 * pad if landscape else 2 * small)
	for kind in KINDS:
		var group := _sheet.get_node(kind)
		var heading := group.get_node("Kind") as Label
		var heading_height := ceili(heading.get_minimum_size().y / float(units))
		heading.position = Vector2(0, y) * units
		heading.size = Vector2(available.x, heading_height) * units
		y += heading_height + small
		var width := 0
		for state: StringName in KitButton.STATES:
			var button := group.get_node("%s/Button" % state) as KitButton
			width = maxi(width, button.get_content_width_pt())
		var capacity := KitButton.STATES.size() if landscape else (3 if kind == "button_primary" else 2)
		width = mini(width, maxi(1, usable))
		var columns := clampi(floori((usable + column_gap) / float(width + column_gap)), 1, capacity)
		for start in range(0, KitButton.STATES.size(), columns):
			var count := mini(columns, KitButton.STATES.size() - start)
			var left := floori((available.x - count * width - (count - 1) * column_gap) * 0.5)
			var row_height := 0
			for column in count:
				var x := left + column * (width + column_gap)
				row_height = maxi(row_height, _place_pair(group, start + column, x, y, width, units, 0, false))
			y += row_height + row_gap
		y += small
	_sheet.position.y = floorf(maxf(0.0, (size.y - y * fit) * 0.5))


# По девять полноразмерных рамок на каждом служебном кадре шириной 390 pt.
func _layout_full_width_page(screen_width: int, units: int, pad: int, gap: int, small: int) -> void:
	var width := FULL_WIDTH_SAMPLE_PT
	var x := floori((screen_width - width) / 2.0)
	var y := pad
	var first := 0 if full_width_page == "first" else 3
	for kind in KINDS:
		var group := _sheet.get_node(kind)
		group.get_node("Kind").hide()
		for index in KitButton.STATES.size():
			var inside := index >= first and index < first + 3
			group.get_node(NodePath(KitButton.STATES[index])).visible = inside
			if inside:
				y += _place_pair(group, index, x, y, width, units, small, true) + gap


func _place_pair(group: Control, index: int, x: int, y: int, width: int, units: int, gap: int, named: bool) -> int:
	var cell := group.get_node(NodePath(KitButton.STATES[index])) as Control
	var caption := cell.get_node("State") as Label
	var button := cell.get_node("Button") as KitButton
	var state_text: String = COPY[language].states[index]
	caption.text = "%s · %s" % [group.get_node("Kind").text, state_text] if named else state_text
	var height := ceili(caption.get_minimum_size().y / float(units))
	cell.position = Vector2(x, y) * units
	caption.size = Vector2(width, height) * units
	caption.position = Vector2(0, 0 if named else (button.frame_height_pt + gap) * units)
	button.position = Vector2(0, (height + gap) * units if named else 0)
	button.set_frame_width_pt(width)
	button.size = Vector2(width, button.frame_height_pt) * units
	return height + gap + button.frame_height_pt
