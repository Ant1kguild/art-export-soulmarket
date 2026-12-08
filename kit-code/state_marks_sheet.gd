extends Control

const MarkScene := preload("res://ui/kit/state_marks.tscn")
const Marks := preload("res://ui/kit/state_marks.gd")
const ButtonScene := preload("res://ui/kit/icon_button.tscn")
const IconButton := preload("res://ui/kit/icon_button.gd")
const TOKENS := &"KitTokens"
const LANDSCAPE_FIT := 720.0 / 780.0
const BUTTON_SIZES := [44, 48, 56]
const BUTTON_CAPTIONS := [
	"Обычная\nNormal", "Нажата\nPressed", "Недоступна\nDisabled",
	"Новое\nNew", "Уведомление\nNotification", "Закрыта\nLocked",
]

var _grids: Array[GridContainer] = []
@onready var _sheet: VBoxContainer = $Sheet
@onready var _units := get_theme_constant("units_per_pt", TOKENS)
@onready var _gap := get_theme_constant("control_gap", TOKENS)
@onready var _small_gap := get_theme_constant("small_gap", TOKENS)


func _ready() -> void:
	_sheet.add_theme_constant_override("separation", _gap)
	_add_caption(_sheet, "Знаки состояний / State marks", &"TitleSmall")
	var marks := HBoxContainer.new()
	marks.name = "Marks"
	marks.add_theme_constant_override("separation", _gap)
	marks.alignment = BoxContainer.ALIGNMENT_CENTER
	_sheet.add_child(marks)
	_add_mark(marks, &"new", "Новое\nNew")
	_add_mark(marks, &"locked", "Замок\nLock")
	_add_mark(marks, &"notification", "Счётчик\nCounter", 3)
	_add_mark(marks, &"notification", "Длинный\nWide", 100)
	_add_mark(marks, &"loading", "Загрузка\nLoading")

	for button_size: int in BUTTON_SIZES:
		var section := VBoxContainer.new()
		section.add_theme_constant_override("separation", _small_gap)
		_sheet.add_child(section)
		_add_caption(section, "Кнопка-значок / Icon button · %d pt" % button_size, &"TitleSmall")
		var grid := GridContainer.new()
		grid.add_theme_constant_override("h_separation", _gap)
		grid.add_theme_constant_override("v_separation", _small_gap)
		section.add_child(grid)
		_grids.append(grid)
		for index in IconButton.STATES.size():
			var state: String = IconButton.STATES[index]
			var button := ButtonScene.instantiate() as IconButton
			button.name = "Button_%d_%s" % [button_size, state]
			button.medallion_size_pt = button_size
			_add_sample(grid, button, BUTTON_CAPTIONS[index], button_size)
			if state == "notification":
				var counter := button.get_node("Marks/CounterBadge") as Marks
				counter.count = 100
			button.set_state(state)

	resized.connect(_layout)
	_layout()


func _add_mark(row: Container, state: StringName, caption: String, count: int = 1) -> void:
	var sample := MarkScene.instantiate() as Marks
	sample.name = "Mark_%s" % ("wide" if count > 99 else state)
	sample.set_state(state)
	sample.count = count
	_add_sample(row, sample, caption, Marks.DEFAULT_BASE_PT)


func _add_sample(row: Container, sample: Control, caption: String, height_pt: float) -> void:
	var cell := VBoxContainer.new()
	cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cell.add_theme_constant_override("separation", _small_gap)
	row.add_child(cell)
	var center := CenterContainer.new()
	center.custom_minimum_size.y = height_pt * _units
	cell.add_child(center)
	center.add_child(sample)
	_add_caption(cell, caption, &"LabelSmall")


func _add_caption(parent: Control, caption: String, variation: StringName) -> void:
	var label := Label.new()
	label.text = caption
	label.theme_type_variation = variation
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(label)


func _layout() -> void:
	var landscape := size.x > size.y
	var scale_factor := (LANDSCAPE_FIT if landscape else 1.0) / _units
	_sheet.scale = Vector2.ONE * scale_factor
	for grid in _grids:
		grid.columns = 6 if landscape else 3
	var padding := get_theme_constant("padding_x", TOKENS) * scale_factor
	var width := minf(size.x - 2.0 * padding, 720.0)
	_sheet.position = Vector2(floorf((size.x - width) * 0.5), padding)
	_sheet.size.x = width / scale_factor
